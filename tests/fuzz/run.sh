#!/bin/sh

# This file is part of flex.
#
# Redistribution and use in source and binary forms, with or without
# modification, are permitted provided that the following conditions
# are met:
#
# 1. Redistributions of source code must retain the above copyright
#    notice, this list of conditions and the following disclaimer.
# 2. Redistributions in binary form must reproduce the above copyright
#    notice, this list of conditions and the following disclaimer in the
#    documentation and/or other materials provided with the distribution.
#
# Neither the name of the University nor the names of its contributors
# may be used to endorse or promote products derived from this software
# without specific prior written permission.
#
# THIS SOFTWARE IS PROVIDED ``AS IS'' AND WITHOUT ANY EXPRESS OR
# IMPLIED WARRANTIES, INCLUDING, WITHOUT LIMITATION, THE IMPLIED
# WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR
# PURPOSE.

# Fuzz the scanners that flex generates. See fuzz_scanner.c.
#
# usage: run.sh FLEX CLANG SRCDIR SECONDS [LIBFUZZER ARGUMENT...]
#
# "make fuzz" in the tests directory runs this. It works in the directory
# fuzz.out, where the inputs that libFuzzer finds stay for the next run. To
# run one input again after a failure, pass its file to
# fuzz.out/fuzz_scanner.

set -eu

flex=$1
clang=$2
srcdir=$3/fuzz
seconds=$4
shift 4

out=fuzz.out
cflags='-g -O1 -fsanitize=address,undefined -fno-sanitize-recover=undefined'

mkdir -p $out/corpus
rm -f $out/*.[cho]

# These need clang's fuzzer runtime. Say so now if it is not there.
echo 'int LLVMFuzzerTestOneInput(const void *p, unsigned long n);
int LLVMFuzzerTestOneInput(const void *p, unsigned long n)
{ return p == 0 && n; }' > $out/check.c
$clang -fsanitize=fuzzer $out/check.c -o $out/check || {
    echo "run.sh: $clang cannot link with -fsanitize=fuzzer" >&2
    exit 1
}

n=0
add () {
    file=$1
    group=$2
    tables=$3
    n=$((n + 1))
    # Without -w, flex warns about the variable trailing context in reject.l.
    $flex -w "$tables" -P "fuzz${n}_" -o "$out/scan$n.c" "$srcdir/$file"
    echo "SCANNER(fuzz_run$n, \"$file $tables\", $group)" >> $out/fuzz_list.h
}

# The default tables come first: the others are compared with them.
for tables in -Cem -C -Ce -Cm -Ca; do
    add scan.l 1 $tables
done
for tables in -Cf -CF -Cfe -CFe -Cfa -CFa; do
    add scan.l 1 $tables
done
for tables in -Cem -C -Ce -Cm -Ca; do
    add reject.l 2 $tables
done

for tables in -Cem -C -Ce -Cm -Ca; do
    add nul.l 3 $tables
done

# Compile them at the same time, and stop if one fails.
pids=
i=0
while [ $i -lt $n ]; do
    i=$((i + 1))
    $clang $cflags -fsanitize=fuzzer-no-link -I"$srcdir" \
        -DFUZZ_NAME=fuzz_run$i -c $out/scan$i.c -o $out/scan$i.o &
    pids="$pids $!"
done
for pid in $pids; do
    wait $pid
done
$clang $cflags -fsanitize=fuzzer -I"$srcdir" -I$out \
    "$srcdir/fuzz_scanner.c" $out/scan*.o -o $out/fuzz_scanner

$out/fuzz_scanner -max_total_time="$seconds" -max_len=256 -timeout=20 \
    -print_final_stats=1 -artifact_prefix=$out/ "$@" \
    $out/corpus "$srcdir/seeds"
