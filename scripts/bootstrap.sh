#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
# Generate missing native runners without replacing authored Dart files.
flutter create --project-name yawmy --org com.yawmy --platforms android,ios,web --no-pub .
bash scripts/fetch-fonts.sh
python3 scripts/generate-brand-assets.py
python3 scripts/configure-notifications.py
if [[ -f pubspec.lock ]]; then
  flutter pub get --enforce-lockfile
else
  flutter pub get
fi
