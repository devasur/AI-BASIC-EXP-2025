; Simpler number printing test
section .data
    newline db 10, 0

section .text
    global _start

_start:
    mov eax, 42
    call print_number
    call print_newline
    
    mov rax, 60
    xor rdi, rdi
    syscall

print_number:
    ; Convert 42 to ASCII manually for test
    mov ebx, eax
    
    ; Get tens digit
    xor edx, edx
    mov ecx, 10
    div ecx
    
    ; Print tens digit
    add al, '0'
    push rdx            ; Save remainder (ones digit)
    
    mov [temp], al
    mov rax, 1
    mov rdi, 1
    mov rsi, temp
    mov rdx, 1
    syscall
    
    ; Print ones digit
    pop rax
    add al, '0'
    mov [temp], al
    
    mov rax, 1
    mov rdi, 1
    mov rsi, temp
    mov rdx, 1
    syscall
    
    ret

print_newline:
    mov rax, 1
    mov rdi, 1
    mov rsi, newline
    mov rdx, 1
    syscall
    ret

section .bss
    temp resb 1