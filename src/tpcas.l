%{
#include <stdio.h>
#include <string.h>
#include "src/tree.h"
#include "tpcas.tab.h"

/**
In this document, the tokens are specified
For each token, the syntax of comments is as follow
    1. What is it for (e.g functions names)
    2. Eventual comments regarding the choices. 
    3. Rule used (regex rule used, e.g "a+"). 
        Only when unusual

This essentially serves as a "mini-rapport".
Since we are not asked to provide a PDF with explanations
this is the way for us to keep a "human feeling" in the code. 


For practical reasons (and limitations of lex) all comments 
are preceeded by a space. (removing it causes issues)


For rules references, only the keyword corresponding
to the rule is mentionned. 
For more details, look for pattern in this page : 
https://westes.github.io/flex/manual/Patterns.html
*/


%}

%option noinput
%option nounput
%option noyywrap

%x  COMMENT


reserved_kw     (if|while)
ident_name      [a-zA-Z_][a-zA-Z0-9_]*
whitespace      [ \t]*

%% 

    /* Rules */
    /*
    1. Comments
    2. Inline comments handled by "ignoring" the rest of the line. 
        Block comments uses start conditions
        Doc for reference : 
        https://westes.github.io/flex/manual/Start-Conditions.html#Start-Conditions
    */

\/\/.* ;
\/\*                            {BEGIN(COMMENT);};
<COMMENT>"*"+"/"                {BEGIN(INITIAL);};




[+-]                    {yylval.byte = yytext[0];return ADDSUB;}
[*/%]                   {yylval.byte = yytext[0];return DIVSTAR;}

"&&"                    {return AND;}
"||"                    {return OR;}
[<>]=?                  {return ORDER;}
[!=]"="                 {return EQ;}




int|char            {strcpy(yylval.value, yytext); return TYPE;}
void                {return VOID;}

return              {return RETURN;}
while               {return WHILE;}
if                  {return IF;}
else                {return ELSE;}




{ident_name}    {strcpy(yylval.value, yytext); return IDENT;}



[0-9]+          { strcpy(yylval.value, yytext); return NUM; }
\'[a-zA-Z0-9]\' {yylval.value[0] = yytext[1];yylval.value[1] = '\0';return CHARACTER;}


    /* Ignore */
    
[ \t\n]+        ;
.               { return yytext[0]; }
%%

