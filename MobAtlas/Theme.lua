local _,A=...
-- MobAtlas window style: dark slate glass with a warm gold accent (art by tools/generate_style.py).
-- Selectable window themes live in the Quiet Blue addon; without it every MobAtlas window
-- uses this one style.
local art='Interface\\AddOns\\MobAtlas\\Art\\'
local flat='Interface\\Buttons\\WHITE8X8'
local style=art..'Style\\'
A.themes={
 atlas={name='Следопыт',flat=true,
  panel=style..'Panel.tga',book=style..'Book.tga',button=style..'Button.tga',buttonDown=style..'ButtonDown.tga',
  edge=flat,edgeSize=1,border={0,0,0,.95},accent={.93,.73,.35},
  title={1,.84,.46},text={.96,.94,.89},muted={.68,.74,.82},buttonText={1,.93,.78},
  row={.42,.52,.7},rowHover={.93,.73,.35},hover={.93,.73,.35,.12}},
}
A.themed={panels={},buttons={},texts={},rules={},hovers={},rows={}}
local weak={__mode='k'}
for _,list in pairs(A.themed) do setmetatable(list,weak) end
-- With Quiet Blue installed, its window theme (chosen in /qb → «Оформление») skins MobAtlas too.
local function quietBlue()
 local w=QuietBlue and QuietBlue.WindowThemes
 if type(w)=='table' and type(w.Current)=='function' then return w end
end
function A:Theme()
 local w=quietBlue()
 if w then
  if not self.qbListening and w.OnChange then self.qbListening=true;w.OnChange(function() A:OnWindowTheme() end) end
  local t=w.Current();if type(t)=='table' and t.panel then return t,t.id end
 end
 return self.themes.atlas,'atlas'
end
local function applyPanel(f,opts)
 local t=A:Theme()
 local edgeSize=t.flat and 1 or opts.edgeSize or t.edgeSize
 local bg=opts.kind=='book' and t.book or opts.bg or t.panel
 if opts.kind=='book' and not t.flat then f:SetBackdrop({bgFile=bg})
 else f:SetBackdrop({bgFile=bg,edgeFile=t.edge,edgeSize=edgeSize,insets=t.flat and {left=1,right=1,top=1,bottom=1} or nil}) end
 f:SetBackdropColor(1,1,1,1)
 local border=t.flat and t.border or opts.border or t.border
 if f.SetBackdropBorderColor then f:SetBackdropBorderColor(border[1],border[2],border[3],border[4] or 1) end
 if t.flat and not opts.noAccent then
  if not f.themeAccent then f.themeAccent=f:CreateTexture(nil,'BORDER');f.themeAccent:SetPoint('TOPLEFT',1,-1);f.themeAccent:SetPoint('TOPRIGHT',-1,-1);f.themeAccent:SetHeight(1) end
  f.themeAccent:SetColorTexture(t.accent[1],t.accent[2],t.accent[3],.55);f.themeAccent:Show()
 elseif f.themeAccent then f.themeAccent:Hide() end
 if opts.kind=='book' then
  f.themePanes=f.themePanes or {}
  for i,x in ipairs({12,452}) do
   local pane=f.themePanes[i]
   if not pane then pane=CreateFrame('Frame',nil,f,'BackdropTemplate');pane:SetPoint('TOPLEFT',x,-10);pane:SetSize(416,640);pane:EnableMouse(false);pane:SetFrameLevel(f:GetFrameLevel());f.themePanes[i]=pane end
   if t.flat then pane:SetBackdrop({edgeFile=flat,edgeSize=1});pane:SetBackdropBorderColor(t.accent[1],t.accent[2],t.accent[3],.16);pane:Show() else pane:Hide() end
  end
 end
end
-- opts: kind ('panel', 'book'), border (unused by the flat style), edgeSize, noAccent
function A:SkinPanel(f,opts)
 opts=opts or {};self.themed.panels[f]=opts;applyPanel(f,opts);return f
end
local function applyButton(b)
 local t=A:Theme()
 b:SetNormalTexture(t.button);if b.SetPushedTexture then b:SetPushedTexture(t.buttonDown) end;if b.SetDisabledTexture then b:SetDisabledTexture(t.buttonDown) end
 local fs=b.GetFontString and b:GetFontString();if fs then fs:SetTextColor(unpack(t.buttonText)) end
end
function A:SkinButton(b) self.themed.buttons[b]=true;applyButton(b);return b end
-- Text roles: title (gold headings), text (default body), muted (notes). Other colours,
-- such as item quality, are content and stay as they are.
function A:TextRole(color)
 if not color then return 'text' end
 local r,g,b=color[1],color[2],color[3]
 if r>=.95 and g>=.7 and g<.86 and b<.5 then return 'title' end
 if r<.86 and math.abs(r-g)<.1 and math.abs(g-b)<.14 and r>.5 then return 'muted' end
end
local function applyText(fs,info)
 local t=A:Theme();local c=t[info.role] or info.original
 if c then fs:SetTextColor(c[1],c[2],c[3],c[4] or 1) end
end
function A:SkinText(fs,color)
 local role=self:TextRole(color);if not role then return fs end
 local info={role=role,original=color or {1,.92,.75}};self.themed.texts[fs]=info
 if self:Theme().flat then applyText(fs,info) end
 return fs
end
local function applyRule(tex,alpha)
 local c=A:Theme().accent;tex:SetColorTexture(c[1],c[2],c[3],alpha)
end
function A:SkinRule(tex,alpha) self.themed.rules[tex]=alpha;applyRule(tex,alpha);return tex end
local function applyHover(tex) local c=A:Theme().hover;tex:SetColorTexture(c[1],c[2],c[3],c[4]) end
function A:SkinHover(tex) self.themed.hovers[tex]=true;applyHover(tex);return tex end
-- List rows with a flat backdrop: idle, hover or selected.
function A:ThemeRow(row,state)
 local t=self:Theme();local c=state=='hover' and t.rowHover or t.row
 local alpha=state=='hover' and .22 or state=='selected' and .35 or .12
 if t.flat then alpha=state=='hover' and .16 or state=='selected' and .26 or .07 end
 self.themed.rows[row]=state or 'idle'
 row:SetBackdropColor(c[1],c[2],c[3],alpha)
end
function A:ApplyTheme()
 for f,opts in pairs(self.themed.panels) do applyPanel(f,opts) end
 for b in pairs(self.themed.buttons) do applyButton(b) end
 for fs,info in pairs(self.themed.texts) do applyText(fs,info) end
 for tex,alpha in pairs(self.themed.rules) do applyRule(tex,alpha) end
 for tex in pairs(self.themed.hovers) do applyHover(tex) end
 for row,state in pairs(self.themed.rows) do self:ThemeRow(row,state) end
end
-- Quiet Blue changed its window theme: restyle what is already built and redraw open windows.
function A:OnWindowTheme()
 self:ApplyTheme()
 if self.RefreshSettings and self.settings then self:RefreshSettings() end
 if self.atlas and self.atlas:IsShown() and self.RefreshAtlas then self:RefreshAtlas() end
 if self.overview and self.overview:IsShown() and self.RefreshOverview then self:RefreshOverview() end
 if self.prep and self.prep:IsShown() and self.RefreshPreparation then self:RefreshPreparation() end
end
