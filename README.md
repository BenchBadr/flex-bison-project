# Phase de tests

On génère un nombre conséquent de tests avec l'IA générative. 
On atteint une couverture de `85.69%` avec ces tests.
Ayant demandé à l'IA de les répartir en petits fichiers cela permet
d'identifier les éventuelles fonctionnalités manquantes. 

Ensuite, dans le cas d'un fail, on vérifie si ce test étant pertinent.
On l'enlève du jeu de test, on regarde si la couverture diminue, si non on l'enlève du jeu de test.

## 1. Problèmes identifiés

### 1.1. Missing body while / if

```
int main(void) {
    if (1)
    return 0;
}
```

La grammaire autorisait cette syntaxe. 
En enlevant ce test du dossier la couverture chute à 85.05%. 
On en déduit qu'il ne faut pas l'autoriser. 
On modifie la grammaire en conséquence. 

# II - Difficultés renontrées

À des fins de transparence nous allons détailler dans cette section les difficultés rencontrées pour chaque aspect de la réalisation du projet. 

Avec à chaque fois comment nous y avons remédié, soit par un site web ou référence en ligne. Dans d'autres cas plus délicats avec l'aide de l'IA générative dont l'utilisation sera détaillées à des fins de transparence dans le cas échéant.

Quand l'IA est citée, pour des raisons de présentation sa réponse est souvent tronquée, le contenu en soit n'est pas jugé utile mais plutôt l'information obtenue.

## 1. Écriture du Lexer

Pas de difficulté particulière.
Les TP ont suffit, d'autant plus qu'un exemple très similaire a été traité dans un TP sur machine.

Utilisations de la doc:
- Dragon Book pour la prise en main.
- Pour les commentaire : https://westes.github.io/flex/manual/Start-Conditions.html#Start-Conditions


## 2. Préliminaires pour Bison 

### 2.1 Préparation `tree.h` 

Beaucoup de problèmes rencontrés dans cette partie.
J'ai d'abord décidé de transformer les `label_t` en `char *` mais cela 
crée une ambiguité entre la nature d'un nœud et son contenu. 
Particulièrement problematique car il faudrait des `strcmp` plutôt que simplement comparer des `int`. 

Donc après quelques changements : retour à l'ancienne structure en ajoutant un champ 
`value` qui lui portera... comme son nom l'indique la valeur.

Le print quant à lui se fait conditionnellement selon si le type nécessite un affichage de valeur ou non.

> *Note au lecteur : ceci est un brouillon, le code final diffère, se basant notamment sur un switch*

```c
if (node->label == N_IDENT || node->label == N_TYPE) {
    printf("%s", node->value);
} else {
printf("%s", StringFromLabel[node->label]);
}
```

On adapte [cette solution](https://stackoverflow.com/questions/9907160/how-to-convert-enum-names-to-string-in-c/10966395#10966395) sur StackOverflow pour ne pas avoir à tout refaire dans `tree.h` 

### 2.2 Incompréhension de `%union` (IA)



#### 2.2.1 **Prompt**

```
%union {
    char value[64];
    char byte;
    Node* node;
}

pourquoi on les consrv ailleurs. donne moi un exemple pratique qui illustre la necessité d'avoir byte et value en meme temps
```


#### 2.2.2 **Réponse de l'IA**

Prenons cette expression :

```
result = variable + 42;
```

Ton lexer reconnaît successivement [...]

#### 2.2.3 Prompt (2) 

```
donc on a jamais besoin de byte et value en meme temps en pratique? c juste pour pouvoir exploiter byte ?
```

#### 2.2.4 Réponse IA (2)

[...] Donc oui, byte sert simplement à exploiter directement le caractère de l'opérateur avec %c et $n, sans utiliser un tableau de 64 caractères.

Tu pourrais aussi tout stocker dans value, mais ce serait moins adapté.


## 3. Actions de la grammaire

## 3.1 Récursivité à gauche
*Faux problème*

En écrivant la règle en tête `EnTeteFonc`
J'ai été confronté à cette erreur, 

```
exp-tpc.y: conflicts: 2 shift/reduce
```

La commande suivante a permis de mieux identifier le problème en produisant `exp-tpc.output`, qui renvoie à l'état du parsing où le problème a eu lieu. 

```
bison -d -v exp-tpc.y
```

En réalité, d'après l'état 2

```
Prog: DeclVars . DeclFoncts
DeclVars: DeclVars . TYPE Declarateurs ';'
```

L'ambiguité semble donc provenir `DeclVars` et `DeclFonts`. Cela n'est pas si évident donc on cherche un meilleur moyen d'identifier.


```
First example: DeclVars • TYPE Declarateurs ';' DeclFoncts $end
Shift derivation
  $accept
  ↳ 0: Prog                                                  $end
        ↳ 1: DeclVars                              DeclFoncts
            ↳ 2: DeclVars • TYPE Declarateurs ';'
```

L'ambiguité semble se précise. 
Il ne sait pas si syracuse est une variable ou une fonction. 
```
int syracuse;
```

Le problème était en réalité anodin... j'avais accidentellement rendu la règle `DeclFoncts` annulable. 

### 3.2 Ambiguité

Encore un conflit de shift/reduce. Cette fois il porte sur cet état

```
state 97
   19 Instr: IF '(' Exp ')' Instr .
   20      | IF '(' Exp ')' Instr . ELSE Instr

    ELSE  shift, and go to state 100

    ELSE      [reduce using rule 19 (Instr)]
    $default  reduce using rule 19 (Instr)
```

Je crois reconnaître le problème du Dangling Else (vu dans Grammophone et dans le Dragon Book)

Une simple recherche sur DuckDuckGo : 

> *"Bison how to solve dangling else problem*

Me fournit la [solution suivante](https://stackoverflow.com/questions/17010362/solving-dangling-else-with-bison)

On a donc réglé le problème avec un niveau de précédence.

*Continuons...*



# III - Utilitaires

## 1. Commande pour effectuer le rendu

```
cd .. && zip -r projet.zip projet/ -x "projet/.git/*"
```