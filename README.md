# splash-rom

This is an option ROM program for displaying a splash screen image during the boot process of a not so modern PC.

## Requirements

### Building system requirements

- NASM
- Watcom C Compiler
- GNU Make
- Python 3

### Target PC requirements

- VGA-compatible video card (mode 13h)
- BIOS that supports option ROMs
- Free option ROM socket (e.g. on an ISA network card)

## Customization

Replace splash.png with your own image. A full screen 320x200 image would fill an entire 27512 chip, so you have to use a smaller image.
The image can only contain colors of a VGA 256-color palette. You can import `palette.gpl` into GIMP and set image mode to 'indexed' using the imported palette.

You can change the background color by changing the value of `BG_COLOR` in `romcode.c`.

You can also change the duration of the splash screen by changing the value of `TIMEOUT_MS` in `romcode.c`. The value is in milliseconds.

Included `splash.png` comes from [here](https://www.vogons.org/viewtopic.php?p=813146#p813146).

## Building

Makefile assumes `nasm` and `python` are in PATH, and Watcom is installed in `/opt/watcom`. Change according to your setup.
Set `ROM_KB` to your ROM chip size in kilobytes. Of course it must be large enough to hold the image and the code.

Run `make` in the project directory. Resulting `rom.bin` file is ready to be flashed onto the ROM chip.

Run `make qemu` to test the program in QEMU.
