# Quickstart: Validation

## Outside the game

`pip install lupa`, then `python3 tests/test_probe.py`. Every line starts with `ok`.

## In-game check (phase 2)

1. Copy `tools/PackLeaderProbe` to `_forever_/Interface/AddOns/`, then start the game and enable **PackLeader Probe**.
2. Log in on a hunter with a pet. A small window lists the steps and marks each one done.
3. Walk toward an enemy from far away until you touch it.
4. Fire 10 auto shots, moving between some of them.
5. In combat, change to Aspect of the Cheetah and back to Hawk.
6. Turn Growl autocast off and on again.
7. Let the pet hold the enemy, then pull it to you.
8. Cast a spell that costs mana, then wait 10 seconds without casting.
9. Optional: fight once inside a dungeon.
10. Type `/reload`. Results are in `WTF/Account/<account>/SavedVariables/PackLeaderProbe.lua`.

Each login or `/reload` starts a new recording and keeps the last five.
