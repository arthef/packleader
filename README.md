# PackLeader

**Everything a hunter needs, and nothing else.** An add-on for hunters in World of Warcraft Forever.

- **Simple:** works without setup, and all settings fit on one screen
- **Complete:** distance, shots, mana, aggro, pet care, warnings, and what to train or tame next
- **Very lightweight:** about 32 KB to download, with no extra libraries

## What it shows

- **Distance bar:** melee, dead zone, in range, or too far
- **Auto shot bar:** shows when to stand still for the next shot
- **5-second rule bar:** shows when your mana starts to come back
- **Hawk timers:** how long each hawk from Summon Hawk stays
- **Aggro bar and a sign over the enemy:** who your target is attacking
- **Pet panel:** level, experience, mood, and a button that feeds your pet
- **Warnings:** Growl in dungeons, the wrong aspect in a fight, and low ammo. Outside a fight, drag a warning to move it, or right-click it to dismiss it
- **Ammo buying:** when you open a shop, fills your quiver or ammo pouch with the best kind for your weapon and level. You can turn it off, or choose a larger amount
- **Suggestions:** new abilities for you and your pet, beasts to tame for them, with coordinates (English clients), the next rank of your professions, and unspent talent points

It does nothing on other classes.

| | |
| --- | --- |
| Distance bar in the dead zone | <img src="docs/images/distance-bar.png" width="300" alt="Distance bar, red, with the text DEAD ZONE"> |
| Pet panel with the feed button | <img src="docs/images/pet-panel.png" width="300" alt="Pet panel: level 27, happy, 69% experience, and food to feed"> |
| Suggestions | <img src="docs/images/suggestions.png" width="300" alt="Suggestions window with beasts to tame and new trainer spells"> |

## Install

1. Download the `PackLeader` zip file from the [releases page](https://github.com/arthef/packleader/releases).
2. Unzip it, and put the `PackLeader` folder into `World of Warcraft/_forever_/Interface/AddOns/`.
3. Restart the game.

## Use

Everything works without setup. Settings are under Options, AddOns, PackLeader, or type `/packleader`.
The bars show only during a fight; tick "Always show the bars" to keep them on the screen.
Choose "Move items" there to drag the items: all of them move together, and a right-click splits one off.

## Development

Plans and tasks are in `specs/`. Run the tests with `pip install lupa`, then `python3 tests/test_packleader.py` and `python3 tests/test_probe.py`.
`tools/PackLeaderProbe` is a test tool and not part of the add-on.

## Credits

The coordinates of the beasts to tame are worked out from the spawn points in [QuestieDB](https://github.com/Questie/QuestieDB). Thanks to the Questie team and its contributors.

MIT license
