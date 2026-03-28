.386
.model flat, stdcall
option casemap:none

include c:\masm32\include\windows.inc
include c:\masm32\include\user32.inc
include c:\masm32\include\kernel32.inc

includelib c:\masm32\lib\user32.lib
includelib c:\masm32\lib\kernel32.lib

.DATA
msgText  db "Bonjour, ceci est une MessageBox en assembleur.", 0
msgTitle db "TP Assembleur - Partie A", 0

.CODE
start:
        push 0
        push offset msgTitle
        push offset msgText
        push 0
        call MessageBoxA

        push 0
        call ExitProcess

end start