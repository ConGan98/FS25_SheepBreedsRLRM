-- =============================================================================
-- Marker.lua  -  RLRM Sheep Breeds Pack
-- The spray marker on the pack's sheep and goats, fitted to each body.
--
-- RLRM gives sheep and goats no marker node, and Animal Systems Realism hangs one decal at one place on
-- every sheep - right for the stock fleece only: it floats over the shorn coat, sinks into the heavy
-- fleece, and lambs and goats get none. So the models carry their own decals, draped over each body's
-- back (blender/build_markers.py + inject_markers.py, blender/goat_markers.py), hidden, on RLRM's marker
-- material:
--     sheepEwe.i3d        sbMarkerFleece, sbMarkerShorn, sbMarkerWoolly (one per coat)
--     sheepLamb.i3d,
--     sheepLambBaby.i3d   sbMarker
--     goatBreed(Lop).i3d  sbMarker (the bare body), sbMarkerShaggy, sbMarkerMohair, sbMarkerMohairLong
--                         (over the long coats: SheepGoatModels.coatNodeFor says which one a goat shows)
--     goat.i3d and the kid and baby goat models   sbMarker
-- This points RLRM's marker (VisualAnimal.nodes.marker) at the decal for the animal's coat, so RLRM's
-- own setMarker shows and colours it when the animal is marked (the Mark button), and ASR - which only
-- brings its own marker when nodes.marker is empty - sprays its can's colour and shape onto it.
--
-- When the coat changes (SheepCoat.applyToNode: shearing, regrowth, ASR dressing its sheep; on a goat
-- SheepGoatModels.applyVisual: the Angora shorn, its mohair growing back), the marker moves to the new
-- coat's decal and takes its state along: shown or not, colour, material
-- (ASR's can texture). Works the same for the copy ASR makes of a sheep (its RLRM visual on its own
-- node), found by the root node SheepCoat.applyToNode is given.
--
-- Hooks go in at source time (RLRM sorts before this mod), like the other VisualAnimal hooks here.
-- =============================================================================

SheepMarker = {
    hooksInstalled = false,
    byRoot = setmetatable({}, { __mode = "v" }),    -- visual root node -> its VisualAnimal
}

local TAG = "[SheepBreedsRLRM] Marker:"
-- decal node name -> the coat it lies on ("single": a model without coats, or a goat's bare body; a goat's
-- long coat by its node name)
local DECALS = {
    sbMarkerFleece = "fleece", sbMarkerShorn = "shorn", sbMarkerWoolly = "woolly", sbMarker = "single",
    sbMarkerShaggy = "gbShaggy", sbMarkerMohair = "gbMohair", sbMarkerMohairLong = "gbMohairLong",
}


--- The model's decals under a visual root ({ fleece = node, ... }), nil for a model without them.
function SheepMarker.findDecals(root)
    if root == nil or root == 0 then return nil end
    local found, count = {}, 0
    local function walk(node)
        for i = 0, getNumOfChildren(node) - 1 do
            local child = getChildAt(node, i)
            local key = DECALS[getName(child)]
            if key ~= nil then
                found[key] = child
                count = count + 1
            else
                walk(child)
            end
        end
    end
    walk(root)
    return count > 0 and found or nil
end


local function isOurs(decals, node)
    for _, decal in pairs(decals) do
        if decal == node then return true end
    end
    return false
end


