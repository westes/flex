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
/* YY_BUF_SIZE and YY_READ_BUF_SIZE must be integer constant expressions in
   a c99 scanner, so that a program can size an array with them. When they
   were const objects, this file did not compile.
 */
#include <stdio.h>
#include "config.h"
%}

%option emit="c99"
%option 8bit
%option nounput nomain noyywrap noinput
%option warn

%%

.|\n      { }

%%

static char input_buffer[YY_BUF_SIZE];
static char read_buffer[YY_READ_BUF_SIZE];

int main(void);

int
main ( void )
{
    if ( sizeof(input_buffer) < sizeof(read_buffer) ) {
        fprintf(stderr, "*** Error: the input buffer is smaller than a read.\n");
        return 1;
    }
    printf("TEST RETURNING OK.\n");
    return 0;
}
