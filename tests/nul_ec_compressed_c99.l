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
/* Test a NUL in compressed tables when its equivalence class is above
   127. Each of the rules for a single byte below gives that byte a class
   of its own, and the class of NUL comes after them all. Held in a char
   it was negative, and the scanner read in front of its tables. */
#include <stdio.h>
#include <stdlib.h>
#include "config.h"

static int high, nuls, others;
%}

%option emit="c99"
%option 8bit nomain nodefault noyywrap noinput nounput

%%

\x01    { high++; }
\x02    { high++; }
\x03    { high++; }
\x04    { high++; }
\x05    { high++; }
\x06    { high++; }
\x07    { high++; }
\x08    { high++; }
\x09    { high++; }
\x0a    { high++; }
\x0b    { high++; }
\x0c    { high++; }
\x0d    { high++; }
\x0e    { high++; }
\x0f    { high++; }
\x10    { high++; }
\x11    { high++; }
\x12    { high++; }
\x13    { high++; }
\x14    { high++; }
\x15    { high++; }
\x16    { high++; }
\x17    { high++; }
\x18    { high++; }
\x19    { high++; }
\x1a    { high++; }
\x1b    { high++; }
\x1c    { high++; }
\x1d    { high++; }
\x1e    { high++; }
\x1f    { high++; }
\x20    { high++; }
\x21    { high++; }
\x22    { high++; }
\x23    { high++; }
\x24    { high++; }
\x25    { high++; }
\x26    { high++; }
\x27    { high++; }
\x28    { high++; }
\x29    { high++; }
\x2a    { high++; }
\x2b    { high++; }
\x2c    { high++; }
\x2d    { high++; }
\x2e    { high++; }
\x2f    { high++; }
\x30    { high++; }
\x31    { high++; }
\x32    { high++; }
\x33    { high++; }
\x34    { high++; }
\x35    { high++; }
\x36    { high++; }
\x37    { high++; }
\x38    { high++; }
\x39    { high++; }
\x3a    { high++; }
\x3b    { high++; }
\x3c    { high++; }
\x3d    { high++; }
\x3e    { high++; }
\x3f    { high++; }
\x40    { high++; }
\x41    { high++; }
\x42    { high++; }
\x43    { high++; }
\x44    { high++; }
\x45    { high++; }
\x46    { high++; }
\x47    { high++; }
\x48    { high++; }
\x49    { high++; }
\x4a    { high++; }
\x4b    { high++; }
\x4c    { high++; }
\x4d    { high++; }
\x4e    { high++; }
\x4f    { high++; }
\x50    { high++; }
\x51    { high++; }
\x52    { high++; }
\x53    { high++; }
\x54    { high++; }
\x55    { high++; }
\x56    { high++; }
\x57    { high++; }
\x58    { high++; }
\x59    { high++; }
\x5a    { high++; }
\x5b    { high++; }
\x5c    { high++; }
\x5d    { high++; }
\x5e    { high++; }
\x5f    { high++; }
\x60    { high++; }
\x61    { high++; }
\x62    { high++; }
\x63    { high++; }
\x64    { high++; }
\x65    { high++; }
\x66    { high++; }
\x67    { high++; }
\x68    { high++; }
\x69    { high++; }
\x6a    { high++; }
\x6b    { high++; }
\x6c    { high++; }
\x6d    { high++; }
\x6e    { high++; }
\x6f    { high++; }
\x70    { high++; }
\x71    { high++; }
\x72    { high++; }
\x73    { high++; }
\x74    { high++; }
\x75    { high++; }
\x76    { high++; }
\x77    { high++; }
\x78    { high++; }
\x79    { high++; }
\x7a    { high++; }
\x7b    { high++; }
\x7c    { high++; }
\x7d    { high++; }
\x7e    { high++; }
\x7f    { high++; }
\x80    { high++; }
\x81    { high++; }
\x82    { high++; }
\x83    { high++; }
\x84    { high++; }
\x85    { high++; }
\x86    { high++; }
\x87    { high++; }
\x88    { high++; }
\x89    { high++; }
\x8a    { high++; }
\x8b    { high++; }
\x8c    { high++; }
\x8d    { high++; }
\x8e    { high++; }
\x8f    { high++; }
\x90    { high++; }
\x91    { high++; }
\x92    { high++; }
\x93    { high++; }
\x94    { high++; }
\x95    { high++; }
\x96    { high++; }
\x97    { high++; }
\x98    { high++; }
\x99    { high++; }
\x9a    { high++; }
\x9b    { high++; }
\x9c    { high++; }
\x9d    { high++; }
\x9e    { high++; }
\x9f    { high++; }
\xa0    { high++; }
\xa1    { high++; }
\xa2    { high++; }
\xa3    { high++; }
\xa4    { high++; }
\xa5    { high++; }
\xa6    { high++; }
\xa7    { high++; }
\xa8    { high++; }
\xa9    { high++; }
\xaa    { high++; }
\xab    { high++; }
\xac    { high++; }
\xad    { high++; }
\xae    { high++; }
\xaf    { high++; }
\xb0    { high++; }
\xb1    { high++; }
\xb2    { high++; }
\xb3    { high++; }
\xb4    { high++; }
\xb5    { high++; }
\xb6    { high++; }
\xb7    { high++; }
\xb8    { high++; }
\xb9    { high++; }
\xba    { high++; }
\xbb    { high++; }
\xbc    { high++; }
\xbd    { high++; }
\xbe    { high++; }
\xbf    { high++; }
\xc0    { high++; }
\xc1    { high++; }
\xc2    { high++; }
\xc3    { high++; }
\xc4    { high++; }
\xc5    { high++; }
\xc6    { high++; }
\xc7    { high++; }
\xc8    { high++; }
\0      { nuls++; }
.|\n    { others++; }

%%

int main(void);

int
main (void)
{
    static const char input[] = { 1, 0, 2, 0 };
    yyscan_t scanner;
    yybuffer b;

    if (YY_NUL_EC <= 127) {
        printf("TEST FAILED: YY_NUL_EC is %d, not above 127.\n",
               (int) YY_NUL_EC);
        return 1;
    }
    yylex_init(&scanner);
    b = yy_scan_bytes(input, sizeof input, scanner);
    yylex(scanner);
    yy_delete_buffer(b, scanner);
    yylex_destroy(scanner);
    if (high != 2 || nuls != 2 || others != 0) {
        printf("TEST FAILED: %d high, %d NUL and %d others, not 2, 2 and "
               "0.\n", high, nuls, others);
        return 1;
    }
    printf("TEST RETURNING OK.\n");
    return 0;
}
