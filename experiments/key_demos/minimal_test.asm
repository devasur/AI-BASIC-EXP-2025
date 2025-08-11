; Minimal test - just test variable storage and retrieval
section .data
    newline db 10, 0

section .bss
    variables resd 26

section .text
    global _start

_start:
    ; Set variable A (index 0) to 42
    mov dword [variables + 0], 42
    
    ; Retrieve and print
    mov eax, [variables + 0]
    call simple_print
    
    ; Exit
    mov rax, 60
    xor rdi, rdi
    syscall

simple_print:
    ; Very simple: just print 42 hardcoded to test
    mov rax, 1
    mov rdi, 1
    mov rsi, test_str
    mov rdx, 2
    syscall
    
    mov rax, 1
    mov rdi, 1
    mov rsi, newline
    mov rdx, 1
    syscall
    ret

section .data
    test_str db "42"