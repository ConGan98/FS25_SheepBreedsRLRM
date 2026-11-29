-- =============================================================================
-- GoatModels.lua  -  RLRM Sheep Breeds Pack
-- The goat breeds' model versions, per animal, through RLRM's VisualAnimal.
--
-- The models (blender/goat_variants.py): the adult goat breed models, models/sheep/goatBreed.i3d and its
-- lop-eared twin goatBreedLop.i3d, carry extra shapes on the stock skeleton, shipped HIDDEN like the
-- sheep's coats and horns:
--   gbBodyBuck                          the body without the udder - bucks, instead of goat_body
--   gbBeardBuck                         a longer, fuller beard     - bucks, instead of beard
--   gbCrown*                            horn styles - one per subType instead of goat_horns, or none (polled)
--   gbShaggy, gbMohair, gbMohairLong    long coats of hair cards
--   ramParts                            shown on entire males by Script/RamParts.lua, as on the rams
-- What each subType shows is Script/GoatModelsData.lua (generated from blender/goat_data.py). The lop ears
-- need nothing here: those breeds use their own model files (visual slots 22-24), whose ear tags sit on the
-- head joint (Script/SheepEarTagLayout.lua has their fit).
--
-- The state: none of our own. The sex is RLRM's animal.gender; the Angora's mohair follows the coat stage
-- of Script/Coat.lua (SheepCoat.getStage: shorn / fleece / woolly from the day it was last shorn), so
-- shearing (SheepCoat.setShorn / setStage, sbCoatShearAll), regrowth, saving and multiplayer all come
-- from there.
--
-- Applied when RLRM builds the animal's visual (wraps VisualAnimal.load) and whenever Script/Coat.lua
-- re-dresses an animal (wraps SheepCoat.applyVisual: shearing, the wool growing back). The hooks go in at
-- source time (RLRM loads before this mod); if RLRM isn't there yet, loadMap retries and sweeps the
-- visuals that already exist. The game puts the breed's texture tile on every shape under an animal's
-- root itself (AnimalClusterHusbandry: atlasInvSizeAndOffsetUV, recursively), versions included.
--
-- For other mods:
--   SheepGoatModels.applyVisual(visualAnimal)  re-apply the versions to an RLRM VisualAnimal
--   SheepGoatModels.isShearable(subTypeName)   whether the subType's coat follows SheepCoat's shearing
--   SheepGoatModels.coatNodeFor(animal, stage) the long-coat node a goat shows at a coat stage, or nil
-- =============================================================================

SheepGoatModels = {
    hooksInstalled = false,
}

local TAG = "[SheepBreedsRLRM] GoatModels:"
local data = SheepGoatModelsData
local STAGES = { "shorn", "fleece", "woolly" }

-- every node name this script switches, and the coat nodes on their own
local WANTED, COAT_NODES = {}, {}
for _, name in ipairs({ "goat_body", "gbBodyBuck", "beard", "gbBeardBuck" }) do WANTED[name] = true end
for _, name in ipairs(data.hornNodes) do WANTED[name] = true end
for _, coat in pairs(data.coats) do
    for _, stage in ipairs(STAGES) do
        local name = coat[stage]
        if name and not WANTED[name] then
            WANTED[name] = true
            table.insert(COAT_NODES, name)
        end
    end
end


