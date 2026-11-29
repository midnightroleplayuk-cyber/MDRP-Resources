-- Turns the props standing round the track into a ymap in CodeWalker's XML format,
-- copies it to the admin's clipboard and keeps the last one in SQL (key export:ymap). Import it in CodeWalker (or convert with its
-- RPF Explorer), save as .ymap and stream it, then set
-- Config.Props to empty lists if you no longer want the script to spawn props.

local NAME = 'rsvx_gokarting_track'

local function f(n) return ('%.4f'):format(n) end

RegisterNetEvent('rsvx_karting:exportYmap', function(list)
    local src = source
    if not IsPlayerAceAllowed(src, Config.AdminAce) then return end
    if type(list) ~= 'table' or #list == 0 or #list > 4000 then return end

    local minX, minY, minZ, maxX, maxY, maxZ = math.huge, math.huge, math.huge, -math.huge, -math.huge, -math.huge
    local items = {}

    for i = 1, #list do
        local e = list[i]
        local x, y, z, h = tonumber(e.x), tonumber(e.y), tonumber(e.z), tonumber(e.h)
        local model = type(e.model) == 'string' and e.model:match('^[%w_]+$')
        if x and y and z and h and model then
            minX, minY, minZ = math.min(minX, x), math.min(minY, y), math.min(minZ, z)
            maxX, maxY, maxZ = math.max(maxX, x), math.max(maxY, y), math.max(maxZ, z)

            -- ymap entity rotations are stored inverted, hence the negative z
            local half = math.rad(h) * 0.5
            items[#items + 1] = ([[
    <Item type="CEntityDef">
      <archetypeName>%s</archetypeName>
      <flags value="32" />
      <guid value="0" />
      <position x="%s" y="%s" z="%s" />
      <rotation x="0" y="0" z="%s" w="%s" />
      <scaleXY value="1" />
      <scaleZ value="1" />
      <parentIndex value="-1" />
      <lodDist value="200" />
      <childLodDist value="0" />
      <lodLevel>LODTYPES_DEPTH_ORPHANHD</lodLevel>
      <numChildren value="0" />
      <priorityLevel>PRI_REQUIRED</priorityLevel>
      <extensions />
      <ambientOcclusionMultiplier value="255" />
      <artificialAmbientOcclusion value="255" />
      <tintValue value="0" />
    </Item>]]):format(model, f(x), f(y), f(z), f(-math.sin(half)), f(math.cos(half)))
        end
    end

    local pad = 30.0
    local xml = ([[<?xml version="1.0" encoding="UTF-8"?>
<CMapData>
  <name>%s</name>
  <parent />
  <flags value="0" />
  <contentFlags value="1" />
  <streamingExtentsMin x="%s" y="%s" z="%s" />
  <streamingExtentsMax x="%s" y="%s" z="%s" />
  <entitiesExtentsMin x="%s" y="%s" z="%s" />
  <entitiesExtentsMax x="%s" y="%s" z="%s" />
  <entities>
%s
  </entities>
  <containerLods />
  <boxOccluders />
  <occludeModels />
  <physicsDictionaries />
  <instancedData />
  <timeCycleModifiers />
  <carGenerators />
  <LODLightsSOA />
  <DistantLODLightsSOA />
  <block>
    <version value="0" />
    <flags value="0" />
    <name>%s</name>
    <exportedBy>RSVX_GoKarting</exportedBy>
    <owner />
    <time />
  </block>
</CMapData>
]]):format(NAME,
        f(minX - pad - 200), f(minY - pad - 200), f(minZ - pad - 200), f(maxX + pad + 200), f(maxY + pad + 200), f(maxZ + pad + 200),
        f(minX - pad), f(minY - pad), f(minZ - pad), f(maxX + pad), f(maxY + pad), f(maxZ + pad),
        table.concat(items, '\n'), NAME)

    Store.set('export:ymap', { name = NAME, xml = xml })
    TriggerLatentClientEvent('rsvx_karting:ymap', src, 200000, NAME, #items, xml)
end)
