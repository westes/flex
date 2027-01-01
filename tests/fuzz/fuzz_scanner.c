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

/* A libFuzzer target for the scanners that flex generates.

   run.sh generates each .l file here once for every kind of table. The
   table options change the size and the speed of a scanner, not what it
   matches, so all scanners made from one file must match the same rules
   and the same text. The target stops if one does not, or if a sanitizer
   reports an error.

   The first two bytes of an input choose how much YY_INPUT returns at
   once and the size of the buffer. The rest is what the scanners read,
   both through YY_INPUT and through yy_scan_bytes(). */

#include <stdint.h>
#include "fuzz_scanner.h"

/* run.sh writes fuzz_list.h. It has a line for each scanner:
   SCANNER(function, "file and options", group)
   where the group is the number of the .l file. */
#define SCANNER(function, name, group) \
    void function(struct fuzz_scan *s, int from_bytes, int buf_size);
#include "fuzz_list.h"
#undef SCANNER

static const struct {
    void (*run)(struct fuzz_scan *s, int from_bytes, int buf_size);
    const char *name;
    int group;
} scanners[] = {
#define SCANNER(function, name, group) { function, name, group },
#include "fuzz_list.h"
#undef SCANNER
};

#define N_SCANNERS (sizeof scanners / sizeof scanners[0])

int LLVMFuzzerTestOneInput(const uint8_t *data, size_t size);

static void
add(struct fuzz_scan *s, const void *from, size_t len)
{
    if (len == 0)
        return;
    memcpy(s->trace + s->used, from, len);
    s->used += len;
}

void
fuzz_log(struct fuzz_scan *s, int rule, const char *text, size_t len,
         int lineno)
{
    size_t need = s->used + sizeof rule + sizeof lineno + sizeof len + len;

    if (need > s->room) {
        s->room = 2 * need;
        s->trace = realloc(s->trace, s->room);
        if (s->trace == NULL)
            abort();
    }
    add(s, &rule, sizeof rule);
    add(s, &lineno, sizeof lineno);
    add(s, &len, sizeof len);
    add(s, text, len);
}

size_t
fuzz_read(struct fuzz_scan *s, char *buf, size_t max)
{
    size_t n = s->size - s->pos;

    if (n > max)
        n = max;
    if (n > s->chunk)
        n = s->chunk;
    if (n > 0)
        memcpy(buf, s->data + s->pos, n);
    s->pos += n;
    return n;
}

static void
print_trace(const char *name, const char *input, const struct fuzz_scan *s)
{
    size_t i = 0, k, len;
    int rule, lineno;

    fprintf(stderr, "%s, %s:\n", name, input);
    while (i < s->used) {
        memcpy(&rule, s->trace + i, sizeof rule);
        i += sizeof rule;
        memcpy(&lineno, s->trace + i, sizeof lineno);
        i += sizeof lineno;
        memcpy(&len, s->trace + i, sizeof len);
        i += sizeof len;
        fprintf(stderr, "  rule %d, line %d, length %lu:", rule, lineno,
                (unsigned long) len);
        for (k = 0; k < len; k++)
            fprintf(stderr, " %02x", s->trace[i + k]);
        fputc('\n', stderr);
        i += len;
    }
}

int
LLVMFuzzerTestOneInput(const uint8_t *data, size_t size)
{
    static const char *const inputs[] = { "YY_INPUT", "yy_scan_bytes" };
    struct fuzz_scan first, s;
    size_t i, first_i = 0, chunk;
    int from_bytes, buf_size;

    if (size < 2)
        return 0;
    chunk = data[0] < 128 ? data[0] % 16 + 1 : size;
    buf_size = data[1] % 64 + 1;
    data += 2;
    size -= 2;

    memset(&first, 0, sizeof first);
    for (i = 0; i < N_SCANNERS; i++) {
        for (from_bytes = 0; from_bytes < 2; from_bytes++) {
            memset(&s, 0, sizeof s);
            s.data = data;
            s.size = size;
            s.chunk = chunk;
            scanners[i].run(&s, from_bytes, buf_size);

            if (from_bytes == 0
                && (i == 0 || scanners[i].group != scanners[first_i].group)) {
                free(first.trace);
                first = s;
                first_i = i;
                continue;
            }
            if (s.used != first.used
                || memcmp(s.trace, first.trace, s.used) != 0) {
                fprintf(stderr, "Two scanners do not match the same.\n");
                print_trace(scanners[first_i].name, inputs[0], &first);
                print_trace(scanners[i].name, inputs[from_bytes], &s);
                abort();
            }
            free(s.trace);
        }
    }
    free(first.trace);
    return 0;
}
