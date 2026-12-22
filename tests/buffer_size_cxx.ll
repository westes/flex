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
/* Test that yy_create_buffer() refuses a size that cannot be one: a
   buffer holds at least one character, and its memory is two longer than
   that, which has to fit in an int. A size of -1 used to give a buffer
   that the scanner wrote past. */
#include <climits>
#include <cstring>
#include <iostream>
#include <sstream>
#include "config.h"
%}

%option 8bit prefix="test"
%option warn c++
%option nomain noinput nounput noyywrap nodefault

%%

.|\n   { }

%%

struct fatal { const char *message; };

class MyLexer : public yyFlexLexer {
protected:
    void LexerError(const char *msg) override { throw fatal{msg}; }
};

static const char *
create(MyLexer &lexer, std::istream &in, int size)
{
    try {
        lexer.yy_delete_buffer(lexer.yy_create_buffer(in, size));
    } catch (const fatal &f) {
        return f.message;
    }
    return nullptr;
}

int main(void);

int
main (void)
{
    const int bad[] = { 0, -1, INT_MIN, INT_MAX - 1, INT_MAX };
    std::istringstream in("a");
    MyLexer lexer;
    int errors = 0;

    for (int size : bad) {
        const char *msg = create(lexer, in, size);
        if (msg == nullptr
            || std::strcmp(msg, "bad buffer size in yy_create_buffer()") != 0) {
            std::cout << "TEST FAILED: size " << size << ": "
                      << (msg ? msg : "no fatal error") << std::endl;
            errors++;
        }
    }

    /* The smallest size is accepted. */
    if (const char *msg = create(lexer, in, 1)) {
        std::cout << "TEST FAILED: size 1: " << msg << std::endl;
        errors++;
    }

    if (errors)
        return 1;
    std::cout << "TEST RETURNING OK." << std::endl;
    return 0;
}
