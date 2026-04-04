# A.d - MessageBox

## Ce qu'on devait faire

Appeler la fonction Windows `MessageBoxA` sans utiliser INVOKE, juste avec des push et call.

## Comment ca marche

MessageBoxA prend 4 parametres : `MessageBoxA(hWnd, lpText, lpCaption, uType)`. On les empile en ordre inverse (convention stdcall) :

1. `push 0` : uType = MB_OK (juste un bouton OK)
2. `push offset msgTitle` : le titre de la boite
3. `push offset msgText` : le texte a afficher
4. `push 0` : hWnd = NULL (pas de fenetre parente)

Puis `call MessageBoxA`.

## Difference avec printf

La grosse difference c'est que MessageBoxA utilise **stdcall** alors que printf utilise **cdecl** :

- **cdecl** (printf) : c'est nous qui devons nettoyer la pile apres avec `add esp, N`
- **stdcall** (MessageBoxA) : c'est la fonction elle-meme qui nettoie la pile (avec `ret 16` en interne)

Du coup apres le call de MessageBoxA on a rien a faire, la pile est deja propre. C'est pratique mais par contre ca veut dire que la fonction peut pas prendre un nombre variable d'arguments (contrairement a printf).
