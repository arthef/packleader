# Feature Specification: Hunter Essentials

**Feature Branch**: `001-hunter-essentials`

**Created**: 2026-12-28

**Status**: Approved 2026-12-28

**Input**: Owner's request: a simple hunter add-on for WoW Forever without bloat, but with all essential elements: distance bar with dead zone, auto-shot timer with movement mark, Growl warning, aspect warnings, low ammo warning, aggro indicator, pet panel with feed button, and a small window with suggestions. Added on 2026-12-28: a bar for the 5-second mana rule.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Stay at the right distance (Priority: P1)

While fighting, the hunter sees a bar that shows where the target is: melee, dead zone, shooting range, or too far.

**Why this priority**: Standing in the dead zone or out of range stops ranged damage.

**Independent Test**: Target an enemy and walk from beyond shooting range into melee. The bar changes at each boundary.

**Acceptance Scenarios**:

1. **Given** an attackable target in shooting range, **When** the hunter looks at the bar, **Then** it shows the range zone and an estimated distance band.
2. **Given** a target in the dead zone, **When** the hunter is too close to shoot and too far for melee, **Then** the dead zone is clearly highlighted.
3. **Given** no attackable target, **When** the target is cleared, **Then** the bar is hidden.

---

### User Story 2 - Move without losing auto shots (Priority: P1)

The hunter sees a bar that fills until the next auto shot, with a mark that shows the last moment at which moving is safe.

**Why this priority**: Moving at the wrong time delays shots, which is the most common damage loss.

**Independent Test**: Auto-shoot a target dummy, move only before the mark, and confirm that shots are not delayed.

**Acceptance Scenarios**:

1. **Given** auto shot is active, **When** a shot fires, **Then** the bar restarts and fills over the current ranged attack speed.
2. **Given** the bar has not reached the mark, **When** the hunter moves and stops before the mark, **Then** the next shot fires on time.
3. **Given** ranged attack speed changes, **When** the next shot cycle starts, **Then** the bar length and mark match the new speed.

---

### User Story 3 - Avoid common mistakes (Priority: P1)

The hunter gets a clear warning for a wrong Growl setting, a wrong aspect, or low ammo.

**Why this priority**: These mistakes cause wipes or lost damage and are easy to miss.

**Independent Test**: Create each condition in turn and confirm that the warning appears and then clears once fixed.

**Acceptance Scenarios**:

1. **Given** the pet's Growl is set to cast automatically, **When** the hunter is in a dungeon, **Then** a warning says Growl is on.
2. **Given** Growl is not set to cast automatically, **When** the hunter has left the dungeon, **Then** a warning says Growl is off.
3. **Given** Aspect of the Cheetah or Aspect of the Pack is active, **When** combat starts, **Then** a warning appears.
4. **Given** the hunter knows Aspect of the Hawk and it is not active, **When** combat starts, **Then** a warning appears.
5. **Given** ammo falls below the threshold, **When** the count changes, **Then** a warning shows the remaining amount.

---

### User Story 4 - Know who has aggro (Priority: P2)

The hunter sees whether the target is attacking them, their pet, or someone else.

**Why this priority**: It tells the hunter when to stop shooting or use Feign Death.

**Independent Test**: Let the pet hold a target, then pull aggro, and confirm that the indicator changes.

**Acceptance Scenarios**:

1. **Given** a hostile target in combat, **When** it switches to the hunter, **Then** the indicator changes at once to a danger state.
2. **Given** a hostile target, **When** the pet holds it, **Then** the indicator shows a safe state.

---

### User Story 5 - Look after the pet (Priority: P2)

The hunter sees the pet's level, experience progress, and hunger in one small panel, and can feed it with one button.

**Why this priority**: An unhappy pet does less damage and can leave.

**Independent Test**: With a hungry pet, press the feed button and confirm that suitable food is used and the hunger state updates.

**Acceptance Scenarios**:

1. **Given** an active pet, **When** the panel is visible, **Then** it shows level, experience bar, and hunger state.
2. **Given** a hungry pet and suitable food in the bags, **When** the hunter presses feed out of combat, **Then** the pet is fed.
3. **Given** no suitable food, **When** the hunter looks at the button, **Then** it shows that no food is available.

---

### User Story 6 - Get useful suggestions (Priority: P3)

A small movable window lists things worth doing, such as new abilities the pet can learn at its level, new hunter spells, and unspent talent points.

**Why this priority**: It helps while leveling, but play works without it.

**Independent Test**: Use a pet with an untrained ability available at its level and confirm that the window names it.

**Acceptance Scenarios**:

1. **Given** a pet reaches a level with new abilities, **When** some are not trained, **Then** the window lists them by name and rank.
2. **Given** nothing to suggest, **When** the hunter plays, **Then** the window stays hidden.
3. **Given** the window was moved, **When** the hunter logs in again, **Then** it is in the same place.

### User Story 7 - See when mana starts to come back (Priority: P2)

After using mana, the hunter sees a bar that counts the 5 seconds until mana starts to regenerate, and can tell when regeneration has begun.

