.386
.model flat, stdcall
option casemap:none

include c:\masm32\include\windows.inc
include c:\masm32\include\kernel32.inc
include c:\masm32\include\msvcrt.inc

includelib c:\masm32\lib\kernel32.lib
includelib c:\masm32\lib\msvcrt.lib

.DATA
fmtScan     db "%d", 0
fmtPrint    db "%d ", 0
fmtNewline  db 10, 0
msgPrompt   db "Entrez un entier positif : ", 0
strPause    db "Pause", 0

.DATA?
nombre      dd ?

.CODE

start:
    push offset msgPrompt
    call crt_printf
    add esp, 4

    push offset nombre
    push offset fmtScan
    call crt_scanf
    add esp, 8

    mov esi, 1

boucle_div:
    cmp esi, dword ptr [nombre]
    jg fin_div

    mov eax, dword ptr [nombre]
    xor edx, edx
    div esi

    cmp edx, 0
    jne pas_diviseur

    push esi
    push offset fmtPrint
    call crt_printf
    add esp, 8

pas_diviseur:
    inc esi
    jmp boucle_div

fin_div:
    push offset fmtNewline
    call crt_printf
    add esp, 4

    push offset strPause
    call crt_system
    add esp, 4

    push 0
    call ExitProcess

end start
