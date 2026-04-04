# D.b - Factorielle recursive

## Ce qu'on devait faire

Calculer n! de maniere recursive en assembleur.

## Rappel

La factorielle c'est : 0! = 1, et n! = n * (n-1)!

## Comment ca marche

La fonction `factorielle` recoit n dans [ebp+8].

1. On charge n dans eax
2. Si n == 0 (cas de base) : on met 1 dans eax et on retourne
3. Sinon : on decremente eax (n-1), on le push et on appelle factorielle recursivement
4. Au retour, eax contient (n-1)!. On fait `imul eax, [ebp+8]` pour multiplier par n
5. Resultat = n! dans eax

## Deroulement pour n = 3

```
factorielle(3)
  push 2 -> call factorielle(2)
    push 1 -> call factorielle(1)
      push 0 -> call factorielle(0)
        n=0 -> return 1
      eax = 1 * 1 = 1, return 1
    eax = 1 * 2 = 2, return 2
  eax = 2 * 3 = 6, return 6
```

A chaque appel recursif un nouveau cadre de pile est cree (push ebp / mov ebp, esp). C'est comme ca que la recursion marche en assembleur, chaque appel a son propre espace sur la pile avec ses propres parametres.

## Tests

| n | n! |
|---|-----|
| 0 | 1 |
| 1 | 1 |
| 5 | 120 |
| 10 | 3628800 |
