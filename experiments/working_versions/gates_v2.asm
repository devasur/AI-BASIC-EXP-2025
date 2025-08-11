; Gates-BASIC v2.0 - Fixed version
; Working PRINT command with proper string handling

section .data
    ready_msg   db "Ok", 10, 0
    error_msg   db "?SYNTAX ERROR", 10, 0
    newline     db 10, 0

section .bss
    input_buf   resb 80
    
section .text
    global _start

_start:
    call print_ready
    
main_loop:
    ; Read input
    call read_line
    test rax, rax
    jz main_loop
    
    ; Simple command recognition
    mov rsi, input_buf
    
    ; Skip leading whitespace
    call skip_space
    
    ; Check for PRINT (case insensitive)
    call check_print
    test al, al
    jnz do_print
    
    ; Check for END
    call check_end  
    test al, al
    jnz do_end
    
    ; Check for line number (digit)
    mov al, [rsi]
    cmp al, '0'
    jl unknown_cmd
    cmp al, '9'
    jle program_line
    
unknown_cmd:
    call print_error
    jmp main_loop
    
program_line:
    call print_ready
    jmp main_loop
    
do_print:
    call cmd_print
    jmp main_loop
    
do_end:
    mov rax, 60
    xor rdi, rdi
    syscall

; Read line with EOF handling
read_line:
    mov rax, 0
    mov rdi, 0  
    mov rsi, input_buf
    mov rdx, 79
    syscall
    
    test rax, rax
    jle exit_program
    
    ; Remove newline
    mov rdi, input_buf
    add rdi, rax
    dec rdi
    cmp byte [rdi], 10
    jne .done
    mov byte [rdi], 0
    dec rax
    
.done:
    ret

exit_program:
    mov rax, 60
    xor rdi, rdi
    syscall

; Skip whitespace
skip_space:
.loop:
    lodsb
    cmp al, ' '
    je .loop
    cmp al, 9
    je .loop
    dec rsi
    ret

; Check for PRINT command
check_print:
    push rsi
    
    ; Check P/p
    lodsb
    cmp al, 'P'
    je .check_r
    cmp al, 'p'
    jne .no_match
    
.check_r:
    lodsb
    cmp al, 'R'
    je .check_i
    cmp al, 'r'
    jne .no_match
    
.check_i:
    lodsb
    cmp al, 'I'
    je .check_n
    cmp al, 'i'
    jne .no_match
    
.check_n:
    lodsb
    cmp al, 'N'
    je .check_t
    cmp al, 'n'
    jne .no_match
    
.check_t:
    lodsb
    cmp al, 'T'
    je .match
    cmp al, 't'
    jne .no_match
    
.match:
    pop rax         ; Discard saved rsi
    mov al, 1       ; Match found
    ret
    
.no_match:
    pop rsi         ; Restore rsi
    xor al, al      ; No match
    ret

; Check for END command
check_end:
    push rsi
    
    ; Check E/e
    lodsb
    cmp al, 'E'
    je .check_n
    cmp al, 'e'
    jne .no_match
    
.check_n:
    lodsb
    cmp al, 'N'
    je .check_d
    cmp al, 'n'
    jne .no_match
    
.check_d:
    lodsb
    cmp al, 'D'
    je .match
    cmp al, 'd'
    jne .no_match
    
.match:
    pop rax
    mov al, 1
    ret
    
.no_match:
    pop rsi
    xor al, al
    ret

; PRINT command implementation
cmd_print:
    ; Skip whitespace after PRINT
    call skip_space
    
    ; Check if empty
    cmp byte [rsi], 0
    je .print_newline_only
    
    ; Check for string literal
    cmp byte [rsi], '"'
    je .print_string
    
    ; For now, print rest of line literally
    call print_line
    call print_newline
    ret
    
.print_string:
    inc rsi                 ; Skip opening quote
    
    ; Print characters until closing quote or end
.str_loop:
    lodsb
    test al, al
    jz .string_done
    cmp al, '"'
    je .string_done
    
    ; Print single character
    push rax
    push rsi
    dec rsp                 ; Make room for char
    mov [rsp], al
    
    mov rax, 1              ; sys_write
    mov rdi, 1              ; stdout
    mov rsi, rsp            ; char on stack
    mov rdx, 1              ; 1 byte
    syscall
    
    inc rsp                 ; Clean up stack
    pop rsi
    pop rax
    jmp .str_loop
    
.string_done:
    call print_newline
    ret
    
.print_newline_only:
    call print_newline
    ret

; Print rest of line
print_line:
    ; Calculate length
    push rsi
    xor rcx, rcx
.len_loop:
    cmp byte [rsi + rcx], 0
    je .do_print
    inc rcx
    jmp .len_loop
    
.do_print:
    pop rsi
    test rcx, rcx
    jz .done
    
    mov rax, 1
    mov rdi, 1
    mov rdx, rcx
    syscall
    
.done:
    ret

; Utility print functions
print_ready:
    mov rax, 1
    mov rdi, 1
    mov rsi, ready_msg
    mov rdx, 3
    syscall
    ret

print_error:
    mov rax, 1
    mov rdi, 1
    mov rsi, error_msg
    mov rdx, 15
    syscall
    ret

print_newline:
    mov rax, 1
    mov rdi, 1
    mov rsi, newline
    mov rdx, 1
    syscall
    ret