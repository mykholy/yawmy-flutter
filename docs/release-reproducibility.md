# Release reproducibility

The dependency lock is committed and enforced, and standard CI checks canonical tracked Dart formatting. Build evidence includes the resolved lock and Flutter version. The macOS workflow attempts unsigned iOS compilation; no signing credentials are required. Previous macOS jobs were cancelled; successful native compilation and device acceptance remain unverified.
