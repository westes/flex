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
/* Test that %option noyyread works in a reentrant C scanner with a
 * prefix: the user's yyread() takes the scanner as its last argument,
 * and the scanner must really call it.
 */
#include <stdio.h>
#include <string.h>
#include "config.h"

static const char *input = "one two three";
static size_t input_pos = 0;
static int calls = 0;
static int words = 0;

static int yyread(char *buf, size_t max_size, yyscan_t yyscanner);

static int yyread(char *buf, size_t max_size, yyscan_t yyscanner) {
  size_t n = strlen(input + input_pos);
  (void) yyscanner;
  ++calls;
  if (n > max_size)
    n = max_size;
  memcpy(buf, input + input_pos, n);
  input_pos += n;
  return (int) n;
}
%}

%option 8bit prefix="test"
%option nounput nomain nodefault noyywrap noinput
%option warn reentrant
%option noyyread

%%

[[:space:]]+   { }
[[:alpha:]]+   { ++words; }

%%

int main(void);

int
main (void)
{
    yyscan_t scanner;

    testlex_init(&scanner);
    testlex(scanner);
    testlex_destroy(scanner);

    if (words != 3 || calls < 1) {
        fprintf(stderr, "*** Error: %d words, %d calls to yyread.\n", words, calls);
        return 1;
    }
    printf("TEST RETURNING OK.\n");
    return 0;
}
