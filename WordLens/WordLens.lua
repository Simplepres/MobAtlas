local _,L=...
local db
local langs={'EN','RU','FR'}
local locale=({ruRU=2,frFR=3})[GetLocale()] or 1
local keys={IsAltKeyDown,IsControlKeyDown,IsShiftKeyDown}
local accents={}
local upper='АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯÀÂÄÆÇÉÈÊËÎÏÔÖÙÛÜŸŒ'
local lower='абвгдеёжзийклмнопрстуфхцчшщъыьэюяàâäæçéèêëîïôöùûüÿœ'
for i=1,#upper,2 do accents[upper:sub(i,i+1)]=lower:sub(i,i+1) end
local function fold(s)
 return (s:gsub('[A-Z]',string.lower):gsub('[\194-\223][\128-\191]',accents))
end
local function split(s) return {strsplit('\t',s)} end
local basic={}
for line in ([[
Damage	Урон	Dégâts
Armor	Броня	Armure
Strength	Сила	Force
Agility	Ловкость	Agilité
Intellect	Интеллект	Intelligence
Stamina	Выносливость	Endurance
Spirit	Дух	Esprit
Requires Level	Требуется уровень	Niveau requis
Sell Price	Цена продажи	Prix de vente
Binds when equipped	Становится персональным при надевании	Lié quand équipé
Binds when picked up	Становится персональным при поднятии	Lié quand ramassé
Accept	Принять	Accepter
Decline	Отклонить	Refuser
Quest Log	Журнал заданий	Journal des quêtes
Sword	Меч	Épée
Wolf	Волк	Loup
Chest	Грудь	Torse
Head	Голова	Tête
Health	Здоровье	Vie
Level	Уровень	Niveau
Backpack	Рюкзак	Sac à dos
]]):gmatch('[^\n]+') do
 for _,s in ipairs(split(line)) do basic[fold(s)]=line end
end
local function lookup(s,lang)
 local k=fold(s)
 if basic[k] then return basic[k] end
 local ix=L.index[lang]
 local lo,hi=1,#ix
 while lo<=hi do
  local m=math.floor((lo+hi)/2)
  local row=L.rows[ix[m]]
  local v=fold(split(row)[lang])
  if v==k then return row elseif v<k then lo=m+1 else hi=m-1 end
 end
end
local function translate(s)
 if type(s)~='string' or issecretvalue and issecretvalue(s) then return end
 s=s:gsub('|c%x%x%x%x%x%x%x%x',''):gsub('|r',''):gsub('|T.-|t',''):gsub('|A.-|a',''):gsub('|H.-|h(.-)|h','%1'):gsub('[ \t\r\n]+',' '):match('^[ \t\r\n]*(.-)[ \t\r\n]*$')
 if s=='' or #s>500 then return end
 local lang=db.source==0 and locale or db.source
 local function find(t)
  local row=lookup(t,lang)
  if row then return row,lang end
 end
 local r=find(s)
 if r then return r,lang end
 local label=s:match('^([^:]+):') or s:match('^%+?[%d.,]+[ \t\r\n]+(.+)$') or s:match('^(.+)[ \t\r\n]+%d+$')
 if label then return find(label) end
end
L.translate=translate
local function panel(w,h)
 local f=CreateFrame('Frame',nil,UIParent,'BackdropTemplate')
 f:SetSize(w,h)
 f:SetClampedToScreen(true)
 f:SetBackdrop({bgFile='Interface\\Buttons\\WHITE8X8',edgeFile='Interface\\Tooltips\\UI-Tooltip-Border',edgeSize=12})
 f:SetBackdropColor(.045,.065,.09,.97)
 f:SetBackdropBorderColor(.85,.65,.32)
 f:Hide()
 return f
end
local function label(f,x,y,w,font)
 local t=f:CreateFontString(nil,'OVERLAY',font or 'GameFontNormal')
 t:SetPoint('TOPLEFT',x,-y)
 t:SetWidth(w)
 t:SetJustifyH('LEFT')
 return t
