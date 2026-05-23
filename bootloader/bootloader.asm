loop:
    jmp loop


times 510-($-$$) db 0    ; pads 508 bytes
dw 0xAA55                ; 2 bytes = 512 total

