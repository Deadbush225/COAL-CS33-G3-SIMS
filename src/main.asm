; Skeleton for a DOS assembly program
.model small
.stack 100h
.data
    message db "Hello, World!$"

.code
main proc
    ; Initialize the data segment
    mov ax, @data
    mov ds, ax
    ; End initialization

    mov ah, 09h
    lea dx, message
    int 21h

exit:
    ; Exit the program
    mov ah, 4Ch
    int 21h
main endp
end main