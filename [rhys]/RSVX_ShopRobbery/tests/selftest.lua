-- Run from the resource folder: lua5.4 tests/selftest.lua
local mt = {}
mt.__sub = function(a, b) return setmetatable({ x = a.x - b.x, y = a.y - b.y, z = a.z - b.z }, mt) end
mt.__add = function(a, b) return setmetatable({ x = a.x + b.x, y = a.y + b.y, z = a.z + b.z }, mt) end
mt.__len = function(a) return math.sqrt(a.x ^ 2 + a.y ^ 2 + a.z ^ 2) end
function vec3(x, y, z) return setmetatable({ x = x, y = y, z = z }, mt) end
function joaat(s) local h = 0 for i = 1, #s do h = (h * 31 + s:byte(i)) % 4294967296 end return h end
function GetCurrentResourceName() return 'RSVX_ShopRobbery' end
lib = { table = { contains = function(t, v) for _, x in ipairs(t) do if x == v then return true end end return false end } }

local function load(path)
    local f = assert(io.open(path))
    local src = f:read('a'):gsub('`([%w_]+)`', function(n) return tostring(joaat(n)) end)
    f:close()
    assert(load and (_G.load)(src, path))()
end

load('config.lua')
load('shared/constants.lua')
load('shared/utils.lua')
Bridge = { itemExists = function(n) return n == 'goldchain' end }
load('server/security.lua')
load('server/rewards.lua')

local box = { type = 'box', coords = { x = 0, y = 0, z = 0 }, size = { x = 10, y = 4, z = 4 }, rotation = 0 }
assert(Utils.inZone(box, vec3(4.9, 1.9, 0)))
assert(not Utils.inZone(box, vec3(5.1, 0, 0)))
box.rotation = 90
assert(Utils.inZone(box, vec3(0, 4.9, 0)) and not Utils.inZone(box, vec3(4.9, 0, 0)))
assert(Utils.inZone({ type = 'sphere', coords = { x = 0, y = 0, z = 0 }, radius = 3 }, vec3(2, 2, 0)))
local poly = { type = 'poly', thickness = 2, points = { { x = 0, y = 0, z = 0 }, { x = 10, y = 0, z = 0 }, { x = 10, y = 10, z = 0 }, { x = 0, y = 10, z = 0 } } }
assert(Utils.inZone(poly, vec3(5, 5, 1)) and not Utils.inZone(poly, vec3(11, 5, 0)) and not Utils.inZone(poly, vec3(5, 5, 3)))

assert(Security.weaponAllowed('weapon_pistol'))
assert(not Security.weaponAllowed('WEAPON_KNIFE'))
assert(not Security.weaponAllowed('WEAPON_STUNGUN'))
assert(not Security.weaponAllowed('WEAPON_UNKNOWN'))
assert(Security.weaponAllowed('WEAPON_SMG', { settings = { weaponGroups = { 'GROUP_SMG' } } }))
assert(not Security.weaponAllowed('WEAPON_PISTOL', { settings = { weaponGroups = { 'GROUP_SMG' } } }))

LootTables = { t = { data = { type = 'cash', cashMin = 100, cashMax = 200, items = {}, rare = { { name = 'x', min = 1, max = 1, chance = 100 } } } } }
for _ = 1, 200 do
    local r = Rewards.roll('t', 1.0)
    assert(r.cash >= 100 and r.cash <= 200 and #r.items == 1)
end
LootTables.t.data.type = 'item'
assert(Rewards.roll('t').cash == 0)
assert(Rewards.validate({ type = 'mixed', items = { { name = 'goldchain', chance = 150 } } }).items[1].chance == 100)
assert(not Rewards.validate({ type = 'mixed', items = { { name = 'nope' } } }))
assert(not Rewards.validate({ type = 'bogus' }))

assert(Utils.validId('innocence_247') and not Utils.validId('bad id') and not Utils.validId(('a'):rep(49)))
print('selftest ok')
