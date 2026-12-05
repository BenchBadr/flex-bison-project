Tests syntaxiquement invalides pour le langage TPC.

Chaque fichier est conçu pour contenir au moins une erreur de syntaxe (et, autant que
possible, une seule erreur principale). Les programmes utilisent les constructions
de la grammaire TPC communiquée : déclarations, fonctions, instructions, expressions
et appels.

À lancer depuis la racine du projet, par exemple :
    for f in tests/syn-err/*.tpc; do
        echo "=== $f"
        bin/tpcas < "$f"
        echo "code retour: $?"
    done

Important :
- Ces fichiers vérifient le rejet syntaxique, pas les erreurs sémantiques.
- Le comportement exact dépend de vos règles Flex (tokens reconnus) et de votre
  grammaire Bison effectivement compilée.
- `return;` est valide dans la grammaire fournie : il n'est donc volontairement
  pas utilisé comme cas d'erreur.
