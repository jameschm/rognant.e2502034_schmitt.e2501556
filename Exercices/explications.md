# TP n°1 — Assembleur x86 (MASM 32 bits)

## A. Appel de fonctions

### A.a/b/c — HelloWorld

**Dossier** : `a-appel-de-fonctions-HelloWorld/`

**Objectif** : comprendre comment un appel de fonction est réalisé en assembleur, et observer l'évolution de la pile dans le débogueur.

**Fonctionnement** :
- `push 42` empile la valeur entière (argument 1).
- `push offset Phrase` empile l'adresse de la chaîne de format (argument 2).
- `call crt_printf` appelle la fonction C `printf`.
- `crt_printf` suit la convention **cdecl** : les arguments sont empilés de droite à gauche, et c'est l'appelant qui nettoie la pile après l'appel (`add esp, 8`). Ici le nettoyage n'est pas fait explicitement car le programme se termine juste après.

**Évolution de la pile lors de l'appel** :
```
ESP →  [ offset Phrase ]   ← argument 2 (sommet)
       [      42        ]   ← argument 1
       [   ...          ]   ← ancien contenu
```
Après le `call`, l'adresse de retour est empilée au-dessus. À l'intérieur de `crt_printf`, les arguments sont lus via `[esp+4]`, `[esp+8]`, etc.

**Note** : ce programme utilise `INVOKE` car c'est l'exemple introductif fourni. Dans tous les exercices suivants, `INVOKE` est remplacé par des séquences `push`/`call` manuelles.

### A.d — MessageBox

**Dossier** : `a-appel-de-fonctions-MessageBox/`

**Objectif** : appeler l'API Win32 `MessageBoxA` sans utiliser `INVOKE`.

**Fonctionnement** :
- Les 4 paramètres de `MessageBoxA(hWnd, lpText, lpCaption, uType)` sont empilés en ordre inverse (convention stdcall) :
  1. `push 0` → `uType` = `MB_OK`
  2. `push offset msgTitle` → titre
  3. `push offset msgText` → texte
  4. `push 0` → `hWnd` = NULL

- `call MessageBoxA` effectue l'appel. En **stdcall**, c'est la fonction appelée qui nettoie la pile (via `ret 16`), donc l'appelant n'a rien à faire après.

**Différence cdecl / stdcall** :
| | cdecl | stdcall |
|---|---|---|
| Nettoyage pile | Appelant (`add esp, N`) | Appelé (`ret N`) |
| Utilisé par | Fonctions C (printf...) | API Windows (MessageBoxA...) |
| Ordre arguments | Droite → gauche | Droite → gauche |

---

## B. Modes d'adressage

**Dossier** : `b-modes-adressage/`

**Objectif** : réaliser un sous-programme de mise en majuscule et un sous-programme de comptage de caractères, en passant l'adresse de la chaîne par la pile.

### B.a/b — Sous-programme `ToUpperCase`

**Paramètre** : `[ebp+8]` = adresse de la chaîne (passée via `push offset`).

**Algorithme** : parcours caractère par caractère avec `edi` comme pointeur :
- Si l'octet lu est `0` → fin de chaîne, on sort.
- Si l'octet est entre `'a'` (0x61) et `'z'` (0x7A) → `sub al, 32` pour convertir en majuscule (car `'A'` = `'a'` - 32).
- Sinon → caractère suivant.

**Cadre de pile** :
- **Prologue** : `push ebp` / `mov ebp, esp` établit le stack frame.
- **Sauvegarde** : `push edi` (registre callee-saved).
- **Épilogue** : `pop edi` / `mov esp, ebp` / `pop ebp` / `ret 4` (stdcall : nettoie 1 paramètre).

### B.c — Sous-programme `StrLen`

**Paramètre** : `[ebp+8]` = adresse de la chaîne.

**Algorithme** : compteur `eax` initialisé à 0 (via `xor eax, eax`), incrémenté à chaque caractère non nul. Valeur de retour dans `eax`.

### Point d'entrée

