[BITS 16]
[ORG 0x7C00]

start:
    mov [BootDrive], dl

    xor ax, ax
    mov ds, ax
    mov es, ax

    ; Загружаем stage2 в память по адресу 0x7E00
    mov ah, 0x02        ; Функция BIOS: чтение секторов
 mov al, 50             ; читаем ровно столько, сколько зарезервировано
    mov ch, 0           ; Цилиндр 0
    mov cl, 2           ; Сектор 2
    mov dh, 0           ; Головка 0
    mov dl, [BootDrive] 

    mov bx, 0x7E00      
    int 0x13

    jc disk_error       

    ; к stage2
    jmp 0x0000:0x7E00

disk_error:
    mov si, error

.print:
    lodsb
    or al, al
    jz $

    mov ah, 0x0E
    int 0x10
    jmp .print

BootDrive db 0
error db "Disk Read Error!",0

times 510-($-$$) db 0
dw 0xAA55