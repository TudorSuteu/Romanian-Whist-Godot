# Romanian Whist (Godot 4.5)

A clean, testable implementation of the Romanian Whist trick-taking game in **Godot 4.5**.  
The project started as a way to bring online a game I usually play for hours with friends on game nights. Since we are not on summer holiday everyone is back at university or in different countries, this version makes it possible to keep playing together even when we are not in the same place.

Focus: explicit naming, typed GDScript, flat control flow, result objects (no Dictionaries), and headless tests.

---

## Highlights

- **RulesManager** (autoload singleton, acting as a façade) delegates to:
  - `PlayValidator.gd` – play legality
  - `CardComparison.gd` – multi-card trick winner
  - `OneCardRound.gd` – special one-card rounds (REDO on ties)
  - `ScoringRules.gd` → returns **`ScoringResult`** (not a Dictionary)
- **Typed result objects**
  - `TrickResult` → `Outcome.RESOLVED/REDO`, `winner_index` (or `NO_WINNER`), helpers `is_redo()`, `is_resolved()`
  - `ScoringResult` → `score_values`, `successful_players`, `redo_required`
- **Round invariants & guards** (debug asserts)
  - Deal shape (Array of Array[CardData]), equal hand sizes, unique cards
  - Optional total-plays guard before scoring
- **One-card redo behaviour**
  - In one-card rounds, if the highest card is tied, the trick outcome is a REDO.
  - On REDO, `Round.gd` collects all cards from hands and the current trick, shuffles the full round deck, redeals it in the same matrix shape, resets trick counts, and keeps the same leader.
- **Signals from `Round.gd`**
  - `trick_won(winner_index: int, winning_card: CardData, trick_number: int)`
  - `round_scored(scoring: ScoringResult)`
- **Headless tests** with a tiny `SceneTree` runner:
  - `test_bidding.gd` — last-bidder “no-sum” rule + helper
  - `test_round_play.gd` — one-card round, trump win, correct scoring
  - `test_round_redo.gd` — tie triggers REDO, full-deck reshuffle, and state restoration

---

## Project Structure

- assets/
  - cards/ # Art assets (when added)
- scenes/
  - ui/ # Card/Hand views (UI work-in-progress)
- scripts/
  - cards/
    - CardArt.gd
    - CardComparison.gd
    - CardData.gd
    - DeckBuilder.gd
  - core/
    - Round.gd
  - results/
    - ScoringResult.gd
    - TrickResult.gd
  - rounds/
    - OneCardRound.gd
  - rules/
    - BiddingRules.gd
    - PlayValidator.gd
    - RulesManager.gd
    - ScoringRules.gd
  - tests/
    - TestRunner.gd
    - test_bidding.gd
    - test_round_play.gd
    - test_round_redo.gd

---

## Requirements

- **Godot 4.5** (tested with `v4.5.stable`)
- Windows/macOS/Linux

**Autoload:** Add `RulesManager.gd` as an AutoLoad named `RulesSingleton`

- Open Project → Project Settings → Autoload.
- Path: res://scripts/rules/RulesManager.gd
- Name: RulesSingleton
- Enable Singleton and click Add.

---

## Running

### In the editor

Open the project in Godot.

If you add the simple demo scene/runner, it prints signal output like:

- SIG trick_won | winner=3 card=8♠ trick#1
- SIG round_scored | scores=[5, 5, 5, 6] success=[0, 1, 2, 3]

### Headless tests

Windows (adjust the path to your Godot exe):

```powershell
& "C:\Path\To\Godot_v4.5-stable_win64.exe" --headless --path . --script res://tests/TestRunner.gd
```

```
✔ test_bidding
✔ test_round_play
✔ test_round_redo
[TestRunner] Failures: 0
```

Note: Godot may print a harmless “resources still in use” warning with --script. Tests still pass (exit code 0)

## Design & Code Style

- **Explicit names:** `player_index`, `winning_card`, `trump_suit` (no `i`, `r`, etc.)
- **No magic numbers:** use constants (`NO_SUIT`, `BASE_SCORE`, `NO_WINNER`)
- **Typed where it matters:** prefer `Array[int]`, `Array[CardData]`; avoid nested typed arrays in function parameters (cast at boundaries)
- **Flat control flow:** early returns + tiny helpers:
  - `_restore_trick_to_hands()`
  - `_reset_trick_to_leader()`
  - `_clear_trick_state()`
  - `_require_deal_shape()` (debug guard)
- **Result objects over Dictionaries:** `TrickResult`, `ScoringResult`
- **Singleton façade:** `RulesManager` (autoload as `RulesSingleton`)

---

## Roadmap (next steps)

### Assets & UI

- Card art (`assets/cards/`), `CardView.tscn` (hover pop, click select)
- `HandView.tscn` (fan layout, z-ordering, selection)
- Trick/table area & deal animation

### Gameplay loop

- Multi-round progression (1 → max → 1)
- Hook UI to `Round` via `RulesSingleton` (validate, play, advance)

### Polish

- Save/load minimal state
- Sound/animation cues for trick win and scoring

---

## License

This project is proprietary and provided for **portfolio review only**.  
© 2025 Tudor Suteu. **All rights reserved.**  
No copying, modification, distribution, or commercial use without written permission.