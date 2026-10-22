-- =============================================================================
-- RamParts.lua  -  RLRM Sheep Breeds Pack
-- Ram parts (scrotum) on entire males, shown through RLRM's VisualAnimal.
--
-- The model: rams (the RAM_* subTypes, gender="male") share the ewe's adult visual,
-- sheepEwe.i3d. It carries `ramParts` (LOD0 + LOD1) on the same skeleton as every
-- coat, shipped HIDDEN - the same trick as the horns and coats. This script shows it
-- on males that aren't castrated. It is independent of the coat: a shorn ram shows
-- the shorn coat AND these.
--
-- The state: none of our own. Gender and castration are RLRM's own animal fields
-- (animal.gender, animal.isCastrated), saved and streamed by RLRM, so every machine
-- already knows them. The visual is re-checked:
--   * when RLRM builds the animal's visual  - wraps VisualAnimal.load
--   * right after a castration              - wraps AnimalCastrateEvent.sendEvent (the
--                                             player who did it) and .run (everyone else)
--   * every new day                         - catches anything else, e.g. the herdsman
--
-- Hooks go in at source time, like Coat.lua and Horns.lua: a husbandry that is ready on
-- the first frame builds its visuals before any mod listener runs. If RLRM somehow
-- isn't there yet, loadMap retries and sweeps the visuals that already exist.
--
-- For other mods:
--   SheepRamParts.isEntire(animal)            whether this RLRM animal shows them
--   SheepRamParts.applyToNode(rootNode, show) apply to any copy of the visual
-- Console:  sbRamParts   re-check every sheep now and report the counts
-- =============================================================================

SheepRamParts = {
    hooksInstalled = false,
}

local NODE_NAME = "ramParts"
local TILE_SOURCE = "sheepEweBody"
local TILE_PARAM = "atlasInvSizeAndOffsetUV"


--- Whether this RLRM animal is an uncastrated male.
function SheepRamParts.isEntire(animal)
    return animal ~= nil and animal.gender == "male" and not animal.isCastrated
end


-- Gather the ram nodes under a visual root, plus the fleece body to copy the breed tile from.
local function collectParts(node, parts)
    local name = getName(node)

    if name == NODE_NAME then
        table.insert(parts.nodes, node)
    elseif name == TILE_SOURCE and parts.tileSource == nil then
        parts.tileSource = node
    end

    for i = 0, getNumOfChildren(node) - 1 do
        collectParts(getChildAt(node, i), parts)
    end
end


function SheepRamParts.findParts(root)
    local parts = { nodes = {}, tileSource = nil }
    if root ~= nil and root ~= 0 then collectParts(root, parts) end
    return parts
end


--- Show or hide the ram parts under rootNode. Returns false when the model has none.
--- @param parts table|nil  a cached SheepRamParts.findParts(rootNode) result
function SheepRamParts.applyToNode(rootNode, show, parts)
    if rootNode == nil or rootNode == 0 then return false end

    parts = parts or SheepRamParts.findParts(rootNode)
    if #parts.nodes == 0 then return false end

    for _, node in ipairs(parts.nodes) do setVisibility(node, show) end

    local source = parts.tileSource
    if show and source ~= nil and getHasShaderParameter(source, TILE_PARAM) then
        local x, y, z, w = getShaderParameter(source, TILE_PARAM)

        for _, node in ipairs(parts.nodes) do
            if getHasShaderParameter(node, TILE_PARAM) then
                setShaderParameter(node, TILE_PARAM, x, y, z, w, false)
            end
        end
    end

    return true
end


--- Apply the animal's ram parts to its RLRM VisualAnimal (its engine node subtree).
function SheepRamParts.applyVisual(visualAnimal)
    if visualAnimal == nil or visualAnimal.nodes == nil then return end

    local root = visualAnimal.nodes.root
    if root == nil or root == 0 then return end

    if visualAnimal.sbRamParts == nil then visualAnimal.sbRamParts = SheepRamParts.findParts(root) end
    if #visualAnimal.sbRamParts.nodes == 0 then return end

    local animal = visualAnimal.animal
    local show = SheepRamParts.isEntire(animal)
    if animal ~= nil then animal.sbRamShown = show end

    SheepRamParts.applyToNode(root, show, visualAnimal.sbRamParts)
