#!/usr/bin/env bash
# Rebuild programs.html and the 9 program-*.html pages (redesign).
#   bash scripts/build-programs.sh
# The original program pages and their translation files are kept in
# scripts/programs-src/ as the source of every program fact.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p scripts/programs-src
for f in program-*.html; do
  slug=${f#program-}; slug=${slug%.html}
  [ -f "scripts/programs-src/$f" ] || cp "$f" "scripts/programs-src/$f"
  [ -f "scripts/programs-src/i18n-program-$slug.js" ] || cp "js/i18n-program-$slug.js" "scripts/programs-src/i18n-program-$slug.js"
done
# Windows PowerShell 5.1 reads a script without a byte-order mark as ANSI,
# which would mangle the Arabic. Give it one.
ps1=scripts/build-programs.ps1
if [ "$(head -c3 "$ps1" | od -An -tx1 | tr -d ' ')" != "efbbbf" ]; then printf '\xEF\xBB\xBF' | cat - "$ps1" > "$ps1.tmp" && mv "$ps1.tmp" "$ps1"; fi
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$ps1")"

bash partials/build-page.sh programs.html "Program catalog" "EMFT's catalog of 75 financial services training programs, grouped by subject, with what participants learn, who each program is for and how it is adapted to your institution." programs partials/main/programs.html programs.html
# The catalog also needs its data and its search/filter script.
sed -i 's|  <script src="js/ui.js" defer></script>|  <script src="js/programs-data.js" defer></script>\n  <script src="js/programs.js" defer></script>\n  <script src="js/ui.js" defer></script>|' programs.html

for main in partials/main/program-*.html; do
  slug=$(basename "$main" .html); slug=${slug#program-}
  IFS=$'\t' read -r title desc < "partials/main/program-$slug.meta" || true
  bash partials/build-page.sh "program-$slug.html" "$title" "$desc" "program-$slug" "$main" programs.html
  ld="partials/main/program-$slug.ld.json"
  if [ -s "$ld" ]; then
    awk -v ldf="$ld" '/<link rel="stylesheet" href="css\/site.css">/ { print "  <script type=\"application/ld+json\">"; while ((getline l < ldf) > 0) print l; print "  </script>" } { print }' "program-$slug.html" > "program-$slug.html.tmp" && mv "program-$slug.html.tmp" "program-$slug.html"
  fi
done
