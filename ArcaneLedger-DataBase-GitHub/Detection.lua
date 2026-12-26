local _,A=...
local function tr(en,es) return A.spanish and es or en end
-- Direct marginal stat effects only. See Calibration.txt for assumptions.
local rules={
 Priest={
  {"Mental Strength","Fuerza mental","Intellect",.02},
  {"Spiritual Guidance","Guía espiritual","Spirit",{.05,.10,.15,.20,.25},"Healing Power"},
 },
 Mage={{"Arcane Mind","Mente Arcana","Intellect",.02}},
 Hunter={{"Lightning Reflexes","Reflejos de relámpago","Agility",.03}},
 Paladin={
  {"Divine Intellect","Intelecto divino","Intellect",.02},
  {"Divine Strength","Fuerza divina","Strength",.02},
 },
 Druid={
  {"Heart of the Wild","Corazón de lo Salvaje","Intellect",.02},
  {"Heart of the Wild","Corazón de lo Salvaje","Strength",.02,nil,"Feral Cat"},
  {"Heart of the Wild","Corazón de lo Salvaje","Stamina",.04,nil,"Feral Bear"},
 },
 Shaman={{"Mental Dexterity","Maña mental","Intellect",{.33,.66,1},"Attack Power"}},
}
local shadow={.01,.03,.05,.06,.08}
local ranks,player={}
function A.calibrate(db,c,s,preset,level,general,diff,trace)
 if not db.calibration or player~=c.name:upper() or level~=A.playerLevel() then return preset end
 local result=preset
 for _,rule in ipairs(rules[c.name] or {}) do
  local rank=ranks[rule[1]] or ranks[rule[2]]
  if rank and (not rule[6] or rule[6]==s.name) then
   local key,scale,source=rule[3],rule[4],rule[5]
   if key=="Spirit" and s.name=="Shadow" then scale,source=shadow,"Spell Damage" end
   local factor
   if type(scale)=="table" then factor=scale[rank] elseif rank<=5 then factor=rank*scale end
   local base=preset[key] or 0
   source=source or key
   local weight=diff[source] or general[source] or preset[source] or 0
   local add=(factor or 0)*weight
   if general[key]~=nil or diff[key]~=nil then add=0 end
   if add>0 then
    if result==preset then
     result={}
     for k,v in pairs(preset) do result[k]=v end
    end
    result[key]=math.floor((base+add)*1000+.5)/1000
    if trace then
     trace[#trace+1]=A.L(key).." = "..base.." + "..weight.." ("..A.L(source)..") x "..factor.." = "..result[key]
    end
   end
  end
 end
 return result
end
local function scan()
 local id=C_ClassTalents.GetActiveConfigID()
 local nodes,seen={},{}
 for _,tree in ipairs(C_Traits.GetConfigInfo(id).treeIDs) do
  for _,key in ipairs(C_Traits.GetTreeNodes(tree)) do
   local n=C_Traits.GetNodeInfo(id,key)
   if not n then return end
   if not seen[key] and n.isVisible~=false and (n.maxRanks or 0)>0 then
    seen[key]=true
    nodes[#nodes+1]={key=key,x=n.posX,rank=n.ranksPurchased or n.currentRank or 0,entry=n.activeEntry}
   end
  end
 end
 -- Infer the two gutters from all columns, including unspent nodes.
 table.sort(nodes,function(a,b) return a.x<b.x end)
 local gaps={}
 for i=2,#nodes do
  local d=nodes[i].x-nodes[i-1].x
  if d>0 then gaps[#gaps+1]=d end
 end
 table.sort(gaps,function(a,b) return a>b end)
 if not gaps[3] or gaps[2]<=gaps[3] then return end
 local tab,points,learned,found=1,{0,0,0},{},{}
 for i,n in ipairs(nodes) do
  if i>1 and n.x-nodes[i-1].x>=gaps[2] then tab=tab+1 end
  if n.rank>0 then
   points[tab]=points[tab]+n.rank
   local ok,name=pcall(function()
    local e=C_Traits.GetEntryInfo(id,n.entry.entryID)
    local d=C_Traits.GetDefinitionInfo(e.definitionID)
    if d.overrideName and d.overrideName~="" then return d.overrideName end
    return C_Spell.GetSpellName(d.spellID)
   end)
   if ok and name and name~="" then found[name]=n.rank end
   learned[#learned+1]=(ok and name and name~="" and name or "#"..n.key).." x"..n.rank
  end
 end
 return points,learned,found
end
local status,details
function A.detectionStatus(db)
 return (db.auto and "Auto" or "Manual").." / "..(status or "?")
end
local function detect(db)
 if db.auto==nil then db.auto=false end
 local _,token=UnitClass("player")
 local ok,p,names,found=pcall(scan)
 player,ranks=token,found or {}
 details=ok and names or nil
 status=tr("No talent data","Sin datos de talentos")
 if not ok or not p then return end
 local best,tie=1,false
 for i=2,3 do
  if p[i]>p[best] then best,tie=i,false elseif p[i]==p[best] then tie=true end
 end
 status=table.concat(p,"/")
 if tie then status=status..tr(" / no clear tree"," / sin rama dominante") return end
 for i,c in ipairs(A.classes) do
  if c.name:upper()==token then
   local s=best
   if token=="PRIEST" then s=({2,1,3})[best] end
   if token=="DRUID" then
    if best==2 then
     status=status..tr(" / Feral: choose Cat or Bear"," / Feral: elige gato u oso")
     return
    end
    s=best==3 and 4 or 1
   end
   status=status.." / "..A.L(c.specs[s].name)
   if db.auto and (db.class~=i or db.spec~=s) then
    db.class,db.spec=i,s
   end
   return
  end
 end
end
local function update(force)
 local db=A.character()
 local oldClass,oldSpec,previous=db.class,db.spec,ranks
 detect(db)
 local changed=force or oldClass~=db.class or oldSpec~=db.spec
 if db.calibration then
  for k,v in pairs(previous) do if ranks[k]~=v then changed=true break end end
  for k,v in pairs(ranks) do if previous[k]~=v then changed=true break end end
 end
 if changed then
  A.activeWeights=nil
  if A.redraw then A.redraw() end
  if A.refreshAuctionScores then A.refreshAuctionScores() end
 end
end
local function order(db,lvl)
 -- Milestones describe saved presets, never infer future talent choices.
 local view={class=db.class,spec=db.spec,bands=db.bands,raid=db.raid,overrides=db.overrides}
 local w=A.profile(view,lvl)
 local list,previous={},nil
 for _,k in ipairs(A.priorityOrder(w)) do
  if w[k]>0 then
   if previous then list[#list+1]=previous==w[k] and " = " or " > " end
   list[#list+1]=A.L(k)
   previous=w[k]
  end
 end
 return #list>0 and table.concat(list) or "-"
end
function A.milestones(db,verbose)
 local last,changes=nil,{}
 for _,lvl in ipairs({1,20,40,60}) do
  local current=order(db,lvl)
  if current~=last then
   changes[#changes+1]="L"..lvl
   if verbose then print("L"..lvl.."  "..current) end
  end
  last=current
 end
 return tr("Priority starts at ","Prioridad desde ")..table.concat(changes,", ")
end
function A.detectCommand(msg)
 if msg=="calibration on" or msg=="calibration off" or msg=="calibration" then
  local db=A.character()
  if msg~="calibration" then db.calibration=msg=="calibration on" end
  update(msg~="calibration")
  local trace={}
  local w,_,_,name=A.profile(db,nil,trace)
  print(name.." / "..tr("Calibration","Calibración").." "..(db.calibration and "ON" or "OFF"))
  for _,line in ipairs(trace) do print(line) end
  if #trace==0 then print(tr("No active adjustments.","Sin ajustes activos.")) end
  return true
 end
 if msg~="talents" and msg~="auto" and msg~="auto on" and msg~="auto off" and msg~="levels" and msg~="levels all" then return end
 local db=A.character()
 if msg=="auto on" or msg=="auto off" then db.auto=msg=="auto on" end
 update()
 if msg=="levels all" then
  for i,c in ipairs(A.classes) do
   for j,s in ipairs(c.specs) do
    local view={class=i,spec=j,bands=db.bands,raid=db.raid,overrides=db.overrides}
    print(A.L(c.name).." / "..A.L(s.name).."  "..A.milestones(view))
   end
  end
 else
  print(select(4,A.profile(db)).."  "..A.detectionStatus(db))
  if msg=="talents" and details then for _,line in ipairs(details) do print(line) end end
  if msg=="levels" then A.milestones(db,true) end
 end
 return true
end
local f=CreateFrame("Frame")
for _,event in ipairs({"PLAYER_LOGIN","PLAYER_ENTERING_WORLD","PLAYER_LEVEL_UP","TRAIT_CONFIG_UPDATED","PLAYER_TALENT_UPDATE","ACTIVE_TALENT_GROUP_CHANGED"}) do
 pcall(f.RegisterEvent,f,event)
end
local pending=false
f:SetScript("OnEvent",function()
 if pending then return end
 pending=true
 C_Timer.After(.2,function() pending=false update() end)
end)
