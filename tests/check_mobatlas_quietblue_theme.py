"""MobAtlas follows Quiet Blue's window theme when Quiet Blue is installed and keeps its own
"Следопыт" style without it."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
r=Path(__file__).resolve().parents[1]


def runtime(with_quiet_blue):
 l=LuaRuntime(unpack_returned_tuples=True)
 for n in ['wow_mock','journal_mock']:l.execute((r/'tests'/f'{n}.lua').read_text())
 l.execute('''local m=getmetatable(UIParent).__index;m.EnableMouseWheel=function() end
m.SetNormalTexture=function(s,t) s.normalTexture=t end;m.SetBackdrop=function(s,b) s.backdrop=b end
m.SetTextColor=function(s,r,g,b) s.color={r,g,b} end''')
 if with_quiet_blue:
  # Minimal stand-in for QuietBlue/WindowThemes.lua: same fields, a listener list and Set().
  l.execute(r'''
local function theme(id,accent)
 local d='Interface\\AddOns\\QuietBlue\\Media\\Windows\\'..id..'\\'
 return {id=id,flat=true,edge='Interface\\Buttons\\WHITE8X8',edgeSize=1,border={0,0,0,.95},accent=accent,
  title={1,.85,.5},text={.9,.9,.9},muted={.7,.7,.7},buttonText={1,.9,.8},row={.4,.5,.7},rowHover=accent,hover={accent[1],accent[2],accent[3],.12},
  panel=d..'Panel.tga',book=d..'Book.tga',button=d..'Button.tga',buttonDown=d..'ButtonDown.tga'}
end
local W={byId={atlas=theme('atlas',{.94,.75,.36}),forge=theme('forge',{1,.55,.19})},listeners={},current='atlas'}
function W.Current() return W.byId[W.current] end
function W.OnChange(fn) W.listeners[#W.listeners+1]=fn end
function W.Set(id) W.current=id;for _,fn in ipairs(W.listeners) do fn(W.byId[id]) end end
QuietBlue={WindowThemes=W}
''')
 a=l.table();load=l.eval('function(s,a) assert(loadstring(s))("MobAtlas",a) end')
 for n in (r/'MobAtlas/MobAtlas.toc').read_text().splitlines():
  if n.endswith('.lua'):load((r/'MobAtlas'/n).read_text(),a)
 return l


l=runtime(False)
for key in ['panel','book','button','buttonDown']:
 rel=l.eval(f'MobAtlas.themes.atlas.{key}').replace('Interface\\AddOns\\MobAtlas\\Art\\','').replace('\\','/')
 assert (r/'MobAtlas/Art'/rel).is_file(),f'own style texture missing: {rel}'
l.execute('''
local A=MobAtlas;A:Init()
assert(A:Theme()==A.themes.atlas,'without Quiet Blue MobAtlas keeps its own style')
assert(A.settings.backdrop.bgFile:find('MobAtlas\\\\Art\\\\Style\\\\Panel'),'own panel art')
''')

l=runtime(True)
l.execute('''
local A=MobAtlas;A:Init()
local t,id=A:Theme()
assert(id=='atlas' and t==QuietBlue.WindowThemes.byId.atlas,'Quiet Blue theme is used')
assert(A.settings.backdrop.bgFile:find('QuietBlue\\\\Media\\\\Windows\\\\atlas\\\\Panel'),'settings use Quiet Blue art')
A:OpenAtlas();assert(A.atlas.backdrop.bgFile:find('Windows\\\\atlas\\\\Book') and A.atlas.themePanes[1]:IsShown(),'atlas book follows Quiet Blue')
QuietBlue.WindowThemes.Set('forge')
assert(A.settings.backdrop.bgFile:find('Windows\\\\forge\\\\Panel'),'a theme change restyles open windows')
assert(A.atlas.backdrop.bgFile:find('Windows\\\\forge\\\\Book'),'atlas restyled')
assert(#QuietBlue.WindowThemes.listeners==1,'MobAtlas registers one listener')
''')
print('PASS quietblue theme')
