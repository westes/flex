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

/* A scanner for the fuzz target with few rules. Its compressed tables
   are the kind where a NUL once got the wrong meta-equivalence class,
   which the other scanners here do not show. */

%{
#include "fuzz_scanner.h"
%}

%option 8bit reentrant noyywrap nodefault never-interactive yylineno
%option extra-type="struct fuzz_scan *"

%%

\0[^\n]*        { LOG(1); }
[\x80-\xff]+    { LOG(2); }
.|\n            { LOG(3); }

<<EOF>>         { fuzz_log(yyextra, 4, NULL, 0, yylineno); yyterminate(); }

%%

FUZZ_ENTRY
