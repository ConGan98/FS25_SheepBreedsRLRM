<p align="center">
  <img src="images/icon.png" alt="FS25 Sheep Breeds for RLRM" width="220"/>
</p>

<h1 align="center">FS25 Sheep Breeds for RLRM</h1>

A breed pack for **Realistic Livestock – Ritter (RLRM)** that adds **12 real-world sheep breeds**,
each with its own textures, age-specific store icons, and balanced stats — plus **coat stages**
(shorn → fleece → heavy fleece) and **ram anatomy** on adult rams.

> **The breeds are built on Giants' existing sheep models.** Every breed reuses the base game's
> sheep meshes (ewe / lamb / baby) with its own texture, and horned breeds reuse the game's horn
> mesh. The adult model additionally carries the shorn and heavy-fleece coats (reshaped from
> Giants' ewe mesh) and a small ram-anatomy mesh, all on the same skeleton and animations.

## Requirements

- **[Realistic Livestock – Ritter (FS25_RealisticLivestockRM)](https://github.com/rittermod/FS25_RealisticLivestockRM)** — **required.**
  This pack is a bridge for RLRM and does nothing on its own.

## Installation

1. Install and enable **RLRM** (link above).
2. Put `FS25_SheepBreedsRLRM.zip` in your Farming Simulator 25 `mods` folder.
3. Enable this pack in the in-game mod list.

### ⚠ Important — refresh the animal dealer
After loading the mod for the first time, **refresh the animal dealer** so the new breeds show up in
the buy list. Until the dealer is refreshed it will keep showing its old stock and the new breeds
won't appear.

## Breeds in this pack

Each breed is available as a **ewe** (female) and a **ram** (male).

| Breed | Horns | Ewe / Ram | Wool | Feed | Buy → Sell | Best for |
|-------|:-----:|----------:|:----:|:----:|-----------:|----------|
| Texel | – | 75 / 100 kg | 60 | 116 | 1000 → 930 | Heavy terminal meat; lean carcass |
| Suffolk | – | 75 / 100 kg | 60 | 116 | 900 → 837 | Terminal sire; fast-growing meat lambs |
| Blue Faced Leicester | – | 70 / 92 kg | 70 | 112 | 1000 → 930 | Maternal / crossing sire; fine wool |
| Border Leicester | – | 75 / 100 kg | 90 | 116 | 880 → 818 | Longwool; heavy fleece + strong mothers |
| Belclare | – | 65 / 86 kg | 70 | 107 | 820 → 763 | Productive maternal all-rounder |
| Dorset Horn | ✓ | 62 / 84 kg | 70 | 105 | 850 → 790 | Versatile meat; out-of-season lambing |
| Cheviot | – | 55 / 73 kg | 80 | 99 | 750 → 698 | Hardy hill dual-purpose |
| Kerry Hill | – | 55 / 73 kg | 80 | 99 | 780 → 725 | Dual-purpose; quality wool |
| Norfolk Horn | ✓ | 55 / 73 kg | 65 | 99 | 800 → 744 | Rare hardy heritage grazer |
| Black Face (Mountain) | ✓ | 58 / 78 kg | 90 | 101 | 700 → 651 | Hardy hill; heavy coarse wool, low feed |
| EasyCare | – | 60 / 80 kg | 45 | 103 | 760 → 707 | Low-maintenance; sheds its fleece (minimal wool) |
| Jacob | ✓ | 48 / 64 kg | 90 | 93 | 650 → 604 | Heritage; high-value speciality wool |

**How to read the numbers**
- **Ewe / Ram** — mature target weight in kg (bigger = more meat value when sold).
- **Wool** — fleece yield per shear; higher = more wool income (45 = barely any → 90 = heavy fleece).
- **Feed** — daily food/water appetite; higher = eats and drinks more.
- **Buy → Sell** — adult price guide; RLRM also scales price by age and health.

All stats are calibrated against RLRM's base sheep (Landrace, Steinschaf, Swiss Mountain, Black
Welsh), so nothing is wildly out of line with the vanilla breeds. Each breed also shows a short
info line in the purchase menu, and the pack is translated into 9 languages
(EN, DE, FR, IT, ES, NL, PL, PT, RU).

## Coats and rams

**Coat stages.** Every adult sheep has three coats on the same skeleton, so all of the game's
animations work with each of them:

| Coat | When |
|------|------|
| Freshly shorn | the first 2 in-game months after shearing |
| Standard fleece | growing back, up to 8 months after shearing — and any sheep that has never been shorn |
| Heavy fleece | from 8 months after shearing until it is shorn again |

Each sheep's coat is saved with the savegame and synced in multiplayer, and the shorn and
heavy-fleece coats are textured for all 12 breeds.

RLRM has no per-sheep shearing of its own, so a sheep is shorn with the console commands below or
by a shearing mod that supports this pack (mods can call `SheepCoat.setShorn(animal, true)`).

**Ram anatomy.** Adult rams show ram anatomy. It is hidden on ewes and on castrated males — straight
away when you castrate a ram from the animal menu, and by the next in-game day when the herdsman does it.

**Console commands** (host / single player):

| Command | Does |
|---------|------|
| `sbCoatShearAll [true\|false]` | Shear every sheep (`true`, the default), or reset them to the standard fleece (`false`) |
| `sbCoatSetAll shorn\|fleece\|woolly` | Put every sheep at the start of a coat stage |
| `sbRamParts` | Re-check the ram anatomy on every sheep and report the counts |

See [CHANGELOG.md](CHANGELOG.md) for what changed in each version.

## Credits

- Breed textures, store icons, coats, ram anatomy and configuration by **Con_Gan**.
- Built for **Realistic Livestock – Ritter**. The sheep meshes and horn model are Giants / RLRM
  assets; the shorn and heavy-fleece coats are edits of Giants' ewe mesh.
