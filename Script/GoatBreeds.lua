-- =============================================================================
-- GoatBreeds.lua  -  RLRM Sheep Breeds Pack
-- The pack's goat breeds behave as goats in RLRM.
--
-- The goat breeds are subTypes of RLRM's SHEEP type (animals.xml): does GOAT_<BREED> and bucks
-- RAM_GOAT_<BREED>. RLRM keys some goat rules on its own goat's subType names, GOAT and RAM_GOAT, so
-- for the pack's goats:
--   * milk: a doe only gives goat milk while lactating, and RLRM only starts lactation at kidding for
--     subType "GOAT". The pack's dairy does (a GOATMILK output) start it the same way here, on the
--     server (AnimalReproduction.reproduce) and on every machine (AnimalBirthEvent.run).
--   * labels: the genetics row and the output line say milk, not wool, for the dairy breeds
--     (RLGeneticsFormatter, RLAnimalTypeSupport, Animal:showGeneticsInfo / addGeneticsInfo).
--   * breeding: not here - animals.xml puts them in their own breeding group (RLRM's map bridge), so
--     they breed with each other only, not with sheep.
-- The Angora has no milk (mohair, sold as wool), so it keeps RLRM's wool rules.
--
-- For other mods: SheepGoatBreeds.isGoat(subTypeName) is true for RLRM's goats and the pack's.
-- Hooks go in at SOURCE time (RLRM loads before this mod); the first update() retries if RLRM's
-- classes weren't there yet.
-- =============================================================================

local modDirectory = g_currentModDirectory

SheepGoatBreeds = {
    installed = false,
    goats = nil,    -- set of the pack's goat subType names
    alias = nil,    -- the pack's dairy goats -> RLRM's goat name ("GOAT" / "RAM_GOAT")
}

--- The pack's goat subTypes and which of them are dairy (by breed: a breed whose doe gives GOATMILK).
function SheepGoatBreeds:loadConfig()
    if self.goats ~= nil then return end
    self.goats, self.alias = {}, {}

    local xmlFile = XMLFile.loadIfExists("sheepGoatBreedsCfg", modDirectory .. "animals.xml")
    if xmlFile == nil then
        print("[SheepBreedsRLRM] GoatBreeds: could not load animals.xml")
        return
    end

    local dairyBreeds, byBreed = {}, {}
    xmlFile:iterate("animals.animal", function(_, animalKey)
        xmlFile:iterate(animalKey .. ".subType", function(_, subKey)
            local name = xmlFile:getString(subKey .. "#subType")
            if name == nil then return end
            name = name:upper()
            local isDoe = string.sub(name, 1, 5) == "GOAT_"
            local isBuck = string.sub(name, 1, 9) == "RAM_GOAT_"
            if not isDoe and not isBuck then return end

            local breed = (xmlFile:getString(subKey .. "#breed") or name):upper()
            self.goats[name] = true
            table.insert(byBreed, { name = name, breed = breed, isDoe = isDoe })
            if xmlFile:getString(subKey .. ".output.pallets#fillType", ""):upper() == "GOATMILK" then
                dairyBreeds[breed] = true
            end
        end)
    end)
    xmlFile:delete()

    for _, st in ipairs(byBreed) do
        if dairyBreeds[st.breed] then self.alias[st.name] = st.isDoe and "GOAT" or "RAM_GOAT" end
    end
end

--- True for RLRM's goats (GOAT, RAM_GOAT) and the pack's goat breeds.
function SheepGoatBreeds.isGoat(subTypeName)
    if subTypeName == nil then return false end
    if subTypeName == "GOAT" or subTypeName == "RAM_GOAT" then return true end
    local self = SheepGoatBreeds
    self:loadConfig()
    return self.goats[subTypeName] == true
end

--- RLRM's goat name for one of the pack's dairy goats, else nil.
function SheepGoatBreeds:aliasOf(subTypeName)
    if subTypeName == nil or self.alias == nil then return nil end
    return self.alias[subTypeName]
end

local function startLactation(animal)
    if animal == nil or animal.gender ~= "female" then return end
    if SheepGoatBreeds:aliasOf(animal.subType) ~= "GOAT" then return end
    if animal.isParent and animal.monthsSinceLastBirth == 0 then animal.isLactating = true end
end

--- fn(self, ...) run with self.subType as RLRM's goat name (display functions only).
local function asRlrmGoat(fn)
    return function(self, ...)
        local alias = self ~= nil and SheepGoatBreeds:aliasOf(self.subType) or nil
        if alias == nil then return fn(self, ...) end
        local real = self.subType
        self.subType = alias
        local ok, a, b, c = pcall(fn, self, ...)
        self.subType = real
        if not ok then error(a, 0) end
        return a, b, c
    end
end

function SheepGoatBreeds:tryInstall()
    if self.installed then return end
    local rl = FS25_RealisticLivestockRM
    if rl == nil or rl.AnimalReproduction == nil or rl.AnimalReproduction.reproduce == nil then return end

    self:loadConfig()

    -- lactation at kidding: the server's birth
    local reproduce = rl.AnimalReproduction.reproduce
    rl.AnimalReproduction.reproduce = function(animal, ...)
        local a, b, c, d, e, f = reproduce(animal, ...)
        startLactation(animal)
        return a, b, c, d, e, f
    end

    -- ... and every machine's copy of the mother (the birth event)
    if rl.AnimalBirthEvent ~= nil and rl.AnimalBirthEvent.run ~= nil then
        local run = rl.AnimalBirthEvent.run
        rl.AnimalBirthEvent.run = function(event, connection, ...)
            run(event, connection, ...)
            local ok, err = pcall(function()
                local id = event.animal
                if id == nil or rl.RLAnimalUtil == nil then return end
                local country = id.country or (id.birthday ~= nil and id.birthday.country or nil)
                local animals
                if event.object ~= nil and event.object.getClusterSystem ~= nil then
                    local cs = event.object:getClusterSystem()
                    animals = cs ~= nil and cs.animals or nil
                elseif g_currentMission ~= nil and g_currentMission.animalSystem ~= nil then
                    animals = g_currentMission.animalSystem.animals[id.animalTypeIndex]
                end
                if animals ~= nil then startLactation(rl.RLAnimalUtil.find(animals, id.farmId, id.uniqueId, country)) end
            end)
            if not ok then print("[SheepBreedsRLRM] GoatBreeds: birth event: " .. tostring(err)) end
        end
    end

    -- milk labels for the dairy breeds
    if rl.RLGeneticsFormatter ~= nil and rl.RLGeneticsFormatter.getProductivityLabelKey ~= nil then
        local label = rl.RLGeneticsFormatter.getProductivityLabelKey
        rl.RLGeneticsFormatter.getProductivityLabelKey = function(animalTypeIndex, subTypeName, ...)
            return label(animalTypeIndex, SheepGoatBreeds:aliasOf(subTypeName) or subTypeName, ...)
        end
    end
    if rl.RLAnimalTypeSupport ~= nil and rl.RLAnimalTypeSupport.palletsOutputLabel ~= nil then
        local pallets = rl.RLAnimalTypeSupport.palletsOutputLabel
        rl.RLAnimalTypeSupport.palletsOutputLabel = function(typeName, subTypeName, ...)
            return pallets(typeName, SheepGoatBreeds:aliasOf(subTypeName) or subTypeName, ...)
        end
    end
    local Animal = rl.Animal
    if Animal ~= nil then
        if Animal.showGeneticsInfo ~= nil then Animal.showGeneticsInfo = asRlrmGoat(Animal.showGeneticsInfo) end
        if Animal.addGeneticsInfo ~= nil then Animal.addGeneticsInfo = asRlrmGoat(Animal.addGeneticsInfo) end
    end

    self.installed = true
    local n = 0
    for _ in pairs(self.goats) do n = n + 1 end
    print(string.format("[SheepBreedsRLRM] GoatBreeds: hooks installed; %d goat subTypes.", n))
end

function SheepGoatBreeds:update(dt)
    self:tryInstall()
end

SheepGoatBreeds:tryInstall()
addModEventListener(SheepGoatBreeds)
