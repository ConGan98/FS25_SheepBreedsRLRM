# Changelog

## 0.3.1.0 — 2026-12-23

### Changed
- **Prices for RLRM 1.5.** RLRM 1.5 values each sheep and goat on its meat and on its worth as breeding
  or wool or milk stock, instead of reading the price off a list by age. Every breed in the pack now has
  its own values, worked out the way RLRM prices its own breeds:
  - A lamb at 6 months is worth about 5 per kg: 255 for a Texel, 133 for a Jacob. A goat kid at
    3 months is worth 92 (Bagot) to 251 (Boer).
  - A ewe in lamb at 3 years is worth 745 (Jacob) to 1428 (Texel). The Blue Faced Leicester and the
    Dorset Horn carry a breeding premium. A doe in kid is worth 1221 (Old Irish Goat) to 2082 (Boer).
  - A grown sheep is never worth less than its wool, so an open Black Face or Jacob ewe sells on her
    fleece.
- **Growth curves.** Lambs and kids now grow on RLRM 1.5's growth curves, fast at first, instead of in
  a straight line. Lowland sheep grow like RLRM's Landrace and hill and heritage sheep like its Black
  Welsh, fully grown at 3 years; goats grow like RLRM's goat, fully grown at 2½ years. Birth weights
  follow each breed's size, and the heaviest an animal can get is 1.5 times its adult weight.
- **Goats at their real weights.** The goats were on RLRM's old half-size goat scale (a 33 kg Saanen
  doe). They now weigh what the breed does, such as 65 / 85 kg for the Saanen and 80 / 110 kg for the
  Boer, and use RLRM 1.5's goat values. The Angora is valued as a fibre goat.
