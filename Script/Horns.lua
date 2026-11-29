-- =============================================================================
-- Horns.lua  -  RLRM Sheep Breeds Pack
-- Per-animal horns: each horned breed has its own horns, worn by ewes and rams
-- alike, and a Jacob has two or four.
--
-- The model: sheepEwe.i3d carries a "crown" per breed (a pair of horns, or two
-- pairs on a four-horned Jacob; blender/sheep_horns.py), all on the head joint
-- and all shipped HIDDEN (visibility="false"):
--     sbCrownBlackface   sbCrownDorset   sbCrownNorfolk
--     sbCrownJacob2      sbCrownJacob4
-- Every adult sheep shares that model, so by default no sheep shows horns. This
-- script reads which subTypes are flagged horns="true" in animals.xml and shows
-- the crown for the animal's breed (CROWNS), on ewes and rams alike; every other
-- crown stays hidden. The stock horn (goat_horns.001) is no longer shown.
--
-- Design notes:
--   * It only ever touches the sbCrown nodes (this pack's own), so goats keep their
--     own horns and polled sheep stay polled.
--   * A Jacob has four horns or two: picked per animal from its birthday and genetics
--     (both fixed for life, saved and synced by RLRM), so every machine and every
--     session shows the same horns; about JACOB_FOUR_SHARE of them have four.
--   * Each horned breed has its own horn colour: models/sheep/sheepHorns_diffuse is a
--     4 x 4 atlas on the body atlas' tiles, and the crown takes the body's breed tile.
--   * The node names never contain "horn" (older scripts look for that substring).
--   * Hooks FS25_RealisticLivestockRM.VisualAnimal.load, the same per-animal entry
--     point RLRM uses to place the per-animal ear tags / monitor.
--   * The hook goes in at SOURCE time (RLRM loads before this mod). Waiting for our
--     first update() was too late on a savegame load: the husbandries update before
--     mod listeners every frame, so a pen that was already ready built its visuals
--     unhooked and stayed polled until the animal moved pen. As a safety net, the
--     first update() also applies horns to every visual that already exists.
--
-- For other mods (e.g. a copy of the visual dressed by Animal Systems Realism):
--   SheepHornsHook.applyToNode(rootNode, subTypeName[, four])
--       shows the breed's crown on any copy of the adult sheep visual
--       (subTypeName e.g. "SHEEP_JACOB"; four = true for a four-horned Jacob)
--   SheepHornsHook.getCrown(animal)   the crown node name an RLRM Animal shows, or nil
-- =============================================================================

local modDirectory = g_currentModDirectory

SheepHornsHook = {
    installed = false,
    horned = nil,   -- set: horned["SHEEP_JACOB"] = true, ...
    JACOB_FOUR_SHARE = 0.6,
}

local CROWN_PREFIX = "sbCrown"
-- breed (the subType without its SHEEP_ / RAM_ prefix) -> crown, the same for ewes and rams;
-- a table = one picked per animal (four or two horns)
local CROWNS = {
    BLACKFACE = "sbCrownBlackface",
    DORSET = "sbCrownDorset",
    NORFOLK = "sbCrownNorfolk",
    JACOB = { four = "sbCrownJacob4", two = "sbCrownJacob2" },
}

local TILE_SOURCE = "sheepEweBody"
local TILE_PARAM = "atlasInvSizeAndOffsetUV"

local function breedOf(subTypeName)
    if type(subTypeName) ~= "string" then return nil end
    local name = subTypeName:upper()
    return string.match(name, "^SHEEP_(.+)$") or string.match(name, "^RAM_(.+)$")
end

-- Every sbCrown node under `node` (name -> node), and the fleece body (the breed tile's source).
local function collect(node, crowns, found)
    if node == nil or node == 0 then return end

    local name = getName(node)
    if name ~= nil then
        if string.sub(name, 1, #CROWN_PREFIX) == CROWN_PREFIX then
            crowns[name] = node
        elseif name == TILE_SOURCE and found.tileSource == nil then
            found.tileSource = node
        end
    end

    for i = 0, getNumOfChildren(node) - 1 do
        collect(getChildAt(node, i), crowns, found)
    end
end

-- The horn texture (sheepHorns_diffuse) is a 4 x 4 atlas lined up with the body atlas:
-- each horned breed's horn colour sits on that breed's body tile. Copying the tile from
-- the fleece body keeps the crown on the right colour whatever order things happen in.
local function copyBreedTile(source, crown)
    if source == nil or not getHasShaderParameter(crown, TILE_PARAM) or not getHasShaderParameter(source, TILE_PARAM) then
        return
    end

    local x, y, z, w = getShaderParameter(source, TILE_PARAM)
    setShaderParameter(crown, TILE_PARAM, x, y, z, w, false)
end

-- A number in [0, 1) that is the same for the animal on every machine and in every session.
local function animalSeed(animal)
    local parts = {}
    local b = animal.birthday
    if type(b) == "table" then
        table.insert(parts, tostring(b.day))
        table.insert(parts, tostring(b.month))
        table.insert(parts, tostring(b.year))
    end
    local g = animal.genetics
    if type(g) == "table" then
        for _, key in ipairs({ "health", "fertility", "metabolism", "quality", "productivity" }) do
            if type(g[key]) == "number" then table.insert(parts, string.format("%.2f", g[key])) end
        end
    end
    if #parts == 0 then table.insert(parts, tostring(animal.uniqueId)) end

    local text = table.concat(parts, "|")
    local h = 5381
    for i = 1, #text do
        h = (h * 33 + string.byte(text, i)) % 2147483647
    end
    -- scramble the low bits so neighbouring birthdays don't pick in step
    h = (h * 48271) % 2147483647
    return h / 2147483647
end

-- The crown node name for a breed (four: a four-horned Jacob), or nil.
local function crownFor(subTypeName, four)
    local crown = CROWNS[breedOf(subTypeName) or ""]
    if type(crown) == "table" then crown = four and crown.four or crown.two end
    return crown
end

function SheepHornsHook.getCrown(animal)
    if animal == nil then return nil end

    local animalSystem = g_currentMission ~= nil and g_currentMission.animalSystem or nil
    local subType = animalSystem ~= nil and animalSystem.subTypes ~= nil and animalSystem.subTypes[animal.subTypeIndex] or nil
    if subType == nil or SheepHornsHook.horned == nil or not SheepHornsHook.horned[(subType.name or ""):upper()] then
        return nil
    end

    local four = animalSeed(animal) < SheepHornsHook.JACOB_FOUR_SHARE
    return crownFor(subType.name, four)
end

-- Show `crownName` (nil = none) among the crowns under rootNode and hide the rest.
local function showCrown(rootNode, crownName)
    if rootNode == nil or rootNode == 0 then return end

    local crowns, found = {}, {}
    collect(rootNode, crowns, found)

    for name, node in pairs(crowns) do
        local show = name == crownName
        setVisibility(node, show)
        if show then copyBreedTile(found.tileSource, node) end
    end
end

function SheepHornsHook.applyToNode(rootNode, subTypeName, four)
    showCrown(rootNode, crownFor(subTypeName, four))
end

-- Build the horned-subType set from animals.xml (any subType with a visual horns="true").
function SheepHornsHook:loadConfig()
    if self.horned ~= nil then return end
    self.horned = {}

    local path = modDirectory .. "animals.xml"
    local xmlFile = XMLFile.loadIfExists("sheepHornsCfg", path)
    if xmlFile == nil then
        print("[SheepBreedsRLRM] Horns: could not load " .. tostring(path))
        return
    end

    xmlFile:iterate("animals.animal", function(_, animalKey)
        xmlFile:iterate(animalKey .. ".subType", function(_, subKey)
            local name = xmlFile:getString(subKey .. "#subType")
            if name == nil then return end

            local isHorned = false
            xmlFile:iterate(subKey .. ".visuals.visual", function(_, visKey)
                if xmlFile:getBool(visKey .. "#horns", false) then isHorned = true end
            end)

            if isHorned then self.horned[name:upper()] = true end
        end)
    end)

    xmlFile:delete()
end

-- Show the right crown (or none) on one animal's visual.
function SheepHornsHook:applyHorns(visualAnimal)
    if visualAnimal == nil or visualAnimal.animal == nil then return end

    local root = visualAnimal.nodes ~= nil and visualAnimal.nodes.root or nil
    if root == nil or root == 0 then return end

    showCrown(root, SheepHornsHook.getCrown(visualAnimal.animal))
end

-- Wrap VisualAnimal.load once the RLRM class is available.
function SheepHornsHook:tryInstall()
    if self.installed then return end

    local mod = FS25_RealisticLivestockRM
    if mod == nil or mod.VisualAnimal == nil or mod.VisualAnimal.load == nil then return end

    self:loadConfig()

    local original = mod.VisualAnimal.load
    mod.VisualAnimal.load = function(instance, ...)
        local result = original(instance, ...)
        SheepHornsHook:applyHorns(instance)
        return result
    end

    self.installed = true
    print("[SheepBreedsRLRM] Horns: hook installed; horned subTypes loaded.")
end

-- Apply horns to every visual RLRM has already built (e.g. before the hook existed).
function SheepHornsHook:applyToExisting()
    local husbandrySystem = g_currentMission ~= nil and g_currentMission.husbandrySystem or nil
    if husbandrySystem == nil then return end

    for _, placeable in ipairs(husbandrySystem.placeables) do
        local clusterSystem = placeable.getClusterSystem ~= nil and placeable:getClusterSystem() or nil

        if clusterSystem ~= nil and clusterSystem.animals ~= nil then
            for _, animal in ipairs(clusterSystem.animals) do
                if animal.visualAnimal ~= nil then self:applyHorns(animal.visualAnimal) end
            end
        end
    end
end

function SheepHornsHook:update(dt)
    self:tryInstall()

    if self.installed and not self.sweptExisting then
        self.sweptExisting = true
        self:applyToExisting()
    end
end

SheepHornsHook:tryInstall()
addModEventListener(SheepHornsHook)
