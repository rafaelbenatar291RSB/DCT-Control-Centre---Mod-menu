local C=require("DCTConfig")
local G=require("DCTGame")
local F=require("DCTFeatures")
local B=require("DCTBackup")
local L=require("DCTLog")
local Building=require("DCTBuilding")
local Blueprints=require("DCTBlueprints")
local M={open=false,page="Overview",buttons={},updates={},serial=0,history={},message="All gameplay modifications start disabled.",messageError=false}
local W,H=1120,748
function M.fitGeometry(viewport,dpi,requested,position)
 local scale=math.max(.1,math.min(requested,(viewport.X-32)/(W*dpi),(viewport.Y-32)/(H*dpi)))
 local hw,hh=W*dpi*scale/2,H*dpi*scale/2
 return {scale=scale,X=math.max(hw+16,math.min(viewport.X-hw-16,position.X)),Y=math.max(hh+16,math.min(viewport.Y-hh-16,position.Y))}
end
function M.applyViewport()
 local v=M.layout:GetViewportSize(M.pc);local dpi=M.layout:GetViewportScale(M.pc)
 local fit=M.fitGeometry(v,dpi,C.values.scale,M.position)
 M.displayScale=fit.scale;M.position={X=fit.X,Y=fit.Y}
 M.widget:SetPositionInViewport(M.position,true);M.canvas:SetRenderScale({X=fit.scale,Y=fit.scale})
end
local P={bg="0B0F14",side="111820",card="18212C",line="263445",accent="2563EB",cyan="06B6D4",green="22C55E",yellow="F59E0B",red="EF4444",white="F8FAFC",muted="94A3B8"}
local function color(hex,a)
 local function lin(s) local n=tonumber(s,16)/255;return n<=.04045 and n/12.92 or ((n+.055)/1.055)^2.4 end
 return {R=lin(hex:sub(1,2)),G=lin(hex:sub(3,4)),B=lin(hex:sub(5,6)),A=a or 1}
end
local function slate(hex) return {SpecifiedColor=color(hex),ColorUseRule=0} end
function M.new(class)
 M.serial=M.serial+1
 return StaticConstructObject(StaticFindObject("/Script/UMG."..class),M.tree,FName("DCTCC_"..M.serial))
end
local function place(parent,obj,x,y,w,h)
 local slot=parent:AddChildToCanvas(obj);slot:SetPosition({X=x,Y=y});slot:SetSize({X=w,Y=h});return slot
end
function M.rect(parent,x,y,w,h,hex)
 local b=M.new("Border");b:SetBrushColor(color(hex));b:SetPadding({Left=0,Top=0,Right=0,Bottom=0});b:SetVisibility(4)
 place(parent,b,x,y,w,h);return b
end
function M.text(parent,text,x,y,w,h,size,hex,bold)
 local t=M.new("TextBlock");t:SetText(FText(tostring(text)));t:SetColorAndOpacity(slate(hex or P.white));t:SetVisibility(4)
 local font=t.Font;font.Size=size or 14;font.TypefaceFontName=FName(bold and "Bold" or "Regular");t:SetFont(font)
 t:SetAutoWrapText(true);place(parent,t,x,y,w,h);return t
end
function M.singleLine(obj,fullText)
 obj:SetAutoWrapText(false);obj:SetTextOverflowPolicy(1);obj:SetClipping(1)
 if fullText then obj:SetToolTipText(FText(tostring(fullText)))end
 return obj
