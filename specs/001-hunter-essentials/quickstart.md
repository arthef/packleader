# Quickstart: Validation

## Outside the game

`pip install lupa`, then `python3 tests/test_probe.py` and `python3 tests/test_packleader.py`. Every line starts with `ok`.

## For every test version

Update `TEST_VERSION` and `TASKS` at the top of `tools/PackLeaderProbe/Probe.lua`, and install it together with PackLeader. The window in the game then lists what to test (owner's request, 2026-12-29). Some lines turn green by themselves. Click a line to mark it as done, and right-click to mark a problem (owner's request, 2026-12-30). `tests/test_probe.py` fails when the versions differ.

## In-game check (phase 2, done with an earlier test add-on)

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

## In-game check (phase 3)

1. Copy `PackLeader` to `_forever_/Interface/AddOns/` and enable it.
2. Target an enemy and walk from far away until you touch it. The distance bar shows too far, a distance band, DEAD ZONE, and Melee.
3. Auto-shoot. The bar fills until each shot. Move only while it is green, then stand still while it is red. Shots should not be late.
4. Cast a spell that costs mana. The mana bar counts 5 seconds, then says Regenerating, and hides when mana is full.
5. Type `/packleader move`, drag the bars, type it again, then `/reload`. The bars stay where you put them.

## In-game check (phase 4)

1. Enter a dungeon with your pet's Growl autocast on. "Growl is ON in a dungeon" appears. Turn Growl off, and the warning goes away.
2. Leave the dungeon with Growl off. "Growl is still OFF" appears until you turn it on again.
3. Start a fight with Aspect of the Cheetah. A warning appears. Change to Aspect of the Hawk, and it goes away.
4. In a fight, change to another aspect, such as Monkey. "Aspect of the Hawk is not active" appears.
5. Type `/packleader ammo 5000`. A low ammo warning appears within a second. Type `/packleader ammo 200` to set it back.

## In-game check (phase 5)

1. Let the pet hold an enemy. The aggro bar is green: "Your pet has it". Pull it to you: red, "ON YOU".
2. In a group, target an enemy that someone else holds: "Someone else has it".
3. Compare the pet panel's level, experience, and mood with the pet window.
4. Without food for the pet, the feed button says "None". With food, it shows the food and the amount; point at it to see which food.
5. Click the button outside a fight. The pet eats.
6. Type `/packleader move` and drag any item: all of them move together. Right-click an item to move it on its own, and right-click again to put it back. Type the command again when done. This does not work during a fight.
7. Turn enemy name plates on (V by default). In a fight, a sign over the target says PET, ON YOU, CAREFUL, or OTHER.

## In-game check (phase 6)

1. Outside a fight, a small Suggestions window shows below the pet panel when there is something to suggest.
2. Cast Beast Training with your pet out. The window lists the abilities the pet can learn at its level with its free training points.
3. Visit a hunter trainer. The window lists the spells you can learn now, and later the ones for each new level.
4. Visit a pet trainer. The window lists what is new there. Compare all lists with the game's own windows.
5. Close the window with the X. It stays away until there is something new.
6. For a pet that lacks a rank of Bite, Claw, Dash, or another ability of its family, the window names beasts to tame. After you learned the rank from one and opened Beast Training, that line goes away.
7. A headline is yellow while there is something to do. When you learn a rank from a beast, its line turns green, "Learned Bite (Rank 4)". It goes away when your pet knows it, or when you close the window with the X.

## In-game check (phase 7)

1. Type `/packleader` outside a fight. The settings open on one screen, also found under Options, AddOns, PackLeader.
2. Untick each item and tick it again. It goes away and comes back.
3. Move the low ammo slider above your ammo count. The warning appears within a second. At 0 it never appears.
4. Click Move items. The options close and the items can be dragged. Reset positions puts them back.
5. Outside a fight only the pet panel, the suggestions, and warnings can show. With an enemy target the distance bar shows. The shot and mana bars show only in a fight, and the mana bar stays after it until its 5 seconds are up.
6. Tick "Always show the bars" in the settings. The distance, shot, mana, and aggro bars stay on the screen. Untick it, and step 5 is true again.
7. With your own pet's suggestions on the screen, tame another beast. Your own pet's suggestions stay in front, and the beast gets a second tab. Click a tab to see that pet; right-click removes it. After you release the beast, open the stable with your own pet out: the tab goes away.
8. When a profession's skill is high enough for its next rank, the suggestions say so, for example "Skinning: learn Artisan". It goes away after you learn it.
