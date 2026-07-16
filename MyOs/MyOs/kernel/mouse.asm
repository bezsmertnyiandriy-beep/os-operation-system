[BITS 64]

mouse_x dq 40
mouse_y dq 12
mouse_packet times 3 db 0
mouse_index dq 0
mouse_under_char db ' '
mouse_under_color db 0x0F
mouse_hidden db 0

mouse_wait_write:
.loop:
    in al, 0x64
    test al, 2
    jnz .loop
    ret

mouse_wait_read:
.loop:
    in al, 0x64
    test al, 1
    jz .loop
    ret

mouse_send:
    push rax
    call mouse_wait_write
    mov al, 0xD4
    out 0x64, al
    call mouse_wait_write
    pop rax
    out 0x60, al
    call mouse_wait_read
    in al, 0x60
    ret

mouse_init:
    call mouse_wait_write
    mov al, 0xA8
    out 0x64, al

    call mouse_wait_write
    mov al, 0x20
    out 0x64, al
    call mouse_wait_read
    in al, 0x60
    or al, 2
    mov bl, al

    call mouse_wait_write
    mov al, 0x60
    out 0x64, al
    call mouse_wait_write
    mov al, bl
    out 0x60, al

    mov al, 0xF6
    call mouse_send

    mov al, 0xF4
    call mouse_send

    call draw_cursor
    ret

hide_mouse:
    push rax
    cmp byte [mouse_hidden], 1
    je .done
    call erase_cursor
    mov byte [mouse_hidden], 1
.done:
    pop rax
    ret

show_mouse:
    push rax
    cmp byte [mouse_hidden], 0
    je .done
    call draw_cursor
    mov byte [mouse_hidden], 0
.done:
    pop rax
    ret

mouse_handler:
    push rax
    push rbx

    in al, 0x60

    mov rbx, [mouse_index]
    cmp rbx, 0
    jne .store
    test al, 0x08
    jnz .store
    jmp .ack

.store:
    mov [mouse_packet + rbx], al
    inc rbx
    cmp rbx, 3
    jl .savebx
    xor rbx, rbx
    call mouse_process
.savebx:
    mov [mouse_index], rbx

.ack:
    mov al, 0x20
    out 0xA0, al
    out 0x20, al

    pop rbx
    pop rax
    iretq

mouse_process:
    push rax
    push rbx
    push rcx
    push rdx

    test byte [mouse_packet], 0xC0
    jnz .skip

    cmp byte [mouse_hidden], 1
    je .noerase
    call erase_cursor
.noerase:

    movzx rax, byte [mouse_packet + 1]
    test byte [mouse_packet], 0x10
    jz .dxpos
    or rax, 0xFFFFFFFFFFFFFF00
.dxpos:
    sar rax, 2
    add [mouse_x], rax

    movzx rax, byte [mouse_packet + 2]
    test byte [mouse_packet], 0x20
    jz .dypos
    or rax, 0xFFFFFFFFFFFFFF00
.dypos:
    sar rax, 2
    sub [mouse_y], rax

    cmp qword [mouse_x], 0
    jge .xok1
    mov qword [mouse_x], 0
.xok1:
    cmp qword [mouse_x], 79
    jle .xok2
    mov qword [mouse_x], 79
.xok2:
    cmp qword [mouse_y], 0
    jge .yok1
    mov qword [mouse_y], 0
.yok1:
    cmp qword [mouse_y], 24
    jle .yok2
    mov qword [mouse_y], 24
.yok2:

    cmp byte [mouse_hidden], 1
    je .skip
    call draw_cursor

.skip:
    pop rdx
    pop rcx
    pop rbx
    pop rax
    ret

mouse_cell_addr:
    mov rax, [mouse_y]
    imul rax, 80
    add rax, [mouse_x]
    shl rax, 1
    add rax, VIDEO_MEMORY
    ret

erase_cursor:
    push rax
    push rbx
    call mouse_cell_addr
    mov bl, [mouse_under_char]
    mov [rax], bl
    mov bl, [mouse_under_color]
    mov [rax+1], bl
    pop rbx
    pop rax
    ret

draw_cursor:
    push rax
    push rbx
    call mouse_cell_addr
    mov bl, [rax]
    mov [mouse_under_char], bl
    mov bl, [rax+1]
    mov [mouse_under_color], bl

    mov bh, bl
    shl bh, 4
    shr bl, 4
    or bl, bh
    mov [rax+1], bl
    pop rbx
    pop rax
    ret