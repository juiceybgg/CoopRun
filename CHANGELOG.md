# CoopRun changelog

## 0.5.0 (2026-12-22)

Still an early alpha test. Tested offline with bots, up to 10 players and 4 teams, not in a full lobby yet.

- New mode, Teams: 2 to 4 teams race each other, for example 2v2 or 2v2v2. Players type `team 1` in chat to pick, or the host sets or shuffles the teams. Uneven teams, late joiners and players leaving are handled.
- The menu is reorganised: mode, team time, timer and maps each have one row with plain names, and START RUN and STOP RUN are one button.
- Messages now come from the host as normal chat, so everyone sees them pop up. They are shorter, too.
- The Shared time setting is now called Team time. It is in the menu and works for Shared and Teams.
- Versus with more than 4 players shows one small list of standings instead of a panel per player that covered the screen.
- Menus and boards use one font, long names fit better, and nothing runs out of its box any more.
- Fixed: in Versus, a player who missed a map could lead or win with the lower total. Whoever missed fewer maps is in front now.
- Fixed: a reset late in a lap could count as a finished lap.
- Fixed: stopping a run and starting the next one right away dropped the rest of the results from chat.
- Fixed: during the countdown, chat could show a place and a time as the name of the host.
- Fixed: on lap maps, the times of everyone except the host were up to 0.1 seconds too short.
- Fixed: the board stayed in the wrong place when the size of the game window changed.
- Installer: RESTORE now also undoes an install that was cut off half way, going back to an older game version by hand is recognised, a failed download of a newer version no longer carries on with the old one, and game folders with accented letters are found.

## 0.4.0 (2026-12-22)

Still an early alpha test. Fixes from a full run with 8 players. Tested offline, not in a full lobby yet.

- New setting, Lobby size: 8 (the game's own limit), 12, 16, 24 or 32 players. It stays at 8 until you change it, only the host needs the mod, and it also works on a lobby that is already open.
- With more than 8 players the board becomes one list: every player with their time on this map and their total.
- Shared: a map's team time is now the longest single player time on it. The old way, everyone's times added together, is still there in the settings (Shared time).
- The countdown waits for everyone who was in the lobby when the run started, up to 60 seconds. Chat says who is missing, and the host can press F8 to start without them.
- Fixed: tsukuba is a lap map and is now handled as one, so the run moves on when everyone has finished a lap.
- Fixed: in shuffled B-sides, streetlife00 could be mistaken for one of the other streetlife maps.
- Fixed: the times in the player boxes no longer flicker during the countdown.
- Fixed: the Shared board only had room for 4 players. It now shows all 8.
- Fixed: four B-side maps came at the end of the B-side run instead of in the game's own order (fragment and kreedz after knopf, mucuslife03 and mucuslife07 after garbek00).
- Maps now go by the names the game shows (kreedz, mucuslife03) instead of their file names.

## 0.3.1 (2026-12-21)

No change in the game. Still an early alpha test.

- Installer: if the record of what is installed goes missing, the installer now recognises every one of my mods in the game file, so it can no longer save an already modded file as the original. It also knows the original file of the current VHOLUME version (Steam build 27527208).

## 0.3.0 (2026-12-20)

First public release. This is a pre-release, an early alpha test.

- Host menu with main, B-side, shuffled main and shuffled B-side runs, plus manual tracking.
- Mode: Versus (race) or Shared (one team: each map's team time is everyone's times added together).
- Timer: Speedrun (a running total that handles resets and pauses like a speedrun timer) or Level times.
- Players are held in place during the countdown at the start of each map.
- Split board with a table layout, a Shared team board, and a result at the end.
- Settings: rebindable keys, board size, chat standings, countdown of off, 3, 5 or 10 seconds.
- Unfinished maps show as DNF with the time spent there. The Racetrack lap map moves on once every player has finished a lap.
