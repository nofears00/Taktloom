# Taktloom privacy

Taktloom stores projects and exports where you choose and keeps application settings in its own local profile. Audio processing, plugin discovery and project editing run on your computer. Third-party plugins can use the permissions available to their host or sandbox process.

## Connections

- **Remote API and MCP.** Enable Remote API in Settings to let local clients connect using an authenticated loopback connection. The MCP bridge can pass project information to your chosen client. That client may send information to its model provider. See [MCP setup](docs/MCP.md).
- **Live sessions.** Starting or joining a live session connects to its configured relay. The default is the upstream relay at `relay.example.invalid`. Leaving the session closes that connection.
- **Crash reports.** Reports are available locally for review. The GitHub button opens a new issue populated with diagnostic information, which you can review before posting. Direct uploads require an explicit `TAKTLOOM_CRASH_ENDPOINT` configuration and the selected crash-report consent.
- **Links.** Help, upstream support, and links you choose to open use your browser. The destination's privacy policy applies.

Automatic update checks are disabled. Set `LYNX_OFFLINE=1` or pass `--offline` to disable Taktloom’s built-in network features.
