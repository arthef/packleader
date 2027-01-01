# Website brief

Status: in development. The three bars and the warnings are built and checked in the game, and so are the aggro indicator, the pet panel, and the new look. The suggestions window and the settings page are checked too. The aggro bar in a group still waits for a check. The first public version, 0.8.0, is an early release on GitHub (2026-12-29). CurseForge comes next, with version 0.9.4; the owner asked for it on 2026-12-30. Items marked "To be decided" wait for the owner.

- **Product name:** PackLeader
- **Tagline:** Everything a hunter needs, and nothing else.
- **Main message (owner, 2026-12-30):** simple, but with all essentials for the hunter, no bloatware, very lightweight (about 32 KB, no extra libraries). Lead with this everywhere.
- **Platform:** World of Warcraft Forever, hunter characters
- **Requirements:** World of Warcraft Forever, client interface 16001 (1.60.1). Checked in the game.
- **Pricing:** Free (required by the game's add-on policy)
- **Links:** Repository https://github.com/arthef/packleader (public, MIT license). Download: https://github.com/arthef/packleader/releases. CurseForge: https://www.curseforge.com/wow/addons/pack-leader (not public until CurseForge approves it; the name there is "Pack Leader")
- **Screenshots and assets:** `docs/images/`: distance bar, pet panel, suggestions window. Still to come: a fight with all bars, and the settings page.

## Features

1. Target distance bar with the dead zone marked
2. Auto-shot timer bar with a mark showing how long you can move without missing the shot
3. Growl warning: when active inside a dungeon, and when inactive after leaving one
4. Aspect warnings: Cheetah or Pack active in combat, or Hawk not active in combat
5. Low ammo warning
6. Aggro indicator for the target, as a bar and as a sign over the enemy
7. Pet level, XP bar, hunger, and a feed button
8. Small movable window with suggestions: abilities the pet can learn, beasts to tame for abilities it lacks, with coordinates (English clients), new hunter spells at your level, the next rank of your professions, and unspent talent points. Each pet has its own tab. Yellow is still to do; green is learned and ready to teach your pet
9. Ammo buying: opening a shop fills your ammo up to an amount you choose, with the best kind for your weapon and level. Off until you set an amount (from 0.9.5)
10. Hawk timers: a timer for each hawk from Summon Hawk, up to two (from 0.9.6)
11. Warnings can be dragged and dismissed outside a fight; a dismissed Growl warning stays away for that dungeon run (from 0.9.6)
12. Bar for the 5-second mana rule, showing when mana starts to regenerate
13. Looks like the game's own interface. All items move together, and single ones can be split off
14. All settings on one screen in the game's own options (Options, AddOns), with a choice to show the bars always or only during a fight

## Latest release highlights

0.9.4 (planned for CurseForge): a tab for each pet, coordinates for beasts to tame, the next rank of your professions, a choice to always show the bars, and the 5-second bar stays after a fight.

0.8.0 (2026-12-29, early release on GitHub): all the features above. The shot and mana bars show only during a fight.
