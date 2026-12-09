# Platform runner baseline

Android, iOS and web configuration and launcher assets are version controlled from the pinned Flutter SDK. Bootstrap generates platforms only if a baseline is missing, then refreshes deterministic branding and notification configuration. Machine-specific settings, Gradle wrapper binaries and signing keys remain excluded; Flutter build must provision the missing wrapper. Temporary write workflow removed before review. Android/web CI and physical iOS verification remain required.
