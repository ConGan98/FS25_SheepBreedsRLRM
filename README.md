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
- **Prices for RLRM 1.5:** each breed has its own meat and breeding values, real weights and growth
  curves

> **The breeds are built on Giants' existing sheep and goat models.** Every breed reuses the base
> game's sheep and goat meshes (adult / young / baby) with its own texture, on the same skeletons and
> animations. The extra coats, horns, goat versions, ram parts, ear tags and spray marks are added to
> those models, so every animation works with all of them.

## Requirements

- **[Realistic Livestock – Ritter (FS25_RealisticLivestockRM)](https://github.com/rittermod/FS25_RealisticLivestockRM)** — **required.**
  This pack is a bridge for RLRM and does nothing on its own. The breeds' weights, growth and values
  are set for **[RLRM 1.5.0.0](https://github.com/rittermod/FS25_RealisticLivestockRM/releases/tag/v1.5.0.0)**
  or newer (tested in game on its last pre-release and checked against the final version's code). With
  an older RLRM the prices won't match the tables below.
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

### Updating from 0.3.0.0 or earlier
Refresh the animal dealer again so its stock is made at the new weights. In an existing save, the goats
keep their old, lighter weights and grow into their real ones; until they do, a goat sold for meat
fetches less. A grown ewe or doe is valued mostly on her breeding, so her weight hardly changes what
she's worth.

## Sheep breeds

Each breed is available as a **ewe** (female) and a **ram** (male).

| Breed | Horns | Ewe / Ram | Wool | Feed | Lamb / Ewe value | Best for |
|-------|:-----:|----------:|:----:|:----:|-----------:|----------|
| Texel | – | 75 / 100 kg | 60 | 116 | 255 / 1428 | Heavy terminal meat; lean carcass |
| Suffolk | – | 75 / 100 kg | 60 | 116 | 246 / 1328 | Terminal sire; fast-growing meat lambs |
| Blue Faced Leicester | – | 70 / 92 kg | 70 | 112 | 207 / 1408 | Maternal / crossing sire; fine wool |
| Border Leicester | – | 75 / 100 kg | 90 | 116 | 227 / 1248 | Longwool; heavy fleece + strong mothers |
| Belclare | – | 65 / 86 kg | 70 | 107 | 209 / 1191 | Productive maternal all-rounder |
| Dorset Horn | ✓ | 62 / 84 kg | 70 | 105 | 195 / 1170 | Versatile meat; out-of-season lambing |
| Cheviot | – | 55 / 73 kg | 80 | 99 | 163 / 848 | Hardy hill dual-purpose |
| Kerry Hill | – | 55 / 73 kg | 80 | 99 | 163 / 880 | Dual-purpose; quality wool |
| Norfolk Horn | ✓ | 55 / 73 kg | 65 | 99 | 158 / 853 | Rare hardy heritage grazer |
| Black Face (Mountain) | ✓ | 58 / 78 kg | 90 | 101 | 167 / 835 | Hardy hill; heavy coarse wool, low feed |
| EasyCare | – | 60 / 80 kg | 45 | 103 | 178 / 943 | Low-maintenance; sheds its fleece (minimal wool) |
| Jacob | ✓ | 48 / 64 kg | 90 | 93 | 133 / 745 | Heritage; high-value speciality wool |

**How to read the numbers**
- **Ewe / Ram** — adult weight in kg. Lambs grow towards it on RLRM's growth curves, fast at first and
  fully grown at 3 years.
- **Wool** — fleece yield per shear; higher = more wool income (45 = barely any → 90 = heavy fleece).
- **Feed** — daily food/water appetite; higher = eats and drinks more.
- **Lamb / Ewe value** — what RLRM 1.5 pays: a 6-month lamb sold for meat, and a ewe's breeding value at
  3 years, in lamb, with average genetics. An open ewe is worth less, and RLRM also counts health,
  genetics, age and, once grown, a year of wool. The dealer adds its markup when you buy.

All stats are calibrated against RLRM's base sheep (Landrace, Steinschaf, Swiss Mountain, Black
Welsh), so nothing is wildly out of line with the vanilla breeds. Growth and values follow RLRM 1.5's
own: the lowland breeds grow like its Landrace and the hill and heritage breeds like its Black Welsh,
and a lamb is worth about 5 per kg, more for the Texel and Suffolk carcass and less for the small
hill breeds.

## Goat breeds

Each breed is available as a **doe** (female) and a **buck** (male).

| Breed | Horns (doe / buck) | Doe / Buck | Milk | Feed | Kid / Doe value | Best for |
|-------|:------------------:|-----------:|:----:|:----:|-----------:|----------|
| Saanen | – / – | 65 / 85 kg | 36 | 55 | 165 / 1580 | Dairy: the highest milk yield of any goat |
| Toggenburg | – / – | 55 / 70 kg | 30 | 50 | 141 / 1508 | Dairy: high milk on moderate feed |
| British Alpine | – / – | 60 / 80 kg | 33 | 53 | 153 / 1508 | Dairy: high milk; a hardy forager |
| Anglo-Nubian | – / – | 63 / 85 kg | 25 | 55 | 160 / 1723 | Dairy: rich, creamy milk; lop ears |
| Boer | ✓ / ✓ | 80 / 110 kg | 11 | 63 | 251 / 2082 | Meat: fast growth, heavy carcass; lop ears |
| Old Irish Goat | ✓ / ✓ | 40 / 55 kg | 14 | 40 | 104 / 1221 | Hardy and cheap to keep; long shaggy coat |
| Bagot | ✓ / ✓ | 35 / 50 kg | 10 | 38 | 92 / 1292 | Rare heritage; small, hardy, eats little |
| Golden Guernsey | – / – | 50 / 65 kg | 26 | 45 | 129 / 1580 | Rare dairy; good milk on modest feed |
| Angora | ✓ / ✓ | 38 / 60 kg | – | 45 | 100 / 1364 | Fibre: mohair, sold as wool (72) |

**How to read the numbers**
- **Doe / Buck** — adult weight in kg. Kids grow towards it on RLRM's goat growth curves, fully grown
  at 2½ years.
- **Milk** — the doe's goat milk yield (RLRM's own goat gives 25). A doe starts milking when she kids.
- **Feed** — the doe's, read as in the sheep table.
- **Kid / Doe value** — a 3-month kid sold for meat, and a doe's breeding value at 3 years, in kid.
  As with the ewes, RLRM also counts health, genetics, age and a year of her milk (or mohair).

All stats are scaled from RLRM's own goat (a 65 kg doe and an 85 kg buck); the Boer kid carries a meat
premium. Every breed but the Angora gives goat milk the way RLRM's goats do, the dairy breeds the most.
The pack's goats breed with each other, not with sheep.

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