- **Transport fees** follow RLRM 1.5: about 15 to 110 an animal, down from 50 to 200.
- **Needs RLRM 1.5.0.0** or newer for these prices (tested in game on its last pre-release and checked
  against the final version's code). With an older RLRM the prices won't match the README tables.
- After updating, refresh the animal dealer so its stock is made at the new weights. In an existing
  save, the goats keep their old, lighter weights and grow into the new ones. Until they do, a goat
  sold for meat fetches less.

## 0.3.0.0 — 2026-11-29

### Added
- **Real ear tags.** Every sheep and goat in the pack now wears proper plastic ear tags, fitted to each
  model's ears: the tag hangs down with the print facing forward, and a stud goes through the ear with
  its button on the back. The left tag shows the official number, either Irish
  (372 / birth year-herd / check digit and animal number) or UK (UK / herd mark / check digit and animal
  number). The right tag shows the animal's name in marker, or the number tag again if it has no name.
  The tags keep RLRM's tag colours.
- **Console command:** `sbEarTags IE|UK` picks the ear tag style (Irish by default). The choice is saved
  in the mod's settings folder.
- **Spray marks that fit.** Marked sheep and lambs now show the spray mark lying on their own back, with
  a mark fitted to each coat: shorn, standard fleece and heavy fleece. When a sheep is shorn or its wool
  grows back, the mark moves to the new coat and keeps its colour. Works with RLRM's Mark button and with
  Animal Systems Realism's spray cans.
- **Spray marks on goats.** Marked goats used to show no mark at all. RLRM's goats and the pack's goat
  breeds, kids and babies included, now show the spray mark on their back, laid over the Old Irish
  Goat's shaggy coat and the Angora's mohair. When an Angora is shorn or its mohair grows back, the mark
  moves to the new coat and keeps its colour.
- **Real sheep horns for each horned breed.** The horned breeds had been wearing one thin goat horn.
  Each now has its own thick horns, heavy at the base and ridged across, with a smooth tip. Ewes and
  rams wear the same horns:
  - **Black Face:** the horns spiral back, down behind the ear and forward under it, the tips turning
    out.
  - **Dorset Horn:** a tighter curl, close beside the face.
  - **Norfolk Horn:** big spirals opening wider to the sides.
  - **Jacob:** either four horns (a pair sweeping up, out and back, and a pair curling round the ears)
    or two. Each Jacob keeps the same horns for life, and about 6 in 10 have four.
- **Horn colours per breed.** Each horned breed now has its own horn colour: pale grey horn with dark
  ridges on the Black Face, dark brown-black on the Jacob, near black on the Norfolk Horn and cream on
  the Dorset Horn.
- **Long-wool coats for the Black Face and the Blue Faced Leicester.** The Black Face has a long, coarse,
  shaggy fleece. The Blue Faced Leicester has long, fine, curly locks. The wool is longer on the heavy
  fleece, where the Black Face's hangs to its hocks. Shorn sheep look shorn, as on every breed. Works on
  Animal Systems Realism's sheep too.
- **Fluffier coats on the other breeds.** The Texel, Suffolk, Belclare, Border Leicester, Dorset Horn,
  Cheviot, Kerry Hill, Norfolk Horn and Jacob now have a short pile of wool tufts over the fleece, which
  gives them a softer, fuller look up close: light on the standard fleece and fuller on the heavy fleece.
  The tufts take their colour from the wool underneath, so markings like the Jacob's patches carry through,
  and they leave the spray mark clear. Shorn sheep and the EasyCare are unchanged. Works on Animal Systems
  Realism's sheep and in livestock trailers too.
- **9 goat breeds**, each as a doe and a buck:
  - dairy: Saanen, Toggenburg, British Alpine and Anglo-Nubian
  - meat: Boer
  - Irish and British heritage: Old Irish Goat, Bagot and Golden Guernsey
  - fibre: Angora

  Each breed has its own coat on the adult, the kid and the baby, its own horn colour, its own store
  icons and its own stats (weight, price, feed, water, milk).
  - Every breed except the Angora gives goat milk the way RLRM's own goats do, and the dairy breeds
    give the most. A doe starts milking when she kids.
  - The Angora gives mohair, sold as wool.
  - The pack's goats breed with each other, not with sheep.
  - They wear the same ear tags as RLRM's goats.
- **The goat breeds have their own shapes**, not just their own colours:
  - **Lop ears** on the Anglo-Nubian and the Boer: long ears hanging down beside the face, on does,
    bucks, kids and babies. Their ear tags sit on the outside of the hanging ear, near the top.
  - **Horns by breed and sex.** The Saanen, Toggenburg, British Alpine, Anglo-Nubian and Golden Guernsey
    are polled. The Boer's horns curve back and down, heavier on the buck. The Bagot and the Old Irish
    buck have long horns sweeping out and back. The Angora buck has corkscrew horns and the doe small
    ones.
  - **Bucks** have their own body without the udder, a longer and fuller beard, and buck anatomy, which
    is hidden once a buck is castrated, as on the rams.
  - **Long coats:** a long shaggy coat on the Old Irish Goat and a coat of curly mohair locks on the
    Angora.
  - **Store icons** show each breed's look, and the bucks have their own icons.
- **Angora shearing.** The Angora's mohair grows back like the sheep's wool. It looks shorn for 2 months
  after shearing, then grows back to its mohair coat, and has a long mohair coat from 8 months on.
  `sbCoatShearAll` and `sbCoatSetAll` now include the Angoras, and shearing mods can shear them with
  `SheepCoat.setShorn`.
- **For other mods:**
  - `SheepGoatBreeds.isGoat(subTypeName)` is true for RLRM's goats and the pack's goat breeds.
  - `SheepGoatModels.isShearable(subTypeName)` is true for the goats whose coat can be shorn.
  - `SheepGoatModels.coatNodeFor(animal, stage)` names the long-coat node a goat shows at a coat stage.
  - `SheepHornsHook.getCrown(animal)` names the horns a sheep wears, and
    `SheepHornsHook.applyToNode(rootNode, subTypeName[, four])` puts a breed's horns on any copy
    of the adult sheep model.

### Changed
- **Dorset Horn and EasyCare have their own look.** They had been sharing another breed's texture. The
  Dorset Horn is now white with a pink face, nose and ears and pale hooves. The EasyCare has a warm, short,
  patchy shedding coat with a pink nose. Both have the new look in all three coats.
- **Lambs look like their breed.** The Texel, Belclare, EasyCare and Dorset Horn lambs had been sharing
  another breed's texture. Each now has its own, coloured to match its adults.
- **Better faces.** Amber eyes instead of red ones on the Texel, Suffolk, Black Face, Jacob and Kerry Hill,
  and a warmer brown on the Cheviot. Pink inner ears on the Texel, Cheviot, Belclare and Dorset Horn, and
  dark ears on the Jacob. The Suffolk's black no longer looks blue, the Border Leicester's nose is a
  natural near-black, and the Texel's white face is a little warmer. All three coats get the same faces.
- **Truer breed markings.** The Black Face's forehead is black with a few small white flecks instead of
  patchy white and grey. The Blue Faced Leicester has a white fleece, a greyer blue face, paler ears and a
  dark nose. The Kerry Hill has white legs with black knees, hocks and feet, and a creamier fleece; its
  lambs get the same legs.
- **Shorn sheep look freshly shorn.** The shorn coat is whiter and less cream, with faint shearing ridges
  along the body.

### Fixed
- **Sheep and goats in a livestock trailer** showed a zoomed-in patch of the game's own texture, the
  game's 4 sheep breeds included. They now look as they do in the pen, with their breed's colours, coat,
  horns, long wool and ear tags.
- The Texel and Black Face had stray ear markings painted along the lower jaw.
- The Norfolk Horn had a white streak on its nose.
- Lambs:
  - The Suffolk lamb's fleece was yellow, its eyes showed part of a mouth, and grey placeholder
    squares showed inside its mouth.
  - The Border Leicester lamb had black ears and brown rings round its eyes.
  - The Kerry Hill lamb had white ears and flat mauve eyes.
  - The Suffolk lamb had a blue band at the top of its legs. The Suffolk, Norfolk Horn, Black Face and
    Steinschaf lambs now have a natural fur edge where the black legs meet the fleece, instead of a blur.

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
