local _, A = ...
local keys = {
 INTELLECT="Intellect",SPIRIT="Spirit",STAMINA="Stamina",AGILITY="Agility",STRENGTH="Strength",
 SPELL_POWER="Spell Power",SPELL_DAMAGE_DONE="Spell Damage",SPELL_HEALING_DONE="Healing Power",
 HEALING_DONE="Healing Power",MANA_REGENERATION="Mana per 5 sec",MANA_REGEN="Mana per 5 sec",
 CRIT_RATING="Crit Rating",HIT_RATING="Hit Rating",HASTE_RATING="Haste Rating",
 ATTACK_POWER="Attack Power",RANGED_ATTACK_POWER="Ranged Attack Power",
 ARMOR="Armor",DEFENSE_SKILL_RATING="Defense Rating",DODGE_RATING="Dodge Rating",
 PARRY_RATING="Parry Rating",BLOCK_RATING="Block Rating",BLOCK_VALUE="Block Value",
 EXPERTISE_RATING="Expertise Rating",HEALTH="Health",MANA="Mana",
}
local schools={"Arcane","Fire","Frost","Nature","Holy","Shadow"}
for _,school in ipairs(schools) do
 local k=school:upper()
 for _,id in ipairs({k.."_SPELL_DAMAGE",k.."_SPELL_DAMAGE_DONE","SPELL_DAMAGE_DONE_"..k,k.."_DAMAGE","SPELL_"..k.."_DAMAGE"}) do
  keys[id]=school.." Damage"
 end
end
A.statNames={"Weapon DPS","Ranged DPS"}
local seen={}
for _,name in pairs(keys) do
 if not seen[name] then table.insert(A.statNames,name) seen[name]=true end
end
table.sort(A.statNames)
local labels={["critical strike rating"]="Crit Rating",["spell healing done"]="Healing Power",["spell damage done"]="Spell Damage"}
for _,v in pairs(keys) do labels[v:lower()]=v end
local function normalize(s)
 return (s:lower():gsub("á","a"):gsub("é","e"):gsub("í","i"):gsub("ó","o"):gsub("ú","u"):gsub("Í","i"):gsub("Á","a"):gsub("ñ","n"):gsub(" "," "):gsub("%s+"," "))
end
local spanishLabels={["poder de hechizos"]="Spell Power",["poder de ataque a distancia"]="Ranged Attack Power",["indice de golpe critico"]="Crit Rating",["indice de impacto"]="Hit Rating",["sanacion"]="Healing Power"}
for _,key in ipairs(A.statNames) do spanishLabels[normalize(A.L(key))]=key end
local schoolsES={arcano="Arcane",fuego="Fire",escarcha="Frost",sombra="Shadow",naturaleza="Nature",sagrado="Holy",arcana="Arcane",arcanos="Arcane"}
local function readSpanish(t,ranged,put)
 t=normalize(t):gsub("^equipar:%s*",""):gsub("^equipado:%s*",""):gsub("^al equipar:%s*","")
 local dps=t:match("%(([%d,%.]+) p%. de dano por segundo") or t:match("%(([%d,%.]+) dano por segundo")
 if dps then put(ranged and "Ranged DPS" or "Weapon DPS",(dps:gsub(",","."))) return end
 local n=t:match("(%d+)")
 if not n then return end
 local key=t:match("^%+?(%d+)%s")
 if key then
  local label=t:gsub("^%+?%d+%s+",""):gsub("^p%. de ",""):gsub("^de ","")
  if spanishLabels[label] then put(spanishLabels[label],n) return end
 end
 if not (key or t:find("^aumenta") or t:find("^mejora") or t:find("^restaura") or t:find("^recupera") or t:find("^regenera")) then return end
 if t:find("mana") and (t:find("cada 5") or t:find("por 5")) then put("Mana per 5 sec",n) return end
 if t:find("dano") then
  for token,school in pairs(schoolsES) do
   if t:find(token) then put(school.." Damage",n) return end
  end
 end
 local h=t:find("sanacion") or t:find("curacion")
 local d=t:find("dano")
 local second=t:match("%d+%D+(%d+)")
 if h and d and second then
  put("Healing Power",h<d and n or second)
  put("Spell Damage",d<h and n or second)
 elseif (h and d) or t:find("poder con hechizos") or t:find("poder de hechizos") then put("Spell Power",n)
 elseif h then put("Healing Power",n)
 elseif d and t:find("hechizos") then put("Spell Damage",n) end
end
function A.read(raw,lines,ranged)
 local stats,extra={},{}
 for k,v in pairs(raw or {}) do
  local id=k:gsub("^ITEM_MOD_",""):gsub("_SHORT$","")
  local key=keys[id]
  if id=="DPS" then key=ranged and "Ranged DPS" or "Weapon DPS" end
  if key and type(v)=="number" then stats[key]=v end
 end
 local function put(k,v)
  if tonumber(v) then extra[k]=(extra[k] or 0)+tonumber(v) end
 end
 for _,line in ipairs(lines or {}) do
  local t=line:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r",""):lower():gsub("^equip:%s*",""):gsub("%.$","")
  if A.spanish then readSpanish(t,ranged,put) end
  local n,label=t:match("^%+?(%d+)%s+(.+)$")
  if n and labels[label] then put(labels[label],n) end
  local schoolFound=false
  for _,school in ipairs(schools) do
   local s=school:lower()
   local val=t:match("damage done by "..s.." spells.-(%d+)") or t:match("increases "..s.." spell damage by (%d+)") or t:match("^%+(%d+) "..s.." spell damage$")
   if val then put(school.." Damage",val) schoolFound=true end
  end
  if t:find("^increases healing") then
   put("Healing Power",t:match("healing.-(%d+)"))
   put("Spell Damage",t:match("and damage.-(%d+)"))
  elseif t:find("^increases damage and healing") or t:find("^increases spell power") then
   put("Spell Power",t:match("(%d+)"))
  elseif not schoolFound and (t:find("^increases damage done by magical") or t:find("^increases spell damage")) then
   put("Spell Damage",t:match("(%d+)"))
  end
  put("Mana per 5 sec",t:match("restores (%d+) mana per 5"))
  put(ranged and "Ranged DPS" or "Weapon DPS",t:match("%(([0-9%.]+) damage per second%)"))
 end
 for k,v in pairs(extra) do if not stats[k] then stats[k]=v end end
 return stats
end
function A.score(stats,weights)
 local total,parts=0,{}
 for k,v in pairs(stats) do
  local value=v*(weights[k] or 0)
  total=total+value
  parts[#parts+1]={k,v,value}
 end
 table.sort(parts,function(x,y) if x[3]==y[3] then return x[1]<y[1] end return x[3]>y[3] end)
 return math.floor(total*100+0.5)/100,parts
end
