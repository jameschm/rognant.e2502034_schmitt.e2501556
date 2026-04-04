# D.a - Diviseurs d'un entier

## Ce qu'on devait faire

Lire un entier positif et afficher tous ses diviseurs.

## Comment ca marche

L'algorithme est assez simple :
1. On lit un nombre n avec scanf
2. On fait une boucle avec esi qui va de 1 a n
3. A chaque tour on divise n par esi avec l'instruction `div`
4. Si le reste (dans edx) vaut 0, alors esi est un diviseur et on l'affiche

## L'instruction div

L'instruction `div esi` divise la valeur 64 bits contenue dans edx:eax par esi. Le quotient va dans eax et le reste dans edx. C'est super important de mettre edx a 0 avant avec `xor edx, edx` sinon le resultat sera faux (parce que edx fait partie du dividende).

On utilise esi comme diviseur plutot que eax ou edx parce que ces deux registres sont ecrases par l'instruction div. esi c'est un registre callee-saved donc il est preserve entre les appels a printf.

## Tests

| Entree | Diviseurs affiches |
|--------|-------------------|
| 10 | 1 2 5 10 |
| 12 | 1 2 3 4 6 12 |
| 1 | 1 |
