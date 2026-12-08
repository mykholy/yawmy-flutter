# Visual QA matrix

Automated widget checks: Arabic RTL, 320/390/768 logical pixel widths, light/dark, text scaling 1.2, reduced motion. Actual screenshot evidence and screen-reader audits are separate checks.

Manual release checks:
- Android and iOS physical devices: 320dp small screen, keyboard and date picker; 200% font scaling; TalkBack/VoiceOver labels, focus order and actions.
- Arabic/English directional layouts, long strings, all task edit states and validation.
- Dark/light/system themes and low-motion preference.
- Confirm that reminders, timer and task persistence survive backgrounding, restart and permission denial.
- Screenshots must come from a real running build, not a design mockup.
