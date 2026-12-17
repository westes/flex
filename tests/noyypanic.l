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
/* Test that %option noyypanic lets a scanner made with the default
   skeleton supply its own yypanic(), and that the scanner's fatal
   errors reach it. */
#include <setjmp.h>
#include <stdio.h>
#include <string.h>
#include "config.h"

static jmp_buf fatal_env;
static const char *fatal_msg;
%}

%option 8bit nomain noyywrap nodefault nounput noinput noyypanic
%option stack noyy_top_state

%x INNER

%%

<INITIAL,INNER>"("   yy_push_state(INNER);
<INITIAL,INNER>")"   yy_pop_state();
<INITIAL,INNER>.|\n  ;

%%

static void
yypanic(const char *msg)
{
    fatal_msg = msg;
    longjmp(fatal_env, 1);
}

int main(void);

int
main (void)
{
    YY_BUFFER_STATE buffer = yy_scan_string(")");

    if (setjmp(fatal_env) == 0)
        yylex();
    yy_delete_buffer(buffer);
    if (fatal_msg == NULL
        || strcmp(fatal_msg, "start-condition stack underflow") != 0) {
        printf("TEST FAILED: own yypanic() got %s%s%s.\n",
               fatal_msg ? "\"" : "", fatal_msg ? fatal_msg : "no call",
               fatal_msg ? "\"" : "");
        return 1;
    }
    printf("TEST RETURNING OK.\n");
    return 0;
}
