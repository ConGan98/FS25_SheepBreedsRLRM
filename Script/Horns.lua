-- =============================================================================
-- Horns.lua  -  RLRM Sheep Breeds Pack
-- Per-animal horn visibility, driven by the animals.xml subtype definitions.
--
-- The horn mesh (goat_horns.001) is baked into sheepEwe.i3d and shipped HIDDEN
-- (visibility="false"). Every adult sheep shares that mesh, so by default no sheep
-- shows horns. This script reads which subTypes are flagged horns="true" in
-- animals.xml (per breed + gender + age) and turns the horn node ON for just those.
--
-- Design notes:
--   * It ONLY ever shows horns for our flagged subTypes. It never hides anything,
--     so goats keep their own horns and base sheep stay polled - we touch nothing
--     we don't own.
--   * It finds the horn node BY NAME ("horn"), which is robust to mesh/index
--     changes (RLRM's pipe-only path resolver can't parse a "0>..." index anyway).
--   * Hooks FS25_RealisticLivestockRM.VisualAnimal.load, the same per-animal entry
--     point RLRM uses to place the per-animal ear tags / monitor.
--   * The hook goes in at SOURCE time (RLRM loads before this mod). Waiting for our
--     first update() was too late on a savegame load: the husbandries update before
--     mod listeners every frame, so a pen that was already ready built its visuals
--     unhooked and stayed polled until the animal moved pen. As a safety net, the
--     first update() also applies horns to every visual that already exists.
-- =============================================================================

local modDirectory = g_currentModDirectory

SheepHornsHook = {
    installed = false,
    horned = nil,   -- set: horned["SHEEP_JACOB"] = true, ...
}

-- Recursively find the first descendant whose name contains `part` (lower-case).
local function findChildByNamePart(node, part)
    if node == nil or node == 0 then return nil end

    local name = getName(node)
    if name ~= nil and string.find(string.lower(name), part, 1, true) ~= nil then
        return node
    end

    local numChildren = getNumOfChildren(node)
    for i = 0, numChildren - 1 do
        local found = findChildByNamePart(getChildAt(node, i), part)
        if found ~= nil then return found end
    end

    return nil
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

-- Show the horn node for a single animal, if its subType is flagged horned.
function SheepHornsHook:applyHorns(visualAnimal)
    if visualAnimal == nil or visualAnimal.animal == nil then return end

    local animalSystem = g_currentMission ~= nil and g_currentMission.animalSystem or nil
    if animalSystem == nil or animalSystem.subTypes == nil then return end

    local subType = animalSystem.subTypes[visualAnimal.animal.subTypeIndex]
    if subType == nil then return end
    if not self.horned[(subType.name or ""):upper()] then return end  -- only our horned breeds

    local root = visualAnimal.nodes ~= nil and visualAnimal.nodes.root or nil
    if root == nil or root == 0 then return end

    local hornNode = findChildByNamePart(root, "horn")
    if hornNode ~= nil then
        setVisibility(hornNode, true)
    end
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
