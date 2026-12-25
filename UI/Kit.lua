local _, CC = ...

-- Zugnomics' own widgets: rounded boxes, buttons, pills, lists, switches.
-- Colours and fonts: one palette below, dark purple with gold trim to match the Zugnomics logo.
local W = {}
CC.W = W

local MEDIA = "Interface\\AddOns\\Zugnomics\\Media\\"
local WHITE = "Interface\\Buttons\\WHITE8x8"
W.MEDIA = MEDIA

-- Zugnomics look: dark purple with gold trim, from the logo. The names are the old ones
-- (lagoon is the main accent, now purple; sunset and crown are gold) so every page follows.
local HEX = {
    husk = "100b16", deep = "0c0812", header = "140e1c", shell = "1a1324", raise = "241a31", hover = "2c2039",
    line = "2e2438", lineSoft = "231b2c", border = "4a3a2c", gold = "b8913f",
    text = "f3ead6", sub = "d8ccb4", dim = "b0a184", mute = "8f8170",
    lagoon = "8e5bd6", lagoonText = "b48cf0", lagoonDeep = "2a1a40", lagoonInk = "fbf5ff",
    sunset = "d9a441", crown = "f2d06b", coral = "ff8f80", mint = "a9d98b", selRow = "2a1d3a",
    epic = "c98cf8",
}
local COLORS = {}
local function rebuildColors()
    for k, h in pairs(HEX) do
        COLORS[k] = { tonumber(h:sub(1, 2), 16) / 255, tonumber(h:sub(3, 4), 16) / 255, tonumber(h:sub(5, 6), 16) / 255 }
    end
end
rebuildColors()

------------------------------------------------------------------------
-- looks: each theme is a palette plus, once it's painted, its own art (corners, crest, page icons).
-- A theme without its own art yet uses the Zug art. The look is each player's own choice.
------------------------------------------------------------------------
local BASE = {}
for k, v in pairs(HEX) do BASE[k] = v end
W.THEMES = {
    { key = "zug", name = "Zug", blurb = "Purple and gold, the original look", hex = {} },
    { key = "warcamp", name = "War camp", blurb = "Hammered iron, bronze and war paint", hex = {
        husk = "141210", deep = "0e0c0b", header = "1a1714", shell = "211d19", raise = "2b2620", hover = "342e27",
        line = "3a332b", lineSoft = "2a251f", border = "5a4430", gold = "c9963f",
        text = "efe6d2", sub = "d6cab0", dim = "ad9f82", mute = "8c806b",
        lagoon = "a8322a", lagoonText = "e0675b", lagoonDeep = "3a1512", lagoonInk = "fff4ef",
        sunset = "d99a3e", crown = "f2c46b", selRow = "33201a" } },
    { key = "arcane", name = "Arcane night", blurb = "Violet enamel, gold filigree and runes", hex = {
        husk = "0f0a18", deep = "0b0713", header = "140d22", shell = "1a1229", raise = "241938", hover = "2d1f45",
        line = "33264a", lineSoft = "241a35", border = "54417a", gold = "d9b35a",
        text = "f5efe1", sub = "dcd2bf", dim = "b3a68c", mute = "918471",
        lagoon = "6a3fb5", lagoonText = "b48cf0", lagoonDeep = "2a1850", lagoonInk = "fbf6ff",
        sunset = "e0b04e", crown = "f5e3a8", selRow = "2c1d48" } },
    { key = "jungle", name = "Jungle troll", blurb = "Carved wood, jade and voodoo teal", hex = {
        husk = "120f0b", deep = "0d0b08", header = "18140f", shell = "1f1a13", raise = "29231a", hover = "322b20",
        line = "3a3226", lineSoft = "29231b", border = "4f4030", gold = "d4a24a",
        text = "f1e9d6", sub = "d8cdb3", dim = "aea084", mute = "8d816c",
        lagoon = "2f8f6b", lagoonText = "5fd3b0", lagoonDeep = "123a2c", lagoonInk = "f2fffa",
        mint = "9fdc7f", selRow = "1e3329" } },
}
-- the pieces each theme has been painted with so far (Media\Themes\<key>\<name>.tga)
W.THEME_ART = {
    warcamp = { corner = true, crest = true, ["Icons\\page-session"] = true, ["Icons\\page-sk"] = true, ["Icons\\page-standings"] = true },
    arcane = { corner = true, crest = true },
    jungle = { corner = true, crest = true },
}
function W.HasArt(name) local a = W.THEME_ART[W.theme]; return a and a[name] and true or false end
W.theme = "zug"
function W.ApplyTheme(key)
    local th
    for _, t in ipairs(W.THEMES) do if t.key == key then th = t end end
    th = th or W.THEMES[1]
    for k, v in pairs(BASE) do HEX[k] = v end
    for k, v in pairs(th.hex) do HEX[k] = v end
    rebuildColors()
    W.theme = th.key
    return th
end
-- a picture for the current look: its own art when painted, the Zug art otherwise
function W.Art(name)
    local art = W.THEME_ART[W.theme]
    if art and art[name] then return MEDIA .. "Themes\\" .. W.theme .. "\\" .. name end
    return MEDIA .. name
end
function W.Color(name)
    local c = COLORS[name] or COLORS.text
    return c[1], c[2], c[3]
end
function W.Hex(name) return "|cff" .. (HEX[name] or HEX.text) end

-- fonts: our own for Latin, the game's for everything else
local latin = { enUS = true, enGB = true, deDE = true, frFR = true, esES = true, esMX = true, itIT = true, ptBR = true }
local FONTS = {
    body = MEDIA .. "Fonts\\Inter-Medium.ttf",
    bold = MEDIA .. "Fonts\\Inter-Bold.ttf",
    head = MEDIA .. "Fonts\\Bricolage-ExtraBold.ttf",
    mono = MEDIA .. "Fonts\\JetBrainsMono-Bold.ttf",
}
function W.Font(kind)
    if not latin[GetLocale()] then return STANDARD_TEXT_FONT end
    return FONTS[kind or "body"] or FONTS.body
