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
/* Test that a buffer made from an empty string can grow. yy_scan_string("")
   and yy_scan_bytes() with a length of 0 make a buffer that holds no
   characters. After yyrestart() the scanner reads a file into it, and
   doubling a size of 0 left it at 0 forever. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "config.h"

static char seen[64];
%}

%option emit="c99"
%option 8bit nomain noyywrap nounput noinput nodefault

%%

[[:alpha:]]+   { strcat(seen, yytext); strcat(seen, "|"); }
.|\n           { }

%%

int main(void);

static int failures;

static void
check(const char *what, const char *expected)
{
    if (strcmp(seen, expected) != 0) {
        printf("TEST FAILED: %s: scanned \"%s\", not \"%s\".\n",
               what, seen, expected);
        failures++;
    }
    seen[0] = '\0';
}

static FILE *
file_with(const char *text)
{
    FILE *f = tmpfile();
    if (f == NULL || fputs(text, f) == EOF) {
        perror("tmpfile");
        exit(1);
    }
    rewind(f);
    return f;
}

int
main (void)
{
    FILE *f;
    yybuffer b;
    yyscan_t scanner;

    yylex_init(&scanner);

    b = yy_scan_string("", scanner);
    f = file_with("one two\n");
    yyrestart(f, scanner);
    yylex(scanner);
    check("after an empty string", "one|two|");
    yy_delete_buffer(b, scanner);
    fclose(f);

    b = yy_scan_bytes("", 0, scanner);
    f = file_with("one two\n");
    yyrestart(f, scanner);
    yylex(scanner);
    check("after an empty bytes", "one|two|");
    yy_delete_buffer(b, scanner);
    fclose(f);

    yylex_destroy(scanner);
    if (failures)
        return 1;
    printf("TEST RETURNING OK.\n");
    return 0;
}
