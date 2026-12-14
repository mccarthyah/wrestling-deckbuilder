# Ropebreak

A single-player pro wrestling roguelike deckbuilder for **Godot 4.7.2**. Build a move-set, work the crowd, and climb the card to the championship.

## Run the game

1. Open the project in **Godot 4.7.2 (stable)**.
2. Run the main scene (`res://scenes/main_menu.tscn`).

From the command line:

```bash
godot --path .
```

Choose a wrestler and optionally enter a numeric seed on the title screen. The same seed and choices reproduce a career in this version (map/rewards/checkpoint restore are seed-driven).

### Web (HTML5) build

Install the Godot 4.7.2 export templates, then run from the project root in PowerShell.

```powershell
./tests/build_web.ps1 -Godot godot -OutputPath ./docs
```

The script imports the game in an isolated directory, exports the full Web release and starts the packaged menu and match in headless Godot. It verifies the opening hand and both portrait sheets before copying the output. Serve the contents of `docs/` over HTTP for browser play.

On pushes to `main` the Pages workflow runs the tests and builds a fresh release. It uploads the verified output from the runner. The checked-in `docs/` copy is for local hosting.

## Road to the belt

Win ten bouts against a roster of twelve opponents. The final opponent is The Immortal. Each win before the championship leads to the locker room. The game checkpoints on the map in `user://ropebreak_v1.json`. Continue Career restores the last map node. Interrupting a match or locker room restarts that node. Starting a new career replaces the active save. Winning unlocks gold ring attire.

- **Brickhouse Bruno** can spend all three Stamina on Powerbomb Symphony and cover for free.
- **Sky Dancer** builds Heat quickly. Corner positioning adds four damage to aerial moves.
- **The Professor** builds defence while setting up holds. Work the legs for the Sharpshooter.
- **Dirty Danny Vice** can use Distract the Ref or Distract the Official to hide one foul during the same turn. A third warning ends the run by disqualification.

Standard rules allow pins, submissions and knockouts. No DQ suspends warnings. Technical raises the tap threshold. Falls Anywhere improves covers and removes the ropes and ringside penalty. Strong Style adds two damage to hits by both wrestlers. In the Championship, The Immortal starts with three Momentum.

## Playing a turn

Each wrestler starts with ten core cards, one signature and one finisher. Draw five and refresh to three Stamina. The opponent shows their next move and damage before Block. End Turn lets you spend remaining Stamina on an eligible reversal against unblocked damage or a pin. Any reversal used in that window stops a pin. Unplayed cards go to discard. The discard pile is shuffled when the draw pile empties. Exhausted cards stay out for that match.

- **Set up a finish.** Get to the Momentum shown on your finisher. Resolve it and take the optional free cover before another play or ending the turn. Cover odds use Momentum before it is spent. One pin attempt per turn. A kickout generates Heat and leaves the opponent Exposed.
- **Force a tap.** A damaging submission that leaves the opponent at or below 20% Condition wins, or 35% in Technical bouts. The second hit to the same body part raises this threshold by eight percentage points. A hit that reduces Condition to zero is a knockout.
- **Choose a position.** Ropes grant +2 strike damage, corner grants +4 aerial damage and ringside grants +3 dirty damage. Ropes and ringside reduce pin chances by 15 percentage points outside Falls Anywhere bouts.
- **Chain moves.** Irish Whip into Clothesline or Lariat adds seven damage. Body Slam discounts Discus Elbow or Diving Elbow by one Stamina. Taunt adds 20 Heat to the next signature. Superkick reduces the next finisher requirement by two Momentum. These chains require consecutive moves in a turn. Figure Four adds six damage against injured legs.
- **Work the crowd.** At 50 Heat, attacks deal one more damage. At 80, that rises to two. Fighting Spirit grants two Momentum and 15 Heat once when you survive at or below a quarter of maximum Condition.

## Between bouts

The star rating rewards five distinct moves, 55 Heat, a combo and a near fall or pin/submission finish. Each star adds one point of post-win recovery. Rest, train or study tape. Study Tape grants ten Heat for the next bout only.

