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
/* Test that a C scanner that uses %option yyterminate compiles and links,
 * and that yyterminate() returns the custom value.
 */
#include <stdio.h>
#include "config.h"
%}

%option noyywrap nounput noinput
%option yyterminate = "return -999"
%%

[[:graph:]]   { return 1; }
.

%%

int main(void);

int main(void) {
    int r = 0;
    yy_scan_string("abc");
    while ((r = yylex()) == 1);
    if (r != -999) {
        printf("TEST FAILED: yylex() returned %d, expected -999\n", r);
        return 1;
    }
    printf("TEST RETURNING OK.\n");
    return 0;
}
