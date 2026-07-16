[ORG 0x7E00]
[BITS 16]

start:
    cli

    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00

    in al, 0x92
    or al, 2
    out 0x92, al

    int 0x12
    mov [mem_kb], ax

    lgdt [gdt_descriptor]

    mov eax, cr0
    or eax, 1
    mov cr0, eax

    jmp CODE_SEG:protected_mode

mem_kb dw 0

%include "..\boot\gdt.asm"
%include "..\boot\pmode.asm"
%include "..\boot\longmode32.asm"

%include "..\drivers\screen.asm"
%include "..\drivers\keyboard.asm"
%include "..\drivers\pic.asm"

%include "..\kernel\idt.asm"
%include "..\kernel\isr.asm"
%include "..\kernel\ata.asm"
%include "..\kernel\fs.asm"
%include "..\kernel\console.asm"
%include "..\kernel\editor.asm"
%include "..\kernel\splash.asm"
%include "..\kernel\mouse.asm"
%include "..\kernel\long64.asm"

times (50*512)-($-$$) db 0
times (15*512) db 0