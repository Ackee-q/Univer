; ==============================================================================
; Лабораторна 3. Програма 3 (з посібника)
; Пошук максимального елемента у масиві
; ==============================================================================
.386
.model flat, c      ; Use C naming convention
.stack 4096
includelib msvcrtd
includelib oldnames
includelib legacy_stdio_definitions.lib ; For scanf, printf, ...

.data
    arr       DWORD 5, 12, 17, 9, 15, 3 ; Array with 6 elements
    arr_size  DWORD 6                   ; Number of elements in the array
    pfstr_max db "Maximum element = %d", 0dh, 0ah, 0 ; Format string for printf
    max_elem  DWORD ?                   ; Variable to store the maximum element

.code
extrn printf:near

main proc
    mov ecx, arr_size   ; Load the number of elements in the array
    mov esi, offset arr ; Load the address of the first array element into ESI
    mov eax, [esi]      ; Load the first element of the array into EAX (assume this is the maximum)

find_max:
    cmp ecx, 0          ; Check if there are more elements
    je  max_found       ; If no more elements, jump to print result

    add esi, 4          ; Move to the next element of the array (4 bytes)
    cmp eax, [esi]      ; Compare current maximum element with the new one
    jge skip            ; If current element is greater than or equal to new one, skip replacement
    mov eax, [esi]      ; If new element is greater, update the maximum element

skip:
    loop find_max       ; Continue loop

max_found:
    mov max_elem, eax   ; Store the maximum element in variable

    ; Print the maximum element to the screen
    push eax            ; Pass the maximum element value as an argument
    push offset pfstr_max ; Pass the address of the format string
    call printf
    add  esp, 8         ; Clean up the stack after call

    xor eax, eax        ; Exit the program (eax = 0)
    ret
main endp

end