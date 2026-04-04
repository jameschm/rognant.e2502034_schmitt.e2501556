# A.a/b/c - HelloWorld

## Ce qu'on devait faire

Comprendre comment marche un appel de fonction en assembleur et regarder ce qui se passe sur la pile dans le debugger.

## Comment ca marche

Le programme affiche "Hello World" avec un nombre en utilisant `printf` de la librairie C. Pour appeler cette fonction il faut empiler les arguments dans l'ordre inverse (de droite a gauche) :

1. `push 42` : on empile le nombre (deuxieme argument de printf)
2. `push offset Phrase` : on empile l'adresse de la chaine de format (premier argument)
3. `call crt_printf` : on appelle la fonction

Apres l'appel il faut normalement nettoyer la pile avec `add esp, 8` parce que printf utilise la convention cdecl (c'est l'appelant qui doit nettoyer). Ici on le fait pas parce que le programme se termine juste apres donc c'est pas grave.

## La pile pendant l'appel

Quand on fait le call, la pile ressemble a ca :

```
ESP ->  [ adresse de retour ]   <- empilee par call
        [ offset Phrase     ]   <- argument 1 (format)
        [ 42                ]   <- argument 2 (nombre)
        [ ...               ]   <- ancien contenu
```

A l'interieur de printf les arguments sont lus avec `[esp+4]`, `[esp+8]` etc.

## Remarque

Ce programme utilise `INVOKE` parce que c'est l'exemple de base du cours. Dans les exercices suivants on fait tout a la main avec push/call.
