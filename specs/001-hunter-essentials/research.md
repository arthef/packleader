# Research: Hunter Essentials

Status: leads from public sources. The in-game check (phase 2) confirms or corrects each one.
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
