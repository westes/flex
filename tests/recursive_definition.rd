#!/bin/sh

# Test that a definition that refers to itself, directly or through other
# definitions, is reported when a rule uses it.  Flex used to expand it for
# ever, or until the parser stack overflowed.  A {name} that the scanner
# does not expand (in quotes, in a bracket expression or escaped), and a
# recursive definition that no rule uses, are not an error.

FLEX=$1
case $FLEX in
    /*) ;;
    *) FLEX=$(pwd)/$FLEX ;;
esac

work=$(mktemp -d "${TMPDIR:-/tmp}/rd.XXXXXX") || exit 99
trap 'rm -rf "$work"' EXIT HUP INT QUIT TERM

# Stop a flex that does not end, where there is a way to.
if command -v timeout >/dev/null 2>&1; then
    limit="timeout 20"
else
    limit=
fi

# A flex that does not stop writes messages for ever; cap the size of what
# it can write.
ulimit -f 2048 2>/dev/null
ulimit -c 0 2>/dev/null

failures=0

fail () {
    echo "FAIL: $*" >&2
    failures=$((failures + 1))
}

# bad NAME OPTIONS: work/NAME.l must be refused with the message.
bad () {
    status=0
    (cd "$work" && $limit "$FLEX" $2 -o "$1.c" "$1.l" 2>"$1.err" >/dev/null) \
        || status=$?
    if [ "$status" -ne 1 ]; then
        fail "$1: expected exit status 1, got $status"
    elif ! grep -F 'is recursive' "$work/$1.err" >/dev/null; then
        fail "$1: no message about recursion: $(head -n 3 "$work/$1.err")"
    elif [ "$(wc -l < "$work/$1.err")" -gt 5 ]; then
        fail "$1: too many messages"
    fi
}

# good NAME: work/NAME.l must be accepted.
good () {
    status=0
    (cd "$work" && $limit "$FLEX" -o "$1.c" "$1.l" 2>"$1.err" >/dev/null) \
        || status=$?
    if [ "$status" -ne 0 ]; then
        fail "$1: expected exit status 0, got $status: $(head -n 3 "$work/$1.err")"
    fi
}

# Starts with '^', so that the text is not put in parentheses.
printf 'wi ^a{wi}\n%%%%\n{wi}\t;\n' > "$work/caret.l"
bad caret

printf 'a b{a}\n%%%%\n{a}\t;\n' > "$work/self.l"
bad self

printf 'a b{a}\n%%%%\n{a}\t;\n' > "$work/compat.l"
bad compat -l

printf 'a b{c}\nc d{a}\n%%%%\n{a}\t;\n' > "$work/mutual.l"
bad mutual

# The name the rule uses is not part of the cycle.
printf 'x {y}\ny p{z}\nz q{y}\n%%%%\n{x}\t;\n' > "$work/indirect.l"
bad indirect

printf 'a "{a}"\nb [{b}]\nc \\{c\\}\n%%%%\n{a}\t;\n{b}\t;\n{c}\t;\n' \
    > "$work/literal.l"
good literal

printf 'a b{a}\nc d\n%%%%\n{c}\t;\n' > "$work/unused.l"
good unused

# A name used twice, and a definition used from two others.
printf 'a x\nb {a}y\nc {a}{b}\n%%%%\n{c}\t;\n{b}\t;\n' > "$work/shared.l"
good shared

if [ "$failures" -ne 0 ]; then
    exit 1
fi
echo "recursive definition tests passed"
