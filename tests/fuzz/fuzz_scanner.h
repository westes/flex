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

/* Shared by the fuzz target and the scanners it runs. See fuzz_scanner.c. */

#ifndef FUZZ_SCANNER_H
#define FUZZ_SCANNER_H

#include <stddef.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

struct fuzz_scan {
    const unsigned char *data;  /* what to scan */
    size_t size;
    size_t pos;                 /* how much of it YY_INPUT has returned */
    size_t chunk;               /* the most that YY_INPUT returns at once */
    unsigned char *trace;       /* the rules that matched, and the text */
    size_t used;
    size_t room;
    int depth;                  /* limits the start stack and yyunput() */
};

void fuzz_log(struct fuzz_scan *s, int rule, const char *text, size_t len,
              int lineno);
size_t fuzz_read(struct fuzz_scan *s, char *buf, size_t max);

#define YY_INPUT(buf, result, max_size) \
    ((result) = fuzz_read(yyextra, (buf), (size_t) (max_size)))

/* No input should get a scanner to give up. */
#define YY_FATAL_ERROR(msg) \
    do { fprintf(stderr, "scanner: %s\n", (msg)); abort(); } while (0)

#define LOG(rule) \
    fuzz_log(yyextra, (rule), yytext, (size_t) yyleng, yylineno)

/* A scanner can define its own, to get a larger buffer. */
#ifndef FUZZ_BUF_SIZE
#define FUZZ_BUF_SIZE(s, buf_size) (buf_size)
#endif

/* Define the function that runs a scanner, at the end of its file. */
#define FUZZ_ENTRY \
    void FUZZ_NAME(struct fuzz_scan *s, int from_bytes, int buf_size); \
    void FUZZ_NAME(struct fuzz_scan *s, int from_bytes, int buf_size) \
    { \
        yyscan_t scanner; \
        if (yylex_init_extra(s, &scanner)) \
            abort(); \
        if (from_bytes) \
            yy_scan_bytes((const char *) s->data, (int) s->size, scanner); \
        else \
            yy_switch_to_buffer(yy_create_buffer(NULL, \
                FUZZ_BUF_SIZE(s, buf_size), scanner), scanner); \
        yyset_lineno(1, scanner); \
        while (yylex(scanner)) \
            ; \
        yylex_destroy(scanner); \
    }

#endif
