# Data Model: Hunter Essentials

- **Reading**: `state` (known, hidden, or unavailable), `value`, `time`. Every reader returns this, so the display never sees a hidden value.
- **RangeZone**: melee, dead zone, shooting range, too far, or unknown, with an estimated minimum and maximum distance.
- **ShotCycle**: start time, duration, safe-to-move time. States: idle, filling, ready, delayed.
- **ManaRule**: time of the last mana use, and state: counting, regenerating, full, or unknown.
- **Warning**: id, text, active. A warning is active only when its reading is known and its condition is true.
- **Suggestion**: id, text, reason, dismissed. Kept per character.
- **Settings** (per character): element positions and visibility, ammo threshold (whole number, 0 or more, default 200), dismissed suggestions.