end
function M.button(parent,label,x,y,w,h,fn,kind,tip)
 local b=M.new("Button");local bg=kind=="primary" and P.accent or kind=="danger" and "3E1820" or P.card
 b:SetBackgroundColor({R=1,G=1,B=1,A=1})
 local style=b.WidgetStyle
 for _,name in ipairs({"Normal","Hovered","Pressed"}) do
  local brush=style[name];brush.TintColor.SpecifiedColor=color(name=="Normal" and bg or name=="Hovered" and "30445E" or "253850")
  brush.DrawAs=1
 end
 b:SetStyle(style)
 local t=M.new("TextBlock");t:SetText(FText(label));t:SetFontSize(13);t:SetColorAndOpacity(slate(P.white));b:SetContent(t)
 place(parent,b,x,y,w,h)
 if tip then b:SetToolTipText(FText(tip)) end
 M.buttons[#M.buttons+1]={obj=b,fn=fn,label=t}
 return b,t
end
function M.input(parent,value,x,y,w,h)
 local e=M.new("EditableTextBox");e:SetText(FText(tostring(value)))
 local style=e.WidgetStyle;style.TextStyle.Font.Size=15;style.TextStyle.Font.TypefaceFontName=FName("Regular")
 style.ForegroundColor.SpecifiedColor=color(P.white);style.FocusedForegroundColor.SpecifiedColor=color(P.white)
 for _,name in ipairs({"BackgroundImageNormal","BackgroundImageHovered","BackgroundImageFocused"}) do
  style[name].TintColor.SpecifiedColor=color(P.side)
 end
 e.SelectAllTextWhenFocused=true
 e:SetForegroundColor(color(P.white));place(parent,e,x,y,w,h);return e
end
local function fmt(n) local s=string.format("%.0f",n or 0);return s:reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","") end
local function number(n) return string.format("%.2f",n or 0) end
function M.run(label,fn)
 local ok,result=L.try(label,fn);M.messageError=not ok
 M.message=ok and tostring(result or (label.." complete")) or tostring(result):match("^[^\n]+")
 if G.valid(M.status) then M.status:SetText(FText(M.message));M.status:SetToolTipText(FText(M.message));M.status:SetColorAndOpacity(slate(ok and P.green or P.red)) end
 if M.open then M.refresh() end
end
function M.confirm(title,description,fn)
 if G.valid(M.modal) then M.modal:RemoveFromParent() end
 M.modal=M.new("CanvasPanel");place(M.canvas,M.modal,0,0,W,H)
 M.rect(M.modal,0,0,W,H,"080B10")
 M.rect(M.modal,280,230,560,250,P.line);M.rect(M.modal,281,231,558,248,P.card)
 M.text(M.modal,title,310,257,500,38,23,P.white,true)
 M.text(M.modal,description,310,310,500,70,14,P.muted)
 M.button(M.modal,"Cancel",310,412,190,40,function() M.modal:RemoveFromParent();M.modal=nil;M.buildPage() end)
 M.button(M.modal,"Confirm",520,412,290,40,function() M.modal:RemoveFromParent();M.modal=nil;M.buildPage();M.run(title,fn) end,"primary")
end
local function card(title,x,y,w,h)
 M.rect(M.content,x,y,w,h,P.card)
 M.text(M.content,title,x+20,y+18,w-40,24,14,P.muted)
end
local function live(label,x,y,w,valueFn,hint,accent)
 card(label,x,y,w,118)
 local t=M.singleLine(M.text(M.content,"--",x+20,y+47,w-40,44,26,accent or P.white,true))
 M.singleLine(M.text(M.content,hint or "Native game data",x+20,y+95,w-40,18,11,P.muted),hint)
 M.updates[#M.updates+1]=function(s)
  local value=s and valueFn(s)or "Unavailable";t:SetText(FText(value));t:SetToolTipText(FText(value));t:SetFontSize(26);t:ForceLayoutPrepass()
  local width=t:GetDesiredSize().X
  if width>w-40 then t:SetFontSize(math.max(16,math.floor(26*(w-40)/width)))end
 end
end
local function toggle(label,desc,id,y,experimental)
 M.rect(M.content,0,y,824,86,P.card)
 M.text(M.content,label,20,y+10,570,26,16,P.white,true)
 M.text(M.content,desc,20,y+40,615,42,12,P.muted)
 local _,t=M.button(M.content,F.enabled[id] and "Enabled" or "Disabled",682,y+24,120,38,function()
  M.run(label,function() return F.set(id,not F.enabled[id]) end)
 end,nil,experimental and "Experimental integration" or desc)
 M.updates[#M.updates+1]=function() t:SetText(FText(F.enabled[id] and "ON  /  Enabled" or "OFF / Disabled")) end
end
local function overview()
 live("COMPANY BALANCE",0,0,264,function(s)return "$"..fmt(s.money) end,"Spendable native currency",P.green)
 live("COMPANY LEVEL",280,0,264,function(s)return tostring(s.level).." / "..s.maxLevel end,"From the progression catalog")
 live("RUNNING RACKS",560,0,264,function(s)return s.running.." / "..s.racks end,"Live infrastructure status",P.cyan)
 card("FACILITY CAPACITY",0,138,540,211)
 local power=M.text(M.content,"--",20,185,500,27,17,P.white)
 local cool=M.text(M.content,"--",20,257,500,27,17,P.white)
 local pb=M.new("ProgressBar");pb:SetFillColorAndOpacity(color(P.accent));place(M.content,pb,20,223,500,8)
 local cb=M.new("ProgressBar");cb:SetFillColorAndOpacity(color(P.cyan));place(M.content,cb,20,295,500,8)
 M.updates[#M.updates+1]=function(s)
  if not s then return end
  power:SetText(FText("Power       "..number(s.demand).." / "..number(s.power).." kW"))
  cool:SetText(FText("Cooling    "..number(s.heat).." / "..number(s.cooling).." kW"))
  pb:SetPercent(s.power>0 and math.min(1,s.demand/s.power) or 0)
  cb:SetPercent(s.cooling>0 and math.min(1,s.heat/s.cooling) or 0)
 end
 card("QUICK ACTIONS",560,138,264,211)
 M.button(M.content,"+ $100,000",580,184,224,40,function()M.run("Add money",function()return F.addMoney(100000)end)end,"primary")
 M.button(M.content,"Advance one level",580,234,224,40,function()M.confirm("Advance company level?","This changes saved progression and unlocks. A save backup is created first.",F.nextLevel)end) 
 M.button(M.content,"Scan infrastructure",580,284,224,40,function()M.run("Scan",F.scan);M.page="Infrastructure";M.buildPage()end)
 card("LIVE FINANCIAL SNAPSHOT",0,369,540,150)
 local txt=M.text(M.content,"Waiting for game data",20,415,500,90,16,P.white)
 M.updates[#M.updates+1]=function(s) if s then txt:SetText(FText("Revenue    $"..number(s.revenue*60).." / min\nExpenses   $"..number(s.cost*60).." / min\nNet profit    $"..number(s.net*60).." / min")) end end
 card("SESSION",560,369,264,150)
 local session=M.text(M.content,"--",580,415,224,90,14,P.muted)
 M.updates[#M.updates+1]=function(s)
  local ok,msg=G.solo();session:SetText(FText((ok and "SOLO HOST / Controls ready" or tostring(msg)).."\n"..F.activeCount().." active modifications\n"..B.count.." verified backup copies"))
 end
end
local function economy()
 live("CURRENT BALANCE",0,0,400,function(s)return "$"..fmt(s.money) end,"Money changes persist when you save.",P.green)
 live("STORED TOKENS",424,0,400,function(s)return fmt(s.tokens) end,"Native storage capacity applies.",P.cyan)
 card("MONEY EDITOR",0,138,824,181)
 local input=M.input(M.content,"100000",20,184,380,42)
 M.button(M.content,"Add money",420,184,182,42,function()M.run("Add money",function()return F.addMoney(input:GetText():ToString())end)end,"primary")
 M.button(M.content,"Set balance",622,184,182,42,function() local value=input:GetText():ToString();M.confirm("Set exact balance?","The current balance will be replaced. This persists in saves. A backup is created first.",function()return F.setMoney(value)end)end)
 for i,n in ipairs({10000,100000,1000000,10000000,100000000,1000000000}) do
  local labels={"+ 10K","+ 100K","+ 1M","+ 10M","+ 100M","+ 1B"}
  M.button(M.content,labels[i],20+(i-1)*132,249,124,40,function()M.run("Add money",function()return F.addMoney(n)end)end)
 end
 toggle("Infinite money","Maintains your highest balance; spending is replenished every 250 ms.","infinite_money",339)
 card("ADD TOKENS",0,437,824,83)
 local tokens=M.input(M.content,"10000",218,457,285,40)
 M.button(M.content,"Add to storage",523,457,280,40,function()M.run("Add tokens",function()return F.addTokens(tokens:GetText():ToString())end)end,"primary")
end
local function progression()
 live("COMPANY LEVEL",0,0,400,function(s)return tostring(s.level).." / "..s.maxLevel end,"Live company progression")
 live("TOTAL XP",424,0,400,function(s)return fmt(s.xp) end,"Thresholds come from the installed game.",P.cyan)
 card("ADVANCE YOUR COMPANY",0,138,824,175)
 local level=M.input(M.content,"4",20,188,180,42)
 M.button(M.content,"Advance to level",220,188,265,42,function()local v=level:GetText():ToString();M.confirm("Advance progression?","Updates the company level and its catalog XP threshold. Saved changes cannot be undone by disabling the menu.",function()return F.level(v)end)end,"primary")
 M.button(M.content,"Next level",505,188,299,42,function()M.confirm("Advance one level?","A backup is created before changing company progression.",F.nextLevel)end)
 M.text(M.content,"Level controls advance progression. Facility expansions and their normal costs stay under your control.",20,254,775,45,13,P.muted)
 card("INSTALLED PROGRESSION CATALOG",0,333,824,186)
 local gs=G.state()
 if gs then local rows=gs:GetProgression().Catalog.Levels
  for i=1,math.min(#rows,12) do
   local col=i>6 and 1 or 0;local row=(i-1)%6
   M.text(M.content,string.format("%02d   %s",i,rows[i].Title:ToString()),20+col*405,377+row*21,230,22,12,P.white)
   M.text(M.content,fmt(rows[i].XPRequired).." XP",265+col*405,377+row*21,120,22,12,P.muted)
  end
 end
end
local function player()
 toggle("Fly mode","Experimental. Uses native flying movement. Space rises; Ctrl descends. F9 toggles.","fly",0,true)
 toggle("Noclip","Experimental. Disables player collision. Enable fly mode before passing through floors.","noclip",94,true)
 card("MOVEMENT SPEED",0,188,824,103)
 for i,n in ipairs({.5,1,2,5,10,25}) do M.button(M.content,n.."x",20+(i-1)*132,235,124,36,function()M.run("Speed",function()if n==1 then return F.set("speed",false) else return F.set("speed",true,n) end end)end) end
 card("CAMERA FIELD OF VIEW",0,310,824,101)
 local fov=M.input(M.content,"90",280,343,200,40)
 M.button(M.content,"Apply FOV",500,343,170,40,function()M.run("Camera FOV",function()return F.set("fov",true,fov:GetText():ToString())end)end)
 M.button(M.content,"Reset",690,343,114,40,function()M.run("Reset FOV",function()return F.set("fov",false)end)end)
 card("FACILITY WAYPOINT",0,430,824,90)
 M.button(M.content,"Save position",20,480,245,32,function()M.run("Waypoint",F.savePosition)end)
 M.button(M.content,"Teleport",285,480,245,32,function()M.run("Teleport",function()return F.teleport(false)end)end)
 M.button(M.content,"Return",550,480,254,32,function()M.run("Return",function()return F.teleport(true)end)end)
end
local function infrastructure()
 live("POWER DEMAND",0,0,264,function(s)return number(s.demand).." kW" end,"Capacity: native electrical simulation",P.accent)
 live("HEAT LOAD",280,0,264,function(s)return number(s.heat).." kW" end,"Capacity: native cooling simulation",P.cyan)
 live("THROTTLED RACKS",560,0,264,function(s)return tostring(s.throttled) end,"Measured by the game",P.yellow)
 toggle("Unlimited power capacity","Boost generators, substations, transformers, UPS and PSUs. Includes shared splitter tiers.","distribution_capacity",138)
 card("INFRASTRUCTURE SCANNER",0,240,824,280)
 M.button(M.content,"Run scan",615,256,190,38,function()M.run("Infrastructure scan",F.scan);M.buildPage()end,"primary")
 local issues=F.issues or {"Run a scan to inspect the current facility.","This version reads aggregate power, cooling and rack metrics.","Individual network and water connections require further integration."}
 local scroll=M.new("ScrollBox");place(M.content,scroll,20,314,784,186)
 for _,issue in ipairs(issues)do
  local text=M.new("TextBlock");text:SetText(FText(issue.."\n\n"));text:SetFontSize(15);text:SetAutoWrapText(true)
  text:SetColorAndOpacity(slate(issue:find("HIGH")and P.yellow or P.muted));scroll:AddChild(text)
 end
end
local function world()
 card("SIMULATION SPEED",0,0,824,180)
 M.text(M.content,"Experimental / Uses Unreal global time dilation. Start small on large facilities.",20,52,780,48,14,P.muted)
 for i,n in ipairs({.25,.5,1,2,5}) do M.button(M.content,n.."x",20+(i-1)*158,116,146,40,function()M.run("Simulation speed",function()if n==1 then return F.set("simulation",false) else return F.set("simulation",true,n) end end)end) end
 card("RESET ALL MODIFICATIONS",0,202,824,161)
 M.text(M.content,"Restores original player speed, collision, flying movement, FOV and simulation speed. Money and progression already granted remain in your save.",20,248,780,60,14,P.muted)
 M.button(M.content,"Disable all modifications",20,310,784,36,function()M.run("Emergency stop",F.disableAll)end,"danger")
end
local function equipment()
 card("EQUIPMENT CATALOG",0,0,824,88)
 M.text(M.content,"Browse the game's registered construction items. Place through the native builder; normal unlock and placement rules apply.",20,43,780,44,13,P.muted)
 local search=M.input(M.content,"",0,104,824,38);search:SetHintText(FText("Search equipment names or categories..."))
 toggle("Free construction purchases","Temporarily sets catalog construction costs to zero. Restores every original cost when disabled.","free_build",160)
 local scroll=M.new("ScrollBox");place(M.content,scroll,0,256,824,264)
 local catalog=FindFirstOf("BaquBuildCatalog");local entries={}
 if G.valid(catalog) then
  for i=1,#catalog.Entries do local e=catalog.Entries[i];if G.valid(e) then entries[#entries+1]=e end end
 end
 table.sort(entries,function(a,b)return a.DisplayName:ToString()<b.DisplayName:ToString()end)
 local last=nil
 M.updates[#M.updates+1]=function()
  local q=search:GetText():ToString():lower();if q==last then return end;last=q;scroll:ClearChildren()
  -- Drop only the old equipment row handlers; preserve the surrounding controls.
  for i=#M.buttons,1,-1 do if M.buttons[i].equipment then table.remove(M.buttons,i) end end
  for _,entry in ipairs(entries) do
   local name=entry.DisplayName:ToString();local category=entry.MenuCategory:ToString()
   if (name.." "..category):lower():find(q,1,true) then
    local row=M.new("CanvasPanel");row:SetVisibility(0)
    local size=M.new("SizeBox");size:SetHeightOverride(66);size:SetContent(row);scroll:AddChild(size)
    M.rect(row,0,0,800,58,P.card)
    M.singleLine(M.text(row,name,14,8,600,24,14,P.white,true),name)
    local details=category.."  /  $"..fmt(entry.Cost)
    M.singleLine(M.text(row,details,14,33,600,22,11,P.muted),details)
    M.button(row,"Place",640,10,140,38,function()
     M.run("Place equipment",function()
      local _,pc=F.before();assert(G.valid(entry),"Equipment is no longer available")
      M.close();assert(pc.Builder:BeginPlacement(entry,nil,0,false),"Game rejected this placement session")
      return "Place "..name.." with the native builder. Escape cancels."
     end)
    end)
    M.buttons[#M.buttons].equipment=true
   end
  end
 end
end
local function saves()
 card("SAVE PROTECTION",0,0,824,220)
 M.text(M.content,"Backups are copied and verified before the first gameplay change in each loaded facility. Originals are never overwritten by the backup system.",20,51,780,70,16,P.white)
 M.text(M.content,"Copies reflect the most recent on-disk save. Save in the game first to capture recent building work.",20,128,780,42,13,P.muted)
 M.button(M.content,"Create verified backups now",20,174,784,36,function()M.run("Save backup",function()return B.create().." save files backed up and verified"end)end,"primary")
 card("BACKUP LOCATION",0,240,824,150)
 M.text(M.content,C.root.."/backups",20,286,780,78,13,P.muted)
 card("RESTORE",0,410,824,110)
 M.text(M.content,"Close the game before restoring. Use Restore-Backup.ps1; it creates another backup and asks for confirmation before replacing a save.",20,454,780,55,14,P.white)
end
local function compatibility()
 card("COMPATIBILITY & FEATURE ROADMAP",0,0,824,102)
 M.text(M.content,"Supported Steam build "..G.expectedBuild.." / UE4SS 4.0.0\nOnly integrations with verified game names can change gameplay.",20,45,780,52,14,P.muted)
 local search=M.input(M.content,"",0,122,824,40)
 search:SetHintText(FText("Search planned features, e.g. power, cooling, blueprints..."))
 local scroll=M.new("ScrollBox");place(M.content,scroll,0,182,824,338)
 local last=nil
 M.updates[#M.updates+1]=function()
  local q=search:GetText():ToString():lower();if q==last then return end;last=q;scroll:ClearChildren()
  for _,feature in ipairs(require("DCTRoadmap")) do
   if q=="" or feature:lower():find(q,1,true) then
    local box=M.new("TextBlock");box:SetFontSize(13);box:SetColorAndOpacity(slate(P.muted));box:SetAutoWrapText(true)
    box:SetText(FText(feature.."  /  UNAVAILABLE\nRuntime integration has not been implemented and tested.\n"));scroll:AddChild(box)
   end
  end
 end
end
local function diagnostics()
 card("RUNTIME LOG",0,0,824,520)
 local scroll=M.new("ScrollBox");place(M.content,scroll,20,54,784,446)
 for i=1,math.min(#L.entries,60) do
  local t=M.new("TextBlock");t:SetFontSize(12);t:SetColorAndOpacity(slate(L.entries[i]:find("ERROR",1,true) and P.red or P.muted));t:SetAutoWrapText(true);t:SetText(FText(L.entries[i].."\n"));scroll:AddChild(t)
 end
end
local function settings()
 card("INTERFACE",0,0,824,170)
 M.text(M.content,"Scale",20,53,200,30,15,P.white)
 for i,n in ipairs({.8,1,1.15}) do M.button(M.content,math.floor(n*100).."%",240+(i-1)*180,47,160,38,function()C.values.scale=n;C.save();M.close();M.show()end) end
 M.text(M.content,"Dashboard refresh: 1 second. No equipment scans run each frame.",20,110,780,35,14,P.muted)
 card("KEYBOARD SHORTCUTS",0,190,824,175)
 M.text(M.content,"INSERT   Open / close menu\nF7 / F8    Blueprint preview / Overview\nF9            Toggle flying\nF10          Toggle noclip\nCtrl + Shift + M   Disable all modifications",20,235,780,126,15,P.white)
 card("CUSTOMISE KEYS",0,385,824,135)
 M.text(M.content,"Edit settings.ini in the mod folder while the game is closed. Keys use Windows virtual key codes. Set a key to 0 to disable it. Changes apply on restart.\nGameplay toggles are never restored automatically on launch.",20,430,780,74,14,P.muted)
end
local function construction()
 local function limitCard(title,id,y,default,description)
  card(title,0,y,824,150)
  local state=M.text(M.content,"",20,y+48,780,24,12,P.cyan)
  local input=M.input(M.content,tostring(Building.values[id] or default),20,y+80,180,38)
  M.button(M.content,"Apply custom",220,y+80,178,38,function()M.run(title,function()return F.set(id,true,input:GetText():ToString())end)end,"primary")
  M.button(M.content,"Unlimited",418,y+80,178,38,function()M.run(title,function()return F.set(id,true,"unlimited")end)end)
  M.button(M.content,"Reset",616,y+80,188,38,function()M.run("Reset "..title,function()return F.set(id,false)end)end)
  M.text(M.content,description,20,y+124,780,22,11,P.muted)
  M.updates[#M.updates+1]=function()
   local ok,values=pcall(Building.read)
   local measured=ok and (id=="cable_length" and string.format("%.2f m",values.lengthMetres) or tostring(values.stages).." stages") or "Unavailable until a facility is loaded"
   state:SetText(FText((F.enabled[id] and (Building.modes[id]=="unlimited" and "UNLIMITED" or "CUSTOM") or "NATIVE / DISABLED").."  /  Current limit: "..measured))
  end
 end
 limitCard("CABLE LENGTH (METRES)","cable_length",0,100,"Unlimited uses a 10,000 km safety ceiling. Cable throughput and routing rules stay native.")
 limitCard("DISTRIBUTOR & JUNCTION CHAIN DEPTH","splitter_stages",166,32,"Custom: 1–256 stages. Unlimited uses 256 stages. Physical sockets and power capacity stay native.")
 card("SELL ENTIRE RACK WITH X",0,332,824,188)
 M.text(M.content,"Aim at the rack frame and hold X. Components sell first, then the rack, using normal game refunds. This is permanent in your save.",20,379,615,63,14,P.muted)
 local _,button=M.button(M.content,"Disabled",682,378,120,38,function()
  if F.enabled.sell_whole_rack then M.run("Whole-rack selling",function()return F.set("sell_whole_rack",false)end)
  else M.confirm("Enable whole-rack selling?","Holding X on a rack sells all its components, then the rack. Native refunds apply. A disk backup is created first; unsaved work is not included.",function()return F.set("sell_whole_rack",true)end) end
 end)
 local result=M.text(M.content,Building.message,20,454,780,55,12,P.cyan)
 M.updates[#M.updates+1]=function()button:SetText(FText(F.enabled.sell_whole_rack and "ON / Enabled" or "OFF / Disabled"));result:SetText(FText(Building.message))end
end
local function maintenance()
 toggle("Maintenance off","Keep installed supplies full and prevent wear, drive failures and other new breakdowns.","maintenance_off",0)
 card("WHAT THIS SWITCH CONTROLS",0,98,824,242)
 M.text(M.content,"Sand / salt bags, water filters, membranes and cooling packs: kept full.\nWater-treatment and UPS consumable wear: stopped.\nRacks: filter / cooling-loop wear and new outages prevented.\nStorage: new drive failures disabled.\nPower / cooling devices and cables: new breakdowns disabled.",20,149,780,171,15,P.white)
 card("EXISTING DAMAGE & CAPACITY",0,360,824,160)
 M.text(M.content,"Existing faults and removed parts still need normal repair. Disabling restores native wear / failure settings; replenished supplies remain full. For power limits, use Unlimited power capacity under Infrastructure.",20,408,780,92,14,P.muted)
end
local function blueprints()
 toggle("Blueprint group selection","Highlight a recorded placement when looking at any of its objects.","blueprint_groups",0)
 card("REMOVE A COMPLETE PLACEMENT",0,98,824,202)
 M.text(M.content,"Place a blueprint during this facility session. With group selection enabled, look at any object in the placement and press F7 to review its removal. Installed rack hardware is included; native refunds apply.",20,146,780,95,15,P.white)
 M.button(M.content,"Review selected blueprint",20,244,380,38,function()M.run('Blueprint preview',function()Blueprints.request()end)end,"danger")
 M.button(M.content,"Review latest placement",420,244,384,38,function()M.run('Blueprint preview',function()Blueprints.request(Blueprints.latest)end)end)
 card("TRACKING STATUS",0,320,824,200)
 local status=M.text(M.content,Blueprints.message,20,366,780,67,13,P.cyan)
 M.text(M.content,"Tracking starts when this mod loads. Previous-session placements have no reliable group ID. Groups are cleared when you leave the facility; nearby objects are never guessed into a blueprint.",20,440,780,65,13,P.muted)
 M.updates[#M.updates+1]=function()status:SetText(FText(Blueprints.message))end
end
local pages={Overview=overview,Economy=economy,Progression=progression,Player=player,World=world,Equipment=equipment,Infrastructure=infrastructure,["Cables & Building"]=construction,Maintenance=maintenance,Blueprints=blueprints,["Save Management"]=saves,Compatibility=compatibility,Diagnostics=diagnostics,Settings=settings}
function M.buildPage()
 M.buttons={};M.updates={}
 if G.valid(M.content) then M.content:RemoveFromParent() end
 M.content=M.new("CanvasPanel");place(M.canvas,M.content,268,171,824,520)
 M.heading:SetText(FText(M.page))
 for _,entry in ipairs(M.navEntries or {}) do
  entry.text:SetColorAndOpacity(slate(entry.name==M.page and P.cyan or P.muted))
  entry.marker:SetBrushColor(color(entry.name==M.page and P.cyan or P.side))
 end
 pages[M.page]()
 -- Register permanent navigation and chrome after rebuilding the page.
 for _,entry in ipairs(M.chrome) do M.buttons[#M.buttons+1]=entry end
 M.refresh()
end
function M.refresh()
 if not M.open then return end
 local ok,s=pcall(G.snapshot);if not ok then s=nil end
 for _,fn in ipairs(M.updates) do fn(s) end
 M.active:SetText(FText(F.activeCount().." ACTIVE"))
 local solo,reason=G.solo();M.connection:SetText(FText(solo and "SOLO HOST  /  CONNECTED" or tostring(reason):upper()))
end
function M.close()
 if not M.open then return end
 M.open=false;M.buttons={};M.updates={};M.modal=nil
 if G.valid(M.widget) then M.widget:RemoveFromParent() end
 local pc=G.controller()
 if G.valid(pc) then
  pc.bShowMouseCursor=M.cursorBefore or false
  if M.blockedMove then pc:SetIgnoreMoveInput(false);pc:SetIgnoreLookInput(false);M.blockedMove=false end
  if G.valid(pc.Pawn) and not M.cursorBefore then M.lib:SetInputMode_GameOnly(pc,false) else M.lib:SetInputMode_GameAndUIEx(pc,nil,0,false,false) end
 end
 M.widget=nil;C.save()
end
function M.show()
 if M.open then return end
 local pc=G.controller();assert(G.valid(pc),"Player controller is unavailable")
 assert(not pc.bShowMouseCursor,"Close the game's menu before opening Control Centre")
 M.lib=StaticFindObject("/Script/UMG.Default__WidgetBlueprintLibrary")
 M.widget=M.lib:Create(pc,StaticFindObject("/Script/BaquSteamMPRuntime.BaquWidgetBase"),pc)
 assert(G.valid(M.widget),"Menu is not ready yet. Wait for the facility to finish loading and press INSERT again.")
 M.tree=StaticConstructObject(StaticFindObject("/Script/UMG.WidgetTree"),M.widget,FName("DCTControlCentreTree"))
 M.widget.WidgetTree=M.tree;M.canvas=M.new("CanvasPanel");M.tree.RootWidget=M.canvas
 M.rect(M.canvas,0,0,W,H,P.line);M.rect(M.canvas,1,1,W-2,H-2,P.bg);M.rect(M.canvas,1,1,240,H-2,P.side)
 M.rect(M.canvas,0,0,W,3,P.accent)
 M.text(M.canvas,"D C T",25,28,190,40,28,P.white,true)
 M.text(M.canvas,"CONTROL CENTRE",25,70,190,24,11,P.cyan,true)
 M.rect(M.canvas,20,113,200,1,P.line)
 M.buttons={};M.chrome={};M.navEntries={}
 local nav={"Overview","Economy","Progression","Player","World","Infrastructure","Cables & Building","Maintenance","Blueprints","Equipment","Save Management","Compatibility","Diagnostics","Settings"}
 for i,name in ipairs(nav) do
  local _,txt=M.button(M.canvas,name,16,133+(i-1)*35,208,32,function()M.page=name;M.buildPage()end)
  local marker=M.rect(M.canvas,16,137+(i-1)*35,3,24,P.side)
  M.navEntries[#M.navEntries+1]={name=name,text=txt,marker=marker}
 end
 M.text(M.canvas,"NATIVE UNREAL OVERLAY",25,635,190,24,10,P.muted)
 M.text(M.canvas,"v"..C.version.."  /  UE4SS 4.0",25,658,190,24,11,P.muted)
 M.active=M.text(M.canvas,"0 ACTIVE",25,696,190,26,12,P.cyan)
 M.dragHandle=M.new("Button");M.dragHandle:SetBackgroundColor({R=0,G=0,B=0,A=0});place(M.canvas,M.dragHandle,252,12,635,75)
 M.heading=M.singleLine(M.text(M.canvas,M.page,268,35,550,49,31,P.white,true))
 M.connection=M.singleLine(M.text(M.canvas,"CONNECTING",268,94,620,25,11,P.green))
 M.button(M.canvas,"Close  /  INSERT",914,36,180,36,function()M.close()end)
 M.button(M.canvas,"STOP ALL MODS",914,86,180,34,function()M.run("Emergency stop",F.disableAll)end,"danger")
 M.rect(M.canvas,268,139,824,1,P.line)
 M.rect(M.canvas,241,711,878,1,P.line)
 M.status=M.singleLine(M.text(M.canvas,M.message,268,722,824,23,11,M.messageError and P.red or P.muted),M.message)
 M.resizeHandle=M.new("Button");M.resizeHandle:SetBackgroundColor(color(P.line));place(M.canvas,M.resizeHandle,1103,730,12,12)
 for _,entry in ipairs(M.buttons) do M.chrome[#M.chrome+1]=entry end
 M.open=true;M.buildPage()
 M.widget:SetDesiredSizeInViewport({X=W,Y=H})
 local layout=StaticFindObject("/Script/UMG.Default__WidgetLayoutLibrary");local v=layout:GetViewportSize(pc)
 M.layout=layout;M.pc=pc;M.position={X=C.values.x<0 and v.X/2 or C.values.x,Y=C.values.y<0 and v.Y/2 or C.values.y}
 M.widget:SetAlignmentInViewport({X=.5,Y=.5})
 M.canvas:SetRenderTransformPivot({X=.5,Y=.5});M.applyViewport()
 M.widget:AddToViewport(9999)
 M.cursorBefore=pc.bShowMouseCursor;pc.bShowMouseCursor=true
 pc:SetIgnoreMoveInput(true);pc:SetIgnoreLookInput(true);M.blockedMove=true
 M.lib:SetInputMode_UIOnlyEx(pc,M.widget,0,false)
 M.world=pc:GetWorld():GetFullName()
 M.controllerId=pc:GetFullName()
end
function M.tickInput()
 if not M.open or not G.valid(M.pc) then return end
 local dragging=M.dragHandle:IsPressed();local resizing=M.resizeHandle:IsPressed()
 if dragging or resizing then
  local mouse=M.layout:GetMousePositionOnViewport(M.pc);local dpi=M.layout:GetViewportScale(M.pc)
  if M.lastMouse then
   local dx=(mouse.X-M.lastMouse.X)*dpi;local dy=(mouse.Y-M.lastMouse.Y)*dpi
   if resizing then
    C.values.scale=math.max(.65,math.min(1.3,C.values.scale+dx/(W*dpi)))
    M.applyViewport()
   else
    M.position.X=M.position.X+dx;M.position.Y=M.position.Y+dy;M.applyViewport()
    C.values.x=M.position.X;C.values.y=M.position.Y
   end
  end
  M.lastMouse={X=mouse.X,Y=mouse.Y}
 elseif M.lastMouse then M.lastMouse=nil;C.save() end
end
function M.toggle() if M.open then M.close() else M.show() end end
function M.dispatch(keyboard)
 if not M.open then return end
 for i=#M.buttons,1,-1 do
  local entry=M.buttons[i]
  if G.valid(entry.obj) and entry.obj:GetIsEnabled() and (keyboard and entry.obj:HasKeyboardFocus() or not keyboard and entry.obj:IsHovered()) then
   -- Modal actions are the only active commands while a confirmation is open.
   if not M.modal or i>#M.buttons-2 then entry.fn() end
   return
  end
 end
end
return M

