; Test just number conversion and printing
section .data
    newline db 10, 0
    
section .bss
    num_buffer times 12 db 0
    variables resd 26
    
section .text
    global _start

_start:
    ; Set variable A = 42
    mov dword [variables], 42
    
    ; Get it back  
    mov eax, [variables]
    
    ; Convert and print
    call number_to_string
    call print_string_from_buffer
    call print_newline
    
    ; Exit
    mov rax, 60
    xor rdi, rdi
    syscall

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

print_string_from_buffer:
    ; Find length
    mov rsi, num_buffer
    xor rcx, rcx
    
.len_loop:
    cmp byte [rsi + rcx], 0
    je .print
    inc rcx
    jmp .len_loop
    
.print:
    test rcx, rcx
    jz .done
    mov rax, 1
    mov rdi, 1
    mov rsi, num_buffer
    mov rdx, rcx
    syscall
.done:
    ret

print_newline:
    mov rax, 1
    mov rdi, 1
    mov rsi, newline
    mov rdx, 1
    syscall
    ret