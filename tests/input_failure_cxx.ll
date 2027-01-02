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
/* The same test as input_failure, for a C++ scanner with its own
   yyread(). */
#include <cstring>
#include <iostream>
#include "config.h"

static int calls;
%}

%option c++
%option 8bit nomain noyywrap nodefault nounput noinput noyyread

%%

[[:alpha:]]+   { }
.|\n           { }

%%

struct fatal { const char *message; };

class MyLexer : public yyFlexLexer {
protected:
    void LexerError(const char *msg) override { throw fatal{msg}; }
};

int
yyFlexLexer::yyread(char *buf, size_t max_size)
{
    (void) max_size;
    if (calls++ > 0)
        return -1;
    std::memcpy(buf, "abc", 3);
    return 3;
}

int main(void);

int
main (void)
{
    MyLexer lexer;
    const char *msg = nullptr;

    try {
        lexer.yylex();
    } catch (const fatal &f) {
        msg = f.message;
    }
    if (msg == nullptr
        || std::strcmp(msg, "input in flex scanner failed") != 0) {
        std::cout << "TEST FAILED: " << (msg ? msg : "no fatal error")
                  << std::endl;
        return 1;
    }
    std::cout << "TEST RETURNING OK." << std::endl;
    return 0;
}
