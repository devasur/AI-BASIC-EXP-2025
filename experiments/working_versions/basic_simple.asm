; Simple BASIC Interpreter in NASM x86-64
; Minimal version that actually works

global _start

section .data
    prompt      db "> ", 0
    prompt_len  equ $ - prompt
    
    ready_msg   db "BASIC v1.0 Ready", 10
    ready_len   equ $ - ready_msg
    
    newline     db 10
    
    error_msg   db "ERROR", 10
    error_len   equ $ - error_msg
    
    ok_msg      db "OK", 10
    ok_len      equ $ - ok_msg

section .bss
    input_buffer    resb 256
    input_len       resq 1

section .text

_start:
    ; Print ready message
    mov rax, 1              ; sys_write
    mov rdi, 1              ; stdout
    mov rsi, ready_msg
    mov rdx, ready_len
    syscall
    
main_loop:
    ; Print prompt
    mov rax, 1              ; sys_write
    mov rdi, 1              ; stdout
    mov rsi, prompt
    mov rdx, prompt_len
    syscall
    
    ; Read input
    mov rax, 0              ; sys_read
    mov rdi, 0              ; stdin
    mov rsi, input_buffer
    mov rdx, 256
    syscall
    
    ; Save input length
    mov [input_len], rax
    
    ; Check for empty line (just newline)
    cmp rax, 1
    jle main_loop
    
    ; Remove newline from end
    mov rbx, input_buffer
    add rbx, rax
    dec rbx
    mov byte [rbx], 0
    dec qword [input_len]
    
    ; Check first 5 characters for "PRINT"
    mov rsi, input_buffer
    cmp byte [rsi], 'P'
    jne .check_exit
    cmp byte [rsi+1], 'R'
    jne .check_exit
    cmp byte [rsi+2], 'I'
    jne .check_exit
    cmp byte [rsi+3], 'N'
    jne .check_exit
    cmp byte [rsi+4], 'T'
    jne .check_exit
    
    ; Handle PRINT command
    ; Skip "PRINT " (6 characters)
    add rsi, 6
    
    ; Check if it's a string (starts with quote)
    cmp byte [rsi], '"'
    jne .print_error
    
    ; Skip opening quote
    inc rsi
    
    ; Find closing quote and calculate length
    mov rdi, rsi
    xor rcx, rcx
.find_quote:
    cmp byte [rdi], '"'
    je .found_quote
    cmp byte [rdi], 0
    je .print_error
    inc rdi
    inc rcx
    jmp .find_quote
    
.found_quote:
    ; Print the string
    mov rax, 1              ; sys_write
    mov rdi, 1              ; stdout
    mov rdx, rcx            ; length
    syscall
    
    ; Print newline
    mov rax, 1
    mov rdi, 1
    mov rsi, newline
    mov rdx, 1
    syscall
    
    jmp main_loop
    
.check_exit:
    ; Check for "EXIT" or "END"
    mov rsi, input_buffer
    cmp byte [rsi], 'E'
    jne .check_list
    cmp byte [rsi+1], 'X'
    jne .check_end
    cmp byte [rsi+2], 'I'
    jne .check_end
    cmp byte [rsi+3], 'T'
    je exit_program
    
.check_end:
    cmp byte [rsi+1], 'N'
    jne .check_list
    cmp byte [rsi+2], 'D'
    je exit_program
    
.check_list:
    ; Check for "LIST"
    mov rsi, input_buffer
    cmp byte [rsi], 'L'
    jne .check_cls
    cmp byte [rsi+1], 'I'
    jne .check_cls
    cmp byte [rsi+2], 'S'
    jne .check_cls
    cmp byte [rsi+3], 'T'
    jne .check_cls
    
    ; For now, just print OK
    mov rax, 1
    mov rdi, 1
    mov rsi, ok_msg
    mov rdx, ok_len
    syscall
    jmp main_loop
    
.check_cls:
    ; Check for "CLS"
    mov rsi, input_buffer
    cmp byte [rsi], 'C'
    jne .unknown_command
    cmp byte [rsi+1], 'L'
    jne .unknown_command
    cmp byte [rsi+2], 'S'
    jne .unknown_command
    
    ; Clear screen using ANSI escape codes
    mov rax, 1
    mov rdi, 1
    mov rsi, cls_seq
    mov rdx, cls_len
    syscall
    jmp main_loop
    
.unknown_command:
    ; Check if line starts with a number (program line)
    mov rsi, input_buffer
    mov al, [rsi]
    cmp al, '0'
    jl .print_error
    cmp al, '9'
    jg .print_error
    
    ; It's a program line, just say OK
    mov rax, 1
    mov rdi, 1
    mov rsi, ok_msg
    mov rdx, ok_len
    syscall
    jmp main_loop
    
.print_error:
    mov rax, 1
    mov rdi, 1
    mov rsi, error_msg
    mov rdx, error_len
    syscall
    jmp main_loop

exit_program:
    mov rax, 60             ; sys_exit
    xor rdi, rdi            ; exit code 0
    syscall

section .data
    cls_seq     db 27, "[2J", 27, "[H"
    cls_len     equ $ - cls_seq