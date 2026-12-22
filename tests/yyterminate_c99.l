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
/* The c99 version of yyterminate: test that yyterminate() returns the value
 * set with %option yyterminate, both when an action calls it and at the end
 * of the input.
 */
#include <stdio.h>
#include "config.h"
%}

%option emit="c99"
%option noyywrap nounput noinput
%option yyterminate = "return -999"
%%

[[:alpha:]]   { return 1; }
;             { yyterminate(); }
.|\n          ;

%%

int main(void);

static int errors;

/* Scan TEXT and check that yylex() returns 1 for each of the WANT letters
   in front of the point where the scanner terminates, and then -999. */
static void
scan(const char *text, int want)
{
    yyscan_t scanner;
    int r, letters = 0;

    yylex_init(&scanner);
    yy_scan_string(text, scanner);
    while ((r = yylex(scanner)) == 1)
        letters++;
    if (r != -999 || letters != want) {
        printf("TEST FAILED: scanning \"%s\", yylex() returned %d after %d"
               " letters, expected -999 after %d\n", text, r, letters, want);
        errors++;
    }
    yylex_destroy(scanner);
}

int
main (void)
{
    scan("abc", 3);
    scan("ab;c", 2);
    if (errors)
        return 1;
    printf("TEST RETURNING OK.\n");
    return 0;
}
