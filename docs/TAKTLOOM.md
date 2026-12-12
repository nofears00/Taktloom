# Taktloom

Taktloom is a standalone DAW based on LYNX SHARE for pattern-based music production. A new workspace starts with the Browser on the left and the Playlist above a full-width Channel Rack. The Piano Roll and Mixer open as movable panels. Use **View › Arrange windows** to switch between the split and floating layouts.

Taktloom opens in the Pattern workspace. Profiles previously using Simple or Clip-launch return to their saved Pattern panel positions when available. Importing an Ableton Live set places Session View clips on the Playlist.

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
- Click **New pattern** in the toolbar to create a pattern and bring the Channel Rack forward.
- Click **Place** in the Channel Rack, choose **Place at Playlist playhead** in the pattern menu, or press **Shift+Alt+Enter** (**Shift+Option+Return** on macOS). The command uses the Playlist grid and places one full pattern on the selected track. With no track selected, it finds the first compatible track with room. It selects the clip, switches to Song mode, and opens the Playlist. Undo removes the placement in one step.
- **F5**, **F6**, **F7**, and **F9** show the Playlist, Channel Rack, Piano Roll, and Mixer. Use **L** to switch between playing the current pattern and playing the arrangement.

Use [the MCP setup](MCP.md) with `--app taktloom` to connect an AI client to the separate Taktloom profile.

## Audio troubleshooting

### The sound crackles or drops out

- **Driver or system latency** can interrupt audio even when the average CPU meter is low. In **Options › Audio settings**, increase the buffer size and check whether the dropout counter stops rising.
- If the counter rises only in a particular project, bypass costly effects one at a time or render demanding tracks to audio.

Taktloom uses LYNX SHARE's source under GNU AGPL-3.0. See the repository's [license](../LICENSE) and [third-party notices](../THIRD_PARTY.md).
