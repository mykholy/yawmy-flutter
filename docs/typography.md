# Typography

Alexandria is the primary Arabic typeface (Latin fallback: Manrope). Both are OFL-licensed, pinned to the upstream Google Fonts revision in scripts/fetch-fonts.sh. The bootstrap script downloads the variable fonts and license notices at build time; the compiled application uses bundled local assets and never requests fonts at runtime. Run bash scripts/bootstrap.sh before Flutter commands.
