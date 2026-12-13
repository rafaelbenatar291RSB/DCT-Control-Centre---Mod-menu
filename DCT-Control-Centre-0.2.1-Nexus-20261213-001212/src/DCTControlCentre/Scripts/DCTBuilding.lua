-- Verified against the game's reflected DCTHardwareCatalog, DCTCableSettings,
-- DCTHardwareModule and BaquBuilderComponent interfaces. No native offsets.
local G=require("DCTGame")
local B=require("DCTBackup")
local L=require("DCTLog")
local M={ids={cable_length=true,splitter_stages=true,sell_whole_rack=true,maintenance_off=true},originals={},values={cable_length=100,splitter_stages=32},modes={},enabled={},message="Whole-rack selling is disabled."}
-- Finite limits prevent NaN/overflow and pathological traversal depths.
M.unlimitedLengthCm=1000000000 -- 10,000 km, beyond any normal facility.
M.unlimitedStages=256
function M.init(enabled,before) M.enabled=enabled;M.before=before end
local function remember(id,obj,field,value)
 assert(G.valid(obj),"The game's "..field.." settings are unavailable")
 M.originals[id]=M.originals[id] or {}
 local records=M.originals[id]
 local found=false
 for _,r in ipairs(records) do if G.same(r.obj,obj) and r.field==field then found=true;break end end
 if not found then records[#records+1]={obj=obj,field=field,value=obj[field]} end
 obj[field]=value
 local actual=obj[field]
 assert(type(value)=="number" and math.abs(actual-value)<=math.max(1,math.abs(value))*0.000001 or actual==value,"Game rejected the "..field.." value")
end
function M.settings() return StaticFindObject("/Script/AITycoon.Default__DCTCableSettings") end
function M.manager()
 local pc=G.controller();assert(G.valid(pc),"Player is not ready")
 for _,manager in ipairs(FindAllOf("BaquBuildManager") or {}) do
  if G.valid(manager) and G.same(manager:GetWorld(),pc:GetWorld()) then return manager end
 end
 error("Native build registry is unavailable")
end
function M.catalog()
 local gs=G.state();assert(gs,"Load a facility first")
 local c=gs:GetInfrastructure().HardwareCatalog;assert(G.valid(c),"Hardware catalog unavailable");return c
end
function M.read()
 local c=M.catalog();local s=M.settings();assert(G.valid(s),"Cable settings unavailable")
 return {lengthMetres=c.MaxCableLength/100,stages=s.MaxSplitterStages}
end
function M.cancel(reason)
 if M.job then
  M.message=(reason or "Sale cancelled")..". Already sold components remain sold."
  L.write("WARNING",M.message);M.job=nil
 end
 M.hold=nil
end
function M.set(id,on,value)
 assert(M.ids[id],"Unknown construction feature")
 if not on then
  if id=="sell_whole_rack" then M.cancel("Whole-rack selling disabled") end
  for _,r in ipairs(M.originals[id] or {}) do if G.valid(r.obj) then r.obj[r.field]=r.value end end
  M.originals[id]=nil;M.enabled[id]=false;M.modes[id]=nil
  L.write("INFO",id.." disabled; original limits restored")
  return "Original "..(id=="cable_length" and "cable length" or id=="splitter_stages" and "chain depth" or id=="maintenance_off" and "maintenance settings" or "rack-selling behaviour").." restored"
 end
 M.before()
 local ok,err=pcall(function()
 if id=="cable_length" then
  local n=value=="unlimited" and M.unlimitedLengthCm or G.number(value,1,1000000)*100
  -- Capture the active simulation catalog, plus other loaded catalog instances.
  local active=M.catalog();remember(id,active,"MaxCableLength",n)
  for _,c in ipairs(FindAllOf("DCTHardwareCatalog") or {}) do if G.valid(c) and not G.same(c,active) then remember(id,c,"MaxCableLength",n) end end
  M.modes[id]=value=="unlimited" and "unlimited" or "custom"
  if value~="unlimited" then M.values[id]=n/100 end
 elseif id=="splitter_stages" then
  local n=value=="unlimited" and M.unlimitedStages or G.integer(value,1,M.unlimitedStages)
  remember(id,M.settings(),"MaxSplitterStages",n)
  M.modes[id]=value=="unlimited" and "unlimited" or "custom"
  if value~="unlimited" then M.values[id]=n end
 elseif id=="maintenance_off" then
  local settings=StaticFindObject("/Script/AITycoon.Default__DCTBreakdownSettings")
  assert(G.valid(settings),"Breakdown settings unavailable")
  local objects={settings}
  for _,obj in ipairs(FindAllOf("DCTBreakdownSettings") or {}) do if G.valid(obj) and not G.same(obj,settings) then objects[#objects+1]=obj end end
  for _,obj in ipairs(objects) do
   for _,field in ipairs({"bEnabled","bRackOutages","bRackAirFilters","bDriveFailures","bCableDamage"}) do remember(id,obj,field,false) end
   for _,field in ipairs({"RackFilterMeanMinutes","RackLoopMeanMinutes"}) do remember(id,obj,field,1000000000) end
  end
 else
  M.message="Aim at the rack frame and hold X for the normal sell duration. Native refunds apply."
  M.latched=true -- Require release before starting the first sale.
 end
 end)
 if not ok then M.set(id,false);error(err,0) end
 M.enabled[id]=true;L.write("ACTION",id.." enabled ("..tostring(value or "hold X")..")")
 return id=="sell_whole_rack" and M.message or id=="maintenance_off" and "Maintenance off: new breakdowns, rack outages, drive and cable failures disabled" or "Construction limit updated; reset restores the native value"
end
local function liveActor(actor)
 return G.valid(actor) and actor:IsA("/Script/Engine.Actor") and not actor:IsActorBeingDestroyed()
end
M.liveActor=liveActor
local function slotCount(rack)
 local count=0
 for i=1,#rack.Slots do local id=rack.Slots[i]:ToString();if id~="None" and id~="" then count=count+1 end end
 return count
end
function M.modules(rack)
 local result={};local manager=M.manager()
 for _,part in ipairs(FindAllOf("DCTHardwareModule") or {}) do
  if liveActor(part) and G.same(part:GetRack(),rack) and manager:IsRegistered(part) then result[#result+1]=part end
 end
 return result
end
function M.contents(rack)
 local modules=M.modules(rack)
 assert(slotCount(rack)==#modules,"Installed slots could not be matched safely to hardware actors; nothing was sold")
 return modules
end
function M.beginSale(rack)
 assert(M.enabled.sell_whole_rack,"Whole-rack selling is disabled")
 assert(not M.job,"A rack sale is already in progress")
 local gs,pc=M.before()
 assert(liveActor(rack) and rack:IsA("/Script/AITycoon.DCTServerRack"),"Aim at a valid rack frame")
 assert(G.same(rack:GetWorld(),pc:GetWorld()),"The rack belongs to another facility")
 assert(G.valid(pc.Builder),"Native builder unavailable")
 local manager=M.manager();assert(manager:IsRegistered(rack),"The rack is already being removed")
 local modules=M.contents(rack)
 -- Take a new verified on-disk backup before each destructive batch.
 B.create()
 M.job={rack=rack,modules=modules,index=1,sold=0,refund=0,session=gs:GetFullName(),pc=pc,manager=manager}
 M.latched=true;M.hold=nil
 M.message="Selling rack contents ("..#modules.." components)..."
 L.write("ACTION","Started native whole-rack sale: "..rack:GetFullName().."; "..#modules.." components")
 return M.message
end
function M.step()
 local job=M.job;if not job then return end
 local gs,pc=G.requireSolo()
 assert(gs:GetFullName()==job.session and G.same(pc,job.pc),"Facility changed during the rack sale")
 local rack=job.rack
 assert(liveActor(rack),"Rack was removed or changed before this batch completed")
 local part=job.modules[job.index]
 if part then
  assert(liveActor(part) and G.same(part:GetRack(),rack),"A component moved or changed; batch stopped")
  local balance=gs:GetCompanyMoney()
  pc.Builder:ServerRequestRemove(part)
  assert(not job.manager:IsRegistered(part),"Game rejected component removal; remaining items were preserved")
  job.refund=job.refund+(gs:GetCompanyMoney()-balance);job.sold=job.sold+1;job.index=job.index+1
  M.message="Sold "..job.sold.." / "..#job.modules.." components; rack follows."
  return
 end
 assert(slotCount(rack)==0 and #M.modules(rack)==0,"Rack still contains hardware; rack removal cancelled")
 local balance=gs:GetCompanyMoney();pc.Builder:ServerRequestRemove(rack)
 assert(not job.manager:IsRegistered(rack),"Game rejected rack removal; already sold components remain sold")
 job.refund=job.refund+(gs:GetCompanyMoney()-balance)
 M.message="Sold entire rack and "..job.sold.." components. Native refund: $"..string.format("%.0f",job.refund)
 L.write("ACTION",M.message);M.receipt={components=job.sold,refund=job.refund};M.job=nil
end
function M.aimedActor(pc)
 local settings=StaticFindObject("/Script/AITycoon.Default__DCTBuildActionSettings")
 assert(G.valid(settings),"Sell interaction settings unavailable")
 local camera=pc.PlayerCameraManager
 local start=camera:GetCameraLocation()
 local mathlib=StaticFindObject("/Script/Engine.Default__KismetMathLibrary")
 local forward=mathlib:GetForwardVector(camera:GetCameraRotation())
 local reach=settings.LookReach
 local finish={X=start.X+forward.X*reach,Y=start.Y+forward.Y*reach,Z=start.Z+forward.Z*reach}
 local hit={};local invisible={R=0,G=0,B=0,A=0}
 -- This build's interaction channel is ETraceTypeQuery 2. Query 0 hits room
 -- geometry and misses rack meshes, even when the native look hint selects one.
 local found=StaticFindObject("/Script/Engine.Default__KismetSystemLibrary"):LineTraceSingle(pc.Pawn,start,finish,2,false,{pc.Pawn},0,hit,true,invisible,invisible,0)
 if not found then return nil end
 local actor=hit.HitObjectHandle.ReferenceObject:Get()
 if G.valid(actor) and actor:IsA("/Script/Engine.ActorComponent") then actor=actor:GetOwner() end
 if liveActor(actor) then return actor end
 return nil
end
function M.aimedRack(pc)
 local actor=M.aimedActor(pc)
 if actor and actor:IsA("/Script/AITycoon.DCTServerRack") then return actor end
end
function M.inputTick(menuOpen)
 if not M.enabled.sell_whole_rack then return end
 local ok=G.solo()
 if not ok then M.cancel("Solo session ended");return end
 local pc=G.controller()
 if menuOpen or pc.bShowMouseCursor then M.cancel("Rack sale stopped while a menu is open");return end
 if M.job then
  local success,err=L.try("Whole-rack sale",M.step)
  if not success then M.cancel(tostring(err):match("^[^\n]+")) end
  return
 end
 local held=pc:GetInputKeyTimeDown({KeyName=FName("X")})
 if held<=0 then M.latched=false;M.hold=nil;return end
 if M.latched then return end
 local target=M.aimedRack(pc)
 if not target then M.hold=nil;return end
 if not M.hold or not G.same(M.hold.rack,target) or held<M.hold.start then M.hold={rack=target,start=held};return end
 local settings=StaticFindObject("/Script/AITycoon.Default__DCTBuildActionSettings")
 if held-M.hold.start>=settings.SellHoldSeconds+.1 then
  M.latched=true
  local success,err=L.try("Start whole-rack sale",function()M.beginSale(target)end)
  if not success then M.message=tostring(err):match("^[^\n]+") end
 end
end
return M
