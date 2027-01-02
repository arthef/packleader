# Tasks: Hunter Essentials

**Input**: plan.md, spec.md, research.md, data-model.md. Only the current phase is broken down in detail; later phases are detailed when they start.

## Phase 2: In-game check

- [x] T001 Write plan, research, data model, and quickstart in specs/001-hunter-essentials/
- [x] T002 Build the test add-on in tools/PackLeaderProbe/
- [x] T003 Test it against a fake game client in tests/test_probe.py
- [x] T004 Run it in the game (owner)
- [x] T005 Record findings in research.md and adjust spec.md where the game does not allow something

## Phase 3: Distance bar and auto-shot timer (US1, US2, US7)

- [x] T006 Create PackLeader/ with Core.lua, Readers.lua, and settings storage; inactive for other classes
- [x] T007 [P] [US1] Range zone logic with tests
- [x] T008 [P] [US2] Shot cycle logic with tests
- [x] T009 [US1] Distance bar display
- [x] T010 [US2] Auto-shot bar display with movement mark
- [x] T024 [US7] 5-second mana rule logic with tests, and its bar
- [x] T011 In-game check of SC-002 and SC-003 (owner, 2026-12-29: "All looks good so far")

## Phase 4: Warnings (US3)

- [x] T012 [US3] Growl, aspect, and ammo logic with tests
- [x] T013 [US3] Warning display
- [x] T014 In-game check of SC-004 (owner, 2026-12-29: "All good", 7 of 7 checks)

## Phase 5: Aggro indicator and pet panel (US4, US5)

- [x] T015 [P] [US4] Aggro indicator
- [x] T016 [P] [US5] Pet panel with level, experience, and hunger
- [x] T017 [US5] Secure feed button
- [x] T018 In-game check of both stories (owner, 2026-12-29: "feeding works", "all looks good")
- [x] T026 Move all items together, and split off single ones (owner, 2026-12-29)
- [x] T027 [US4] Aggro sign over the enemy's name plate (owner, 2026-12-29)
- [x] T028 Look based on the game's own casting bar, tooltip, and button art (owner, 2026-12-29)
- [x] T029 In-game check of T026 to T028 (owner, 2026-12-29: "all looks good")
- [x] T030 [US4] In-game check in a group: "Someone else has it" on the aggro bar (owner, planned for a dungeon with a group) (owner answered "All good", 2027-01-02)

## Phase 6: Suggestions (US6)

- [x] T019 [US6] Suggestion logic with tests: pet abilities, new hunter spells, unspent talent points (owner's choice, 2026-12-29)
- [x] T020 [US6] Movable suggestion window
- [x] T031 [US6] In-game check of the suggestions (owner, 2026-12-29: "All works")
- [x] T032 [US6] Suggest beasts to tame for abilities the pet lacks (owner, 2026-12-29)
- [x] T033 [US6] In-game check of T032 (owner, 2026-12-29: learned Bite rank 4 from a Black Ravager)
- [x] T035 [US6] Yellow for what is still to do, green for what is learned and ready to teach (owner, 2026-12-29)
- [x] T036 [US6] In-game check of T035 (owner, 2026-12-29: "colors are correct: Bite 4 is green and claw 4 is yellow")

## Phase 7: Polish and release

- [x] T025 Show the bars only during a fight (owner, 2026-12-29); the distance bar shows with an enemy target
- [x] T040 Setting to show the bars always or only during a fight (owner, 2026-12-29)
- [x] T041 Fix: the 5-second bar stays after a fight until the 5 seconds are up (owner, Nunc Age, 2026-12-29)
- [x] T042 Coordinates for the beasts to tame (owner, Nunc Age, 2026-12-29)
- [ ] T043 In-game check of T042
- [x] T044 A tab in the suggestions for each pet, so a temporary beast does not replace the own pet (owner, Nunc Age, 2026-12-29)
- [ ] T045 In-game check of T044
- [x] T046 Fix: what the hunter already knows is green for every pet, not "Tame for" (owner, Nunc Age, 2026-12-29)
- [x] T047 In-game check of T046 (owner ticked it in Nunc Age, 2027-01-01)
- [x] T048 Suggest the next rank of a profession when the skill is high enough (owner, Nunc Age, 2026-12-29)
- [ ] T049 In-game check of T048
- [x] T050 Test list: click a line for done, right-click for a problem (owner, 2026-12-30)
- [x] T051 Fix: a dead pet is remembered too, a second pet with the same name starts with its own list, and a filter in Beast Training does not shorten the list
- [ ] T052 In-game check of T051: tabs appear after `/reload` with a pet out (no pet was remembered in the save of 2026-12-30 00:13Z; a dead pet is the likely reason, not proven)
- [x] T053 Test list hidden by default, with a checkbox in the settings that shows only when the test tool is installed (owner, 2026-12-30)
- [ ] T054 In-game check of T053
- [x] T055 Buy the best ammo for the weapon and level in a shop, up to an amount from the settings; 0 is off (owner, Nunc Age, 2026-12-31)
- [x] T056 In-game check of T055 (owner, 2027-01-02: "It works the way it is implemented")
- [x] T062 Fill the quiver or ammo pouch by default; the amount is an optional extra (owner, 2027-01-02)
- [ ] T063 In-game check of T062
- [x] T064 Coordinates for the last four beasts (owner, 2027-01-02: only one of two Dash beasts had them)
- [x] T065 In-game check of T064 (owner, 2027-01-02: "All good"; not known whether a Sandstrider was seen at the spot)
- [x] T057 A timer for each Summon Hawk, 18 seconds from the cast (owner, Nunc Age, 2026-12-31)
- [x] T058 Dismiss the Growl warning for the current dungeon run (owner, Nunc Age, 2026-12-31)
- [x] T059 Move the warnings on their own by dragging the text (owner, Nunc Age, 2026-12-31)
- [x] T060 In-game check of T057 to T059 (owner: hawk timers work, warnings "All good", 2027-01-02)
- [ ] T061 From the next recorded session: two hawks at once, and whether a hawk leaves early when its target dies
- [x] T037 In-game check of T025, T040, and T041 (owner clicked them done in the test list, 2026-12-30)
- [x] T021 One-screen settings in the game's own options
- [x] T034 In-game check of T021 (owner, 2026-12-29)
- [ ] T022 60-minute session check (SC-005)
- [x] T023 GitHub release 0.8.0 with README, package, and WEBSITE_BRIEF.md
- [ ] T038 Screenshots
- [ ] T039 CurseForge release after about two days of use and polish (owner, 2026-12-29)
