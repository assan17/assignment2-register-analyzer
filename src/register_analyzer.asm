; Serikbek Assanali, IT2607, Intro to Assembly
; Assignment 2

section .data
    value_a     dq 100
    value_b     dq 250
    value_c     dq 500
    byte_data   db 0x3A
    word_data   dw 0x1234
    numbers     dq 10, 20, 30, 40, 50
    bit_a       db 0x3C
    bit_b       db 0x0F

section .bss
    first_direct    resq 1
    first_indirect  resq 1
    third_indexed   resq 1
    second_elem     resq 1
    third_elem      resq 1
    fifth_elem      resq 1
    and_result      resb 1
    or_result       resb 1
    xor_result      resb 1
    not_result      resb 1

section .text
global main
main:
    ; Register Assignment
    mov rax, [value_a]
    mov rbx, [value_b]
    mov rcx, [value_c]
    mov al, [byte_data]
    mov dx, [word_data]

    ; Register Relationships
    mov rax, 0x123456789ABCDEF0
    mov al, 0x55
    mov ax, 0x1122
    mov eax, 0xAABBCCDD             ; clears upper 32 bits of rax

    ; Register and Immediate Addressing
    mov rax, rbx
    mov rcx, 100
    mov rdx, 0x1234

    ; Direct Memory Addressing
    mov rax, [numbers]
    mov [first_direct], rax

    ; Register Indirect Addressing
    lea rbx, [rel numbers]
    mov rax, [rbx]
    mov [first_indirect], rax

    ; Based-Indexed Addressing
    mov rcx, 2
    mov rax, [rbx + rcx*8]
    mov [third_indexed], rax

    ; Displacement and Indexed Addressing
    mov rax, [rbx + 8]
    mov [second_elem], rax
    mov rcx, 1
    mov rax, [rbx + rcx*8 + 8]
    mov [third_elem], rax
    mov rcx, 2
    mov rax, [rbx + rcx*8 + 16]
    mov [fifth_elem], rax

    ; Zero Flag (ZF)
    mov rax, 25
    sub rax, 25

    ; Carry Flag (CF),Sign Flag (SF)
    mov ax, 3
    sub ax, 5

    ; Overflow Flag (OF)
    mov al, 127
    add al, 1

    ; and
    mov al, [bit_a]
    and al, [bit_b]
    mov [and_result], al

    ; or
    mov al, [bit_a]
    or al, [bit_b]
    mov [or_result], al

    ; xor
    mov al, [bit_a]
    xor al, [bit_b]
    mov [xor_result], al

    ; not
    mov al, [bit_a]
    not al
    mov [not_result], al

    xor rax, rax
    ret