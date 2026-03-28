;; ============================================================
;; DirListGUI.asm - Clone de DIR /S avec interface graphique
;; Fenetre avec champ de saisie, bouton, et listbox scrollable
;; MASM x86 32 bits - Pas d'INVOKE/PROC/LOCAL
;; ============================================================

.386
.model flat, stdcall
option casemap:none

include c:\masm32\include\windows.inc
include c:\masm32\include\kernel32.inc
include c:\masm32\include\user32.inc
include c:\masm32\include\gdi32.inc
include c:\masm32\include\msvcrt.inc

includelib c:\masm32\lib\kernel32.lib
includelib c:\masm32\lib\user32.lib
includelib c:\masm32\lib\gdi32.lib
includelib c:\masm32\lib\msvcrt.lib

;; Identifiants des controles
ID_EDIT     equ 1001
ID_BTN      equ 1002
ID_LIST     equ 1003

.DATA
ClassName    db "DirListWinClass", 0
AppName      db "DIR /S - Explorateur de fichiers", 0
EditClass    db "EDIT", 0
ButtonClass  db "BUTTON", 0
ListBoxClass db "LISTBOX", 0
StaticClass  db "STATIC", 0
BtnText      db "Rechercher", 0
LabelText    db "Chemin :", 0
DefPath      db "C:\", 0
fmtSearch    db "%s\*", 0
fmtFullPath  db "%s\%s", 0
fmtDirEntry  db "[REP] %s", 0
fmtSummary   db "--- %d fichier(s), %d dossier(s) ---", 0
fmtTitle     db "DIR /S - %d fichier(s), %d dossier(s)", 0
fmtDirHdr    db "--- Repertoire : %s ---", 0

.DATA?
hInstance    dd ?
hEditPath    dd ?
hListBox     dd ?
hBtnSearch   dd ?
hMainWnd     dd ?
fileCount    dd ?
dirCount     dd ?
pathBuffer   db 260 dup(?)
displayBuf   db 520 dup(?)
titleBuf     db 256 dup(?)

.CODE

;; ============================================================
;; ListFilesGUI - liste recursive, ajoute dans la listbox
;; Parametre : [ebp+8] = adresse du chemin
;; Convention : stdcall (ret 4)
;;
;; Variables locales :
;;   [ebp-4]    hFind        (4 octets)
;;   [ebp-264]  searchPath   (260 octets)
;;   [ebp-524]  fullPath     (260 octets)
;;   [ebp-844]  findData     (320 octets)
;;
;; WIN32_FIND_DATA offsets :
;;   dwFileAttributes = base+0  => [ebp-844]
;;   cFileName        = base+44 => [ebp-800]
;; ============================================================
ListFilesGUI:
    push ebp
    mov ebp, esp
    sub esp, 848
    push ebx
    push esi
    push edi

    ;; --- Ajouter en-tete de repertoire dans la listbox ---
    push dword ptr [ebp+8]
    push offset fmtDirHdr
    push offset displayBuf
    call crt_sprintf
    add esp, 12

    push offset displayBuf
    push 0
    push LB_ADDSTRING
    push dword ptr [hListBox]
    call SendMessageA

    ;; --- Construire searchPath = chemin + "\*" ---
    push dword ptr [ebp+8]
    push offset fmtSearch
    lea eax, [ebp-264]
    push eax
    call crt_sprintf
    add esp, 12

    ;; --- FindFirstFileA ---
    lea eax, [ebp-844]
    push eax
    lea eax, [ebp-264]
    push eax
    call FindFirstFileA
    mov dword ptr [ebp-4], eax

    cmp eax, INVALID_HANDLE_VALUE
    je lfg_end

lfg_loop:
    ;; --- Ignorer "." et ".." ---
    lea esi, [ebp-800]
    cmp byte ptr [esi], '.'
    jne lfg_not_dot
    cmp byte ptr [esi+1], 0
    je lfg_next
    cmp byte ptr [esi+1], '.'
    jne lfg_not_dot
    cmp byte ptr [esi+2], 0
    je lfg_next

