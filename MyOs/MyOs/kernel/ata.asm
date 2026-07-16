[BITS 64]

ata_lba_setup:
    mov dx, 0x1F2
    mov al, 1
    out dx, al

    mov dx, 0x1F3
    mov al, bl
    out dx, al

    mov dx, 0x1F4
    mov eax, ebx
    shr eax, 8
    out dx, al

    mov dx, 0x1F5
    mov eax, ebx
    shr eax, 16
    out dx, al

    mov dx, 0x1F6
    mov eax, ebx
    shr eax, 24
    and al, 0x0F
    or al, 0xE0
    out dx, al
    ret

ata_read_sector:
    push rax
    push rcx
    push rdx
    push rdi

    call ata_lba_setup

    mov dx, 0x1F7
    mov al, 0x20
    out dx, al

.wait:
    in al, dx
    test al, 8
    jz .wait

    mov dx, 0x1F0
    mov rcx, 256
.readloop:
    in ax, dx
    stosw
    loop .readloop

    pop rdi
    pop rdx
    pop rcx
    pop rax
    ret

ata_write_sector:
    push rax
    push rcx
    push rdx
    push rsi

    call ata_lba_setup

    mov dx, 0x1F7
    mov al, 0x30
    out dx, al

.wait:
    in al, dx
    test al, 8
    jz .wait

    mov dx, 0x1F0
    mov rcx, 256
.writeloop:
    lodsw
    out dx, ax
    loop .writeloop

    mov dx, 0x1F7
    mov al, 0xE7
    out dx, al
.flush:
    in al, dx
    test al, 0x80
    jnz .flush

    pop rsi
    pop rdx
    pop rcx
    pop rax
    ret