[BITS 64]

line_start dq 0
line_end dq 0
input_buf times 64 db 0
input_len dq 0

console_init:
console_init:
    mov byte [current_mode], 0
    mov al, 0x0C
    call set_color
   
    mov al, 0x0C
    call set_color
    mov rsi, console_banner
    call print_string
    call print_newline
    call print_newline
    mov rsi, console_prompt
    call print_string
    mov rax, [cursor_pos]
    mov [line_start], rax
    mov [line_end], rax
    ret

console_banner db "Console",0
console_prompt db "> ",0