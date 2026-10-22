-- =============================================================================
-- SheepCoatEvent.lua  -  RLRM Sheep Breeds Pack
-- Multiplayer sync for SheepCoat.setShorn / setStage: carries one sheep's shorn day.
--
-- Built like RLRM's own per-animal events (AnimalMonitorEvent): the husbandry
-- placeable as a node object plus RLRM's animal identifiers, looked up again on
-- the other side with RLAnimalUtil.find. A client sends it to the server, which
-- applies it and rebroadcasts to everyone else; the sender has already applied it.
--
-- Only a new shorn day needs this event. Regrowth (shorn -> fleece -> heavy fleece)
-- is worked out locally from the synced shorn day and the synced environment day,
-- and joining players get every coat with the animals themselves (see the stream
-- hooks in Coat.lua).
-- =============================================================================

SheepCoatEvent = {}
local SheepCoatEvent_mt = Class(SheepCoatEvent, Event)
InitEventClass(SheepCoatEvent, "SheepCoatEvent")


function SheepCoatEvent.emptyNew()
    return Event.new(SheepCoatEvent_mt)
end


--- @param object table   the husbandry placeable the sheep lives in
--- @param animal table   an RLRM Animal, or the identifiers table read back off the stream
--- @param shornDay number|nil  environment monotonic day it was shorn, nil = never shorn (fleece)
function SheepCoatEvent.new(object, animal, shornDay)
    local self = SheepCoatEvent.emptyNew()

    self.object = object
    self.animal = animal
    self.shornDay = shornDay

    return self
end


function SheepCoatEvent:readStream(streamId, connection)
    self.object = NetworkUtil.readNodeObject(streamId)
    self.animal = FS25_RealisticLivestockRM.RLAnimalUtil.readStreamIdentifiers(streamId, connection)

    if streamReadBool(streamId) then
        self.shornDay = streamReadInt32(streamId)
    end

    self:run(connection)
end


function SheepCoatEvent:writeStream(streamId, connection)
    NetworkUtil.writeNodeObject(streamId, self.object)
    FS25_RealisticLivestockRM.RLAnimalUtil.writeStreamIdentifiers(self.animal, streamId, connection)

    if streamWriteBool(streamId, self.shornDay ~= nil) then
        streamWriteInt32(streamId, self.shornDay)
    end
end


function SheepCoatEvent:run(connection)
    if self.object == nil or self.object.getClusterSystem == nil then
        return  -- husbandry gone while the event was in flight
    end

    if not connection:getIsServer() then
        g_server:broadcastEvent(SheepCoatEvent.new(self.object, self.animal, self.shornDay), nil, connection, nil)
    end

    local clusterSystem = self.object:getClusterSystem()
    if clusterSystem == nil then return end

    local ids = self.animal
    local animal = FS25_RealisticLivestockRM.RLAnimalUtil.find(clusterSystem.animals, ids.farmId, ids.uniqueId, ids.country)

    if animal ~= nil then
        SheepCoat.setShornDay(animal, self.shornDay)
    end
end


--- Tell everyone else about a coat change that has already been applied locally.
--- A sheep outside a husbandry (dealer, trailer) has no object to address it by; its
--- coat still travels with the animal's own stream when it is next synced.
function SheepCoatEvent.sendEvent(animal, shornDay)
    local clusterSystem = animal.clusterSystem
    local object = clusterSystem ~= nil and clusterSystem.owner or nil
    if object == nil then return end

    if g_server ~= nil then
        g_server:broadcastEvent(SheepCoatEvent.new(object, animal, shornDay))
    else
        g_client:getServerConnection():sendEvent(SheepCoatEvent.new(object, animal, shornDay))
    end
end
