%{
#include <stdio.h>
#include "util/tree.h"

// interface to the lexer (O'Reilly)
// Page 61
// https://github.com/deploy103/flexAbison/blob/main/book/flex_and_bison.pdf

extern int yylineno;
int yylex(void);
void yyerror(char * msg);

Node *root = NULL;
%}



%union {
    char byte;
    int num;
    char ident[64];
    char comp[3];
}

%token TYPE VOID IDENT
%token IF ELSE WHILE RETURN
%token OR AND EQ ORDER
%token ADDSUB DIVSTAR
%token NUM CHARACTER

// Rules below from E-Learning
// Based on a file provided by E. Laporte

%%
Prog:  DeclVars DeclFoncts
    ;
DeclVars:
       DeclVars TYPE Declarateurs ';'
    |
    ;
Declarateurs:
       Declarateurs ',' IDENT
    |  IDENT
    ;
DeclFoncts:
       DeclFoncts DeclFonct
    |
    ;
DeclFonct:
       EnTeteFonct Corps
    ;
EnTeteFonct:
       TYPE IDENT '(' Parametres ')'
    |  VOID IDENT '(' Parametres ')'
    ;
Parametres:
       VOID
    |  ListTypVar
    ;
ListTypVar:
       ListTypVar ',' TYPE IDENT
    |  TYPE IDENT
    ;
Corps: '{' DeclVars SuiteInstr '}'
    ;
SuiteInstr:
       SuiteInstr Instr
    |
    ;
Instr:
       IDENT '=' Exp ';'
    |  IF '(' Exp ')' Instr
    |  IF '(' Exp ')' Instr ELSE Instr
    |  WHILE '(' Exp ')' Instr
    |  IDENT '(' Arguments  ')' ';'
    |  RETURN Exp ';'
    |  RETURN ';'
    |  '{' SuiteInstr '}'
    |  ';'
    ;
Exp :  Exp OR TB
    |  TB
    ;
TB  :  TB AND FB
    |  FB
    ;
FB  :  FB EQ M
    |  M
    ;
M   :  M ORDER E
    |  E
    ;
E   :  E ADDSUB T
    |  T
    ;    
T   :  T DIVSTAR F 
    |  F
    ;
F   :  ADDSUB F
    |  '!' F
    |  '(' Exp ')'
    |  NUM
    |  CHARACTER
    |  IDENT
    |  IDENT '(' Arguments  ')'
    ;
Arguments:
       ListExp
    |
    ;
ListExp:
       ListExp ',' Exp
    |  Exp
    ;
%%




void yyerror(char *s) {
    fprintf(stderr, "Syntax Error: %s\n", s);
}

int main(void) {
    int result = yyparse();

    if (result == 0 && root != NULL) {
        printTree(root);
        deleteTree(root);
    }

    return result;
}