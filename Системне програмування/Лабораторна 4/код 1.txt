; ==============================================================================
; Лабораторна 4. Програма 1 (Лістинг 4.1)
; Розрахунок 9 чисел Фібоначчі
; ==============================================================================
.386
.model flat, stdcall
.stack 4096
ExitProcess proto, dwExitCode:dword

.data
TotalFib DWORD ?    ; Змінна для збереження поточного числа Фібоначчі

.code
main proc

    mov ecx, 8          ; Кількість ітерацій циклу (для розрахунку до Fib(9))
    mov eax, 0          ; Початкова ініціалізація акумулятора
    mov edx, 1          ; Fib(1) = 1
    mov ebx, 0          ; Fib(0) = 0
    mov TotalFib, edx   ; Записуємо перше значення Fib(1) = 1 у TotalFib

    L1:
        mov eax, ebx        ; Завантажуємо Fib(i-2) у регістр EAX
        add eax, edx        ; Додаємо Fib(i-1): EAX = Fib(i-2) + Fib(i-1)
        mov TotalFib, eax   ; Зберігаємо поточне число Fib(i) у змінну TotalFib
        mov ebx, edx        ; Оновлюємо Fib(i-2) = попереднє Fib(i-1)
        mov edx, eax        ; Оновлюємо Fib(i-1) = поточне Fib(i)

        loop L1             ; Зменшуємо ECX на 1 та повторюємо цикл, поки ECX != 0

    invoke ExitProcess, 0   ; Завершення програми

main endp
end main