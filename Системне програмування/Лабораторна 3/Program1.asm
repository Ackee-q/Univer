; ==============================================================================
; Лабораторна 3. Програма 1 (з посібника)
; Обчислення суми цілих чисел від 1 до 10
; ==============================================================================
.386
.model flat, c      ; Use C naming convention
.stack 4096
includelib msvcrtd
includelib oldnames
includelib legacy_stdio_definitions.lib ; For scanf, printf, ...

.data
    pfstr_sum db "Sum from 1 to 10 = %d", 0dh, 0ah, 0 ; Format string for printf
    sum       DWORD ?   ; Variable to store the sum

.code
extrn printf:near

main proc
    mov eax, 0          ; Initialize register for sum (eax = 0)
    mov ecx, 1          ; Initial value of counter (ecx = 1)

calc_sum:
    add eax, ecx        ; Add current counter value to sum
    inc ecx             ; Increment counter by 1
    cmp ecx, 11         ; Check if counter has reached 11 (end value)
    jl  calc_sum        ; If less than 11, continue loop

    ; After loop completion, result is in EAX
    mov sum, eax        ; Store result in variable sum

    ; Print result to the screen
    push eax            ; Pass sum value as argument
    push offset pfstr_sum ; Pass address of the string
    call printf
    add  esp, 8         ; Clean up the stack after call

    xor eax, eax        ; Exit program (eax = 0)
    ret
main endp

end