%{
#include <stdio.h>
#include <string.h>
#include "util/tree.h"

// interface to the lexer (O'Reilly)
// Page 61
// https://github.com/deploy103/flexAbison/blob/main/book/flex_and_bison.pdf

extern int yylineno;
int yylex(void);
void yyerror(char * msg);

// extern int yydebug;
// int yydebug = 1;

Node *root = NULL;
%}



%union {
    char value[64];
    char byte;
    Node* node;
}

%token <value> TYPE VOID IDENT        // generalities
%token <value> IF ELSE WHILE RETURN   // conditional blocks
%token <value> OR AND EQ ORDER        // boolean operators
%token <value> ADDSUB DIVSTAR         // arithmetic operators
%token <value> NUM CHARACTER          // basic types

%type <node> Prog DeclVars DeclFoncts Declarateurs DeclFonct

// Rules below from E-Learning
// Based on a file provided by E. Laporte

%%
Prog:  DeclVars DeclFoncts {
        $$ = makeNode(Prog);

        addChild($$, $1);
        // addChild($$, $2);

        root = $$;
    }
    ;
DeclVars:
      DeclVars TYPE Declarateurs ';' {
          $$ = $1;
          addChild($$, $3);
      }
    | {
          $$ = makeNode(DeclVars);
      }
    ;
Declarateurs:
    Declarateurs ',' IDENT {
        $$ = $1;
        Node *node = makeNode(N_IDENT);
        strcpy(node->value, $3);
        addChild($$, node);
    }
  | IDENT {
        $$ = makeNode(Declarateurs);
        Node *node = makeNode(N_IDENT);
        strcpy(node->value, $1);
        addChild($$, node);
    }
;
DeclFoncts:
       DeclFoncts DeclFonct {
            $$ = $1;
       }
    | {
            $$ = NULL;
       }
    ;
DeclFonct:
       EnTeteFonct Corps {
            $$ = NULL;
       }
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
    // extern int yydebug;
    // yydebug = 1;
    int r = yyparse();
    if (r == 0 && root != NULL) {
        printTree(root);
        deleteTree(root);
    }
    return r;
}