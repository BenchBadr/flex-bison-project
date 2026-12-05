#ifndef TREE_H
#define TREE_H

/* tree.h */

/* list all other node labels, if any */
/* The list must coincide with the string array in tree.c */
/* To avoid listing them twice, see https://stackoverflow.com/a/10966395 */
#define FOREACH_TOKEN(GENERATE) \
    GENERATE(Prog) \
    GENERATE(DeclVars) \
    GENERATE(DeclFoncts) \
    GENERATE(Declarateurs) \
    GENERATE(DeclFonct) \
    GENERATE(EnTeteFonct) \
    GENERATE(Parametres) \
    GENERATE(ListTypVar) \
    GENERATE(Corps) \
    GENERATE(SuiteInstr) \
    GENERATE(Instr) \
    GENERATE(Exp) \
    GENERATE(idExpr) \
    GENERATE(ListExp) \
    GENERATE(Arguments) \
    GENERATE(N_IDENT) \
    GENERATE(N_TYPE) \
    GENERATE(N_VOID) \
    GENERATE(N_OR) \
    GENERATE(N_AND) \
    GENERATE(N_DIVSTAR) \
    GENERATE(N_ADDSUB) \
    GENERATE(N_ORDER) \
    GENERATE(N_EQ) \
    GENERATE(N_NUM) \
    GENERATE(N_NOT) \
    GENERATE(N_CHARACTER)

#define GENERATE_ENUM(token) token,

typedef enum {
    FOREACH_TOKEN(GENERATE_ENUM)
} label_t;

#undef GENERATE_ENUM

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
void printTree(Node *node, int debug);

#define FIRSTCHILD(node) node->firstChild
#define SECONDCHILD(node) node->firstChild->nextSibling
#define THIRDCHILD(node) node->firstChild->nextSibling->nextSibling

#endif