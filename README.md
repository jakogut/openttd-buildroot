# OpenTTD for Buildroot

OpenTTD is a transport simulation game based upon the popular game Transport
Tycoon Deluxe, written by Chris Sawyer. [Upstream README](https://github.com/OpenTTD/OpenTTD#10-about)

This Buildroot external tree packages OpenTTD 15.3 with OpenGFX 7.1 and
DejaVu Sans.

## Build for your target

Start with your board's defconfig. The example uses Buildroot's 64-bit
Raspberry Pi 4 configuration. Use absolute paths for the three directories.

```sh
br=/path/to/buildroot
external=/path/to/br2-external-openttd
out=/path/to/output
board=raspberrypi4_64_defconfig

make -C "$br" O="$out" BR2_EXTERNAL="$external" "$board"
make -C "$out" menuconfig
```

For an existing configuration, open `menuconfig` with the same output
directory and add this tree to your existing `BR2_EXTERNAL` list.

Enable **OpenTTD** under **External options**. For graphical play on Linux,
select the SDL2 video driver for your display. [Package configuration](Config.in)

```sh
make -C "$out"
```

This builds your configured image. To build just the game and its dependencies,
run `make -C "$out" openttd`.

Start `openttd` on the Linux target. Buildroot installs the executable in
`/usr/bin` and the game data in `/usr/share/games/openttd`.
