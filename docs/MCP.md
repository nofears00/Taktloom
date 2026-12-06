# Connect Taktloom to an MCP client

The Taktloom MCP server lets a local AI client inspect the open project. Enable editing to let it compose a new pattern, arrange pattern clips, set tempo or mix controls, and start or stop playback. The client launches the server over standard input and output. The server uses Taktloom’s authenticated loopback [Remote API](REMOTE_CONTROL.md) and needs no API key.

## Set up the connection

1. In Taktloom 0.1.33 alpha or a later build with Remote API, enable **Settings › General › Let other apps on this PC control Taktloom (Remote API)** and open a project.
2. With Python 3.11 or newer, create a virtual environment and install the server dependency from the repository root.

   ```sh
   python3 -m venv .venv-mcp
   .venv-mcp/bin/python -m pip install --prefer-binary -r examples/requirements-mcp.txt
   ```

   On Windows, use `py -3 -m venv .venv-mcp` and `.\.venv-mcp\Scripts\python.exe` in place of `.venv-mcp/bin/python`.

3. Register a **local stdio server** in your MCP client using absolute paths to the virtual environment's Python and to `examples/taktloom_mcp.py`. For a client that accepts `mcpServers` JSON, the read-only configuration looks like this.

   ```json
   {
     "mcpServers": {
       "taktloom": {
         "command": "/absolute/path/to/Taktloom/.venv-mcp/bin/python",
         "args": ["/absolute/path/to/Taktloom/examples/taktloom_mcp.py"]
       }
     }
   }
   ```

   Add `"--allow-edits"` to `args` to enable editing and transport tools. Taktloom is the default discovery profile. Add `"--app", "lynx"` to connect to the upstream app. For a custom profile or Store-packaged app, add `"--discovery"` followed by the absolute path to the private `connection.json` file. Keep its contents private. The server can start before Taktloom opens and will discover the app when the client calls a tool.

4. Reload the server in the client and ask it to report the current tempo, meter and pattern names. Use a scratch project for your first edit.

## What the tools can do

| Access | Tools |
| --- | --- |
| Read-only | Project status, session overview, pattern notes, Playlist and instrument catalog. |
| With `--allow-edits` | Set tempo, add instrument channels, set channel or mixer controls, create or rename/resize patterns, fill empty patterns, place pattern clips, and play or stop. |

A composition request might be “Add a two-bar bass pattern with a built-in synth, then place it at the start of the Playlist.” The client can inspect the meter and instrument catalog, create a channel and pattern, fill the empty pattern with notes, and place a clip. Each committed edit is a separate native undo step. Time is measured in ticks at 960 ticks per quarter note. Channel, pattern and track indices start at zero.

Project edits use the project identity, Remote API epoch and revision from the observation used to plan them. If a change is rejected as stale, inspect the project again before choosing indices or replanning. An interrupted write may have run. Inspect the result before attempting the edit again. Stop playback before structural changes. To audition Playlist clips, select Song mode in Taktloom before starting playback.

The bridge sends tool results to the MCP client, which may forward them to its model provider. Use the client and model settings you trust with your project's contents. Disabling Remote API in Taktloom disconnects the bridge from the project.

## Test the bridge

From the repository root, using the same virtual environment on macOS or Linux:

```sh
.venv-mcp/bin/python -m unittest discover -s tests/mcp -v
```

The tests launch a real MCP subprocess and use a local test fixture for the authenticated Remote API connection.
