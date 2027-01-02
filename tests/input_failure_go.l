/*
 * This file is part of flex.
 *
 * Redistribution and use in source and binary forms, with or without
 * modification, are permitted provided that the following conditions
 * are met:
 *
 * 1. Redistributions of source code must retain the above copyright
 *    notice, this list of conditions and the following disclaimer.
 * 2. Redistributions in binary form must reproduce the above copyright
 *    notice, this list of conditions and the following disclaimer in the
 *    documentation and/or other materials provided with the distribution.
 *
 * Neither the name of the University nor the names of its contributors
 * may be used to endorse or promote products derived from this software
 * without specific prior written permission.
 *
 * THIS SOFTWARE IS PROVIDED ``AS IS'' AND WITHOUT ANY EXPRESS OR
 * IMPLIED WARRANTIES, INCLUDING, WITHOUT LIMITATION, THE IMPLIED
 * WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR
 * PURPOSE.
 */

%{
/* The same test as input_failure_c99, for the go back end. Its output
   is C for now, so it is built as C (issue #991). */
#include <setjmp.h>
#include <stdio.h>
#include <string.h>
#include "config.h"

static jmp_buf fatal_env;
static const char *fatal_msg;
static int calls;

/* FlexLexer is a typedef for this, made after this block. */
struct yyguts_t;
static int yyread(char *, size_t, struct yyguts_t *);
static void yypanic(const char *, struct yyguts_t *);
%}

%option emit="go"
%option 8bit nomain noyywrap nodefault nounput noinput noyypanic noyyread

%%

[[:alpha:]]+   { }
.|\n           { }

%%

static int
yyread(char *buf, size_t max_size, FlexLexer *scanner)
{
    (void) max_size;
    (void) scanner;
    if (calls++ > 0)
        return -1;
    memcpy(buf, "abc", 3);
    return 3;
}

static void
yypanic(const char *msg, FlexLexer *scanner)
{
    (void) scanner;
    fatal_msg = msg;
    longjmp(fatal_env, 1);
}

int main(void);

int
main (void)
{
    FlexLexer *scanner;

    yylex_init(&scanner);
    if (setjmp(fatal_env) == 0)
        yylex(scanner);
    yylex_destroy(scanner);
    if (fatal_msg == NULL
        || strcmp(fatal_msg, "input in flex scanner failed") != 0) {
        printf("TEST FAILED: %s.\n", fatal_msg ? fatal_msg : "no fatal error");
        return 1;
    }
    printf("TEST RETURNING OK.\n");
    return 0;
}
