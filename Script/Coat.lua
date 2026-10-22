-- =============================================================================
-- Coat.lua  -  RLRM Sheep Breeds Pack
-- Per-sheep coat that grows back after shearing, shown through RLRM's VisualAnimal.
--
-- The model: sheepEwe.i3d carries three coats on ONE skeleton, so every coat plays
-- every animation - the fleece (sheepEweBody in LOD0/1/2 + the alpha fringe in
-- LOD0), a shorn coat (sheepEweSheared + alphaSheared) and a heavy fleece
-- (sheepEweWoolly + alphaWoolly), the extra two shipped HIDDEN, the same trick as
-- the horns. This script decides per animal which coat is visible.
--
-- The state: one number on RLRM's Animal, sbShornDay = the environment's monotonic
-- day the sheep was last shorn (nil = never shorn). The coat follows from how long
-- ago that was:
--     shorn         for SHORN_MONTHS game months after shearing
--     fleece        until WOOLLY_MONTHS after shearing
--     heavy fleece  from then until it is shorn again
-- A sheep that was never shorn keeps the standard fleece. Every machine works the
-- coat out from the same synced day, so only shearing needs a network event:
--   * saved with the animal    - wraps RLRM Animal.saveToXMLFile / Animal.loadFromXMLFile
--   * streamed with the animal - wraps Animal.writeStream / Animal.readStream, so a
--                                joining player gets every coat with the herd
--   * changed by SheepCoat.setShorn / setStage -> SheepCoatEvent in multiplayer
--
-- The visual: wraps RLRM's VisualAnimal.load, the per-animal entry point RLRM uses
-- for monitors and ear tags, finds the coat nodes BY NAME under the animal's own
-- root node and toggles their visibility. A model without the extra coats (lambs,
-- goats) is never touched, and one without a heavy fleece shows the fleece instead.
-- The extra coats also get the animal's breed tile copied from the fleece body, in
-- case the engine only tiles the shapes it knows about.
--
-- Hooks go in at source time, because the stream wrappers must exist on server and
-- client before the first animal is synced - RLRM (FS25_RealisticLivestockRM) sorts
-- before this mod. If it somehow isn't there yet, loadMap retries and logs it.
--
-- For other mods (e.g. Animal Systems' shears and shearing box):
--   SheepCoat.setShorn(animal, true|false)  animal = an RLRM Animal; syncs in MP
--                                           (false = back to the never-shorn fleece)
--   SheepCoat.setStage(animal, stage)       "shorn" | "fleece" | "woolly"; syncs in MP
--   SheepCoat.getStage(animal), SheepCoat.isShorn(animal)
--   SheepCoat.applyToNode(rootNode, stage)  apply a coat to any copy of the visual
--                                           (stage may also be true/false = shorn/fleece)
-- Console (server/host):
--   sbCoatShearAll [true|false]           shear every sheep, or reset to the fleece
--   sbCoatSetAll <shorn|fleece|woolly>    put every sheep at the start of a stage
-- =============================================================================

SheepCoat = {
    SHORN_MONTHS = 2,           -- game months a sheep looks shorn after shearing
    WOOLLY_MONTHS = 8,          -- game months after shearing it turns into a heavy fleece
    hooksInstalled = false,
    tracked = setmetatable({}, { __mode = "k" }),  -- animals with a shorn day, for regrowth
}

SheepCoat.STAGE_SHORN = "shorn"
SheepCoat.STAGE_FLEECE = "fleece"
SheepCoat.STAGE_WOOLLY = "woolly"

local XML_ATTR = "#sbShornDay"
local TILE_PARAM = "atlasInvSizeAndOffsetUV"
-- node name -> the coat it belongs to
local COAT_NODES = {
    sheepEweBody = "fleece", alpha = "fleece",
    sheepEweSheared = "shorn", alphaSheared = "shorn",
    sheepEweWoolly = "woolly", alphaWoolly = "woolly",
}


local function today()
    local env = g_currentMission ~= nil and g_currentMission.environment or nil
    return env ~= nil and env.currentMonotonicDay or nil
end


local function monthsToDays(months)
    local env = g_currentMission ~= nil and g_currentMission.environment or nil
    local daysPerPeriod = env ~= nil and env.daysPerPeriod or 1
    return months * math.max(daysPerPeriod, 1)
end


--- Which coat this RLRM animal has today: "shorn", "fleece" or "woolly".
function SheepCoat.getStage(animal)
    if animal == nil or animal.sbShornDay == nil then return SheepCoat.STAGE_FLEECE end

    local day = today()
    if day == nil then return SheepCoat.STAGE_FLEECE end

    local grown = day - animal.sbShornDay
    if grown < monthsToDays(SheepCoat.SHORN_MONTHS) then return SheepCoat.STAGE_SHORN end
    if grown < monthsToDays(SheepCoat.WOOLLY_MONTHS) then return SheepCoat.STAGE_FLEECE end
    return SheepCoat.STAGE_WOOLLY
end


--- Whether this RLRM animal currently looks shorn.
function SheepCoat.isShorn(animal)
    return SheepCoat.getStage(animal) == SheepCoat.STAGE_SHORN
end


-- Gather the coat nodes under a visual root, depth-first so LOD0 comes first.
local function collectCoat(node, coat)
    local name = getName(node)
    local stage = COAT_NODES[name]

    if stage ~= nil then
        table.insert(coat[stage], node)
        if name == "sheepEweBody" and coat.tileSource == nil then coat.tileSource = node end
    end

    for i = 0, getNumOfChildren(node) - 1 do
        collectCoat(getChildAt(node, i), coat)
    end
end


function SheepCoat.findCoat(root)
    local coat = { fleece = {}, shorn = {}, woolly = {}, tileSource = nil }
    if root ~= nil and root ~= 0 then collectCoat(root, coat) end
    return coat
end


local function hasExtraCoat(coat)
    return #coat.shorn > 0 or #coat.woolly > 0
end


--- Show one coat under rootNode. Returns false when the model has no extra coats.
--- @param stage string|boolean  "shorn" | "fleece" | "woolly" (true/false = shorn/fleece)
--- @param coat table|nil        a cached SheepCoat.findCoat(rootNode) result
function SheepCoat.applyToNode(rootNode, stage, coat)
    if rootNode == nil or rootNode == 0 then return false end

    if stage == true then
        stage = SheepCoat.STAGE_SHORN
    elseif stage ~= SheepCoat.STAGE_SHORN and stage ~= SheepCoat.STAGE_WOOLLY then
        stage = SheepCoat.STAGE_FLEECE
    end

    coat = coat or SheepCoat.findCoat(rootNode)
    if not hasExtraCoat(coat) then return false end
    if #coat[stage] == 0 then stage = SheepCoat.STAGE_FLEECE end  -- older model without this coat

    for _, name in ipairs({ SheepCoat.STAGE_FLEECE, SheepCoat.STAGE_SHORN, SheepCoat.STAGE_WOOLLY }) do
        for _, node in ipairs(coat[name]) do setVisibility(node, name == stage) end
    end

    local source = coat.tileSource
    if stage ~= SheepCoat.STAGE_FLEECE and source ~= nil and getHasShaderParameter(source, TILE_PARAM) then
        local x, y, z, w = getShaderParameter(source, TILE_PARAM)

        for _, node in ipairs(coat[stage]) do
            if getHasShaderParameter(node, TILE_PARAM) then
                setShaderParameter(node, TILE_PARAM, x, y, z, w, false)
            end
        end
    end

    return true
end


--- Apply the animal's coat to its RLRM VisualAnimal (its engine node subtree).
function SheepCoat.applyVisual(visualAnimal)
    if visualAnimal == nil or visualAnimal.nodes == nil then return end

    local root = visualAnimal.nodes.root
    if root == nil or root == 0 then return end

    if visualAnimal.sbCoat == nil then visualAnimal.sbCoat = SheepCoat.findCoat(root) end
    if not hasExtraCoat(visualAnimal.sbCoat) then return end

    local animal = visualAnimal.animal
    local stage = SheepCoat.getStage(animal)
    if animal ~= nil then animal.sbCoatStage = stage end

    SheepCoat.applyToNode(root, stage, visualAnimal.sbCoat)
end


function SheepCoat.refresh(animal)
    if animal ~= nil and animal.visualAnimal ~= nil then SheepCoat.applyVisual(animal.visualAnimal) end
end


--- Set the shorn day without telling anyone (used by the event and the hooks).
function SheepCoat.setShornDay(animal, day)
    animal.sbShornDay = day
    SheepCoat.tracked[animal] = day ~= nil or nil
    SheepCoat.refresh(animal)
end


local function setDay(animal, day, noEventSend)
    SheepCoat.setShornDay(animal, day)

    if not noEventSend then SheepCoatEvent.sendEvent(animal, day) end

    return true
end


--- Shear (true) one sheep now, or put it back on the never-shorn fleece (false), everywhere.
--- @param animal table  an RLRM Animal (e.g. from a husbandry's cluster system)
--- @return boolean      false when there is no game day to stamp it with yet
function SheepCoat.setShorn(animal, shorn, noEventSend)
    if animal == nil then return false end
    if not shorn then return setDay(animal, nil, noEventSend) end

    return SheepCoat.setStage(animal, SheepCoat.STAGE_SHORN, noEventSend)
end


--- Put one sheep at the start of a coat stage, everywhere. It grows on from there
--- (a "fleece" sheep turns into a heavy fleece WOOLLY_MONTHS - SHORN_MONTHS later).
--- @param stage string  "shorn" | "fleece" | "woolly"
--- @return boolean      false for an unknown stage or when there is no game day yet
function SheepCoat.setStage(animal, stage, noEventSend)
    local months = ({ shorn = 0, fleece = SheepCoat.SHORN_MONTHS, woolly = SheepCoat.WOOLLY_MONTHS })[stage]
    local day = today()
    if animal == nil or months == nil or day == nil then return false end

    return setDay(animal, day - monthsToDays(months), noEventSend)
end


-- ---------------------------------------------------------------------------
-- RLRM hooks
-- ---------------------------------------------------------------------------

function SheepCoat:installHooks()
    if self.hooksInstalled then return true end

    local rlrm = FS25_RealisticLivestockRM
    if rlrm == nil or rlrm.Animal == nil or rlrm.VisualAnimal == nil or rlrm.RLAnimalUtil == nil then
        return false
    end

    local Animal = rlrm.Animal

    local saveToXMLFile = Animal.saveToXMLFile
    Animal.saveToXMLFile = function(animal, xmlFile, key, ...)
        local result = saveToXMLFile(animal, xmlFile, key, ...)
        if animal.sbShornDay ~= nil then xmlFile:setInt(key .. XML_ATTR, animal.sbShornDay) end
        return result
    end

    -- static: RLRM calls Animal.loadFromXMLFile(xmlFile, key, clusterSystem[, isLegacy])
    local loadFromXMLFile = Animal.loadFromXMLFile
    Animal.loadFromXMLFile = function(xmlFile, key, ...)
        local animal = loadFromXMLFile(xmlFile, key, ...)
        if animal ~= nil then
            local day = xmlFile:getInt(key .. XML_ATTR)
            if day ~= nil then
                animal.sbShornDay = day
                SheepCoat.tracked[animal] = true
            end
        end
        return animal
    end

    -- Every animal, every type, both directions: the field is always written and
    -- always read, so the stream can never get out of step.
    local writeStream = Animal.writeStream
    Animal.writeStream = function(animal, streamId, connection, ...)
        local result = writeStream(animal, streamId, connection, ...)
        if streamWriteBool(streamId, animal.sbShornDay ~= nil) then
            streamWriteInt32(streamId, animal.sbShornDay)
        end
        return result
    end

    local readStream = Animal.readStream
    Animal.readStream = function(animal, streamId, connection, ...)
        local result = readStream(animal, streamId, connection, ...)
        local day = nil
        if streamReadBool(streamId) then day = streamReadInt32(streamId) end
        if day ~= animal.sbShornDay then SheepCoat.setShornDay(animal, day) end
        return result
    end

    local loadVisual = rlrm.VisualAnimal.load
    rlrm.VisualAnimal.load = function(visualAnimal, ...)
        local result = loadVisual(visualAnimal, ...)
        SheepCoat.applyVisual(visualAnimal)
        return result
    end

    self.hooksInstalled = true
    return true
end


-- ---------------------------------------------------------------------------
-- Mod event listener
-- ---------------------------------------------------------------------------

function SheepCoat:loadMap(_)
    if not self.hooksInstalled then
        if self:installHooks() then
            print("[SheepBreedsRLRM] Coat: hooks installed late (loadMap) - RLRM loaded after this mod")
        else
            print("[SheepBreedsRLRM] Coat: FS25_RealisticLivestockRM not found - coats disabled")
            return
        end
    end

    g_messageCenter:subscribe(MessageType.DAY_CHANGED, self.onDayChanged, self)

    if g_server ~= nil then
        addConsoleCommand("sbCoatShearAll", "Shear (true, default) every sheep, or reset it to the fleece (false)", "consoleCommandShearAll", self)
        addConsoleCommand("sbCoatSetAll", "Put every sheep at the start of a coat stage: shorn | fleece | woolly", "consoleCommandSetAll", self)
        self.consoleCommandsAdded = true
    end
end


function SheepCoat:deleteMap()
    g_messageCenter:unsubscribeAll(self)
    if self.consoleCommandsAdded then
        removeConsoleCommand("sbCoatShearAll")
        removeConsoleCommand("sbCoatSetAll")
        self.consoleCommandsAdded = false
    end
    self.tracked = setmetatable({}, { __mode = "k" })
end


--- Wool grows: re-dress every sheep whose stage moved on today. Runs on every
--- machine; each one reaches the same answer from the same synced days.
function SheepCoat:onDayChanged()
    for animal in pairs(self.tracked) do
        if SheepCoat.getStage(animal) ~= animal.sbCoatStage then SheepCoat.refresh(animal) end
    end
end


-- fn(animal) -> true when it changed that sheep; returns the count
local function forEachSheep(fn)
    local husbandrySystem = g_currentMission ~= nil and g_currentMission.husbandrySystem or nil
    if husbandrySystem == nil then return nil end

    local count = 0
    for _, placeable in ipairs(husbandrySystem.placeables) do
        local clusterSystem = placeable.getClusterSystem ~= nil and placeable:getClusterSystem() or nil
        local isSheepPen = placeable.getAnimalTypeIndex ~= nil and placeable:getAnimalTypeIndex() == AnimalType.SHEEP

        if clusterSystem ~= nil and isSheepPen then
            for _, animal in ipairs(clusterSystem.animals) do
                local isGoat = animal.subType ~= nil and string.find(animal.subType, "GOAT", 1, true) ~= nil
                if not isGoat and fn(animal) then count = count + 1 end
            end
        end
    end

    return count
end


function SheepCoat:consoleCommandShearAll(state)
    local shorn = state == nil or state == "" or string.lower(state) == "true"
    local count = forEachSheep(function(animal) return SheepCoat.setShorn(animal, shorn) end)
    if count == nil then return "Coat: no husbandry system" end

    return string.format("Coat: %s %d sheep", shorn and "sheared" or "reset to fleece", count)
end


function SheepCoat:consoleCommandSetAll(stage)
    stage = stage ~= nil and string.lower(stage) or ""
    if stage ~= SheepCoat.STAGE_SHORN and stage ~= SheepCoat.STAGE_FLEECE and stage ~= SheepCoat.STAGE_WOOLLY then
        return "Usage: sbCoatSetAll shorn|fleece|woolly"
    end

    local count = forEachSheep(function(animal) return SheepCoat.setStage(animal, stage) end)
    if count == nil then return "Coat: no husbandry system" end

    return string.format("Coat: %d sheep set to %s", count, stage)
end


if not SheepCoat:installHooks() then
    print("[SheepBreedsRLRM] Coat: RLRM not loaded yet at source time - retrying in loadMap")
end

addModEventListener(SheepCoat)
