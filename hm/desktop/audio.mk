
# PipeWire replaces PulseAudio. pipewire-audio pulls in pipewire-pulse,
# wireplumber, pipewire-alsa and Bluetooth support. pulseaudio-utils provides
# pactl, which the ~/bin audio menus use against pipewire-pulse.
APT += pipewire-audio pulseaudio-utils pavucontrol
