[BITS 64]

keyboard_init:
    ret

ext_flag db 0

keyboard_handle_scancode:
    push rax
    push rbx
    cmp al, 0xE0
    je .setext
    cmp byte [ext_flag], 1
    jne .normal
    mov byte [ext_flag], 0
    call hide_mouse
    test al, 0x80
    jnz .done

    cmp byte [current_mode], 1
    je .ext_list

    cmp al, 0x4B
    je .left
    cmp al, 0x4D
    je .right
    jmp .done

.ext_list:
    cmp al, 0x48
    je .up
    cmp al, 0x50
    je .down
    jmp .done

.setext:
    mov byte [ext_flag], 1
    jmp .done

.normal:
    test al, 0x80
    jnz .done
    call hide_mouse

    cmp byte [current_mode], 1
    je .mode_list
    cmp byte [current_mode], 2
    je .mode_editor

    cmp al, 0x1C
    je .enter
    cmp al, 0x0E
    je .backspace
    jmp .chardispatch

.mode_editor:
    cmp al, 0x1C
    je .editor_enter
    cmp al, 0x0E
    je .backspace
    cmp al, 0x01
    je .editor_esc
    jmp .chardispatch

.mode_list:
    cmp al, 0x1C
    je .list_enter
    cmp al, 0x01
    je .list_esc
    jmp .done

.chardispatch:
    movzx rbx, al
    cmp rbx, 0x39
    ja .done
    mov al, [scancode_to_ascii + rbx]
    test al, al
    jz .done
    call input_char
    jmp .done

.left:
    mov rax, [cursor_pos]
    cmp rax, [line_start]
    jbe .done
    dec rax
    mov [cursor_pos], rax
    call update_cursor
    jmp .done
.right:
    mov rax, [cursor_pos]
    cmp rax, [line_end]
    jae .done
    inc rax
    mov [cursor_pos], rax
    call update_cursor
    jmp .done

.up:
    cmp qword [list_selected], 0
    je .done
    dec qword [list_selected]
    call draw_list
    jmp .done
.down:
    mov rax, [list_selected]
    inc rax
    cmp rax, [list_count]
    jge .done
    mov [list_selected], rax
    call draw_list
    jmp .done

.editor_enter:
    call print_newline
    mov rax, [cursor_pos]
    mov [line_end], rax
    jmp .done
.editor_esc:
    call editor_save_and_exit
    jmp .done

.list_enter:
    call list_open_selected
    jmp .done
.list_esc:
    call return_to_console
    jmp .done

.enter:
    call show_mouse

    mov rbx, [input_len]
    mov byte [input_buf + rbx], 0

    mov rsi, cmd_green
    mov rdi, input_buf
    call str_eq
    test al, al
    jnz .c_green

    mov rsi, cmd_red
    mov rdi, input_buf
    call str_eq
    test al, al
    jnz .c_red

    mov rsi, cmd_white
    mov rdi, input_buf
    call str_eq
    test al, al
    jnz .c_white

    mov rsi, cmd_pink
    mov rdi, input_buf
    call str_eq
    test al, al
    jnz .c_pink

    mov rsi, cmd_setgreen
    mov rdi, input_buf
    call str_eq
    test al, al
    jnz .c_setgreen

    mov rsi, cmd_setred
    mov rdi, input_buf
    call str_eq
    test al, al
    jnz .c_setred

    mov rsi, cmd_setwhite
    mov rdi, input_buf
    call str_eq
    test al, al
    jnz .c_setwhite

    mov rsi, cmd_setpink
    mov rdi, input_buf
    call str_eq
    test al, al
    jnz .c_setpink

    mov rsi, cmd_help
    mov rdi, input_buf
    call str_eq
    test al, al
    jnz .c_help

    mov rsi, input_buf
    mov rdi, cmd_list
    call str_eq
    test al, al
    jnz .c_list

    mov rsi, input_buf
    mov rdi, cmd_save_prefix
    call str_starts
    test al, al
    jnz .c_save

    mov rsi, input_buf
    mov rdi, cmd_delete_prefix
    call str_starts
    test al, al
    jnz .c_delete

    jmp .newprompt

.c_green:
    mov al, 0x02
    call set_color
    jmp .newprompt
.c_red:
    mov al, 0x04
    call set_color
    jmp .newprompt
.c_white:
    mov al, 0x0F
    call set_color
    jmp .newprompt
.c_pink:
    mov al, 0x0D
    call set_color
    jmp .newprompt
.c_setgreen:
    mov al, 0x02
    call set_console_color
    jmp .newprompt
.c_setred:
    mov al, 0x04
    call set_console_color
    jmp .newprompt
.c_setwhite:
    mov al, 0x0F
    call set_console_color
    jmp .newprompt
.c_setpink:
    mov al, 0x0D
    call set_console_color
    jmp .newprompt
.c_help:
    call print_newline
    mov rsi, help_text
    call print_string
    call print_newline
    jmp .newprompt2

.c_list:
    call open_list_menu
    jmp .done

.c_delete:
    lea rsi, [input_buf + 8]
    call fs_delete
    call print_newline
    test rax, rax
    jz .del_notfound
    mov rsi, msg_deleted
    call print_string
    jmp .del_done
