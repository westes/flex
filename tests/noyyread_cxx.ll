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
/* Test that %option noyyread works in a C++ scanner: the user defines
 * yyFlexLexer::yyread(), which FlexLexer.h declares virtual, and the
 * scanner must really call it.
 */
#include <iostream>
#include <string>
#include <string.h>
#include "config.h"

static const char *input = "one two three";
static size_t input_pos = 0;
static int calls = 0;
static int words = 0;
%}

%option c++
%option noyywrap nounput noinput
%option noyyread

%%

[[:space:]]+   { }
[[:alpha:]]+   { ++words; }

%%

int yyFlexLexer::yyread(char *buf, size_t max_size) {
  size_t n = strlen(input + input_pos);
  ++calls;
  if (n > max_size)
    n = max_size;
  memcpy(buf, input + input_pos, n);
  input_pos += n;
  return (int) n;
}

int main () {
    yyFlexLexer lexer;
    lexer.yylex();
    if (words != 3 || calls < 1) {
        std::cout << "TEST FAILED: " << words << " words, " << calls << " calls to yyread\n";
        return 1;
    }
    std::cout << "TEST RETURNING OK.\n";
    return 0;
}
