[BITS 16]
[ORG 0x7E00]


stage2_start:
    mov si, msg_stage2
    call print16

    call load_kernel
    call switch_to_pm

    ; should never reach here
    cli
    hlt


load_kernel:
    mov ah, 0x02        ; BIOS read sectors
    mov al, 20          ; read 20 sectors
    mov ch, 0           ; cylinder 0
    mov cl, 7           ; sector 7 onward (after stage1 + stage2)
    mov dh, 0           ; head 0
    mov bx, 0x8000      ; load kernel here
    int 0x13
    jc disk_error
    ret


; Print routine (16-bit)
print16:
.loop:
    lodsb               ; load byte from SI into AL
    cmp al, 0
    je .done
    mov ah, 0x0E
    int 0x10
    jmp .loop
.done:
    ret


disk_error:
    mov si, msg_disk_err
    call print16
    cli
    hlt

; GDT Global Descriptor Table

; GDTR Offset + 0	Null

gdt_start:

; 0x0000 - Null Descriptor
    dq 0

; 0x0008 - Kernel Mode Code Segment
    dw 0xFFFF           ; limit low
    dw 0x0000           ; base low
    db 0x00             ; base mid
    db 0x9A             ; access byte
    db 0xCF             ; flags + limit high
    db 0x00             ; base high

; 0x0010 - Kernel Mode Data Segment
    dw 0xFFFF
    dw 0x0000
    db 0x00
    db 0x92             ; access byte
    db 0xCF
    db 0x00

; 0x0018 - User Mode Code Segment
    dw 0xFFFF
    dw 0x0000
    db 0x00
    db 0xFA             ; access byte (ring 3)
    db 0xCF
    db 0x00

; 0x0020 - User Mode Data Segment
    dw 0xFFFF
    dw 0x0000
    db 0x00
    db 0xF2             ; access byte (ring 3)
    db 0xCF
    db 0x00

; 0x0028 - Task State Segment (base filled in by kernel at runtime)
    dw 0x0000           ; limit low
    dw 0x0000           ; base low
    db 0x00             ; base mid
    db 0x89             ; access byte
    db 0x00             ; flags + limit high
    db 0x00             ; base high

gdt_end:


gdt_descriptor:
    dw gdt_end - gdt_start - 1
    dd gdt_start

; segment selectors
CODE_SEG equ 0x08
DATA_SEG equ 0x10


switch_to_pm:
    cli                     ; disable interrupts
    lgdt [gdt_descriptor]   ; load GDT register with start address of Global Descriptor Table

    mov eax, cr0        
    or eax, 0x1             ; set PE bit
    mov cr0, eax

    jmp CODE_SEG:init_pm    ; far jump flushes pipeline


[BITS 32]
init_pm:
    mov ax, DATA_SEG
    mov ds, ax
    mov ss, ax
    mov es, ax
    mov fs, ax
    mov gs, ax

    mov ebp, 0x90000        ; stack up here, well away from kernel
    mov esp, ebp

    call clear_bss
    call 0x8000             ; jump to kernel

    ; kernel should never return, but just in case
    cli
.hang:
    hlt
    jmp .hang

clear_bss:
    mov edi, 0x9000
    mov ecx, 0x1000     ; 4KB
    xor eax, eax
    rep stosd
    ret

[BITS 16]
msg_stage2   db 'Stage 2 OK - entering protected mode...', 13, 10, 0
msg_disk_err db 'Stage 2 disk error!', 13, 10, 0