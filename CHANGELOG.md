# Changelog

## 0.2.0.0 — 2026-10-22

### Added
- **Coat stages.** The adult sheep model now has three coats on the same skeleton, so every
  animation works with every coat: **freshly shorn**, the **standard fleece**, and a **heavy fleece**.
  The shorn and heavy-fleece coats come with their own breed textures for all 12 breeds.
- **Wool regrowth.** A shorn sheep looks shorn for 2 in-game months, grows back to the standard
  fleece, and turns into a heavy fleece 8 months after shearing. A sheep that has never been shorn
  keeps the standard fleece. The coat is per sheep, saved with the savegame and synced in multiplayer.
  RLRM has no per-sheep shearing of its own, so sheep are shorn with the console commands below or
  by a shearing mod that supports this pack (see *For other mods*).
- **Ram anatomy.** Adult rams now show ram anatomy. It is hidden on ewes and castrated males — straight
  away when a ram is castrated from the animal menu, and by the next day when the herdsman does it.
- **Console commands** (host / single player):
  - `sbCoatShearAll [true|false]` — shear every sheep, or reset them to the standard fleece
  - `sbCoatSetAll shorn|fleece|woolly` — put every sheep at the start of a coat stage
  - `sbRamParts` — re-check the ram anatomy on every sheep and report the counts
- **For other mods:** `SheepCoat.setShorn`, `SheepCoat.setStage`, `SheepCoat.getStage`,
  `SheepCoat.isShorn` and `SheepRamParts.isEntire`, so shearing mods can drive the coats.

### Fixed
- Horned breeds showed no horns after loading a savegame until they were moved to another pen.

### Changed
- The mod description now lists all 12 breeds and the new features.

## 0.1.0.0 — 2026-06-30

- First release: **12 sheep breeds** (ewe + ram each) for Realistic Livestock – Ritter — Texel,
  Suffolk, Blue Faced Leicester, Border Leicester, Belclare, Dorset Horn, Cheviot, Kerry Hill,
  Norfolk Horn, Black Face (Mountain), EasyCare and Jacob — with custom textures, age-specific store
  icons, balanced stats, breed info lines, horns for the horned breeds, and 9 languages.
