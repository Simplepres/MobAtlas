from pathlib import Path
from lupa.lua51 import LuaRuntime
r=Path(__file__).resolve().parents[1];l=LuaRuntime(unpack_returned_tuples=True)
for n in ['wow_mock','journal_mock']:l.execute((r/'tests'/f'{n}.lua').read_text())
l.execute('getmetatable(UIParent).__index.EnableMouseWheel=function() end');a=l.table();load=l.eval('function(s,a) assert(loadstring(s))("MobAtlas",a) end')
for n in (r/'MobAtlas/MobAtlas.toc').read_text().splitlines():
 if n.endswith('.lua'):load((r/'MobAtlas'/n).read_text(),a)
l.execute('''
local A=MobAtlas;A:Init()
local function parse(line) local out={};A:ParseEquipLine(A:SearchText(line),out);return out end
assert(parse('Equip: Increases damage done by Shadow spells and effects by up to 12.').SHADOW_DAMAGE_DONE==12,'english shadow damage')
assert(parse('Если на персонаже: Увеличение урона, наносимого заклинаниями и эффектами темной магии, на 12 ед.').SHADOW_DAMAGE_DONE==12,'russian shadow damage')
assert(parse('Equip: Increases damage and healing done by magical spells and effects by up to 9.').SPELL_POWER==9,'generic spell power')
assert(parse('Equip: Increases healing done by spells and effects by up to 22.').HEALING_DONE==22,'healing')
assert(parse('Equip: Increases damage done by Frost spells and effects by up to 10.').FROST_DAMAGE_DONE==10,'frost damage')
assert(parse('Equip: Improves your chance to hit with spells by 1%.').HIT_SPELL_RATING==1,'spell hit percent')
assert(parse('Equip: Improves your chance to get a critical strike by 1%.').CRIT_MELEE_RATING==1,'melee crit percent')
assert(parse('Equip: Restores 4 mana per 5 sec.').MANA_REGENERATION==4,'mp5')
assert(parse('Equip: +20 Attack Power.').ATTACK_POWER==20,'attack power')
local shadow={school='SHADOW',weights={SPELL_DAMAGE=1,SPELL_HIT=1.5}}
local frost={school='FROST',weights={SPELL_DAMAGE=1,SPELL_HIT=1.5}}
local shadowItem={ITEM_MOD_SHADOW_DAMAGE_DONE_SHORT=12}
local frostItem={ITEM_MOD_FROST_DAMAGE_DONE_SHORT=12}
local genericItem={ITEM_MOD_SPELL_POWER_SHORT=9}
assert(A:ScoreGear(shadowItem,shadow)>A:ScoreGear(genericItem,shadow),'shadow priest values +12 shadow above +9 all spells')
assert(A:ScoreGear(frostItem,shadow)==0,'frost damage is worthless to a shadow priest')
assert(A:ScoreGear(frostItem,frost)==12,'frost damage counts for a frost mage')
local hit={ITEM_MOD_HIT_SPELL_RATING_SHORT=1}
local before=A:ScoreGear(hit,shadow);assert(before>=9,'one percent spell hit is worth several points in Classic')
GetSpellHitModifier=function() return 6 end;A.hitCoverage=nil
assert(A:ScoreGear(hit,shadow)<before/4,'hit above the cap loses most of its value')
GetSpellHitModifier=nil;A.hitCoverage=nil
MOCK.class='PRIEST';GetNumTalentTabs=function() return 1 end;GetNumTalents=function() return 1 end
GetTalentInfo=function() return 'Shadow Focus',nil,nil,nil,5 end
local melee,spell=A:TalentHit(shadow);assert(spell==10 and melee==0,'Shadow Focus counts as shadow spell hit')
local _,s2=A:TalentHit({school='HOLY',weights={}});assert(s2==0,'Shadow Focus does not help holy spells')
GetTalentInfo=function() return 'Средоточие тьмы',nil,nil,nil,3 end;local _,s3=A:TalentHit(shadow);assert(s3==6,'russian talent name')
MOCK.class='ROGUE';A.db.gearSpec=3;A:RefreshGearProfile()
MOCK.items[999901]={loc='INVTYPE_CHEST',level=10,stats={ITEM_MOD_AGILITY_SHORT=9},class=4,subclass=2};A.items[999901]={classID=4,subclass=2,name='Test',quality=2}
MOCK.items[999902]={loc='INVTYPE_CHEST',level=10,stats={ITEM_MOD_AGILITY_SHORT=2},class=4,subclass=2};A.items[999902]={classID=4,subclass=2,name='Worn',quality=1}
MOCK.equipped[5]=999902;function GetInventoryItemLink(_,slot) local id=MOCK.equipped[slot];return id and 'item:'..id end
local lines={};local add=A.AddTooltipLine;A.AddTooltipLine=function(_,t,text) lines[#lines+1]=text end
A:ItemUpgradeTooltip(GameTooltip,{id=999901});assert(lines[1] and lines[1]:find('^Следопыт · %+'),'bag and quest tooltips show the upgrade')
lines={};A.db.itemUpgrades=false;A:ItemUpgradeTooltip(GameTooltip,{id=999901});assert(#lines==0,'item scores can be turned off')
A.db.itemUpgrades=true;lines={};A:ItemUpgradeTooltip(GameTooltip,{id=2589});assert(#lines==0,'no line for non-gear')
A.AddTooltipLine=add
print('PASS passives')
''')
