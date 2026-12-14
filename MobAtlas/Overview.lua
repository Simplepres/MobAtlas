local _,A=...
-- Character overview: level and rest, money, gear wear, bag room, time played,
-- professions with their next trainer rank, simple next steps and the account's
-- other characters. Everything here is read from the game; nothing is sent anywhere.
local flat='Interface\\Buttons\\WHITE8X8'
local ranks={{75,'Ученик',1,0},{150,'Подмастерье',10,50},{225,'Умелец',20,125},{300,'Мастер',35,200}}
A.professionRanks=ranks
local classNames={WARRIOR='Воин',PALADIN='Паладин',HUNTER='Охотник',ROGUE='Разбойник',PRIEST='Жрец',SHAMAN='Шаман',MAGE='Маг',WARLOCK='Чернокнижник',DRUID='Друид'}
local function className_(class)
 if not class then return '' end
 if A:GetLanguage()=='ruRU' then return classNames[class] or class end
 return class:sub(1,1)..class:sub(2):lower()
end
local professionSections={['Professions']=true,['Secondary Skills']=true,['Профессии']=true,['Вторичные навыки']=true}

function A:Money(copper)
 copper=math.max(0,math.floor(tonumber(copper) or 0))
 local text=self:Safe(GetCoinTextureString,copper)
 if type(text)=='string' then return text end
 local g,s,c=math.floor(copper/10000),math.floor(copper/100)%100,copper%100
 local en=self:GetLanguage()~='ruRU';local gl,sl,cl=en and 'g' or 'з',en and 's' or 'с',en and 'c' or 'м'
 return (g>0 and (g..gl..' ') or '')..((g>0 or s>0) and (s..sl..' ') or '')..c..cl
end
local function shortTime(seconds)
 seconds=math.floor(tonumber(seconds) or 0)
 local d,h,m=math.floor(seconds/86400),math.floor(seconds/3600)%24,math.floor(seconds/60)%60
 if d>0 then return d..' д '..h..' ч' end
 if h>0 then return h..' ч '..m..' мин' end
 return m..' мин'
end
A.ShortTime=function(_,s) return shortTime(s) end

function A:CharacterKey()
 local name=self:Safe(UnitName,'player');local realm=self:Safe(GetRealmName)
 if type(name)~='string' then return end
 return name..'-'..(type(realm)=='string' and realm or '')
end
function A:Durability()
 local lowest,worst,cur,max=nil,nil,0,0
 for slot=1,18 do
  local c,m=self:Safe(GetInventoryItemDurability,slot)
  if type(c)=='number' and type(m)=='number' and m>0 then
   cur=cur+c;max=max+m
   local pct=c/m*100
   if not lowest or pct<lowest then lowest=pct;worst=slot end
  end
 end
 return max>0 and cur/max*100 or nil,lowest,worst
end
local function containerSlots(bag)
 if C_Container and C_Container.GetContainerNumSlots then return A:Safe(C_Container.GetContainerNumSlots,bag) end
 return A:Safe(GetContainerNumSlots,bag)
end
local function containerFree(bag)
 if C_Container and C_Container.GetContainerNumFreeSlots then return A:Safe(C_Container.GetContainerNumFreeSlots,bag) end
 return A:Safe(GetContainerNumFreeSlots,bag)
end
function A:ContainerItem(bag,slot)
 if C_Container and C_Container.GetContainerItemInfo then
  local info=self:Safe(C_Container.GetContainerItemInfo,bag,slot)
  if type(info)=='table' then return info.itemID,info.stackCount or 1,info.quality,info.hasNoValue,info.hyperlink end
  return
 end
 local _,count,_,quality,_,_,link,_,noValue,itemID=self:Safe(GetContainerItemInfo,bag,slot)
 return itemID,count or 1,quality,noValue,link
