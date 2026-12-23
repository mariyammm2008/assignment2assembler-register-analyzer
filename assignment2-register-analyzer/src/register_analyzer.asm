section .text
global main
    ; for correct debugging
    ; ============================================================
; Register and Memory Operations Analyzer
; NASM x86-64, built and debugged in SASM
; Lines marked [BP n] are breakpoint locations.
; ============================================================
default rel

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
    ; addressing mode results
    direct_value    resq 1
    indirect_value  resq 1
    indexed_value   resq 1
    second_value    resq 1
    third_value     resq 1
    fifth_value     resq 1

    ; flag experiment results
    zf_result       resq 1
    cf_result       resw 1
    of_result       resb 1

    ; bitwise results
    and_result      resb 1
    or_result       resb 1
    xor_result      resb 1
    not_result      resb 1

section .text
global main

main: ; for correct debugging                ; for correct debugging in SASM
    push rbx                    ; RBX is callee-saved; RSP decreases by 8

; ------------------------------------------------------------
; 1. Register assignment
; ------------------------------------------------------------
    mov rax, [value_a]          ; RAX = 100 (0x64)
    mov rbx, [value_b]          ; RBX = 250 (0xFA)
    mov rcx, [value_c]          ; RCX = 500 (0x1F4)
    nop                         ; [BP 1] check RAX before AL is overwritten
    mov al, [byte_data]         ; AL = 0x3A, replaces the low byte of RAX
    mov dx, [word_data]         ; DX = 0x1234
    nop                         ; [BP 2] RAX = 0x3A, DX = 0x1234

; ------------------------------------------------------------
; 1. Register relationships: RAX / EAX / AX / AH / AL
; ------------------------------------------------------------
    mov rax, 0x123456789ABCDEF0
    nop                         ; [BP 3] initial value

    mov al, 0x55                ; changes bits 0-7 only
    nop                         ; [BP 4] RAX = 0x123456789ABCDE55

    mov ax, 0x1122              ; changes bits 0-15 only
    nop                         ; [BP 5] RAX = 0x123456789ABC1122

    mov eax, 0xAABBCCDD         ; writes bits 0-31, zeroes bits 32-63
    nop                         ; [BP 6] RAX = 0x00000000AABBCCDD

; RBX / EBX / BX / BH / BL
    mov rbx, 0x1111111111111111
    mov bl, 0x22                ; RBX = 0x1111111111111122
    mov bh, 0x33                ; RBX = 0x1111111111113322
    nop                         ; [BP 7]

; RCX / ECX / CX / CH / CL
    mov rcx, 0x1111111111111111
    mov cx, 0x4455              ; RCX = 0x1111111111114455
    nop                         ; [BP 8]

; RDX / EDX / DX / DH / DL
    mov rdx, 0x1111111111111111
    mov edx, 0x66778899         ; RDX = 0x0000000066778899
    nop                         ; [BP 9]

; ------------------------------------------------------------
; 2A. Register and immediate addressing (destination, source)
; ------------------------------------------------------------
    mov rax, rbx                ; register operand -> RAX
    mov rcx, 100                ; immediate operand -> RCX
    mov rdx, 0x1234             ; immediate operand -> RDX
    nop                         ; [BP 10]

; ------------------------------------------------------------
; 2B. Memory addressing
; ------------------------------------------------------------
    ; direct: address is the label itself
    mov rax, [numbers]                  ; 10
    mov [direct_value], rax

    ; register indirect: address is held in RBX
    lea rbx, [numbers]
    mov rax, [rbx]                      ; 10
    mov [indirect_value], rax

    ; based-indexed: RBX + RCX * 8
    mov rcx, 2
    mov rax, [rbx + rcx*8]              ; numbers[2] = 30
    mov [indexed_value], rax

    ; base + displacement: RBX + 8
    mov rax, [rbx + 8]                  ; numbers[1] = 20
    mov [second_value], rax

    ; base + index * scale: RBX + 2 * 8
    mov rax, [rbx + rcx*8]              ; numbers[2] = 30
    mov [third_value], rax

    ; base + index * scale + displacement: RBX + 2 * 8 + 16
    mov rax, [rbx + rcx*8 + 16]         ; numbers[4] = 50
    mov [fifth_value], rax
    nop                                 ; [BP 11] check memory

; ------------------------------------------------------------
; 3. Processor flags
; Inspect flags at the NOP, before another instruction changes them.
; ------------------------------------------------------------
    ; Zero Flag
    mov rax, 25
    sub rax, 25
    nop                         ; [BP 12] ZF=1 CF=0 SF=0 OF=0
    mov [zf_result], rax

    ; Carry Flag and Sign Flag
    mov ax, 3
    sub ax, 5
    nop                         ; [BP 13] AX=0xFFFE ZF=0 CF=1 SF=1 OF=0
    mov [cf_result], ax

    ; Overflow Flag
    mov al, 127
    add al, 1
    nop                         ; [BP 14] AL=0x80 ZF=0 CF=0 SF=1 OF=1
    mov [of_result], al

; ------------------------------------------------------------
; 4. Bitwise operations
; ------------------------------------------------------------
    mov al, [bit_a]
    and al, [bit_b]
    nop                         ; [BP 15] AL = 0x0C
    mov [and_result], al

    mov al, [bit_a]
    or al, [bit_b]
    nop                         ; [BP 16] AL = 0x3F
    mov [or_result], al

    mov al, [bit_a]
    xor al, [bit_b]
    nop                         ; [BP 17] AL = 0x33
    mov [xor_result], al

    mov al, [bit_a]
    not al                      ; does not affect any flag
    nop                         ; [BP 18] AL = 0xC3
    mov [not_result], al
    nop                         ; [BP 19] check all results in memory

; ------------------------------------------------------------
; Exit
; ------------------------------------------------------------
    pop rbx                     ; restore RBX; RSP increases by 8
    xor eax, eax                ; return 0
    ret
