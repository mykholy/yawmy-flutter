# Platform runner baseline

Generate native and web platform source using Flutter 3.29.3 and the existing branding and notification configuration scripts. Commit only platform source on the maintenance branch, rejecting credentials and machine-specific config. Review generated files before merge. Remove temporary write-enabled workflow, then change bootstrap to use tracked runners rather than regenerate them. Validate Android and web builds and keep iOS compile/device acceptance open until verified.
