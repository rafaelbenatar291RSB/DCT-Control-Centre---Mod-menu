local G=require("DCTGame")
local B=require("DCTBackup")
local L=require("DCTLog")
local Building=require("DCTBuilding")
local Blueprints=require("DCTBlueprints")
local M={enabled={},originals={},floor=0,history={},hooks={},internal=false,waypoint=nil,previous=nil}
M.ids={"infinite_money","free_build","fly","noclip","speed","fov","simulation","cable_length","splitter_stages","sell_whole_rack","maintenance_off","distribution_capacity","blueprint_groups"}
M.values={speed=1,fov=90,simulation=1,revenue=1}
local function original(id,obj,fields)
 if not M.originals[id] then
  local values={};for _,field in ipairs(fields) do values[field]=obj[field] end
  M.originals[id]={obj=obj,values=values}
 end
 return M.originals[id]
end
local function restore(id)
 local old=M.originals[id]
 if old and G.valid(old.obj) then for k,v in pairs(old.values) do old.obj[k]=v end end
 M.originals[id]=nil
end
function M.before()
 local gs,pc=G.requireSolo()
 local session=tostring(gs:GetAddress())..":"..gs:GetFullName()
 if M.session and M.session~=session then M.disableAll();M.waypoint=nil;M.previous=nil end
 M.session=session;B.ensure(gs);return gs,pc
end
function M.addMoney(value)
 local n=G.integer(value,1,1000000000000);local gs=M.before()
 assert(gs:GetCompanyMoney()<=1000000000000-n,"Balance would exceed the menu limit")
 local old=gs:GetCompanyMoney();M.internal=true
 local ok,result=pcall(function() return gs:AddMoney(n,M.finance.Other) end);M.internal=false
 assert(ok,result);assert(result and gs:GetCompanyMoney()==old+n,"Game did not accept the requested amount")
 L.write("ACTION","Added "..n.." money; balance "..gs:GetCompanyMoney());return "Added "..n.." money"
end
function M.setMoney(value)
 local n=G.integer(value,0,1000000000000);local gs=M.before()
 local old=gs:GetCompanyMoney();gs.CompanyMoney=n;gs:OnRep_CompanyMoney(old);M.floor=n
 assert(gs:GetCompanyMoney()==n,"Balance read-back failed")
 L.write("ACTION","Set balance to "..n);return "Balance set to "..n
end
function M.addTokens(value)
 local n=G.integer(value,1,1000000000000);local gs=M.before();local before=gs:GetCompanyTokens()
 gs:AddTokens(n,M.tokenSource)
 local delta=gs:GetCompanyTokens()-before
 assert(delta>0,"Token storage is full. Add storage capacity first.")
 L.write("ACTION","Added "..delta.." tokens");return "Added "..delta.." tokens (native storage limits apply)"
