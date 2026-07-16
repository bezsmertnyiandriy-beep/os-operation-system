[BITS 32]

protected_mode:

    mov ax, DATA_SEG
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax

    mov esp, 0x90000

    mov edi, 0xB8000
    mov ecx, 80*25
    mov ax, 0x0720

.clear:
    mov [edi], ax
    add edi, 2
    loop .clear

    ; к ядру
jmp setup_long_mode