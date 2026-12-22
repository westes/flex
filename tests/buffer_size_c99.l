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
/* Test that yy_create_buffer() refuses a size that cannot be one: a
   buffer holds at least one character, and its memory is two longer than
   that, which has to fit in an int. A size of -1 used to give a buffer
   that the scanner wrote past. */
#include <limits.h>
#include <setjmp.h>
#include <stdio.h>
#include <string.h>
#include "config.h"

static jmp_buf fatal_env;
static const char *fatal_msg;

static void yypanic(const char *, yyscan_t);
%}

%option emit="c99"
%option 8bit nomain noyywrap nounput noinput nodefault noyypanic

%%

.|\n   { }

%%

static void
yypanic(const char *msg, yyscan_t s)
{
    (void) s;
    fatal_msg = msg;
    longjmp(fatal_env, 1);
}

int main(void);

int
main (void)
{
    static const int bad[] = { 0, -1, INT_MIN, INT_MAX - 1, INT_MAX };
    volatile size_t i;
    int errors = 0;
    yyscan_t scanner;

    yylex_init(&scanner);

    for (i = 0; i < sizeof bad / sizeof bad[0]; i++) {
        fatal_msg = NULL;
        if (setjmp(fatal_env) == 0)
            yy_delete_buffer(yy_create_buffer(stdin, bad[i], scanner), scanner);
        if (fatal_msg == NULL
            || strcmp(fatal_msg, "bad buffer size in yy_create_buffer()") != 0) {
            printf("TEST FAILED: size %d: %s.\n", bad[i],
                   fatal_msg ? fatal_msg : "no fatal error");
            errors++;
        }
    }

    /* The smallest size is accepted. */
    fatal_msg = NULL;
    if (setjmp(fatal_env) == 0)
        yy_delete_buffer(yy_create_buffer(stdin, 1, scanner), scanner);
    if (fatal_msg != NULL) {
        printf("TEST FAILED: size 1: %s.\n", fatal_msg);
        errors++;
    }

    yylex_destroy(scanner);
    if (errors)
        return 1;
    printf("TEST RETURNING OK.\n");
    return 0;
}
