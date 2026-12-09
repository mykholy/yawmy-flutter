# Release reproducibility

The dependency lock and platform runners are committed. Standard CI enforces the official Dart formatter. Build evidence records the resolved lock and Flutter version. The macOS workflow attempts unsigned iOS compilation without signing credentials. Previous macOS jobs were cancelled, so no iOS compile or physical-device claim is made. Verify the new tracked platform baseline on macOS before release.
