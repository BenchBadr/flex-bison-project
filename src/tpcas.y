%{
#include <stdio.h>
#include <string.h>
#include "src/tree.h"
#include "src/help.h"

// interface to the lexer (O'Reilly)
// Page 61
// https://github.com/deploy103/flexAbison/blob/main/book/flex_and_bison.pdf

extern int yylineno;
int yylex(void);
void yyerror(char * msg);

// extern int yydebug;
int yydebug = 0;

Node *root = NULL;
%}


%debug
%union {
    char value[64];
    char byte;
    Node* node;
}
         
%nonassoc LOWER_THAN_ELSE
%nonassoc ELSE                        // https://stackoverflow.com/questions/17010362/solving-dangling-else-with-bison

%token <value> TYPE VOID IDENT        // generalities
%token <value> IF ELSE WHILE RETURN   // conditional blocks
%token <value> OR AND EQ ORDER        // boolean operators
%token <value> NUM CHARACTER          // basic types


%token <byte> ADDSUB DIVSTAR           // arithmetic operators

%type <node> Prog DeclVars DeclFoncts Declarateurs DeclFonct
%type <node> Instr Corps Parametres EnTeteFonct SuiteInstr
%type <node> ListTypVar TB FB E T F M
%type <node> ListExp Arguments Exp

// Rules below from E-Learning
// Based on a file provided by E. Laporte

%%
Prog:  DeclVars DeclFoncts {
        $$ = makeNode(Prog);

        addChild($$, $1);
        addChild($$, $2);

        root = $$;
    }
    ;
DeclVars:
      DeclVars TYPE Declarateurs ';' {
                $$ = $1;

                Node *type = makeNode(N_TYPE);
                strcpy(type->value, $2);

                addChild($$, type);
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
          addChild($$, $2);
      }
    | DeclFonct {
          $$ = makeNode(DeclFoncts);
          addChild($$, $1);
      }
    ;
DeclFonct:
       EnTeteFonct Corps {
        Node *cur = makeNode(DeclFonct);
        addChild(cur, $1); addChild(cur, $2);
        $$ = cur;
       }
    ;
EnTeteFonct:
      TYPE IDENT '(' Parametres ')' {
            Node *entete = makeNode(EnTeteFonct);

            Node *type = makeNode(N_TYPE);
            Node *ident = makeNode(N_IDENT);

            strcpy(type->value, $1);
            strcpy(ident->value, $2);


            addChild(entete, type);
            addChild(entete, ident);
            addChild(entete, $4); // parametres

            $$ = entete;
      }
    | VOID IDENT '(' Parametres ')' {
            Node *entete = makeNode(EnTeteFonct);

            Node *type = makeNode(N_VOID);
            Node *ident = makeNode(N_IDENT);

            strcpy(type->value, $1);
            strcpy(ident->value, $2);


            addChild(entete, type);
            addChild(entete, ident);
            addChild(entete, $4); // parametres
            
            $$ = entete;
      }
    ;
Parametres:
      VOID {
          $$ = makeNode(Parametres);
          // pas besoin de add child 
          // rien dans la liste de param
      }
    | ListTypVar {
        $$ = NULL; {
            $$ = makeNode(Parametres);
            addChild($$, $1);
        }
      }
    ;
ListTypVar:
      ListTypVar ',' TYPE IDENT {
          $$ = $1;

          Node *type = makeNode(N_TYPE);
          strcpy(type->value, $3);

          Node *ident = makeNode(N_IDENT);
          strcpy(ident->value, $4);

          addChild($$, type);
          addChild($$, ident);
      }
    | TYPE IDENT {
          $$ = makeNode(ListTypVar);

          Node *type = makeNode(N_TYPE);
          strcpy(type->value, $1);

          Node *ident = makeNode(N_IDENT);
          strcpy(ident->value, $2);

          addChild($$, type);
          addChild($$, ident);
      }
    ;
Corps: '{' DeclVars SuiteInstr '}' {
        $$ = makeNode(Corps);
        addChild($$, $2);
        addChild($$, $3);
    }
    ;
SuiteInstr:
       SuiteInstr Instr {addChild($1, $2);}
    |  {$$ = makeNode(SuiteInstr);}
    ;
