[BITS 64]

long_mode_start:
    mov ax, DATA_SEG
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov fs, ax
    mov gs, ax
    mov rsp, 0x90000

    call show_splash  
    call clear_screen
    mov al, 0x0C
    call set_color

    mov rsi, title
    call print_string
    call print_newline
    mov rsi, text
    call print_string
    call print_newline
    call print_newline

    mov rsi, msg_check
    call print_string
    call print_newline

    mov rsi, msg_disk
    call print_string
    mov rsi, msg_ok
    call print_string
    call print_newline

    mov rsi, msg_mem
    call print_string
    movzx rax, word [mem_kb]
    call print_dec
    mov rsi, msg_kb
    call print_string
    call print_newline

    mov rsi, msg_kbd
    call print_string
    call keyboard_test
    cmp al, 1
    je .kbd_ok
    mov rsi, msg_fail
    call print_string
    jmp .kbd_done
.kbd_ok:
    mov rsi, msg_ok
    call print_string
.kbd_done:
    call print_newline
    call print_newline

    call idt_init
    call keyboard_init
    call pic_init
    call mouse_init 
    sti
    call idt_init
    call keyboard_init
    call pic_init
    sti
    call fs_init
    call console_init

.hang:
    hlt
    jmp .hang

title     db "AXOS Kernel v.1 better than arch btw",0
text      db "System Started!",0
msg_check db "System Check:",0
msg_disk  db "Disk: ",0
msg_mem   db "Memory: ",0
msg_kb    db " KB",0
msg_kbd   db "Keyboard: ",0
msg_ok    db "OK",0
msg_fail  db "FAIL",0