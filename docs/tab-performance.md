# Lazy tab initialization

Only the selected tab is mounted on startup. Other tabs initialize on first selection and remain mounted afterward so form and timer state survive navigation. TickerMode suppresses Flutter animation ticks for inactive tabs, while the focus timer's durable completion logic continues independently. No artificial waits or new package dependencies. Measure cold start and frame timing on physical devices before claiming a speed improvement.
