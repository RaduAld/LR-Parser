%{
#include <stdio.h>
#include <stdlib.h>
#include <math.h> /* pour pow */
#include "table_symboles.h"

int yyparse();
int yylex();
int yyerror(char *s);

%}

%union {
  long nval;
  char *sval;
}

/* Tokens */
%token <nval> ENTIER
%token <sval> VAR
%token PLUS MINUS MULT DIV EXPON SEMICOLON LB RB MODULO ASSIGN INTERO COLON
%token LBRACKET RBRACKET 

/* Types (Removed expr_modulo, merged into expr_add) */
%type <nval> source list assign expr_add expr_mult expr_pow terminal

%%

/* 1. Point d'entrée */
source: list { 
    print_symbols();
}
;

/* 2. Liste d'instructions */
list: list assign SEMICOLON
    | assign SEMICOLON
    ;

/* 3. Assignation (Associativité Droite) */
assign: VAR ASSIGN assign {
        set_value($1, $3);
        $$ = $3;
    }
    | expr_add { /* Was expr_modulo, now expr_add acts as the top logic level */
        $$ = $1;
    }
    ;

/* 4. Additif & Modulo (Niveau fusionné)
   Permet d'enchainer + et [] de gauche à droite.
   Ex: 5+3[4] -> (5+3) puis [4].
   Ex: 3[4]+1 -> (3[4]) puis +1. 
*/
expr_add: expr_add PLUS expr_mult { 
            $$ = $1 + $3;
        }
        | expr_add MINUS expr_mult { 
            $$ = $1 - $3;
        }
        | expr_add LBRACKET assign RBRACKET {
            if ($3 == 0) {
                fprintf(stderr, "Erreur: Division par zero (modulo)\n");
                $$ = 0;
            } else {
                $$ = $1 % $3;
            }
        }
        | expr_mult { 
            $$ = $1;
        }
        ;

/* 5. Multiplicatif */
expr_mult: expr_mult MULT expr_pow { 
            $$ = $1 * $3;
         }
         | expr_mult DIV expr_pow {
             if ($3 == 0) {
                 fprintf(stderr, "Erreur: Division par zero\n");
                 $$ = 0;
             } else {
                 $$ = $1 / $3;
             }
         }
         | expr_pow { 
            $$ = $1; 
         }
         ;

/* 6. Puissance */
expr_pow: terminal EXPON expr_pow {
        $$ = (long)pow((double)$1, (double)$3);
    }
    | terminal { $$ = $1; }
    ;

/* 7. Terminal */
terminal: ENTIER { $$ = $1; }
        | VAR { 
            $$ = get_value($1);
        }
        | LB assign RB { 
            $$ = $2;
        }
        ;

%%

int yyerror(char *s) {
    fprintf(stderr, "Erreur: %s\n", s);
    fprintf(stdout, "!!! ERREUR !!!\n");
    return 0;
}

int main(void) {
    yyparse();
    return 0;
}