lfg_not_dot:
    ;; --- Construire fullPath ---
    lea ebx, [ebp-800]
    push ebx
    push dword ptr [ebp+8]
    push offset fmtFullPath
    lea eax, [ebp-524]
    push eax
    call crt_sprintf
    add esp, 16

    ;; --- Tester si repertoire ---
    test dword ptr [ebp-844], FILE_ATTRIBUTE_DIRECTORY
    jz lfg_is_file

    ;; === Repertoire ===
    inc dword ptr [dirCount]

    ;; Formater "[REP] fullPath"
    lea eax, [ebp-524]
    push eax
    push offset fmtDirEntry
    push offset displayBuf
    call crt_sprintf
    add esp, 12

    ;; Ajouter dans la listbox
    push offset displayBuf
    push 0
    push LB_ADDSTRING
    push dword ptr [hListBox]
    call SendMessageA

    ;; Appel recursif
    lea eax, [ebp-524]
    push eax
    call ListFilesGUI
    jmp lfg_next

lfg_is_file:
    ;; === Fichier ===
    inc dword ptr [fileCount]

    ;; Ajouter le chemin complet dans la listbox
    lea eax, [ebp-524]
    push eax
    push 0
    push LB_ADDSTRING
    push dword ptr [hListBox]
    call SendMessageA

lfg_next:
    ;; --- FindNextFileA ---
    lea eax, [ebp-844]
    push eax
    push dword ptr [ebp-4]
    call FindNextFileA
    test eax, eax
    jnz lfg_loop

    ;; --- FindClose ---
    push dword ptr [ebp-4]
    call FindClose

lfg_end:
    pop edi
    pop esi
    pop ebx
    mov esp, ebp
    pop ebp
    ret 4


;; ============================================================
;; DoSearch - lance la recherche (appele au clic du bouton)
;; Pas de parametres, convention cdecl (ret)
;; ============================================================
DoSearch:
    push ebp
    mov ebp, esp
    push ebx
    push esi
    push edi

    ;; Reinitialiser les compteurs
    mov dword ptr [fileCount], 0
    mov dword ptr [dirCount], 0

    ;; Vider la listbox
    push 0
    push 0
    push LB_RESETCONTENT
    push dword ptr [hListBox]
    call SendMessageA

    ;; Recuperer le texte du champ de saisie
    push 260
    push offset pathBuffer
    push dword ptr [hEditPath]
    call GetWindowTextA

    ;; Lancer la recherche recursive
    push offset pathBuffer
    call ListFilesGUI

    ;; Ajouter ligne de resume dans la listbox
    push dword ptr [dirCount]
    push dword ptr [fileCount]
    push offset fmtSummary
    push offset displayBuf
    call crt_sprintf
    add esp, 16

    push offset displayBuf
    push 0
    push LB_ADDSTRING
    push dword ptr [hListBox]
    call SendMessageA

    ;; Mettre a jour le titre de la fenetre
    push dword ptr [dirCount]
    push dword ptr [fileCount]
    push offset fmtTitle
    push offset titleBuf
    call crt_sprintf
    add esp, 16

    push offset titleBuf
    push dword ptr [hMainWnd]
    call SetWindowTextA

    ;; Scroller la listbox en haut
    push 0
    push 0
    push LB_SETTOPINDEX
    push dword ptr [hListBox]
    call SendMessageA

    pop edi
    pop esi
    pop ebx
    mov esp, ebp
    pop ebp
    ret