end
local function button(f,x,y,w,title,fn)
 local b=CreateFrame('Button',nil,f,'UIPanelButtonTemplate')
 b:SetPoint('TOPLEFT',x,-y)
 b:SetSize(w,26)
 b:SetText(title)
 b:SetScript('OnClick',fn)
 return b
end
local book=panel(426,318)
book:SetPoint('CENTER')
book:SetFrameStrata('DIALOG')
book:EnableMouse(true)
book:SetMovable(true)
book:RegisterForDrag('LeftButton')
book:SetScript('OnDragStart',book.StartMoving)
book:SetScript('OnDragStop',book.StopMovingOrSizing)
label(book,18,16,340,'GameFontNormalLarge'):SetText('WordLens   /   Мой словарь')
button(book,380,10,32,'X',function() book:Hide() end)
local card=panel(300,78)
card:SetFrameStrata('TOOLTIP')
local original=label(card,14,12,230,'GameFontHighlight')
local result=label(card,14,36,270,'GameFontNormalLarge')
local title=label(book,18,104,385,'GameFontHighlightLarge')
local answer=label(book,18,160,385,'GameFontNormalLarge')
local count=label(book,18,283,185)
local pos,show=1,false
local source,target,key,flip,star
local active
local function refresh()
 source:SetText('С  '..(langs[db.source] or 'WoW'))
 target:SetText('На  '..langs[db.target])
 key:SetText(({'Alt','Ctrl','Shift'})[db.key])
 local n=#db.words
 pos=math.max(1,math.min(pos,n))
 local pair=db.words[pos]
 local words=pair and split(pair.row)
 title:SetText(words and words[pair.from] or 'Зажми клавишу и наведи курсор на текст.')
 answer:SetText(words and (show and words[pair.to] or 'Вспомни перевод') or 'Нажми + на подсказке, чтобы сохранить слово.')
 count:SetText(n>0 and (pos..' / '..n..'    '..langs[pair.from]..' > '..langs[pair.to]) or 'Словарь пуст')
 flip:SetText(show and 'Скрыть' or 'Перевод')
end
local function change()
 if (db.source==0 and locale or db.source)==db.target then db.target=db.target%3+1 end
 card:Hide()
 refresh()
end
source=button(book,16,54,123,'',function() db.source=(db.source+1)%4 change() end)
target=button(book,150,54,123,'',function() repeat db.target=db.target%3+1 until db.target~=(db.source==0 and locale or db.source) change() end)
key=button(book,284,54,125,'',function() db.key=db.key%3+1 change() end)
local function move(d)
 if #db.words>0 then pos=(pos-1+d)%#db.words+1 end
 show=false refresh()
end
button(book,16,237,92,'<',function() move(-1) end)
flip=button(book,116,237,194,'',function() show=not show refresh() end)
button(book,318,237,91,'>',function() move(1) end)
button(book,294,276,115,'Удалить',function()
 if db.words[pos] then table.remove(db.words,pos) show=false refresh() end
end)
local function saved()
 for i,p in ipairs(db.words) do
  if p.row==active.row and p.from==active.from and p.to==active.to then return i end
 end
