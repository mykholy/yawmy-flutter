# Typography

Alexandria and Manrope are OFL-licensed and pinned to an upstream revision. Build-time fonttools instantiates weights 400, 500, 600, 700 and 800 with explicit Flutter asset metadata. This addresses the thin English headlines observed in actual browser screenshots. All runtime fonts are bundled locally. Bootstrap requires Python 3 with venv and network access for pinned build dependencies; the app itself does not download fonts. Final visual review must compare the new captures.