**Why this priority**: It helps the hunter decide when to pause casting. Requested by the owner on 2026-12-28.

**Independent Test**: Cast a spell that costs mana and wait. The bar runs for 5 seconds and then shows that mana is regenerating.

**Acceptance Scenarios**:

1. **Given** the hunter casts a spell that costs mana, **When** the cast succeeds, **Then** the bar starts a 5-second countdown.
2. **Given** the countdown is running, **When** the hunter uses mana again, **Then** the countdown restarts.
3. **Given** 5 seconds have passed without using mana, **When** the game still announces mana changes, **Then** the bar shows that mana is regenerating. The amount of mana is hidden from add-ons.
4. **Given** mana is full, **When** no countdown is running, **Then** the bar is hidden.

### Edge Cases

- The game hides a value during combat: the related element shows an unknown state or keeps the last confirmed state, marked as such. It never shows a false warning.
- The hunter has no pet, a dead pet, or a dismissed pet: pet elements and Growl warnings are hidden.
- The hunter is below the level at which pets, aspects, or Growl are learned: related elements stay hidden.
- The pet is at the hunter's level and cannot gain experience: the experience bar shows that instead of an empty bar.
- The hunter cancels an aspect by hand during combat: the game does not tell add-ons, so the warning can be wrong until combat ends or an aspect is cast.
- The game cannot tell melee range from the dead zone: the bar shows both as "too close to shoot".

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The add-on MUST show the target's range zone and an estimated distance band as a bar with the dead zone marked.
- **FR-002**: The add-on MUST show time to the next auto shot as a filling bar with a mark for the last safe moment to move.
- **FR-003**: The add-on MUST warn when Growl casts automatically inside a dungeon, and when it does not after leaving the dungeon.
- **FR-004**: The add-on MUST warn in combat when Aspect of the Cheetah or Pack is active, and when a known Aspect of the Hawk is not active.
- **FR-005**: The add-on MUST warn when ammo falls below a threshold that the player can change. The default is 200.
- **FR-006**: The add-on MUST show whether the current target is attacking the hunter, the pet, or someone else, also on a sign over the enemy when name plates are on.
- **FR-007**: The add-on MUST show the pet's level, experience progress, and hunger, and provide a feed button that works out of combat.
- **FR-008**: The add-on MUST provide a movable suggestion window that lists trainable pet abilities, abilities the pet lacks that are learned by taming wild beasts (with examples of such beasts), new hunter spells at the hunter's level, the next rank of a profession, and unspent talent points, and that the player can dismiss.
- **FR-009**: Every visible element MUST be movable and able to be turned off, and its position MUST be kept between sessions. By default all elements move together; the player can split off single ones.
- **FR-010**: The add-on MUST be inactive on characters that are not hunters.
- **FR-011**: When the game hides needed data, the add-on MUST NOT show a guessed value as fact.
- **FR-012**: The add-on MUST show the 5 seconds after the last mana use as a bar, and show when mana regeneration has begun.

- **FR-013**: The add-on MUST look like part of the game's own interface.
- **FR-015**: The add-on MUST show the time left for each hawk from Summon Hawk, for up to two hawks.
- **FR-016**: The player MUST be able to dismiss a warning outside a fight. A dismissed Growl warning MUST stay away until the hunter leaves the dungeon.
- **FR-014**: In an open shop, the add-on MUST fill the quiver or ammo pouch with the best ammo that fits the weapon and the level, and say what it buys. This is on by default (owner, 2027-01-02) and can be turned off. The player can also set a larger amount of ammo to have.

### Key Entities

- **Warning**: a condition, its message, and whether it is active now.
- **Suggestion**: a recommended action, the reason for it, and whether it was dismissed.
- **Player settings**: position and visibility of each element, and the ammo threshold.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A hunter can install the add-on and use every element without opening any settings.
- **SC-002**: Range zone changes appear within 0.2 seconds of crossing a boundary.
- **SC-003**: Over 50 consecutive auto shots, moving only before the mark causes no delayed shot.
- **SC-004**: Each warning appears within 1 second of its condition and clears within 1 second of the fix.
- **SC-005**: A 60-minute session that includes a dungeon produces no errors caused by the add-on.
- **SC-006**: All settings fit on one screen.

## Assumptions

- WoW Forever limits what add-ons can read. Third-party sources report that exact target distance is not available, and that aura details and enemy data can be hidden in combat. Range zones, auto-shot timing, and aspect badges are already offered by published Forever add-ons, so these features are expected to be possible. Checked in the game on 2026-12-29; see [research.md](./research.md).
- "Dungeon" also covers raids. After a dungeon, the Growl warning stays until Growl is on again. Growl turned off at other times causes no warning.
- The shot and mana bars are shown only during a fight, the mana bar stays until its 5 seconds are up, and the player can choose to show the bars always (owner, 2026-12-29). The distance bar is shown whenever an enemy is targeted, because it matters before the first shot.
- The ammo default of 200 is an initial guess for the owner to adjust.
- Rotation advice, damage meters, and automatic actions are out of scope.
