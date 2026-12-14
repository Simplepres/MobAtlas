from pathlib import Path
from lupa.lua51 import LuaRuntime
r=Path(__file__).resolve().parents[1];l=LuaRuntime(unpack_returned_tuples=True)
for n in ['wow_mock','journal_mock']:l.execute((r/'tests'/f'{n}.lua').read_text())
l.execute('''local m=getmetatable(UIParent).__index;m.EnableMouseWheel=function() end
m.SetNormalTexture=function(s,t) s.normalTexture=t end;m.SetBackdrop=function(s,b) s.backdrop=b end
m.SetTextColor=function(s,r,g,b) s.color={r,g,b} end''')
a=l.table();load=l.eval('function(s,a) assert(loadstring(s))("MobAtlas",a) end')
for n in (r/'MobAtlas/MobAtlas.toc').read_text().splitlines():
 if n.endswith('.lua'):load((r/'MobAtlas'/n).read_text(),a)
art=r/'MobAtlas/Art'
themes=l.eval('MobAtlas.themes')
for theme_id in l.eval('MobAtlas.themeOrder').values():
 t=themes[theme_id]
 for key in ['panel','book','button','buttonDown']:
  rel=t[key].replace('Interface\\AddOns\\MobAtlas\\Art\\','').replace('\\','/')
  assert (art/rel).is_file(),f'{theme_id} {key} texture missing: {rel}'
l.execute('''
local A=MobAtlas;A:Init()
assert(A:Theme()==A.themes.folio and A.db.theme==nil,'existing players keep the original look')
local s=A.settings
assert(s.backdrop.bgFile:find('JournalPanel'),'folio panel art')
A.qualitySelect.scripts.OnClick(A.qualitySelect);assert(A.qualityMenu:IsShown())
A.specButton.scripts.OnClick(A.specButton);assert(A.specMenu:IsShown() and not A.qualityMenu:IsShown(),'opening one list closes the other')
A.themeSelect.scripts.OnClick(A.themeSelect);assert(A.themeMenu:IsShown() and not A.specMenu:IsShown(),'theme list closes the spec list')
A.themeSelect.scripts.OnClick(A.themeSelect);assert(not A.themeMenu:IsShown(),'second click closes the list')
A:SetTheme('clean')
assert(A.db.theme=='clean' and s.backdrop.bgFile:find('Themes\\\\clean\\\\Panel') and s.backdrop.edgeSize==1,'panel switches to the clean theme')
assert(A.themeSelect.normalTexture:find('Themes\\\\clean\\\\Button'),'buttons switch art')
assert(A.themeSelect:GetText():find('Чистый'),'selector names the theme')
assert(s.themeAccent and s.themeAccent:IsShown(),'flat themes draw a thin accent line')
A:OpenAtlas();assert(A.atlas.backdrop.bgFile:find('Themes\\\\clean\\\\Book') and A.atlas.themePanes[1]:IsShown(),'atlas uses the themed book')
A:SetTheme('folio');assert(A.atlas.backdrop.bgFile:find('AtlasBook') and not A.atlas.themePanes[1]:IsShown() and not s.themeAccent:IsShown(),'back to folio')
A:SetTheme('nope');assert(A.db.theme=='folio','unknown themes are ignored')
A.db.theme='gone';assert(A:Theme()==A.themes.folio,'a removed theme falls back to folio')
print('PASS theme')
''')
