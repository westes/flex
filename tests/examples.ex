#!/bin/sh

# Build every example that flex ships. Users copy them, so each one has to
# build with this flex. The programs in examples/manual are built by their
# own Makefile.examples, and every scanner there must be in it.

FLEX=$1
CC_ARG=$2
CXX_ARG=$3
MAKE_ARG=$4
TOP=$5
case $FLEX in
    /*) ;;
    *) FLEX=$(pwd)/$FLEX ;;
esac
case $TOP in
    /*) ;;
    *) TOP=$(pwd)/$TOP ;;
esac

if ! command -v bison >/dev/null 2>&1; then
    echo "no bison" >&2
    exit 77
fi

work=$(mktemp -d "${TMPDIR:-/tmp}/ex.XXXXXX") || exit 99
trap 'rm -rf "$work"' EXIT HUP INT QUIT TERM

# The parent make's flags do not suit the examples, which share lex.yy.c
# and so must be built one at a time.
unset MAKEFLAGS MFLAGS

status=0
fail() {
    echo "FAIL: $1" >&2
    [ -z "$2" ] || sed 's/^/    /' "$2" >&2
    status=1
}

mkdir "$work/manual" "$work/fastwc" "$work/lib" || exit 99
cp "$TOP"/examples/manual/* "$work/manual" || exit 99
cp "$TOP"/examples/fastwc/* "$TOP"/examples/testxxLexer.l "$work/fastwc" ||
    exit 99

# The library that -lfl stands for.
cd "$work/lib" || exit 99
$CC_ARG -I"$TOP/src" -c "$TOP/src/libmain.c" "$TOP/src/libyywrap.c" &&
    ar cr libfl.a libmain.o libyywrap.o || exit 99

cd "$work/manual" || exit 99
rm -f Makefile Makefile.in
"$MAKE_ARG" -f Makefile.examples all LEX="$FLEX -i -I" \
    LEXLIB="$work/lib/libfl.a" CC="$CC_ARG -I$TOP/src" >"$work/make.log" 2>&1 ||
    fail "Makefile.examples did not build" "$work/make.log"
for scanner in *.lex; do
    program=${scanner%.lex}
    [ -x "$program" ] || fail "Makefile.examples did not build $scanner"
done

cd "$work/fastwc" || exit 99
for scanner in wc*.l; do
    program=${scanner%.l}
    if ! "$FLEX" -o "$program.c" "$scanner" 2>"$work/err" ||
        ! $CC_ARG -o "$program" "$program.c" 2>"$work/err"; then
        fail "$scanner did not build" "$work/err"
        continue
    fi
    got=$(printf 'a b\nc\n' | "./$program" | awk '{ print $1, $2, $3 }')
    [ "$got" = '2 3 6' ] || fail "$program counted '$got', not '2 3 6'"
done
$CC_ARG -o mywc mywc.c 2>"$work/err" || fail "mywc.c did not build" "$work/err"

if [ -n "$CXX_ARG" ]; then
    if ! "$FLEX" -o xx.cc testxxLexer.l 2>"$work/err" ||
        ! $CXX_ARG -I"$TOP/src" -o xx xx.cc 2>"$work/err"; then
        fail "testxxLexer.l did not build" "$work/err"
    fi
fi

[ "$status" -eq 0 ] && echo "TEST RETURNING OK."
exit "$status"
