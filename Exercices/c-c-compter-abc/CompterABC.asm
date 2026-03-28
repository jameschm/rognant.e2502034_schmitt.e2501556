.386
.model flat, stdcall
option casemap:none

include c:\masm32\include\windows.inc
include c:\masm32\include\kernel32.inc
include c:\masm32\include\msvcrt.inc

includelib c:\masm32\lib\kernel32.lib
includelib c:\masm32\lib\msvcrt.lib

.DATA
testMot1    db "aabcccba", 0
testMot2    db "abcabc", 0
testMot3    db "aaaa", 0
testMot4    db "bbbcc", 0
testMot5    db 0
fmtResult   db "Mot: '%s' => a=%d, b=%d, c=%d", 10, 0
strPause    db "Pause", 0

.CODE

CompterABC:
    push ebp
    mov ebp, esp
    sub esp, 12
    push esi

    mov dword ptr [ebp-4], 0
    mov dword ptr [ebp-8], 0
    mov dword ptr [ebp-12], 0

    mov esi, dword ptr [ebp+8]

boucle_abc:
    mov al, byte ptr [esi]
    cmp al, 0
    je fin_abc

    cmp al, 'a'
    jne test_b
    inc dword ptr [ebp-4]
    jmp suivant_abc

test_b:
    cmp al, 'b'
    jne test_c
    inc dword ptr [ebp-8]
    jmp suivant_abc

test_c:
    cmp al, 'c'
    jne suivant_abc
    inc dword ptr [ebp-12]

suivant_abc:
    inc esi
    jmp boucle_abc

fin_abc:
    mov eax, dword ptr [ebp-4]
    mov ebx, dword ptr [ebp-8]
    mov ecx, dword ptr [ebp-12]

    pop esi
    mov esp, ebp
    pop ebp
    ret 4

start:
    push offset testMot1
    call CompterABC
    push ecx
    push ebx
    push eax
    push offset testMot1
    push offset fmtResult
    call crt_printf
    add esp, 20

    push offset testMot2
    call CompterABC
    push ecx
    push ebx
    push eax
    push offset testMot2
    push offset fmtResult
    call crt_printf
    add esp, 20

    push offset testMot3
    call CompterABC
    push ecx
    push ebx
    push eax
    push offset testMot3
    push offset fmtResult
    call crt_printf
    add esp, 20

    push offset testMot4
    call CompterABC
    push ecx
    push ebx
    push eax
    push offset testMot4
    push offset fmtResult
    call crt_printf
    add esp, 20

    push offset testMot5
    call CompterABC
    push ecx
    push ebx
    push eax
    push offset testMot5
    push offset fmtResult
    call crt_printf
    add esp, 20

    push offset strPause
    call crt_system
    add esp, 4

    push 0
    call ExitProcess

end start
