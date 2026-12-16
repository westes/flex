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
/* Test that yyrestart(NULL) followed by pointing yyin at a new file scans
   the new file. Whether there is a file to read must be decided when the
   scanner reads, not when the buffer is restarted. (#976) */
#include <stdio.h>
#include <stdlib.h>
#include "config.h"

static int words;
static int stop_after_word;
%}

%option 8bit nomain noyywrap nounput nodefault warn

%%

[[:alpha:]]+   { ++words; if (stop_after_word) return 1; }
.|\n           { }

%%

int main(void);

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

static int failures;

static void
check(const char *what, int got, int expected)
{
    if (got != expected) {
        printf("TEST FAILED: %s: got %d, expected %d.\n", what, got, expected);
        failures++;
    }
}

int
main (void)
{
    FILE *a, *b;
    int c;
    

    /* The first file is read to its end. */
    a = file_with("one two\n");
    yyin = (a);
    words = 0;
    yylex();
    check("first file", words, 2);
    yyrestart(NULL);
    fclose(a);
    b = file_with("three four five\n");
    yyin = (b);
    words = 0;
    yylex();
    check("file after end of file", words, 3);
    yyrestart(NULL);
    fclose(b);

    /* The first file is abandoned with input still buffered. */
    a = file_with("six seven eight nine\n");
    yyin = (a);
    words = 0;
    stop_after_word = 1;
    yylex();
    check("abandoned file", words, 1);
    stop_after_word = 0;
    yyrestart(NULL);
    fclose(a);
    b = file_with("ten eleven\n");
    yyin = (b);
    words = 0;
    yylex();
    check("file after an abandoned file", words, 2);
    yyrestart(NULL);
    fclose(b);

    /* With no new file, there is nothing to read. */
    words = 0;
    check("no file: return value", yylex(), 0);
    check("no file: words", words, 0);

    /* The first read from the new file is made by yyinput(). */
    yyrestart(NULL);
    b = file_with("x twelve\n");
    yyin = (b);
    c = input();
    check("yyinput() from the new file", c, 'x');
    words = 0;
    yylex();
    check("rest of the file after yyinput()", words, 1);
    fclose(b);

    yylex_destroy();
    if (failures)
        return 1;
    printf("TEST RETURNING OK.\n");
    return 0;
}
