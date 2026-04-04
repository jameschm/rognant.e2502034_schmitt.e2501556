# C.a/b - Fonction myst (Fibonacci)

## Ce qu'on devait faire

Traduire une fonction C en assembleur, identifier ce qu'elle calcule, et verifier avec des exemples.

## La fonction C d'origine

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

## Traduction en assembleur

On alloue 16 octets sur la pile pour les 4 variables locales avec `sub esp, 16` :

| Adresse | Variable | Role |
|---------|----------|------|
| [ebp+8] | n | parametre d'entree |
| [ebp-4] | i | compteur de boucle |
| [ebp-8] | j | avant-dernier terme |
| [ebp-12] | k | dernier terme |
| [ebp-16] | l | variable temporaire |

La boucle for est faite avec `cmp` / `jg` pour tester `i <= n`, et `jmp` pour revenir au debut. Le retour est dans eax.

## Identification

En fait cette fonction calcule le **n-ieme nombre de Fibonacci**. Les variables j et k representent deux termes consecutifs de la suite, et a chaque iteration on fait l = j + k, puis j = k, k = l. C'est la recurrence classique F(n) = F(n-1) + F(n-2).

## Verification pour n = 10

| i | j | k | l = j+k |
|---|---|---|---------|
| init | 1 | 1 | - |
| 3 | 1 | 1 | 2 |
| 4 | 1 | 2 | 3 |
| 5 | 2 | 3 | 5 |
| 6 | 3 | 5 | 8 |
| 7 | 5 | 8 | 13 |
| 8 | 8 | 13 | 21 |
| 9 | 13 | 21 | 34 |
| 10 | 21 | 34 | **55** |

myst(10) = 55 = F(10), ca marche bien.
