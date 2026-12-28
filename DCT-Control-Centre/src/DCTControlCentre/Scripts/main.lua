local C=require("DCTConfig")
local L=require("DCTLog")
local G=require("DCTGame")
local F=require("DCTFeatures")
local UI=require("DCTUI")
local Building=require("DCTBuilding")
local Blueprints=require("DCTBlueprints")
local GroupHUD=require("DCTGroupHUD")
local alive=true
local function action(label,fn) return function()ExecuteInGameThread(function()UI.run(label,fn)end)end end
F.init()
Blueprints.ui=UI;Blueprints.hud=GroupHUD
GroupHUD.onRemove=function()UI.run('Blueprint preview',function()Blueprints.request()end)end
local function bind(code,fn)
 if code==0 then return end
 if IsKeyBindRegistered(code) then L.write("WARNING","Key "..code.." already registered; binding skipped");return end
 RegisterKeyBind(code,fn)
end
bind(C.values.menuKey,action("Menu",UI.toggle))
bind(C.values.dashboardKey,action("Overview",function()UI.page="Overview";if UI.open then UI.buildPage() else UI.show() end end))
bind(C.values.flyKey,action("Fly",function()return F.set("fly",not F.enabled.fly)end))
bind(C.values.noclipKey,action("Noclip",function()return F.set("noclip",not F.enabled.noclip)end))
bind(Key.F7,action("Blueprint preview",function()Blueprints.request()end))
RegisterKeyBind(Key.M,{ModifierKey.CONTROL,ModifierKey.SHIFT},action("Emergency stop",F.disableAll))
RegisterKeyBind(Key.LEFT_MOUSE_BUTTON,function()ExecuteInGameThread(function()local ok,err=L.try("Menu input",function()if UI.open then UI.dispatch(false)else GroupHUD.click()end end);if not ok then UI.message=err;UI.messageError=true end end)end)
RegisterKeyBind(Key.RETURN,function()ExecuteInGameThread(function()UI.dispatch(true)end)end)
local ticker=LoopInGameThreadWithDelay(250,function()
 if not alive then return end
 local ok,err=L.try("Modifier update",F.tick)
 if not ok then F.disableAll();UI.message=err;UI.messageError=true end
 if UI.open then
  local pc=G.controller()
  if not G.valid(pc) or not G.valid(UI.widget) or pc:GetFullName()~=UI.controllerId then UI.close();F.disableAll();F.waypoint=nil;F.previous=nil end
 end
end)
local dashboard=LoopInGameThreadWithDelay(C.values.refresh,function()if alive and UI.open then L.try("Dashboard",UI.refresh) end end)
local construction=LoopInGameThreadWithDelay(100,function()
 if alive then
  local ok,err=L.try("Construction controls",function()Building.inputTick(UI.open)end)
  if not ok then Building.cancel("Construction input failed");Building.enabled.sell_whole_rack=false;UI.message=err;UI.messageError=true end
  local success,failure=L.try("Blueprint controls",function()Blueprints.tick(UI.open)end)
  if not success then Blueprints.cancel("Blueprint input failed");Blueprints.set(false);UI.message=failure;UI.messageError=true end
 end
end)
local flight=LoopInGameThreadWithDelay(33,function()
 if not alive then return end
 if UI.open then UI.tickInput();return end
 if not F.enabled.fly then return end
 local ok,gs=G.solo();if not ok then return end
 local pc=G.controller()
 local up=pc:IsInputKeyDown({KeyName=FName("SpaceBar")});local down=pc:IsInputKeyDown({KeyName=FName("LeftControl")})
 if up or down then pc.Pawn:AddMovementInput({X=0,Y=0,Z=1},up and 1 or -1,false) end
end)
-- Used by development tests; the release does not execute external scripts.
DCTControlCentre={config=C,game=G,features=F,ui=UI,building=Building,blueprints=Blueprints,groupHUD=GroupHUD,cleanup=function()
 alive=false;CancelDelayedAction(ticker);CancelDelayedAction(dashboard);CancelDelayedAction(flight);CancelDelayedAction(construction);UI.close();F.cleanup()
end}
L.write("INFO","Control Centre "..C.version.." loaded. INSERT opens the native in-game menu. Modifiers are disabled.")
