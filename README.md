# I - Difficultés renontrées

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

> *Note au lecteur : ceci est un brouillon, le code final diffère*

```c
if (node->label == N_IDENT || node->label == N_TYPE) {
    printf("%s", node->value);
} else {
printf("%s", StringFromLabel[node->label]);
}
```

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

## 3. Affichage arbre

Segfault sans fin... On ajoute une fonction `printNode`

```c
void printNode(Node *node){
  if (node->label.type == KEYWORD)
    printf("%s", StringFromLabel[node->label.value.label]);
  else if (node->label.type == INT)
    printf("%d", node->label.value.number);
  else if (node->label.type == CHAR)
    printf("\'%c\'", node->label.value.character);
  else // (node->label.type == ID)
    printf("%s", node->label.value.id);
}
```

Et on effectue les modifications nécessaires ailleurs.