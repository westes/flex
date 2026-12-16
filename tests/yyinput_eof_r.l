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
/* Test yyinput() at the end of input. Once it has reported the end of
   input it must keep reporting it, and reaching the end of a buffer from
   yy_scan_buffer() must not change the buffer or yytext. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "config.h"

#define READS 8

static int probe;
static int got[READS];
static char text_after[16];
static FILE *next_file;
%}

%option warn reentrant
%option 8bit nomain nounput nodefault

%%

[c-z]+ { }
a      { if (probe) {
             int i;
             probe = 0;
             for (i = 0; i < READS; i++)
                 got[i] = input(yyscanner);
             strncpy(text_after, yytext, sizeof text_after - 1);
         }
       }
.|\n   { }

%%

int main(void);

int
yywrap (yyscan_t yyscanner)
{
    if (next_file == NULL)
        return 1;
    yyset_in(next_file, yyscanner);
    next_file = NULL;
    return 0;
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

static int failures;

/* The scanner read "a"; expect yyinput() to have returned the characters
   in rest, and then 0 on every call after that. */
static void
check_reads(const char *what, const char *rest)
{
    int i, len = (int) strlen(rest);
    for (i = 0; i < READS; i++) {
        int expected = i < len ? rest[i] : 0;
        if (got[i] != expected) {
            printf("TEST FAILED: %s: call %d to yyinput() returned %d, expected %d.\n",
                   what, i + 1, got[i], expected);
            failures++;
        }
    }
}

int
main (void)
{
    char buf[16];
    yybuffer b;
    FILE *f;
    yyscan_t scanner;
    yylex_init(&scanner);

    /* A buffer supplied by the program. */
    memset(buf, 0, sizeof buf);
    strcpy(buf, "ab");
    b = yy_scan_buffer(buf, 4, scanner);
    probe = 1;
    yylex(scanner);
    check_reads("string buffer", "b");
    if (strcmp(text_after, "a") != 0) {
        printf("TEST FAILED: string buffer: yytext was \"%s\" at end of input, expected \"a\".\n", text_after);
        failures++;
    }
    if (memcmp(buf, "ab\0\0", 4) != 0) {
        printf("TEST FAILED: string buffer: the program's buffer was changed.\n");
        failures++;
    }
    yy_delete_buffer(b, scanner);
    yylex_destroy(scanner);

    /* The same, but yywrap() supplies a file by assigning yyin. */
    yylex_init(&scanner);
    memset(buf, 0, sizeof buf);
    strcpy(buf, "ab");
    b = yy_scan_buffer(buf, 4, scanner);
    f = next_file = file_with("c");
    probe = 1;
    yylex(scanner);
    check_reads("string buffer, then a file from yywrap()", "bc");
    yylex_destroy(scanner);
    if (memcmp(buf, "ab\0\0", 4) != 0) {
        printf("TEST FAILED: string buffer, then a file from yywrap(): the program's buffer was changed.\n");
        failures++;
    }
    fclose(f);

    /* yylex() reaches the end of the buffer by itself, and the file from
       yywrap() has tokens longer than the buffer. */
    yylex_init(&scanner);
    memset(buf, 0, sizeof buf);
    strcpy(buf, "zz");
    b = yy_scan_buffer(buf, 4, scanner);
    f = next_file = file_with("cdefghijklmnopqrstuvwxyz ab");
    probe = 1;
    yylex(scanner);
    check_reads("string buffer, then a longer file from yywrap()", "b");
    if (memcmp(buf, "zz\0\0", 4) != 0) {
        printf("TEST FAILED: string buffer, then a longer file from yywrap(): the program's buffer was changed.\n");
        failures++;
    }
    yylex_destroy(scanner);
    fclose(f);

    /* A file. */
    yylex_init(&scanner);
    f = file_with("ab");
    yyset_in(f, scanner);
    probe = 1;
    yylex(scanner);
    check_reads("file", "b");
    yylex_destroy(scanner);
    fclose(f);

    if (failures)
        return 1;
    printf("TEST RETURNING OK.\n");
    return 0;
}
