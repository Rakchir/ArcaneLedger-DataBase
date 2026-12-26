local _,A=...
local L=A.L
local short={
 ["Mana per 5 sec"]="MP5",["Ranged Attack Power"]="Ranged AP",["Attack Power"]="Attack Pwr",
 ["Healing Power"]="Healing",["Spell Damage"]="Spell Dmg",["Weapon DPS"]="Wpn DPS",
 ["Defense Rating"]="Defense",["Expertise Rating"]="Expertise",["Block Value"]="Block Val."
}
local function label(k)
 if A.spanish then return A.short(k) end
 return short[k] or k:gsub(" Damage$"," Dmg"):gsub(" Rating$","")
end
-- Phase 1 raid sensitivity examples, research note 01. Range midpoints.
local raid={
 ["Mage/Arcane"]={"Intellect","Spell Power",1.13},
 ["Mage/Fire"]={"Intellect","Spell Power",0.36},
 ["Mage/Frost"]={"Intellect","Spell Power",0.275},
 ["Priest/Holy"]={"Intellect","Healing Power",3.73},
 ["Priest/Discipline"]={"Intellect","Healing Power",2.21},
 ["Priest/Shadow"]={"Intellect","Spell Power",0.27},
 ["Druid/Balance"]={"Intellect","Spell Power",0.22},
 ["Druid/Feral Cat"]={"Agility","Attack Power",2.6},
 ["Druid/Restoration"]={"Intellect","Healing Power",5.36},
 ["Hunter/Beast Mastery"]={"Agility","Ranged Attack Power",3.07},
 ["Hunter/Marksmanship"]={"Agility","Ranged Attack Power",3.08},
 ["Hunter/Survival"]={"Agility","Ranged Attack Power",3.24},
 ["Paladin/Holy"]={"Intellect","Healing Power",2.91},
 ["Paladin/Retribution"]={"Strength","Attack Power",2.4},
 ["Rogue/Assassination"]={"Agility","Attack Power",2.04},
 ["Rogue/Combat"]={"Agility","Attack Power",1.87},
 ["Rogue/Subtlety"]={"Agility","Attack Power",1.9},
 ["Shaman/Elemental"]={"Intellect","Spell Power",0.23},
 ["Shaman/Enhancement"]={"Strength","Attack Power",2.19},
 ["Shaman/Restoration"]={"Intellect","Healing Power",3.63},
 ["Warlock/Affliction"]={"Intellect","Spell Power",0.405},
 ["Warlock/Demonology"]={"Intellect","Spell Power",0.5},
 ["Warlock/Destruction"]={"Intellect","Spell Power",0.39},
 ["Warrior/Arms"]={"Strength","Attack Power",2.16},
 ["Warrior/Fury"]={"Strength","Attack Power",2.16},
}
function A.playerLevel()
 return A.newLevel or (UnitLevel and UnitLevel("player")) or 0
end
local function profile(db,atLevel,trace)
 local c=A.classes[db.class]
 local s=c.specs[db.spec]
 local id=c.name.."/"..s.name
 db.overrides=db.overrides or {}
 local diff=db.overrides[id] or {}
 local level=atLevel or A.playerLevel()
 local preset=s.weights
 local tag=level>0 and ("  L"..level) or ""
 local rule=raid[id]
 if db.raid and level==60 and rule then
  preset={}
  for k,v in pairs(s.weights) do preset[k]=v end
  preset[rule[1]]=math.floor(rule[3]*preset[rule[2]]*1000+.5)/1000
  tag=tag..(A.spanish and " Banda*" or " Raid*")
 end
 local general=diff
 if db.bands and level>0 and level<60 then
  local band=level<20 and "1-19" or level<40 and "20-39" or "40-59"
  local inherited={}
  for _,k in ipairs(A.statNames) do inherited[k]=diff[k] or preset[k] or 0 end
  preset=inherited
  id=id.."@"..band
  diff=db.overrides[id] or {}
  tag=tag.." ["..band.."]"
 end
 if db.calibration and A.calibrate and not (db.raid and level==60 and rule) then
  local adjusted=A.calibrate(db,c,s,preset,level,general,diff,trace)
  if adjusted~=preset then tag=tag.." T" preset=adjusted end
 end
 local w={}
 for _,k in ipairs(A.statNames) do w[k]=diff[k] or preset[k] or 0 end
 return w,id,preset,(A.spanish and (L(c.name).." - "..L(s.name)) or (s.name.." "..c.name))..tag
end
A.profile=profile
-- Keep the score cache valid across redraws of the same profile.
function A.activateProfile(w,name)
 local old=A.activeWeights
 local changed=not old or A.activeName~=name
 if not changed then
  for _,key in ipairs(A.statNames) do
   if old[key]~=w[key] then changed=true break end
  end
 end
 if not changed then return old end
 A.activeWeights,A.activeName=w,name
 if A.refreshAuctionScores then A.refreshAuctionScores() end
 return w
