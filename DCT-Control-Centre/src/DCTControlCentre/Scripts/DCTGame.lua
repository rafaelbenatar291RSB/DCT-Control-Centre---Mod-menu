-- All names below were observed in the running game's UE4SS reflection dump.
local C=require("DCTConfig")
local M={expectedBuild="27671594",lastBuildCheck=0,buildOK=false}
function M.compatibility()
 if os.time()-M.lastBuildCheck<10 then return M.buildOK,M.buildReason end
 M.lastBuildCheck=os.time()
 local location=io.open(C.root.."/game-manifest.txt","r")
 local path=location and location:read("*l");if location then location:close() end
 local manifest=path and io.open(path,"r")
 local data=manifest and manifest:read("*a");if manifest then manifest:close() end
 local build=data and data:match('"buildid"%s+"(%d+)"')
 M.buildOK=build==M.expectedBuild
 M.buildReason=M.buildOK and ("Supported build "..build) or ("Unsupported game build "..tostring(build or "unknown").."; update the integration first")
 return M.buildOK,M.buildReason
end
function M.valid(o) return o~=nil and o:IsValid() end
function M.same(a,b) return M.valid(a) and M.valid(b) and a:GetAddress()==b:GetAddress() end
function M.state()
 local pc=M.controller()
 for _,gs in ipairs(FindAllOf("DCTGameState") or {}) do
  if M.valid(gs) and M.valid(pc) and M.same(gs:GetWorld(),pc:GetWorld()) then return gs end
 end
 return nil
end
function M.controller()
 for _,pc in ipairs(FindAllOf("DCTPlayerController") or {}) do
  if M.valid(pc) and M.valid(pc.Pawn) and pc:IsLocalController() then return pc end
 end
 return nil
end
function M.solo()
 local supported,reason=M.compatibility();if not supported then return false,reason end
 local gs=M.state()
 if not gs then return false,"Load a facility first" end
 if not gs:HasAuthority() then return false,"Controls require the local host" end
 if #gs.PlayerArray~=1 then return false,"Gameplay controls are available only while playing alone" end
 local pc=M.controller()
 if not M.valid(pc) or not M.valid(pc.Pawn) then return false,"Player is not ready" end
 return true,gs
end
function M.requireSolo()
 local ok,value=M.solo();assert(ok,value);return value,M.controller()
end
function M.integer(value,min,max)
 local s=tostring(value):gsub(",",""):match("^%s*(.-)%s*$")
 assert(s:match("^%d+$"),"Enter a whole number")
 local n=tonumber(s);assert(n and n>=min and n<=max,"Value must be between "..min.." and "..max)
 return math.floor(n)
end
function M.number(value,min,max)
 local n=tonumber(value);assert(n and n==n and n>=min and n<=max,"Value must be between "..min.." and "..max);return n
end
function M.snapshot()
 local gs=M.state();if not gs then return nil end
 local p=gs:GetProgression();local i=gs:GetInfrastructure()
 return {money=gs:GetCompanyMoney(),tokens=gs:GetCompanyTokens(),xp=p:GetXP(),level=p:GetLevel(),maxLevel=p:GetMaxLevel(),
  revenue=gs:GetRevenuePerSecond(),cost=gs:GetRunningCostPerSecond(),net=gs:GetNetPerSecond(),
  power=i:GetPowerCapacityKW(),demand=i:GetPowerDemandKW(),cooling=i:GetCoolingCapacityKW(),heat=i:GetHeatKW(),
  racks=i:GetRacksTotal(),running=i:GetRacksRunning(),throttled=i:GetRacksThrottled(),players=#gs.PlayerArray,
  title=p.Catalog.Levels[p:GetLevel()].Title:ToString()}
end
function M.enum(path,tail)
 local result=nil
 StaticFindObject(path):ForEachName(function(name,value)
  if name:ToString():match("::"..tail.."$") then result=value end
 end)
 return assert(result,"Missing enum value "..tail)
end
return M

