%{
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include "table_symboles.h"

int yyparse();
int yylex();
int yyerror(char *s);
%}

%union {
  long nval;
  char *sval;
}

// Cette ligne doit être modifiée pour donner à bison la bonne priorité/associativité des opérateurs.
%token ENTIER VAR PLUS MINUS MULT DIV EXPON SEMICOLON LB RB MODULO ASSIGN INTERO COLON

/* --- Déclaration des Priorités et Associativités --- */
/* L'ordre est crucial : du plus faible au plus fort priorité */

/* 1. Assignation : priorité la plus faible, associativité droite (a = b = c) */
%right ASSIGN 

/* 2. Modulo "APNEE" : priorité inférieure à l'addition.
   Déclaré %nonassoc car a[b][c] n'est pas standard, mais permet de séparer du PLUS */
%nonassoc LBRACKET RBRACKET

/* 3. Additif : gauche */
%left PLUS MINUS

/* 4. Multiplicatif : gauche */
%left MULT DIV

/* 5. Puissance : droite */
%right EXPON

/* Autres tokens sans priorité spécifique (terminaux simples) */
%token <nval> ENTIER
%token <sval> VAR
%token SEMICOLON LB RB INTERO COLON

/* Tous les calculs se font sur des entiers longs */
%type <nval> prog list expr

%%

/* --- Grammaire Ambiguë --- */

prog: list { print_symbols(); }
    ;

list: list expr SEMICOLON
    | expr SEMICOLON
    ;

/* Une seule règle 'expr' qui contient tout. 
   Bison utilise les priorités ci-dessus pour savoir quoi réduire en premier. */
expr: ENTIER { 
        $$ = $1; 
    }
    | VAR { 
        $$ = get_value($1); 
    }
    | LB expr RB { 
        $$ = $2; 
    }
    | VAR ASSIGN expr { 
        set_value($1, $3);
        $$ = $3;
    }
    | expr PLUS expr { 
        $$ = $1 + $3; 
    }
    | expr MINUS expr { 
        $$ = $1 - $3; 
    }
    | expr MULT expr { 
        $$ = $1 * $3; 
    }
    | expr DIV expr { 
        if ($3 == 0) {
            fprintf(stderr, "Erreur: Division par zero\n");
            $$ = 0;
        } else {
            $$ = $1 / $3;
        }
    }
    | expr EXPON expr { 
        $$ = (long)pow((double)$1, (double)$3); 
    }
    /* Règle du Modulo Spécifique : expr [ expr ] 
       La priorité de LBRACKET est < PLUS, donc 5+3[4] réduit 5+3 avant de voir [ */
    | expr LBRACKET expr RBRACKET {
        if ($3 == 0) {
            fprintf(stderr, "Erreur: Division par zero (modulo)\n");
            $$ = 0;
        } else {
            $$ = $1 % $3;
        }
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