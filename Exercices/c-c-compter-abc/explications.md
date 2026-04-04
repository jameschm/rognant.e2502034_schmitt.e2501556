# C.c - Compter les lettres a, b, c

## Ce qu'on devait faire

Ecrire une fonction qui prend une chaine en parametre et qui renvoie le nombre de 'a' dans eax, de 'b' dans ebx, et de 'c' dans ecx. Les compteurs doivent etre des variables locales sur la pile.

## Comment ca marche

On alloue 3 variables locales avec `sub esp, 12` :
- [ebp-4] : compteur de 'a'
- [ebp-8] : compteur de 'b'
- [ebp-12] : compteur de 'c'

On initialise tout a 0. Ensuite on parcourt la chaine avec esi comme pointeur. Pour chaque caractere on fait une chaine de comparaisons : `cmp al, 'a'` / `jne test_b`, `cmp al, 'b'` / `jne test_c`, etc. Quand on trouve une correspondance on incremente le bon compteur.

A la fin avant de sortir on transfère les compteurs dans les registres de retour : eax pour 'a', ebx pour 'b', ecx pour 'c'.

## Pourquoi des variables locales

La consigne demandait d'utiliser des variables locales et pas directement les registres comme compteurs. C'est parce que dans un vrai programme les registres peuvent etre ecrases par d'autres appels de fonction, alors que les variables sur la pile sont protegees.

## Tests

| Mot | a | b | c |
|-----|---|---|---|
| "aabcccba" | 3 | 2 | 3 |
| "abcabc" | 2 | 2 | 2 |
| "aaaa" | 4 | 0 | 0 |
| "bbbcc" | 0 | 3 | 2 |
| "" | 0 | 0 | 0 |

Tous les tests passent.
