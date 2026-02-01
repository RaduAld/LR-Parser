/*
 * assign.lex : Scanner pour analyse des assignations.
 */

%{
#include "assign1.h"
#include <errno.h>
#include <stdlib.h>
#include <string.h>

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
"%"             return(MODULO); /* Gardé au cas où, mais le TP demande [ ] */

"["             return(LBRACKET); /* Ajout pour le modulo specifique */
"]"             return(RBRACKET); /* Ajout pour le modulo specifique */

"("             return(LB);
")"             return(RB);
"="             return(ASSIGN);
";"             return(SEMICOLON);
"?"             return(INTERO);
":"             return(COLON);

[\n\t ]* ; /* throw away whitespace */

.               { // Traiter chaque caractère inconnu comme un point virgule pour l'erreur
                  return(SEMICOLON);
                }
<<EOF>>         { return(EOF); }
%%