-- The long coat a goat shows at this stage (its decal's key), or nil.
local function goatCoat(visual, stage)
    if SheepGoatModels == nil or SheepGoatModels.coatNodeFor == nil then return nil end
    return SheepGoatModels.coatNodeFor(visual.animal, stage)
end


--- RLRM's marker on the decal for a coat stage (a goat's long coat's, else the coat's own, else the
--- fleece's, else the model's one). A decal already in use hands its state to the new one; on the first
--- call RLRM sets it from the animal.
function SheepMarker.point(visual, stage)
    local decals = visual ~= nil and visual.sbMarkerDecals or nil
    if not decals then return end
    local coat = goatCoat(visual, stage)
    local new = coat ~= nil and decals[coat] or decals[stage or "fleece"] or decals.fleece or decals.single
    local old = visual.nodes.marker
    if new == nil or old == new then return end

    if old == nil or old == 0 then
        visual.nodes.marker = new
        if visual.setMarker ~= nil then
            local ok, err = pcall(visual.setMarker, visual)
            if not ok then print(string.format("%s setMarker error: %s", TAG, tostring(err))) end
        end
    elseif isOurs(decals, old) and entityExists(old) then
        setVisibility(new, getVisibility(old))
        if getHasShaderParameter(old, "colorScale") and getHasShaderParameter(new, "colorScale") then
            local r, g, b, a = getShaderParameter(old, "colorScale")
            setShaderParameter(new, "colorScale", r, g, b, a, false)
        end
        local ok, material = pcall(getMaterial, old, 0)
        if ok and material ~= nil and material ~= 0 then pcall(setMaterial, new, material, 0) end
        setVisibility(old, false)
        visual.nodes.marker = new
    end
    -- else: someone else's marker node (put there before ours) - left alone
end


--- After RLRM's VisualAnimal.load: find the decals, remember the visual by its root, point the marker.
function SheepMarker.attach(visual)
    local root = visual ~= nil and visual.nodes ~= nil and visual.nodes.root or nil
    if root == nil or root == 0 then return end
    if visual.sbMarkerRoot ~= root then
        visual.sbMarkerRoot = root
        visual.sbMarkerDecals = SheepMarker.findDecals(root) or false
    end
    if not visual.sbMarkerDecals then return end
    SheepMarker.byRoot[root] = visual
    local stage = SheepCoat ~= nil and visual.animal ~= nil and SheepCoat.getStage(visual.animal) or nil
    SheepMarker.point(visual, stage)
end


--- A coat was put on rootNode (SheepCoat.applyToNode): the marker of the visual on that node follows it.
function SheepMarker.follow(rootNode, stage)
    local visual = SheepMarker.byRoot[rootNode]
    if visual == nil or visual.nodes == nil or visual.nodes.root ~= rootNode then return end
    local ok, err = pcall(SheepMarker.point, visual, stage)
    if not ok then print(string.format("%s follow error: %s", TAG, tostring(err))) end
end


-- ---------------------------------------------------------------------------
-- RLRM hooks
-- ---------------------------------------------------------------------------

function SheepMarker:installHooks()
    if self.hooksInstalled then return true end
    local rlrm = FS25_RealisticLivestockRM
    local visualClass = rlrm ~= nil and rlrm.VisualAnimal or nil
    if visualClass == nil or visualClass.load == nil then return false end

    local load = visualClass.load
    visualClass.load = function(visual, ...)
        local result = load(visual, ...)
        local ok, err = pcall(SheepMarker.attach, visual)
        if not ok then print(string.format("%s attach error: %s", TAG, tostring(err))) end
        return result
    end

    local delete = visualClass.delete
    if delete ~= nil then
        visualClass.delete = function(visual, ...)
            local root = visual ~= nil and visual.sbMarkerRoot or nil
            if root ~= nil and SheepMarker.byRoot[root] == visual then SheepMarker.byRoot[root] = nil end
            return delete(visual, ...)
        end
    end

    self.hooksInstalled = true
    return true
end


function SheepMarker:loadMap(_)
    if not self.hooksInstalled then
        if self:installHooks() then
            print(TAG .. " hooks installed late (loadMap) - RLRM loaded after this mod")
        else
            print(TAG .. " FS25_RealisticLivestockRM not found - no sheep markers")
        end
    end
end


if not SheepMarker:installHooks() then
    print(TAG .. " RLRM not loaded yet at source time - retrying in loadMap")
end

addModEventListener(SheepMarker)
