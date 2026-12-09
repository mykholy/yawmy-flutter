# Web startup benchmark

The CI benchmark builds the production web app and runs five independent Chromium contexts with service workers blocked. It reports the median observed Flutter scene time, resource transfer bytes at that point, and uncompressed bundle sizes. Scene creation is a rendering proxy, not interactive readiness. Compare runs only on similar runner/browser conditions; do not extrapolate to Android/iOS. A device profiling run using Flutter DevTools and profile mode remains necessary. No arbitrary timing thresholds are enforced until baseline variability is measured.
