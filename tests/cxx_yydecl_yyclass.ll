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
/* Test that %option yydecl works with %option yyclass and custom yylex() prototypes. */
#include <iostream>
#include <sstream>
#include "config.h"

namespace test_ns {

class DateLexer : public yyFlexLexer {
public:
    DateLexer(std::istream* in, std::ostream* out) : yyFlexLexer(in, out) {}
    long yylex(int dummy);
private:
    using yyFlexLexer::yylex;
};

}
%}

%option 8bit prefix="test"
%option warn c++
%option nomain noinput nounput noyywrap
%option yyclass="test_ns::DateLexer"
%option yydecl="long test_ns::DateLexer::yylex(int dummy)"

%%

[0-9]{4}-[0-9]{2}-[0-9]{2}   { return dummy + 1; }
.|\n                         { return -1; }

%%

int main(void);

int
main (void)
{
    std::istringstream in("2026-12-03");
    std::ostringstream out;
    test_ns::DateLexer lexer(&in, &out);

    long r = lexer.yylex(7);
    if (r != 8) {
        std::cout << "TEST FAILED: yylex(7) returned " << r
                  << ", expected 8.\n";
        return 1;
    }
    std::cout << "TEST RETURNING OK.\n";
    return 0;
}
