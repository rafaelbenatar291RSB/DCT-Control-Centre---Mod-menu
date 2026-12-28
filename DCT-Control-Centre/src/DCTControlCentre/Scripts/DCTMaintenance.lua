local G = require("DCTGame")
local L = require("DCTLog")
local M = {ids = {maintenance_off = true, distribution_capacity = true}}
-- All four displayable splitter sizes use the same table across utility types.
-- A finite ceiling also fits the native integer labels.
M.capacity = 100000000

local overrides = {}
local consumables = {}
local equipmentDirty = false
local subscribed = false
local powerDirty = false
local powerSubscribed = false

local function override(id, object, field, value, index, member)
 local records = overrides[id]
 local key = table.concat({object:GetAddress(), field, index or "", member or ""}, ":")
 local container = member and object[field][index] or index and object[field] or object
 local property = member or index or field
 local record = records[key]
 if not record or not G.valid(record.object) then
  assert(container[property] ~= nil, "Missing game setting " .. field)
  records[key] = {object = object, field = field, index = index, member = member, old = container[property]}
 end
 if container[property] ~= value then
  container[property] = value
  assert(container[property] == value, "Game rejected " .. field)
 end
end

local function refreshPower()
 local world = G.controller():GetWorld()
 for _, object in ipairs(FindAllOf("DCTUtilityActor") or {}) do
  -- These reflected utility kinds cover low, medium and high voltage. Other
  -- utility output capacities retain their own values.
  if G.valid(object) and G.same(object:GetWorld(), world) and
     (object.Kind == 0 or object.Kind == 5 or object.Kind == 6) then
   override("distribution_capacity", object, "CapacityKW", M.capacity)
   if object:IsA("/Script/AITycoon.DCTUps") then
    override("distribution_capacity", object, "BackupSeconds", 1000000000)
    override("distribution_capacity", object, "ChargeKW", M.capacity)
   end
  end
 end
 local catalog = G.state():GetInfrastructure().HardwareCatalog
 assert(G.valid(catalog), "Power supply catalog unavailable")
 for i = 1, #catalog.Parts do
  if catalog.Parts[i].PsuCapacityWatts > 0 then
   override("distribution_capacity", catalog, "Parts", M.capacity, i, "PsuCapacityWatts")
  end
 end
 powerDirty = false
end

local function defaults(class)
 local object = StaticFindObject("/Script/AITycoon.Default__" .. class)
 assert(G.valid(object), class .. " unavailable")
 return object
end

local function refreshEquipment()
 local world = G.controller():GetWorld()
 local id = "maintenance_off"
 local function each(class, apply)
  for _, object in ipairs(FindAllOf(class) or {}) do
   if G.valid(object) and G.same(object:GetWorld(), world) then apply(object) end
  end
 end
 each("DCTWaterStage", function(stage)
  override(id, stage, "WearPerMachineMinute", 0)
  override(id, stage, "WearPerChange", 0)
 end)
 each("DCTCoolingTower", function(tower)
  override(id, tower, "FillPackFullLoadMinutes", 1000000000)
 end)
 each("DCTUps", function(ups) override(id, ups, "WearPerFullDischarge", 0) end)
 consumables = {}
 each("DCTConsumableComponent", function(supply)
  if supply.Item:ToString() ~= "None" and supply.Capacity > 0 then
   consumables[#consumables + 1] = supply
  end
 end)
 equipmentDirty = false
end

local function refill()
 for _, supply in ipairs(consumables) do
  -- Leave removed cartridges in the player's hands.
  if G.valid(supply) and supply.Out == 0 and supply.Amount < supply.Capacity then
   supply.Amount = supply.Capacity
   supply:OnRep_Amount()
  end
 end
end

function M.init(enabled)
 M.enabled = enabled
end

local function enableMaintenance()
 local id = "maintenance_off"
 local settings = defaults("DCTBreakdownSettings")
 for _, field in ipairs({"bEnabled", "bRackOutages", "bRackAirFilters", "bDriveFailures", "bCableDamage", "bBladesInRackEvents"}) do
  override(id, settings, field, false)
 end
 for _, field in ipairs({"RackFilterMeanMinutes", "RackLoopMeanMinutes", "DriveMeanMinutes", "CableDamageMeanMinutes"}) do
  override(id, settings, field, 1000000000)
 end
 override(id, defaults("DCTMainframeSettings"), "bBladeFailures", false)
 if not subscribed then
  -- Every water stage and UPS has a consumable component. Defer discovery
  -- until the next game tick so owners finish constructing their equipment.
  NotifyOnNewObject("/Script/AITycoon.DCTConsumableComponent", function()
   if M.enabled.maintenance_off then equipmentDirty = true end
  end)
  subscribed = true
 end
 refreshEquipment()
 refill()
end

local function enableCapacity()
 local settings = defaults("DCTCableSettings")
 assert(#settings.SplitterSizes > 0, "No splitter sizes in this build")
 for i = 1, #settings.SplitterSizes do
  override("distribution_capacity", settings, "SplitterSizes", M.capacity, i)
 end
 if not powerSubscribed then
  NotifyOnNewObject("/Script/AITycoon.DCTUtilityActor", function()
   if M.enabled.distribution_capacity then powerDirty = true end
  end)
  powerSubscribed = true
 end
 refreshPower()
end

local function restore(id)
 for _, record in pairs(overrides[id] or {}) do
  if G.valid(record.object) then
   if record.member then
    record.object[record.field][record.index][record.member] = record.old
   elseif record.index then
    record.object[record.field][record.index] = record.old
   else
    record.object[record.field] = record.old
   end
  end
 end
 if id == "distribution_capacity" then powerDirty = false end
 overrides[id] = nil
 M.enabled[id] = false
 if id == "maintenance_off" then
  consumables = {}
  equipmentDirty = false
 end
end

function M.set(id, on)
 assert(M.ids[id], "Unknown maintenance or distribution setting")
 if not on then
  restore(id)
  return id == "maintenance_off" and "Normal maintenance resumed" or "Normal power limits restored"
 end
 overrides[id] = overrides[id] or {}
 M.enabled[id] = true
 local ok, err = pcall(id == "maintenance_off" and enableMaintenance or enableCapacity)
 if not ok then restore(id); error(err, 0) end
 L.write("ACTION", id .. " enabled")
 return id == "maintenance_off" and "Maintenance off. Installed supplies replenished." or "Unlimited power capacity enabled"
end

function M.tick()
 if M.enabled.distribution_capacity and powerDirty then refreshPower() end
 if M.enabled.maintenance_off then
  if equipmentDirty then refreshEquipment() end
  refill()
 end
end
return M