Draft one of three offered moves, upgrade one copy, cut one copy or skip. No more than two copies of a move may be drafted into a deck. Keep at least eight cards. Pins, signatures and finishers cannot be cut. Power adds two damage or four Block. Flow adds one Momentum and six Heat or lowers a finisher's threshold by one. A card can be upgraded once.

Pick one manager from a seeded shortlist of three drawn from ten. If you decline, another opportunity can appear through tier two. Choose gear after wins three and seven. Boots improve strikes, Tape improves holds and Pads add opening Block.

## Implementation

- `combat/bout.gd` owns the synchronous rules, bounded FIFO effect queue, seeded random streams, AI, zones, damage previews and results. A resolving card is out of the discard pile until its effects finish.
- `autoloads/card_db.gd` registers 120 moves, builds starters and chooses tier-weighted rewards.
- `autoloads/game_state.gd` manages the map, independent RNG streams, progression and checkpoint data.
- `scenes/match/` handles player input, card layout, animations and synthesized sound. Sound and crowd animation do not consume combat randomness.

## Tests

Cross-platform (headless Godot):

```bash
godot --headless --path . --import
godot --headless --path . --script res://tests/smoke_test.gd --quit-after 5000
godot --headless --path . --script res://tests/rules_test.gd --quit-after 5000
godot --headless --path . --script res://tests/sim_test.gd --quit-after 5000
godot --headless --path . --script res://tests/career_test.gd --quit-after 5000 --fixed-fps 10
```

The PowerShell runner also runs balance tests unless skipped.

```powershell
.\tests\run.ps1 -Godot godot -Samples 200
```

Use the console executable's absolute path for `-Godot` if needed. On Windows the runner also looks for the extracted Godot 4.7.2 console executable in Downloads. Pass `-SkipBalance` for a fast check. Test saves and logs are isolated under `.godot`. The runner checks exit status, error logs and completion markers.

### Optional Godot MCP Toolkit on Windows

A clean checkout runs without an add-on. For editor tools, install the toolkit under `addons/godot_mcp_toolkit` and enable it under **Project Settings > Plugins**. Godot can write the editor plugin and runtime autoload to `project.godot`. Keep those entries local. The web build strips them from its staging copy.

For runtime inspection alone, put this in a local `override.cfg` with the toolkit installed. Remove the entry if you uninstall the toolkit.

```ini
[autoload]
MCPRuntimeServer="*res://addons/godot_mcp_toolkit/runtime/mcp_runtime_server.gd"
```

Check the installed runtime with the following command.

```powershell
.\tests\run.ps1 -CheckRuntime -SkipBalance
```

The editor looks for a free port from 6550 through 6560. The game searches from 6570 through 6585. Leave automatic discovery enabled. Ordinary tests disable the runtime listener so they cannot take over the game's registration. The optional check uses a separate registry and save directory under `.godot/testdata` and restores the original environment when it exits.

The check verifies the listener's port and process ID against the toolkit registry. It then uses the toolkit inside Godot to resume a test career, choose Study Tape and verify the next match and checkpoint. The external WebSocket client connection is a separate check.

### Test coverage

The suite loads all scenes and tests card rules, replay and checkpoint recovery. At 1280 by 720 it checks the four wrestler portraits, all twelve rival portraits and every opponent move with stacked status effects, verifies the hand stays on-screen and checks for orphaned nodes. The career test sends mouse events through the viewport, scrolls deck choices into view and verifies each click reaches the intended button. Balance tests exercise 24,000 shuffles, 10,000 random turns, 1,000 opening turns per style and three policies per career seed.

1. Play free cards first, then prioritize damage per Stamina. Skip pins and development.
2. Use free covers and consider ordinary pins from 50% odds. Skip development.
3. Use the second policy plus Power upgrades, the first manager offered, Boots and Pads.

All three policies rest after each win and pick the first offered opponent. These scripts measure regressions and differences between strategies. They do not predict human win rates.
