local C=require("DCTConfig")
local M={entries={}}
function M.write(level,message)
 local line=os.date("%H:%M:%S").." ["..level.."] "..tostring(message)
 print("[DCT Control Centre] "..line.."\n")
 table.insert(M.entries,1,line);if #M.entries>100 then table.remove(M.entries) end
 local f=io.open(C.root.."/control-centre.log","a")
 if f then f:write(os.date("%Y-%m-%d ")..line.."\n");f:close() end
end
function M.try(label,fn)
 local ok,result=xpcall(fn,debug.traceback)
 if not ok then M.write("ERROR",label..": "..tostring(result));return false,tostring(result) end
 return true,result
end
return M

