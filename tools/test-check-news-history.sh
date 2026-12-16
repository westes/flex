#! /bin/sh
# Test tools/check-news-history on small repositories made for the purpose.
set -u

srcdir=${srcdir:-$(dirname "$0")}
case $srcdir in
    /*) ;;
    *) srcdir=$(pwd)/$srcdir ;;
esac
check=$srcdir/check-news-history
failed=0

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT HUP INT QUIT TERM

fail() {
    echo "FAIL: $*"
    failed=1
}

g() {
    git -C "$repo" "$@"
}

# news UNRELEASED NEWEST OLDER: write NEWS with those entries in the
# unreleased section, in 1.0.1 and in 1.0.0.
news() {
    {
        printf '* Noteworthy changes in release  ?.? (????-??-??) [?]\n\n%s\n' "$1"
        printf '* Noteworthy changes in release 1.0.1 (2026-01-02) [stable]\n\n%s\n' "$2"
        printf '* Noteworthy changes in release 1.0.0 (2026-01-01) [stable]\n\n%s\n' "$3"
    } > "$repo/NEWS"
}

commit() {
    g add NEWS
    g commit -q --allow-empty "$@"
}

newrepo() {
    repo=$work/$1
    mkdir "$repo"
    g init -q
    g config user.name test
    g config user.email test@example.invalid
    g config commit.gpgsign false
    g config tag.gpgsign false
    news '' '*** one' '*** zero'
    commit -m 'release: v1.0.1'
    g tag v1.0.1
}

# expect NAME STATUS ARG...: run the check in the repository.
expect() {
    name=$1
    want=$2
    shift 2
    (cd "$repo" && "$check" "$@") >/dev/null 2>&1
    got=$?
    [ "$got" -eq "$want" ] || fail "$name: exit status $got, expected $want"
}

marker='news: edits released entries'

newrepo unreleased
news '*** new' '*** one' '*** zero'
commit -m 'docs: add an entry'
expect 'pr, entry in the unreleased section' 0 -p v1.0.1 HEAD
expect 'release, entry in the unreleased section' 0 -r v1.0.1

newrepo newest
news '' '*** new
*** one' '*** zero'
commit -m 'docs: add an entry'
expect 'pr, entry in the newest release' 1 -p v1.0.1 HEAD
expect 'release, entry in the newest release' 1 -r v1.0.1

newrepo older
news '' '*** one' '*** changed'
commit -m 'docs: change an old entry'
expect 'pr, change to an older release' 1 -p v1.0.1 HEAD
expect 'release, change to an older release' 1 -r v1.0.1

newrepo marked
news '' '*** one' '*** typo fixed'
commit -m 'docs: fix a typo' -m "$marker"
expect 'pr, marked change' 0 -p v1.0.1 HEAD
expect 'release, marked change' 0 -r v1.0.1

# A marked change does not excuse an unmarked one made after it.
news '' '*** misplaced
*** one' '*** typo fixed'
commit -m 'docs: add an entry'
expect 'release, unmarked change after a marked one' 1 -r v1.0.1

# Putting the section back the way it shipped needs nothing further.
news '*** misplaced' '*** one' '*** zero'
commit -m 'docs: move the entry'
expect 'release, section restored' 0 -r v1.0.1

# The case this was written for: a branch adds an entry to the unreleased
# section, a release is made on master, and the branch is rebased.
newrepo rebase
main=$(g branch --show-current)
printf '* Noteworthy changes in release  ?.? (????-??-??) [?]\n\n** scanner\n\n*** shipping\n\n* Noteworthy changes in release 1.0.1 (2026-01-02) [stable]\n\n*** one\n' > "$repo/NEWS"
commit -m 'fix: something that ships'
g checkout -q -b topic
sed 's/^\*\*\* shipping/*** late\n\n*** shipping/' "$repo/NEWS" > "$repo/NEWS.new"
mv "$repo/NEWS.new" "$repo/NEWS"
commit -m 'docs: add an entry'
g branch as-pushed
g checkout -q "$main"
sed '1s/.*/* Noteworthy changes in release 1.0.2 (2026-01-03) [stable]/' "$repo/NEWS" > "$repo/NEWS.new"
mv "$repo/NEWS.new" "$repo/NEWS"
commit -m 'release: v1.0.2'
g tag v1.0.2
{ printf '* Noteworthy changes in release  ?.? (????-??-??) [?]\n\n'; cat "$repo/NEWS"; } > "$repo/NEWS.new"
mv "$repo/NEWS.new" "$repo/NEWS"
commit -m 'release: start development after v1.0.2'
g checkout -q topic
g rebase -q "$main" || fail 'rebase: expected no conflict'
expect 'pr, entry moved into a release by a rebase' 1 -p "$main" as-pushed HEAD
expect 'release, entry moved into a release by a rebase' 1 -r v1.0.2

expect 'no arguments' 2
expect 'unknown revision' 2 -r v9.9.9

exit $failed
