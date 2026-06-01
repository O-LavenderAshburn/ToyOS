; qemu-system-x86_64 -drive format=raw,file=bootloader.bin -nographic


[BITS 16]
[ORG 0x7C00]

start:
    ;zero args  
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax          ;initialize stack segment
    mov sp, 0x7C00      ;stack grows down from bootloader

    ;clear DF flag in EFLAG register, The direction flag 
    ;controls the direction of string operations.

    cld                 
    
    ; point SI to string
    mov si, message 

.loop: 
    lodsb
    cmp al,0
    je load_stage2
    mov ah,0x0E
    int 0x10
    jmp .loop


load_stage2:
    mov ah, 0x02        ; BIOS read sectors function
    mov al, 5           ; read 5 sectors (2.5KB, enough for stage 2)
    mov ch, 0           ; cylinder 0
    mov cl, 2           ; start at sector 2
    mov dh, 0           ; head 0
    mov bx, 0x7E00      ; load right after stage 1, this is where stage 2 is 
    int 0x13
    jc disk_error       ; carry = error

    jmp 0x7E00          ; jump to stage 2


disk_error:
    mov si, disk_err_msg


.err_loop:
    lodsb
    cmp al, 0
    je .hang
    mov ah, 0x0E
    int 0x10
    jmp .err_loop

.hang:
    cli
    hlt



message      db 13, 10, 'Stage 1 OK', 13, 10, 0
disk_err_msg db 'Disk error!', 13, 10, 0


times 510-($-$$) db 0    ; pads 508 bytes
dw 0xAA55                ; 2 bytes = 512 total
