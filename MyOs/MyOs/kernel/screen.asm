[BITS 32]

VIDEO_MEMORY equ 0xB8000

text_color db 0x0F
cursor_pos dd 0

print_char:

    push eax
    push ebx
    push ecx
    push edi

    mov edi, VIDEO_MEMORY

    mov ecx, [cursor_pos]
    shl ecx, 1
    add edi, ecx

    mov [edi], al

    mov bl, [text_color]
    mov [edi+1], bl

    inc dword [cursor_pos]

    pop edi
    pop ecx
    pop ebx
    pop eax

    ret

print_string:

.next:
    lodsb

    test al, al
    jz .done

    call print_char

    jmp .next

.done:
    ret

print_newline:

    push eax
    push ecx
    push edx

    mov eax, [cursor_pos]
    xor edx, edx

    mov ecx, 80
    div ecx

    inc eax
    imul eax, 80

    mov [cursor_pos], eax

    pop edx
    pop ecx
    pop eax

    ret

clear_screen:

    push eax
    push ecx
    push edi

    mov edi, VIDEO_MEMORY
    mov ecx, 80*25
    mov ax, 0x0720

.clear:

    mov [edi], ax
    add edi, 2

    loop .clear

    mov dword [cursor_pos], 0

    pop edi
    pop ecx
    pop eax

    ret

set_color:

    mov [text_color], al

    ret