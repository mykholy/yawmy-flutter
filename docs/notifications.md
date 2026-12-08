# Native reminder adapter

Flutter local notifications 19.5.0, persistent task-to-notification ID mapping, UTC instant scheduling (no local timezone guess), opt-in Android/iOS permission prompts and Android reboot receiver. Inexact Android scheduling deliberately avoids exact-alarm permission; OS battery policies may delay delivery. Web is unsupported. This branch supplies the platform adapter only: reminder selection, task persistence, serialized reconciliation and device delivery tests are separate gates. Do not call allocate concurrently.
