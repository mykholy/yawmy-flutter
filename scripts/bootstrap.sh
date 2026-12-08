#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
# Fall back to generation only if the platform baseline is missing.
if [[ ! -f android/app/build.gradle.kts || ! -f ios/Runner/Info.plist || ! -f web/index.html ]]; then
  flutter create --project-name yawmy --org com.yawmy --platforms android,ios,web --no-pub .
fi
bash scripts/fetch-fonts.sh
python3 scripts/generate-brand-assets.py
python3 scripts/configure-notifications.py
if [[ -f pubspec.lock ]]; then
  flutter pub get --enforce-lockfile
else
  flutter pub get
fi
