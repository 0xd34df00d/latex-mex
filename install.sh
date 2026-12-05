#!/bin/sh
# Makes the packages of this repo visible to TeX by linking the repo into TeX's
# personal tree (TEXMFHOME, usually ~/texmf), which every run searches.
# Running it again is harmless; after moving the repo, run it from the new
# place. To undo, delete the link it reports.
set -eu

repo=$(cd "$(dirname "$0")" && pwd -P)

if ! command -v kpsewhich >/dev/null 2>&1; then
  echo "kpsewhich not found: is TeX Live installed?" >&2
  exit 1
fi
home=$(kpsewhich -var-value TEXMFHOME)
if [ -z "$home" ]; then
  echo "TeX has no personal tree: TEXMFHOME is empty" >&2
  exit 1
fi
link=$home/tex/latex/latex-mex

if [ -L "$link" ]; then
  if [ "$(cd "$link" 2>/dev/null && pwd -P)" = "$repo" ]; then
    echo "already installed: $link"
  else
    echo "relinking $link, which pointed to $(readlink "$link")"
    rm "$link"
    ln -s "$repo" "$link"
  fi
elif [ -e "$link" ]; then
  echo "$link exists and isn't a link; move it away first" >&2
  exit 1
else
  mkdir -p "$(dirname "$link")"
  ln -s "$repo" "$link"
  echo "installed: $link -> $repo"
fi

# Check from a neutral directory, since TeX looks in the current one first.
for f in "$repo"/*.sty; do
  f=$(basename "$f")
  found=$(cd / && kpsewhich "$f" || true)
  if [ "$found" != "$link/$f" ]; then
    echo "warning: TeX finds $f at '$found', not in $link" >&2
  fi
done
