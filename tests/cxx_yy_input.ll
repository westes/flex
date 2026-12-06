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
/* Test that a C++ scanner with custom YY_INPUT compiles and
 * links. FlexLexer.h declares virtual member yyread() - it must be
 * defined in generated code even if not used by YY_INPUT.
 */
#include <stdio.h>
#include <iostream>
#include <string>
#include "config.h"

static std::string words;
static int calls = 0;

#define YY_INPUT(buf, result, max_size) \
{ \
  int c = getchar(); \
  ++calls; \
  result = (c == EOF) ? YY_NULL : (buf[0] = (char) c, 1); \
}
%}

%option c++
%option noyywrap nounput noinput

%%

[[:graph:]]+  { words += yytext; words += '|'; }
.|\n

%%

int main () {
    yyFlexLexer lexer;
    lexer.yylex();
    if (words != "hello|world|" || calls < 12) {
        std::cout << "TEST FAILED: words \"" << words << "\", " << calls << " calls\n";
        return 1;
    }
    std::cout << "TEST RETURNING OK.\n";
    return 0;
}
