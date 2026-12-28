-- Copies existing on-disk saves. Never writes to an original save or restores automatically.
local C=require("DCTConfig")
local L=require("DCTLog")
local M={count=0,sessionBackedUp={}}
function M.create()
 local savedir=assert(os.getenv("LOCALAPPDATA"),"LOCALAPPDATA unavailable").."/AITycoon/Saved/SaveGames"
 -- cmd dir is used only for enumeration of this fixed local directory; names are validated below.
 local listing=assert(io.popen('cmd /d /c dir /b "'..savedir:gsub("/","\\")..'\\DCT_*.sav" 2>NUL',"r"),"Cannot enumerate saves")
 local names={}
 for name in listing:lines() do
  if name:match("^DCT_[%w_%-]+%.sav$") then names[#names+1]=name end
 end
 listing:close()
 assert(#names>0,"No full-game saves found. Save the game before changing progression.")
 local stamp=os.date("%Y%m%d-%H%M%S").."-"..tostring(math.random(100000,999999))
 local count=0
 for _,name in ipairs(names) do
  local input=assert(io.open(savedir.."/"..name,"rb"));local data=input:read("*a");input:close()
  assert(data and data:sub(1,4)=="GVAS","Invalid save header: "..name)
  local path=C.root.."/backups/"..stamp.."-"..name
  assert(not io.open(path,"rb"),"Backup already exists")
  local out=assert(io.open(path,"wb"),"Backup directory missing. Run Install.ps1.")
  assert(out:write(data));assert(out:close())
  local check=assert(io.open(path,"rb"));local copy=check:read("*a");check:close()
  assert(copy==data,"Backup verification failed")
  count=count+1
 end
 M.count=M.count+count;L.write("INFO","Verified "..count.." save backups ("..stamp..")")
 return count
end
function M.ensure(world)
 local key=tostring(world:GetAddress())..":"..world:GetFullName()
 if not M.sessionBackedUp[key] then M.create();M.sessionBackedUp[key]=true end
end
return M

