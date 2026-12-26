local _, A = ...
A.classes = {
  {name="Mage", specs={
    {name="Arcane", weights={["Arcane Damage"]=0.9, ["Spell Power"]=1, ["Intellect"]=0.8, ["Spell Damage"]=1}},
    {name="Fire", weights={["Spell Power"]=1, ["Spell Damage"]=1, ["Intellect"]=0.65, ["Spirit"]=0.15, ["Crit Rating"]=0.5, ["Hit Rating"]=0.6, ["Haste Rating"]=0.6, ["Fire Damage"]=0.9}},
    {name="Frost", weights={["Spell Power"]=1, ["Spell Damage"]=1, ["Intellect"]=0.65, ["Spirit"]=0.15, ["Crit Rating"]=0.5, ["Hit Rating"]=0.6, ["Haste Rating"]=0.6, ["Frost Damage"]=0.9}},
  }},
  {name="Priest", specs={
    {name="Holy", weights={["Healing Power"]=1, ["Spell Power"]=1, ["Intellect"]=0.75, ["Spirit"]=0.65, ["Mana per 5 sec"]=2, ["Crit Rating"]=0.3, ["Haste Rating"]=0.4}},
    {name="Discipline", weights={["Healing Power"]=1, ["Spell Power"]=1, ["Intellect"]=0.75, ["Spirit"]=0.65, ["Mana per 5 sec"]=2, ["Crit Rating"]=0.3, ["Haste Rating"]=0.4}},
    {name="Shadow", weights={["Spell Power"]=1, ["Spell Damage"]=1, ["Intellect"]=0.65, ["Spirit"]=0.4, ["Crit Rating"]=0.5, ["Hit Rating"]=0.6, ["Haste Rating"]=0.6, ["Shadow Damage"]=0.95}},
  }},
  {name="Druid", specs={
    {name="Balance", weights={["Spell Power"]=1, ["Spell Damage"]=1, ["Intellect"]=0.65, ["Spirit"]=0.15, ["Crit Rating"]=0.5, ["Hit Rating"]=0.6, ["Haste Rating"]=0.6, ["Nature Damage"]=0.55, ["Arcane Damage"]=0.55}},
    {name="Feral Cat", weights={["Strength"]=1, ["Agility"]=1, ["Attack Power"]=0.5, ["Hit Rating"]=0.7, ["Crit Rating"]=0.6, ["Haste Rating"]=0.5, ["Expertise Rating"]=0.5, ["Stamina"]=0.2}},
    {name="Feral Bear", weights={["Stamina"]=1, ["Armor"]=0.06, ["Agility"]=0.65, ["Dodge Rating"]=0.7, ["Defense Rating"]=0.8, ["Strength"]=0.4, ["Health"]=0.1}},
    {name="Restoration", weights={["Healing Power"]=1, ["Spell Power"]=1, ["Intellect"]=0.75, ["Spirit"]=0.65, ["Mana per 5 sec"]=2, ["Crit Rating"]=0.3, ["Haste Rating"]=0.4}},
  }},
  {name="Hunter", specs={
    {name="Beast Mastery", weights={["Agility"]=1, ["Attack Power"]=0.5, ["Hit Rating"]=0.7, ["Crit Rating"]=0.6, ["Haste Rating"]=0.5, ["Expertise Rating"]=0.5, ["Stamina"]=0.2, ["Ranged DPS"]=4, ["Ranged Attack Power"]=0.5, ["Intellect"]=0.25}},
    {name="Marksmanship", weights={["Agility"]=1, ["Attack Power"]=0.5, ["Hit Rating"]=0.7, ["Crit Rating"]=0.6, ["Haste Rating"]=0.5, ["Expertise Rating"]=0.5, ["Stamina"]=0.2, ["Ranged DPS"]=4, ["Ranged Attack Power"]=0.5, ["Intellect"]=0.25}},
    {name="Survival", weights={["Agility"]=1, ["Attack Power"]=0.5, ["Hit Rating"]=0.7, ["Crit Rating"]=0.6, ["Haste Rating"]=0.5, ["Expertise Rating"]=0.5, ["Stamina"]=0.2, ["Ranged DPS"]=4, ["Ranged Attack Power"]=0.5, ["Intellect"]=0.25}},
  }},
  {name="Paladin", specs={
    {name="Holy", weights={["Healing Power"]=1, ["Spell Power"]=1, ["Intellect"]=0.75, ["Spirit"]=0.65, ["Mana per 5 sec"]=2, ["Crit Rating"]=0.3, ["Haste Rating"]=0.4}},
    {name="Protection", weights={["Stamina"]=1, ["Armor"]=0.06, ["Agility"]=0.65, ["Dodge Rating"]=0.7, ["Defense Rating"]=0.8, ["Strength"]=0.4, ["Health"]=0.1, ["Parry Rating"]=0.6, ["Block Rating"]=0.4, ["Block Value"]=0.35, ["Weapon DPS"]=1}},
    {name="Retribution", weights={["Weapon DPS"]=4, ["Strength"]=1, ["Agility"]=0.65, ["Attack Power"]=0.5, ["Hit Rating"]=0.7, ["Crit Rating"]=0.6, ["Haste Rating"]=0.5, ["Expertise Rating"]=0.5, ["Stamina"]=0.2, ["Spell Power"]=0.35, ["Spell Damage"]=0.35, ["Intellect"]=0.3}},
  }},
  {name="Rogue", specs={
    {name="Assassination", weights={["Weapon DPS"]=4, ["Strength"]=0.5, ["Agility"]=1, ["Attack Power"]=0.5, ["Hit Rating"]=0.7, ["Crit Rating"]=0.6, ["Haste Rating"]=0.5, ["Expertise Rating"]=0.5, ["Stamina"]=0.2}},
    {name="Combat", weights={["Weapon DPS"]=4, ["Strength"]=0.5, ["Agility"]=1, ["Attack Power"]=0.5, ["Hit Rating"]=0.7, ["Crit Rating"]=0.6, ["Haste Rating"]=0.5, ["Expertise Rating"]=0.5, ["Stamina"]=0.2}},
    {name="Subtlety", weights={["Weapon DPS"]=4, ["Strength"]=0.5, ["Agility"]=1, ["Attack Power"]=0.5, ["Hit Rating"]=0.7, ["Crit Rating"]=0.6, ["Haste Rating"]=0.5, ["Expertise Rating"]=0.5, ["Stamina"]=0.2}},
  }},
  {name="Shaman", specs={
    {name="Elemental", weights={["Spell Power"]=1, ["Spell Damage"]=1, ["Intellect"]=0.65, ["Spirit"]=0.15, ["Crit Rating"]=0.5, ["Hit Rating"]=0.6, ["Haste Rating"]=0.6, ["Nature Damage"]=0.85}},
    {name="Enhancement", weights={["Weapon DPS"]=4, ["Strength"]=1, ["Agility"]=0.65, ["Attack Power"]=0.5, ["Hit Rating"]=0.7, ["Crit Rating"]=0.6, ["Haste Rating"]=0.5, ["Expertise Rating"]=0.5, ["Stamina"]=0.2, ["Spell Power"]=0.35, ["Spell Damage"]=0.35, ["Intellect"]=0.3}},
    {name="Restoration", weights={["Healing Power"]=1, ["Spell Power"]=1, ["Intellect"]=0.75, ["Spirit"]=0.65, ["Mana per 5 sec"]=2, ["Crit Rating"]=0.3, ["Haste Rating"]=0.4}},
  }},
  {name="Warlock", specs={
    {name="Affliction", weights={["Spell Power"]=1, ["Spell Damage"]=1, ["Intellect"]=0.65, ["Spirit"]=0.15, ["Crit Rating"]=0.5, ["Hit Rating"]=0.6, ["Haste Rating"]=0.6, ["Shadow Damage"]=0.8, ["Fire Damage"]=0.25}},
    {name="Demonology", weights={["Spell Power"]=1, ["Spell Damage"]=1, ["Intellect"]=0.65, ["Spirit"]=0.15, ["Crit Rating"]=0.5, ["Hit Rating"]=0.6, ["Haste Rating"]=0.6, ["Shadow Damage"]=0.8, ["Fire Damage"]=0.25}},
    {name="Destruction", weights={["Spell Power"]=1, ["Spell Damage"]=1, ["Intellect"]=0.65, ["Spirit"]=0.15, ["Crit Rating"]=0.5, ["Hit Rating"]=0.6, ["Haste Rating"]=0.6, ["Shadow Damage"]=0.45, ["Fire Damage"]=0.65}},
  }},
  {name="Warrior", specs={
    {name="Arms", weights={["Weapon DPS"]=4, ["Strength"]=1, ["Agility"]=0.65, ["Attack Power"]=0.5, ["Hit Rating"]=0.7, ["Crit Rating"]=0.6, ["Haste Rating"]=0.5, ["Expertise Rating"]=0.5, ["Stamina"]=0.2}},
    {name="Fury", weights={["Weapon DPS"]=4, ["Strength"]=1, ["Agility"]=0.65, ["Attack Power"]=0.5, ["Hit Rating"]=0.7, ["Crit Rating"]=0.6, ["Haste Rating"]=0.5, ["Expertise Rating"]=0.5, ["Stamina"]=0.2}},
    {name="Protection", weights={["Stamina"]=1, ["Armor"]=0.06, ["Agility"]=0.65, ["Dodge Rating"]=0.7, ["Defense Rating"]=0.8, ["Strength"]=0.4, ["Health"]=0.1, ["Parry Rating"]=0.6, ["Block Rating"]=0.4, ["Block Value"]=0.35, ["Weapon DPS"]=1}},
  }},
}
