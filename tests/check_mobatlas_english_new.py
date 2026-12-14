"""In English mode, the overview, theme picker and new loot labels show no Russian."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
import re
r=Path(__file__).resolve().parents[1];l=LuaRuntime(unpack_returned_tuples=True)
for n in ['wow_mock','journal_mock']:l.execute((r/'tests'/f'{n}.lua').read_text())
l.execute("getmetatable(UIParent).__index.EnableMouseWheel=function() end;function GetLocale() return 'enUS' end;MobAtlasDB={language='enUS'}")
a=l.table();load=l.eval('function(s,a) assert(loadstring(s))("MobAtlas",a) end')
for n in (r/'MobAtlas/MobAtlas.toc').read_text().splitlines():
 if n.endswith('.lua'):load((r/'MobAtlas'/n).read_text(),a)
l.execute('''
local A=MobAtlas
UnitName=function() return 'Ivan' end;GetRealmName=function() return 'Forever' end;UnitLevel=function() return 22 end
UnitXP=function() return 3000 end;UnitXPMax=function() return 12000 end;GetXPExhaustion=function() return 6000 end;GetMoney=function() return 125000 end
GetInventoryItemDurability=function(slot) if slot==1 then return 5,50 end end
local skills={{'Professions',true,true},{'Tailoring',false,false,145,0,0,150},{'Skinning',false,false,70,0,0,75}}
GetNumSkillLines=function() return #skills end;GetSkillLineInfo=function(i) return unpack(skills[i]) end
A:Init();A.gearProfile=A.gearProfile or {'Shadow'}
A:OpenOverview();A.settings:Show();A:RefreshSettings();A.themeSelect.scripts.OnClick(A.themeSelect)
A:NoteTimePlayed(7200,600)
A.db.characters['Alt-Forever']={name='Alt',class='MAGE',level=40,money=500000};A:RefreshOverview()
''')
leftover=set()
for f in l.eval('MOCK.frames').values():
 text=f['text']
 if isinstance(text,str) and re.search('[а-яА-ЯёЁ]',text):
  p=f['parent'];visible=True
  while p is not None:
   if p['shown'] is False: visible=False;break
   p=p['parent']
  if visible and f['shown'] is not False:leftover.add(text)
for s in ['мало данных 1/22','У продавца · 1','Содержимое другого предмета','Сундук / объект: Chest','Шанс не измерен']:
 out=l.eval('function(s) return MobAtlas:L(s) end')(s)
 if re.search('[а-яА-ЯёЁ]',out):leftover.add(out)
assert not leftover,'untranslated: '+' | '.join(sorted(leftover))
print('PASS english new')
