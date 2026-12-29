# PackLeader

Every hunter essential, no bloat. A small add-on for hunters in World of Warcraft Forever.

- **Distance bar:** melee, dead zone, in range, or too far
- **Auto shot bar:** shows when to stand still for the next shot
- **5-second rule bar:** shows when your mana starts to come back
- **Aggro bar and a sign over the enemy:** who your target is attacking
- **Pet panel:** level, experience, mood, and a button that feeds your pet
- **Warnings:** Growl in dungeons, the wrong aspect in a fight, and low ammo
- **Suggestions:** new abilities for you and your pet, beasts to tame for them (English clients), and unspent talent points

It does nothing on other classes.

## Install

1. Download the `PackLeader` zip file from the [releases page](https://github.com/arthef/packleader/releases).
2. Unzip it, and put the `PackLeader` folder into `World of Warcraft/_forever_/Interface/AddOns/`.
3. Restart the game.

## Use

Everything works without setup. Settings are under Options, AddOns, PackLeader, or type `/packleader`.
Choose "Move items" there to drag the items: all of them move together, and a right-click splits one off.

## Development

Plans and tasks are in `specs/`. Run the tests with `pip install lupa`, then `python3 tests/test_packleader.py` and `python3 tests/test_probe.py`.
`tools/PackLeaderProbe` is a test tool and not part of the add-on.

MIT license
