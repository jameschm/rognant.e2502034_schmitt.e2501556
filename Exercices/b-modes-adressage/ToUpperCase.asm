.386
.model flat, stdcall
option casemap:none

include c:\masm32\include\windows.inc
include c:\masm32\include\kernel32.inc
include c:\masm32\include\msvcrt.inc

includelib c:\masm32\lib\kernel32.lib
includelib c:\masm32\lib\msvcrt.lib

.DATA
strOriginal db "Bonjour, ceci est une phrase de test!", 0
fmtAvant    db "Avant  : %s", 10, 0
fmtApres    db "Apres  : %s", 10, 0
fmtLen      db "Longueur : %d caracteres", 10, 0
strPause    db "Pause", 0

.CODE

ToUpperCase:
    push ebp
    mov ebp, esp
    push edi

    mov edi, dword ptr [ebp+8]

boucle_majuscule:
    mov al, byte ptr [edi]
    cmp al, 0
    je fin_majuscule

    cmp al, 'a'
    jb caractere_suivant

    cmp al, 'z'
    ja caractere_suivant

    sub al, 32
    mov byte ptr [edi], al

caractere_suivant:
    inc edi
    jmp boucle_majuscule

fin_majuscule:
    pop edi
    mov esp, ebp
    pop ebp
    ret 4

StrLen:
    push ebp
    mov ebp, esp
    push edi

    mov edi, dword ptr [ebp+8]
    xor eax, eax

boucle_strlen:
    cmp byte ptr [edi], 0
    je fin_strlen
    inc eax
    inc edi
    jmp boucle_strlen

fin_strlen:
    pop edi
    mov esp, ebp
    pop ebp
    ret 4

start:
    push offset strOriginal
    push offset fmtAvant
    call crt_printf
    add esp, 8

    push offset strOriginal
    call ToUpperCase

    push offset strOriginal
    push offset fmtApres
    call crt_printf
    add esp, 8

    push offset strOriginal
    call StrLen

    push eax
    push offset fmtLen
    call crt_printf
    add esp, 8

    push offset strPause
    call crt_system
    add esp, 4

    push 0
    call ExitProcess

end start
