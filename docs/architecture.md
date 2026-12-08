# Architecture

Feature-first layers: presentation (widgets + Riverpod), domain (entities and repository contracts), data (persistence adapters). Domain must not import Flutter. Inject time and persistence when testing. Start with the smallest useful vertical slice; evolve to Drift/SQLite before shipping if query, migration and data integrity requirements warrant it. Never silently replace unreadable persisted data with an empty collection.

Testing: unit rules, repository round-trips and failure paths, widget behavior, RTL/LTR and dark-mode visual tests, real-device notification and timer lifecycle tests. CI must record actual results.