;; ============================================================
;; WndProc - callback de gestion des evenements
;; Parametres (stdcall, 4 params) :
;;   [ebp+8]  = hWnd
;;   [ebp+12] = uMsg
;;   [ebp+16] = wParam
;;   [ebp+20] = lParam
;; ============================================================
WndProc:
    push ebp
    mov ebp, esp
    push ebx
    push esi
    push edi

    mov eax, dword ptr [ebp+12]        ; uMsg

    ;; ---- WM_CREATE ----
    cmp eax, WM_CREATE
    jne wp_not_create

    ;; Creer le label "Chemin :"
    push 0                              ; lpParam
    push dword ptr [hInstance]          ; hInstance
    push 0                              ; ID (pas besoin)
    push dword ptr [ebp+8]             ; hWndParent
    push 20                             ; nHeight
    push 60                             ; nWidth
    push 14                             ; y
    push 10                             ; x
    push WS_CHILD or WS_VISIBLE        ; dwStyle
    push offset LabelText               ; texte
    push offset StaticClass             ; classe
    push 0                              ; dwExStyle
    call CreateWindowExA

    ;; Creer le champ de saisie (EDIT)
    push 0
    push dword ptr [hInstance]
    push ID_EDIT
    push dword ptr [ebp+8]
    push 25
    push 550
    push 10
    push 80
    push WS_CHILD or WS_VISIBLE or WS_BORDER or ES_AUTOHSCROLL
    push offset DefPath
    push offset EditClass
    push 0
    call CreateWindowExA
    mov dword ptr [hEditPath], eax

    ;; Creer le bouton "Rechercher"
    push 0
    push dword ptr [hInstance]
    push ID_BTN
    push dword ptr [ebp+8]
    push 25
    push 100
    push 10
    push 640
    push WS_CHILD or WS_VISIBLE or BS_PUSHBUTTON
    push offset BtnText
    push offset ButtonClass
    push 0
    call CreateWindowExA
    mov dword ptr [hBtnSearch], eax

    ;; Creer la listbox (scrollable)
    push 0
    push dword ptr [hInstance]
    push ID_LIST
    push dword ptr [ebp+8]
    push 400
    push 740
    push 45
    push 10
    push WS_CHILD or WS_VISIBLE or WS_BORDER or WS_VSCROLL or WS_HSCROLL or LBS_NOINTEGRALHEIGHT
    push 0
    push offset ListBoxClass
    push 0
    call CreateWindowExA
    mov dword ptr [hListBox], eax

    ;; Activer le scroll horizontal (3000 pixels)
    push 0
    push 3000
    push LB_SETHORIZONTALEXTENT
    push dword ptr [hListBox]
    call SendMessageA

    jmp wp_return_zero

wp_not_create:
    ;; ---- WM_SIZE ----
    cmp eax, WM_SIZE
    jne wp_not_size

    ;; Extraire largeur et hauteur du client
    mov eax, dword ptr [ebp+20]        ; lParam
    movzx ebx, ax                       ; ebx = largeur client
    shr eax, 16
    mov esi, eax                        ; esi = hauteur client

    ;; Redimensionner le champ Edit : x=80, y=10, w=largeur-200, h=25
    mov ecx, ebx
    sub ecx, 200
    push 1                              ; bRepaint
    push 25                             ; nHeight
    push ecx                            ; nWidth
    push 10                             ; Y
    push 80                             ; X
    push dword ptr [hEditPath]          ; hWnd
    call MoveWindow

    ;; Repositionner le bouton : x=largeur-115, y=10, w=100, h=25
    mov ecx, ebx
    sub ecx, 115
    push 1
    push 25
    push 100
    push 10
    push ecx
    push dword ptr [hBtnSearch]
    call MoveWindow

    ;; Redimensionner la listbox : x=10, y=45, w=largeur-20, h=hauteur-55
    mov ecx, ebx
    sub ecx, 20
    mov edx, esi
    sub edx, 55
    push 1
    push edx                            ; nHeight
    push ecx                            ; nWidth
    push 45                             ; Y
    push 10                             ; X
    push dword ptr [hListBox]
    call MoveWindow

    jmp wp_return_zero

wp_not_size:
    ;; ---- WM_COMMAND ----
    cmp eax, WM_COMMAND
    jne wp_not_command

    ;; Verifier si c'est le bouton Rechercher
    movzx eax, word ptr [ebp+16]       ; LOWORD(wParam) = ID du controle
    cmp eax, ID_BTN
    jne wp_default

    ;; Bouton clique : lancer la recherche
    call DoSearch
    jmp wp_return_zero

wp_not_command:
    ;; ---- WM_DESTROY ----
    cmp eax, WM_DESTROY
    jne wp_default

    push 0
    call PostQuitMessage
    jmp wp_return_zero

wp_default:
    ;; Traitement par defaut
    push dword ptr [ebp+20]            ; lParam
    push dword ptr [ebp+16]            ; wParam
    push dword ptr [ebp+12]            ; uMsg
    push dword ptr [ebp+8]             ; hWnd
    call DefWindowProcA
    ;; eax = valeur de retour de DefWindowProc
    pop edi
    pop esi
    pop ebx
    mov esp, ebp
    pop ebp
    ret 16

wp_return_zero:
    xor eax, eax
    pop edi
    pop esi
    pop ebx
    mov esp, ebp
    pop ebp
    ret 16


