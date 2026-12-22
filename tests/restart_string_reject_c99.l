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
/* Test that a yyreject() scanner can go from scanning a string to reading a
   file. Such a scanner cannot make a buffer larger, so the buffer of a
   short string was too small to read the file into, and the scanner
   stopped with "input buffer overflow". */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "config.h"

static char seen[64];
static FILE *next_file;
%}

%option emit="c99"
%option 8bit nomain noyywrap nounput noinput nodefault

%%

"@"            { yyreject(); }
[[:alpha:]]+   { strcat(seen, yytext); strcat(seen, "|"); }
.|\n           { }
<<EOF>>        { if (next_file == NULL)
                     yyterminate();
                 yyrestart(next_file, yyscanner);
                 next_file = NULL; }

%%

int main(void);

static int failures;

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

/* Point the buffer of a string at a file, and scan the file. */
static void
read_file(const char *what, yyscan_t scanner)
{
    FILE *f = file_with("one twelve\n");

    seen[0] = '\0';
    yyrestart(f, scanner);
    yylex(scanner);
    if (strcmp(seen, "one|twelve|") != 0) {
        printf("TEST FAILED: after %s: scanned \"%s\".\n", what, seen);
        failures++;
    }
    fclose(f);
}

int
main (void)
{
    yybuffer b;
    yyscan_t scanner;

    yylex_init(&scanner);

    b = yy_scan_string("", scanner);
    read_file("an empty string", scanner);
    yy_delete_buffer(b, scanner);

    b = yy_scan_bytes("", 0, scanner);
    read_file("no bytes", scanner);
    yy_delete_buffer(b, scanner);

    b = yy_scan_string("x", scanner);
    read_file("a short string", scanner);
    yy_delete_buffer(b, scanner);

    /* The <<EOF>> rule moves on from the string to a file. */
    seen[0] = '\0';
    b = yy_scan_string("three", scanner);
    next_file = file_with("four fifteen\n");
    {
        FILE *f = next_file;

        yylex(scanner);
        fclose(f);
    }
    if (strcmp(seen, "three|four|fifteen|") != 0) {
        printf("TEST FAILED: after <<EOF>>: scanned \"%s\".\n", seen);
        failures++;
    }
    yy_delete_buffer(b, scanner);

    yylex_destroy(scanner);
    if (failures)
        return 1;
    printf("TEST RETURNING OK.\n");
    return 0;
}
