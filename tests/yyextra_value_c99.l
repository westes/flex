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
/* This tests %option extra-type with a type that is not a pointer.
   A pointer type would hide the case where the option is ignored,
   since void * converts to any pointer type. A struct passed by value
   does not convert, so the scanner would not compile.
   The input has 8 characters on 2 lines. */

#include <stdio.h>
#include <stdlib.h>
#include "config.h"

struct Counts {
    int chars;
    int lines;
};

%}

%option emit="c99"
%option 8bit prefix="test"
%option nounput nomain noyywrap nodefault noyyinput
%option warn
%option extra-type="struct Counts"

%%

\n       { yyextra.chars++; yyextra.lines++; }
.        { yyextra.chars++; }

%%

int main(void);

int
main (void)
{
    yyscan_t scanner;
    struct Counts counts = { 0, 0 };

    testlex_init(&scanner);
    testset_in(stdin, scanner);
    testset_out(stdout, scanner);
    testset_extra(counts, scanner);
    testlex(scanner);
    counts = testget_extra(scanner);
    testlex_destroy(scanner);

    if (counts.chars != 8 || counts.lines != 2) {
        fprintf(stderr, "TEST FAILED: chars=%d lines=%d\n",
                counts.chars, counts.lines);
        return 1;
    }
    printf("TEST RETURNING OK.\n");
    return 0;
}
