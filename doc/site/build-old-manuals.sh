#!/bin/sh
# Build the HTML manual of every released version, 2.6.0 and later, into
# OUTDIR/X.Y.Z/, plus OUTDIR/index.html listing them newest first.
#
# Run from the top of a flex checkout that has all the release tags:
#   doc/site/build-old-manuals.sh OUTDIR
#
# A version whose directory is already in OUTDIR is not built again, so a
# second run into the same OUTDIR builds only what is missing. The website
# job starts with an empty OUTDIR and so builds every version. To rebuild
# one, delete its directory.
#
# A tag checkout has no doc/version.texi (the Makefile makes it), so one is
# written here from the tag name and the date of the tagged commit.

set -eu

out=${1:?usage: build-old-manuals.sh OUTDIR}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

mkdir -p "$out"
out=$(cd "$out" && pwd)
list=$work/versions
git tag --list 'v2.*' > "$work/tags"
grep -E '^v2\.[0-9]+\.[0-9]+$' "$work/tags" | sort -V -r > "$list" || true
if [ ! -s "$list" ]; then
    echo "build-old-manuals.sh: no release tags found" >&2
    exit 1
fi

while read -r tag; do
    ver=${tag#v}
    # A released manual never changes, so one already in OUTDIR is kept.
    [ -f "$out/$ver/index.html" ] && continue
    src=$work/$ver
    mkdir -p "$src"
    git archive "$tag" doc examples/manual | tar -x -C "$src"
    {
        echo "@set UPDATED $(git log -1 --format=%cd --date=format:'%-d %B %Y' "$tag")"
        echo "@set UPDATED-MONTH $(git log -1 --format=%cd --date=format:'%B %Y' "$tag")"
        echo "@set EDITION $ver"
        echo "@set VERSION $ver"
    } > "$src/doc/version.texi"
    (cd "$src/doc" && makeinfo --html -I ../examples/manual -o "$out/$ver" flex.texi)
    rm -rf "$src"
done < "$list"

{
    cat <<'HEAD'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>flex manuals for earlier versions</title>
<link rel="stylesheet" href="../style.css">
</head>
<body>
<a class="skip" href="#main">Skip to main content</a>
<header>
<h1>flex manuals for earlier versions</h1>
<p>Each release from 2.6.0 on, newest first.</p>
</header>
<nav aria-label="Site">
<ul>
<li><a href="../">flex home page</a></li>
<li><a href="../manual/">Manual for the current version</a></li>
</ul>
</nav>
<main id="main">
<ul>
HEAD
    while read -r tag; do
        ver=${tag#v}
        echo "<li><a href=\"$ver/\">flex $ver</a></li>"
    done < "$list"
    cat <<'TAIL'
</ul>
</main>
</body>
</html>
TAIL
} > "$out/index.html"

# The 2.6.0 to 2.6.4 manuals name the Info "dir" file as the previous and
# up page of their top page, so their HTML links to ../dir/index.html.
# Their released source cannot change, so give those links somewhere to go.
mkdir -p "$out/dir"
cat > "$out/dir/index.html" <<'DIR'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta http-equiv="refresh" content="0; url=../">
<title>flex manuals</title>
<link rel="stylesheet" href="../../style.css">
</head>
<body>
<main id="main">
<p>This is the list of flex manuals. <a href="../">Go to the manuals of earlier versions.</a></p>
</main>
</body>
</html>
DIR
