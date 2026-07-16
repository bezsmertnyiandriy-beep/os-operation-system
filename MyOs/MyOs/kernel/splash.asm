[BITS 64]

show_splash:
    call clear_screen
    mov al, 0x0B
    call set_color

    mov rsi, splash1
    call print_string
    call print_newline
    mov rsi, splash2
    call print_string
    call print_newline
    mov rsi, splash3
    call print_string
    call print_newline
    mov rsi, splash4
    call print_string
    call print_newline
    mov rsi, splash5
    call print_string
    call print_newline
    call print_newline

    mov al, 0x0F
    call set_color
    mov rsi, splash_hint
    call print_string

    call wait_any_key
    ret

wait_any_key:
.flush:
    in al, 0x64
    test al, 1
    jz .ready
    in al, 0x60
    jmp .flush
.ready:
.wait:
    in al, 0x64
    test al, 1
    jz .wait
    in al, 0x60
    ret

splash1 db "    _    __  __   ___    ____  best os",0
splash2 db "   / \   \ \/ /  / _ \  / ___| in the",0
splash3 db "  / _ \   \  /  | | | | \___ \ world btw",0
splash4 db " / ___ \  /  \  | |_| |  ___) |better than",0
splash5 db "/_/   \_\/_/\_\  \___/  |____/  archhh",0  
splash_hint db "Press any key to continue...",0