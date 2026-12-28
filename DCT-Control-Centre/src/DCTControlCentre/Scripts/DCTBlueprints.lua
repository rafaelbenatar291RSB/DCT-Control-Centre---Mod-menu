local G=require('DCTGame')
local B=require('DCTBackup')
local L=require('DCTLog')
local Building=require('DCTBuilding')
local M={groups={},members={},hooks={},serial=0,enabled={},clock=os.clock,message='Blueprint placements are tracked for this facility session.'}
local function key(actor)return tostring(actor:GetAddress())..':'..actor:GetFullName()end
function M.snapshot()
 local result={};local manager=Building.manager();local entries=manager:GetPlacedBuildables()
 for i=1,#entries do local entry=entries[i]
  -- UE4SS returns struct-array elements as LocalUnrealParam, not the struct itself.
  if type(entry)=='userdata'then entry=entry:get()end
  local actor=entry.Actor
  if Building.liveActor(actor) then result[key(actor)]={actor=actor,snap=entry.SnapPoint} end
 end
 return result,manager
end
function M.captureStart(name,expected)
 local ok,gs=G.solo();if not ok then return end
 assert(not M.capture,'Another placement is being recorded')
 local objects=M.snapshot()
 M.capture={before=objects,name=tostring(name or 'Blueprint'),expected=expected,session=gs:GetAddress()}