end
function A:SellPrice(itemID)
 -- Safe() keeps only eight returns; the sell price is the eleventh.
 local getter=C_Item and C_Item.GetItemInfo or GetItemInfo
 if type(getter)~='function' then return 0 end
 local ok,price=pcall(function() return select(11,getter(itemID)) end)
 return ok and tonumber(price) or 0
end
-- Free and total slots in ordinary bags (quivers, soul and herb bags are not counted),
-- plus the grey items that a merchant would buy.
function A:BagSpace()
 local free,total,junk,junkValue=0,0,{},0
 for bag=0,4 do
  local slots=containerSlots(bag)
  local f,kind=containerFree(bag)
  if type(slots)=='number' and slots>0 and (kind==nil or kind==0) then total=total+slots;free=free+(tonumber(f) or 0) end
  for slot=1,(type(slots)=='number' and slots or 0) do
   local itemID,count,quality,noValue=self:ContainerItem(bag,slot)
   if itemID and quality==0 and not noValue then
    local value=self:SellPrice(itemID)*(count or 1)
    if value>0 then junk[#junk+1]={bag=bag,slot=slot,itemID=itemID,value=value};junkValue=junkValue+value end
   end
  end
 end
 return free,total,junk,junkValue
end
function A:ProfessionLines()
 local rows={}
 for _,line in ipairs(self:SkillLines()) do
  if line.id or professionSections[line.section] then rows[#rows+1]=line end
 end
 table.sort(rows,function(a,b) if (a.max>=75)~=(b.max>=75) then return a.max>=75 end;return a.rank>b.rank end)
 return rows
end
-- The next trainer rank for a skill, and whether the character can learn it now.
function A:NextProfessionRank(line,level)
 for _,r in ipairs(ranks) do
  if r[1]>line.max then return {cap=r[1],name=r[2],level=r[3],skill=r[4],ready=level>=r[3] and line.rank>=r[4]} end
 end
end
function A:SaveCharacterSnapshot()
 local key=self:CharacterKey();if not key or not self.db then return end
 self.db.characters=self.db.characters or {}
 local _,class=self:Safe(UnitClass,'player')
 local entry=self.db.characters[key] or {}
 local className=self:Safe(UnitClass,'player');entry.name=self:Safe(UnitName,'player');entry.realm=self:Safe(GetRealmName);entry.class=class;entry.className=type(className)=='string' and className or entry.className
 entry.level=tonumber((self:Safe(UnitLevel,'player'))) or entry.level;entry.money=tonumber((self:Safe(GetMoney))) or entry.money
 entry.updated=tonumber((self:Safe(time))) or entry.updated
 local profs={};for _,line in ipairs(self:ProfessionLines()) do if line.max>=75 then profs[#profs+1]={line.name,line.rank,line.max} end end
 if #profs>0 then entry.profs=profs end
 self.db.characters[key]=entry
 return entry
end
function A:NoteTimePlayed(total,level)
 if not self.db then return end
 local entry=self:SaveCharacterSnapshot();if not entry then return end
 entry.played=tonumber(total);entry.playedLevel=tonumber(level);entry.playedAt=tonumber((self:Safe(time)))
 self.playedRequested=nil
 if self.overview and self.overview:IsShown() then self:RefreshOverview() end
end
-- Short, practical suggestions from what the game shows right now.
function A:OverviewTips()
 local tips={}
 local level=tonumber((self:Safe(UnitLevel,'player'))) or 1
 local maxLevel=tonumber((self:Safe(GetMaxPlayerLevel))) or 60
 local average,lowest=self:Durability()
 if lowest and lowest<25 then tips[#tips+1]={'Почини снаряжение: одна вещь почти сломана ('..math.floor(lowest)..'%).',{1,.45,.35}}
 elseif average and average<60 then tips[#tips+1]={'Снаряжение изношено на '..math.floor(100-average)..'%. Почини у ближайшего торговца.',{1,.75,.35}} end
 local free,total,junk,junkValue=self:BagSpace()
 if total>0 and free<=3 then tips[#tips+1]={'В сумках осталось '..free..' мест.'..(junkValue>0 and (' Серые вещи стоят '..self:Money(junkValue)..'.') or ''),{1,.75,.35}}
 elseif junkValue>0 and #junk>=5 then tips[#tips+1]={'Серых вещей на продажу: '..#junk..', на '..self:Money(junkValue)..'.'} end
 if level<maxLevel then
  local rest=tonumber((self:Safe(GetXPExhaustion))) or 0;local need=tonumber((self:Safe(UnitXPMax,'player'))) or 0
  if rest>0 and need>0 then tips[#tips+1]={'Бонус отдыха: ещё '..math.floor(rest/need*100+.5)..'% уровня с двойным опытом за мобов.',{.55,.8,1}} end
 end
 for _,line in ipairs(self:ProfessionLines()) do
  if line.max>=75 and line.max<300 and line.rank>=line.max-10 then
   local nextRank=self:NextProfessionRank(line,level)
   if nextRank then
    if nextRank.ready then tips[#tips+1]={line.name..' '..line.rank..'/'..line.max..': пора к учителю за рангом «'..nextRank.name..'».',{.6,1,.6}}
    elseif level<nextRank.level then tips[#tips+1]={line.name..' '..line.rank..'/'..line.max..': ранг «'..nextRank.name..'» откроется на '..nextRank.level..' ур.'} end
   end
  end
 end
 if self.gearProfile and level<maxLevel then tips[#tips+1]={'Лучшие вещи для «'..self.gearProfile[1]..'» на твоём уровне: атлас, раздел «Для меня».'} end
 return tips
end

local function bar(parent,x,y,w,h)
 local b=CreateFrame('Frame',nil,parent,'BackdropTemplate');b:SetPoint('TOPLEFT',x,y);b:SetSize(w,h)
 b:SetBackdrop({bgFile=flat,edgeFile=flat,edgeSize=1});b:SetBackdropColor(0,0,0,.45);b:SetBackdropBorderColor(0,0,0,.9)
 b.rest=b:CreateTexture(nil,'ARTWORK');b.rest:SetPoint('TOPLEFT',1,-1);b.rest:SetHeight(h-2)
 b.fill=b:CreateTexture(nil,'OVERLAY');b.fill:SetPoint('TOPLEFT',1,-1);b.fill:SetHeight(h-2)
 b.width=w-2
 function b:SetValues(value,rest,color,restColor)
  value=math.max(0,math.min(1,value or 0));rest=math.max(value,math.min(1,rest or 0))
  self.fill:SetWidth(math.max(.01,self.width*value));self.fill:SetColorTexture(color[1],color[2],color[3],1);self.fill:SetShown(value>0)
  self.rest:SetWidth(math.max(.01,self.width*rest));local rc=restColor or color;self.rest:SetColorTexture(rc[1],rc[2],rc[3],.45);self.rest:SetShown(rest>value)
  self.value=value;self.restValue=rest
 end
 return b
end
function A:CreateOverview()
 local ui=self.ui;local label,button=ui.label,ui.button
 local f=ui.panel('MobAtlasOverview',UIParent,460,640);self.overview=f
 f:SetPoint('CENTER');f:SetFrameStrata('DIALOG');f:EnableMouse(true);f:SetMovable(true);f:SetClampedToScreen(true);f:RegisterForDrag('LeftButton')
 f:SetScript('OnDragStart',function() f:StartMoving() end);f:SetScript('OnDragStop',function() f:StopMovingOrSizing() end)
 f:SetScale(math.min(1,(UIParent:GetHeight()-30)/640));tinsert(UISpecialFrames,'MobAtlasOverview')
 label(f,'Следопыт · персонаж',18,-15,320,16,{1,.79,.32})
 local close=CreateFrame('Button',nil,f,'UIPanelCloseButton');close:SetPoint('TOPRIGHT',-4,-4);close:SetScript('OnClick',function() f:Hide() end)
 f.name=label(f,'',18,-52,424,14);f.name:SetWordWrap(false)
 f.zone=label(f,'',18,-71,424,10,{.72,.75,.68});f.zone:SetWordWrap(false)
 f.xp=bar(f,18,-90,424,12)
 f.xpText=label(f,'',18,-106,424,10,{.72,.75,.68})
 local function cell(x,y,title)
  local c={title=label(f,title,x,y,200,10,{.72,.75,.68}),value=label(f,'',x,y-14,200,13)};c.value:SetWordWrap(false);return c
 end
 f.money=cell(18,-132,'Золото');f.durability=cell(240,-132,'Прочность')
 f.bags=cell(18,-170,'Сумки');f.played=cell(240,-170,'Время в игре')
 f.playedButton=CreateFrame('Button',nil,f);f.playedButton:SetPoint('TOPLEFT',236,-128);f.playedButton:SetSize(206,34)
 f.playedButton:SetScript('OnClick',function() self.playedRequested=true;self:Safe(RequestTimePlayed);self:RefreshOverview() end)
 f.playedButton:SetScript('OnEnter',function(b) GameTooltip:SetOwner(b,'ANCHOR_RIGHT');self:AddTooltipLine(GameTooltip,'Нажми, чтобы узнать время в игре');GameTooltip:Show() end)
 f.playedButton:SetScript('OnLeave',function() GameTooltip:Hide() end)
 local function section(text,y)
  label(f,text,18,y,300,12,{1,.79,.32})
  local rule=f:CreateTexture(nil,'ARTWORK');self:SkinRule(rule,.22);rule:SetPoint('TOPLEFT',18,y-18);rule:SetSize(424,1)
 end
 section('Профессии',-214)
 f.profs={}
 for i=1,6 do
  local y=-240-(i-1)*24
  local row={name=label(f,'',18,y,170,11),value=label(f,'',372,y,70,11),bar=bar(f,190,y-4,176,7)}
  row.value:SetJustifyH('RIGHT');row.name:SetWordWrap(false);f.profs[i]=row
 end
 f.noProfs=label(f,'Профессий пока нет. Учителя есть в каждой столице.',18,-240,424,11,{.72,.75,.68})
 section('Что дальше',-392)
 f.tips={}
 for i=1,5 do f.tips[i]=label(f,'',18,-418-(i-1)*20,424,11);f.tips[i]:SetWordWrap(false) end
 section('Другие персонажи',-526)
 f.alts={}
 for i=1,3 do f.alts[i]=label(f,'',18,-552-(i-1)*16,424,11);f.alts[i]:SetWordWrap(false) end
 f.sell=button(f,'',18,-604,206,function() self:SellJunk() end)
 f.repair=button(f,'',236,-604,206,function() self:RepairGear() end)
 f:RegisterEvent('MERCHANT_SHOW');f:RegisterEvent('MERCHANT_CLOSED');f:RegisterEvent('PLAYER_MONEY');f:RegisterEvent('BAG_UPDATE_DELAYED');f:RegisterEvent('UPDATE_INVENTORY_DURABILITY');f:RegisterEvent('PLAYER_XP_UPDATE')
 f:SetScript('OnEvent',function(_,event)
  if event=='MERCHANT_SHOW' then self.atMerchant=true elseif event=='MERCHANT_CLOSED' then self.atMerchant=false end
  if f:IsShown() then self:RefreshOverview() end
 end)
 f:SetScript('OnShow',function() self:RefreshOverview() end)
 f:Hide()
 return f
end
function A:OpenOverview()
 if not self.overview then self:CreateOverview() end
 if self.overview:IsShown() then self.overview:Hide() else self.overview:Show();self:RefreshOverview() end
end
function A:RefreshOverview()
 local f=self.overview;if not f then return end
 local entry=self:SaveCharacterSnapshot() or {}
 local _,class=self:Safe(UnitClass,'player')
 local level=tonumber((self:Safe(UnitLevel,'player'))) or 1
 local maxLevel=tonumber((self:Safe(GetMaxPlayerLevel))) or 60
 local color=RAID_CLASS_COLORS and class and RAID_CLASS_COLORS[class]
 local name=self:Safe(UnitName,'player') or ''
 local className=self:Safe(UnitClass,'player')
 f.name:SetText(name..' · '..level..' ур. · '..(type(className)=='string' and className or className_(class)))
 if color then f.name:SetTextColor(color.r,color.g,color.b) end
 local zone=self:Safe(GetZoneText);local sub=self:Safe(GetSubZoneText)
 f.zone:SetText((type(zone)=='string' and zone or '')..(type(sub)=='string' and sub~='' and sub~=zone and (' · '..sub) or ''))
 if level<maxLevel then
  local xp,need,rest=tonumber((self:Safe(UnitXP,'player'))) or 0,tonumber((self:Safe(UnitXPMax,'player'))) or 0,tonumber((self:Safe(GetXPExhaustion))) or 0
  local value=need>0 and xp/need or 0
  f.xp:SetValues(value,need>0 and (xp+rest)/need or 0,{.62,.36,.95},{.25,.55,1})
  f.xpText:SetText('Опыт '..math.floor(value*100)..'% · '..xp..' / '..need..(rest>0 and (' · отдых +'..math.floor(rest/math.max(1,need)*100+.5)..'%') or ''))
 else
  f.xp:SetValues(1,1,{.86,.69,.34});f.xpText:SetText('Максимальный уровень')
 end
 local money=tonumber((self:Safe(GetMoney))) or 0
 self.sessionMoney=self.sessionMoney or money
 local delta=money-self.sessionMoney
 f.money.value:SetText(self:Money(money)..(delta~=0 and (' |cff'..(delta>0 and '66dd66 +' or 'ee6655 -')..self:Money(math.abs(delta))..'|r') or ''))
 local average,lowest=self:Durability()
 if average then
  local c=lowest<25 and '|cffee6655' or average<60 and '|cffffbb55' or '|cff88dd88'
  f.durability.value:SetText(c..math.floor(average+.5)..'%|r'..(lowest<average-15 and (' · худшая вещь '..math.floor(lowest)..'%') or ''))
 else f.durability.value:SetText('нет данных') end
 local free,total,junk,junkValue=self:BagSpace()
 f.bags.value:SetText(total>0 and (free..' свободно из '..total..(junkValue>0 and (' · серое '..self:Money(junkValue)) or '')) or 'нет данных')
 if entry.played then f.played.value:SetText(shortTime(entry.played)..(entry.playedLevel and (' · уровень '..shortTime(entry.playedLevel)) or ''))
 else f.played.value:SetText(self.playedRequested and 'запрос…' or 'нажми, чтобы узнать') end
 local profs=self:ProfessionLines();local shown=0
 for i,row in ipairs(f.profs) do
  local line=profs[i]
  row.name:SetShown(line~=nil);row.value:SetShown(line~=nil);row.bar:SetShown(line~=nil)
  if line then
   shown=shown+1
   local nextRank=self:NextProfessionRank(line,level)
   local near=line.max<300 and line.rank>=line.max-10
   row.name:SetText(line.name);row.value:SetText(line.rank..(line.bonus>0 and ('+'..line.bonus) or '')..' / '..line.max)
   local t=self:Theme()
   row.bar:SetValues(line.max>0 and line.rank/line.max or 0,0,near and nextRank and nextRank.ready and {.55,.95,.45} or t.accent)
  end
 end
 f.noProfs:SetShown(shown==0)
 local tips=self:OverviewTips()
 for i,tip in ipairs(f.tips) do
  local item=tips[i];tip:SetShown(item~=nil)
  if item then tip:SetText('• '..item[1]);local c=item[2] or self:Theme().text or {1,.92,.75};tip:SetTextColor(c[1],c[2],c[3]) end
 end
 if #tips==0 then f.tips[1]:SetShown(true);f.tips[1]:SetText('• Всё в порядке: снаряжение цело, в сумках есть место.');f.tips[1]:SetTextColor(.6,1,.6) end
 local alts={};local key=self:CharacterKey()
 for k,v in pairs(self.db.characters or {}) do if k~=key and type(v)=='table' and v.name then alts[#alts+1]=v end end
 table.sort(alts,function(a,b) return (a.level or 0)>(b.level or 0) or (a.level or 0)==(b.level or 0) and tostring(a.name)<tostring(b.name) end)
 local total=0;for _,v in ipairs(alts) do total=total+(tonumber(v.money) or 0) end
 for i,row in ipairs(f.alts) do
  local v=alts[i];row:SetShown(v~=nil or i==1)
  if v then
   local c=RAID_CLASS_COLORS and v.class and RAID_CLASS_COLORS[v.class]
   local hex=c and string.format('|cff%02x%02x%02x',c.r*255,c.g*255,c.b*255) or '|cffffffff'
   row:SetText(hex..v.name..'|r · '..(v.level or '?')..' ур. '..(v.className or className_(v.class))..' · '..self:Money(v.money or 0))
  elseif i==1 then row:SetText('Зайди другими персонажами, и они появятся здесь.') end
 end
 if #alts>3 then f.alts[3]:SetText('Ещё персонажей: '..(#alts-2)..' · золото на всех: '..self:Money(total+money)) end
 local merchant=self.atMerchant or MerchantFrame and MerchantFrame.IsShown and MerchantFrame:IsShown()
 f.sell:SetText(junkValue>0 and ('Продать серое · '..self:Money(junkValue)) or 'Продать серое')
 local cost,canRepair=self:Safe(GetRepairAllCost)
 f.repair:SetText((tonumber(cost) or 0)>0 and ('Починить · '..self:Money(cost)) or 'Починить')
 if merchant and junkValue>0 then f.sell:Enable() else f.sell:Disable() end
 if merchant and canRepair and (tonumber(cost) or 0)>0 and self:Safe(CanMerchantRepair) then f.repair:Enable() else f.repair:Disable() end
end
-- Only from a click in this window while a merchant is open: sell grey items that have a price.
function A:SellJunk()
 if not (self.atMerchant or MerchantFrame and MerchantFrame.IsShown and MerchantFrame:IsShown()) then return 0 end
 local _,_,junk=self:BagSpace();local sold=0
 local use=C_Container and C_Container.UseContainerItem or UseContainerItem
 for _,item in ipairs(junk) do if sold>=24 then break end;self:Safe(use,item.bag,item.slot);sold=sold+1 end
 if sold>0 and C_Timer then C_Timer.After(.6,function() if self.overview and self.overview:IsShown() then self:RefreshOverview() end end) end
 return sold
end
function A:RepairGear()
 if not self:Safe(CanMerchantRepair) then return false end
 self:Safe(RepairAllItems);if self.overview and self.overview:IsShown() then self:RefreshOverview() end
 return true
end
local events=CreateFrame('Frame')
events:RegisterEvent('TIME_PLAYED_MSG');events:RegisterEvent('PLAYER_LOGOUT');events:RegisterEvent('PLAYER_ENTERING_WORLD')
events:SetScript('OnEvent',function(_,event,total,level)
 if event=='TIME_PLAYED_MSG' then A:NoteTimePlayed(total,level)
 elseif A.db then
  if event=='PLAYER_ENTERING_WORLD' and not A.sessionMoney then A.sessionMoney=tonumber((A:Safe(GetMoney))) end
  A:SaveCharacterSnapshot()
 end
end)
