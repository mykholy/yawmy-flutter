#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p assets/fonts
# Pin the official Google Fonts repository revision for reproducible assets.
base=https://raw.githubusercontent.com/google/fonts/1179807583d55291a13604e30b6affd988d08bb4/ofl
for pair in alexandria:Alexandria manrope:Manrope; do
  folder=${pair%%:*}
  family=${pair##*:}
  curl --fail --location --retry 3 --globoff "$base/$folder/$family%5Bwght%5D.ttf" -o "assets/fonts/$family.ttf.tmp"
  mv "assets/fonts/$family.ttf.tmp" "assets/fonts/$family.ttf"
  curl --fail --location --retry 3 "$base/$folder/OFL.txt" -o "assets/fonts/$family-OFL.txt"
done