end
function M.captureFinish(success,after)
 local capture=M.capture;M.capture=nil;if not capture or success==false then return end
 local ok,gs=G.solo();if not ok or gs:GetAddress()~=capture.session then return end
 after=after or M.snapshot();local actors={}
 for id,entry in pairs(after)do if not capture.before[id]then actors[#actors+1]={actor=entry.actor,id=id}end end
 if #actors==0 then M.message='No new registered objects were placed.';return end
 if capture.expected and #actors~=capture.expected then
  M.message='Blueprint recording did not match the native piece count; bulk removal is unavailable for this placement.'
  L.write('WARNING',M.message);return
 end
 assert(#actors<=2000,'Placement exceeds the 2,000-object batch limit')
 M.serial=M.serial+1
 local group={id=M.serial,name=capture.name,actors=actors,session=capture.session}
 M.groups[#M.groups+1]=group;M.latest=group
 for _,entry in ipairs(actors)do M.members[entry.id]=group end
 M.message='Tracked '..group.name..': '..#actors..' objects. Enable group selection, look at one, then press F7.'
 L.write('INFO',M.message);return group
end
function M.live(group)
 local ok,gs=G.solo();if not ok or not group or group.session~=gs:GetAddress()then return {}end
 local manager=Building.manager();local actors={}
 for _,entry in ipairs(group.actors)do
  if Building.liveActor(entry.actor) and key(entry.actor)==entry.id and manager:IsRegistered(entry.actor)then actors[#actors+1]=entry.actor end
 end
 return actors
end
function M.groupFor(actor)
 if not Building.liveActor(actor)then return end
 local wanted=key(actor)
 if M.members[wanted]then return M.members[wanted]end
 -- Hardware installed after the paste still belongs to its rack's removal preview.
 if actor:IsA('/Script/AITycoon.DCTHardwareModule')then return M.groupFor(actor:GetRack())end
end
function M.plan(group)
 local actors=M.live(group);assert(#actors>0,'This recorded blueprint has no remaining objects')
 local entries,manager=M.snapshot();local nodes={};local ordered={}
 local function add(actor)
  local id=key(actor);if not nodes[id]then nodes[id]={actor=actor,id=id,children={}};ordered[#ordered+1]=nodes[id]end
 end
 for _,actor in ipairs(actors)do add(actor)
  if actor:IsA('/Script/AITycoon.DCTServerRack')then for _,part in ipairs(Building.contents(actor))do add(part)end end
 end
 assert(#ordered<=2000,'Blueprint exceeds the 2,000-object batch limit')
 for _,node in ipairs(ordered)do
  local entry=entries[node.id]
  assert(entry,'A selected object moved or changed; preview again')
  local parent=G.valid(entry.snap) and entry.snap:GetOwner()or nil
  if Building.liveActor(parent)and nodes[key(parent)]then nodes[key(parent)].children[#nodes[key(parent)].children+1]=node end
 end
 local result,visiting,done={},{},{}
 local function visit(node)
  assert(not visiting[node.id],'Cyclic attachment detected; nothing was removed')
  if done[node.id]then return end
  visiting[node.id]=true
  for _,child in ipairs(node.children)do visit(child)end
  visiting[node.id]=nil;done[node.id]=true;result[#result+1]=node
 end
 for _,node in ipairs(ordered)do visit(node)end
 return result,manager
end
function M.cancel(reason)
 if M.job then M.message=(reason or 'Blueprint removal stopped')..'. Completed sales remain sold.';L.write('WARNING',M.message);M.job=nil end
end
function M.set(on)
 if on then M.before();M.enabled.blueprint_groups=true;return 'Look at a recorded blueprint; F7 opens a removal preview.'end
 M.enabled.blueprint_groups=false;M.cancel('Blueprint removal disabled');M.target=nil
 if M.hud then M.hud.clear()end
 return 'Blueprint group selection disabled'
end
function M.beginRemove(group,expected)
 assert(M.enabled.blueprint_groups,'Enable blueprint group selection first')
 local gs,pc=M.before();assert(not M.job and not Building.job,'Another removal is in progress')
 local plan,manager=M.plan(group)
 assert(#plan==#expected,'Blueprint contents changed; review the updated preview')
 for i,node in ipairs(plan)do assert(node.id==expected[i].id,'Blueprint contents changed; review the updated preview')end
 B.create()
 M.job={group=group,plan=plan,index=1,manager=manager,session=gs:GetAddress(),pc=pc,refund=0,sold=0}
 M.message='Removing '..group.name..' ('..#plan..' objects)...';if M.ui then M.ui.close()end
 if M.hud then M.hud.clear()end
 return M.message
end
function M.step()
 local job=M.job;if not job then return end
 local gs,pc=G.requireSolo();assert(gs:GetAddress()==job.session and G.same(pc,job.pc),'Facility changed during blueprint removal')
 local node=job.plan[job.index]
 if not node then
  M.message='Removed '..job.group.name..': '..job.sold..' objects; native refund $'..string.format('%.0f',job.refund)
  L.write('ACTION',M.message);M.receipt={objects=job.sold,refund=job.refund};M.job=nil;return
 end
 local actor=node.actor
 assert(Building.liveActor(actor)and key(actor)==node.id and job.manager:IsRegistered(actor),'A selected object changed; remaining objects were preserved')
 if actor:IsA('/Script/AITycoon.DCTServerRack')then assert(#Building.contents(actor)==0,'Rack contents changed; review the group again')end
 local balance=gs:GetCompanyMoney();pc.Builder:ServerRequestRemove(actor)
 assert(not job.manager:IsRegistered(actor),'Game rejected removal; move closer and review the remaining group')
 job.refund=job.refund+(gs:GetCompanyMoney()-balance);job.sold=job.sold+1;job.index=job.index+1
 M.message='Removing '..job.group.name..': '..job.sold..' / '..#job.plan
end
function M.request(group)
 assert(M.enabled.blueprint_groups,'Enable blueprint group selection first')
 group=group or M.target;assert(group,'Look at a tracked blueprint first')
 local plan=M.plan(group);assert(M.ui,'Menu unavailable')
 M.ui.page='Blueprints';if not M.ui.open then M.ui.show()else M.ui.buildPage()end
 M.ui.confirm('Remove entire blueprint?',group.name..': '..#plan..' objects, including installed rack hardware. Native refunds apply. This changes your save. A disk backup is created first.',function()return M.beginRemove(group,plan)end)
end
function M.watchPreview()
 local pc=G.controller();local component=pc.Blueprints
 local card=G.valid(component)and component.Card or nil
 local visible=G.valid(card)and card:IsInViewport()and card:IsVisible()
 local title=visible and card.Title:GetText():ToString()or nil
 local now=M.clock()
 if visible and (not M.preview or M.preview.name~=title)then
  local status=card.Status:GetText():ToString()
  M.preview={before=M.snapshot(),name=title,session=G.state():GetAddress(),since=now,lastStatus=status,expected=tonumber(status:match('^%s*(%d+)'))}
  return
 end
 local preview=M.preview
 if not preview then return end
 if visible then
  local status=card.Status:GetText():ToString()
  local count=tonumber(status:match('^%s*(%d+)'))
  if count and count>0 and count<=2000 then preview.expected=count end
  if status~=preview.lastStatus then preview.lastStatus=status;preview.scanAt=now+.35 end
 elseif not preview.closed then preview.closed=true;preview.scanAt=now+.35 end
 -- A registry copy is expensive in large facilities. Read it only around a
 -- changed/closed native paste preview, never while idle or merely aiming.
 if preview.scanAt and now>=preview.scanAt then
  local after=M.snapshot()
  local count=0;for id in pairs(after)do if not preview.before[id]then count=count+1 end end
  if count>0 then preview.started=true;preview.startedAt=preview.startedAt or now end
  if preview.expected and preview.expected<=2000 and count==preview.expected then
   M.capture={before=preview.before,name=preview.name,expected=preview.expected,session=preview.session}
   M.captureFinish(nil,after)
   -- A continuous paste tool can place the same blueprint again.
   preview.before=after;preview.started=false;preview.startedAt=nil;preview.since=now;preview.scanAt=nil
   if not visible then M.preview=nil end
  elseif preview.expected and count>preview.expected then
   M.message='Placement count changed unexpectedly; this group was not recorded.'
   L.write('WARNING',M.message);M.preview=nil
  elseif preview.started and now-preview.startedAt>60 then
   M.message='Incomplete blueprint placement was not recorded.';M.preview=nil
  elseif not visible and not preview.started then
   if preview.started then M.message='Incomplete blueprint placement was not recorded.'end
   M.preview=nil
  elseif preview.started then preview.scanAt=now+.5
  else preview.scanAt=nil
  end
 end
end
function M.tick(menuOpen)
 local ok,gs=G.solo()
 if not ok or M.session and M.session~=gs:GetAddress()then
  M.cancel('Facility session ended');M.groups={};M.members={};M.latest=nil;M.capture=nil;M.preview=nil;M.target=nil;M.targetActors=nil;M.session=nil
  if M.hud then M.hud.clear()end
  return
 end
 M.session=gs:GetAddress()
 if M.job then local success,err=L.try('Blueprint removal',M.step);if not success then M.cancel(tostring(err):match('^[^\n]+'))end;return end
 M.watchPreview()
 if not M.enabled.blueprint_groups or menuOpen or #M.groups==0 then if M.hud then M.hud.clear()end;return end
 local pc=G.controller();if pc.bShowMouseCursor then if M.hud then M.hud.clear()end;return end
 local target=M.groupFor(Building.aimedActor(pc))
 if target~=M.target or not M.targetRefresh or M.clock()>=M.targetRefresh then
  M.target=target;M.targetActors=target and M.live(target)or {};M.targetRefresh=M.clock()+1
 end
 if M.hud then if M.target then M.hud.show(M.target,M.targetActors,pc)else M.hud.clear()end end
end
function M.init(enabled,before)
 M.enabled=enabled;M.before=before
 M.available=true
end
function M.cleanup()
 M.set(false)
 for _,hook in ipairs(M.hooks)do UnregisterHook(hook[1],hook[2],hook[3])end;M.hooks={}
end
return M
