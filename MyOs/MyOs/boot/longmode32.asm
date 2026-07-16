[BITS 32]

PML4_ADDR equ 0x1000
PDPT_ADDR equ 0x2000
PD_ADDR   equ 0x3000

setup_long_mode:

    mov edi, PML4_ADDR
    mov ecx, 4096/4
    xor eax, eax
    rep stosd

    mov edi, PDPT_ADDR
    mov ecx, 4096/4
    xor eax, eax
    rep stosd

    mov edi, PD_ADDR
    mov ecx, 4096/4
    xor eax, eax
    rep stosd

    mov dword [PML4_ADDR], PDPT_ADDR | 0x3
    mov dword [PDPT_ADDR], PD_ADDR | 0x3

    mov edi, PD_ADDR
    mov eax, 0x83
    mov ecx, 8

.fill_pd:
    mov [edi], eax
    add eax, 0x200000
    add edi, 8
    loop .fill_pd

    mov eax, PML4_ADDR
    mov cr3, eax

    mov eax, cr4
    or eax, 1 << 5
    mov cr4, eax

    mov ecx, 0xC0000080
    rdmsr
    or eax, 1 << 8
    wrmsr

    mov eax, cr0
    or eax, 1 << 31
    mov cr0, eax

    jmp CODE64_SEG:long_mode_start