end
function M.level(value)
 local gs=M.before();local p=gs:GetProgression();local n=G.integer(value,1,p:GetMaxLevel())
 assert(n>=p:GetLevel(),"Level controls only advance progression")
 local levels=p.Catalog.Levels;assert(n<=#levels,"Level not in the game's catalog")
 p.XP=math.max(p:GetXP(),levels[n].XPRequired);p.Level=n;p:OnRep_Progress()
 assert(p:GetLevel()==n,"Level read-back failed")
 L.write("ACTION","Advanced company to level "..n.." using catalog XP "..p:GetXP())
 return "Level "..n.." unlocked. Facility expansion still uses normal purchases."
end
function M.nextLevel()
 local gs=G.requireSolo();local p=gs:GetProgression();assert(p:GetLevel()<p:GetMaxLevel(),"Already at maximum level")
 return M.level(p:GetLevel()+1)
end
function M.set(id,on,value)
 if id=="blueprint_groups" then return Blueprints.set(on) end
 if Building.ids[id] then return Building.set(id,on,value) end
 if not on then
  local _,pc=G.solo()
  if id=="free_build" then
   for _,entry in ipairs(M.freeBuildOriginals or {}) do if G.valid(entry.obj) then entry.obj.Cost=entry.cost end end
   M.freeBuildOriginals=nil
  elseif id=="fly" then
   local old=M.originals.fly
   if old and G.valid(old.obj) then old.obj:SetMovementMode(old.mode,0);old.obj.MaxFlySpeed=old.speed end
   M.originals.fly=nil
  elseif id=="noclip" then
   local old=M.originals.noclip
   if old and G.valid(old.obj) then old.obj:SetActorEnableCollision(old.collision) end
   M.originals.noclip=nil
  elseif id=="simulation" then
   local old=M.originals.simulation
   if old and G.valid(old.obj) then StaticFindObject("/Script/Engine.Default__GameplayStatics"):SetGlobalTimeDilation(old.obj,old.value) end
   M.originals.simulation=nil
  else restore(id) end
  M.enabled[id]=false;L.write("INFO",id.." disabled");return id.." disabled"
 end
 local gs,pc=M.before();local pawn=pc.Pawn
 if id=="infinite_money" then M.floor=gs:GetCompanyMoney()
 elseif id=="free_build" then
  if not M.freeBuildOriginals then
   local catalog=FindFirstOf("BaquBuildCatalog");assert(G.valid(catalog),"Construction catalog unavailable")
   M.freeBuildOriginals={}
   for i=1,#catalog.Entries do
    local entry=catalog.Entries[i]
    if G.valid(entry) then M.freeBuildOriginals[#M.freeBuildOriginals+1]={obj=entry,cost=entry.Cost};entry.Cost=0 end
   end
  end
 elseif id=="speed" then
  local n=G.number(value,.5,25);local mov=pawn:GetDCTMovement()
  local old=original(id,mov,{"SprintSpeed","MaxWalkSpeed"})
  mov.SprintSpeed=old.values.SprintSpeed*n;mov.MaxWalkSpeed=old.values.MaxWalkSpeed*n
  M.values.speed=n
 elseif id=="fov" then
  local n=G.number(value,60,120);local cam=pawn:GetFirstPersonCamera();original(id,cam,{"FieldOfView"});cam:SetFieldOfView(n);M.values.fov=n
 elseif id=="fly" then
  local mov=pawn:GetDCTMovement()
  if not M.originals.fly then M.originals.fly={obj=mov,mode=mov.MovementMode,speed=mov.MaxFlySpeed} end
  mov.MaxFlySpeed=900;mov:SetMovementMode(5,0)
 elseif id=="noclip" then
  if not M.originals.noclip then M.originals.noclip={obj=pawn,collision=pawn:GetActorEnableCollision()} end
  pawn:SetActorEnableCollision(false)
 elseif id=="simulation" then
  local n=G.number(value,.25,5);local lib=StaticFindObject("/Script/Engine.Default__GameplayStatics")
  if not M.originals.simulation then M.originals.simulation={obj=gs,value=lib:GetGlobalTimeDilation(gs)} end
  lib:SetGlobalTimeDilation(gs,n);M.values.simulation=n
 else error("Unknown feature: "..id) end
 M.enabled[id]=true;L.write("ACTION",id.." enabled");return id.." enabled"
end
function M.disableAll()
 for _,id in ipairs(M.ids) do if M.enabled[id] then M.set(id,false) end end
 M.values.revenue=1;return "All active modifications disabled; original movement and camera values restored"
end
function M.savePosition()
 local _,pc=G.requireSolo();local v=pc.Pawn:K2_GetActorLocation();local r=pc.Pawn:K2_GetActorRotation()
 M.waypoint={pos={X=v.X,Y=v.Y,Z=v.Z},rot={Pitch=r.Pitch,Yaw=r.Yaw,Roll=r.Roll}}
 return "Waypoint saved for this facility"
end
function M.teleport(back)
 local _,pc=M.before();local target=back and M.previous or M.waypoint;assert(target,"Save a position first")
 local v=pc.Pawn:K2_GetActorLocation();local r=pc.Pawn:K2_GetActorRotation()
 local current={pos={X=v.X,Y=v.Y,Z=v.Z},rot={Pitch=r.Pitch,Yaw=r.Yaw,Roll=r.Roll}}
 assert(pc.Pawn:K2_TeleportTo(target.pos,target.rot),"Game rejected this teleport location")
 M.previous=current
 return "Teleported to saved position"
end
function M.scan()
 local s=G.snapshot();assert(s,"Load a facility first")
 local issues={}
 if s.demand>s.power then issues[#issues+1]="HIGH: Power demand "..string.format("%.2f",s.demand).." kW exceeds "..string.format("%.2f",s.power).." kW capacity." end
 if s.heat>s.cooling then issues[#issues+1]="HIGH: Heat load exceeds installed cooling capacity." end
 if s.throttled>0 then issues[#issues+1]="WARNING: "..s.throttled.." racks are throttled. Inspect their power, cooling and connections." end
 if s.running<s.racks then issues[#issues+1]="INFO: "..(s.racks-s.running).." racks are not running." end
 if #issues==0 then issues[1]="No issues detected in the aggregate power, cooling and rack metrics." end
 issues[#issues+1]="Scope: aggregate native metrics. Individual cables, water loops and network bottlenecks are not yet inspected."
 M.issues=issues;L.write("SCAN",table.concat(issues," "));return "Infrastructure scan complete"
end
function M.activeCount() local n=0;for _,v in pairs(M.enabled) do if v then n=n+1 end end;if M.values.revenue~=1 then n=n+1 end;return n end
function M.tick()
 local ok,gs=G.solo()
 if not ok then
  if M.activeCount()>0 then M.disableAll();L.write("INFO","Modifiers stopped because the solo session ended") end
  return
 end
 local session=tostring(gs:GetAddress())..":"..gs:GetFullName()
 if M.session and M.session~=session then
  M.disableAll();M.waypoint=nil;M.previous=nil;M.session=session;return
 end
 if M.enabled.infinite_money then
  local balance=gs:GetCompanyMoney()
  if balance<M.floor then M.internal=true;gs:AddMoney(M.floor-balance,M.finance.Other);M.internal=false
  else M.floor=balance end
 end
 Building.tick()
end
function M.init()
 Building.init(M.enabled,M.before)
 Blueprints.init(M.enabled,M.before)
 M.finance={};for _,n in ipairs({"Products","InvestorBonus","Sales","Power","Cooling","Hardware","Construction","Location","Other","Staff","Platform","Marketing","Supplies","Mining","Cloud"}) do
  M.finance[n]=G.enum("/Script/AITycoon.EDCTFinanceCategory",n)
 end
 M.tokenSource=G.enum("/Script/AITycoon.EDCTTokenSource","Bonus")
end
function M.cleanup()
 M.disableAll()
 Blueprints.cleanup()
 for _,h in ipairs(M.hooks) do UnregisterHook(h[1],h[2],h[3]) end
 M.hooks={}
end
return M
