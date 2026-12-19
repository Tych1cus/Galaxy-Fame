# Galaxy Fame: handover

Read this first before changing anything. It explains what the game is, which files do what, who owns them, how changes go live, and what has been built so far. It was last updated on 19 December 2026.

---

## 1. What the game is

Galaxy Fame is a browser game built from a handful of files, with no build step and no framework.

- **Live game:** https://tych1cus.github.io/Galaxy-Fame/ (GitHub Pages serves the `main` branch)
- **Repo:** `Tych1cus/Galaxy-Fame`, branch `main`
- **Developer Mode:** `devious.html`, the same game with archdevious's lever, reels and test tools

**The loop:** your bag of planets and items is dealt onto a 5 × 4 board every spin, and the pieces score fame (⭐). Five spins make one fame goal. Reach the goal and you shop for relics, then the next goal is harder. Miss it and the run ends. There are 10 goals. A run earns Star Shards (✨), which buy permanent Observatory upgrades. Beating the game unlocks the next Prestige level (I to X). Beating Prestige X unlocks the Campaign and Leeroy Jenkins mode.

**The design idea:** every planet kind has an aura (a synergy), relics change pieces and auras, and the fun is finding the combo that breaks the numbers. Auras are meant to be discovered, not explained.

---

## 2. Files and who owns them

