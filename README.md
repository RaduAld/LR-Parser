# Instructions

Pour pouvoir compiler le projet sur votre ordinateur, il vous faut installer les librairies flex et bison.

- Sur linux (ubuntu) cela se fait par la commande :
  
  sudo apt-get install flex bison
  
  (ou équivalent sur d'autres distributions)

- Sur mac, ces librairies sont installées en standard. Si ce n'est pas le cas pour vous, cela peut s'installer via homebrew (cf https://brew.sh/index_fr)

  brew install flex bison

- sur windows, je ne sais pas, à vous de chercher.

# Compte rendu

Je vous demande de rédiger votre compte rendu dans ce fichier que vous rendrez avec vos programmes sur caseine. Je vous suggère les éléments suivants:

## Grammaires utilisée pour les différentes étapes

## Partie 1: Grammaire codant les priorité d'opérateurs

### 1. Stratégie de Construction
Pour réaliser l'analyse syntaxique du langage des assignations, j'ai construit une grammaire **non ambiguë** adaptée à l'analyseur Bison (LALR(1)).

**Hiérarchie des priorités (du plus faible au plus fort) :**
1.  **Assignation** (`=`) : associativité à droite.
2.  **Additif et Modulo Spécifique** (`+`, `-`, `[...]`) : Ces opérateurs ont été regroupés au même niveau syntaxique pour gérer correctement l'associativité à gauche lors de leur mélange (ex: `3[4] + 1`). La règle garantit toujours que `5+3[4]` est interprété comme `(5+3)[4]`.
3.  **Multiplicatif** (`*`, `/`) : associativité à gauche.
4.  **Puissance** (`^`) : associativité à droite.
5.  **Atomes** (`( )`, `VAR`, `NUM`) : priorité maximale.

### 2. Définition des Règles (assign1.y)

La grammaire est structurée en cascade. Suite à une correction technique (voir section difficultés), le modulo est géré au sein de l'expression additive :

* **Assignation (Associativité Droite) :**
    La récursivité à droite permet le chaînage (`x = y = z`).
    ```yacc
    assign : VAR ASSIGN assign
           | expr_add
           ;
    ```

* **Additif et Modulo (Associativité Gauche & Fusion) :**
    L'intégration du modulo (`LBRACKET`) directement dans cette règle permet d'alterner additions et modulos (ex: `x = 3[4] + 1`). Le modulo prend `expr_add` en opérande gauche, ce qui capture les additions précédentes (ex: `5+3[4]`).
    ```yacc
    expr_add : expr_add PLUS expr_mult
             | expr_add MINUS expr_mult
             | expr_add LBRACKET assign RBRACKET
             | expr_mult
             ;
    ```

* **Multiplicatif (Associativité Gauche) :**
    Utilisation de la récursivité à gauche standard.
    ```yacc
    expr_mult : expr_mult MULT expr_pow | ... ;
    ```

* **Puissance (Associativité Droite) :**
    Récursivité à droite pour évaluer `2^3^2` comme `2^(3^2)`.
    ```yacc
    expr_pow : terminal EXPON expr_pow | terminal ;
    ```

### 3. Sémantique et Types
* **Types :** Utilisation de `long` pour les valeurs numériques (cohérence avec `table_symboles.h`) et `char*` pour les variables.
* **Table des symboles :** Mise à jour via `set_value` lors des réductions d'assignation et lecture via `get_value` lors des réductions de terminaux.
* **Calculs :** Effectués à la volée dans les actions sémantiques `{ $$ = ... }`.

### 4. Validation et Tests

Le fonctionnement correct des priorités et de l'associativité a été validé avec les cas suivants :

| Test | Expression | Résultat Attendu | Statut |
| :--- | :--- | :--- | :--- |
| **Priorité Std** | `x = 2 + 3 * 4;` | `x = 14` | OK |
| **Associativité ^** | `p = 2 ^ 3 ^ 2;` | `p = 512` | OK |
| **Modulo Spécifique** | `m = 5 + 3 [ 4 ];` | `m = 0` | OK |
| **Mélange Add/Mod** | `x = 3[4*5[4]+1] + 1;` | `x = 1` | OK |
| **Assignation Chaînée** | `a = b = 10;` | `a = 10, b = 10` | OK |
| **Mélange Complexe** | `a = 2 + 2; x = z = (10 - 5 - (y = 2 * 3) + (x = 2) / 10);` | `a=4, y=6, x=-1, z=-1` | OK |
| **Erreur Syntaxique** | `x = 5 * ;` | `Erreur syntaxique... !!! ERREUR !!!` | OK |
| **Division par Zéro** | `d = 10 / 0;` | `Erreur: Division par zero... d = 0` | OK |

## Partie 2: Grammaire ambiguë et Priorités explicites

### 1. Stratégie
Dans cette seconde approche (`assign2.y`), j'ai utilisé une **grammaire ambiguë** simplifiée où toutes les opérations sont définies récursivement sur un unique symbole non-terminal `expr` (ex: `expr -> expr + expr`). 

Pour résoudre les nombreux conflits Shift/Reduce inhérents à cette structure, j'ai utilisé les directives de priorité de Bison. Cette méthode est plus concise à écrire mais nécessite une définition rigoureuse de l'ordre des opérateurs.

### 2. Résolution des conflits (Priorités)
J'ai déclaré les tokens dans l'ordre croissant de priorité suivant :

1.  `%right ASSIGN` : Priorité minimale pour que l'assignation englobe tout le calcul à sa droite.
2.  `%nonassoc LBRACKET` : C'est la particularité du sujet. Pour que `5+3[4]` soit interprété comme `(5+3) modulo 4`, l'opérateur modulo doit avoir une priorité **plus faible** que l'addition. En le plaçant ici, Bison réduira l'addition `5+3` avant de faire le "shift" du crochet `[`.
3.  `%left PLUS MINUS` : Opérateurs arithmétiques standards.
4.  `%left MULT DIV` : Priorité supérieure à l'addition.
5.  `%right EXPON` : Priorité maximale pour les opérateurs binaires (et associativité à droite pour `2^3^2`).

### 3. Comparaison avec la Partie 1
* **Partie 1 (Stratifiée) :** La grammaire est longue, complexe à concevoir, mais l'arbre syntaxique est explicitement correct. Aucun conflit n'est signalé par Bison.
* **Partie 2 (Ambiguë) :** La grammaire est très courte et lisible. Bison génère des conflits (visibles dans `assign2.output`) mais les résout statiquement grâce aux directives fournies.

L'analyse du fichier `assign2.output` (généré avec `-r all`) montre comment Bison utilise ces règles pour décider entre "Shift" (continuer la lecture) et "Reduce" (effectuer le calcul) lors des conflits.

## Difficultés rencontrées

**Problème de hiérarchie stricte entre Modulo et Addition :**
Initialement, j'avais placé le modulo (`expr_modulo`) dans une couche strictement supérieure à l'addition (`expr_add`). Bien que cela fonctionnait pour `5+3[4]`, cela provoquait une erreur de syntaxe pour des expressions comme `3[4] + 1` ou `x = 3*5+1[5] + 5[3]`.
* *Cause :* L'analyseur réduisait `3[4]` en `expr_modulo`, mais la règle d'addition attendait un `expr_mult` ou un `expr_add` (niveau inférieur), rendant impossible l'utilisation du résultat d'un modulo dans une addition ultérieure.
* *Solution :* J'ai fusionné la règle du modulo directement dans `expr_add`. Cela permet au parser de traiter le modulo comme un opérateur de même niveau syntaxique que `+` et `-` (tout en respectant la logique `(A+B)[C]`), assurant ainsi une associativité à gauche correcte pour l'ensemble des opérateurs additifs et modulo.

## Remarques éventuelles

Si nécessaires...