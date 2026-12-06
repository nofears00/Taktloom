"""Exercise the MCP subprocess and the authenticated Remote API boundary."""

import hashlib
import hmac
import json
from pathlib import Path
import socketserver
import sys
import tempfile
import threading
import unittest

from mcp import Client, StdioServerParameters

SERVER = Path(__file__).resolve().parents[2] / "examples/taktloom_mcp.py"
PROTOCOL = "lynx-control/1"
TOKEN = "a" * 64
NONCE = "b" * 32
OBSERVED = {"projectId": "test-project", "controlEpoch": "test-epoch", "revision": 9}
GUARDS = {"expectedProjectId": "test-project", "expectedEpoch": "test-epoch", "expectedRevision": 9}


class RemoteHandler(socketserver.StreamRequestHandler):
    def send(self, value):
        self.wfile.write(json.dumps(value).encode() + b"\n")

    def handle(self):
        self.connection.settimeout(4)
        hello = json.loads(self.rfile.readline())

        def proof(role):
            signed = f"{PROTOCOL}\n{role}\n{hello['nonce']}\n{NONCE}".encode()
            return hmac.new(TOKEN.encode(), signed, hashlib.sha256).hexdigest()

        self.send({"type": "challenge", "protocol": PROTOCOL, "nonce": NONCE, "proof": proof("server")})
        auth = json.loads(self.rfile.readline())
        if auth != {"type": "auth", "proof": proof("client")}:
            return
        self.send({"type": "ready", "protocol": PROTOCOL})
        request = json.loads(self.rfile.readline())
        self.server.requests.append(request)
        response = self.server.responses.pop(0)
        if response is not None:
            self.send(response)


@unittest.skipIf(sys.platform == "win32", "Fixture publishes a POSIX private discovery file")
class BridgeTest(unittest.IsolatedAsyncioTestCase):
    def setUp(self):
        self.folder = self.enterContext(tempfile.TemporaryDirectory())
        self.discovery = Path(self.folder) / "connection.json"
        self.remote = self.enterContext(socketserver.TCPServer(("127.0.0.1", 0), RemoteHandler))
        self.remote.requests = []
        self.remote.responses = []
        self.discovery.touch(mode=0o600)
        self.discovery.write_text(json.dumps({
            "protocol": PROTOCOL, "host": "127.0.0.1", "port": self.remote.server_address[1],
            "pid": 1, "token": TOKEN,
        }), encoding="utf-8")
        thread = threading.Thread(target=self.remote.serve_forever, kwargs={"poll_interval": 0.02}, daemon=True)
        thread.start()
        self.addCleanup(thread.join, 5)
        self.addCleanup(self.remote.shutdown)

    def client(self, *, edits=False, mode="auto"):
        args = [str(SERVER), "--discovery", str(self.discovery)]
        if edits:
            args.append("--allow-edits")
        return Client(StdioServerParameters(command=sys.executable, args=args), read_timeout_seconds=8, mode=mode)

    def respond(self, **fields):
        self.remote.responses.append({"ok": True, "result": OBSERVED | fields})

    async def test_read_only_default_and_no_project_path(self):
        self.respond(project={"name": "Session", "path": "/private/test.lynx"}, bpm=128)
        async with self.client() as client:
            tools = (await client.list_tools()).tools
            self.assertEqual(len(tools), 5)
            self.assertTrue(all(tool.annotations.read_only_hint for tool in tools))
            result = await client.call_tool("taktloom_status")
            self.assertFalse(result.is_error)
            self.assertEqual(result.structured_content, OBSERVED | {"project": {"name": "Session"}, "bpm": 128})
        self.assertEqual(self.remote.requests, [{"op": "status", "args": {}}])

    async def test_legacy_mcp_client(self):
        self.respond(bpm=128)
        async with self.client(mode="legacy") as client:
            self.assertTrue((await client.list_tools()).tools)
            result = await client.call_tool("taktloom_status")
            self.assertFalse(result.is_error)
            self.assertEqual(result.structured_content, OBSERVED | {"bpm": 128})

    async def test_missing_discovery_does_not_prevent_tool_listing(self):
        self.discovery.unlink()
        async with self.client() as client:
            self.assertTrue((await client.list_tools()).tools)
            result = await client.call_tool("taktloom_status")
            self.assertTrue(result.is_error)
            self.assertIn("enable Remote API", result.content[0].text)
        self.assertEqual(self.remote.requests, [])

    async def test_fill_builds_native_note_and_passes_original_guard(self):
        self.respond(totalNotes=0)
        self.respond(index=2, noteCount=1, revision=10)
        note = {"start": 0, "length": 480, "channel": 1, "key": 60}
        async with self.client(edits=True) as client:
            result = await client.call_tool("taktloom_fill_pattern", {"observed": OBSERVED, "index": 2, "notes": [note]})
            self.assertFalse(result.is_error, result.content)
            self.assertEqual(result.structured_content["revision"], 10)
        read, write = self.remote.requests
        self.assertEqual(read, {"op": "pattern.notes", "args": {"index": 2, "limit": 1}})
        self.assertEqual(write["op"], "pattern.replace_notes")
        args = write["args"]
        native_note, = args.pop("notes")
        self.assertEqual(args, GUARDS | {"index": 2})
        self.assertEqual({key: native_note[key] for key in note}, note)
        self.assertEqual(native_note["velocity"], 0.78)
        self.assertEqual(native_note["expression"], {"pitch": [], "timbre": [], "pressure": []})

    async def test_fill_rejects_nonempty_and_stale_patterns_before_write(self):
        self.respond(totalNotes=1)
        self.respond(totalNotes=0, revision=10)
        args = {"observed": OBSERVED, "index": 2, "notes": [{"start": 0, "length": 480, "channel": 1, "key": 60}]}
        async with self.client(edits=True) as client:
            for message in ("already has notes", "project changed"):
                result = await client.call_tool("taktloom_fill_pattern", args)
                self.assertTrue(result.is_error)
                self.assertIn(message, result.content[0].text)
        self.assertEqual([request["op"] for request in self.remote.requests], ["pattern.notes", "pattern.notes"])

    async def test_place_pattern_passes_clip_length_and_fence(self):
        self.respond(created=["new-clip"])
        async with self.client(edits=True) as client:
            result = await client.call_tool("taktloom_place_pattern", {
                "observed": OBSERVED, "pattern_index": 2, "track_index": 0, "start": 0, "length": 3840,
            })
            self.assertFalse(result.is_error, result.content)
        self.assertEqual(self.remote.requests, [{"op": "playlist.edit", "args": GUARDS | {"edits": [{
            "action": "add", "kind": "pattern", "pattern": 2, "track": 0, "start": 0, "length": 3840,
        }]}}])

    async def test_disconnected_write_is_reported_without_retry(self):
        self.remote.responses.append(None)
        async with self.client(edits=True) as client:
            result = await client.call_tool("taktloom_set_tempo", {"observed": OBSERVED, "bpm": 123})
            self.assertTrue(result.is_error)
            self.assertIn("write outcome may be unknown", result.content[0].text)
        self.assertEqual(self.remote.requests, [{"op": "tempo.set", "args": GUARDS | {"bpm": 123}}])


if __name__ == "__main__":
    unittest.main()
