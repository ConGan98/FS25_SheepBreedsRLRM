<p align="center">
  <img src="images/icon.png" alt="FS25 Sheep Breeds for RLRM" width="220"/>
</p>

<h1 align="center">FS25 Sheep Breeds for RLRM</h1>

A breed pack for **Realistic Livestock – Ritter (RLRM)** that adds **12 real-world sheep breeds** and
**9 goat breeds**, each with its own textures, age-specific store icons and balanced stats. On top of
the breeds:

- **Coat stages** for sheep (shorn → fleece → heavy fleece), with long-wool coats on the Black Face
  and the Blue Faced Leicester and a short, fluffy pile of wool on most of the others
- **Real horns** for each horned sheep breed, and horns by breed and sex on the goats
- **Goats with their own shapes:** lop ears, buck bodies and beards, and long coats, including an Angora
  whose mohair can be shorn
- **Ram and buck anatomy**, hidden once the animal is castrated
- **Real ear tags** with Irish or UK numbers
- **Spray marks** fitted to each body and coat
- **Livestock trailers** that show the animals as they look in the pen

> **The breeds are built on Giants' existing sheep and goat models.** Every breed reuses the base
> game's sheep and goat meshes (adult / young / baby) with its own texture, on the same skeletons and
> animations. The extra coats, horns, goat versions, ram parts, ear tags and spray marks are added to
> those models, so every animation works with all of them.

## Requirements

- **[Realistic Livestock – Ritter (FS25_RealisticLivestockRM)](https://github.com/rittermod/FS25_RealisticLivestockRM)** — **required.**
  This pack is a bridge for RLRM and does nothing on its own.
- **Animal Systems Realism** — optional. Its shearing and spray cans work with this pack's coats and
  spray marks.

## Installation

1. Install and enable **RLRM** (link above).
2. Put `FS25_SheepBreedsRLRM.zip` in your Farming Simulator 25 `mods` folder.
3. Enable this pack in the in-game mod list.

### ⚠ Important — refresh the animal dealer
After loading the mod for the first time, **refresh the animal dealer** so the new breeds show up in
the buy list. Until the dealer is refreshed it will keep showing its old stock and the new breeds
won't appear.

## Sheep breeds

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
Welsh), so nothing is wildly out of line with the vanilla breeds.

## Goat breeds

Each breed is available as a **doe** (female) and a **buck** (male).

| Breed | Horns (doe / buck) | Doe / Buck | Milk | Feed | Buy → Sell | Best for |
|-------|:------------------:|-----------:|:----:|:----:|-----------:|----------|
| Saanen | – / – | 33 / 37 kg | 36 | 55 | 1725 → 1100 | Dairy: the highest milk yield of any goat |
| Toggenburg | – / – | 28 / 31 kg | 30 | 50 | 1650 → 1050 | Dairy: high milk on moderate feed |
| British Alpine | – / – | 30 / 35 kg | 33 | 53 | 1650 → 1050 | Dairy: high milk; a hardy forager |
| Anglo-Nubian | – / – | 32 / 37 kg | 25 | 55 | 1875 → 1200 | Dairy: rich, creamy milk; lop ears |
| Boer | ✓ / ✓ | 40 / 48 kg | 11 | 63 | 1950 → 1450 | Meat: fast growth, heavy carcass; lop ears |
| Old Irish Goat | ✓ / ✓ | 20 / 24 kg | 14 | 40 | 1350 → 850 | Hardy and cheap to keep; long shaggy coat |
| Bagot | ✓ / ✓ | 18 / 22 kg | 10 | 38 | 1800 → 900 | Rare heritage; small, hardy, eats little |
| Golden Guernsey | – / – | 25 / 28 kg | 26 | 45 | 1950 → 1100 | Rare dairy; good milk on modest feed |
| Angora | ✓ / ✓ | 19 / 26 kg | – | 45 | 1725 → 950 | Fibre: mohair, sold as wool (72) |

**How to read the numbers**
- **Doe / Buck** — mature target weight in kg, on RLRM's goat scale.
- **Milk** — the doe's goat milk yield (RLRM's own goat gives 25). A doe starts milking when she kids.
- **Feed** and **Buy → Sell** — the doe's, read as in the sheep table.

All stats are factors on RLRM's own goat. Every breed but the Angora gives goat milk the way RLRM's
goats do, the dairy breeds the most. The pack's goats breed with each other, not with sheep.

Every breed shows a short info line in the purchase menu, and the pack is translated into 9 languages
(EN, DE, FR, IT, ES, NL, PL, PT, RU).

## Sheep: coats, horns and rams

**Coat stages.** Every adult sheep has three coats on the same skeleton:

| Coat | When |
|------|------|
| Freshly shorn | the first 2 in-game months after shearing |
| Standard fleece | growing back, up to 8 months after shearing — and any sheep that has never been shorn |
| Heavy fleece | from 8 months after shearing until it is shorn again |

Each sheep's coat is saved with the savegame and synced in multiplayer, and the shorn and
heavy-fleece coats are textured for all 12 breeds.

