.386
.model flat, stdcall
option casemap:none

include c:\masm32\include\windows.inc
include c:\masm32\include\kernel32.inc
include c:\masm32\include\msvcrt.inc

includelib c:\masm32\lib\kernel32.lib
includelib c:\masm32\lib\msvcrt.lib

.DATA
fmtResult   db "myst(%d) = %d", 10, 0
strPause    db "Pause", 0

.CODE

myst:
    push ebp
    mov ebp, esp
    sub esp, 16

    mov dword ptr [ebp-8], 1
    mov dword ptr [ebp-12], 1
    mov dword ptr [ebp-4], 3

boucle_for:
    mov eax, dword ptr [ebp-4]
    cmp eax, dword ptr [ebp+8]
    jg fin_for

    mov eax, dword ptr [ebp-8]
    add eax, dword ptr [ebp-12]
    mov dword ptr [ebp-16], eax

    mov eax, dword ptr [ebp-12]
    mov dword ptr [ebp-8], eax

    mov eax, dword ptr [ebp-16]
    mov dword ptr [ebp-12], eax

    inc dword ptr [ebp-4]
    jmp boucle_for

fin_for:
    mov eax, dword ptr [ebp-12]

    mov esp, ebp
    pop ebp
    ret 4

start:
    push 10
    call myst

    push eax
    push 10
    push offset fmtResult
    call crt_printf
    add esp, 12

    push offset strPause
    call crt_system
    add esp, 4

    push 0
    call ExitProcess

end start
