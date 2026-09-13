# Audio configuration

EasyEffects starts hidden with the desktop. The HyperX Cloud Alpha Wireless USB
output loads **Cloud Alpha - Punch**; other outputs use **Flat**. Input processing
is disabled and no microphone identity is configured. Presets and the output
autoload mapping are under `home/.local/share/easyeffects/`.

Use `headset-sound on`, `off`, `toggle`, or `open` to control the effects.
The punch preset has bass boost, a small low-mid cut, treble lift, compression,
and a limiter. It is a listening preference, not a measured headphone correction.

CS2 bypasses the effects using the stable `cs2` stream name in the included
PipeWire-Pulse rule, which requests a 256/48000 processing interval. That interval
is not total output latency. Routing was verified with a synthetic stream;
in-game latency was not measured. Restart the session after installation for the
PipeWire-Pulse configuration to load.