end
star=button(card,252,6,36,'+',function()
 if not active then return end
 pos=saved() or #db.words+1
 db.words[pos]=active
 star:SetText('OK')
 show=false refresh()
end)
local ruler=UIParent:CreateFontString(nil,'OVERLAY','GameFontNormal')
ruler:Hide()
local function under(region)
 if not region or not region.GetText or not region:IsVisible() then return end
 local x,y=GetCursorPosition()
 local scale=region:GetEffectiveScale()
 local top,bottom=region:GetTop(),region:GetBottom()
 if top and bottom and y>=bottom*scale and y<=top*scale and
  (x>=region:GetLeft()*scale and x<=region:GetRight()*scale) then
  local raw=region:GetText()
  local row,lang=translate(raw)
  if row then return row,lang end
  if not raw or #raw>500 or region:GetNumLines()~=1 then return end
  local text=raw:gsub('|c%x%x%x%x%x%x%x%x',''):gsub('|r','')
  if text:find('|',1,true) then return end
  ruler:SetFont(region:GetFont())
  ruler:SetText(text)
  local spare=region:GetWidth()-ruler:GetStringWidth()
  local align=region:GetJustifyH()
  local dx=x/scale-region:GetLeft()-(align=='CENTER' and spare/2 or align=='RIGHT' and spare or 0)
  for a,b in text:gmatch("()[%a\128-\255'-]+()") do
   ruler:SetText(text:sub(1,b-1))
   if dx<=ruler:GetStringWidth() then
    ruler:SetText(text:sub(1,a-1))
    if dx>=ruler:GetStringWidth() then return translate(text:sub(a,b-1)) end
    break
   end
  end
 end
end
local function scan()
 local f=GetMouseFoci and GetMouseFoci()[1] or GetMouseFocus and GetMouseFocus()
 if f==star then return end
 if GameTooltip:IsShown() then
  for i=1,GameTooltip:NumLines() do
   for _,side in ipairs({'Left','Right'}) do
    local r,l=under(_G['GameTooltipText'..side..i])
    if r then return r,l end
   end
  end
 end
 for depth=1,3 do
  if not f or f==UIParent or f==WorldFrame then break end
  if f.GetRegions then
   for _,v in ipairs({f:GetRegions()}) do
    if v:IsObjectType('FontString') then
     local r,l=under(v)
     if r then return r,l end
    end
   end
  end
  if depth==1 and f.GetText and not f:IsObjectType('EditBox') then
   local r,l=translate(f:GetText())
   if r then return r,l end
  end
  f=f:GetParent()
 end
 if GameTooltip:IsShown() and GameTooltipTextLeft1 then return translate(GameTooltipTextLeft1:GetText()) end
end
local elapsed,untilTime=0,0
local function update(_,dt)
 if not card:IsShown() and not keys[db.key]() then return end
 elapsed=elapsed+dt
 if elapsed<.12 then return end
 elapsed=0
 if card:IsShown() and star:IsMouseOver() then untilTime=GetTime()+.6 return end
 local ok,row,from
 if keys[db.key]() then ok,row,from=pcall(scan) end
 if not ok or not row then
  if GetTime()>untilTime then card:Hide() end
  return
 end
 untilTime=GetTime()+1.6
 if card:IsShown() and active.row==row and active.from==from and active.to==db.target then return end
 active={row=row,from=from,to=db.target}
 local words=split(row)
 original:SetText(words[from])
 result:SetText(words[db.target])
 result:ClearAllPoints()
 result:SetPoint('TOPLEFT',14,-math.max(36,original:GetStringHeight()+18))
 card:SetHeight(math.max(36,original:GetStringHeight()+18)+result:GetStringHeight()+14)
 star:SetText(saved() and 'OK' or '+')
 local x,y=GetCursorPosition()
 local s=UIParent:GetEffectiveScale()
 card:ClearAllPoints()
 card:SetPoint('BOTTOMLEFT',UIParent,'BOTTOMLEFT',x/s-264,y/s+16)
 card:Show()
end
local events=CreateFrame('Frame')
events:RegisterEvent('PLAYER_LOGIN')
events:SetScript('OnEvent',function()
 WordLensDB=WordLensDB or {source=0,target=locale==2 and 1 or 2,key=1,words={}}
 db=WordLensDB
 change()
 SLASH_WORDLENS1='/wl'
 SLASH_WORDLENS2='/wordlens'
 SlashCmdList.WORDLENS=function() refresh() book:SetShown(not book:IsShown()) end
 events:SetScript('OnUpdate',update)
end)
