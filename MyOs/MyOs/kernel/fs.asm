[BITS 64]

FS_DIR_LBA      equ 41
FS_DATA_LBA     equ 42
FS_MAX_FILES    equ 8
FS_ENTRY_SIZE   equ 32
FS_MAX_DATA     equ 512

dir_buffer: times 512 db 0
file_buffer: times 512 db 0

fs_save_color: db 0x0F

fs_init:
    push rax
    push rbx
    push rdi
    mov rbx, FS_DIR_LBA
    mov rdi, dir_buffer
    call ata_read_sector
    pop rdi
    pop rbx
    pop rax
    ret

fs_find:
    push rbx
    push rcx
    push rdi
    xor rcx, rcx
.loop:
    cmp rcx, FS_MAX_FILES
    jae .notfound
    mov rax, rcx
    imul rax, FS_ENTRY_SIZE
    lea rdi, [dir_buffer + rax]
    cmp byte [rdi+20], 1
    jne .next
    call str_eq
    test al, al
    jnz .found
.next:
    inc rcx
    jmp .loop
.found:
    mov rax, rcx
    jmp .out
.notfound:
    mov rax, -1
.out:
    pop rdi
    pop rcx
    pop rbx
    ret

fs_save:
    push rax
    push rbx
    push rcx
    push rsi
    push rdi
    push rdx

    call fs_find
    cmp rax, -1
    jne .haveslot

    xor rcx, rcx
.findfree:
    cmp rcx, FS_MAX_FILES
    jae .done
    mov rax, rcx
    imul rax, FS_ENTRY_SIZE
    lea rbx, [dir_buffer + rax]
    cmp byte [rbx+20], 1
    jne .gotfree
    inc rcx
    jmp .findfree
.gotfree:
    mov rax, rcx

.haveslot:
    mov rcx, rax
    imul rax, FS_ENTRY_SIZE
    lea rbx, [dir_buffer + rax]

    xor rax, rax
.copyname:
    cmp rax, 15
    jae .namedone
    mov r8b, [rsi+rax]
    mov [rbx+rax], r8b
    test r8b, r8b
    jz .namedone
    inc rax
    jmp .copyname
.namedone:
    mov byte [rbx+15], 0

    mov rax, rdx
    cmp rax, FS_MAX_DATA
    jbe .sizeok
    mov rax, FS_MAX_DATA
.sizeok:
    mov [rbx+16], eax
    mov byte [rbx+20], 1
       
    mov al, [fs_save_color]
    mov [rbx+21], al

    mov rax, rcx
    add rax, FS_DATA_LBA
    mov rbx, rax
    mov rsi, rdi
    call ata_write_sector

    mov rbx, FS_DIR_LBA
    mov rsi, dir_buffer
    call ata_write_sector

.done:
    pop rdx
    pop rdi
    pop rsi
    pop rcx
    pop rbx
    pop rax
    ret

fs_list:
    push rax
    push rcx
    push rsi
    xor rcx, rcx
.loop:
    cmp rcx, FS_MAX_FILES
    jae .done
    mov rax, rcx
    imul rax, FS_ENTRY_SIZE
    lea rsi, [dir_buffer + rax]
    cmp byte [rsi+20], 1
    jne .next
    call print_string
    call print_newline
.next:
    inc rcx
    jmp .loop
.done:
    pop rsi
    pop rcx
    pop rax
    ret

fs_cat:
    push rbx
    push rcx
    push rdx
    push rdi

    call fs_find
    cmp rax, -1
    jne .found
    xor rax, rax
    jmp .out

.found:
    mov rcx, rax
    imul rax, FS_ENTRY_SIZE
    lea rbx, [dir_buffer + rax]
    mov edx, [rbx+16]

    mov rax, rcx
    add rax, FS_DATA_LBA
    mov rbx, rax
    mov rdi, file_buffer
    call ata_read_sector

    cmp rdx, FS_MAX_DATA
    jb .term
    mov rdx, FS_MAX_DATA-1
.term:
    mov byte [file_buffer + rdx], 0

    mov rsi, file_buffer
    call print_string
    call print_newline

    mov rax, 1
.out:
    pop rdi
    pop rdx
    pop rcx
    pop rbx
    ret ; Добавлен пропущенный ret для fs_cat

fs_delete:
    push rbx
    push rcx
    push rdi

    call fs_find
    cmp rax, -1
    je .notfound

    mov rcx, rax
    imul rax, FS_ENTRY_SIZE
    lea rbx, [dir_buffer + rax]
    mov byte [rbx+20], 0

    mov rbx, FS_DIR_LBA
    mov rsi, dir_buffer
    call ata_write_sector

    mov rax, 1
    jmp .out
.notfound:
    xor rax, rax
.out:
    pop rdi
    pop rcx
    pop rbx
    ret