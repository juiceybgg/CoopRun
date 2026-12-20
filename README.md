# CoopRun

A host-only mod for VHOLUME that runs the campaign together in a lobby. Every map is split, the totals add up like a speedrun timer, and the mod moves the whole lobby from map to map for you. Play it as a race (Versus) or as one team (Shared).

CoopRun is internal: it runs inside the game as a script, the same way the game's own features do. It is not a DLL, an injector or a memory reader, and no program runs next to the game. VHOLUME compiles its own scripts, and the installer has the game compile CoopRun's script files once, adds the result to the game's compiled script file, then removes its own files again. A copy of the original is kept so `RESTORE.cmd` puts it back exactly.

[Download 0.3.0](https://github.com/juiceybgg/CoopRun/releases/download/v0.3.0/CoopRun-0.3.0.zip)

Windows. [All versions](https://github.com/juiceybgg/CoopRun/releases)

**This is a pre-release, an early alpha test.** It has only been tried with two players so far, so expect rough edges. If something breaks, please [open an issue](https://github.com/juiceybgg/CoopRun/issues) and say what you did. What changed in each version: [CHANGELOG](CHANGELOG.md).

The host menu and its settings:

![The host menu](docs/menu.png)

![Settings](docs/settings.png)

The Shared board (one team) and a Versus board (one per player), plus the standings line in chat:

![Shared board](docs/shared-board.png)

![Versus board](docs/versus-board.png)

![Standings in chat](docs/chat.png)

## Install

1. Download the zip and unzip it somewhere like your Desktop (not the game folder).
2. Close VHOLUME and run `INSTALL.cmd`. The game starts when it is done.

To remove it, run `RESTORE.cmd`. If you use more than one of my mods, the [VHOLUME Mod Loader](https://github.com/juiceybgg/VHOLUME-Mod-Loader) installs, updates and removes them together.

Only the host needs the mod. Everyone else plays as normal and installs nothing.

## What it does

Press **F10** as the host to open the menu, pick your options and start a run.

**Runs**
- Main run, B-side run, shuffled main or shuffled B-side. The mod sends everyone to the first map, holds them for a short countdown, and loads the next map when everybody has finished (or left).
- Start tracking: for runs you steer yourself. It only keeps the times and never moves anyone.
- Stop run: ends the run and shows the result.

**Modes**
- Versus: everyone races, lowest total wins.
- Shared: one team and no placements. A map's team time is everybody's times on it added together, and the team total is the sum of the maps. One board shows the team time with each player's time beside it.

**Timer**
- Speedrun: a running total. The clock starts when you first move, a finished map locks its time, and going back to the start of a map pauses the total until you move again. Checkpoints and falls do not stop it.
- Level times: each map's time is what the game shows when you finish it.

A map someone never finishes shows as DNF with the time spent there.

**Settings** (inside the menu): keys, board size, standings in chat, and the countdown length (off, 3, 5 or 10 seconds).

## Controls

- F10: host menu
- F9: show or hide the board

Both can be changed in Settings.

## Notes

CoopRun never marks runs as no-submit or TAS and never teleports anyone, so runs still count on the leaderboards. Chat stays light: standings once per map and the result at the end.

Unofficial, not affiliated with the VHOLUME devs.
