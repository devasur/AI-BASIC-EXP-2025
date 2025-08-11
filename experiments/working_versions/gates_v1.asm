; Gates-BASIC v1.0 - Incremental Build
; Step 1: Core tokenizer and immediate mode PRINT

section .data
    ; System messages
    ready_msg   db "Ok", 10, 0
    error_msg   db "?SYNTAX ERROR", 10, 0
    
    ; Tokens (fixed width for easy comparison)
    tok_print   db "PRINT", 0, 0, 0    ; 8 bytes total
    tok_let     db "LET", 0, 0, 0, 0, 0
    tok_end     db "END", 0, 0, 0, 0, 0
    
section .bss
    input_buf   resb 80         ; Input line
    token_buf   resb 16         ; Current token
    arg_buf     resb 64         ; Arguments after command

section .text
    global _start

_start:
    call print_ready
    
main_loop:
    ; Read input
    call read_line
    test rax, rax
    jz main_loop               ; Empty line
    
    ; Parse into token and args
    call parse_input
    
    ; Handle immediate commands only for now
    call handle_immediate
    
    jmp main_loop

; Read line from stdin with proper EOF handling
read_line:
    mov rax, 0                 ; sys_read
    mov rdi, 0                 ; stdin
    mov rsi, input_buf
    mov rdx, 79                ; Leave room for null
    syscall
    
    test rax, rax
    jle .eof                   ; EOF or error
    
    ; Find and remove newline
    mov rdi, input_buf
    add rdi, rax
    dec rdi
    cmp byte [rdi], 10
    jne .add_null
    mov byte [rdi], 0          ; Replace newline with null
    dec rax
    ret
    
.add_null:
    inc rdi
    mov byte [rdi], 0
    ret
    
.eof:
    mov rax, 60                ; sys_exit
    xor rdi, rdi
    syscall

; Parse input into token and arguments
parse_input:
    ; Clear buffers
    call clear_buffers
    
    mov rsi, input_buf
    
    ; Skip leading whitespace
    call skip_space
    
    ; Copy first token (command)
    mov rdi, token_buf
.token_loop:
    lodsb
    test al, al
    jz .token_done
    cmp al, ' '
    je .token_done
    cmp al, 9                  ; tab
    je .token_done
    
    ; Convert to uppercase
    cmp al, 'a'
    jl .store_token
    cmp al, 'z'
    jg .store_token
    sub al, 32                 ; to uppercase
    
.store_token:
    stosb
    jmp .token_loop
    
.token_done:
    mov byte [rdi], 0          ; null terminate
    
    ; Skip whitespace before args
    call skip_space
    
    ; Copy rest as arguments
    mov rdi, arg_buf
.arg_loop:
    lodsb
    test al, al
    jz .parse_done
    stosb
    jmp .arg_loop
    
.parse_done:
    mov byte [rdi], 0
    ret

; Handle immediate mode commands
handle_immediate:
    ; Check if line starts with digit (program line - skip for now)
    mov al, [input_buf]
    cmp al, '0'
    jl .check_commands
    cmp al, '9'
    jle .program_line
    
.check_commands:
    ; Check PRINT
    mov rdi, token_buf
    mov rsi, tok_print
    call str_equal
    test al, al
    jnz .do_print
    
    ; Check END
    mov rdi, token_buf
    mov rsi, tok_end
    call str_equal
    test al, al
    jnz .do_end
    
    ; Unknown command
    call print_error
    ret
    
.program_line:
    ; For now, just acknowledge program lines
    call print_ready
    ret
    
.do_print:
    call cmd_print
    ret
    
.do_end:
    mov rax, 60
    xor rdi, rdi
    syscall

; PRINT command implementation
cmd_print:
    mov rsi, arg_buf
    
    ; Skip leading whitespace
    call skip_space
    
    ; Check if empty (just PRINT)
    cmp byte [rsi], 0
    je .print_newline
    
    ; Check if string literal
    cmp byte [rsi], '"'
    je .print_string
    
    ; For now, just print what's there literally
    mov rdi, rsi
    call print_str
    call print_newline
    ret
    
.print_string:
    inc rsi                    ; Skip opening quote
    
    ; Print until closing quote or end
.str_loop:
    lodsb
    test al, al
    jz .str_done
    cmp al, '"'
    je .str_done
    
    ; Print single character
    mov [token_buf], al
    mov rax, 1
    mov rdi, 1
    mov rsi, token_buf
    mov rdx, 1
    syscall
    jmp .str_loop
    
.str_done:
    call print_newline
    ret
    
.print_newline:
    mov rax, 1
    mov rdi, 1
    mov rsi, ready_msg + 2     ; Just the newline from "Ok\n"
    mov rdx, 1
    syscall
    ret

; Utility functions

clear_buffers:
    ; Clear token buffer
    mov rdi, token_buf
    mov rcx, 16
    xor al, al
    rep stosb
    
    ; Clear arg buffer
    mov rdi, arg_buf
    mov rcx, 64
    rep stosb
    ret

skip_space:
.loop:
    lodsb
    cmp al, ' '
    je .loop
    cmp al, 9                  ; tab
    je .loop
    dec rsi                    ; back up
    ret

; String equality check
str_equal:
    push rdi
    push rsi
    
.cmp_loop:
    mov al, [rdi]
    mov bl, [rsi]
    cmp al, bl
    jne .not_equal
    test al, al
    jz .equal
    inc rdi
    inc rsi
    jmp .cmp_loop
    
.equal:
    mov al, 1
    jmp .done
    
.not_equal:
    xor al, al
    
.done:
    pop rsi
    pop rdi
    ret

; Print null-terminated string
print_str:
    ; Calculate length
    push rdi
    xor rcx, rcx
.len_loop:
    cmp byte [rdi], 0
    je .do_print
    inc rdi
    inc rcx
    jmp .len_loop
    
.do_print:
    pop rsi                    ; String pointer
    mov rax, 1                 ; sys_write
    mov rdi, 1                 ; stdout
    mov rdx, rcx               ; length
    syscall
    ret

print_ready:
    mov rax, 1
    mov rdi, 1
    mov rsi, ready_msg
    mov rdx, 3                 ; "Ok\n"
    syscall
    ret

print_error:
    mov rax, 1
    mov rdi, 1
    mov rsi, error_msg
    mov rdx, 15                ; "?SYNTAX ERROR\n"
    syscall
    ret

print_newline:
    mov rax, 1
    mov rdi, 1
    mov rsi, ready_msg + 2     ; Just newline
    mov rdx, 1
    syscall
    ret