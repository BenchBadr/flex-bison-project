#ifndef TREE_H
#define TREE_H

/* tree.h */

/* list all other node labels, if any */
/* The list must coincide with the string array in tree.c */
/* To avoid listing them twice, see https://stackoverflow.com/a/10966395 */
typedef enum {
    Prog,
    DeclVars,
    DeclFoncts,
    Declarateurs,
    N_IDENT,
    N_TYPE
} label_t;

typedef struct Node {
  label_t label;
  char value[64];
  struct Node *firstChild, *nextSibling;
  int lineno;
} Node;

Node *makeNode(label_t label);
void addSibling(Node *node, Node *sibling);
void addChild(Node *parent, Node *child);
void deleteTree(Node*node);
void printTree(Node *node);

#define FIRSTCHILD(node) node->firstChild
#define SECONDCHILD(node) node->firstChild->nextSibling
#define THIRDCHILD(node) node->firstChild->nextSibling->nextSibling

#endif