.del_notfound:
    mov rsi, msg_notfound
    call print_string
.del_done:
    call print_newline
    jmp .newprompt2

.c_save:
    mov al, [text_color]
    mov [fs_save_color], al
    lea rsi, [input_buf + 6]
    mov rdi, rsi
.findspace:
    mov al, [rdi]
    test al, al
    jz .dosave
    cmp al, ' '
    je .spacefound
    inc rdi
    jmp .findspace
.spacefound:
    mov byte [rdi], 0
    lea rdi, [rdi+1]
.dosave:
    xor rdx, rdx
.savelen:
    cmp byte [rdi+rdx], 0
    je .savelendone
    inc rdx
    jmp .savelen
.savelendone:
    call fs_save
    call print_newline
    mov rsi, msg_saved
    call print_string
    call print_newline
    jmp .newprompt2

.newprompt:
    call print_newline
.newprompt2:
    mov rsi, console_prompt
    call print_string
    mov rax, [cursor_pos]
    mov [line_start], rax
    mov [line_end], rax
    mov qword [input_len], 0
    jmp .done
.backspace:
    call backspace_char
    call erase_at_mouse
.done:
    pop rbx
    pop rax
    ret

erase_at_mouse:
    push rax
    push rdi
    mov rdi, [mouse_y]
    imul rdi, 80
    add rdi, [mouse_x]
    shl rdi, 1
    add rdi, VIDEO_MEMORY
    mov byte [rdi], ' '
    mov al, [text_color]
    mov [rdi+1], al
    pop rdi
    pop rax
    ret

input_char:
    push rax
    push rbx
    mov rbx, [cursor_pos]
    sub rbx, [line_start]
    cmp rbx, 63
    jae .skip_store
    mov [input_buf + rbx], al
    inc rbx
    cmp rbx, [input_len]
    jbe .skip_store
    mov [input_len], rbx
.skip_store:
    pop rbx
    pop rax
    call print_char
    mov rax, [cursor_pos]
    cmp rax, [line_end]
    jbe .skip
    mov [line_end], rax
.skip:
    ret

backspace_char:
    mov rax, [cursor_pos]
    cmp rax, [line_start]
    jbe .done
    dec rax
    mov [cursor_pos], rax
    push rbx
    push rcx
    push rdi
    mov rdi, VIDEO_MEMORY
    mov rcx, rax
    shl rcx, 1
    add rdi, rcx
    mov byte [rdi], ' '
    mov bl, [text_color]
    mov [rdi+1], bl
    pop rdi
    pop rcx
    pop rbx
    mov rax, [cursor_pos]
    cmp rax, [line_end]
    jne .skip
    mov [line_end], rax
    mov rbx, rax
    sub rbx, [line_start]
    mov [input_len], rbx
.skip:
    call update_cursor
    call refresh_screen
.done:
    ret

str_eq:
    push rsi
    push rdi
.loop:
    mov al, [rsi]
    cmp al, [rdi]
    jne .neq
    test al, al
    jz .eq
    inc rsi
    inc rdi
    jmp .loop
.eq:
    mov al, 1
    jmp .out
.neq:
    xor al, al
.out:
    pop rdi
    pop rsi
    ret

str_starts:
    push rsi
    push rdi
    push rbx
.loop:
    mov al, [rdi]
    test al, al
    jz .yes
    mov bl, [rsi]
    cmp al, bl
    jne .no
    inc rsi
    inc rdi
    jmp .loop
.yes:
    mov al, 1
    jmp .out
.no:
    xor al, al
.out:
    pop rbx
    pop rdi
    pop rsi
    ret

scancode_to_ascii:
    db 0
    db 0
    db '1','2','3','4','5','6','7','8','9','0'
    db '-','='
    db 0
    db ' '
    db 'q','w','e','r','t','y','u','i','o','p'
    db '[',']'
    db 0
    db 0
    db 'a','s','d','f','g','h','j','k','l'
    db ';',39,'`'
    db 0
    db '\'
    db 'z','x','c','v','b','n','m'
    db ',','.','/'
    db 0
    db '*'
    db 0
    db ' '

keyboard_test:
    push rcx
    mov al, 0xAA
    out 0x64, al
    mov rcx, 100000
.wait:
    in al, 0x64
    test al, 1
    jnz .read
    loop .wait
    mov al, 0
    jmp .out
.read:
    in al, 0x60
    cmp al, 0x55
    jne .fail
    mov al, 1
    jmp .out
.fail:
    mov al, 0
.out:
    pop rcx
    ret

cmd_green db "/green",0
cmd_red   db "/red",0
cmd_white db "/white",0
cmd_pink  db "/pink",0
cmd_setgreen db "/set.console.green",0
cmd_setred   db "/set.console.red",0
cmd_setwhite db "/set.console.white",0
cmd_setpink  db "/set.console.pink",0
cmd_help  db "/help",0
cmd_list  db "/list",0
cmd_save_prefix   db "/save ",0
cmd_delete_prefix db "/delete ",0
help_text    db "Commands: /green /red /white /pink /set.console.<color> /help /list /save /delete",0
msg_notfound db "File not found",0
msg_saved    db "Saved.",0
msg_deleted  db "Deleted.",0