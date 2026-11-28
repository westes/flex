#! /bin/sh
# Test tools/check-release on small source trees made for the purpose.
set -u

srcdir=${srcdir:-$(dirname "$0")}
case $srcdir in
    /*) ;;
    *) srcdir=$(pwd)/$srcdir ;;
esac
check=$srcdir/check-release
failed=0

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT HUP INT QUIT TERM

# tree NAME VERSION HEADER: a tree whose configure.ac says VERSION and
# whose NEWS starts with HEADER, one entry, and an older release.
tree() {
    mkdir "$work/$1"
    printf 'AC_INIT([the fast lexical analyser generator],[%s],[flex-help@lists.sourceforge.net],[flex])\n' "$2" >"$work/$1/configure.ac"
    {
        printf 'flex NEWS\n\n%s\n\n** scanner\n\n*** Something changed.\n\n' "$3"
        printf '* Noteworthy changes in release 2.6.4 (2017-05-06) [stable]\n\n*** Old entry.\n'
    } >"$work/$1/NEWS"
}

good() {
    name=$1
    shift
    if ! "$check" -d "$work/$name" "$@" >/dev/null 2>&1; then
        echo "FAIL: $name should pass"
        failed=1
    fi
}

bad() {
    name=$1
    shift
    if "$check" -d "$work/$name" "$@" >/dev/null 2>&1; then
        echo "FAIL: $name should be rejected"
        failed=1
    fi
}

placeholder='* Noteworthy changes in release  ?.? (????-??-??) [?]'

tree ready 2.6.5 '* Noteworthy changes in release 2.6.5 (2026-10-26) [stable]'
good ready
good ready -t v2.6.5
bad ready -t v2.6.6
bad ready -u

tree rc 2.6.5-rc1 '* Noteworthy changes in release 2.6.5-rc1 (2026-10-26) [pre-release]'
good rc -t v2.6.5-rc1

tree open 2.6.4 "$placeholder"
good open -u
bad open

tree mismatch 2.6.4 '* Noteworthy changes in release 2.6.5 (2026-10-26) [stable]'
bad mismatch

tree future 2.6.5 '* Noteworthy changes in release 2.6.5 (2999-01-01) [stable]'
bad future

tree baddate 2.6.5 '* Noteworthy changes in release 2.6.5 (soon) [stable]'
bad baddate

tree twopart 2.6 '* Noteworthy changes in release 2.6 (2026-10-26) [stable]'
bad twopart

# The copyright years, checked with -c. cright NAME VERSION-HEADER
# COPYING-YEARS TEXI-YEARS: a tree like those above, plus COPYING with
# one line of years, a manual with the years split over two lines, as
# in the real one, and the header, whose years are the fifth argument
# if given and otherwise the same as COPYING's.
cright() {
    tree "$1" 2.6.5 "$2"
    mkdir "$work/$1/doc" "$work/$1/src"
    printf 'Copyright (c) %s The Flex Project.\n\nCopyright (c) 1990, 1997 The Regents of the University of California.\n' "$3" >"$work/$1/COPYING"
    printf '// Copyright (c) %s The Flex Project.\n//\n// Copyright (c) 1993 The Regents of the University of California.\n' "${5:-$3}" >"$work/$1/src/FlexLexer.h.in"
    printf '@copying\n\nCopyright @copyright{} %s\nThe Flex Project.\n\nCopyright @copyright{} 1990, 1997 The Regents of the University of California.\n@end copying\n' "$4" >"$work/$1/doc/flex.texi"
}

released='* Noteworthy changes in release 2.6.5 (2026-10-26) [stable]'
cright cok "$released" 2001-2026 2001-2026
good cok -c

# Years given as a list, as long as they are the same in both files.
cright clist "$released" '2001, 2002, 2026' '2001, 2002, 2026'
good clist -c

# The two files disagree.
cright cdiffer "$released" 2001-2026 2001-2012
bad cdiffer -c
good cdiffer

# The installed header disagrees.
cright chdr "$released" 2001-2026 2001-2026 2014-2026
bad chdr -c
good chdr

# The range ends before the release year.
cright cold "$released" 2001-2007 2001-2007
bad cold -c
good cold
good cold -c -y 2007
bad cok -c -y 2025

# Before the release commit, the range has to end in the current year.
cright cunrel "$placeholder" "2001-$(date -u +%Y)" "2001-$(date -u +%Y)"
good cunrel -c -u
cright cunold "$placeholder" 2001-2007 2001-2007
bad cunold -c -u
good cunold -u

# No notice to find.
tree cnone 2.6.5 "$released"
mkdir "$work/cnone/doc" "$work/cnone/src"
printf 'nothing here\n' >"$work/cnone/src/FlexLexer.h.in"
printf 'nothing here\n' >"$work/cnone/COPYING"
printf 'nothing here\n' >"$work/cnone/doc/flex.texi"
bad cnone -c
good cnone

# A section with no entries.
mkdir "$work/empty"
printf 'AC_INIT([x],[2.6.5],[y],[flex])\n' >"$work/empty/configure.ac"
printf 'flex NEWS\n\n* Noteworthy changes in release 2.6.5 (2026-10-26) [stable]\n\n* Noteworthy changes in release 2.6.4 (2017-05-06) [stable]\n\n*** Old entry.\n' >"$work/empty/NEWS"
bad empty
mkdir "$work/emptyopen"
printf 'AC_INIT([x],[2.6.4],[y],[flex])\n' >"$work/emptyopen/configure.ac"
printf 'flex NEWS\n\n%s\n\n* Noteworthy changes in release 2.6.4 (2017-05-06) [stable]\n\n*** Old entry.\n' "$placeholder" >"$work/emptyopen/NEWS"
bad emptyopen -u

# No release section at all.
mkdir "$work/none"
printf 'AC_INIT([x],[2.6.5],[y],[flex])\n' >"$work/none/configure.ac"
printf 'flex NEWS\n' >"$work/none/NEWS"
bad none

exit $failed
