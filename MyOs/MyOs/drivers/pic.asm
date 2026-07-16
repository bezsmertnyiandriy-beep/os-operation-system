[BITS 64]

PIC1        equ 0x20
PIC2        equ 0xA0

PIC1_COMMAND equ PIC1
PIC1_DATA    equ PIC1+1

PIC2_COMMAND equ PIC2
PIC2_DATA    equ PIC2+1

pic_init:

    ; ICW1
    mov al, 0x11
    out PIC1_COMMAND, al
    out PIC2_COMMAND, al

    ; ICW2
    mov al, 0x20
    out PIC1_DATA, al

    mov al, 0x28
    out PIC2_DATA, al

    ; ICW3
    mov al, 4
    out PIC1_DATA, al

    mov al, 2
    out PIC2_DATA, al

    ; ICW4
    mov al, 1
    out PIC1_DATA, al
    out PIC2_DATA, al

mov al, 0xF9         
    out PIC1_DATA, al

    mov al, 0xEF       
    out PIC2_DATA, al

    ret