end

function W.Text(parent, size, colorName, kind, justify, layer)
    local fs = parent:CreateFontString(nil, layer or "OVERLAY")
    fs:SetFont(W.Font(kind), size or 12, "")
    fs:SetTextColor(W.Color(colorName or "text"))
    fs:SetJustifyH(justify or "LEFT")
    fs:SetWordWrap(false)
    return fs
end

------------------------------------------------------------------------
-- rounded boxes: four corner quarters, three fill rects, four border lines
------------------------------------------------------------------------
local function tex(parent, layer, file)
    local t = parent:CreateTexture(nil, layer)
    t:SetTexture(file or WHITE)
    return t
end

-- W.Box(frame, fillColor, borderColor, radius, fillAlpha) -> box with :SetFill(name|r,g,b,a) :SetBorder(...)
function W.Box(f, fill, border, radius, alpha)
    local r = radius or 8
    local b = { fill = {}, edge = {} }
    local circle, ring = MEDIA .. "circle", MEDIA .. "ring"
    -- fill: corners
    local corners = { { "TOPLEFT", 0, 0.5, 0, 0.5 }, { "TOPRIGHT", 0.5, 1, 0, 0.5 }, { "BOTTOMLEFT", 0, 0.5, 0.5, 1 }, { "BOTTOMRIGHT", 0.5, 1, 0.5, 1 } }
    for i, c in ipairs(corners) do
        local t = tex(f, "BACKGROUND", circle)
        t:SetSize(r, r); t:SetPoint(c[1]); t:SetTexCoord(c[2], c[3], c[4], c[5])
        b.fill[#b.fill + 1] = t
        if border then
            local e = tex(f, "BORDER", ring)
            e:SetSize(r, r); e:SetPoint(c[1]); e:SetTexCoord(c[2], c[3], c[4], c[5])
            b.edge[#b.edge + 1] = e
        end
    end
    local mid = tex(f, "BACKGROUND"); mid:SetPoint("TOPLEFT", r, 0); mid:SetPoint("BOTTOMRIGHT", -r, 0)
    local left = tex(f, "BACKGROUND"); left:SetPoint("TOPLEFT", 0, -r); left:SetPoint("BOTTOMLEFT", 0, r); left:SetWidth(r)
    local right = tex(f, "BACKGROUND"); right:SetPoint("TOPRIGHT", 0, -r); right:SetPoint("BOTTOMRIGHT", 0, r); right:SetWidth(r)
    b.fill[#b.fill + 1] = mid; b.fill[#b.fill + 1] = left; b.fill[#b.fill + 1] = right
    if border then
        local top = tex(f, "BORDER"); top:SetPoint("TOPLEFT", r, 0); top:SetPoint("TOPRIGHT", -r, 0); top:SetHeight(1)
        local bot = tex(f, "BORDER"); bot:SetPoint("BOTTOMLEFT", r, 0); bot:SetPoint("BOTTOMRIGHT", -r, 0); bot:SetHeight(1)
        local l = tex(f, "BORDER"); l:SetPoint("TOPLEFT", 0, -r); l:SetPoint("BOTTOMLEFT", 0, r); l:SetWidth(1)
        local rr = tex(f, "BORDER"); rr:SetPoint("TOPRIGHT", 0, -r); rr:SetPoint("BOTTOMRIGHT", 0, r); rr:SetWidth(1)
        b.edge[#b.edge + 1] = top; b.edge[#b.edge + 1] = bot; b.edge[#b.edge + 1] = l; b.edge[#b.edge + 1] = rr
    end
    local function paint(list, a, ...)
        local cr, cg, cb, ca
        if type(a) == "string" then cr, cg, cb = W.Color(a); ca = ... or 1 else cr, cg, cb, ca = a, ... ; ca = ca or 1 end
        for _, t in ipairs(list) do t:SetVertexColor(cr, cg, cb, ca) end
    end
    function b:SetFill(...) paint(self.fill, ...) end
    function b:SetBorder(...) paint(self.edge, ...) end
    function b:Show() for _, t in ipairs(self.fill) do t:Show() end for _, t in ipairs(self.edge) do t:Show() end end
    function b:Hide() for _, t in ipairs(self.fill) do t:Hide() end for _, t in ipairs(self.edge) do t:Hide() end end
    if fill then b:SetFill(fill, alpha or 1) else for _, t in ipairs(b.fill) do t:Hide() end end
    if border then b:SetBorder(border, 1) end
    return b
end

function W.Line(parent, colorName, vertical, layer)
    local t = tex(parent, layer or "BORDER")
    t:SetVertexColor(W.Color(colorName or "line"))
    if vertical then t:SetWidth(1) else t:SetHeight(1) end
    return t
end

function W.Fill(frame, colorName, alpha, layer)
    local t = tex(frame, layer or "BACKGROUND")
    local r, g, b = W.Color(colorName)
    t:SetVertexColor(r, g, b, alpha or 1)
    t:SetAllPoints()
    return t
end

function W.Icon(parent, name, size, colorName)
    local t = parent:CreateTexture(nil, "ARTWORK")
    -- the painted page icons follow the look; the small line icons don't
    t:SetTexture(name:find("^page%-") and W.Art("Icons\\" .. name) or (MEDIA .. "Icons\\" .. name))
    t:SetSize(size or 18, size or 18)
    t:SetVertexColor(W.Color(colorName or "dim"))
    return t
end

local function tip(frame, title, text)
    frame:HookScript("OnEnter", function(self)
        local t = type(title) == "function" and title(self) or title
        if not t then return end
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(t, 1, 1, 1)
        local body = type(text) == "function" and text(self) or text
        if body then GameTooltip:AddLine(body, 0.85, 0.8, 0.71, true) end
        GameTooltip:Show()
    end)
    frame:HookScript("OnLeave", function() GameTooltip:Hide() end)
end
W.Tip = tip

------------------------------------------------------------------------
-- buttons: primary (lagoon), ghost (shell), danger (coral text), sunset
------------------------------------------------------------------------
local KINDS = {
    primary = { fill = "lagoon", hover = "lagoonText", border = nil, text = "lagoonInk", font = "bold" },
    ghost   = { fill = "shell", hover = "raise", border = "border", text = "text", font = "bold" },
    quiet   = { fill = nil, hover = "raise", border = "border", text = "sub", font = "bold" },
    danger  = { fill = "shell", hover = "raise", border = "border", text = "coral", font = "bold" },
    sunset  = { fill = "sunset", hover = "crown", border = nil, text = "husk", font = "bold" },
}
function W.Button(parent, text, width, height, kind, icon)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(width or 100, height or 32)
    b.box = W.Box(b, "shell", "border", 8)
    b.label = W.Text(b, 12, "text", "bold", "CENTER")
    b.label:SetPoint("CENTER", icon and 9 or 0, 0)
    if icon then
        b.icon = W.Icon(b, icon, 14, "text")
        b.icon:SetPoint("RIGHT", b.label, "LEFT", -6, 0)
    end
    function b:Paint()
        local k = KINDS[self.kind] or KINDS.ghost
        local over = self:IsEnabled() and self:IsMouseOver()
        local fill = over and k.hover or k.fill
        if fill then self.box:SetFill(fill, 1) else self.box:SetFill(0, 0, 0, 0) end
        if k.border then self.box:SetBorder(k.border, 1) else self.box:SetBorder(0, 0, 0, 0) end
        if self.on then self.box:SetFill("lagoonDeep", 1); self.box:SetBorder("lagoon", 1) end
        local tc = self.on and "lagoonText" or k.text
        self.label:SetTextColor(W.Color(tc))
        if self.textRGB and not self.on then self.label:SetTextColor(unpack(self.textRGB)) end
        if self.icon then self.icon:SetVertexColor(W.Color(tc)) end
        self.label:SetFont(W.Font(k.font), self.fontSize or 12, "")
    end
    function b:SetKind(k) self.kind = k; self:Paint() end
    function b:SetLabel(t) self.label:SetText(t) end
    function b:SetOn(on) self.on = on and true or nil; self:Paint() end
    function b:SetUsable(on)
        self:SetEnabled(on and true or false)
        self:SetAlpha(on and 1 or 0.4)
        self:Paint()
    end
    b.kind = kind or "ghost"
    b:SetLabel(text or "")
    b:SetScript("OnEnter", function(self) self:Paint() end)
    b:SetScript("OnLeave", function(self) self:Paint() end)
    b:Paint()
    return b
end

-- a coloured tag
function W.Pill(parent, size)
    local p = CreateFrame("Frame", nil, parent)
    p:SetHeight(20)
    p.box = W.Box(p, "shell", "border", 6)
    p.text = W.Text(p, size or 11, "text", "bold", "CENTER")
    p.text:SetPoint("CENTER", 0, 0)
    function p:Set(label, r, g, b)
        self.text:SetText(label or "")
        self.text:SetTextColor(r, g, b)
        self.box:SetFill(r * 0.16, g * 0.16, b * 0.16, 1)
        self.box:SetBorder(r * 0.42, g * 0.42, b * 0.42, 1)
        self:SetWidth(math.max(34, math.ceil(self.text:GetStringWidth() or 30) + 18))
    end
    return p
end

-- an item icon with the game tooltip and a quality-coloured frame
function W.ItemIcon(parent, size)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(size, size)
    b.box = W.Box(b, "raise", "border", 6)
    b.tex = b:CreateTexture(nil, "ARTWORK")
    b.tex:SetPoint("TOPLEFT", 3, -3)
    b.tex:SetPoint("BOTTOMRIGHT", -3, 3)
    b.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    function b:SetItem(link)
        self.link = link
        self.tex:SetTexture(link and CC.ItemIcon(link) or 134400)
        local q = link and CC.LinkQuality(link) or 1
        local c = ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[q]
        if c then self.box:SetBorder(c.r, c.g, c.b, 1) else self.box:SetBorder("border", 1) end
    end
    b:SetScript("OnEnter", function(self)
        if not self.link then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetHyperlink(self.link)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    b:SetScript("OnClick", function(self) W.TryLink(self.link) end)
    return b
end

------------------------------------------------------------------------
-- item links: shift-click puts the link in chat (opening the chat box if it's closed),
-- ctrl-click tries the item on in the dressing room
------------------------------------------------------------------------
function CC.LinkToChat(link)
    if type(link) ~= "string" then return false end
    if not link:find("|Hitem:") then
        -- the game hasn't loaded this item yet, so there's no real link to post
        local id = CC.ItemID(link) or tonumber(link)
        if id and CC.Plans then CC.Plans.Request(id) end
        CC.Print("That item is still loading. Try again in a moment.")
        return false
    end
    if ChatEdit_InsertLink and ChatEdit_InsertLink(link) then return true end
    if ChatFrame_OpenChat then ChatFrame_OpenChat(link); return true end
    return false
end
-- true when the click was a link click (and was handled)
function W.TryLink(link)
    if not (link and IsModifiedClick) then return false end
    if IsModifiedClick("CHATLINK") then CC.LinkToChat(link); return true end
    if IsModifiedClick("DRESSUP") and link:find("|Hitem:") and DressUpItemLink then DressUpItemLink(link); return true end
    return false
end
-- make any frame link its item on shift-click; call after the frame's own OnClick is set
function W.LinkClick(frame, getLink)
    if frame.RegisterForClicks then
        local old = frame:GetScript("OnClick")
        frame:SetScript("OnClick", function(self, ...)
            if W.TryLink(getLink(self)) then return end
            if old then return old(self, ...) end
        end)
    else
        frame:EnableMouse(true)
        frame:HookScript("OnMouseUp", function(self) W.TryLink(getLink(self)) end)
    end
end

function W.LinkHover(frame, getLink)
    W.LinkClick(frame, getLink)
    frame:SetScript("OnEnter", function(self)
        local l = getLink(self)
        if not l then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetHyperlink(l)
        GameTooltip:Show()
    end)
    frame:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

------------------------------------------------------------------------
-- segmented control: { {key, label, disabled, tip}, ... }
------------------------------------------------------------------------
function W.Segmented(parent, items, onPick, height)
    local g = CreateFrame("Frame", nil, parent)
    g:SetHeight(height or 34)
    g.box = W.Box(g, "deep", "line", 9)
    g.buttons = {}
    local x = 3
    for i, it in ipairs(items) do
        local b = CreateFrame("Button", nil, g)
        b.key = it[1]
        b.box = W.Box(b, "lagoon", nil, 7)
        b.t = W.Text(b, 12, "dim", "bold", "CENTER")
        b.t:SetPoint("CENTER")
        b.t:SetText(it[2])
        local w = math.ceil(b.t:GetStringWidth() or 40) + 28
        b:SetSize(w, (height or 34) - 6)
        b:SetPoint("LEFT", x, 0)
        x = x + w + 2
        b.disabled = it[3]
        if it[4] then tip(b, it[2], it[4]) end
        b:SetScript("OnClick", function(self)
            if self.disabled then return end
            g:Select(self.key)
            if onPick then onPick(self.key) end
        end)
        b:SetScript("OnEnter", function(self) if not self.on and not self.disabled then self.t:SetTextColor(W.Color("text")) end end)
        b:SetScript("OnLeave", function(self) if not self.on then self.t:SetTextColor(W.Color(self.disabled and "mute" or "dim")) end end)
        g.buttons[i] = b
    end
    g:SetWidth(x + 1)
    function g:Select(key)
        self.value = key
        for _, b in ipairs(self.buttons) do
            b.on = b.key == key
            if b.on then b.box:Show() else b.box:Hide() end
            b.t:SetTextColor(W.Color(b.on and "lagoonInk" or (b.disabled and "mute" or "dim")))
            b:SetAlpha(b.disabled and 0.6 or 1)
        end
    end
    return g
end

------------------------------------------------------------------------
-- switch, stepper, input
------------------------------------------------------------------------
function W.Switch(parent, onChange)
    local s = CreateFrame("Button", nil, parent)
    s:SetSize(40, 22)
    s.track = W.Box(s, "border", nil, 11)
    s.knob = CreateFrame("Frame", nil, s)
    s.knob:SetSize(16, 16)
    s.knobBox = W.Box(s.knob, "text", nil, 8)
    function s:SetValue(v)
        self.value = v and true or false
        self.track:SetFill(self.value and "lagoon" or "border", 1)
        self.knob:ClearAllPoints()
        self.knob:SetPoint("LEFT", self.value and 21 or 3, 0)
    end
    s:SetScript("OnClick", function(self)
        self:SetValue(not self.value)
        if onChange then onChange(self.value) end
    end)
    s:SetValue(false)
    return s
end

function W.Stepper(parent, minV, maxV, step, onChange, fmt)
    local s = CreateFrame("Frame", nil, parent)
    s:SetSize(130, 32)
    s.box = W.Box(s, "deep", "border", 8)
    local function btn(label, side, delta)
        local b = CreateFrame("Button", nil, s)
        b:SetSize(30, 30)
        b:SetPoint(side, side == "LEFT" and 1 or -1, 0)
        b.t = W.Text(b, 15, "dim", "bold", "CENTER"); b.t:SetPoint("CENTER", 0, 1); b.t:SetText(label)
        b:SetScript("OnEnter", function(self) self.t:SetTextColor(W.Color("lagoonText")) end)
        b:SetScript("OnLeave", function(self) self.t:SetTextColor(W.Color("dim")) end)
        b:SetScript("OnClick", function()
            local v = math.max(minV, math.min(maxV, (s.value or minV) + delta))
            if v ~= s.value then s:SetValue(v); if onChange then onChange(v) end end
        end)
        return b
    end
    btn("-", "LEFT", -step); btn("+", "RIGHT", step)
    s.text = W.Text(s, 13, "sunset", "mono", "CENTER")
    s.text:SetPoint("LEFT", 32, 0); s.text:SetPoint("RIGHT", -32, 0)
    function s:SetValue(v)
        self.value = tonumber(v) or minV
        self.text:SetText(fmt and fmt(self.value) or tostring(self.value))
    end
    s:EnableMouseWheel(true)
    s:SetScript("OnMouseWheel", function(_, d)
        local v = math.max(minV, math.min(maxV, (s.value or minV) + d * step))
        if v ~= s.value then s:SetValue(v); if onChange then onChange(v) end end
    end)
    return s
end

function W.Input(parent, width, placeholder, onCommit, onChange)
    local h = CreateFrame("Frame", nil, parent)
    h:SetSize(width or 200, 34)
    h.box = W.Box(h, "deep", "border", 8)
    local e = CreateFrame("EditBox", nil, h)
    e:SetPoint("TOPLEFT", 10, 0); e:SetPoint("BOTTOMRIGHT", -10, 0)
    e:SetAutoFocus(false)
    e:SetFont(W.Font("body"), 12, "")
    e:SetTextColor(W.Color("text"))
    e:SetMaxLetters(0)
    h.ph = W.Text(h, 12, "mute")
    h.ph:SetPoint("LEFT", 10, 0)
    h.ph:SetText(placeholder or "")
    e:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    e:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    e:SetScript("OnEditFocusGained", function() h.box:SetBorder("lagoon", 1); h.ph:Hide() end)
    e:SetScript("OnEditFocusLost", function(self)
        h.box:SetBorder("border", 1)
        h.ph:SetShown(self:GetText() == "")
        if onCommit then onCommit(self:GetText()) end
    end)
    e:SetScript("OnTextChanged", function(self, user)
        h.ph:SetShown(self:GetText() == "" and not self:HasFocus())
        if user and onChange then onChange(self:GetText()) end
    end)
    h.edit = e
    function h:SetValue(v) if not e:HasFocus() then e:SetText(v or ""); h.ph:SetShown((v or "") == "") end end
    function h:GetValue() return e:GetText() end
    return h
end

------------------------------------------------------------------------
-- a list that scrolls with the wheel, from pooled rows
------------------------------------------------------------------------
function W.List(parent, rowHeight, build, fill, gap)
    local l = CreateFrame("Frame", nil, parent)
    if l.SetClipsChildren then l:SetClipsChildren(true) end
    l.rows, l.data, l.offset = {}, {}, 0
    gap = gap or 0
    local step = rowHeight + gap
    l:EnableMouseWheel(true)
    l.bar = l:CreateTexture(nil, "OVERLAY")
    l.bar:SetTexture(WHITE)
    l.bar:SetVertexColor(W.Color("border"))
    l.bar:SetWidth(3)
    local function visible() return math.max(1, math.floor(((l:GetHeight() or rowHeight) + gap) / step)) end
    function l:Refresh()
        local n = visible()
        local maxOff = math.max(0, #self.data - n)
        if self.offset > maxOff then self.offset = maxOff end
        for i = 1, n do
            local row = self.rows[i]
            if not row then
                row = CreateFrame("Button", nil, self)
                row:SetHeight(rowHeight)
                row:SetPoint("TOPLEFT", 0, -(i - 1) * step)
                row:SetPoint("RIGHT", -6, 0)
                build(row)
                -- rows that show an item (row.getLink) link it on shift-click
                local old = row:GetScript("OnClick")
                row:SetScript("OnClick", function(r, ...)
                    if r.getLink and r.data and W.TryLink(r:getLink()) then return end
                    if old then return old(r, ...) end
                end)
                self.rows[i] = row
            end
            local d = self.data[i + self.offset]
            if d then row.data = d; fill(row, d, i + self.offset); row:Show() else row.data = nil; row:Hide() end
        end
        for i = n + 1, #self.rows do self.rows[i]:Hide() end
        if #self.data > n then
            local h = self:GetHeight()
            local bh = math.max(24, h * n / #self.data)
            self.bar:SetHeight(bh)
            self.bar:ClearAllPoints()
            self.bar:SetPoint("TOPRIGHT", 0, -((h - bh) * self.offset / maxOff))
            self.bar:Show()
        else
            self.bar:Hide()
        end
    end
    function l:SetData(data) self.data = data or {}; self:Refresh() end
    l:SetScript("OnMouseWheel", function(self, delta) self.offset = math.max(0, self.offset - delta * 2); self:Refresh() end)
    l:SetScript("OnSizeChanged", function(self) self:Refresh() end)
    return l
end

-- column headers; cols = { {title, width or nil (fill), justify}, ... }
function W.Columns(parent, cols)
    local h = CreateFrame("Frame", nil, parent)
    h:SetHeight(28)
    h.fs = {}
    local line = W.Line(h, "line"); line:SetPoint("BOTTOMLEFT"); line:SetPoint("BOTTOMRIGHT")
    function h:Layout(row, get)
        local total = self:GetWidth() or 600
        local fixed, fills = 0, 0
        for _, c in ipairs(cols) do if c[2] then fixed = fixed + c[2] else fills = fills + 1 end end
        local gap = 10
        local fillW = math.max(40, (total - fixed - gap * (#cols - 1) - 26) / math.max(1, fills))
        local x = 12
        for i, c in ipairs(cols) do
            local w = c[2] or fillW
            local cell = get(i, c)
            cell:ClearAllPoints()
            cell:SetPoint("LEFT", row, "LEFT", x, 0)
            if not cell.keepWidth then cell:SetWidth(w) end
            x = x + w + gap
        end
    end
    for i, c in ipairs(cols) do
        local fs = W.Text(h, 10, "dim", "bold", c[3] or "LEFT")
        fs:SetText((c[1] or ""):upper())
        h.fs[i] = fs
    end
    h:SetScript("OnSizeChanged", function(self) self:Layout(self, function(i) return self.fs[i] end) end)
    return h
end

-- a card: shell box with a heading
function W.Card(parent, title, desc)
    local c = CreateFrame("Frame", nil, parent)
    c.box = W.Box(c, "shell", "line", 12)
    c.title = W.Text(c, 15, "text", "head")
    c.title:SetPoint("TOPLEFT", 18, -16)
    c.title:SetText(title or "")
    c.y = 46
    if desc then
        c.desc = W.Text(c, 11, "mute")
        c.desc:SetPoint("TOPLEFT", 18, -38)
        c.desc:SetPoint("RIGHT", -18, 0)
        c.desc:SetWordWrap(true)
        c.desc:SetJustifyV("TOP")
        c.desc:SetText(desc)
        c.y = 64
    end
    c.top = c.y
    -- a setting row: label + help on the left, a control on the right
    function c:Row(label, help, control)
        local r = CreateFrame("Frame", nil, self)
        r:SetHeight(help and 52 or 44)
        r:SetPoint("TOPLEFT", 18, -self.y)
        r:SetPoint("RIGHT", -18, 0)
        local line = W.Line(r, "lineSoft"); line:SetPoint("TOPLEFT"); line:SetPoint("TOPRIGHT")
        r.label = W.Text(r, 13, "text", "bold")
        r.label:SetPoint("TOPLEFT", 0, help and -10 or -14)
        r.label:SetText(label)
        if help then
            r.help = W.Text(r, 11, "mute")
            r.help:SetPoint("TOPLEFT", r.label, "BOTTOMLEFT", 0, -4)
            r.help:SetPoint("RIGHT", control, "LEFT", -12, 0)
            r.help:SetText(help)
            r.help:SetWordWrap(false)
            -- a long help line gets cut off beside a wide control: hovering the row shows all of it
            r.full = help
            r:EnableMouse(true)
            tip(r, function(self) return (self.help:IsTruncated() or self.full ~= help) and label or nil end, function() return r.full end)
        end
        control:SetParent(r)
        control:ClearAllPoints()
        control:SetPoint("RIGHT", 0, 0)
        r.label:SetPoint("RIGHT", control, "LEFT", -12, 0)
        self.items = self.items or {}
        table.insert(self.items, { f = r, h = r:GetHeight(), x = 18, right = true })
        self.y = self.y + r:GetHeight()
        self:SetHeight(self.y + 10)
        return r
    end
    -- hide rows that don't apply; the rest close up the gap
    function c:Relayout()
        local y = self.top or 46
        for _, it in ipairs(self.items or {}) do
            if it.f:IsShown() then
                it.f:ClearAllPoints()
                it.f:SetPoint("TOPLEFT", it.x, -y)
                if it.right then it.f:SetPoint("RIGHT", -18, 0) end
                y = y + it.h + (it.gap or 0)
            end
        end
        self:SetHeight(y + 10)
    end
    function c:Add(widget, height, gap)
        widget:SetParent(self)
        widget:ClearAllPoints()
        widget:SetPoint("TOPLEFT", 18, -self.y)
        self.items = self.items or {}
        table.insert(self.items, { f = widget, h = height or widget:GetHeight() or 30, gap = gap or 10, x = 18 })
        self.y = self.y + (height or widget:GetHeight() or 30) + (gap or 10)
        self:SetHeight(self.y + 8)
        return widget
    end
    c:SetHeight(c.y + 10)
    return c
end

------------------------------------------------------------------------
-- a movable window, remembers its place, closes with Escape
------------------------------------------------------------------------
function W.Window(name, width, height, strata)
    local f = CreateFrame("Frame", name, UIParent)
    f:SetSize(width, height)
    -- big windows share the game's own window layer, so whichever one you clicked last is on top;
    -- popups and prompts pass a higher layer and stay above everything
    f:SetFrameStrata(strata or "HIGH")
    f:SetToplevel(true)
    f:HookScript("OnShow", function(self) self:Raise() end)
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:Hide()
    f:SetScale(CC.DB().scale or 1)
    f.box = W.Box(f, "husk", "gold", 12, 0.98)
    -- gold corner ornaments, on a layer above everything in the window (it takes no clicks)
    local trim = CreateFrame("Frame", nil, f)
    trim:SetAllPoints()
    trim:SetFrameLevel(f:GetFrameLevel() + 60)
    local big = width >= 600 and height >= 400
    local size, out = big and 54 or 40, big and 2 or 1
    -- the painted theme corners carry more detail, so they sit a little larger
    if W.HasArt("corner") then size = math.floor(size * 1.35) end
    local CORNERS = { { "TOPLEFT", -out, out, 0, 1, 0, 1 }, { "TOPRIGHT", out, out, 1, 0, 0, 1 },
        { "BOTTOMLEFT", -out, -out, 0, 1, 1, 0 }, { "BOTTOMRIGHT", out, -out, 1, 0, 1, 0 } }
    for _, c in ipairs(CORNERS) do
        local t = trim:CreateTexture(nil, "OVERLAY")
        t:SetTexture(W.Art("corner"))
        t:SetSize(size, size)
        t:SetPoint(c[1], f, c[1], c[2], c[3])
        t:SetTexCoord(c[4], c[5], c[6], c[7])
    end
    f.trim = trim
    -- anything can be the drag handle
    function f:DragBy(region)
        region:EnableMouse(true)
        region:RegisterForDrag("LeftButton")
        region:SetScript("OnDragStart", function() f:StartMoving() end)
        region:SetScript("OnDragStop", function()
            f:StopMovingOrSizing()
            local p, _, rp, x, y = f:GetPoint()
            CC.DB().windows[name] = { p, rp, x, y }
        end)
    end
    local pos = CC.DB().windows[name]
    if pos then f:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4]) else f:SetPoint("CENTER") end
    if UISpecialFrames then tinsert(UISpecialFrames, name) end
    return f
end

function W.CloseButton(parent)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(30, 30)
    b.box = W.Box(b, "raise", nil, 8)
    b.box:Hide()
    b.icon = W.Icon(b, "close", 16, "dim")
    b.icon:SetPoint("CENTER")
    b:SetScript("OnEnter", function(self) self.box:Show(); self.icon:SetVertexColor(W.Color("text")) end)
    b:SetScript("OnLeave", function(self) self.box:Hide(); self.icon:SetVertexColor(W.Color("dim")) end)
    return b
end

-- the Zugnomics Z (Media\logo.tga)
function W.Logo(parent, size)
    local t = parent:CreateTexture(nil, "ARTWORK")
    t:SetTexture(MEDIA .. "logo")
    t:SetSize(size, size)
    return t
end

------------------------------------------------------------------------
-- copy box for exports
------------------------------------------------------------------------
local copy
function W.CopyBox(title, text, hint)
    if not copy then
        copy = W.Window("ZugnomicsCopy", 560, 380)
        copy:SetFrameStrata("DIALOG")
        copy.title = W.Text(copy, 17, "text", "head")
        copy.title:SetPoint("TOPLEFT", 20, -18)
        copy:DragBy(copy)
        local close = W.CloseButton(copy)
        close:SetPoint("TOPRIGHT", -10, -10)
        close:SetScript("OnClick", function() copy:Hide() end)
        copy.hint = W.Text(copy, 11, "mute")
        copy.hint:SetPoint("TOPLEFT", copy.title, "BOTTOMLEFT", 0, -6); copy.hint:SetPoint("RIGHT", copy, "RIGHT", -40, 0)
        copy.hint:SetWordWrap(true); copy.hint:SetJustifyH("LEFT")
        copy.hint:SetText("Ctrl+A, Ctrl+C - then paste into a spreadsheet.")
        local field = CreateFrame("Frame", nil, copy)
        field:SetPoint("TOPLEFT", copy.hint, "BOTTOMLEFT", 0, -12); field:SetPoint("RIGHT", copy, "RIGHT", -20, 0)
        field:SetPoint("BOTTOM", copy, "BOTTOM", 0, 20)
        W.Box(field, "deep", "border", 8)
        local sf = W.ScrollArea(field)
        sf:SetPoint("TOPLEFT", 10, -10); sf:SetPoint("BOTTOMRIGHT", -16, 10)
        local e = CreateFrame("EditBox", nil, sf)
        e:SetMultiLine(true); e:SetAutoFocus(false); e:SetMaxLetters(0)
        e:SetFont(W.Font("mono"), 11, ""); e:SetTextColor(W.Color("sub"))
        e:SetWidth(480)
        e:SetScript("OnEscapePressed", function() copy:Hide() end)
        sf:SetScrollChild(e)
        copy.edit = e
    end
    copy.title:SetText(title or "Export")
    copy.hint:SetText(hint or "Ctrl+A, Ctrl+C - then paste into a spreadsheet.")
    copy.edit:SetText(text or "")
    -- one short line (a link) gets a small box, so it doesn't sit on top of the window it came from
    local short = not (text or ""):find("\n") and #(text or "") < 90
    copy:SetHeight(short and (110 + math.ceil(copy.hint:GetStringHeight() or 14)) or 380)
    copy:Show()
    copy.edit:SetFocus()
    copy.edit:HighlightText()
end

------------------------------------------------------------------------
-- a scrolling text area with the kit's thin bar (in place of the game's grey scroll bar):
-- the mouse wheel scrolls it, and the view follows the cursor while typing
------------------------------------------------------------------------
function W.ScrollArea(parent)
    local sf = CreateFrame("ScrollFrame", nil, parent)
    sf:EnableMouseWheel(true)
    local bar = sf:CreateTexture(nil, "OVERLAY")
    bar:SetTexture(WHITE); bar:SetVertexColor(W.Color("border")); bar:SetWidth(3)
    bar:Hide()
    local function update()
        local range, h = sf:GetVerticalScrollRange() or 0, sf:GetHeight() or 0
        if range <= 1 or h <= 0 then bar:Hide(); return end
        local bh = math.max(24, h * h / (h + range))
        bar:SetHeight(bh)
        bar:ClearAllPoints()
        bar:SetPoint("TOPRIGHT", sf, "TOPRIGHT", 8, -((h - bh) * (sf:GetVerticalScroll() or 0) / range))
        bar:Show()
    end
    local function scrollTo(v)
        sf:SetVerticalScroll(math.max(0, math.min(sf:GetVerticalScrollRange() or 0, v)))
        update()
    end
    sf:SetScript("OnMouseWheel", function(_, delta) scrollTo((sf:GetVerticalScroll() or 0) - delta * 36) end)
    sf:SetScript("OnScrollRangeChanged", update)
    sf:SetScript("OnVerticalScroll", update)
    sf:SetScript("OnSizeChanged", function(self, w)
        local c = self:GetScrollChild()
        if c and w and w > 0 then c:SetWidth(w) end
        update()
    end)
    local setChild = sf.SetScrollChild
    function sf:SetScrollChild(child)
        setChild(self, child)
        if child.HookScript and child:IsObjectType("EditBox") then
            -- keep the line being typed in view
            child:HookScript("OnCursorChanged", function(_, _, y, _, ch)
                local top, h = sf:GetVerticalScroll() or 0, sf:GetHeight() or 0
                y = -(y or 0)
                if y < top then scrollTo(y) elseif y + (ch or 0) > top + h then scrollTo(y + (ch or 0) - h) end
            end)
            child:HookScript("OnTextChanged", function() C_Timer.After(0, update) end)
        end
    end
    return sf
end

------------------------------------------------------------------------
-- a small question box: one line of text and OK
------------------------------------------------------------------------
local prompt
function W.Prompt(title, label, value, okLabel, onOk)
    if not prompt then
        prompt = W.Window("ZugnomicsPrompt", 380, 176)
        prompt:SetFrameStrata("DIALOG")
        prompt:DragBy(prompt)
        prompt.title = W.Text(prompt, 17, "text", "head")
        prompt.title:SetPoint("TOPLEFT", 20, -18)
        prompt.label = W.Text(prompt, 11, "dim")
        prompt.label:SetPoint("TOPLEFT", prompt.title, "BOTTOMLEFT", 0, -6)
        prompt.label:SetPoint("RIGHT", -20, 0)
        prompt.label:SetWordWrap(true)
        prompt.input = W.Input(prompt, 340, "")
        prompt.input:SetPoint("TOPLEFT", 20, -74)
        prompt.ok = W.Button(prompt, "OK", 110, 36, "primary")
        prompt.ok:SetPoint("BOTTOMRIGHT", -20, 18)
        prompt.cancel = W.Button(prompt, "Cancel", 90, 36, "ghost")
        prompt.cancel:SetPoint("RIGHT", prompt.ok, "LEFT", -8, 0)
        prompt.cancel:SetScript("OnClick", function() prompt:Hide() end)
        local function go()
            local fn = prompt.onOk
            prompt:Hide()
            if fn then fn(CC.Trim(prompt.input:GetValue())) end
        end
        prompt.ok:SetScript("OnClick", go)
        prompt.input.edit:SetScript("OnEnterPressed", go)
    end
    prompt.title:SetText(title or "")
    prompt.label:SetText(label or "")
    prompt.ok:SetLabel(okLabel or "OK")
    prompt.onOk = onOk
    prompt.input:Show()
    prompt.input.edit:SetText(value or "")
    prompt:Show()
    prompt.input.edit:SetFocus()
    prompt.input.edit:HighlightText()
end

-- a small right-click menu at the cursor: items = { { label, onClick }, ... }
local menu
function W.Menu(title, items)
    if not menu then
        menu = CreateFrame("Frame", "ZugnomicsMenu", UIParent)
        menu:SetFrameStrata("FULLSCREEN_DIALOG")
        menu:SetClampedToScreen(true)
        W.Box(menu, "shell", "border", 8)
        menu.title = W.Text(menu, 11, "mute", "bold"); menu.title:SetPoint("TOPLEFT", 12, -9)
        menu.rows = {}
        -- a click anywhere else closes it
        menu.catch = CreateFrame("Button", nil, UIParent)
        menu.catch:SetAllPoints(UIParent)
        menu.catch:SetFrameStrata("FULLSCREEN")
        menu.catch:RegisterForClicks("AnyUp")
        menu.catch:SetScript("OnClick", function() menu:Hide() end)
        menu:SetScript("OnHide", function() menu.catch:Hide() end)
        menu:EnableKeyboard(true)
        menu:SetScript("OnKeyDown", function(self, key)
            if key == "ESCAPE" then self:SetPropagateKeyboardInput(false); self:Hide() else self:SetPropagateKeyboardInput(true) end
        end)
    end
    menu.title:SetText(title or "")
    local y = title and title ~= "" and -28 or -8
    local w = 200
    for k, it in ipairs(items) do
        local b = menu.rows[k]
        if not b then
            b = CreateFrame("Button", nil, menu)
            b:SetHeight(26)
            b.hov = W.Fill(b, "hover", 1); b.hov:Hide()
            b.t = W.Text(b, 12, "text"); b.t:SetPoint("LEFT", 10, 0)
            b:SetScript("OnEnter", function(self) self.hov:Show() end)
            b:SetScript("OnLeave", function(self) self.hov:Hide() end)
            menu.rows[k] = b
        end
        b.t:SetText(it[1])
        w = math.max(w, b.t:GetStringWidth() + 40)
        b:SetScript("OnClick", function() menu:Hide(); if it[2] then it[2]() end end)
        b:ClearAllPoints(); b:SetPoint("TOPLEFT", 4, y); b:SetPoint("TOPRIGHT", -4, y)
        b:Show()
        y = y - 26
    end
    for k = #items + 1, #menu.rows do menu.rows[k]:Hide() end
    menu:SetSize(w, -y + 8)
    local x, cy = GetCursorPosition()
    local scale = UIParent:GetEffectiveScale()
    menu:ClearAllPoints()
    menu:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x / scale + 2, cy / scale - 2)
    menu.catch:Show()
    menu:Show()
end

-- a yes / no question
function W.Confirm(title, text, okLabel, onYes)
    W.Prompt(title, text, "", okLabel, function() if onYes then onYes() end end)
    prompt.input:Hide()
end

------------------------------------------------------------------------
-- a paste box: a big text field and one button (imports)
------------------------------------------------------------------------
local paste
function W.Paste(title, hint, okLabel, onOk)
    if not paste then
        paste = W.Window("ZugnomicsPaste", 600, 420)
        paste:SetFrameStrata("DIALOG")
        paste:DragBy(paste)
        paste.title = W.Text(paste, 17, "text", "head")
        paste.title:SetPoint("TOPLEFT", 20, -18)
        local close = W.CloseButton(paste)
        close:SetPoint("TOPRIGHT", -10, -10)
        close:SetScript("OnClick", function() paste:Hide() end)
        paste.hint = W.Text(paste, 11, "dim")
        paste.hint:SetPoint("TOPLEFT", paste.title, "BOTTOMLEFT", 0, -6)
        paste.hint:SetPoint("RIGHT", -50, 0)
        paste.hint:SetWordWrap(true); paste.hint:SetJustifyV("TOP")
        local field = CreateFrame("Frame", nil, paste)
        field:SetPoint("TOPLEFT", 20, -84); field:SetPoint("BOTTOMRIGHT", -20, 74)
        W.Box(field, "deep", "border", 8)
        local sf = W.ScrollArea(field)
        sf:SetPoint("TOPLEFT", 10, -10); sf:SetPoint("BOTTOMRIGHT", -16, 10)
        local e = CreateFrame("EditBox", nil, sf)
        e:SetMultiLine(true); e:SetAutoFocus(false); e:SetMaxLetters(0)
        e:SetFont(W.Font("mono"), 11, ""); e:SetTextColor(W.Color("sub"))
        e:SetWidth(520)
        e:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
        sf:SetScrollChild(e)
        field:EnableMouse(true)
        field:SetScript("OnMouseDown", function() e:SetFocus() end)
        paste.edit = e
        paste.status = W.Text(paste, 11, "dim")
        paste.status:SetPoint("BOTTOMLEFT", 22, 30); paste.status:SetPoint("RIGHT", -170, 0)
        paste.status:SetWordWrap(true)
        paste.ok = W.Button(paste, "Import", 130, 38, "primary")
        paste.ok:SetPoint("BOTTOMRIGHT", -20, 20)
        paste.ok:SetScript("OnClick", function()
            local fn = paste.onOk
            if not fn then return end
            local msg, keep = fn(paste.edit:GetText())
            paste.status:SetText(msg or "")
            if not keep and msg == nil then paste:Hide() end
        end)
    end
    paste.title:SetText(title or "Paste")
    paste.hint:SetText(hint or "")
    paste.ok:SetLabel(okLabel or "Import")
    paste.onOk = onOk
    paste.status:SetText("")
    paste.edit:SetText("")
    paste:Show()
    paste.edit:SetFocus()
end

-- a small square button with just an icon
function W.IconButton(parent, icon, size, kind)
    local b = W.Button(parent, "", size or 28, size or 28, kind or "quiet")
    b.icon = W.Icon(b, icon, math.floor((size or 28) * 0.5), "sub")
    b.icon:SetPoint("CENTER")
    function b:SetIcon(name) self.icon:SetTexture(MEDIA .. "Icons\\" .. name) end
    b:Paint()
    return b
end
