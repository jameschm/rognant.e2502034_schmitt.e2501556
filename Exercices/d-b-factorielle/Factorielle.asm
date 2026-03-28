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
fmtResult   db "%d! = %d", 10, 0
msgPrompt   db "Entrez un entier positif : ", 0
strPause    db "Pause", 0

.DATA?
nombre      dd ?

.CODE

factorielle:
    push ebp
    mov ebp, esp

    mov eax, dword ptr [ebp+8]
    cmp eax, 0
    jne pas_cas_base

    mov eax, 1
    mov esp, ebp
    pop ebp
    ret 4

pas_cas_base:
    dec eax
    push eax
    call factorielle

    imul eax, dword ptr [ebp+8]

    mov esp, ebp
    pop ebp
    ret 4

start:
    push offset msgPrompt
    call crt_printf
    add esp, 4

    push offset nombre
    push offset fmtScan
    call crt_scanf
    add esp, 8

    push dword ptr [nombre]
    call factorielle

    push eax
    push dword ptr [nombre]
    push offset fmtResult
    call crt_printf
    add esp, 12

    push offset strPause
    call crt_system
    add esp, 4

    push 0
    call ExitProcess

end start
