# Store listing — English (en-us)

<!-- Format (all files in store/listings/): every "## <Section>" below is read by scripts/store-listing-csv.py, which
     fills Partner Center's exported listing CSV. Sections: Title, Short description, Description, What's new,
     Features (numbered list, ≤ 20, each ≤ 200 characters), Search terms (bullet list, ≤ 7, no other products' names —
     Store policy 10.1), Screenshot captions (bullet list "file — caption", ≤ 200 characters each). Limits: Description
     ≤ 10,000 characters, What's new ≤ 1,500. Shared fields (URLs, copyright, requirements) are in common.md. -->

## Title

Taktloom

## Short description

A free, open-source DAW for pattern-based production, with a Channel Rack, Piano Roll, Playlist, Mixer and sample Browser.

## Description

Taktloom is a digital audio workstation for making beats and songs. Build patterns in the step sequencer or Piano Roll, arrange them in the Playlist, and route tracks, sends and sidechains in the Mixer. The Browser lets you audition sounds and drag them straight into the Sampler.

It is built to stay light and fast.

• Lightweight: a lock-free audio engine that spreads channels and mixer tracks across your CPU cores, skips idle
channels and streams long audio from disk.
• Complete: more than 100 built-in instruments and effects — synths (wavetable, FM and Taktloom Model's physical models
of mallet instruments), drum machines, samplers, EQs, compressors, limiters, reverbs, delays, pitch correction,
visualizers and more — plus modulators (LFOs, envelope followers, step sequencers and more) for any knob.
• Your plugins: hosts VST3, CLAP and VST2 instruments and effects, each optionally in its own sandbox process so a
crashing plugin cannot take your session down.
• Your projects: opens FL Studio projects (.flp, also zipped) with their patterns, notes, mixer, automation and samples; opens and
saves Ableton Live 11/12 sets (.als), Session clips included; opens and saves DAWproject files (.dawproject) for
Bitwig, Studio One, Cubase and other apps; exports .flp back to FL Studio, saves .flm copies for FL Studio Mobile and exports MIDI files; imports FL Studio Mobile projects (.flm,
partial), GarageBand projects (.band, partial), BandLab projects (.blx, partial) and MIDI files. DirectWave, SoundFont, GigaStudio (.gig) and unprotected Kontakt (.nki) instruments open as DirectWave channels, and a video file can go on the Playlist and be exported with the mix. Taktloom does not open Bitwig's own .bwproject files: export a DAWproject from Bitwig.
• Tracker modules: .mod, .xm, .s3m and .it files open with their samples, patterns and tempo, and a built-in tracker
edits the notes.
• Arrange faster: a Sections lane for whole song parts, track clips with their own notes, hide or deactivate tracks to
save CPU, a command search for every action, and two projects open side by side with copy and paste between them.
• Make music together: send a project as one file, or edit it live with up to three friends, end-to-end encrypted.
• Audio editing: ARA 2 plugins such as Melodyne work on audio clips in place, a polyphonic note editor moves and
retunes single notes inside chords, and audio converts to MIDI.
• Low latency: ASIO (including Taktloom's own ASIO driver for any device), WASAPI shared and exclusive modes.
• Record audio and MIDI (MPE too), edit audio, automate anything, render to WAV, FLAC, MP3, OGG, AIFF, M4A or stems.
• Works offline: no account, and nothing goes online until you say so.
• Interface in 15 languages: English, Portuguese (Brazil), Spanish, French, German, Italian, Dutch, Polish, Russian, Turkish, Indonesian, Japanese, Korean and Chinese (Simplified and Traditional).

No account, no subscription, no ads and no telemetry. Taktloom is free software (GNU AGPL-3.0); the source code is on
GitHub.

Taktloom is an independent project, not affiliated with or endorsed by Image-Line or Ableton. FL Studio and FL
Studio Mobile are trademarks of Image-Line Software; Ableton and Live are trademarks of Ableton AG. Other product
names are trademarks of their respective owners.

Taktloom is in alpha: expect rough edges, and please report problems on GitHub.

## What's new

Taktloom 0.1.33 is a feature release. The FL Studio native plugins that needed FL Studio's own data now play without FL Studio installed, and the native effects get factory presets. New: pinned Playlist tracks, Master and return rows, stretch markers on audio clips, M4A and AAC samples, SoundFont, .gig and unprotected Kontakt .nki instruments in DirectWave, FL Studio's Save as window and its effects switch on every Mixer strip, effects dragged from one insert to another, armed inserts that record without an input, and a menu editor. Saving and tempo changes on warped audio no longer freeze the window, and stopped projects use less CPU. Imported FL Studio projects play their automation at FL Studio's timing. The first project opened after updating rebuilds its cached audio once. Online sessions now tell you when the other side uses 0.1.32, and opening Helix's window no longer overwrites memory. Exports with EQUO now sound exactly like playback.

Taktloom 0.1.32 is a quality release. Saving on a full disk no longer destroys the project; exported .flp files no longer play as DC in FL Studio (export again .flp files made with 0.1.31, 0.1.31.1 or 0.1.31.2); .als exports no longer crash Live; tempo-synced CLAP plugins now follow the song. Everyone in an Online session should update. Also: FL Studio's Plugin options tab for 3x Osc, DX10, Granulizer and BeepMap, continuous scrolling, up to 25 mixer slots, fixes for reported issues and work by three contributors.

## Features

1. Pattern-based production with the Channel Rack, Piano Roll, Playlist and Mixer
2. Opens FL Studio (.flp and zipped), Ableton Live (.als), FL Studio Mobile (.flm), DAWproject, GarageBand, BandLab and MIDI; saves .flp, .als, .dawproject and .flm copies and MIDI files
3. 100+ built-in instruments and effects
4. Hosts VST3, CLAP and VST2 plugins, optionally sandboxed in their own process
5. Low-latency audio: ASIO, WASAPI shared and exclusive
6. Multi-core engine that uses less CPU and memory than FL Studio on its own demo songs (measured on one PC)
7. Audio and MIDI recording, audio editor, automation clips
8. Export to WAV, FLAC, MP3, OGG, AIFF, M4A and stems
9. Interface in 15 languages, including Japanese, Korean and Chinese
10. Free and open source (AGPL-3.0): no account, no ads, no telemetry
11. ARA 2 plugin hosting, a polyphonic note editor and audio-to-MIDI conversion
12. Opens tracker modules (.mod, .xm, .s3m, .it) and edits notes in a built-in tracker
13. LYNX Model: physical models of marimba, vibraphone, xylophone, glockenspiel, tubular bells and kalimba
14. Modulators for any knob: LFO, envelope follower, ADSR, steps, random, macro, keytrack and velocity
15. Sections lane, hide and deactivate tracks, and a search that finds every command
16. Online sessions: edit a project live with up to three friends, end-to-end encrypted
17. Works offline: no account, and no connection until you allow it

## Search terms

- DAW
- music production
- beat maker
- music studio
- audio editor
- MIDI sequencer
- VST host

## Screenshot captions

- 01-workspace.png — The Taktloom workspace: browser, Playlist, Piano Roll, Channel Rack and Mixer
- 02-playlist.png — Arrange patterns, audio and automation in the Playlist
- 03-piano-roll.png — Write melodies and chords in the Piano Roll
- 04-mixer.png — Mix with inserts, sends, sidechain and built-in effects
- 05-instruments-effects.png — Step sequencer, built-in synths and the parametric EQ
- 06-audio-editing.png — Edit single notes inside chords in the polyphonic note editor, or open audio clips in Melodyne and other ARA 2 plugins
- 07-chord-helper.png — The Chord helper suggests related keys and borrowed chords for the selected chord
- 08-drum-machine.png — Program a beat in the BandLab-style Drum Machine of the Simple layout
- 09-helix-plus.png — Helix, the wavetable synth, with Helix+: a third oscillator, granular and spectral layers, 8 macros, drawn LFOs and effects
- 10-song-lanes-tracker.png — The Sections lane and the Chord lane for the song's parts and chords, the built-in tracker, and modulators that move any knob
