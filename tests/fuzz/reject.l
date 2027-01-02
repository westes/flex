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

/* A scanner for the fuzz target that uses REJECT. It also has variable
   trailing context. Only some kinds of table work with these. */

%{
#include <stddef.h>

/* A REJECT scanner cannot make its buffer larger, so the buffer has to
   hold all of the input, and what unput() adds to it. */
#define FUZZ_BUF_SIZE(s, buf_size) ((int) (s)->size + (buf_size) + 64)

#include "fuzz_scanner.h"
%}

%option 8bit reentrant noyywrap nodefault never-interactive yylineno
%option extra-type="struct fuzz_scan *"

%x STRING
%s WORDS

%%

^"#"[^\n]*$     { LOG(1); return 1; }
^"a"+/"b"+      { LOG(2); return 1; }
ab*/bc*         { LOG(3); }
[a-z]+/[0-9]+\n { LOG(4); REJECT; }

"quux"          { LOG(5); REJECT; }
"quu"           { LOG(6); REJECT; }
"qu"            { LOG(7); }
[0-9]{2,8}      { LOG(8); REJECT; }
(.|\n){1,4}"!"  { LOG(9); REJECT; }

"nl"\n*/"x"     { LOG(10); }
[ \n]+/"z"      { LOG(11); REJECT; }

\"              { yymore(); BEGIN(STRING); }
<STRING>{
[^"\\\n]+       { yymore(); }
\\(.|\n)        { yymore(); }
\\?\"           { LOG(12); BEGIN(INITIAL); REJECT; }
\"              { LOG(13); BEGIN(INITIAL); return 1; }
\n              { LOG(14); BEGIN(INITIAL); }
\\              { LOG(15); }
}

"words"         { LOG(16); BEGIN(WORDS); }
<WORDS>"end"    { LOG(17); BEGIN(INITIAL); }
<WORDS>[a-z]+/[ \n]     { LOG(18); return 1; }

"more"          { LOG(19); yymore(); }
"less"[a-z]{3,} { LOG(20); yyless(5); LOG(21); }
"get"           {
                    char c = (char) input(yyscanner);
                    fuzz_log(yyextra, 22, &c, 1, yylineno);
                }
"put"[0-9]      {
                    char c = yytext[yyleng - 1];
                    LOG(23);
                    if (yyextra->depth < 50) {
                        yyextra->depth++;
                        unput(c);
                    }
                }

(?i:"set")      { LOG(24); REJECT; }
[[:alpha:]_][[:alnum:]_]*       { LOG(25); }
[0-9]           { LOG(26); }
\0[^\n]*       { LOG(32); REJECT; }
\0+/\0          { LOG(27); REJECT; }
\0+             { LOG(28); }
\xff\0          { LOG(29); REJECT; }
[\x80-\xff]+    { LOG(30); }
.|\n            { LOG(31); }

<<EOF>>         { fuzz_log(yyextra, 33, NULL, 0, yylineno); yyterminate(); }

%%

FUZZ_ENTRY
