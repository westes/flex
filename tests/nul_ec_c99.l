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
/* The c99 back end declared YY_NUL_EC, the equivalence class of the NUL
   character, as a char. The class is as large as the character set when
   the scanner does not use equivalence classes, so the value did not fit
   and the scanner indexed its tables with the truncated one. */
#include <stdio.h>
#include <stdlib.h>
#include "config.h"

static int as, nuls, others, bad_length;
%}

%option emit="c99"
%option fast nomain nodefault noyywrap noinput nounput

%%

"a"     { as++; if (yyleng != 1) bad_length++; }
\0      { nuls++; if (yyleng != 1) bad_length++; }
.|\n    { others++; if (yyleng != 1) bad_length++; }

%%

int main(void);

int
main (void)
{
    static const char input[] = { 'a', '\0', 'b', 'a', '\0' };
    yyscan_t scanner;
    yybuffer b;

    /* Check the constant before scanning with it: a scanner that reads a
       NUL with a class of 0 takes the end-of-buffer transition and never
       leaves the end-of-buffer state. */
    if (YY_NUL_EC <= 0) {
        printf("TEST FAILED: YY_NUL_EC is %d, not a positive equivalence "
               "class.\n", (int) YY_NUL_EC);
        return 1;
    }
    yylex_init(&scanner);
    b = yy_scan_bytes(input, sizeof input, scanner);
    yylex(scanner);
    yy_delete_buffer(b, scanner);
    yylex_destroy(scanner);
    if (as != 2 || nuls != 2 || others != 1 || bad_length != 0) {
        printf("TEST FAILED: %d a, %d NUL, %d others and %d bad lengths, "
               "not 2, 2, 1 and 0.\n", as, nuls, others, bad_length);
        return 1;
    }
    printf("TEST RETURNING OK.\n");
    return 0;
}
