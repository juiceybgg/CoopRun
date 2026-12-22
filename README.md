# CoopRun

A host-only mod for VHOLUME that runs the campaign together in a lobby. Every map is split, the totals add up like a speedrun timer, and the mod moves the whole lobby from map to map for you. Play it as a race (Versus), as one team (Shared) or team against team (Teams).

![A lobby of 8 in a Shared run](docs/lobby.jpg)

CoopRun is internal: it runs inside the game as a script, the same way the game's own features do. It is not a DLL, an injector or a memory reader, and no program runs next to the game. VHOLUME compiles its own scripts, and the installer has the game compile CoopRun's script files once, adds the result to the game's compiled script file, then removes its own files again. A copy of the original is kept so `RESTORE.cmd` puts it back exactly.

[Download 0.5.0](https://github.com/juiceybgg/CoopRun/releases/download/v0.5.0/CoopRun-0.5.0.zip)

Windows. [All versions](https://github.com/juiceybgg/CoopRun/releases)

**This is a pre-release, an early alpha test.** It has had one full run with 8 real players so far, on an older version. Teams is new and has only been tested with bots, so expect rough edges. If something breaks, please [open an issue](https://github.com/juiceybgg/CoopRun/issues) and say what you did. What changed in each version: [CHANGELOG](CHANGELOG.md).

## Install

1. Download the zip and unzip it somewhere like your Desktop (not the game folder).
2. Close VHOLUME and run `INSTALL.cmd`. The game starts when it is done.

To remove it, run `RESTORE.cmd`. If you use more than one of my mods, the [VHOLUME Mod Loader](https://github.com/juiceybgg/VHOLUME-Mod-Loader) installs, updates and removes them together.

Only the host needs the mod. Everyone else plays as normal and installs nothing.

## Start a run

Open a lobby, press **F10** as the host, choose the mode and the maps, and press START RUN. The mod sends everyone to the first map, waits until they are there, counts down, and loads the next map once everybody has finished or left. The same button stops a run.

**Mode**
- Versus: everyone for themselves. The lowest total time wins.
- Shared: everyone is one team with one total time.
- Teams: 2 to 4 teams race each other, for example 2v2 or 2v2v2. The lowest team total wins.

**Team time** (Shared and Teams): how one map is counted for a team.
- Slowest player: the team's time is the time of its slowest player.
- Added together: everybody's times are added up.

**Timer**
- Speedrun: one running clock. It starts when you first move and pauses when you go back to the start of a map, until you move again. Checkpoints and falls do not stop it.
- Level times: each map counts with the time the game shows when you finish it.

**Maps**
- Main or B-sides, in the game's order or shuffled.
- I pick each map: you change the maps yourself, and the mod only keeps the times.

A map someone never finishes shows as DNF, with the time spent there.

**Teams**
- Players type `team 1` or `team 2` in chat to pick a team. They do not need the mod for it. The host can also set or shuffle the teams on the TEAMS page, and choose how many teams there are and how many players fit in one.
- Teams can be uneven, and a run goes on when someone leaves. With times added together, a missing player gets the average time of everyone who finished that map, marked with a star.
- Someone who joins later takes an open spot from the next map. If every team is full, the host can still add them.

**Chat**: the start of a run, the standings after every map and the result are sent as normal chat messages from the host, so everyone sees them.

**Settings**: the countdown, the lobby size (up to 32 players), how often times go to chat, the size of the board, and the two keys.

## Controls

- F10: host menu
- F9: show or hide the board. In Versus it shows a panel per player for up to 4 players, and one list of standings for more.

Both can be changed in Settings.

## Known issues

- Some players dropped out of the lobby or ended up in free cam after a map change. The cause is not known yet. The countdown now waits for them to come back.
- One player's game crashed after the end of a run. It came from the game's own player name display.
- Lobbies with more than 8 players have not been tried with real players yet.

## Pictures

Taken in test lobbies filled with bots.

The host menu. Everything for a run is on one page:

![The host menu](docs/menu.jpg)

The TEAMS page. Players pick a team by typing it in chat, or the host sets it here:

![The TEAMS page](docs/teams-page.jpg)

The board in a Teams run, here 4 teams of 2 with their times added together:

![The Teams board](docs/teams-board.jpg)

The standings in a Versus run with 10 players:

![The Versus standings](docs/versus-board.jpg)

The countdown before the next map. The player boxes show everyone's place and total, and the best time of the last map is in chat:

![The countdown between maps](docs/countdown.jpg)

The settings:

![Settings](docs/settings.jpg)

## Notes

CoopRun never marks runs as no-submit or TAS and never teleports anyone, so runs still count on the leaderboards. Chat stays light: standings once per map and the result at the end.

Unofficial, not affiliated with the VHOLUME devs.