--- Whether this subType's long coat follows the animal's shearing (the Angora's mohair).
function SheepGoatModels.isShearable(subTypeName)
    local cfg = subTypeName ~= nil and data.subTypes[subTypeName] or nil
    local coat = cfg ~= nil and cfg.coat ~= nil and data.coats[cfg.coat] or nil
    return coat ~= nil and coat.shear == true
end


local function subTypeOf(animal)
    if animal.subType ~= nil then return animal.subType end
    local animalSystem = g_currentMission ~= nil and g_currentMission.animalSystem or nil
    local subType = animalSystem ~= nil and animalSystem.subTypes ~= nil and animalSystem.subTypes[animal.subTypeIndex] or nil
    return subType ~= nil and subType.name or nil
end


--- The long-coat node a goat shows at a coat stage (shorn / fleece / woolly), or nil: no long coat, the
--- Angora just shorn, or not one of the pack's goats. Script/Marker.lua lays the spray mark on that coat.
function SheepGoatModels.coatNodeFor(animal, stage)
    if animal == nil then return nil end
    local cfg = data.subTypes[subTypeOf(animal) or ""]
    local coat = cfg ~= nil and cfg.coat ~= nil and data.coats[cfg.coat] or nil
    if coat == nil then return nil end
    if not coat.shear then stage = "fleece" end
    return coat[stage or "fleece"] or nil
end


-- The wanted nodes under a visual root, by name (the first of each, depth first).
local function collect(node, found)
    local name = getName(node)
    if WANTED[name] and found[name] == nil then found[name] = node end
    for i = 0, getNumOfChildren(node) - 1 do
        collect(getChildAt(node, i), found)
    end
end


-- Show `version` instead of `stock` when `useVersion` (a model without the version keeps the stock one).
local function swap(stock, version, useVersion)
    if version == nil then return end
    setVisibility(version, useVersion)
    if stock ~= nil then setVisibility(stock, not useVersion) end
end


--- Apply the animal's versions to its RLRM VisualAnimal (its engine node subtree). Only the pack's goat
--- subTypes; the kid and baby models have no versions to switch.
function SheepGoatModels.applyVisual(visualAnimal)
    if visualAnimal == nil or visualAnimal.nodes == nil or visualAnimal.animal == nil then return end

    local root = visualAnimal.nodes.root
    if root == nil or root == 0 then return end

    local animal = visualAnimal.animal
    local cfg = data.subTypes[subTypeOf(animal) or ""]
    if cfg == nil then return end

    local cache = visualAnimal.sbGoatModels
    if cache == nil or cache.root ~= root then
        cache = { root = root, nodes = {} }
        collect(root, cache.nodes)
        visualAnimal.sbGoatModels = cache
    end
    local nodes = cache.nodes

    -- bucks: no udder, the longer beard
    local male = animal.gender == "male"
    swap(nodes.goat_body, nodes.gbBodyBuck, male)
    swap(nodes.beard, nodes.gbBeardBuck, male)

    -- horns: the subType's style, or none
    if nodes.goat_horns ~= nil then
        for _, name in ipairs(data.hornNodes) do
            local node = nodes[name]
            if node ~= nil then setVisibility(node, name == cfg.horns) end
        end
    end

    -- the long coat: its node at the animal's coat stage (Script/Coat.lua), or its fleece
    local coat = cfg.coat ~= nil and data.coats[cfg.coat] or nil
    local stage = "fleece"
    if coat ~= nil and coat.shear and SheepCoat ~= nil then
        stage = SheepCoat.getStage(animal)
        animal.sbCoatStage = stage          -- SheepCoat's regrowth check compares against it
    end
    local show = coat ~= nil and coat[stage] or nil
    for _, name in ipairs(COAT_NODES) do
        local node = nodes[name]
        if node ~= nil then setVisibility(node, name == show) end
    end

    -- the spray mark moves onto the coat shown (Script/Marker.lua; shearing, the mohair growing back)
    if SheepMarker ~= nil and SheepMarker.attach ~= nil then SheepMarker.attach(visualAnimal) end
end


local warned = false
local function apply(visualAnimal)
    local ok, err = pcall(SheepGoatModels.applyVisual, visualAnimal)
    if not ok and not warned then
        warned = true
        print(string.format("%s %s", TAG, tostring(err)))
    end
end


-- fn(animal) for every animal of every sheep pen (the pack's goats are SHEEP) with a cluster system
local function forEachSheep(fn)
    local husbandrySystem = g_currentMission ~= nil and g_currentMission.husbandrySystem or nil
    if husbandrySystem == nil then return end

    for _, placeable in ipairs(husbandrySystem.placeables) do
        local clusterSystem = placeable.getClusterSystem ~= nil and placeable:getClusterSystem() or nil
        local isSheepPen = placeable.getAnimalTypeIndex ~= nil and placeable:getAnimalTypeIndex() == AnimalType.SHEEP

        if clusterSystem ~= nil and isSheepPen then
            for _, animal in ipairs(clusterSystem.animals) do fn(animal) end
        end
    end
end


-- ---------------------------------------------------------------------------
-- Hooks
-- ---------------------------------------------------------------------------

function SheepGoatModels:installHooks()
    if self.hooksInstalled then return true end

    local rlrm = FS25_RealisticLivestockRM
    if rlrm == nil or rlrm.VisualAnimal == nil or rlrm.VisualAnimal.load == nil then return false end

    local loadVisual = rlrm.VisualAnimal.load
    rlrm.VisualAnimal.load = function(visualAnimal, ...)
        local result = loadVisual(visualAnimal, ...)
        apply(visualAnimal)
        return result
    end

    -- shearing and regrowth re-dress the animal through SheepCoat.applyVisual
    if SheepCoat ~= nil and SheepCoat.applyVisual ~= nil then
        local applyCoat = SheepCoat.applyVisual
        SheepCoat.applyVisual = function(visualAnimal, ...)
            local result = applyCoat(visualAnimal, ...)
            apply(visualAnimal)
            return result
        end
    end

    self.hooksInstalled = true
    return true
end


function SheepGoatModels:loadMap(_)
    if self.hooksInstalled then return end

    if self:installHooks() then
        print(TAG .. " hooks installed late (loadMap) - RLRM loaded after this mod")
        forEachSheep(function(animal)
            if animal.visualAnimal ~= nil then apply(animal.visualAnimal) end
        end)
    else
        print(TAG .. " FS25_RealisticLivestockRM not found - goat model versions disabled")
    end
end


if not SheepGoatModels:installHooks() then
    print(TAG .. " RLRM not loaded yet at source time - retrying in loadMap")
end

addModEventListener(SheepGoatModels)
