/*
 * pascal.y: the token names for pascal.lex
 *
 * This is not a grammar for Pascal. It accepts any sequence of tokens,
 * which is enough to try the scanner.
 */

%{
#include <stdio.h>

int yylex(void);
void yyerror(char *message);
%}

%token AND ARRAY _BEGIN CASE CONST DIV DO DOWNTO ELSE END _FILE FOR
%token FUNCTION GOTO IF IN LABEL MOD NIL NOT OF PACKED PROCEDURE PROGRAM
%token RECORD REPEAT SET THEN TO TYPE UNTIL VAR WHILE WITH
%token LEQ GEQ NEQ EQ DOUBLEDOT
%token UNSIGNED_INTEGER REAL HEX_INTEGER STRING IDENTIFIER

%%

tokens : /* empty */
       | tokens token
       ;

token  : AND | ARRAY | _BEGIN | CASE | CONST | DIV | DO | DOWNTO | ELSE
       | END | _FILE | FOR | FUNCTION | GOTO | IF | IN | LABEL | MOD
       | NIL | NOT | OF | PACKED | PROCEDURE | PROGRAM | RECORD | REPEAT
       | SET | THEN | TO | TYPE | UNTIL | VAR | WHILE | WITH
       | LEQ | GEQ | NEQ | EQ | DOUBLEDOT
       | UNSIGNED_INTEGER | REAL | HEX_INTEGER | STRING | IDENTIFIER
       | '*' | '/' | '+' | '-' | ',' | '^' | '.' | ';' | ':' | '(' | ')'
       | '[' | ']'
       ;

%%

int main(void)
{
    return yyparse();
}
