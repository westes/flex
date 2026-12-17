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
/* Test that %option noyypanic lets a C++ scanner supply its own
   yyFlexLexer::LexerError(), and that the scanner's fatal errors
   reach it. */
#include <iostream>
#include <sstream>
#include <stdexcept>
#include <string>
#include "config.h"
%}

%option warn c++
%option 8bit nomain noyywrap nodefault nounput noinput noyypanic
%option stack noyy_top_state

%x INNER

%%

<INITIAL,INNER>"("   yy_push_state(INNER);
<INITIAL,INNER>")"   yy_pop_state();
<INITIAL,INNER>.|\n  ;

%%

void yyFlexLexer::LexerError(const char *msg)
{
    throw std::runtime_error(msg);
}

int main() {
    std::istringstream in(")");
    yyFlexLexer l(&in);
    std::string msg;

    try {
        l.yylex();
    } catch (const std::runtime_error &e) {
        msg = e.what();
    }
    if (msg != "start-condition stack underflow") {
        std::cout << "TEST FAILED: own LexerError() got \"" << msg
                  << "\".\n";
        return 1;
    }
    std::cout << "TEST RETURNING OK.\n";
    return 0;
}
