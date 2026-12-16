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
/* Test that once yyinput() has reported the end of input in a C++
   scanner it keeps reporting it, when the stream has no buffer to read
   from. */
#include <iostream>
#include <sstream>
#include "config.h"

#define READS 8

static std::istream none(nullptr);
static int reads_wrong;
static int reads;
%}

%option 8bit c++ noyywrap nodefault warn

%%

a      { int i;
         yyrestart(none);
         for (i = 0; i < READS; i++, reads++)
             if (yyinput() != 0)
                 reads_wrong++;
       }
.|\n   { }

%%

int main(void);

int
main (void)
{
    std::istringstream in("a");
    yyFlexLexer lexer(&in);
    lexer.yylex();
    if (reads != READS || reads_wrong) {
        std::cout << "TEST FAILED: " << reads << " calls to yyinput(), "
                  << reads_wrong << " did not return 0.\n";
        return 1;
    }
    std::cout << "TEST RETURNING OK.\n";
    return 0;
}
