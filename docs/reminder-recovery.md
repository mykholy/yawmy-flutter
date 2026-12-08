# Startup notification recovery

After durable task load, rebuild future incomplete reminders and cancel orphaned, completed or expired tracked IDs. Permission is checked without prompting; a denied permission or platform error does not prevent task loading. Startup repair is serialized with task operations by the AsyncNotifier loading state. Physical reboot, force-stop, permission changes while the app is running, device clock changes and delivery timing still require native acceptance. Android uses inexact delivery by design.
