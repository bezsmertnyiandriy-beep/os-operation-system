[BITS 64]

IDT_SIZE equ 256

idt_table:
    times IDT_SIZE*2 dq 0

idt_descriptor:
    dw (IDT_SIZE * 16) - 1
    dq idt_table

idt_set_gate:
    push rax
    push rbx
    push rcx
    push rdx
    movzx rcx, al
    shl rcx, 4
    mov rdx, rbx
    mov word [idt_table + rcx], dx
    mov word [idt_table + rcx + 2], CODE64_SEG
    mov byte [idt_table + rcx + 4], 0
    mov byte [idt_table + rcx + 5], 0x8E
    shr rdx, 16
    mov word [idt_table + rcx + 6], dx
    shr rdx, 16
    mov dword [idt_table + rcx + 8], edx
    mov dword [idt_table + rcx + 12], 0
    pop rdx
    pop rcx
    pop rbx
    pop rax
    ret

idt_init:
    push rax
    push rbx
    xor rax, rax
.fill:
    mov rbx, isr_default
    call idt_set_gate
    inc rax
    cmp rax, IDT_SIZE
    jl .fill
    mov al, 0x21
    mov rbx, keyboard_handler
    call idt_set_gate
    lidt [idt_descriptor]
    pop rbx
    pop rax

    mov al, 0x21
    mov rbx, keyboard_handler
    call idt_set_gate

    mov al, 0x2C
    mov rbx, mouse_handler
    call idt_set_gate

    ret