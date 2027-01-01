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
/* Test a NUL in tables that have meta-equivalence classes but no
   equivalence classes, as made by -Cm. The NUL is then symbol 256, which
   did not get the right meta-equivalence class: a rule could match one
   NUL, but not go on to a second one. */
#include <stdio.h>
#include <stdlib.h>
#include "config.h"

static int runs, others;
%}

%option 8bit noecs meta-ecs
%option nomain nodefault noyywrap noinput nounput

%%

\0[^\n]*        { runs++; if (yyleng != 4) others++; }
[\x80-\xff]+    { others++; }
.|\n            { others++; }

%%

int main(void);

int
main (void)
{
    static const char input[] = { 0, 0, 'a', 0 };
    YY_BUFFER_STATE b;

    if (YY_NUL_EC != 256) {
        printf("TEST FAILED: YY_NUL_EC is %d, not 256.\n",
               (int) YY_NUL_EC);
        return 1;
    }
    b = yy_scan_bytes(input, sizeof input);
    yylex();
    yy_delete_buffer(b);
    if (runs != 1 || others != 0) {
        printf("TEST FAILED: %d runs and %d others, not 1 and 0.\n", runs,
               others);
        return 1;
    }
    printf("TEST RETURNING OK.\n");
    return 0;
}
