# Runtime capture matrix

The preview-only build flag YAWMY_VISUAL_PREVIEW permits deterministic initial tab selection via query parameter for actual Flutter web screenshots. Production builds ignore it. Captures cover 4 screens, 2 locales, 2 themes and 2 viewports (32 images). This checks rendering, not end-to-end navigation; navigation is covered by widget tests. Review images manually for visual acceptance. Onboarding and task editor require separate captures.
