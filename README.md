# Hidden in Plain Sight: 8 players on Switch

An unofficial patch that raises local play in the Nintendo Switch version of **Hidden in Plain Sight** from 4 to 8 controllers, in all seven modes.

![Eight players on the join screen](docs/shots/join-8.jpg)

> **Not tested with real controllers yet.** Everything below was checked on a real Switch, but with virtual controllers driven by scripts. We did not have eight players available when this was built. If you try it with a full room, please open an issue or post in [the GBAtemp thread](https://gbatemp.net/threads/hidden-in-plain-sight-8-player-patch-for-switch-testers-wanted.687966/) with what worked and what did not.

## Please buy the game

Hidden in Plain Sight is made by one developer, Adam Spragg. This patch contains no game files and does nothing without your own copy. If you are playing a copy you did not pay for, please buy it on the Nintendo eShop. It is cheap and it is one of the best local multiplayer games there is.

The Steam version recently got official support for more players. In [the announcement thread](https://www.reddit.com/r/localmultiplayergames/comments/1vh67z9/hidden_in_plain_sight_on_steam_now_supports_up_to/) the developer said a Switch update would take a lot of effort and is not coming soon. A small unofficial patch is much less work than an official console release, which has to be tested, certified and supported. This is a stopgap from fans, not a replacement for one. It is not affiliated with or endorsed by Adam Spragg Games.

## What you need

- A Switch running Atmosphère.
- Hidden in Plain Sight (title ID `01004BA0110D6000`) **with update v1.0.1 installed**. The base game without the update is a different build and the patch will not apply.

## Install

1. Download `hips-8-players-0.1.0.zip` from [Releases](../../releases).
2. Unzip it to the root of your SD card, so that the `atmosphere` folders merge.
3. Start the game. The controller screen now offers eight slots.

To remove it, delete `/atmosphere/exefs_patches/hips-8-players` from the SD card.

## What changes

- Up to eight controllers can connect, join and play.
- Players are called P1 to P8 and each has a colour: red, green, blue, yellow, orange, pink, cyan, grey.
- The join screen shows two rows of four.
- Score bars, results lists and Death Race crosshairs are laid out for eight.
- Team modes (Catch a Thief, Assassin, Knights vs. Ninjas) split eight players 4 v 4 by default.
- With four or fewer players the layout is the same as the original, apart from the shorter names.

![Death Race with eight crosshairs](docs/shots/death-race-8-independent.jpg)

## What was tested

On one Switch (firmware 23.5.0, Atmosphère 1.12.2, docked), with scripted virtual controllers:

| Mode | Eight join | Round plays | Results screen |
|---|---|---|---|
| Ninja Party | yes | yes | yes |
| Catch a Thief | yes | yes | yes |
| Death Race | yes | yes | yes |
| Knights vs. Ninjas | yes | yes | not captured |
| Assassin | yes | yes | yes |
| Ninja Battle Royale | yes | yes | yes |
| Ninja Party Classic | yes | yes | yes |

Not tested: eight physical controllers, single sideways Joy-Cons, handheld or tabletop mode, a controller disconnecting mid-round, frame rate with a full room, Switch 2. Details are in [docs/TESTS.md](docs/TESTS.md).

## Build it yourself

The patch is plain ARM64 assembly in [`patches/hips8p.asm`](patches/hips8p.asm), with a comment on every change. `tools/build.py` assembles it into an IPS file. It needs Python with `keystone-engine` and `numpy`, and your own dump of the game's `main` in `dump/exefs/main`, plus an uncompressed copy of that NSO (for example from `hactool --uncompressed`) in `dump/main.nso.raw`. It refuses any other game version.

`patches/test-mirror.asm` and `patches/test-split.asm` are test-only builds that let four controllers drive eight players. Do not use them to play.

## Licence

The patch source and tools are MIT licensed. Hidden in Plain Sight belongs to Adam Spragg Games. No game code or assets are in this repository; please do not post any in issues.
