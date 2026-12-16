# basilOS style sheet

Name: **basilOS** (hostname `basilos`). Theme: green, yellow, purple.

## Palette (proposed)

The Pmod VGA has 4 bits per channel, so every colour here uses repeated hex digits
(0x00, 0x11 ... 0xFF) and shows exactly as written. "Console slot" is the 16-colour
console palette entry it replaces.

| Role | Hex | Console slot | Used for |
| --- | --- | --- | --- |
| Background | #221133 | 0 black | console and splash background |
| Purple | #8855CC | 5 magenta | banner frame, prompt path |
| Light purple | #BB99EE | 13 bright magenta | highlights |
| Green | #66BB44 | 2 green | name in banner, prompt user@host, OK messages |
| Light green | #99DD66 | 10 bright green | |
| Yellow | #FFDD44 | 3 yellow | version line, prompt `$`, warnings |
| Light yellow | #FFEE99 | 11 bright yellow | |
| Text | #EEEEDD | 7 white | normal text |

%TODO(P7): finalise the palette on the real monitor through the VGA-to-HDMI adapter
(colours shift), then load it with setvtrgb and make a PSF font.

## Where the theme lives

| What | File (under buildroot-external/board/jc_arty/rootfs-overlay/) |
| --- | --- |
| Login banner, serial and monitor | etc/issue |
| Distro identity | etc/os-release |
| Shell prompt colours | etc/profile.d/basilos.sh |
| Message of the day | etc/motd |
| Boot splash, font, dashboard | Phase 7 in the learning plan |

Use original art only: draw your own logo and splash rather than game artwork or sprites.
