; Working BASIC v2 - Fixed command matching
section .data
    ready_msg   db "Ok", 10, 0
    error_msg   db "?SYNTAX ERROR", 10, 0
    newline     db 10, 0
    num_buffer  times 12 db 0

section .bss
    input_buf   resb 80
    variables   resd 26

section .text
    global _start

_start:
    ; Initialize variables
    xor eax, eax
    mov rcx, 26
    mov rdi, variables
    rep stosd
    
    call print_ready

main_loop:
    call read_line
    
    mov rsi, input_buf
    call skip_space
    
    ; Simple string matching instead of complex function
    
    ; Check LET
    cmp byte [rsi], 'L'
    jne .try_print
    cmp byte [rsi+1], 'E'
    jne .try_print  
    cmp byte [rsi+2], 'T'
    jne .try_print
    cmp byte [rsi+3], ' '
    je do_let
    cmp byte [rsi+3], 0
    je do_let
    
.try_print:
    ; Check PRINT
    cmp byte [rsi], 'P'
    jne .try_end
    cmp byte [rsi+1], 'R'
    jne .try_end
    cmp byte [rsi+2], 'I'
    jne .try_end
    cmp byte [rsi+3], 'N'
    jne .try_end
    cmp byte [rsi+4], 'T'
    jne .try_end
    ; Must be followed by space or end
    cmp byte [rsi+5], ' '
    je do_print
    cmp byte [rsi+5], 0
    je do_print
    
.try_end:
    ; Check END
    cmp byte [rsi], 'E'
    jne .error
    cmp byte [rsi+1], 'N'
    jne .error
    cmp byte [rsi+2], 'D'
    jne .error
    cmp byte [rsi+3], 0
    je do_end
    cmp byte [rsi+3], ' '
    je do_end
    
.error:
    call print_error
    jmp main_loop

do_let:
    add rsi, 3      ; Skip "LET"
    call cmd_let
    jmp main_loop

do_print:
    add rsi, 5      ; Skip "PRINT"
    call cmd_print
    jmp main_loop
    
do_end:
    mov rax, 60
    xor rdi, rdi
    syscall

; LET A = 42
cmd_let:
    call skip_space
    
    ; Get variable (A-Z)
    lodsb
    cmp al, 'A'
    jl .error
    cmp al, 'Z'
    jg .error
    
    sub al, 'A'
    movzx rbx, al
    
    call skip_space
    
    ; Expect =
    lodsb  
    cmp al, '='
    jne .error
    
    call skip_space
    call parse_number
    
    ; Store in variable
    mov [variables + rbx*4], eax
    call print_ready
    ret

.error:
    call print_error
    ret

; PRINT A or PRINT "text"  
cmd_print:
    call skip_space
    
    ; Check for string
    cmp byte [rsi], '"'
    je .print_string
    
    ; Must be variable
    lodsb
    cmp al, 'A'
    jl .error
    cmp al, 'Z'
    jg .error
    
    ; Get variable value
    sub al, 'A'
    movzx rbx, al
    mov eax, [variables + rbx*4]
    
    ; Convert to string and print
    call number_to_string
    call print_string_from_buffer
    call print_newline
    call print_ready
    ret

.print_string:
    inc rsi ; Skip "
    
.str_loop:
    lodsb
    test al, al
    jz .str_done
    cmp al, '"'
    je .str_done
    
    ; Print character directly
    push rax
    push rsi
    
    mov [num_buffer], al
    mov rax, 1
    mov rdi, 1
    mov rsi, num_buffer
    mov rdx, 1
    syscall
    
    pop rsi
    pop rax
    jmp .str_loop

.str_done:
    call print_newline
    call print_ready  
    ret

.error:
    call print_error
    ret

; Convert number in EAX to string in num_buffer
number_to_string:
    test eax, eax
    jnz .non_zero
    
    ; Handle zero
    mov byte [num_buffer], '0'
    mov byte [num_buffer+1], 0
    ret

.non_zero:
    mov rbx, 10
    xor rcx, rcx        ; digit count
    mov rdi, num_buffer + 10  ; start from end
    
.convert_loop:
    xor edx, edx
    div rbx             ; divide by 10
    add dl, '0'         ; convert remainder to ASCII
    dec rdi
    mov [rdi], dl
    inc rcx
    test eax, eax
    jnz .convert_loop
    
    ; Move string to start of buffer
    mov rsi, rdi
    mov rdi, num_buffer
    rep movsb
    mov byte [num_buffer + rcx], 0   ; null terminate
    
    ret

parse_number:
    xor eax, eax
    
.loop:
    lodsb
    cmp al, '0'
    jl .done
    cmp al, '9'
    jg .done
    
    sub al, '0'
    movzx ecx, al
    imul eax, 10
    add eax, ecx
    jmp .loop
    
.done:
    dec rsi
    ret

skip_space:
.loop:
    lodsb
    cmp al, ' '
    je .loop
    cmp al, 9
    je .loop  
    dec rsi
    ret

read_line:
    mov rax, 0
    mov rdi, 0
    mov rsi, input_buf
    mov rdx, 79
    syscall
    
    ; Check for EOF properly
    test rax, rax
    jle exit_program
    
    ; Remove newline
    mov rdi, input_buf
    add rdi, rax
    dec rdi
    cmp byte [rdi], 10
    jne .done
    mov byte [rdi], 0
    
.done:
    ret

exit_program:
    mov rax, 60
    xor rdi, rdi
    syscall

print_string_from_buffer:
    ; Find length of string in num_buffer
    mov rsi, num_buffer
    xor rcx, rcx
    
.len_loop:
    cmp byte [rsi + rcx], 0
    je .print
    inc rcx
    jmp .len_loop
    
.print:
    mov rax, 1
    mov rdi, 1
    mov rsi, num_buffer
    mov rdx, rcx
    syscall
    ret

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