**Long wool.** The Black Face has a long, coarse, shaggy fleece, and the Blue Faced Leicester has long,
fine, curly locks. The wool is longer on the heavy fleece, where the Black Face's hangs to its hocks.

**Fluff.** The other breeds, all but the EasyCare, have a short pile of wool tufts over the fleece that
gives them a softer, fuller look up close: light on the standard fleece, fuller on the heavy fleece. The
tufts take their colour from the wool underneath and leave spray marks clear.

RLRM has no per-sheep shearing of its own, so a sheep is shorn with the console commands below, by
Animal Systems Realism, or by another shearing mod that supports this pack (mods can call
`SheepCoat.setShorn(animal, true)`).

**Horns.** Each horned breed has its own thick horns, heavy at the base and ridged across, in its own
horn colour. Ewes and rams wear the same horns:
- **Black Face:** the horns spiral back, down behind the ear and forward under it, the tips turning out.
- **Dorset Horn:** a tighter curl, close beside the face.
- **Norfolk Horn:** big spirals opening wider to the sides.
- **Jacob:** either four horns or two. Each Jacob keeps the same horns for life, and about 6 in 10
  have four.

**Ram anatomy.** Adult rams show ram anatomy. It is hidden on ewes and on castrated males — straight
away when you castrate a ram from the animal menu, and by the next in-game day when the herdsman does it.

## Goats: ears, horns, bucks and coats

- **Lop ears** on the Anglo-Nubian and the Boer: long ears hanging down beside the face, on does,
  bucks, kids and babies.
- **Horns by breed and sex.** The Saanen, Toggenburg, British Alpine, Anglo-Nubian and Golden Guernsey
  are polled. The Boer's horns curve back and down, heavier on the buck. The Bagot and the Old Irish
  buck have long horns sweeping out and back. The Angora buck has corkscrew horns and the doe small
  ones.
- **Bucks** have their own body without the udder, a longer and fuller beard, and buck anatomy,
  hidden once a buck is castrated.
- **Long coats:** a long shaggy coat on the Old Irish Goat and a coat of curly mohair locks on the
  Angora.
- **Angora shearing.** The Angora's mohair grows back like the sheep's wool: it looks shorn for 2
  months after shearing, then grows back to its mohair coat, with a long mohair coat from 8 months on.

## Ear tags, spray marks and trailers

**Ear tags.** Every sheep and goat in the pack wears plastic ear tags fitted to its ears, in RLRM's
tag colours. The left tag shows the official number, either Irish (372 / birth year-herd / check digit
and animal number) or UK (UK / herd mark / check digit and animal number). The right tag shows the
animal's name, or the number again if it has no name. Pick the style with `sbEarTags IE|UK`; Irish is
the default.

**Spray marks.** Marked sheep, lambs and goats show the spray mark lying on their own back, fitted to
each coat. When an animal is shorn or its coat grows back, the mark moves to the new coat and keeps
its colour. Works with RLRM's Mark button and with Animal Systems Realism's spray cans.

**Trailers.** Sheep and goats in a livestock trailer look as they do in the pen, with their breed's
colours, coat, horns, long wool and ear tags.

## Console commands

Host / single player:

| Command | Does |
|---------|------|
| `sbCoatShearAll [true\|false]` | Shear every sheep and Angora (`true`, the default), or reset them to the standard fleece (`false`) |
| `sbCoatSetAll shorn\|fleece\|woolly` | Put every sheep and Angora at the start of a coat stage |
| `sbRamParts` | Re-check the ram and buck anatomy on every animal and report the counts |
| `sbEarTags IE\|UK` | Pick the ear tag style (saved in the mod's settings folder) |

## For other mods

- `SheepCoat.setShorn(animal, shorn)`, `SheepCoat.setStage(animal, stage)`, `SheepCoat.getStage(animal)`
  and `SheepCoat.isShorn(animal)` drive and read the coats (sheep and Angoras).
- `SheepRamParts.isEntire(animal)` is true for an uncastrated adult male.
- `SheepGoatBreeds.isGoat(subTypeName)` is true for RLRM's goats and the pack's goat breeds.
- `SheepGoatModels.isShearable(subTypeName)` is true for the goats whose coat can be shorn, and
  `SheepGoatModels.coatNodeFor(animal, stage)` names the long-coat node a goat shows.
- `SheepHornsHook.getCrown(animal)` names the horns a sheep wears, and
  `SheepHornsHook.applyToNode(rootNode, subTypeName[, four])` puts a breed's horns on any copy of the
  adult sheep model.

See [CHANGELOG.md](CHANGELOG.md) for what changed in each version.

## Credits

- Breed textures, store icons, coats, horns, goat versions, ram and buck anatomy, ear tags, spray
  marks and configuration by **Con_Gan**.
- Built for **Realistic Livestock – Ritter**. The sheep and goat meshes are Giants / RLRM assets; the
  coats, horns and goat versions are built on them.
