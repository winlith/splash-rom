#include "splash.h"

#define BG_COLOR 0x0f
#define TIMEOUT_MS 2000

#define MK_FP_CONST(seg, off)                                                  \
  ((unsigned char __far *)(((unsigned long)(seg) << 16) |                      \
                           (unsigned short)(off)))

unsigned char __far *const vga_mem = MK_FP_CONST(0xA000, 0x0000);

unsigned char vga_get_mode(void) {
  unsigned char mode;
  _asm {
        mov  ah, 0x0F
        int  0x10
        and  al, 0x7F
        mov  mode, al
  }
  return mode;
}

void vga_set_mode(unsigned char mode) {
  _asm {
        mov  ah, 0x00 /* Set Video Mode */
        mov  al, mode
        int  0x10
  }
}

static inline void delay() {
  unsigned long timeout_us = (unsigned long)TIMEOUT_MS * 1000;
  unsigned short timeout_us_low = (unsigned short)(timeout_us & 0xFFFF);
  unsigned short timeout_us_high = (unsigned short)(timeout_us >> 16);

  _asm {
        mov ah, 0x86
        mov dx, timeout_us_low
        mov cx, timeout_us_high
        int 0x15
  }
}

void rom_main(void) {
  unsigned char saved_mode;
  unsigned short row, col;
  unsigned short top_offset, left_offset;

  saved_mode = vga_get_mode();
  top_offset = (200 - IMAGE_HEIGHT) / 2;
  left_offset = (320 - IMAGE_WIDTH) / 2;

  vga_set_mode(0x13);

  for (row = 0; row < 200; row++)
    for (col = 0; col < 320; col++)
      vga_mem[(unsigned short)(row * 320 + col)] = BG_COLOR;
  for (row = 0; row < IMAGE_HEIGHT; row++)
    for (col = 0; col < IMAGE_WIDTH; col++)
      vga_mem[(unsigned short)((top_offset + row) * 320 + left_offset + col)] =
          image_data[row * IMAGE_WIDTH + col];

  delay();
  vga_set_mode(saved_mode);
}