end
local function ordered(w)
 local names={}
 for _,k in ipairs(A.statNames) do names[#names+1]=k end
 table.sort(names,function(a,b) if w[a]==w[b] then return a<b end return w[a]>w[b] end)
 return names
end
A.priorityOrder=ordered
function A.makeWeights(F,text,button,fill,refresh)
 local strip=CreateFrame("Frame",nil,F)
 strip:SetSize(468,60)
 strip:SetPoint("TOPLEFT",17,-91)
 fill(strip,"BACKGROUND",.135,.105,.066,1)
 local heading=text(strip,"GameFontNormalSmall",9,5,451)
 local cells={}
 for i=1,5 do
  local x=4+(i-1)*92
  local title=text(strip,"GameFontHighlightSmall",x,22,92)
  local amount=text(strip,"GameFontNormal",x,39,92)
  title:SetJustifyH("CENTER")
  amount:SetJustifyH("CENTER")
  cells[i]={title,amount}
 end
 local drawnWeights,drawnMode
 local function draw(db)
  local w,id,_,name=profile(db)
  w=A.activateProfile(w,name)
  local mode=db.overrides[id] and L("Custom") or L("Default")
  -- activateProfile reuses a reference only for an unchanged effective profile.
  if drawnWeights==w and drawnMode==mode then return w,name end
  drawnWeights,drawnMode=w,mode
  local names=ordered(w)
  heading:SetText(L("Stat priority   /   ")..name.."   /   "..mode)
  for i,cell in ipairs(cells) do
   local k=names[i]
   local positive=k and w[k]>0
   cell[1]:SetText(positive and label(k) or "")
   cell[2]:SetText(positive and ("x"..tostring(w[k])) or "")
  end
  if w[names[1]]==0 then heading:SetText(L("All weights are zero. Choose Edit weights to score gear.")) end
  return w,name
 end
 local editor,fields,tip,caption
 local current,defaults,identity,order
 local function close()
  if editor then
   for _,e in ipairs(fields) do e:ClearFocus() end
   editor:Hide()
  end
 end
 local function populate(values)
  for i,e in ipairs(fields) do
   local k=order[i]
   e.statLabel:SetText(L(k))
   e:SetText(tostring(values[k] or 0))
   e:SetCursorPosition(0)
  end
 end
 local function apply()
  local diff={}
  for i,e in ipairs(fields) do
   local k=order[i]
   local raw=e:GetText():gsub(",","."):match("^%s*(.-)%s*$")
   local v=tonumber(raw)
   if not v or not raw:match("^%d*%.?%d*$") or raw:match("%.%d%d%d%d") or v>999 then
    tip:SetText("|cffff9955"..L(k)..L(" needs a value from 0 to 999 (up to 3 decimals).|r"))
    e:SetFocus()
    e:HighlightText()
    return
   end
   if v~=(defaults[k] or 0) then diff[k]=v end
  end
  current.overrides[identity]=next(diff) and diff or nil
  close()
  refresh()
 end
 local function create()
  editor=CreateFrame("Frame",nil,F)
  editor:Hide()
  editor:SetAllPoints(F)
  editor:SetFrameLevel(F:GetFrameLevel()+35)
  editor:EnableMouse(true)
  fill(editor,"BACKGROUND",.055,.047,.036,1)
  caption=text(editor,"GameFontNormalLarge",16,14,470)
  tip=text(editor,"GameFontHighlightSmall",16,42,470)
  fields={}
  local perColumn=math.ceil(#A.statNames/2)
  for i=1,#A.statNames do
   local idx=i
   local x=15+math.floor((i-1)/perColumn)*240
   local y=66+((i-1)%perColumn)*27
   local e=CreateFrame("EditBox",nil,editor)
   fields[i]=e
   e.statLabel=text(editor,"GameFontHighlightSmall",x,y+5,145)
   e:SetSize(76,22)
   e:SetPoint("TOPLEFT",x+146,-y)
   e:SetAutoFocus(false)
   e:SetFontObject(GameFontHighlight)
   e:SetJustifyH("CENTER")
   e:SetMaxLetters(12)
   fill(e,"BACKGROUND",.21,.17,.12,1)
   e:SetScript("OnEditFocusGained",function(self) self:HighlightText() end)
   e:SetScript("OnEditFocusLost",function(self) self:HighlightText(0,0) end)
   e:SetScript("OnEscapePressed",close)
   e:SetScript("OnEnterPressed",function(self) self:ClearFocus() end)
   e:SetScript("OnTabPressed",function()
    local delta=IsShiftKeyDown() and -1 or 1
    fields[(idx-1+delta)%#fields+1]:SetFocus()
   end)
  end
  text(editor,"GameFontHighlightSmall",16,505,470):SetText(L("Saved for this character and spec. Defaults take effect after Apply."))
  button(editor,L("Defaults"),16,531,119,function()
   populate(defaults)
   tip:SetText(L("Default values loaded. Apply to save or Cancel to keep your weights."))
  end)
  button(editor,L("Cancel"),235,531,116,close)
  button(editor,L("Apply"),360,531,125,apply)
 end
 local function open(db)
  if not editor then create() end
  local w,id,preset,name=profile(db)
  current,identity,defaults,order=db,id,preset,ordered(w)
  caption:SetText(L("Advanced weights   /   ")..name)
  tip:SetText(L("Points per stat. Use 0 to ignore a stat. Tab moves to the next value."))
  populate(w)
  editor:Show()
 end
 return {open=open,close=close,draw=draw,visible=function() return editor and editor:IsShown() end}
end
