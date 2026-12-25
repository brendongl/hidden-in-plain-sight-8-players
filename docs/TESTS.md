# Tests

25 Dec 2026, one Switch 1 (FW 23.5.0, Atmosphère 1.12.2, docked), four virtual pads. The test build copies pads 1-4 to 5-8, so eight players join and move in pairs.

| Mode | Eight join | Round plays | Results screen |
|---|---|---|---|
| Ninja Party | yes | yes, live scores on one line (seen with 7 in, slots 2-8) | yes |
| Catch a Thief | yes, 4 v 4 | yes | yes, two staggered rows |
| Death Race | yes | yes, eight reticles | yes |
| Knights vs Ninjas | yes, 4 v 4 | yes, full 3 minutes, rematch, pause | not captured (team totals only) |
| Assassin | yes, 4 v 4 | yes | yes, P7 credited with a kill |
| Ninja Battle Royale | yes | yes | yes, P7 won |
| Ninja Party Classic | yes | yes, full 3 minutes | yes |

Not tested: eight physical controllers, single Joy-Cons, handheld or tabletop, a controller dropping out mid-round, frame rate.

## Eight independent players (split-pad test build), 25 Dec 2026

`tools/build.py --split` makes each virtual pad two separate players: left stick and face buttons are P1-P4, right stick and D-pad are P5-P8. Inputs were scripted, not played by people or agents.

- Join: all eight joined one at a time in mixed order; no press joined the other half of the pad.
- Ninja Party: full round. P6 scored and won while P2, on the same pad, stayed at 0.
- Death Race: full round. Eight crosshairs moved to different places; only P7 walked, and P7 won.
- Catch a Thief, Assassin: eight joined, 4 v 4, snipers aimed separately. Round quit early.
- Knights vs Ninjas, Battle Royale, Ninja Party Classic: eight joined and the round ran with separate inputs. Round quit early (full rounds were played on the mirrored build).
