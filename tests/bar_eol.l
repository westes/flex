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
/* Test rules whose action is '|' next to rules ending in '$'. Such a rule
   is finished before the scanner has read its action, and flex decided
   from the previous rule's action what code to give it: a generated
   scanner could hold unexpanded m4 macros, flex could fail, and
   YY_USER_ACTION ran twice for a match or not at all. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "config.h"

static int setups;
static char seen[128];

#define YY_USER_ACTION setups++;
#define SEEN(c) do { \
        size_t n = strlen(seen); \
        snprintf(seen + n, sizeof seen - n, "%c%d ", c, setups); \
        setups = 0; \
    } while (0)
%}

%option 8bit nomain noyywrap nounput noinput warn

%%

a$      |
b       { SEEN('b'); }
c       |
d$      { SEEN('d'); }
e$      |
f$      { SEEN('f'); }
\n      { setups = 0; }
g$      |

%%

int
main (void)
{
    /* Each match is named for the action that runs, followed by the
       number of times YY_USER_ACTION ran for it. */
    static const char expected[] = "b1 b1 d1 d1 f1 f1 ";

    yy_scan_string("a\nb\nc\nd\ne\nf\ng\n");
    yylex();
    yylex_destroy();
    if (strcmp(seen, expected) != 0 || setups != 0) {
        printf("\nTEST FAILED: got \"%s\", not \"%s\".\n", seen, expected);
        return 1;
    }
    printf("\nTEST RETURNING OK.\n");
    return 0;
}
