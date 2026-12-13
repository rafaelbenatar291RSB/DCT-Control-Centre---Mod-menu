local M = {}
M.version = "0.2.1"
M.root = debug.getinfo(1, "S").source:sub(2):gsub("\\", "/"):match("^(.*)/Scripts/[^/]+$")
M.path = M.root .. "/settings.ini"
M.defaults = { menuKey=45, dashboardKey=119, flyKey=120, noclipKey=121, scale=1, x=-1, y=-1, refresh=1000 }
M.values = {}
for k,v in pairs(M.defaults) do M.values[k]=v end
local f=io.open(M.path,"r")
if f then
 for line in f:lines() do
  local k,v=line:match("^(%w+)=(%-?[%d%.]+)$")
  if k and M.defaults[k]~=nil and tonumber(v) then M.values[k]=tonumber(v) end
 end
 f:close()
end
M.values.scale=math.max(.65,math.min(1.3,M.values.scale))
M.values.refresh=math.max(500,math.min(5000,M.values.refresh))
for _,k in ipairs({"menuKey","dashboardKey","flyKey","noclipKey"}) do
 local n=M.values[k];if n%1~=0 or n<0 or n>255 then M.values[k]=M.defaults[k] end
end
function M.save()
 local out,err=io.open(M.path,"w");assert(out,err)
 for k in pairs(M.defaults) do out:write(k,"=",tostring(M.values[k]),"\n") end
 assert(out:close())
end
return M

