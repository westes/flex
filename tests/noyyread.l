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
/* Test that %option noyyread uses a custom yyread(). */
#include <stdio.h>
#include <string.h>
#include "config.h"

int yyread(char *buf, size_t max_size);

static char words[64];
static int nread = 0;

int yyread(char *buf, size_t max_size) {
  int c = getchar();
  (void) max_size;
  ++nread;
  return (c == EOF) ? YY_NULL : (buf[0] = (char) c, 1);
}
%}

%option noyywrap nounput noinput
%option noyyread

%%

[[:graph:]]+  {
  strncat(words, yytext, sizeof(words) - strlen(words) - 2);
  strcat(words, "|");
}
.|\n

%%

int main(void);

int main (void) {
    yylex();
    if (strcmp(words, "hello|world|") != 0 || nread < 12) {
        printf("TEST FAILED: words \"%s\", nread %d\n", words, nread);
        return 1;
    }
    printf("TEST RETURNING OK.\n");
    return 0;
}
