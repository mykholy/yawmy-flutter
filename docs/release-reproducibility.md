# Reproducible release evidence

The Linux CI publishes the actual resolved pubspec.lock, Flutter version and formatting report. The report is advisory until the existing source is formatted and the lockfile is committed; do not claim the formatter gate is enforced yet. A macOS workflow compiles iOS without signing and publishes an unsigned application bundle. This is not a distributable IPA, App Store approval or a physical-device test. Debug APK remains the installable Android preview; signed release needs a controlled signing process.
