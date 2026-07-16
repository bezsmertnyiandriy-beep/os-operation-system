gdt_start:

; Null Descriptor
gdt_null:
    dq 0

; 32-bit Code
gdt_code:
    dq 0x00CF9A000000FFFF

; 32-bit Data
gdt_data:
    dq 0x00CF92000000FFFF

; 64-bit Code
gdt_code64:
    dq 0x00AF9A000000FFFF

gdt_end:

gdt_descriptor:
    dw gdt_end - gdt_start - 1
    dd gdt_start

CODE_SEG     equ 0x08
DATA_SEG     equ 0x10
CODE64_SEG   equ 0x18