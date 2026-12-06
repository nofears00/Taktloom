# Taktloom

Taktloom is a standalone DAW based on LYNX SHARE for pattern-based music production. Its Pattern workspace keeps the Browser on the left and the Playlist behind a floating Channel Rack. By default the floating Channel Rack shows one bar of steps and scrolls horizontally for longer patterns. The Piano Roll and Mixer open as movable panels. Choose **View › Arrange windows › Split workspace** to keep the Playlist above a full-width Channel Rack.

## Build the standalone edition

The regular build prerequisites in [the README](../README.md#building) also apply. On macOS, configure a separate CMake build with the edition flag.

```sh
cmake -S . -B build-taktloom -G Ninja -DCMAKE_BUILD_TYPE=Release \
  -DLYNX_BUILD_TESTS=OFF -DLYNX_BUILD_TOOLS=OFF
cmake --build build-taktloom --target Taktloom
open build-taktloom/Taktloom_artefacts/Release/Taktloom.app
```

The macOS bundle identifier is `com.nofears00.taktloom`. Application settings live in the `Taktloom` profile, and projects retain the `.lynx` format. Automatic updates are disabled until Taktloom has its own release channel.

## Work with patterns

- **F4** picks the next empty pattern and opens its naming dialog. The Channel Rack shows the selected pattern. Click steps for a beat or use **F7** to draw notes in the Piano Roll.
- Click **Place** in the Channel Rack, choose **Place at Playlist playhead** in the pattern menu, or press **Shift+Alt+Enter** (**Shift+Option+Return** on macOS). The command uses the Playlist grid and places one full pattern on the selected track. With no track selected, it finds the first compatible track with room. It selects the clip, switches to Song mode, and opens the Playlist. Undo removes the placement in one step.
- **F5**, **F6**, **F7**, and **F9** show the Playlist, Channel Rack, Piano Roll, and Mixer. Use **L** to switch between playing the current pattern and playing the arrangement.

Use [the MCP setup](MCP.md) with `--app taktloom` to connect an AI client to the separate Taktloom profile.

Taktloom uses LYNX SHARE's source under GNU AGPL-3.0. See the repository's [license](../LICENSE) and [third-party notices](../THIRD_PARTY.md).
