#!/usr/bin/env bash
# partials/main/_make-course.sh <slug> <paid|interest> <ledger-no> <url> <price> <vat incl|plus|-> "<Title>" "<Description>"
set -euo pipefail
cd "$(dirname "$0")/../.."
slug=$1; kind=$2; n=$3; url=$4; price=$5; vat=$6; title=$7; desc=$8
url_html=$(printf '%s' "$url" | sed 's/&/\\\&amp;/g')
case $vat in incl) vk=cc_incl; vt='per participant, VAT included';; plus) vk=cc_plus; vt='per participant, plus VAT';; *) vk=cc_incl; vt='';; esac
out=partials/main/course-$slug.html
{ cat partials/main/_top-$slug.html
  sed -e "s|{{N}}|$n|; s|{{URL}}|$url_html|; s|{{PRICE}}|$price|; s|{{VATKEY}}|$vk|; s|{{VATTEXT}}|$vt|" partials/main/_course-reg-$kind.html
  echo; cat partials/main/_course-end.html; } > $out
bash partials/build-page.sh course-$slug.html "$title" "$desc" course-$slug $out virtual-training.html >/dev/null
sed -i "s|  <script src=\"js/i18n-course-$slug.js\" defer></script>|  <script src=\"js/i18n-course-common.js\" defer></script>\n  <script src=\"js/i18n-course-$slug.js\" defer></script>|" course-$slug.html
echo "built course-$slug.html"
