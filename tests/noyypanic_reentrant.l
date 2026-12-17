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
/* Test that %option noyypanic lets a reentrant scanner made with the
   default skeleton supply its own yypanic(), which takes the scanner
   as a second argument, and that the scanner's fatal errors reach it
   with that argument. */
#include <setjmp.h>
#include <stdio.h>
#include <string.h>
#include "config.h"

static jmp_buf fatal_env;
static const char *fatal_msg;
static void *fatal_scanner;
%}

%option 8bit nomain noyywrap nodefault nounput noinput noyypanic
%option reentrant stack noyy_top_state

%x INNER

%%

<INITIAL,INNER>"("   yy_push_state(INNER, yyscanner);
<INITIAL,INNER>")"   yy_pop_state(yyscanner);
<INITIAL,INNER>.|\n  ;

%%

static void
yypanic(const char *msg, yyscan_t yyscanner)
{
    fatal_msg = msg;
    fatal_scanner = yyscanner;
    longjmp(fatal_env, 1);
}

int main(void);

int
main (void)
{
    yyscan_t scanner;
    YY_BUFFER_STATE buffer;

    if (yylex_init(&scanner) != 0) {
        printf("TEST FAILED: yylex_init() failed.\n");
        return 1;
    }
    buffer = yy_scan_string(")", scanner);
    if (setjmp(fatal_env) == 0)
        yylex(scanner);
    yy_delete_buffer(buffer, scanner);
    if (fatal_scanner != scanner) {
        printf("TEST FAILED: own yypanic() did not get the scanner.\n");
        return 1;
    }
    yylex_destroy(scanner);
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
