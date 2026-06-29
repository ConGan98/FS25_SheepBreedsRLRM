# FS25_SheepBreedsRLRM

A **texture-provider pack** for **Realistic Livestock - Ritter (FS25_RealisticLivestockRM)**.

Some maps add extra sheep breeds but ship them on **base-game meshes**, so in the pen a Texel
looks like a Steinschaf, a Suffolk like a Landrace, and so on. This pack gives those breeds their
own **dedicated, paintable mesh slots** so you can give each a correct texture.

> **Requires** FS25_RealisticLivestockRM **and** a map that defines these breeds (e.g. Witcombe
> Park Farm). On a map that doesn't define them, the pack does nothing (harmless no-op).

## Breeds targeted (v0.1.0.0)

These are the sheep breeds the Witcombe bridge adds with no correct textures. All three share
**one trio of slots** (16/17/18) and differ only by texture variation — slots are hard-capped at
32 and base sheep already uses 15, so this stays cheap:

| Breed | Subtypes (defined by map + RLRM bridge) | Shared slots | Variation |
|-------|------------------------------------------|--------------|-----------|
| Texel | `SHEEP_TEXEL` / `RAM_TEXEL` | 16 / 17 / 18 | 1 |
| Suffolk | `SHEEP_SUFFOLK` / `RAM_SUFFOLK` | 16 / 17 / 18 | 2 |
| Blue Faced Leicester | `SHEEP_BLUE_FACED_LEICESTER` / `RAM_BLUE_FACED_LEICESTER` | 16 / 17 / 18 | 3 |

Slot budget: base 1–15 + shared 16/17/18 = **18 of 32 used**, and adding more breeds costs **zero**
extra slots (just one more texture variation + a `textureIndexes` filter).

### Self-defined buyable breeds

The pack can also add its own brand-new breeds (full subtypes + fillTypes), not just re-texture map
ones. These reuse the same shared slots 16/17/18 via `textureIndexes`:

| Breed | Subtypes | Variation | Adult tile (slot 18) |
|-------|----------|-----------|----------------------|
| Black Face (Mountain) | `SHEEP_BLACKFACE` / `RAM_BLACKFACE` | 4 | (2,1) ✓ set |
| Jacob | `SHEEP_JACOB` / `RAM_JACOB` | 5 | (0,2) ⚠ placeholder |
| Cheviot | `SHEEP_CHEVIOT` / `RAM_CHEVIOT` | 6 | (1,2) ⚠ placeholder |
| Belclare | `SHEEP_BELCLARE` / `RAM_BELCLARE` | 7 | (2,2) ⚠ placeholder |
| Kerry Hill | `SHEEP_KERRY_HILL` / `RAM_KERRY_HILL` | 8 | (3,2) ⚠ placeholder |

All carry their own fillType (`fillTypes.xml`) + breed name (translations).

> **Adult tiles marked ⚠ are placeholders** — in `models/sheep/animals.xml` slot 18, set each
> variation's `tileUIndex`/`tileVIndex` to wherever you painted that breed on `sheepEwe_diffuse.dds`.
> The lamb/baby meshes aren't on the local atlas yet, so all extra breeds' young borrow a base tile.

## How it works

1. **`animals.xml` → `<configOverrides>`** swaps the whole SHEEP model config for our copy,
   `models/sheep/animals.xml`. That copy keeps every base index (1–15: Landrace, Steinschaf,
   Swiss Mountain, Black Welsh, Goat) intact **and** adds three shared slots 16/17/18, each holding
   one texture *variation* per breed.
2. **`animals.xml` → property overrides** repoint each map subtype's visuals to those slots and add
   a `<textureIndexes>` filter so the breed always shows its own variation — changing **only**
   `visualAnimalIndex` + `textureIndexes` (both confirmed overridable in RLRM's
   `RLMapBridge.applySubTypeOverrides`). Stats, prices, store thumbnails, weights and breed stay
   owned by the map + RLRM bridge.
3. Until you paint textures, the variations borrow base texture tiles, so everything **loads and
   renders now**; the wiring is already correct and waiting for art.

## Giving a breed its real texture (your part)

The sheep meshes share a small **2×2 diffuse atlas** baked into the base-game texture. To add new
colours:

1. Extract `sheepEwe_diffuse.png` / `sheepLamb_diffuse.png` from the game (`$dataS/...`), paint
   extra colour **rows** onto a bigger atlas (e.g. 2×4 or 2×6), and save locally, e.g.
   `models/sheep/sheepEwe_diffuse.dds`.
2. In `models/sheep/sheepEwe.i3d` (and `sheepLamb.i3d`, `sheepLambBaby.i3d`), repoint the body
   material's `<Texture fileId=...>` from the `$dataS` path to your local atlas.
3. In `models/sheep/animals.xml`, on slots 16/17/18 change each variation's
   `tileUIndex/tileVIndex/numTilesU/numTilesV` to point at your new atlas tiles.

No changes to `animals.xml` are needed — it already repoints the breeds and picks each variation.

## Targeting another map's breeds

If a different map adds, say, `SHEEP_CHEVIOT`:
1. Add one `<texture>` line (the new variation, e.g. variation 4) to **each** of slots 16/17/18 in
   `models/sheep/animals.xml` — no new slots.
2. Copy a property-override block in `animals.xml`, rename the `subType`, and set
   `<textureIndexes><value>4</value>`.
3. Add `breed_cheviot` to the translation files.

Only add a brand-new slot (19+) if a breed needs a **different mesh** (e.g. a horned ram), not just
a different colour.

## Load order

For the visual override to win, this pack must apply **after** the map + bridge. Packs apply
alphabetically by mod name; if a map re-asserts the base index, rename the mod with a
trailing-priority prefix such as `FS25_ZZ_SheepBreedsRLRM`.

## File layout

```
FS25_SheepBreedsRLRM/
├── modDesc.xml            mod descriptor (loads Script/main.lua)
├── rlrm_pack.xml          registers animals + translations (no new fillTypes)
├── animals.xml            config override + property overrides (repoint visuals)  <-- edit
├── icon.dds
├── Script/                main.lua + Horns.lua (per-breed horn visibility)
├── translations/          breed display names
├── images/                (empty) optional custom store_*.dds
└── models/
    ├── earTags.i3d, monitor.i3d, ...   shared RLRM accessories
    └── sheep/
        ├── animals.xml    SHEEP model config: base 1-15 + dedicated 16-24  <-- edit textures
        ├── sheepEwe.i3d / sheepLamb.i3d / sheepLambBaby.i3d   sheep meshes  <-- repoint texture
        └── goat.i3d / goatKid.i3d / goatBaby.i3d              goat meshes (must stay)
```

## Install / test

Linked into `F:\Fs25Mods\FS25_SheepBreedsRLRM` (junction → this desktop folder) for folder-mod
testing with developer mode. To ship, zip the folder contents (modDesc.xml at the zip root) as
`FS25_SheepBreedsRLRM.zip`.
