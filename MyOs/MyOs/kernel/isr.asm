[BITS 64]

isr_default:
    iretq

keyboard_handler:
    push rax
    push rbx
    push rcx
    push rdx
    push rsi
    push rdi
    in al, 0x60
    call keyboard_handle_scancode
    mov al, 0x20
    out 0x20, al
    pop rdi
    pop rsi
    pop rdx
    pop rcx
    pop rbx
    pop rax
    iretq