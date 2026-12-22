#!/usr/bin/env bash
# Rebuild every page from partials/main (run after changing the header, footer,
# decorator or shared parts). Titles and descriptions are read from the pages.
#   bash partials/rebuild-all.sh [page ...]
cd "$(dirname "$0")/.."
one() { local p=$1 n=$1 c=$1.html t d extra
  [ "$p" = index ] && n=home; case $p in course-*|booking-terms|virtual-training) c=virtual-training.html;; esac
  t=$(sed -n 's/.*<title>\(.*\) — EMFT<\/title>.*/\1/p' "$p.html" | head -1); d=$(sed -n 's/.*<meta name="description" content="\([^"]*\)".*/\1/p' "$p.html" | head -1)
  extra=$(grep -o '<script src="js/[a-z0-9-]*\.js" defer></script>' "$p.html" | grep -v "js/\(i18n\|i18n-$n\|ui\|site\|chat\)\.js")
  bash partials/build-page.sh "$p.html" "$t" "$d" "$n" "partials/main/$p.html" "$c"
  while read -r s; do [ -z "$s" ] && continue
    case $s in *i18n-course-common*) sed -i "s|  <script src=\"js/i18n-$n.js\" defer></script>|  $s\n&|" "$p.html";; *) sed -i "s|  <script src=\"js/ui.js\" defer></script>|  $s\n&|" "$p.html";; esac
  done <<< "$extra"; }
[ $# -gt 0 ] && set -- "$@" || set -- $(ls partials/main/*.html | sed 's|.*/||; s|\.html||' | grep -v '^_\|^program')
i=0; for p in "$@"; do one "$p" & i=$((i+1)); [ $((i % 6)) = 0 ] && wait; done; wait