| File | What it is | Owner |
|---|---|---|
| `index.html` | The whole game: HTML, CSS and JS in one file (~3 MB) | Tych1cus (the game's author) |
| `devious.js` | Effects, sound, **music**, Developer Mode, the **Compendium**, the **Campaign** | archdevious (the Campaign chapters inside it are Tych1cus's story) |
| `leaderboard.js` | Online leaderboard and personal best (archdevious's Supabase database) | archdevious |
| `devious.html` | Developer Mode build, made from `index.html` by archdevious's robot | archdevious's robot |
| `tools/patches.json`, `tools/devious_patches.json` | The robot's list of find-and-replace fixes | archdevious |
| `tools/apply_patches.py`, `.github/workflows/*` | The robot itself | archdevious |
| `tools/STATUS.md`, `tools/GAME-CHECK.md` | The robot's report after every upload | written by the robot |
| `wiki.html`, `wiki-reference.html` | Player guide and full reference | shared |
| `board.html`, `stats.html` | Leaderboard page and stats page | archdevious |
| `dust-test.html` | A copy of the game used as a **test page** for trying changes before they go live | Tych1cus |

**Rule:** don't change archdevious's files or the robot's lists without asking. Tych1cus has okayed the Campaign chapter work in `devious.js`.

---

## 3. How a change goes live

1. **Always start from the newest version on `main`.** archdevious works on the same repo, and building on an old copy deletes their work.
2. Make the change, then check it runs: pull the `<script>` out of `index.html` and run `node --check` on it, or load it in a headless browser.
3. **Test the change in the game's own code** (see section 4). "Fixed" means measured, not "looks right".
4. Push to `main`. GitHub Pages updates in about 1–2 minutes.
5. **archdevious's robot runs after every upload** of `index.html`, `devious.js` or the patch lists. It re-adds the `leaderboard.js` and `devious.js` script lines, applies the patch list, rebuilds `devious.html`, and commits "auto: re-apply fixes after upload".
6. **Check afterwards:**
   - `tools/GAME-CHECK.md` says "Everything passed" with no ❌.
   - `tools/STATUS.md` has no new "NEEDS A LOOK" lines that you caused.
   - The robot's commit didn't change your new code.

**About the robot's patch list:** each entry is "find this text, replace it with that". If you change a line that an entry looks for, the entry stops matching and shows "NEEDS A LOOK". That's harmless, but tell archdevious so they can tidy the list. If an entry's *find* text is still in the file, the robot will quietly put the old version back.

**Note:** another AI session once added game features as entries in `tools/patches.json` (Leeroy on Prestige X only, a 12-level Leeroy cap, the Prestige X goal curve, the first-run Observatory prompt). They work, but they live in archdevious's file. Ideally move them into `index.html` and remove the entries, with archdevious's agreement.

**Browsers cache `devious.js`.** After a Campaign change, players often need **Ctrl+Shift+R** (Cmd+Shift+R on a Mac) to see it. A version tag on the script line would fix this, but the robot watches that exact line, so it needs archdevious's OK first.

---

## 4. How to test

The reliable way is to load the real files in a headless browser (Playwright is preinstalled in Claude Code cloud sessions) and call the game's own functions:

- `newGame()`, `spin()` (async), `score(cells)`, `RT(goalIndex)` (fame goal), `sysVal(system)`, `galVal(galaxy)`, `pre(cells)` (Destroyer shots), `offer()`, `shopPool()`, `campPlay(chapter)`
- Set `sleep = () => Promise.resolve()` to skip animations, and `window.DV = null` to skip archdevious's effects.
- `newGame()` replaces the global `G`, so read `G` again after calling it.
- **Block the network in tests** (route every non-`file:` request to abort and stub `fetch`) so test runs never post scores to the real leaderboard.
- **Opening the game in a private window** gives you a brand-new player: no upgrades, every tip, empty Compendium.

---

## 5. Core numbers

- **Goal ladder:** `RENT = [30, 55, 128, 255, 502, 850, 1388, 1900, 2400, 2900]`, 5 spins per goal.
- **`RT(t)`** = RENT × (1 − 4% per Goal Haggling level) × (1 + the Prestige fame %) × (the Prestige X curve on P10) × (1 + 13% per Leeroy level).
- **Prestige X curve** (`LJC`): goals 4–6 ×0.95 / 0.90 / 0.93, goal 7 ×1, goals 8–10 ×1.10 / 1.25 / 1.45.
- **Pick odds:** each planet kind and Cosmic Dust weigh 3; items weigh by rarity: Common 3, Uncommon 2, Rare 1.2, Epic 0.6, Legendary 0.25. "Find more often" adds 35% of a kind's weight per boost, taken from everything else.
- **Black Holes** eat 15% of each neighbour's score that spin (12.5% from Prestige IV), plus 5% per Volcanic aura tier, ×1.2 with Event Horizon, and store it for good.

### Prestige levels (cumulative)

| P | Rule |
|---|---|
| I | Goals +20% |
| II | Rerolls cost 3 💰 |
| III | 1 fewer starting planet |
| IV | Black Holes eat 12.5%, not 15% |
| V | Solar Systems need 1 more planet |
| VI | Gain 1 Space Debris |
| VII | Galaxies need 1 more Solar System |
| VIII | Auras need 5 more points per tier |
| IX | Solar Systems give +10 ⭐ instead of +15 |
| X | Prestige X goal curve; beating it unlocks Campaign and Leeroy |

Fame % goes 20, 30 … 110 from P1 to P10.

### Observatory (max levels)

Starting Fleet 2, Seed Capital 3, Goal Haggling 5, Scout Network 1, Fame Mastery 5, Relic Tinkering 2, Grand Bazaar 1, Swift Formation 2, Cool Kid 1. **Leeroy Jenkins:** Prestige X only, up to 12 levels, each +13% goals and +10% shards. Players pick their level by clicking numbered pips.

---

## 6. What was built (Nov–Dec 2026)

**Emerging Stars (dust)**
- Chain: Dust 2 → Cloud 5 → Protostar 10 → Giant Star 20 → Super Giant 40 → **Hypergiant** 150.
- Thick Dust ("Buff Emerging Stars") adds +2 per dust inside each star.
- Super Giants and Hypergiants spit a Cosmic Dust onto an empty square after each roll.
- Relics: **Quadruple Dust** (needs Triplet), **Star Nursery** (Black Holes score 2× touching Emerging Stars).

**Asteroids and ships**
- 4 touching Asteroids become an **Asteroid Belt**: 10 ⭐ (20 with Scrap Collector), counts as 4 Asteroids for Quarries. Belts form before ships fire.
- Destroyers gain +2 per Asteroid. **Heavy Munitions** +5. Scrap Collector +4.
- Destroyers shoot Belts without breaking them, and shoot Space Debris (−1 debris, +1 ship).
- **Ship upgrades:** 2 matching Destroyers merge. Mk II is worth 6, gains +2 more per Asteroid, +1 range. Mk III (max) is worth 12, +4 more, +2 range. Merged ships keep both ships' earned ⭐. Each Mk has its own art.
- archdevious's patch removed Heavy Munitions' range, so range now only comes from ship upgrades.
- Radio Array is capped at 2 per run. Salvage Rights also pays when ships shoot.

**Auras**
- **Nebula:** Nebula Systems permanently grow +1 per tier every spin for every 2 adjacent planet types. Black Holes and items don't count. Planets inside neighbouring Systems and Galaxies do.
- **Supernova:** +1 💰 per tier per spin, plus a once-per-run choice: burnt-out Supernovas leave a Cosmic Dust or an Asteroid.
- **Chorus:** +2 at tier 1, +1 more per tier.
- **Ice:** text shows only the total.
- Systems and Galaxies show permanent growth as a **🌌 +N badge**. Galaxies keep their Systems' growth.

**Hazards**
- **Space Debris** (from P6): −1, 1 worse every other spin, can't be removed.
- **Solar Flare:** removed from P9, now used only in Campaign Chapter 6. The flare code lives in `flareBurn()` in `index.html` and supports several flares at once through the `campFlares()` hook.

**Other**
- **300 titles:** 10 ranks × 10 steps × 3 tiers (plain, Galactic, Multi-Verse), from lifetime shards only.
- **Compendium** in the normal game: shows only what the player has discovered.
- **Continue Run** saves the full run (board, screen, shop, picks) whenever the screen changes.
- **Name box** on the welcome screen and main menu.
- **"Already in your bag"** line on the starting picks.
- **"Fame toward goal N"** in the fame box.
- **Center Stage** covers the 6 centre squares, and Corner Beacons and Center Stage both work on Black Holes.
- **Lucky Dice** gives its free reroll in the shop where you buy it.
- The Speed up button was removed, since the 1x–5x speed buttons cover it.

---

## 7. Campaign (in `devious.js`)

- Chapters live in the `CHAP` list. Progress is saved per chapter **id**, so reordering chapters doesn't mix up progress.
- Every chapter uses **Prestige X rules and the Prestige X curve**, whatever Prestige is selected.
- Leeroy is off in the Campaign, and Campaign runs never go to the leaderboard.
- Unlocking a chapter costs 200 ✨, and each needs the one before it beaten.
- The Campaign screen folds chapters open and closed. Beaten chapters show Story, Challenge, Ending and the **player's best score** on the right of the title row (saved on the device only).
- **Assume all Observatory upgrades are maxed** when balancing chapters.

| # | id | Name | Rules |
|---|---|---|---|
| 1 | `sky` | Young Sky Master | Start: Debris Field, Forest, Orbital Factory, 2 Asteroids. No Destroyers before goal 5; every pick in goal 5 is a Destroyer; none after. No Quarries or Quarry relics. |
| 2 | `mine` | If You Can't Beat Them | Start: 2 Quarries. An Asteroid every other spin. No Destroyers. Goals ×2, goals 8–10 another ×1.25. |
| 3 | `rescue` | Lost in Space | Start: a Destroyer. An Astronaut on spin 1 of every goal. Destroyers rescue Astronauts in range. Win needs 10 rescued. Goals +30%. No Forests or Forest relics. |
| 4 | `1` | The Dust Reaches | archdevious's chapter, story edited. Start: Twin Dust, 2 fewer planets, 2 Cosmic Dusts. Supernovas burning out drop 2 Cosmic Dusts. Goals 9 and 10 are 500 lower. |
| 5 | `galaxy` | A Galaxy of His Own | Start: a Black Hole. No two of the same planet in a Solar System. Win needs a Galaxy. |
| 6 | `flares` | Houston, We Have a Problem | Start: Permafrost Choir, 4 Ice Planets pinned in the corners, 2 Ice boosts. A new Solar Flare on spin 1 of every goal and on spin 4 of most (not goals 3 and 5), up to 14, on outside squares including corners. Ships safe. Ice puts flares out. Goals ×2.7, goals 9–10 ×3.6. |
| 7 | `council` | Breaking Free | 15 rounds, no fame goals: every round moves on (`RT` returns 0 at the goal check, and `RENT` is stretched to 15 entries only while this chapter runs). The Council banks a fixed score each round (`COUNCIL` list, ~129k in total). Win by having more ⭐ than the Council after round 15. A Council box on the side shows You / Council / ahead-behind plus a Council line after rounds 1, 4, 7, 10 and 13. First-guess numbers: tune `COUNCIL` after real play. |

archdevious's "Pirates in the Reaches" chapter is saved, unused, in `CHAP_LATER`, with all its code intact.

**The story so far:** a Young Sky Master on a forest world builds a ship to fight asteroids, turns asteroids into a mining economy, rescues lost astronauts, develops the Dust Reaches ("Young Sky Master isn't so young anymore"), builds his own galaxy, and puts out solar flares with ice, and finally outshines the Star Council (Chapter 7). He doesn't need their approval and never gets it: they're left stunned, and he tips his hat and walks out to keep painting the sky. "Sky Master" is written as a name, without "the", except where it reads better with it.

---

## 8. Tych1cus's preferences

- **"Maybe", "what if", "I think" mean brainstorming:** lay out the options and numbers, then wait. Clear instructions ("do it", "punch it", "push it live") mean build and ship.
- **UI text is short.** No formula text, and never the word "Fame" where ⭐ fits. Show totals, not working.
- **Auras are a surprise:** planet descriptions don't mention them.
- **No decimals in planet maths.**
- **Code and text change together:** when a number changes, update every place it's written, the wiki included.
- **Keep explanations plain and short.** Tych1cus isn't a programmer.

---

## 9. Open ideas and loose ends

- **Campaign leaderboard:** needs archdevious to add a chapter field to their database.
- **Fix for cached `devious.js`:** needs archdevious's OK, because of the robot.
- **Move the other session's features** out of `tools/patches.json` and into `index.html`.
- **Destroyer relics** (Heavy Munitions etc.) show in the shop before you own a Destroyer. Possible fixes: lock them until you own one, and/or make Destroyers Uncommon.
- **"Find more often" boosts** shrink rare items' odds; a flat boost was suggested.
- **Mobile lag:** the live-synthesised music roughly doubles stutter during spins. Lighter music and a low-effects option were suggested (archdevious's file).
- **Combo report and balance:** the Quarry Galaxy (+ Belts + Radio Arrays) is the strongest engine (a ~298k top score vs ~135k), and only Quarry and Verdant scale enough for high Leeroy.
- **Closing the page mid-spin** returns to just before the spin, which allows rerolling a bad spin.
- **Chapter 6 Ice boosts:** 2 now (~39% Ice per pick screen); 6 would give ~60%.