- `crt_printf` (cdecl) : 2 arguments empilés + `add esp, 8` après l'appel.
- `ToUpperCase` (stdcall) : 1 argument empilé, pas de nettoyage (le `ret 4` s'en charge).
- Le résultat de `StrLen` dans `eax` est empilé directement pour l'affichage.

---

## C. Variables locales

### C.a — Fonction `myst` (Fibonacci)

**Dossier** : `c-a-variables-locales-myst/`

**Fonction C d'origine** :
```c
int myst(int n) {
    int i, j, k, l;
    j = 1; k = 1;
    for (i = 3; i <= n; i++) {
        l = j + k;
        j = k;
        k = l;
    }
    return k;
}
```

**Traduction** — allocation via `sub esp, 16` (4 variables × 4 octets) :

| Adresse | Variable | Rôle |
|---|---|---|
| `[ebp+8]` | `n` | paramètre d'entrée |
| `[ebp-4]` | `i` | compteur de boucle |
| `[ebp-8]` | `j` | avant-dernier terme |
| `[ebp-12]` | `k` | dernier terme (résultat) |
| `[ebp-16]` | `l` | variable temporaire |

Boucle `for` : `cmp`/`jg` pour `i <= n`, `jmp` pour le retour, `inc` pour `i++`. Retour dans `eax`.

### C.b — Identification et vérification

Cette fonction calcule le **n-ième terme de la suite de Fibonacci** : F(1)=1, F(2)=1, F(n)=F(n-1)+F(n-2).

`j` et `k` sont deux termes consécutifs. À chaque itération : `l = j + k`, `j = k`, `k = l` — récurrence de Fibonacci.

**Vérification** (n = 10) :

| i | j (avant) | k (avant) | l = j+k | j (après) | k (après) |
|---|---|---|---|---|---|
| init | 1 | 1 | — | 1 | 1 |
| 3 | 1 | 1 | 2 | 1 | 2 |
| 4 | 1 | 2 | 3 | 2 | 3 |
| 5 | 2 | 3 | 5 | 3 | 5 |
| 6 | 3 | 5 | 8 | 5 | 8 |
| 7 | 5 | 8 | 13 | 8 | 13 |
| 8 | 8 | 13 | 21 | 13 | 21 |
| 9 | 13 | 21 | 34 | 21 | 34 |
| 10 | 21 | 34 | 55 | 34 | **55** |

`myst(10) = 55 = F(10)` ✓ — Cas limites : myst(1)=1 ✓, myst(2)=1 ✓

### C.c — Compter les lettres a, b, c

**Dossier** : `c-c-compter-abc/`

**Objectif** : fonction renvoyant le nombre de `'a'` dans `eax`, de `'b'` dans `ebx`, de `'c'` dans `ecx`, avec variables locales.

**Layout de la pile** :

| Adresse | Contenu |
|---|---|
| `[ebp+8]` | adresse de la chaîne |
| `[ebp-4]` | compteur de `'a'` |
| `[ebp-8]` | compteur de `'b'` |
| `[ebp-12]` | compteur de `'c'` |

**Algorithme** : `sub esp, 12` alloue 3 compteurs. Parcours avec `esi`, chaîne de `cmp`/`jne`. À la fin, transfert dans `eax`, `ebx`, `ecx`.

Les **compteurs sont des variables locales sur la pile** (pas des registres) — conformément à la consigne.

**Tests** :

| Mot | a | b | c | ✓ |
|---|---|---|---|---|
| `"aabcccba"` | 3 | 2 | 3 | ✓ |
| `"abcabc"` | 2 | 2 | 2 | ✓ |
| `"aaaa"` | 4 | 0 | 0 | ✓ |
| `"bbbcc"` | 0 | 3 | 2 | ✓ |
| `""` | 0 | 0 | 0 | ✓ |

---

## D. Un peu de calcul

### D.a — Diviseurs d'un entier

**Dossier** : `d-a-diviseurs/`

**Objectif** : lire un entier positif et afficher tous ses diviseurs.

**Algorithme** :
1. Lire `n` via `crt_scanf` (stocké en `.DATA?`).
2. Boucle `esi` de 1 à `n`.
3. `mov eax, [nombre]` / `xor edx, edx` / `div esi`.
4. Si `edx == 0` → `esi` divise `n`, on l'affiche.

**L'instruction `div`** : `div esi` divise `edx:eax` par `esi` → quotient dans `eax`, reste dans `edx`. Il faut **impérativement** mettre `edx` à 0 avant (`xor edx, edx`).

**Choix de `esi`** : registre callee-saved, non affecté par `div` (qui écrase `eax`/`edx`).

**Tests** :

| Entrée | Sortie | ✓ |
|---|---|---|
| 10 | 1 2 5 10 | ✓ |
| 12 | 1 2 3 4 6 12 | ✓ |
| 1 | 1 | ✓ |

### D.b — Factorielle récursive

**Dossier** : `d-b-factorielle/`

**Objectif** : calculer n! récursivement.

**Définition** : 0! = 1, n! = n × (n-1)!

**Implémentation** :
1. Si n == 0 (`cmp eax, 0` / `jne`) → retourner 1 (cas de base).
2. Sinon : `dec eax` / `push eax` / `call factorielle` → appel récursif (n-1).
3. Au retour, `eax` = (n-1)!. `imul eax, [ebp+8]` → eax = n × (n-1)! = n!.

**Déroulement pour n=3** :
```
factorielle(3)
  │ n=3, appel récursif avec 2
  └→ factorielle(2)
       │ n=2, appel récursif avec 1
       └→ factorielle(1)
            │ n=1, appel récursif avec 0
            └→ factorielle(0)
                 │ n=0 → retourne eax=1
            eax = 1 × 1 = 1, retourne 1
       eax = 1 × 2 = 2, retourne 2
  eax = 2 × 3 = 6, retourne 6
```

Chaque appel crée un nouveau cadre de pile (`push ebp / mov ebp, esp`). Les cadres s'empilent et se dépilent au retour — c'est le mécanisme fondamental de la récursion en assembleur.

**Tests** :

| Entrée | Sortie | ✓ |
|---|---|---|
| 0 | 0! = 1 | ✓ |
| 1 | 1! = 1 | ✓ |
| 5 | 5! = 120 | ✓ |
| 10 | 10! = 3628800 | ✓ |

---

## E. Un peu de lecture

### E.a — Résumé : « Plongeon dans les appels systèmes Windows »

**Problématique** : comment un programme utilisateur (ring 3) peut-il appeler une fonction du noyau (ring 0) ?

**Niveaux de privilège x86** : 4 rings (0 à 3). Ring 0 = kernelland (noyau). Ring 3 = userland (applications). Le CPL est codé dans les 2 bits de poids faible de `CS` et `SS`.

**Chaîne d'appel** :

1. **Programme** → appelle `FindFirstFileA` (API Win32)
2. **Trampoline / IAT** → redirige vers `kernel32.dll`
3. **kernel32.dll** → convertit ASCII→Unicode, appelle `FindFirstFileExW`
4. **kernel32.dll** → appelle `ZwOpenFile` dans `ntdll.dll`
5. **ntdll.dll** (`ZwOpenFile`) → place le n° de syscall (0x74) dans `EAX`, appelle `KiFastSystemCall`
6. **ntdll.dll** (`KiFastSystemCall`) → **`SYSENTER`** → ring 0

**SYSENTER** utilise 3 registres MSR :

| MSR | Rôle |
|---|---|
| `IA32_SYSENTER_CS` (0x174) | Chargé dans `CS` (ring 0) |
| `IA32_SYSENTER_ESP` (0x175) | Chargé dans `ESP` (pile noyau) |
| `IA32_SYSENTER_EIP` (0x176) | Chargé dans `EIP` (point d'entrée) |

Historiquement : `INT 2E` (Windows) / `INT 80` (Linux). `SYSENTER` est plus rapide.

**Côté noyau** : `KiFastCallEntry` dans `ntoskrnl.exe` utilise la **SSDT** (System Service Dispatch Table) : `KiServiceTable[EAX * 4]` → `nt!NtOpenFile`.

**Retour** : `SYSEXIT` rebascule en ring 3.

```
Programme (.exe)          ring 3
   │ call
   ▼
kernel32.dll              ring 3  (FindFirstFileA → FindFirstFileExW)
   │ call
   ▼
ntdll.dll                 ring 3  (ZwOpenFile → SYSENTER)
   │ SYSENTER
   ▼
ntoskrnl.exe              ring 0  (KiFastCallEntry → SSDT → NtOpenFile)
   │ SYSEXIT
   ▼
ntdll.dll                 ring 3  (retour)
```

---

## Annexe — Concepts transversaux

### Conventions d'appel
- **stdcall** (API Windows) : arguments droite→gauche, l'appelé nettoie (`ret N`).
- **cdecl** (fonctions C) : arguments droite→gauche, l'appelant nettoie (`add esp, N`).

### Structure d'un programme MASM
- `.386` : jeu d'instructions 32 bits.
- `.model flat, stdcall` : mémoire à plat, convention par défaut stdcall.
- `.DATA` : données initialisées. `.DATA?` : non initialisées. `.CODE` : code.
- `end start` : point d'entrée.

### Cadre de pile (stack frame)
```
[ebp+12]  2e paramètre
[ebp+8]   1er paramètre
[ebp+4]   adresse de retour (empilée par call)
[ebp]     ancien ebp (empilé par push ebp)
[ebp-4]   1re variable locale
[ebp-8]   2e variable locale
...
```

### Prologue / épilogue standard
```asm
push ebp                ; sauvegarder ancien cadre
mov ebp, esp            ; nouveau cadre
sub esp, N              ; allouer N octets de variables locales
; ... corps ...
mov esp, ebp            ; libérer variables locales
pop ebp                 ; restaurer ancien cadre
ret M                   ; retour + nettoyer M octets (stdcall)
```
