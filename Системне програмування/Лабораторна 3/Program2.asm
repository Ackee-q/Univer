; ==============================================================================
; Лабораторна 3. Програма 2 (самостійно)
; Обчислення факторіалу числа 5 (5!)
; ==============================================================================
.386
.model flat, c      ; Use C naming convention
.stack 4096
includelib msvcrtd
includelib oldnames
includelib legacy_stdio_definitions.lib ; For scanf, printf, ...

.data
    pfstr_fact db "Factorial of 5 (5!) = %d", 0dh, 0ah, 0 ; Format string for printf
    fact       DWORD ?  ; Variable to store the factorial

.code
extrn printf:near

main proc
    mov eax, 1          ; Початковий результат множення (eax = 1)
    mov ecx, 1          ; Початкове значення лічильника (ecx = 1)

calc_fact:
    imul eax, ecx       ; Множимо попередній результат на поточне число (eax = eax * ecx)
    inc  ecx            ; Збільшуємо лічильник на 1
    cmp  ecx, 6         ; Перевіряємо, чи досяг лічильник 6 (кінцеве значення для 5!)
    jl   calc_fact      ; Якщо менше 6, продовжуємо цикл

    ; Після завершення циклу результат у EAX
    mov fact, eax       ; Зберігаємо результат у змінну fact

    ; Виведення результату на екран
    push eax            ; Передаємо значення факторіалу як аргумент
    push offset pfstr_fact ; Передаємо адресу форматованого рядка
    call printf
    add  esp, 8         ; Очищуємо стек після виклику

    xor eax, eax        ; Вихід з програми (eax = 0)
    ret
main endp

end