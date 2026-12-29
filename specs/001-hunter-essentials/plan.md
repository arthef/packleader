# Implementation Plan: Hunter Essentials

**Branch**: `001-hunter-essentials` | **Date**: 2026-12-28 | **Spec**: [spec.md](./spec.md)

## Summary

A small add-on with separate logic and display. First, a test add-on records what the live game reveals. Then features are built in the approved order: distance bar and auto-shot timer, warnings, aggro indicator and pet panel, suggestions, release.

## Technical Context

**Language/Version**: Lua 5.1 (WoW client)

**Primary Dependencies**: None

**Storage**: Saved variables, per character

**Testing**: Logic tests in Lua 5.1 through Python `lupa`, plus recorded checks in the game

**Target Platform**: WoW Forever, interface 16001

**Project Type**: Game add-on

**Performance Goals**: Range updates within 0.2 seconds; no visible effect on frame rate

**Constraints**: Hidden values in combat; no protected changes in combat

**Scale/Scope**: Nine features, one settings screen, hunters only

## Constitution Check

| Principle | Result |
|---|---|
| I. Useful and Simple | Pass: works with defaults |
| II. Complete, Without Bloat | Pass: only the approved features |
| III. Honest Display | Pass: readings carry a hidden or unavailable state |
| IV. Safe in Combat | Pass: values are tested before use; secure changes wait |
| V. Verified in the Game | Pass: phase 2 comes before feature work |

## Project Structure

```text
PackLeader/                 # the add-on (from phase 3)
├── PackLeader.toc
├── Core.lua                # start-up, settings, events
├── Readers.lua             # safe access to game data
├── Logic/                  # range, shot timer, mana rule, and later warnings, pet, suggestions (testable)
└── UI/                     # bars, warnings, pet panel, suggestion window, settings
tools/PackLeaderProbe/      # test tool with the list of what to test, not released
tests/                      # runs without the game
specs/001-hunter-essentials/
```

**Structure Decision**: Logic never calls the display and gets game data only through readers, so it can be tested outside the game.
