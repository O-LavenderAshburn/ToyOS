; qemu-system-x86_64 -drive format=raw,file=bootloader.bin -nographic


[BITS 16]
[ORG 0x7C00]

start:
    ;zero args  
    xor ax, ax
    mov ds, ax
    mov es, ax
    
    ; point SI to string
    mov si, message 


.loop: 
    lodsb
    cmp al,0
    je done
    mov ah,0x0E
    int 0x10
    jmp .loop

done:
    cli                 ; disable interrupts

.hang:
    hlt
    jmp .hang  

loop:
    jmp loop


message db 13, 10, 'Hello world', 13, 10, 0


times 510-($-$$) db 0    ; pads 508 bytes
dw 0xAA55                ; 2 bytes = 512 total