;; ============================================================
;; WinMain - fonction principale de la fenetre
;; Parametre : [ebp+8] = hInstance
;; Convention : stdcall (ret 4)
;;
;; Variables locales :
;;   [ebp-48]  wc     (WNDCLASSEX, 48 octets)
;;   [ebp-76]  msg    (MSG, 28 octets)
;;   [ebp-80]  hwnd   (HWND, 4 octets)
;;
;; WNDCLASSEX offsets depuis base [ebp-48] :
;;   +0  cbSize       [ebp-48]
;;   +4  style        [ebp-44]
;;   +8  lpfnWndProc  [ebp-40]
;;   +12 cbClsExtra   [ebp-36]
;;   +16 cbWndExtra   [ebp-32]
;;   +20 hInstance    [ebp-28]
;;   +24 hIcon        [ebp-24]
;;   +28 hCursor      [ebp-20]
;;   +32 hbrBackground[ebp-16]
;;   +36 lpszMenuName [ebp-12]
;;   +40 lpszClassName[ebp-8]
;;   +44 hIconSm      [ebp-4]
;;
;; MSG offsets depuis base [ebp-76] :
;;   +8  wParam       [ebp-68]
;; ============================================================
WinMain:
    push ebp
    mov ebp, esp
    sub esp, 80
    push ebx
    push esi
    push edi

    ;; --- Remplir la structure WNDCLASSEX ---
    mov dword ptr [ebp-48], 48                          ; cbSize
    mov dword ptr [ebp-44], CS_HREDRAW or CS_VREDRAW    ; style
    mov dword ptr [ebp-40], offset WndProc              ; lpfnWndProc
    mov dword ptr [ebp-36], 0                           ; cbClsExtra
    mov dword ptr [ebp-32], 0                           ; cbWndExtra
    mov eax, dword ptr [ebp+8]
    mov dword ptr [ebp-28], eax                         ; hInstance
    mov dword ptr [ebp-16], COLOR_WINDOW + 1            ; hbrBackground
    mov dword ptr [ebp-12], 0                           ; lpszMenuName
    mov dword ptr [ebp-8], offset ClassName             ; lpszClassName

    ;; LoadIconA(NULL, IDI_APPLICATION)
    push IDI_APPLICATION
    push 0
    call LoadIconA
    mov dword ptr [ebp-24], eax                         ; hIcon
    mov dword ptr [ebp-4], eax                          ; hIconSm

    ;; LoadCursorA(NULL, IDC_ARROW)
    push IDC_ARROW
    push 0
    call LoadCursorA
    mov dword ptr [ebp-20], eax                         ; hCursor

    ;; RegisterClassExA(&wc)
    lea eax, [ebp-48]
    push eax
    call RegisterClassExA

    ;; CreateWindowExA - fenetre principale 800x600
    push 0                                              ; lpParam
    push dword ptr [ebp+8]                              ; hInstance
    push 0                                              ; hMenu
    push 0                                              ; hWndParent
    push 600                                            ; nHeight
    push 800                                            ; nWidth
    push CW_USEDEFAULT                                  ; Y
    push CW_USEDEFAULT                                  ; X
    push WS_OVERLAPPEDWINDOW                            ; dwStyle
    push offset AppName                                 ; lpWindowName
    push offset ClassName                               ; lpClassName
    push 0                                              ; dwExStyle
    call CreateWindowExA
    mov dword ptr [ebp-80], eax                         ; hwnd
    mov dword ptr [hMainWnd], eax

    ;; ShowWindow(hwnd, SW_SHOWNORMAL)
    push SW_SHOWNORMAL
    push dword ptr [ebp-80]
    call ShowWindow

    ;; UpdateWindow(hwnd)
    push dword ptr [ebp-80]
    call UpdateWindow

    ;; --- Boucle de messages ---
wm_msg_loop:
    lea eax, [ebp-76]
    push 0                                              ; wMsgFilterMax
    push 0                                              ; wMsgFilterMin
    push 0                                              ; hWnd (NULL = tous)
    push eax                                            ; lpMsg
    call GetMessageA
    cmp eax, 0
    je wm_msg_done

    lea eax, [ebp-76]
    push eax
    call TranslateMessage

    lea eax, [ebp-76]
    push eax
    call DispatchMessageA

    jmp wm_msg_loop

wm_msg_done:
    mov eax, dword ptr [ebp-68]                         ; msg.wParam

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
    ;; GetModuleHandleA(NULL)
    push 0
    call GetModuleHandleA
    mov dword ptr [hInstance], eax

    ;; WinMain(hInstance)
    push eax
    call WinMain

    ;; ExitProcess(retval)
    push eax
    call ExitProcess

end start
