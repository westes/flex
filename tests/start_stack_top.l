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
/* Test that yy_top_state() returns the current start condition when
   nothing has been pushed, and the pushed one afterwards, instead of
   reading below the stack. */
#include <stdio.h>
#include "config.h"

static int errors;
static int hits;

#define CHECK(cond, what) \
    do { \
        hits++; \
        if (!(cond)) { \
            printf("TEST FAILED: %s.\n", what); \
            errors++; \
        } \
    } while (0)
%}

%option 8bit nomain noyywrap nodefault nounput noinput stack

%x INNER

%%

<INITIAL>[a-z]  {
    CHECK(yy_top_state() == YY_START && YY_START == INITIAL,
          "empty stack, not the current start condition");
}
<INITIAL>"("    yy_push_state(INNER);
<INNER>[a-z]    {
    CHECK(yy_top_state() == INITIAL && YY_START == INNER,
          "after a push, not the pushed start condition");
}
<INNER>")"      yy_pop_state();
<INITIAL,INNER>.|\n  ;

%%

int main(void);

int
main (void)
{
    yy_scan_string("a(b)c");
    yylex();
    yylex_destroy();
    if (hits != 3) {
        printf("TEST FAILED: %d checks ran, not 3.\n", hits);
        return 1;
    }
    if (errors)
        return 1;
    printf("TEST RETURNING OK.\n");
    return 0;
}
