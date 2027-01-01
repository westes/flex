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

/* A scanner for the fuzz target that works with every kind of table. */

%{
#include "fuzz_scanner.h"
%}

%option 8bit reentrant noyywrap nodefault never-interactive yylineno stack
%option extra-type="struct fuzz_scan *"

%x COMMENT STRING
%s WORDS

ID      [[:alpha:]_][[:alnum:]_]*

%%

^"#"[^\n]*$     { LOG(1); return 1; }

"/*"            { LOG(2); yy_push_state(COMMENT, yyscanner); return 1; }
<COMMENT>{
"/*"            {
                    LOG(3);
                    if (yyextra->depth < 50) {
                        yyextra->depth++;
                        yy_push_state(COMMENT, yyscanner);
                    }
                }
"*"+"/"         {
                    LOG(4);
                    if (yyextra->depth > 0)
                        yyextra->depth--;
                    yy_pop_state(yyscanner);
                }
[^*/]+|.|\n     { LOG(5); }
}

\"              { yymore(); BEGIN(STRING); }
<STRING>{
[^"\\\n]+       { yymore(); }
\\(.|\n)        { yymore(); }
\"              { LOG(6); BEGIN(INITIAL); return 1; }
\n              { LOG(7); BEGIN(INITIAL); }
\\              { LOG(8); }
}

"words"         { LOG(9); BEGIN(WORDS); }
<WORDS>"end"    { LOG(10); BEGIN(INITIAL); }
<WORDS>[a-z]+/[ \n]     { LOG(11); return 1; }

"less"[a-z]{3,} { LOG(12); yyless(5); LOG(13); }
"get"           {
                    char c = (char) input(yyscanner);
                    fuzz_log(yyextra, 14, &c, 1, yylineno);
                }
"put"[0-9]      {
                    char c = yytext[3];
                    LOG(15);
                    if (yyextra->depth < 50) {
                        yyextra->depth++;
                        unput(c);
                    }
                }

(?i:"select"|"set")     { LOG(16); }
{ID}            { LOG(17); }
[0-9]+(\.[0-9]*)?([eE][-+]?[0-9]+)?     { LOG(18); return 1; }
\0+             { LOG(19); }
\xff\0          { LOG(20); }
[\x80-\xff]+    { LOG(21); }
.|\n            { LOG(22); }

<<EOF>>         { fuzz_log(yyextra, 23, NULL, 0, yylineno); yyterminate(); }

%%

FUZZ_ENTRY
