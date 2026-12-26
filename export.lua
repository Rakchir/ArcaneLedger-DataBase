-- Run from this directory with texlua export.lua ../ArcaneLedger/Profiles.lua > weights.csv
local A={}
assert(loadfile(assert(arg[1])))("ArcaneLedger",A)
print("class,specialization,stat,weight")
for _,c in ipairs(A.classes) do
 for _,p in ipairs(c.specs) do
  local keys={}
  for k in pairs(p.weights) do keys[#keys+1]=k end
  table.sort(keys)
  for _,k in ipairs(keys) do
   assert(not (c.name..p.name..k):find('[,"\r\n]'))
   print(table.concat({c.name,p.name,k,p.weights[k]},","))
  end
 end
end