Instr:
       IDENT '=' Exp ';' {
            Node* cur = makeNode(Instr);
            Node* ident = makeNode(N_IDENT);

            strcpy(ident->value, $1);

            addChild(cur, ident);
            addChild(cur, $3);
            $$ = cur;
        }
    |  IF '(' Exp ')' Instr %prec LOWER_THAN_ELSE {
            Node* cur = makeNode(Instr);
            addChild(cur, $3);
            addChild(cur, $5);
            $$ = cur;
        }
    |  IF '(' Exp ')' Instr ELSE Instr {
            Node* cur = makeNode(Instr);
            addChild(cur, $3);
            addChild(cur, $5);
            addChild(cur, $7);
            $$ = cur;
        }
    | WHILE '(' Exp ')' Instr {
            Node* cur = makeNode(Instr);
            addChild(cur, $3);
            addChild(cur, $5);
            $$ = cur;
        }
    |  IDENT '(' Arguments ')' ';' {
            Node* cur = makeNode(Instr);
            Node* ident = makeNode(N_IDENT);

            strcpy(ident->value, $1);

            addChild(cur, ident);
            addChild(cur, $3);
            $$ = cur;
        }
    |  RETURN Exp ';' {
            Node* cur = makeNode(Instr);
            addChild(cur, $2);
            $$ = cur;
        }
    |  RETURN ';' {
            $$ = makeNode(Instr);
        }
    |  '{' SuiteInstr '}' {
            Node* cur = makeNode(Instr);
            addChild(cur, $2);
            $$ = cur;
        }
    |  ';' {
            $$ = makeNode(Instr);
        }
    ;
Exp:
      Exp OR TB {
          Node* oper = makeNode(N_OR);
          addChild(oper, $1);
          addChild(oper, $3);
          $$ = oper;
      }
    | TB { $$ = $1; }
    ;

TB:
      TB AND FB {
          Node* oper = makeNode(N_AND);
          addChild(oper, $1);
          addChild(oper, $3);
          $$ = oper;
      }
    | FB { $$ = $1; }
    ;

FB:
      FB EQ M {
          Node* oper = makeNode(N_EQ);
          addChild(oper, $1);
          addChild(oper, $3);
          $$ = oper;
      }
    | M { $$ = $1; }
    ;

M:
      M ORDER E {
          Node* oper = makeNode(N_ORDER);
          addChild(oper, $1);
          addChild(oper, $3);
          $$ = oper;
      }
    | E { $$ = $1; }
    ;

E:
      E ADDSUB T {
          Node* oper = makeNode(N_ADDSUB);
          addChild(oper, $1);
          addChild(oper, $3);
          $$ = oper;
      }
    | T { $$ = $1; }
    ;

T:
      T DIVSTAR F {
          Node* oper = makeNode(N_DIVSTAR);
          addChild(oper, $1);
          addChild(oper, $3);
          $$ = oper;
      }
    | F { $$ = $1; }
    ;
F   :  ADDSUB F {
            Node *cur = makeNode(N_ADDSUB);


            cur->value[0] = $1;          // '+' ou '-'
            cur->value[1] = '\0';

            addChild(cur, $2);
            $$ = cur;
        }
    |  '!' F {
            Node *cur = makeNode(N_NOT);
            addChild(cur, $2);
            $$ = cur;
        }
    |  '(' Exp ')' { $$ = $2; }
    |  NUM {
            Node *cur = makeNode(N_NUM);
            strcpy(cur->value, $1);
            $$ = cur;
        }
    |  CHARACTER {
            Node *cur = makeNode(N_CHARACTER);
            strcpy(cur->value, $1);
            $$ = cur;
        }
    |  IDENT {
            $$ = makeNode(N_IDENT);
            strcpy($$->value, $1);
        }
    |  IDENT '(' Arguments ')' {
            Node *cur = makeNode(N_IDENT);
            strcpy(cur->value, $1);
            addChild(cur, $3);  
            $$ = cur;
        }
    ;
Arguments:
       ListExp {
        Node *cur = makeNode(Arguments);
        addChild(cur, $1);
        $$ = cur;
    }
    | {$$ = makeNode(Arguments);}
    ;
ListExp:
       ListExp ',' Exp {
        //addChild($1, $3);
        addSibling($1, $3);
        $$ = $1;
    }
    |  Exp {
        //Node *cur = makeNode(ListExp);
        //addChild(cur, $1);
        $$ = $1;//cur;
    }
    ;
%%


void yyerror(char *s) {
    fprintf(stderr, "Syntax Error: %s at line %d\n", s, yylineno);
}

int main(int argc, char **argv) {
    int options[OPT_COUNT] = {0};

    int r = printHelp(argc, argv, options);

    if (r != 0 || options[OPT_HELP]) {
        return r;
    }

    int res = yyparse();

    if (res == 0 && root != NULL) {
        if (options[OPT_TREE]) {
            printTree(root, options[OPT_DEBUG]);
        }

        deleteTree(root);
    }

    return res;
}