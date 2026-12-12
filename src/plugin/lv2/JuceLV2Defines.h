#pragma once

// JUCE's LV2 wrapper reads its URI from this header (round 190ov): cmake/LynxPlugins.cmake passes it per plugin, from the
// clap id of plugin/plugins.def (the legacy LV2 URI declared by CMake). It never changes once
// released: hosts store it in their projects.
#ifndef JucePlugin_LV2URI
 #error "JucePlugin_LV2URI: set by cmake/LynxPlugins.cmake"
#endif
