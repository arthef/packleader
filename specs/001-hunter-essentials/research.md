# Research: Hunter Essentials

Status: checked in the game on 2026-12-29 (client 1.60.1 build 71619, level 30 hunter, open world and one dungeon). The table holds the first decisions; the findings below win where they differ.
Main source: [forever-addon-kit](https://github.com/Thunderz96/forever-addon-kit) (beta measurements, September 2026). Others: [Secret Values](https://warcraft.wiki.gg/wiki/Secret_Values) and [restrictions overview](https://wowforevertierlist.com/addons/restrictions). The live client is 1.60.1 build 71619, interface 16001.

| Feature | Decision | Rationale | Alternatives | Confirm in game |
|---|---|---|---|---|
| Distance bar | Combine range checks for Auto Shot (reported 8 to 35 yards), melee spells, and interact distance into zones | Range checks are reported readable in combat; exact distance is not available | Exact distance: not possible | Which checks answer, and where melee ends |
| Auto-shot timer | `PLAYER_SWING` event with type Ranged, plus current ranged speed | Built into this client; needs no combat log | Combat log: closed to add-ons | Event timing, haste changes, movement window |
| Growl warning | Read autocast state from the pet action bar | Out-of-combat state is enough for the warning | Track clicks: fragile | Readable in combat and in dungeons |
| Aspect warnings | Read auras before combat; in combat, follow the player's own casts | Auras can be hidden in combat; own casts stay readable | Aura reads only: may fail in combat | Whether aspects are hidden, and spell ids per rank |
| Low ammo | Count of the equipped ammo slot | Own inventory | Scan bags | Count includes all stacks |
| Aggro indicator | Threat state of player and pet against the target | One-token threat queries are reported mostly readable | Target's target: identity may be hidden | Which of the two is readable in combat |
| Pet panel | `GetPetExperience`, `C_PetInfo.GetPetHappiness`, `CanPetEatItem` | Present in the client's function list | None | Values out of and in combat |
| Feed button | Secure button, set up out of combat | Protected action | Plain button: blocked | Tested in phase 5 |
| Mana rule bar | Start 5 seconds at the player's own cast that costs mana; read mana to confirm regeneration | Own casts stay readable; mana may be hidden in combat | Mana reads only | Whether mana is readable, and whether the rule is 5 seconds in this game |
| Settings | Saved variables | Standard | Macros or console variables | An early beta did not load saved variables; check that it is fixed |

## Rules that follow

- Test a value with `issecretvalue` before comparing or calculating.
- Register events that may not exist through `pcall`.
- Never change secure buttons in combat.

## Findings from the game, 2026-12-29

| Topic | Finding | Effect on the design |
|---|---|---|
| Range | Auto Shot, Wing Clip, and interact distance checks are readable in combat, in the world and in a dungeon. Raptor Strike always answers "in range". | Zones come from Auto Shot, Wing Clip, and interact distance. |
| Auto shot | `PLAYER_SWING` type 2 arrives with every auto shot, with the cycle length. Some shots came up to 0.3 seconds later than that length, mostly when another shot was cast in between. | The bar fills over the event's length, then waits at full until the next shot. |
| Movement | Movement speed is hidden in combat. The recording cannot show how moving delays a shot. | The mark sits 0.5 seconds before the shot, a value taken from other add-ons. Check it in the game (T011). |
| Aspects | Auras cannot be read in combat; a lookup answers "not active" even when an aspect is active. Own casts are readable. Hawk rank 2 has spell id 14319. | Remember the last aspect seen before combat, then follow own casts. Match aspects by name. An aspect canceled by hand in combat can be missed. |
| Growl | Autocast state is readable everywhere. Switching it off and on is visible too (confirmed 2026-12-29). | Use the autocast state for the warning. |
| Ammo | Count is readable everywhere. It reads 1 or 0 for a moment after a loading screen. | Ignore the first seconds after loading. |
| Aggro | Threat state of player and pet is readable in combat. The target's target is hidden in dungeon combat. | Use threat state only. |
| Pet | Level, experience, happiness, loyalty, and training points are readable. | Pet panel as planned. |
| Pet food | `CanPetEatItem` finds the right food, and the button shows it with the amount (owner, 2026-12-29). | Used for the feed button. |
| Mana | The amount is hidden, even out of combat. Casts and their mana costs are readable. The game announces mana changes about every 2 seconds, also during the 5 seconds, and they stop some time after the last cast, probably when mana is full. | Count 5 seconds from the hunter's own casts. Hide the bar when changes stop. |
| Feeding | The client's own interface code casts Feed Pet (6991) and then uses the bag slot set on the secure button (`target-bag`, `target-slot`). Source: the `forever` branch of [wow-ui-source](https://github.com/Gethe/wow-ui-source), build 71619. | Set the slot out of combat. In 0.3.0 the click did nothing: with "cast on key down" on, the game ignores a mouse release on an add-on's button, so 0.3.1 sets `useOnKeyDown` to false. Confirmed in the game (owner, 2026-12-29: "feeding works"). |
| Pet training | In this client, Beast Training opens the normal trainer window (type Pet). It lists each ability with its level, training point cost, and whether the pet knows it. Source: Blizzard_TrainerUI in wow-ui-source, build 71619. | No ability list built into the add-on: remember what the window lists. The same goes for hunter trainers, recognized by the hunter spells they list, and for pet trainers, recognized by abilities the pet has. The list from the game (2026-12-29) calls every rank available, also known ranks and ranks above the pet's level, so the add-on compares names, ranks, and levels with the spell book. A window is hidden from the add-on until the player opens it once, so the suggestions ask for that. To be confirmed in the game (T031). |
| Abilities from wild beasts | The game does not tell add-ons which beast teaches what. Public lists for Forever exist: [AlmostGaming](https://www.almostgaming.com/forever/hunter-pet-abilities/) (December 2026, from Wowhead data), [WarcraftMaps](https://warcraftmaps.com/hunter-pets/abilities) (families and pet levels, build 71427), [ForeverBeasts](https://foreverbeasts.com/en/guides/learning-abilities/) (build 71619). Levels and beasts mostly agree; some zones differ, and then AlmostGaming's zone is used. | A small built-in list in `Logic/Beasts.lua` with up to two examples per rank, English clients only. To be confirmed in the game (T033). |
| Where the beasts are | The game does not tell add-ons where beasts live. [QuestieDB](https://github.com/Questie/QuestieDB) lists spawn points converted to the Forever maps, some of which differ from the Classic ones. A Dot Esports guide puts the Elder Ashenvale Bear near 61, 57; the result here is 65, 60. | One rounded spot per beast, in the middle of the densest group of its spawn points (within 6 map units). Drywallow Vicejaw has only five scattered points, and the middle one is used. For Wayward Buzzard, Sandstrider, and Crazed Sandstrider QuestieDB has none, so they use the one spot that [forg.gg](https://forg.gg/en/forever/pets/zones/desolace) gives; its spots for other beasts there match QuestieDB. Wowhead comments disagree on whether Sandstriders are easy to find, and two hunters tamed one in Forever. To be confirmed in the game (T043). |
| Pets in the stable | `C_StableInfo.GetStablePetInfo(slot)` gives the name of the current pet (slot 1) and the stabled ones (slots 2 and 3), read by the game's own stable window (Blizzard_StableUI, Camelot, build 71619). | Used only at a stable master, to remove the tabs of released pets. A pet gets its tab when it is out. To be confirmed in the game (T045). |
| Profession ranks | `GetProfessions` and `GetProfessionInfo` give the skill and its maximum (Blizzard_ProfessionsBook, Camelot, build 71619). Ranks open at skill 50, 125, and 200; crafting also needs level 10, 20, and 35 ([Icy Veins](https://www.icy-veins.com/wow-forever/professions-overview)). For gathering, Icy Veins gives levels 10 and 25 for Expert and Artisan, [RaidDex](https://raiddex.com/en/wow-forever/guides/expert-artisan-trainers) none, and [Epic Carry](https://epiccarry.com/blogs/wow-forever-skinning-guide/) 20 and 35. RaidDex: cooking, first aid, and fishing use a book at 125 and a quest at 225 and level 35. | Icy Veins' levels for gathering. The names of book sellers and quest givers are from RaidDex, their places from Classic. To be confirmed in the game (T049). |
| Talent points | `C_ClassTalents.HasUnspentTalentPoints` gives the number of unspent points. | To be confirmed in the game (T031). |
| Name plates | Add-ons can ask for the target's name plate (`C_NamePlate.GetNamePlateForUnit`). There is none when enemy name plates are off or the enemy is off the screen. | Attach the aggro sign to it and hide the sign without a plate. Confirmed by the owner (T029). |
| Settings | Saved variables load again after a restart of the interface. | Normal saved settings. |