end


function SheepRamParts.refresh(animal)
    if animal ~= nil and animal.visualAnimal ~= nil then SheepRamParts.applyVisual(animal.visualAnimal) end
end


-- fn(animal) for every animal of every sheep pen with a cluster system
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
-- RLRM hooks
-- ---------------------------------------------------------------------------

function SheepRamParts:installHooks()
    if self.hooksInstalled then return true end

    local rlrm = FS25_RealisticLivestockRM
    if rlrm == nil or rlrm.VisualAnimal == nil then return false end

    local loadVisual = rlrm.VisualAnimal.load
    rlrm.VisualAnimal.load = function(visualAnimal, ...)
        local result = loadVisual(visualAnimal, ...)
        SheepRamParts.applyVisual(visualAnimal)
        return result
    end

    -- Castration: the player who did it mutates the animal, then calls sendEvent; every
    -- other machine (and the server, for a client's request) gets it through run().
    local castrate = rlrm.AnimalCastrateEvent
    if castrate ~= nil then
        local sendEvent = castrate.sendEvent
        castrate.sendEvent = function(object, animal, ...)
            local result = sendEvent(object, animal, ...)
            SheepRamParts.refresh(animal)
            return result
        end

        local run = castrate.run
        castrate.run = function(event, ...)
            local result = run(event, ...)
            local clusterSystem = event.object ~= nil and event.object.getClusterSystem ~= nil and event.object:getClusterSystem() or nil
            if clusterSystem ~= nil then
                for _, animal in ipairs(clusterSystem.animals) do
                    if animal.sbRamShown ~= SheepRamParts.isEntire(animal) then SheepRamParts.refresh(animal) end
                end
            end
            return result
        end
    end

    self.hooksInstalled = true
    return true
end


-- ---------------------------------------------------------------------------
-- Mod event listener
-- ---------------------------------------------------------------------------

function SheepRamParts:loadMap(_)
    if not self.hooksInstalled then
        if self:installHooks() then
            print("[SheepBreedsRLRM] RamParts: hooks installed late (loadMap) - RLRM loaded after this mod")
            forEachSheep(SheepRamParts.refresh)
        else
            print("[SheepBreedsRLRM] RamParts: FS25_RealisticLivestockRM not found - ram parts disabled")
            return
        end
    end

    g_messageCenter:subscribe(MessageType.DAY_CHANGED, self.onDayChanged, self)

    addConsoleCommand("sbRamParts", "Re-check the ram parts on every sheep now and report the counts", "consoleCommandRamParts", self)
    self.consoleCommandAdded = true
end


function SheepRamParts:deleteMap()
    g_messageCenter:unsubscribeAll(self)
    if self.consoleCommandAdded then
        removeConsoleCommand("sbRamParts")
        self.consoleCommandAdded = false
    end
end


--- Catch anything that changed without passing our hooks (e.g. the herdsman castrating).
function SheepRamParts:onDayChanged()
    forEachSheep(function(animal)
        if animal.sbRamShown ~= SheepRamParts.isEntire(animal) then SheepRamParts.refresh(animal) end
    end)
end


function SheepRamParts:consoleCommandRamParts()
    local shown, castrated, female, noModel, noVisual = 0, 0, 0, 0, 0

    forEachSheep(function(animal)
        local isGoat = animal.subType ~= nil and string.find(animal.subType, "GOAT", 1, true) ~= nil
        if isGoat then return end

        if animal.visualAnimal == nil then
            noVisual = noVisual + 1
            return
        end

        SheepRamParts.refresh(animal)
        if animal.gender ~= "male" then
            female = female + 1
        elseif animal.isCastrated then
            castrated = castrated + 1
        elseif animal.sbRamShown then
            shown = shown + 1
        else
            noModel = noModel + 1     -- a ram lamb: the lamb models have no ram parts
        end
    end)

    return string.format("RamParts: shown on %d rams; hidden on %d castrated males and %d ewes; "
        .. "%d ram lambs (no ram model), %d sheep without a visual", shown, castrated, female, noModel, noVisual)
end


if not SheepRamParts:installHooks() then
    print("[SheepBreedsRLRM] RamParts: RLRM not loaded yet at source time - retrying in loadMap")
end

addModEventListener(SheepRamParts)
