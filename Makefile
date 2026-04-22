# Makefile - ISA Splash image option ROM
#
# Targets:
#   all        - build rom.bin (default, 8KB)
#   clean      - remove build artifacts
#   qemu       - test in QEMU
#
# To build for a different EEPROM size, override ROM_KB:
#   make ROM_KB=32

WATCOM   ?= /opt/watcom
WCC      := $(WATCOM)/binl/wcc
WLINK    := $(WATCOM)/binl/wlink
NASM     := nasm
PYTHON   := python3

# ROM size in kilobytes (16, 32, or 64 — must match your EEPROM chip and fit the image + code)
ROM_KB   ?= 16
ROM_SIZE := $(shell expr $(ROM_KB) \* 1024)

CFLAGS   := -ms -0 -zu -s -zl -d0 -zq
WCCENV   := WATCOM=$(WATCOM) PATH=$(WATCOM)/binl:$$PATH

OBJS := stub.obj romcode.obj vga.obj

.PHONY: all clean qemu qemu-vga

all: rom.bin

stub.obj: stub.asm
	$(NASM) -f obj $< -o $@

splash.h: splash.png
	python3 convert_splash.py $<

romcode.obj: romcode.c splash.h
	$(WCCENV) $(WCC) $< $(CFLAGS) -fo=$@

rom_raw.bin: stub.obj romcode.obj rom.lnk
	$(WCCENV) $(WLINK) @rom.lnk

rom.bin: rom_raw.bin
	@if [ $$(wc -c < rom_raw.bin) -gt $(ROM_SIZE) ]; then \
	    echo "ERROR: rom_raw.bin ($$(wc -c < rom_raw.bin) bytes) exceeds ROM_SIZE=$(ROM_SIZE)"; \
	    exit 1; \
	fi
	cp rom_raw.bin rom.bin
	dd if=/dev/zero bs=1 count=$$(($(ROM_SIZE) - $$(wc -c < rom_raw.bin))) >> rom.bin 2>/dev/null || true
	$(PYTHON) patch_checksum.py rom.bin
	@echo "Built rom.bin ($(ROM_KB)KB)"

qemu: rom.bin
	qemu-system-i386 \
	    -option-rom rom.bin \
	    -no-reboot \
	    -net none \
	    -m 4

clean:
	rm -f *.obj *.bin *.map
	rm splash.h
