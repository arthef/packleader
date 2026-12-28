# PackLeader Constitution

## Core Principles

### I. Useful and Simple
Every feature MUST help a hunter play better in a common situation. A feature that needs an explanation from its author to be usable MUST be simplified or dropped. The add-on MUST be useful right after installation, with no setup.

### II. Complete, Without Bloat
The essential hunter features listed in the active spec MUST all be implemented. Anything outside that list MUST NOT be added unless the owner approves it. Each option MUST have a stated reason to exist; a good default is preferred over an option.

### III. Honest Display
WoW Forever hides some data from add-ons, especially in combat. When a value is hidden or unknown, the add-on MUST show that it is unknown or show nothing. It MUST NOT guess and present the guess as fact. Estimated values, such as distance, MUST be shown as estimates.

### IV. Safe in Combat
The add-on MUST NOT raise Lua errors, block protected actions, or slow the game noticeably. Code MUST check for hidden values before comparing or calculating with them. Changes to protected buttons MUST wait until combat ends.

### V. Verified in the Game
Logic that can run outside the game MUST have automated tests. Behavior that depends on the game client MUST be checked in the WoW Forever client before it is called done, and the check MUST be recorded. Third-party descriptions of the game API are leads, not proof.

## Constraints

- Platform: World of Warcraft Forever, hunter characters only. The add-on stays inactive for other classes.
- No required dependency on other add-ons.
- The add-on follows Blizzard's add-on policy. It informs the player and does not play for them.
- License: MIT. Code or assets from other projects are used only when their license allows it, with credit.
- First language: English.

## Development Workflow

- Specs, plans, and tasks live in git under `specs/`. The owner's decisions and the current phase live on the Nunc Age dashboard.
- Work is done one phase at a time, in slices that can be tested alone. Unclear scope goes to the owner before it is built.
- `WEBSITE_BRIEF.md` is updated whenever user-facing features or releases change.

## Governance

This constitution takes precedence over other project practices. An amendment needs the owner's approval, a version change, and a note of what changed. Versions follow semantic versioning: major for removed or redefined principles, minor for new ones, patch for wording. Every plan checks itself against these principles.

**Version**: 1.0.0 | **Ratified**: 2026-12-28 | **Last Amended**: 2026-12-28
