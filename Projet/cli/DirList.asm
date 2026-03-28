;; ============================================================
;; DirList.asm - Clone de DIR /S en ligne de commande
;; Liste recursivement les fichiers a partir d'un chemin
;; MASM x86 32 bits - Pas d'INVOKE/PROC/LOCAL
;; ============================================================

.386
.model flat, stdcall
option casemap:none

include c:\masm32\include\windows.inc
include c:\masm32\include\kernel32.inc
include c:\masm32\include\user32.inc
include c:\masm32\include\msvcrt.inc

includelib c:\masm32\lib\kernel32.lib
includelib c:\masm32\lib\user32.lib
includelib c:\masm32\lib\msvcrt.lib

.DATA
fmtPrompt    db "Entrez le chemin de depart : ", 0
fmtScan      db " %259[^", 0Ah, "]", 0
fmtSearch    db "%s\*", 0
fmtFullPath  db "%s\%s", 0
fmtFile      db "  %s", 10, 0
fmtDir       db "  <REP>  %s", 10, 0
fmtDirHdr    db 10, " Repertoire de %s", 10, 10, 0
fmtSummary   db 10, "  %d fichier(s), %d dossier(s)", 10, 0
fmtError     db "  Erreur : impossible d'ouvrir '%s'", 10, 0
strPause     db "Pause", 0

.DATA?
inputPath    db 260 dup(?)
fileCount    dd ?
dirCount     dd ?

.CODE

;; ============================================================
;; ListFiles - liste recursivement les fichiers d'un repertoire
;; Parametre : [ebp+8] = adresse de la chaine chemin
;; Convention : stdcall (1 parametre, ret 4)
;;
;; Variables locales sur la pile :
;;   [ebp-4]    hFind        (HANDLE, 4 octets)
;;   [ebp-264]  searchPath   (buffer 260 octets)
;;   [ebp-524]  fullPath     (buffer 260 octets)
;;   [ebp-844]  findData     (WIN32_FIND_DATA, 320 octets)
;;
;; Offsets dans WIN32_FIND_DATA :
;;   dwFileAttributes = base + 0   => [ebp-844]
;;   nFileSizeLow     = base + 32  => [ebp-812]
;;   cFileName        = base + 44  => [ebp-800]
;; ============================================================
ListFiles:
    push ebp
    mov ebp, esp
    sub esp, 848
    push ebx
    push esi
    push edi

    ;; --- Afficher l'en-tete du repertoire ---
    push dword ptr [ebp+8]
    push offset fmtDirHdr
    call crt_printf
    add esp, 8

    ;; --- Construire searchPath = chemin + "\*" ---
    push dword ptr [ebp+8]          ; arg2 : chemin source
    push offset fmtSearch           ; arg1 : format "%s\*"
    lea eax, [ebp-264]
    push eax                        ; dest : searchPath
    call crt_sprintf
    add esp, 12

    ;; --- FindFirstFileA(searchPath, &findData) ---
    lea eax, [ebp-844]              ; &findData
    push eax
    lea eax, [ebp-264]              ; searchPath
    push eax
    call FindFirstFileA
    mov dword ptr [ebp-4], eax      ; hFind

    cmp eax, INVALID_HANDLE_VALUE
    jne lf_loop

    ;; Erreur d'ouverture
    push dword ptr [ebp+8]
    push offset fmtError
    call crt_printf
    add esp, 8
    jmp lf_end

lf_loop:
    ;; --- Ignorer "." et ".." ---
    lea esi, [ebp-800]              ; cFileName
    cmp byte ptr [esi], '.'
    jne lf_not_dot
    cmp byte ptr [esi+1], 0
    je lf_next                      ; c'est "."
    cmp byte ptr [esi+1], '.'
    jne lf_not_dot
    cmp byte ptr [esi+2], 0
    je lf_next                      ; c'est ".."

lf_not_dot:
    ;; --- Construire fullPath = chemin + "\" + cFileName ---
    lea ebx, [ebp-800]             ; cFileName
    push ebx                        ; arg3
    push dword ptr [ebp+8]         ; arg2 : chemin parent
    push offset fmtFullPath        ; arg1 : format "%s\%s"
    lea eax, [ebp-524]
    push eax                        ; dest : fullPath
    call crt_sprintf
    add esp, 16

    ;; --- Tester si c'est un repertoire ---
    test dword ptr [ebp-844], FILE_ATTRIBUTE_DIRECTORY
    jz lf_is_file

    ;; === C'est un repertoire ===
    inc dword ptr [dirCount]

    ;; Afficher le nom du repertoire
    lea eax, [ebp-524]
    push eax
    push offset fmtDir
    call crt_printf
    add esp, 8

    ;; Appel recursif : ListFiles(fullPath)
    lea eax, [ebp-524]
    push eax
    call ListFiles
    jmp lf_next

lf_is_file:
    ;; === C'est un fichier ===
    inc dword ptr [fileCount]

    ;; Afficher le chemin du fichier
    lea eax, [ebp-524]
    push eax
    push offset fmtFile
    call crt_printf
    add esp, 8

lf_next:
    ;; --- FindNextFileA(hFind, &findData) ---
    lea eax, [ebp-844]
    push eax
    push dword ptr [ebp-4]
    call FindNextFileA
    test eax, eax
    jnz lf_loop

    ;; --- FindClose(hFind) ---
    push dword ptr [ebp-4]
    call FindClose

lf_end:
    pop edi
    pop esi
    pop ebx
    mov esp, ebp
    pop ebp
    ret 4


;; ============================================================
;; Point d'entree
;; ============================================================
start:
    ;; Initialiser les compteurs
    mov dword ptr [fileCount], 0
    mov dword ptr [dirCount], 0

    ;; Afficher le prompt
    push offset fmtPrompt
    call crt_printf
    add esp, 4

    ;; Lire le chemin (supporte les espaces)
    push offset inputPath
    push offset fmtScan
    call crt_scanf
    add esp, 8

    ;; Lancer la recherche recursive
    push offset inputPath
    call ListFiles

    ;; Afficher le resume
    push dword ptr [dirCount]
    push dword ptr [fileCount]
    push offset fmtSummary
    call crt_printf
    add esp, 12

    ;; Pause avant de quitter
    push offset strPause
    call crt_system
    add esp, 4

    ;; Quitter
    push 0
    call ExitProcess

end start
