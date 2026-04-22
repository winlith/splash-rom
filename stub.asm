; stub.asm - ISA Option ROM header and entry point stub
; Assembled with: nasm -f obj stub.asm -o stub.obj
;
; This file must be linked FIRST so the ROM header lands at offset 0.
; DS is set to DGROUP (ROM const/data) before calling into C.

BITS 16

SEGMENT _TEXT  CLASS=CODE PUBLIC USE16
SEGMENT _DATA  CLASS=DATA PUBLIC USE16
SEGMENT CONST  CLASS=DATA PUBLIC USE16
SEGMENT CONST2 CLASS=DATA PUBLIC USE16
SEGMENT _BSS   CLASS=BSS  PUBLIC USE16

GROUP DGROUP _DATA CONST CONST2 _BSS

SEGMENT _TEXT

EXTERN rom_main_

GLOBAL _rom_entry
_rom_entry:
    db 0x55, 0xAA       ; Option ROM magic signature
    db 0x00             ; Size in 512-byte blocks (patched by patch_checksum.py)
    jmp short _rom_init ; Entry point at offset 3

    times 0x08-($-_rom_entry) db 0
    db 'splash-rom', 0
    times 0x40-($-_rom_entry) db 0

_rom_init:
    pusha
    push ds
    push es

    ; Set DS -> DGROUP (ROM const/data segment).
    ; _dgroup_para holds DGROUP's paragraph relative to image start (wlink fixup).
    ; Absolute DGROUP paragraph = CS + _dgroup_para.
    mov  ax, cs
    mov  ds, ax                 ; temporarily DS = CS to read _dgroup_para
    mov  bx, [_dgroup_para]     ; BX = DGROUP paragraph (image-relative)
    add  bx, ax                 ; BX = absolute DGROUP paragraph
    mov  ds, bx
    mov  es, bx

    call rom_main_

    pop  es
    pop  ds
    popa
    retf

; wlink segment fixup: DGROUP paragraph relative to image start
_dgroup_para:
    dw   seg _dgroup_anchor

SEGMENT _DATA
_dgroup_anchor: db 0
