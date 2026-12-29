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
/* Test that a buffer made from a string counts from line 1, as one made
   from a file does. A reentrant scanner keeps yylineno and yycolumn in the
   buffer, and yy_scan_buffer() never set them, so they began at whatever
   the heap held: zero in a buffer the allocator had not handed out before,
   and the count the previous string ended with in one it had. */
#include <stdio.h>
#include <stdlib.h>
#include "config.h"
%}

%option 8bit reentrant yylineno
%option nomain noyywrap nounput noinput nodefault warn

%%

[[:alpha:]]+   { }
.|\n           { }

%%

int main(void);

static int failures;

static void
check(const char *what, int got, int expected)
{
    if (got != expected) {
        printf("TEST FAILED: %s is %d, not %d.\n", what, got, expected);
        failures++;
    }
}

int
main (void)
{
    yyscan_t scanner;
    yybuffer b;

    yylex_init(&scanner);

    b = yy_scan_string("alpha\nbeta\ngamma\n", scanner);
    check("the line of a new string buffer", yyget_lineno(scanner), 1);
    check("the column of a new string buffer", yyget_column(scanner), 0);
    yylex(scanner);
    check("the line at the end of the string", yyget_lineno(scanner), 4);
    yy_delete_buffer(b, scanner);

    /* The next string counts from the first line too, instead of going on
       from where the buffer before it stopped. */
    b = yy_scan_string("delta\n", scanner);
    check("the line of the string after it", yyget_lineno(scanner), 1);
    yy_delete_buffer(b, scanner);

    yylex_destroy(scanner);
    if (failures)
        return 1;
    printf("TEST RETURNING OK.\n");
    return 0;
}
