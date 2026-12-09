# Release reproducibility

The pinned SDK, committed dependency lock, tracked platform runners and strict formatting gate are retained. CI publishes dependency and SDK evidence. iOS unsigned compilation is available via manual workflow dispatch on GitHub Actions because previous macOS PR jobs were repeatedly cancelled without a compilation result. A successful iOS build is still a release acceptance requirement for iOS; no iOS production or device verification is claimed. Android and web checks remain mandatory for their preview releases.
