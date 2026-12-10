
# PipeWire replaces PulseAudio. pipewire-audio pulls in pipewire-pulse (the
# PulseAudio-protocol server most apps still talk to), wireplumber,
# pipewire-alsa and Bluetooth support. The ~/bin audio menus need wpctl
# (wireplumber) and pw-dump/pw-metadata (pipewire-bin).
APT += pipewire-audio wireplumber pipewire-bin
# Microphone noise reduction (RNNoise) for calls and an output equalizer;
# runs as a PipeWire filter, so it works in every app.
APT += easyeffects
