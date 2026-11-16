# remove-quest-log-4-restedxp

A small WoW Forever addon that keeps Blizzard's on-screen objective/quest tracker hidden, leaving that space available for RestedXP. Hiding starts automatically when the addon loads and is reapplied when Blizzard tries to show the tracker again.

The full quest journal, quest acceptance and turn-in windows, tracked quest data, map pins, and RestedXP remain available. This hides the entire Blizzard objective tracker, including any non-quest objectives and quest item buttons inside it. Use items from your bags or RestedXP, or restore the tracker when you need it. The addon does not move RestedXP; drag its window into the cleared space yourself.

## Install

1. Download `remove-quest-log-4-restedxp-1.0.0.zip` from [Releases](https://github.com/redthepro/remove-quest-log-4-restedxp/releases/latest).
2. Extract it into `World of Warcraft/_forever_/Interface/AddOns/`.
3. Check the resulting path is `AddOns/remove-quest-log-4-restedxp/remove-quest-log-4-restedxp.toc` (no extra nested folder).
4. Enable **remove-quest-log-4-restedxp** in the character selection AddOns list, then log in. If already playing, use `/reload`.

RestedXP is recommended but not required. This addon hides Blizzard's tracker even if RestedXP is disabled. It does not hide trackers supplied by Questie or other addons.

## Commands

| Command | Result |
| --- | --- |
| `/rql hide` | Enable automatic hiding (default). |
| `/rql show` | Disable hiding and restore the tracker. |
| `/rql status` | Print whether automatic hiding is enabled. |
| `/removequestlog` | Show command help; accepts the same commands as `/rql`. |

The setting is saved account-wide when the client saves addon settings. If a tracker is protected during combat, visibility changes wait until combat ends. Disable the addon and `/reload` to remove its hooks entirely.

## Compatibility and validation

Targets WoW Forever Interface **16001**, matching the installed RestedXP v4.11.36 TOC inspected during development. Uses `ObjectiveTrackerFrame`, as defined in the [Forever UI source](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_ObjectiveTracker/Blizzard_ObjectiveTracker.xml), with an optional legacy `QuestWatchFrame` fallback. Keeps Blizzard's event handlers and methods intact; uses an `OnShow` hook rather than replacing `Show`, unregistering events, or clearing quest watches.

Offline Lua 5.1 tests exercise the actual addon using simulated frames, including delayed tracker loading, repeated show attempts, saved settings and combat deferral. These checks do not establish live client compatibility. In-game verification with RestedXP is still required:

1. Log in with both addons enabled and confirm the Blizzard tracker disappears while RestedXP stays visible.
2. Accept and progress a quest; verify RestedXP updates and the Blizzard tracker stays hidden.
3. Open the quest journal and map; verify both remain usable, including quest abandonment and map pins.
4. Use `/rql show`, enter combat, then `/rql hide`; check the tracker hides after combat if protected.
5. Check quest item use, zone changes, `/reload`, logout/login, Edit Mode, and controller mode if used.
6. Confirm `/rql show` restores the tracker and remains selected after `/reload`.

## Development

From the repository root, with Python 3 and [uv](https://docs.astral.sh/uv/) installed:

```powershell
uv run --with "lupa>=2.6,<3" python tests/run.py
python scripts/package.py
```

The package command creates a ZIP containing only the addon folder and a copy of the license in `dist/`.

Independent addon; not affiliated with Blizzard or RestedXP. No RestedXP code or paid guide content is included.
