# Ropebreak

**Ropebreak** is a single-player pro wrestling roguelike deckbuilder built in **Godot 4.7.2** (stable). Build a move-set, work the crowd, and climb the card from opening match to championship bout.

## Concept

Ropebreak blends the turn-based deckbuilding of *Slay the Spire*-style games with the drama of professional wrestling. Matches aren't just about reducing a health bar — they're about momentum, crowd heat, and timing the perfect finisher into a pin.

## Core systems

Each match revolves around five interconnected systems:

- **Stamina** — your per-turn energy for playing cards.
- **Condition** — your wrestler's body. Hit zero and it's a KO.
- **Momentum** — builds as you land moves. Spend it to unleash a **Finisher**.
- **Crowd Heat** — work the crowd to power up your offense and create big moments.
- **Pin Vulnerability** — wear opponents down, expose them, and go for the 1-2-3.

## Card types

Cards are wrestling moves and tactics:

- **Strikes** — jabs, chops, boots, lariats
- **Grapples** — slams, suplexes, DDTs
- **Aerial** — dropkicks, dives, moonsaults
- **Submissions** — holds that punish vulnerable opponents
- **Reversals** — blocks, escapes, kick outs
- **Psychology** — taunts, crowd work, comebacks
- **Dirty Tactics** — eye pokes, distractions, foreign objects
- **Signatures / Finishers** — wrestler-specific big moves

## Wrestler archetypes

Pick a style and a starting deck:

- **Powerhouse** (*Brickhouse Bruno*) — big damage, high condition, crushing slams.
- **High Flyer** (*Sky Dancer*) — fast momentum, crowd heat, risky aerials.
- **Technician** (*The Professor*) — efficient chains, submissions, control.
- **Heel** (*"Dirty" Danny Vice*) — dirty tricks, stuns, momentum spikes at the crowd's expense.

## Run structure

A career run is a short climb up the card:

1. Opening match
2. Locker room (heal/train/study tape, add a card, hire a manager)
3. Midcard match (choose your opponent)
4. Locker room
5. Main event (choose your opponent)
6. Championship locker room
7. Championship match vs. **The Immortal**

Win by **pinfall** or **knockout**. Lose, and the run ends.

## Project structure

```
project.godot
autoloads/
  card_db.gd        # Card definitions and deck helpers
  game_state.gd     # Run state, progression, rewards
data/
  card_data.gd      # CardData resource
  wrestler_data.gd  # Playable wrestler archetypes
  enemy_data.gd     # Enemy roster and AI move sets
scenes/
  main_menu.*       # Title / how-to-play
  wrestler_select.* # Character selection
  run_map.*         # Career map / node selection
  match/            # Core match scene (deckbuilder combat)
  locker_room.*     # Between-match recovery and rewards
  run_end.*         # Run summary
```

## Running the game

1. Open the project in **Godot 4.7.2 (stable)**.
2. Run the project (main scene: `res://scenes/main_menu.tscn`).

From the command line:

```bash
godot --path . 
```

## Design notes

The goal is to make the deckbuilder *feel* like wrestling: finishers need setup, pins are dramatic, the crowd matters, and a comeback can turn a match around. The current build is a playable vertical slice focused on the core match loop and a complete run to the championship.
