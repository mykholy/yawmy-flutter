# Loading performance

Screen-specific skeletons replace indefinite spinners only while actual async data loads. A single animation controller per skeleton, repaint boundary, cached static child, reduced-motion fallback and TickerMode respect avoid unnecessary repaint work. No artificial delay or new dependency. Runtime profiling on physical devices remains required.
