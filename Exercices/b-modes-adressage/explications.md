# B - Modes d'adressage (ToUpperCase + StrLen)

## Ce qu'on devait faire

Ecrire un sous-programme qui met une chaine en majuscules et un autre qui compte les caracteres, en passant l'adresse de la chaine par la pile.

## ToUpperCase

Le sous-programme recoit l'adresse de la chaine dans `[ebp+8]`. On charge cette adresse dans `edi` et on parcourt la chaine caractere par caractere.

Pour chaque caractere :
- Si c'est 0 -> fin de chaine, on sort
- Si c'est entre 'a' (0x61) et 'z' (0x7A) -> on fait `sub al, 32` pour convertir en majuscule (parce que 'A' = 'a' - 32 dans la table ASCII)
- Sinon on passe au suivant

Le cadre de pile c'est le classique : `push ebp` / `mov ebp, esp` au debut, `pop ebp` / `ret 4` a la fin. Le `ret 4` c'est parce qu'on est en stdcall avec 1 parametre (4 octets).

## StrLen

Encore plus simple : on met eax a 0 avec `xor eax, eax`, on parcourt la chaine et on incremente eax a chaque caractere non nul. A la fin eax contient la longueur, c'est la valeur de retour.

## Point d'entree

Dans le main on appelle d'abord printf pour afficher la chaine originale, puis ToUpperCase pour la modifier, puis encore printf pour afficher le resultat. On appelle aussi StrLen et on empile le resultat (qui est dans eax) pour l'afficher.
