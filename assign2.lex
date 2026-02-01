/*
 * assign.lex : Scanner pour analyse des expressions.
 */

%{
#include "assign2.h"
#include <errno.h>
//#include <stdlib.h>
//#include <string.h>

#define YY_SKIP_YYWRAP 1

int yywrap() {
    return 1;
}

%}

%%

[0-9]+          { yylval.nval = atol(yytext); return(ENTIER); }

[a-zA-Z]+       { yylval.sval = strdup(yytext); return(VAR); }

"+"             return(PLUS);
"-"             return(MINUS);
"*"             return(MULT);
"/"             return(DIV);
"^"             return(EXPON);

"["             return(LBRACKET); /* Ajouté pour le modulo */
"]"             return(RBRACKET); /* Ajouté pour le modulo */

"("             return(LB);
")"             return(RB);
"="             return(ASSIGN);
";"             return(SEMICOLON);

[\n\t ]* ; /* Ignorer les espaces */

.               { return(SEMICOLON); }

<<EOF>>         { return(EOF); }
%%



