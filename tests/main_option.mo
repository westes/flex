#!/bin/sh

# A scanner made with %option main or --main must come with a main() that
# links and runs the scanner. Build one of each kind, without any other
# main(), and check that it scans its input.

FLEX=$1
CC_ARG=$2
CXX_ARG=$3
SRCDIR=$4
case $FLEX in
    /*) ;;
    *) FLEX=$(pwd)/$FLEX ;;
esac
case $SRCDIR in
    /*) ;;
    *) SRCDIR=$(pwd)/$SRCDIR ;;
esac

work=$(mktemp -d "${TMPDIR:-/tmp}/mo.XXXXXX") || exit 99
trap 'rm -rf "$work"' EXIT HUP INT QUIT TERM

status=0

# check NAME COMPILER SUFFIX OPTIONS DECLARATIONS [FLEXFLAG]
# OPTIONS is what follows %option, DECLARATIONS goes in the first section.
check() {
    name=$1 compiler=$2 out=$work/$1.$3
    printf '%%option %s noyywrap\n%s\n%%%%\na printf("A");\n' "$4" "$5" >"$work/$name.l"
    if ! "$FLEX" ${6:+"$6"} -o "$out" "$work/$name.l" 2>"$work/err"; then
        echo "FAIL: $name: flex failed" >&2
    elif ! $compiler -I"$SRCDIR" -o "$work/$name" "$out" 2>"$work/err"; then
        echo "FAIL: $name: the scanner did not build" >&2
    elif got=$(echo aba | "$work/$name") && [ "$got" = AbA ]; then
        return 0
    else
        echo "FAIL: $name: the scanner printed '$got', not 'AbA'" >&2
    fi
    sed 's/^/    /' "$work/err" >&2
    status=1
}

include='%{
#include <stdio.h>
%}'

check plain "$CC_ARG" c main "$include"
check reentrant "$CC_ARG" c "main reentrant" "$include"
check c99 "$CC_ARG" c 'main emit="c99"' "$include"
check prefix "$CC_ARG" c 'main prefix="zz"' "$include"
check flag "$CC_ARG" c "8bit" "$include" --main

bison='%{
#include <stdio.h>
typedef int YYSTYPE;
typedef struct { int first_line; } YYLTYPE;
%}'

check bison "$CC_ARG" c "main bison-bridge" "$bison"
check locations "$CC_ARG" c "main bison-bridge bison-locations" "$bison"
check c99bison "$CC_ARG" c 'main emit="c99" bison-bridge' "$bison"
check rbison "$CC_ARG" c "main reentrant bison-bridge" "$bison"
check rlocations "$CC_ARG" c "main reentrant bison-bridge bison-locations" "$bison"

# The C++ scanners need a C++ compiler.
if [ -n "$CXX_ARG" ]; then
    check cxx "$CXX_ARG" cc "main c++" "$include"
    check yyclass "$CXX_ARG" cc 'main c++ yyclass="Scanner"' '%{
#include <stdio.h>
class Scanner : public yyFlexLexer {
public:
    int yylex();
};
%}'
fi

[ "$status" -eq 0 ] && echo "TEST RETURNING OK."
exit "$status"
