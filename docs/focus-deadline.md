# Focus deadline integrity

The periodic tick is not guaranteed to execute before a user taps restart/reset/mode. Guard user mutations against replacing expired work sessions: settle and persist the completion first. The user can retry the action after successful settlement. Existing idempotent history record protects against replay. Device suspension and force-stop acceptance remain required.
