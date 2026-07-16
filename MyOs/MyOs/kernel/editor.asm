[BITS 64]

current_mode db 0
list_count dq 0
list_selected dq 0
list_slot_map times 8 dq 0

editor_filename times 16 db 0
editor_color db 0x0F
editor_size dq 0
edit_out_buf times 512 db 0

build_list:
    push rax
    push rbx
    push rcx
    mov qword [list_count], 0
    xor rcx, rcx
.loop:
    cmp rcx, FS_MAX_FILES
    jae .done
    mov rax, rcx
    imul rax, FS_ENTRY_SIZE
    lea rbx, [dir_buffer + rax]
    cmp byte [rbx+20], 1
    jne .next
    mov rax, [list_count]
    shl rax, 3
    lea rbx, [list_slot_map + rax]
    mov [rbx], rcx
    inc qword [list_count]
.next:
    inc rcx
    jmp .loop
.done:
    pop rcx
    pop rbx
    pop rax
    ret

open_list_menu:
    call fs_init
    call build_list
    mov qword [list_selected], 0
    mov byte [current_mode], 1
    call draw_list
    ret

draw_list:
    push rax
    push rbx
    push rcx
    push rsi
    call clear_screen
    mov al, 0x0F
    call set_color
    mov rsi, list_title
    call print_string
    call print_newline
    call print_newline

    xor rcx, rcx
.loop:
    cmp rcx, [list_count]
    jge .checkempty
    cmp rcx, [list_selected]
    jne .noarrow
    mov rsi, list_arrow
    call print_string
    jmp .printname
.noarrow:
    mov rsi, list_noarrow
    call print_string
.printname:
    mov rax, rcx
    shl rax, 3
    lea rbx, [list_slot_map + rax]
    mov rax, [rbx]
    imul rax, FS_ENTRY_SIZE
    lea rsi, [dir_buffer + rax]
    call print_string
    call print_newline
    inc rcx
    jmp .loop
.checkempty:
    cmp qword [list_count], 0
    jne .out
    mov rsi, list_empty
    call print_string
    call print_newline
.out:
    call show_mouse
    pop rsi
    pop rcx
    pop rbx
    pop rax
    ret

list_open_selected:
    push rax
    push rbx
    push rcx
    push rdx
    push rsi
    push rdi

    cmp qword [list_count], 0
    je .out

    mov rax, [list_selected]
    shl rax, 3
    lea rbx, [list_slot_map + rax]
    mov rax, [rbx]

    push rax
    mov rcx, rax
    imul rcx, FS_ENTRY_SIZE
    lea rsi, [dir_buffer + rcx]

    xor rbx, rbx
.copyname:
    cmp rbx, 15
    jae .namedone
    mov dl, [rsi+rbx]
    mov [editor_filename+rbx], dl
    test dl, dl
    jz .namedone
    inc rbx
    jmp .copyname
.namedone:
    mov byte [editor_filename+15], 0

    mov eax, [rsi+16]
    mov [editor_size], rax

    mov al, [rsi+21]
    test al, al
    jnz .colorset
    mov al, 0x0F
.colorset:
    mov [editor_color], al

    pop rax
    add rax, FS_DATA_LBA
    mov rbx, rax
    mov rdi, file_buffer
    call ata_read_sector

    call clear_screen
    mov al, [editor_color]
    call set_color

    mov rsi, file_buffer
    xor rcx, rcx
.printloop:
    cmp rcx, [editor_size]
    jge .printdone
    mov al, [rsi+rcx]
    call print_char
    inc rcx
    jmp .printloop
.printdone:
    mov qword [line_start], 0
    mov rax, [cursor_pos]
    mov [line_end], rax
    mov byte [current_mode], 2
    call show_mouse

.out:
    pop rdi
    pop rsi
    pop rdx
    pop rcx
    pop rbx
    pop rax
    ret

editor_save_and_exit:
    push rax
    push rbx
    push rcx
    push rdx
    push rsi
    push rdi

    mov rcx, [cursor_pos]
    cmp rcx, 511
    jbe .lenok
    mov rcx, 511
.lenok:
    mov rsi, VIDEO_MEMORY
    mov rdi, edit_out_buf
    xor rbx, rbx
.copyloop:
    cmp rbx, rcx
    jge .copydone
    mov al, [rsi]
    mov [rdi+rbx], al
    add rsi, 2
    inc rbx
    jmp .copyloop
.copydone:
    mov al, [text_color]
    mov [fs_save_color], al
    mov rsi, editor_filename
    mov rdi, edit_out_buf
    mov rdx, rcx
    call fs_save

    call return_to_console

    pop rdi
    pop rsi
    pop rdx
    pop rcx
    pop rbx
    pop rax
    ret

return_to_console:
    mov byte [current_mode], 0
    call console_init
    call show_mouse
    ret

list_title  db "Files (Up/Down, Enter=open, Esc=back):",0
list_arrow  db "> ",0
list_noarrow db "  ",0
list_empty  db "(no files)",0