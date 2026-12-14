from pathlib import Path
from lupa.lua51 import LuaRuntime
r=Path(__file__).resolve().parents[1];l=LuaRuntime(unpack_returned_tuples=True)
for n in ['wow_mock','journal_mock']:l.execute((r/'tests'/f'{n}.lua').read_text())
l.execute('getmetatable(UIParent).__index.EnableMouseWheel=function() end');a=l.table();load=l.eval('function(s,a) assert(loadstring(s))("MobAtlas",a) end')
for n in (r/'MobAtlas/MobAtlas.toc').read_text().splitlines():
 if n.endswith('.lua'):load((r/'MobAtlas'/n).read_text(),a)
l.execute('''
local A=MobAtlas
UnitName=function() return 'Ivan' end;GetRealmName=function() return 'Forever' end;UnitLevel=function() return 22 end;GetMaxPlayerLevel=function() return 60 end
UnitXP=function() return 3000 end;UnitXPMax=function() return 12000 end;GetXPExhaustion=function() return 6000 end
local money=125000;GetMoney=function() return money end;GetCoinTextureString=nil
local durability={[1]={10,50},[5]={90,100},[7]={70,70}}
GetInventoryItemDurability=function(slot) local d=durability[slot];if d then return d[1],d[2] end end
local bags={[0]={{itemID=2589,stackCount=4,quality=1},{itemID=4865,stackCount=3,quality=0},false,false},[1]={{itemID=3300,stackCount=1,quality=0,hasNoValue=true},false}}
C_Container={GetContainerNumSlots=function(bag) return bags[bag] and #bags[bag] or 0 end,
 GetContainerNumFreeSlots=function(bag) local n=0;for _,v in ipairs(bags[bag] or {}) do if not v then n=n+1 end end;return n,0 end,
 GetContainerItemInfo=function(bag,slot) local v=(bags[bag] or {})[slot];return v or nil end,
 UseContainerItem=function(bag,slot) MOCK.sold=(MOCK.sold or 0)+1;bags[bag][slot]=false end}
C_Item.GetItemInfo=nil;GetItemInfo=function(id) if id==4865 then return 'Ruined Pelt',nil,0,nil,nil,nil,nil,nil,nil,nil,5 end;return 'Item',nil,1,nil,nil,nil,nil,nil,nil,nil,10 end
local skills={{'Professions',true,true},{'Tailoring',false,false,145,0,0,150},{'Skinning',false,false,40,0,0,75},{'Secondary Skills',true,true},{'First Aid',false,false,75,0,0,75},{'Languages',true,true},{'Common',false,false,300,0,0,300}}
GetNumSkillLines=function() return #skills end;GetSkillLineInfo=function(i) return unpack(skills[i]) end
A:Init()
A:OpenOverview();local f=A.overview;assert(f:IsShown(),'overview opens')
assert(f.name:GetText():find('Ivan') and f.name:GetText():find('22'),'name and level')
assert(math.abs(f.xp.value-.25)<.001 and math.abs(f.xp.restValue-.75)<.001,'xp bar shows level progress and rest')
assert(f.xpText:GetText():find('25%%') and f.xpText:GetText():find('50%%'),'xp text shows rest share')
assert(f.money.value:GetText():find('12з'),'gold')
local avg,low=A:Durability();assert(math.floor(low)==20 and math.floor(avg+.5)==77,'durability average and worst item')
local free,total,junk,value=A:BagSpace();assert(free==3 and total==6 and #junk==1 and value==15,'bag space and sellable grey items (no-value greys skipped)')
assert(f.profs[1].name:GetText()=='Tailoring' and f.profs[1].value:GetText()=='145 / 150' and f.profs[2].name:GetText()=='First Aid','professions sorted, languages excluded')
local next=A:NextProfessionRank({rank=145,max=150},22);assert(next.name=='Умелец' and next.ready,'expert rank is next and ready at 22')
assert(not A:NextProfessionRank({rank=195,max=225},30).ready,'artisan needs level 35')
local text={};for _,tip in ipairs(f.tips) do if tip:IsShown() then text[#text+1]=tip:GetText() end end;text=table.concat(text,'\\n')
assert(text:find('Почини'),'repair tip for a nearly broken item')
assert(text:find('учителю'),'trainer tip for a capped profession')
assert(text:find('отдыха'),'rested xp tip')
assert(not f.sell.enabled and not f.repair.enabled,'merchant buttons are off away from a merchant')
assert(A:SellJunk()==0,'no selling without a merchant')
A.atMerchant=true;GetRepairAllCost=function() return 2500,true end;CanMerchantRepair=function() return true end;RepairAllItems=function() MOCK.repaired=true end
A:RefreshOverview();assert(f.sell.enabled and f.repair.enabled,'merchant buttons turn on at a merchant')
f.sell.scripts.OnClick(f.sell);assert(MOCK.sold==1,'sells the grey item only')
f.repair.scripts.OnClick(f.repair);assert(MOCK.repaired,'repairs')
money=140000;A:RefreshOverview();assert(f.money.value:GetText():find('%+'),'session gain shown')
assert(A.db.characters['Ivan-Forever'].level==22,'snapshot saved')
A.db.characters['Alt-Forever']={name='Alt',class='MAGE',level=40,money=500000}
A:NoteTimePlayed(90061,3600);assert(f.played.value:GetText():find('1 д 1 ч'),'time played')
assert(f.alts[1]:GetText():find('Alt') and f.alts[1]:GetText():find('40'),'alts listed')
SlashCmdList.MOBATLAS('hero');assert(not f:IsShown(),'slash command toggles the overview')
print('PASS overview')
''')
