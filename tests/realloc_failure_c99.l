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
/* Test that a scanner whose yyrealloc() fails still holds the old block,
   so that yylex_destroy() frees everything. The scanner's memory comes
   from the functions below, which count the blocks that are in use and
   put guard bytes after each one. */
#include <setjmp.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "config.h"

enum { guard = 16 };
union header { size_t size; long double align; };

static int live;
static int fail_realloc;
static int errors;
static jmp_buf fatal_env;
static const char *fatal_msg;
static size_t longest;

void *yyalloc(size_t, yyscan_t);
void *yyrealloc(void *, size_t, yyscan_t);
void yyfree(void *, yyscan_t);
static void yypanic(const char *, yyscan_t);
%}

%option emit="c99"
%option 8bit nomain noyywrap nounput noinput nodefault noyypanic
%option stack noyy_top_state bufsize=16
%option noyyalloc noyyrealloc noyyfree

%x OTHER

%%

<*>[[:alpha:]]+   { longest = strlen(yytext); }
<*>.|\n           { }

%%

static void
yypanic(const char *msg, yyscan_t s)
{
    (void) s;
    fatal_msg = msg;
    longjmp(fatal_env, 1);
}

int main(void);

static void
check_guard(union header *h)
{
    const unsigned char *p = (const unsigned char *) (h + 1) + h->size;
    int i;

    for (i = 0; i < guard; i++) {
        if (p[i] != 0xa5) {
            printf("TEST FAILED: a block was written past its end.\n");
            errors++;
            return;
        }
    }
}

void *
yyalloc(size_t n, yyscan_t s)
{
    union header *h = malloc(sizeof *h + n + guard);

    (void) s;
    if (h == NULL)
        return NULL;
    h->size = n;
    memset((unsigned char *) (h + 1) + n, 0xa5, guard);
    live++;
    return h + 1;
}

void *
yyrealloc(void *ptr, size_t n, yyscan_t s)
{
    union header *h;

    (void) s;
    if (ptr == NULL)
        return yyalloc(n, s);
    if (fail_realloc)
        return NULL;
    h = (union header *) ptr - 1;
    check_guard(h);
    h = realloc(h, sizeof *h + n + guard);
    if (h == NULL)
        return NULL;
    h->size = n;
    memset((unsigned char *) (h + 1) + n, 0xa5, guard);
    return h + 1;
}

void
yyfree(void *ptr, yyscan_t s)
{
    union header *h;

    (void) s;
    if (ptr == NULL)
        return;
    h = (union header *) ptr - 1;
    check_guard(h);
    free(h);
    live--;
}

static void
expect_fatal(const char *what, const char *expected)
{
    if (fatal_msg == NULL || strcmp(fatal_msg, expected) != 0) {
        printf("TEST FAILED: %s: %s.\n", what,
               fatal_msg ? fatal_msg : "no fatal error");
        errors++;
    }
    fatal_msg = NULL;
}

static void
expect_all_freed(const char *what)
{
    if (live != 0) {
        printf("TEST FAILED: %s: %d blocks were not freed.\n", what, live);
        errors++;
    }
    live = 0;
}

/* A token longer than the input buffer makes the buffer grow. */
static void
input_buffer(void)
{
    static const char word[] = "abcdefghijklmnopqrstuvwxyzabcdefghijklmnop";
    FILE *f = tmpfile();
    yyscan_t scanner;

    if (f == NULL || fputs(word, f) == EOF) {
        perror("tmpfile");
        exit(1);
    }
    rewind(f);
    yylex_init(&scanner);
    yyset_in(f, scanner);
    fail_realloc = 1;
    if (setjmp(fatal_env) == 0)
        yylex(scanner);
    fail_realloc = 0;
    expect_fatal("input buffer", "fatal error - scanner input buffer overflow");
    yylex_destroy(scanner);
    expect_all_freed("input buffer");
    fclose(f);
}

/* The stack holds 25 start conditions before it has to grow. */
static void
start_stack(void)
{
    int i;
    yyscan_t scanner;

    yylex_init(&scanner);

    for (i = 0; i < 25; i++)
        yy_push_state(OTHER, scanner);
    fail_realloc = 1;
    if (setjmp(fatal_env) == 0)
        yy_push_state(OTHER, scanner);
    fail_realloc = 0;
    expect_fatal("start stack", "out of memory expanding start-condition stack");

    /* The stack can still grow, and holds what it did. */
    for (i = 0; i < 25; i++)
        yy_push_state(OTHER, scanner);
    for (i = 0; i < 50; i++)
        yy_pop_state(scanner);
    yylex_destroy(scanner);
    expect_all_freed("start stack");
}

/* The second buffer pushed makes the buffer stack grow. */
static void
buffer_stack(void)
{
    yybuffer first, second;
    yyscan_t scanner;

    yylex_init(&scanner);

    first = yy_create_buffer(stdin, 16, scanner);
    second = yy_create_buffer(stdin, 16, scanner);
    yypush_buffer_state(first, scanner);
    fail_realloc = 1;
    if (setjmp(fatal_env) == 0)
        yypush_buffer_state(second, scanner);
    fail_realloc = 0;
    expect_fatal("buffer stack",
                 "out of dynamic memory in yyensure_buffer_stack()");
    yy_delete_buffer(second, scanner);
    yylex_destroy(scanner);
    expect_all_freed("buffer stack");
}

int
main (void)
{
    input_buffer();
    start_stack();
    buffer_stack();
    if (errors)
        return 1;
    printf("TEST RETURNING OK.\n");
    return 0;
}
