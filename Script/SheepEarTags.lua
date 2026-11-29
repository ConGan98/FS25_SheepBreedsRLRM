-- =============================================================================
-- SheepEarTags.lua  -  RLRM Sheep Breeds Pack
-- Real ear tags on every sheep and goat model of the pack: the cow pack's tags (models/earTags.i3d,
-- models/earTagsRight.i3d - its blender/build_eartags.py), whose print quads are named t01, t02, ... here
-- so the cow pack's own tag script (which looks for g01, ...) leaves them alone and this one leaves the
-- cow pack's alone.
--
-- The left ear's official number tag is printed as an Irish one (372 / <birth year>-<herd> / <check
-- digit><animal number>) or a UK one (UK / <herd mark> / <check digit><animal number>), the right ear's
-- with the animal's name in marker (an animal without a name wears the number tag there too). Each glyph
-- quad shows one letter tile of models/earTagGlyphs_diffuse.dds (Script/SheepEarTagGlyphs.lua), laid out
-- (Script/SheepEarTagLayout.lua) from RLRM's animal - its farmId, uniqueId, birthday and name - instead of
-- RLRM's own 3D text, in RLRM's text colours. RLRM's tag colour stays on the tag and goes on the stud's
-- button behind the ear.
--
-- Each tag is put on its ear once per visual, as measured for the model it hangs on
-- (blender/check_tag_fit.py): print to the animal's front, hanging down, the stud through the ear and its
-- button flat on the back of the ear. The models' own tag nodes are left as RLRM ships them, so a model
-- this script doesn't know keeps their placement.
--
-- The style is the player's (Irish by default): sbEarTags IE|UK, kept in the mod's settings folder. A tag
-- file without the quads (another pack's animals) keeps RLRM's own text.
--
-- Hooks go in at source time (RLRM sorts before this mod), wrapping RLRM's VisualAnimal.setLeftEarTag /
-- setRightEarTag / setEarTagColours, which VisualAnimal.load and the animal's tag changes call - also for
-- the copies Animal Systems Realism makes of a sheep (its ControlledAnimal loads one through RLRM too).
-- =============================================================================

SheepEarTags = {
    style = "IE",
    hooksInstalled = false,
}

local TAG = "[SheepBreedsRLRM] EarTags:"
-- this mod's settings folder: the game points g_currentModSettingsDirectory at each mod only while sourcing
-- it - read later, it is the last mod's
local SETTINGS_DIR = g_currentModSettingsDirectory
local SETTINGS = SETTINGS_DIR ~= nil and (SETTINGS_DIR .. "earTags.xml") or nil
local STYLES = { IE = true, UK = true }
local DEFAULT_YEAR = 24             -- RLRM's first year (RLConstants.START_YEAR.PARTIAL) when it can't be read
-- names: accented letters written plain (the marker tiles are A-Z a-z)
local PLAIN = { ["á"] = "a", ["é"] = "e", ["í"] = "i", ["ó"] = "o", ["ú"] = "u", ["Á"] = "A", ["É"] = "E", ["Í"] = "I",
    ["Ó"] = "O", ["Ú"] = "U", ["à"] = "a", ["è"] = "e", ["ä"] = "a", ["ö"] = "o", ["ü"] = "u", ["Ä"] = "A", ["Ö"] = "O",
    ["Ü"] = "U", ["ß"] = "ss", ["ñ"] = "n", ["ç"] = "c", ["ø"] = "o", ["å"] = "a", ["æ"] = "ae" }
local rlrm


-- ---------------------------------------------------------------------------
-- Numbers
-- ---------------------------------------------------------------------------

local function digitsOf(value)
    return (string.gsub(tostring(value or ""), "%D", ""))
end


local function lastDigits(value, n)
    local s = digitsOf(value)
    if #s >= n then return string.sub(s, -n) end
    return string.rep("0", n - #s) .. s
end


--- The official tag's herd line and big number for an animal: Irish <yy>-<5-digit herd> and the check digit
--- with the last 4 of its number; UK the 6-digit herd mark and its 6-figure number (RLRM's uniqueId is the
--- check digit and the padded animal number already).
function SheepEarTags.numbers(animal, style)
    local uid = digitsOf(animal.uniqueId)
    if style == "UK" then
        return lastDigits(animal.farmId, 6), lastDigits(uid, 6)
    end

    local year = DEFAULT_YEAR
    local birthday = animal.getBirthday ~= nil and animal:getBirthday() or animal.birthday
    local start = rlrm ~= nil and rlrm.RLConstants ~= nil and rlrm.RLConstants.START_YEAR ~= nil
        and rlrm.RLConstants.START_YEAR.PARTIAL or DEFAULT_YEAR
    if type(birthday) == "table" and type(birthday.year) == "number" then year = birthday.year + start end
    local check = #uid > 0 and string.sub(uid, 1, 1) or "0"
    return string.format("%02d-%s", math.floor(year) % 100, lastDigits(animal.farmId, 5)), check .. lastDigits(uid, 4)
end


-- ---------------------------------------------------------------------------
-- Laying out the quads
-- ---------------------------------------------------------------------------

--- The tag's glyph quads t01, t02, ... (nil when the tag file has none). Cached on the visual by node.
local function tagQuads(visual, side)
    local node = side == "left" and visual.nodes.earTagLeft or visual.nodes.earTagRight
    if node == nil or node == 0 then return nil end
    visual.sbTagQuads = visual.sbTagQuads or {}
    local cached = visual.sbTagQuads[side]
    if cached == nil or cached.node ~= node then
        local list = {}
        for i = 1, 99 do
            local child = getChild(node, string.format("t%02d", i))
            if child == nil or child == 0 then break end
            list[i] = child
        end
        cached = { node = node, list = #list > 0 and list or false }
        visual.sbTagQuads[side] = cached
    end
    return cached.list or nil
end


--- A line's width in glyph cells.
local function measure(text, set)
    local width = 0
    for i = 1, #text do
        local info = set.chars[string.sub(text, i, i)]
        width = width + (info ~= nil and info[2] or set.space)
    end
    if #text > 1 then width = width + set.track * (#text - 1) end
    return width
end


--- One line onto the quads from used + 1 on, centred on line.z (reading runs along -z), on line.y's
--- baseline, squeezed / stretched to line.width within the set's fit (smaller still if it won't squeeze
--- in). Returns the quads used so far.
local function layLine(quads, used, text, line, ink)
    local set = SheepEarTagGlyphs[line.set]
    local cell = line.cap / set.cap
    local width = measure(text, set) * cell
    if width <= 0 then return used end
    local fit = SheepEarTagLayout.fit[line.set]
    local k = math.min(line.width / width, fit[2])
    if k < fit[1] then                      -- too long to squeeze into its width: smaller as well
        cell = cell * k / fit[1]
        width = width * k / fit[1]
        k = fit[1]
    end
    local pen = line.z + width * k / 2
    local y = line.y + (set.base - 0.5) * cell
    for i = 1, #text do
        local info = set.chars[string.sub(text, i, i)]
        local advance = (info ~= nil and info[2] or set.space) * cell * k
        if info ~= nil and used < #quads then
            used = used + 1
            local quad = quads[used]
            setTranslation(quad, SheepEarTagLayout.face, y, pen - advance / 2)
            setScale(quad, 1, cell, cell * k)
            setShaderParameter(quad, "playScale", info[1], 0, SheepEarTagGlyphs.cols, SheepEarTagGlyphs.rows, false)
            setShaderParameter(quad, "colorScale", ink[1], ink[2], ink[3], nil, false)
            setVisibility(quad, true)
        end
        pen = pen - advance - set.track * cell * k
    end
    return used
end


local function hideFrom(quads, used)
    for i = used + 1, #quads do setVisibility(quads[i], false) end
end


--- The stud's button behind the ear in the tag's colour.
local function colourButton(tagNode)
    local button = getChild(tagNode, "button")
    if button == nil or button == 0 or not getHasShaderParameter(tagNode, "colorScale") then return end
    local r, g, b = getShaderParameter(tagNode, "colorScale")
    setShaderParameter(button, "colorScale", r, g, b, nil, false)
end


-- ---------------------------------------------------------------------------
-- The tag on the ear
-- ---------------------------------------------------------------------------

--- Models that are copies of another model's mesh, so they share its tag fit: the goat breeds' models
--- (models/sheep/goatBreed*.i3d) are the goat models with the breed atlases.
local MODEL_FIT_OF = {
    ["goatBreed.i3d"] = "goat.i3d",
    ["goatBreedKid.i3d"] = "goatKid.i3d",
    ["goatBreedBaby.i3d"] = "goatBaby.i3d",
}

--- The model file the visual was built from (its name only, e.g. "sheepEwe.i3d"), as RLRM picks it, or
--- the model whose tag fit it shares.
local function modelOf(visual)
    local animal = visual.animal
    local animalSystem = g_currentMission ~= nil and g_currentMission.animalSystem or nil
    if animal == nil or animalSystem == nil then return nil end
    local ok, visualData = pcall(animalSystem.getVisualByAge, animalSystem, animal.subTypeIndex, animal.age, animal)
    local filename = ok and visualData ~= nil and visualData.visualAnimal ~= nil and visualData.visualAnimal.filename or nil
    if type(filename) ~= "string" then return nil end
    local name = string.match(filename, "([^/\\]+)$")
    return MODEL_FIT_OF[name] or name
end


--- Once per tag node: the tag's transform under its ear joint, its stud's button and pin, as measured for
--- the model (Script/SheepEarTagLayout.lua); a model without a fit keeps the node where the model put it,
--- with the button straight behind.
local function placeTag(visual, side)
    local node = side == "left" and visual.nodes.earTagLeft or visual.nodes.earTagRight
    visual.sbTagPlaced = visual.sbTagPlaced or {}
    if node == nil or node == 0 or visual.sbTagPlaced[side] == node then return end
    visual.sbTagPlaced[side] = node

    local layout = SheepEarTagLayout
    local model = layout.models[modelOf(visual) or ""]
    local fit = model ~= nil and model[side] or nil
    if fit ~= nil then
        setTranslation(node, fit.t[1], fit.t[2], fit.t[3])
        setRotation(node, math.rad(fit.r[1]), math.rad(fit.r[2]), math.rad(fit.r[3]))
        setScale(node, fit.s, fit.s, fit.s)
    end

    local button, pin = getChild(node, "button"), getChild(node, "pin")
    if button ~= nil and button ~= 0 then
        if fit ~= nil then
            setTranslation(button, fit.button[1], fit.button[2], fit.button[3])
            setDirection(button, fit.normal[1], fit.normal[2], fit.normal[3], 0, 1, 0)   -- flat on the back of the ear
        else
            setTranslation(button, -layout.depth, layout.holeY, 0)
            setDirection(button, -1, 0, 0, 0, 1, 0)
        end
    end
    if pin ~= nil and pin ~= 0 then
        setTranslation(pin, -layout.back, layout.holeY, 0)
        setScale(pin, math.max(fit ~= nil and fit.pin or (layout.depth - layout.back), 0.001), 1, 1)
    end
end


--- The official tag's lines onto a tag's quads (the left tag, and the right one for an animal without a
--- name); hides the quads it doesn't use.
local function layOfficial(quads, animal, ink)
    local style = STYLES[SheepEarTags.style] and SheepEarTags.style or "IE"
    local herd, number = SheepEarTags.numbers(animal, style)
    local used = 0
    for _, line in ipairs(SheepEarTagLayout.official[style]) do
        local text = string.gsub(line.text, "{herd}", herd)
        text = string.gsub(text, "{number}", number)
        used = layLine(quads, used, text, line, ink)
    end
    hideFrom(quads, used)
end


--- The official number tag (left ear). False when the tag has no quads.
function SheepEarTags.fillLeft(visual)
    local quads = tagQuads(visual, "left")
    if quads == nil or visual.animal == nil then return false end
    placeTag(visual, "left")
    layOfficial(quads, visual.animal, visual.leftTextColour or { 0, 0, 0 })
    colourButton(visual.nodes.earTagLeft)
    return true
end


--- The name tag (right ear): the name on one line, or two (split at the space nearest its middle) when one
--- would squeeze it too far; a single word stays on one line, smaller. An animal without a name wears the
--- official tag in this ear too. False when the tag has no quads.
function SheepEarTags.fillRight(visual)
    local quads = tagQuads(visual, "right")
    if quads == nil or visual.animal == nil then return false end
    placeTag(visual, "right")
    local set = SheepEarTagGlyphs.hand
    local name = tostring(visual.animal.getName ~= nil and visual.animal:getName() or "")
    for accented, plain in pairs(PLAIN) do name = string.gsub(name, accented, plain) end
    local kept = {}
    for i = 1, #name do
        local ch = string.sub(name, i, i)
        if set.chars[ch] ~= nil or ch == " " then table.insert(kept, ch) end
    end
    name = string.gsub(table.concat(kept), "%s+", " ")
    name = string.gsub(string.gsub(name, "^ ", ""), " $", "")

    local ink = visual.rightTextColour or { 0, 0, 0 }
    if name == "" then
        layOfficial(quads, visual.animal, ink)
        colourButton(visual.nodes.earTagRight)
        return true
    end
    local layout = SheepEarTagLayout.name
    local used = 0
    local one = layout.one
    local width = measure(name, set) * one.cap / set.cap
    if one.width / width >= 0.7 or not string.find(name, " ") then     -- one word stays whole
        used = layLine(quads, used, name, one, ink)
    else
        local cut, best = nil, nil
        for i = 2, #name - 1 do
            if string.sub(name, i, i) == " " and (best == nil or math.abs(i - #name / 2) < best) then
                cut, best = i, math.abs(i - #name / 2)
            end
        end
        used = layLine(quads, used, string.sub(name, 1, cut - 1), layout.two[1], ink)
        used = layLine(quads, used, string.sub(name, cut + 1), layout.two[2], ink)
    end
    hideFrom(quads, used)
    colourButton(visual.nodes.earTagRight)
    return true
end


-- ---------------------------------------------------------------------------
-- RLRM hooks
-- ---------------------------------------------------------------------------

function SheepEarTags:installHooks()
    if self.hooksInstalled then return true end
    rlrm = FS25_RealisticLivestockRM
    local visualClass = rlrm ~= nil and rlrm.VisualAnimal or nil
    if visualClass == nil or visualClass.setLeftEarTag == nil or visualClass.setRightEarTag == nil then return false end

    local setLeft, setRight, setColours = visualClass.setLeftEarTag, visualClass.setRightEarTag, visualClass.setEarTagColours
    visualClass.setLeftEarTag = function(visual, ...)
        local ok, done = pcall(SheepEarTags.fillLeft, visual)
        if not ok then print(string.format("%s left tag error: %s", TAG, tostring(done))) end
        if ok and done then return end
        return setLeft(visual, ...)
    end
    visualClass.setRightEarTag = function(visual, ...)
        local ok, done = pcall(SheepEarTags.fillRight, visual)
        if not ok then print(string.format("%s right tag error: %s", TAG, tostring(done))) end
        if ok and done then return end
        return setRight(visual, ...)
    end
    if setColours ~= nil then
        -- the text colours to the quads, the tag colour to the button
        visualClass.setEarTagColours = function(visual, ...)
            local result = setColours(visual, ...)
            pcall(SheepEarTags.fillLeft, visual)
            pcall(SheepEarTags.fillRight, visual)
            return result
        end
    end

    self.hooksInstalled = true
    return true
end


-- fn(animal) for every animal of every sheep pen (sheep and goats) with a cluster system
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
-- The style: setting and console
-- ---------------------------------------------------------------------------

function SheepEarTags.loadSettings()
    if SETTINGS == nil or not fileExists(SETTINGS) then return end
    local xml = loadXMLFile("sheepEarTags", SETTINGS)
    if xml == nil or xml == 0 then return end
    local style = getXMLString(xml, "earTags#style")
    if style ~= nil and STYLES[string.upper(style)] then SheepEarTags.style = string.upper(style) end
    delete(xml)
end


function SheepEarTags.saveSettings()
    if SETTINGS == nil then return end
    createFolder(SETTINGS_DIR)
    local xml = createXMLFile("sheepEarTags", SETTINGS, "earTags")
    if xml == nil or xml == 0 then return end
    setXMLString(xml, "earTags#style", SheepEarTags.style)
    saveXMLFile(xml)
    delete(xml)
end


--- Every sheep visual's tags again (after a style change): the number tag, and the right ear's - the name,
--- or the number tag again on an animal without a name.
function SheepEarTags.refreshAll()
    local count = 0
    forEachSheep(function(animal)
        if animal.visualAnimal ~= nil then
            local okLeft, left = pcall(SheepEarTags.fillLeft, animal.visualAnimal)
            local okRight, right = pcall(SheepEarTags.fillRight, animal.visualAnimal)
            if (okLeft and left) or (okRight and right) then count = count + 1 end
        end
    end)
    return count
end


function SheepEarTags:consoleCommandEarTags(style)
    style = style ~= nil and string.upper(style) or nil
    if style == nil or not STYLES[style] then
        return string.format("Sheep ear tags: %s (sbEarTags IE | UK)", SheepEarTags.style)
    end
    SheepEarTags.style = style
    SheepEarTags.saveSettings()
    return string.format("Sheep ear tags now %s - %d animals retagged", style, SheepEarTags.refreshAll())
end


function SheepEarTags:loadMap(_)
    if not self.hooksInstalled then
        if self:installHooks() then
            print(TAG .. " hooks installed late (loadMap) - RLRM loaded after this mod")
            SheepEarTags.refreshAll()
        else
            print(TAG .. " FS25_RealisticLivestockRM not found - RLRM's own tags stay")
            return
        end
    end
    addConsoleCommand("sbEarTags", "Sheep ear tag style: IE (Irish) or UK", "consoleCommandEarTags", self)
    self.consoleCommandAdded = true
end


function SheepEarTags:deleteMap()
    if self.consoleCommandAdded then
        removeConsoleCommand("sbEarTags")
        self.consoleCommandAdded = false
    end
end


SheepEarTags.loadSettings()
if not SheepEarTags:installHooks() then
    print(TAG .. " RLRM not loaded yet at source time - retrying in loadMap")
end

addModEventListener(SheepEarTags)
