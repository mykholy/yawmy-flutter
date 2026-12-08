# Coverage evidence

CI now publishes actual instrumented line coverage, per-file breakdown and JSON summary. The 85% target is not yet enforced: first measure the baseline, include previously uninstrumented source modules, add tests and then enable a minimum threshold. This avoids treating missing evidence as coverage. Strict Flutter analyzer and all tests remain mandatory.
