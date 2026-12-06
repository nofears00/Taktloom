<p align="center"><img src="resources/taktloom/icon-256.png" alt="Taktloom" width="112" height="112"></p>

# Taktloom

Taktloom is a pattern-first digital audio workstation for Windows, macOS and Linux. It brings a step sequencer, Piano Roll, Playlist and Mixer into one workspace and also offers clip-launching and single-window layouts.

- The floating Channel Rack shows one bar of steps and scrolls through longer patterns. **Place** adds the selected pattern at the Playlist playhead.
- Open existing `.lynx` projects and import sessions from FL Studio, Ableton Live, FL Studio Mobile and other supported formats.
- Connect a local AI client through MCP to inspect a session or, with editing enabled, create patterns, arrange clips and control playback.

## Build from source

Taktloom uses C++20, CMake and JUCE. JUCE is fetched at configure time. On Linux, install the compiler and JUCE development dependencies listed in the [Linux CI workflow](.github/workflows/release-linux.yml).

```sh
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DLYNX_BUILD_TESTS=OFF -DLYNX_BUILD_TOOLS=OFF
cmake --build build --config Release --target Taktloom
```

The executable or app bundle is under `build/Taktloom_artefacts/Release`.

- [Workspace and build notes](docs/TAKTLOOM.md)
- [Set up an MCP client](docs/MCP.md)
- [Remote Control API](docs/REMOTE_CONTROL.md)
- [Report an issue](https://github.com/nofears00/Taktloom/issues)

## License and credits

Taktloom is based on [LYNX SHARE](https://github.com/Ka1-S/LYNX-SHARE) by Ka1-S and contributors. See the [GNU AGPL-3.0 license](LICENSE) and [third-party notices](THIRD_PARTY.md). The inherited changelog and website archive document the upstream project.

[Support upstream development](https://ko-fi.com/lynxshare) · [Privacy](PRIVACY.md)
