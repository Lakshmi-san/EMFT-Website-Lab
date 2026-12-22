#!/usr/bin/env bash
# Assemble one page from the shared parts.
#   partials/build-page.sh <file.html> "<Title>" "<Meta description>" <i18n-name> <main-part.html> [current-href]
# <i18n-name> is the page's translation file without prefix/suffix: js/i18n-<name>.js
# <main-part.html> holds everything from <main ...> to </main>.
# [current-href] marks that header/footer link as the current page.
set -euo pipefail
cd "$(dirname "$0")/.."
file=$1; title=$2; desc=$3; page=$4; main=$5; current=${6:-$1}
esc() { printf '%s' "$1" | sed -e 's/[&|\\]/\\&/g'; }
{
  sed -e "s|{{TITLE}}|$(esc "$title")|g" -e "s|{{DESCRIPTION}}|$(esc "$desc")|g" -e "s|{{FILE}}|$file|g" partials/head.html
  sed -e "s|href=\"$current\"|href=\"$current\" aria-current=\"page\"|" partials/header.html
  echo
  cat "$main"
  echo
  cat partials/footer.html
  sed -e "s|{{PAGE}}|$page|g" partials/scripts.html
} > "$file"
perl partials/decorate.pl "$file"
echo "built $file"
