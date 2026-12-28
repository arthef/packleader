# Tasks: Hunter Essentials

**Input**: plan.md, spec.md, research.md, data-model.md. Only the current phase is broken down in detail; later phases are detailed when they start.

## Phase 2: In-game check

- [x] T001 Write plan, research, data model, and quickstart in specs/001-hunter-essentials/
- [x] T002 Build the test add-on in tools/PackLeaderProbe/
- [x] T003 Test it against a fake game client in tests/test_probe.py
- [ ] T004 Run it in the game (owner)
- [ ] T005 Record findings in research.md and adjust spec.md where the game does not allow something

## Phase 3: Distance bar and auto-shot timer (US1, US2, US7)

- [ ] T006 Create PackLeader/ with Core.lua, Readers.lua, and settings storage; inactive for other classes
- [ ] T007 [P] [US1] Range zone logic with tests
- [ ] T008 [P] [US2] Shot cycle logic with tests
- [ ] T009 [US1] Distance bar display
- [ ] T010 [US2] Auto-shot bar display with movement mark
- [ ] T024 [US7] 5-second mana rule logic with tests, and its bar
- [ ] T011 In-game check of SC-002 and SC-003

## Phase 4: Warnings (US3)

- [ ] T012 [US3] Growl, aspect, and ammo logic with tests
- [ ] T013 [US3] Warning display
- [ ] T014 In-game check of SC-004

## Phase 5: Aggro indicator and pet panel (US4, US5)

- [ ] T015 [P] [US4] Aggro indicator
- [ ] T016 [P] [US5] Pet panel with level, experience, and hunger
- [ ] T017 [US5] Secure feed button
- [ ] T018 In-game check of both stories

## Phase 6: Suggestions (US6)

- [ ] T019 [US6] Pet ability data and suggestion logic with tests
- [ ] T020 [US6] Movable suggestion window

## Phase 7: Polish and release

- [ ] T021 One-screen settings
- [ ] T022 60-minute session check (SC-005)
- [ ] T023 Release files, screenshots, and WEBSITE_BRIEF.md
