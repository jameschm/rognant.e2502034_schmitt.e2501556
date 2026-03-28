# DirList - Clone de DIR /S en assembleur x86 32 bits (MASM)

## Description

Clone de la commande Windows `DIR /S` permettant de lister recursivement les fichiers et dossiers a partir d'un chemin fourni par l'utilisateur.

Deux versions :
- **CLI** : version ligne de commande
- **GUI** : version avec interface graphique (fenetre Win32)

## Prerequis

- Windows (7, 10, 11)
- **MASM32 SDK** installe dans `C:\masm32\` ([masm32.com](http://www.masm32.com))

## Structure du projet

```
Projet/
  cli/
    DirList.asm        Code source de la version console
    make.bat           Script de compilation
  gui/
    DirListGUI.asm     Code source de la version graphique
    make.bat           Script de compilation
  template.asm         Template MASM fourni par l'enseignant
```

## Compilation

### Version CLI

```bat
cd Projet\cli
make.bat
```

Produit : `DirList.exe` (application console)

### Version GUI

```bat
cd Projet\gui
make.bat
```

Produit : `DirListGUI.exe` (application Windows)

## Utilisation

### Version CLI

1. Lancer `DirList.exe` (double-clic ou depuis un terminal)
2. Saisir un chemin, par exemple : `C:\Users\james\Documents`
3. Le programme affiche recursivement tous les fichiers et dossiers
4. Un resume s'affiche a la fin : `X fichier(s), Y dossier(s)`
5. Appuyer sur une touche pour quitter

### Version GUI

1. Lancer `DirListGUI.exe` (double-clic)
2. Une fenetre s'ouvre avec :
   - Un champ de saisie pre-rempli avec `C:\`
   - Un bouton **Rechercher**
   - Une listbox avec scrolling vertical et horizontal
3. Modifier le chemin si besoin
4. Cliquer sur **Rechercher**
5. Les resultats s'affichent dans la listbox :
   - Dossiers prefixes par `[REP]`
   - Fichiers avec leur chemin complet
6. Le titre de la fenetre indique le total fichiers/dossiers
7. Utiliser les scrollbars pour naviguer

## Details techniques

- Assembleur Intel x86 32 bits, syntaxe MASM
- **Aucune macro/pseudo-instruction interdite** dans le segment de code (`.IF`, `.WHILE`, `.FOR`, `PROC`, `LOCAL`, `INVOKE` ne sont PAS utilises)
- Appels de fonctions Win32 manuels : `push` des arguments puis `call`, nettoyage de la pile selon la convention (cdecl ou stdcall)
- Gestion manuelle du cadre de pile : `push ebp` / `mov ebp, esp` / `sub esp, N`
- API Win32 utilisees :
  - `FindFirstFileA`, `FindNextFileA`, `FindClose` (parcours de fichiers)
  - `CreateWindowExA`, `SendMessageA`, `MoveWindow`, etc. (GUI)
- Fonctions C runtime via `msvcrt.lib` : `crt_printf`, `crt_scanf`, `crt_sprintf`, `crt_system`
