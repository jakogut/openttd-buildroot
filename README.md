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

## Build for the browser

If your Buildroot checkout supports wasm32 with Emscripten, enable OpenTTD
in your wasm32 configuration or use the included preset in a separate output
directory.

```sh
br_wasm=/path/to/buildroot-with-emscripten
web_out=/path/to/wasm-output
make -C "$br_wasm" O="$web_out" BR2_EXTERNAL="$external" openttd_wasm32_defconfig
```

If Fontconfig passed its patch step before you enabled OpenTTD in a
single-threaded wasm output, run `make -C "$web_out" fontconfig-dirclean`
before building. This lets Buildroot apply the Emscripten thread ABI patch
even if the previous Fontconfig build failed at link time.

```sh
make -C "$web_out"
python3 -m http.server 8000 --bind 127.0.0.1 --directory "$web_out/images/openttd"
```

Open `http://127.0.0.1:8000/openttd.html`. Keep the HTML, JavaScript,
WebAssembly and data files together. The bundle includes the graphics and
font for offline play. Saves persist in IndexedDB for the browser profile
and origin, including the port number.

Run `make -C "$web_out" openttd-rebuild` to repack updated assets. With
per-package directories, run `make -C "$web_out" openttd-dirclean` first
after reinstalling an asset package so the rebuild imports its files.

To check asset updates in a built wasm output, run
`"$external/tests/check-web-rebuild.sh" "$web_out"`. The check adds a
temporary file under `etc/fonts`, then verifies that rebuilding picks up
both its addition and its removal.
