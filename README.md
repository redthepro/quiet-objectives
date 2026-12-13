# Quiet Objectives

<img src="curseforge/logo.png" alt="Quiet Objectives project logo" width="96" height="96">

Quiet Objectives hides the on-screen quest tracker in **WoW Forever** and the **Profession reagents** dropdown from SkillUp Forever. Use it to make room for RestedXP or keep the right side of your screen clear. The quest journal, map pins and tracked profession routes stay available.

## Install

1. Download the `QuietObjectives-<version>.zip` asset from the [latest release](https://github.com/redthepro/quiet-objectives/releases/latest).
2. Extract it into `World of Warcraft/_forever_/Interface/AddOns/`. The installed file should be `AddOns/remove-quest-log-4-restedxp/remove-quest-log-4-restedxp.toc`.
3. Enable **Quiet Objectives** in the AddOns list at character selection. If you added the folder while the game was open, relaunch WoW.

Upgrading from **remove-quest-log-4-restedxp**? Extract over the existing folder. The folder name and saved setting carry forward. RestedXP and SkillUp Forever are both optional.

## Use

| Command | Effect |
| --- | --- |
| `/rql hide` | Hide the quest tracker and the reagent dropdown. Enabled by default. |
| `/rql show` | Restore the quest tracker. SkillUp's own display preference controls the reagent dropdown. |
| `/rql status` | Show the current setting. |

`/quietobjectives` and `/removequestlog` accept the same commands. The setting applies across characters. Protected tracker frames update when combat ends.

Hiding Blizzard's tracker also hides the quest-item buttons inside it. Use the item from your bags, or run `/rql show` to get the button back. The SkillUp shopping list remains available in the profession window.

## Development

Targets WoW Forever **1.60.1** (Interface **16001**). The Lua 5.1 tests simulate tracker visibility, combat deferral, saved settings and delayed SkillUp section creation.

```sh
uv run --with "lupa>=2.6,<3" python tests/run.py
python scripts/package.py
```

The build writes the installable ZIP to `dist/`. Quiet Objectives is distributed under the [MIT license](LICENSE).
