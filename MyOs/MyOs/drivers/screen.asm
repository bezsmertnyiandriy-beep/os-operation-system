[BITS 64]

VIDEO_MEMORY equ 0xB8000
SCREEN_SIZE  equ 2000
LAST_ROW     equ 1920

text_color db 0x0F
cursor_pos dq 0

print_char:
    push rax
    push rbx
    push rcx
    push rdi
    mov rdi, VIDEO_MEMORY
    mov rcx, [cursor_pos]
    shl rcx, 1
    add rdi, rcx
    mov [rdi], al
    mov bl, [text_color]
    mov [rdi+1], bl
    inc qword [cursor_pos]
    cmp qword [cursor_pos], SCREEN_SIZE
    jl .nowrap
    call scroll_screen
    mov qword [cursor_pos], LAST_ROW
.nowrap:
    call update_cursor
    call refresh_screen
    pop rdi
    pop rcx
    pop rbx
    pop rax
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
    push rax
    push rcx
    push rdx
    mov rax, [cursor_pos]
    xor rdx, rdx
    mov rcx, 80
    div rcx
    inc rax
    imul rax, 80
    mov [cursor_pos], rax
    cmp qword [cursor_pos], SCREEN_SIZE
    jl .nowrap
    call scroll_screen
    mov qword [cursor_pos], LAST_ROW
.nowrap:
    call update_cursor
    call refresh_screen
    pop rdx
    pop rcx
    pop rax
    ret

scroll_screen:
    push rax
    push rcx
    push rsi
    push rdi
    cld
    mov rsi, VIDEO_MEMORY + 160
    mov rdi, VIDEO_MEMORY
    mov rcx, 24*80
    rep movsw

    mov rdi, VIDEO_MEMORY + (24*80*2)
    mov rcx, 80
    mov ax, 0x0720
.clear:
    mov [rdi], ax
    add rdi, 2
    loop .clear

    sub qword [line_start], 80
    sub qword [line_end], 80

    pop rdi
    pop rsi
    pop rcx
    pop rax
    ret

clear_screen:
    push rax
    push rcx
    push rdi
    mov rdi, VIDEO_MEMORY
    mov rcx, 80*25
    mov ax, 0x0720
.clear:
    mov [rdi], ax
    add rdi, 2
    loop .clear
    mov qword [cursor_pos], 0
    call update_cursor
    call refresh_screen
    pop rdi
    pop rcx
    pop rax
    ret

set_color:
    mov [text_color], al
    ret

set_console_color:
    push rax
    push rcx
    push rdi
    mov [text_color], al
    mov ah, al
    mov rdi, VIDEO_MEMORY
    mov rcx, 2000
.loop:
    mov [rdi+1], ah
    add rdi, 2
    loop .loop
    pop rdi
    pop rcx
    pop rax
    ret

update_cursor:
    push rax
    push rdx
    push rbx
    mov rbx, [cursor_pos]
    mov dx, 0x3D4
    mov al, 0x0F
    out dx, al
    mov dx, 0x3D5
    mov al, bl
    out dx, al
    mov dx, 0x3D4
    mov al, 0x0E
    out dx, al
    mov dx, 0x3D5
    mov al, bh
    out dx, al
    pop rbx
    pop rdx
    pop rax
    ret

print_dec:
    push rax
    push rbx
    push rcx
    push rdx
    xor rcx, rcx
    mov rbx, 10
.divloop:
    xor rdx, rdx
    div rbx
    push rdx
    inc rcx
    test rax, rax
    jnz .divloop
.printloop:
    pop rdx
    add dl, '0'
    mov al, dl
    call print_char
    loop .printloop
    pop rdx
    pop rcx
    pop rbx
    pop rax
    ret

refresh_screen:
    push rax
    push rcx
    push rdi
    mov rdi, VIDEO_MEMORY + 1
    mov rcx, 2000
.loop:
    mov al, [rdi]
    mov [rdi], al
    add rdi, 2
    loop .loop
    pop rdi
    pop rcx
    pop rax
    ret