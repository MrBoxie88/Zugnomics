local _, CC = ...
local W = CC.W
local PR = CC.Professions
local RO = CC.Roster

-- Professions: who in the guild can make what. Recipes come from everyone's own Zugnomics
-- (see Core/Professions.lua); a player's own list is also on their Roster panel.
-- The list on the left, and the item picked on the right: what it takes, and every crafter.
local PANEL_W = 330

local function build(page)
    local pfSearch, pfProf = "", nil
    local folded = {}   -- categories folded shut
    local selKey        -- the item shown in the panel
    local head = CC.PageHeader(page, "Professions", "Who in the guild can make what")
    local ask = head:AddRight(W.Button(page, "Ask for recipes", 140, 36, "ghost"))
    W.Tip(ask, "Ask for recipes", "Asks everyone online with Zugnomics for their recipe lists. Players who are offline keep what they shared last time.")
    ask:SetScript("OnClick", function()
        if PR.FetchAll(true) then CC.Print("Asked the guild for their recipes.") else CC.Print("You're not in a guild.") end
    end)

    ------------------------------------------------------------------
    -- left: search, profession filters, the list
    ------------------------------------------------------------------
    local G2 = CreateFrame("Frame", nil, page)
    G2:SetPoint("TOPLEFT", 16, -84); G2:SetPoint("BOTTOMRIGHT", -(16 + PANEL_W + 12), 16)
    G2.find = W.Input(G2, 320, "Who can make… (item or kind, like gloves)", nil, function(t) pfSearch = (t or ""):lower(); page.refresh() end)
    G2.find:SetPoint("TOPLEFT", 0, 0)
    G2.chips = {}
    local function chip(k)
        local c = G2.chips[k]
        if c then return c end
        c = W.Button(G2, "", 100, 30, "quiet")
        c:SetScript("OnClick", function(self) pfProf = self.prof; page.refresh() end)
        G2.chips[k] = c
        return c
    end
    G2.cols = W.Columns(G2, { { "Item", nil }, { "Profession", 140 }, { "Crafters", 90, "RIGHT" } })
    G2.list = W.List(G2, 30, function(row)
        row.line = W.Line(row, "lineSoft"); row.line:SetPoint("BOTTOMLEFT"); row.line:SetPoint("BOTTOMRIGHT")
        row.sel = W.Box(row, "selRow", nil, 6)
        row.icon = W.ItemIcon(row, 22); row.icon:EnableMouse(false)
        row.getLink = function(self) return self.data and self.data.i and self.data.i > 0 and select(2, C_Item.GetItemInfo(self.data.i)) end
        row.cells = { W.Text(row, 12, "text", "bold"), W.Text(row, 11, "dim"), W.Text(row, 12, "sub", "body", "RIGHT") }
        for _, c in ipairs(row.cells) do c:SetWordWrap(false) end
        -- a category header row: "– Gloves  4"
        row.hd = W.Text(row, 13, "crown", "bold"); row.hd:SetPoint("LEFT", 8, -2)
        row.hdBar = row:CreateTexture(nil, "BACKGROUND"); row.hdBar:SetTexture("Interface\\Buttons\\WHITE8x8")
        row.hdBar:SetPoint("TOPLEFT", 0, -3); row.hdBar:SetPoint("BOTTOMRIGHT", 0, 1); row.hdBar:SetVertexColor(W.Color("raise"))
        row:SetScript("OnEnter", function(self) if self.data and not self.data.header then PR.Tip(self, self.data) end end)
        row:SetScript("OnLeave", function() GameTooltip:Hide() end)
        row:SetScript("OnClick", function(self)
            local e = self.data
            if not e then return end
            if e.header then folded[e.cat] = not folded[e.cat] or nil
            elseif IsModifiedClick and IsModifiedClick() and self:getLink() then W.TryLink(self:getLink()); return
            else selKey = e.key end
            page.refresh()
        end)
    end, function(row, e)
        local isHead = e.header and true or false
        row.hd:SetShown(isHead); row.hdBar:SetShown(isHead)
        row.icon:SetShown(not isHead)
        for _, c in ipairs(row.cells) do c:SetShown(not isHead) end
        if isHead or e.key ~= selKey then row.sel:Hide() else row.sel:Show() end
        if isHead then
            row.hd:SetText((folded[e.cat] and "+  " or "–  ") .. e.cat .. "   " .. W.Hex("mute") .. e.n .. "|r")
            return
        end
        G2.cols:Layout(row, function(i) return row.cells[i] end)
        row.icon:ClearAllPoints(); row.icon:SetPoint("LEFT", 2, 0)
        local w1 = row.cells[1]:GetWidth() or 300
        row.cells[1]:ClearAllPoints(); row.cells[1]:SetPoint("LEFT", row.icon, "RIGHT", 8, 0); row.cells[1]:SetWidth(math.max(60, w1 - 26))
        local link = e.i and e.i > 0 and ("item:" .. e.i) or nil
        row.icon:SetItem(link)
        if not link then row.icon.tex:SetTexture(C_Spell and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(e.s) or 134400) end
        row.cells[1]:SetText(e.name)
        local q = link and select(2, CC.ItemInfo(link))
        local c = q and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[q]
        if c then row.cells[1]:SetTextColor(c.r, c.g, c.b) else row.cells[1]:SetTextColor(W.Color("text")) end
        row.cells[2]:SetText(PR.IconText(e.prof, 16))
        row.cells[3]:SetText(e.nOnline > 0 and (W.Hex("mint") .. e.nOnline .. " on|r" .. W.Hex("mute") .. " · " .. #e.crafters .. "|r") or (W.Hex("mute") .. #e.crafters .. "|r"))
    end)
    G2.list:SetPoint("BOTTOMRIGHT", 0, 22)
    G2.none = W.Text(G2, 12, "mute", "body", "CENTER"); G2.none:SetPoint("TOP", G2.list, "TOP", 0, -40); G2.none:SetWidth(460); G2.none:SetWordWrap(true)
    G2.foot = W.Text(G2, 10, "mute"); G2.foot:SetPoint("BOTTOMLEFT", 2, 2); G2.foot:SetPoint("RIGHT", 0, 0); G2.foot:SetWordWrap(false)

    ------------------------------------------------------------------
    -- right: the item, what it takes, and everyone who can make it
    ------------------------------------------------------------------
    local P = CreateFrame("Frame", nil, page)
    P:SetPoint("TOPRIGHT", -16, -84); P:SetPoint("BOTTOMRIGHT", -16, 16); P:SetWidth(PANEL_W)
    W.Box(P, "shell", "line", 10)
    P.icon = W.ItemIcon(P, 44); P.icon:SetPoint("TOPLEFT", 16, -16)
    P.name = W.Text(P, 15, "text", "head"); P.name:SetPoint("TOPLEFT", P.icon, "TOPRIGHT", 12, -2); P.name:SetPoint("RIGHT", -14, 0)
    P.name:SetWordWrap(true); P.name:SetJustifyH("LEFT")
    P.sub = W.Text(P, 11, "dim"); P.sub:SetPoint("TOPLEFT", P.name, "BOTTOMLEFT", 0, -4); P.sub:SetPoint("RIGHT", -14, 0); P.sub:SetWordWrap(false)
    P.matT = W.Text(P, 11, "mute", "bold"); P.matT:SetText("MATERIALS")
    P.mats = {}
    local function mat(k)
        if P.mats[k] then return P.mats[k] end
        local r = CreateFrame("Frame", nil, P); r:SetHeight(22)
        r.icon = W.ItemIcon(r, 20); r.icon:SetPoint("LEFT")
        r.n = W.Text(r, 12, "sub"); r.n:SetPoint("LEFT", r.icon, "RIGHT", 8, 0); r.n:SetPoint("RIGHT", -40, 0); r.n:SetWordWrap(false)
        r.c = W.Text(r, 12, "text", "mono", "RIGHT"); r.c:SetPoint("RIGHT")
        P.mats[k] = r
        return r
    end
    P.noMats = W.Text(P, 11, "mute"); P.noMats:SetWordWrap(true)
    P.whoT = W.Text(P, 11, "mute", "bold")
    P.who = W.List(P, 40, function(row)
        row.line = W.Line(row, "lineSoft"); row.line:SetPoint("BOTTOMLEFT"); row.line:SetPoint("BOTTOMRIGHT")
        row.dot = row:CreateTexture(nil, "ARTWORK"); row.dot:SetTexture("Interface\\Buttons\\WHITE8x8"); row.dot:SetSize(7, 7)
        row.dot:SetPoint("LEFT", 4, 0)
        row.n = W.Text(row, 13, "text", "bold"); row.n:SetPoint("TOPLEFT", 18, -5); row.n:SetPoint("RIGHT", -86, 0); row.n:SetWordWrap(false)
        row.s = W.Text(row, 10, "dim"); row.s:SetPoint("TOPLEFT", row.n, "BOTTOMLEFT", 0, -3); row.s:SetPoint("RIGHT", -86, 0); row.s:SetWordWrap(false)
        row.w = W.Button(row, "Whisper", 74, 28, "ghost"); row.w:SetPoint("RIGHT", -2, 0)
        row.w:SetScript("OnClick", function(self)
            local d = self:GetParent().data
            if d and ChatFrame_OpenChat then ChatFrame_OpenChat("/w " .. d.name .. " ") end
        end)
    end, function(row, d)
        row.dot:SetVertexColor(W.Color(d.online and "mint" or "mute"))
        row.n:SetText(d.online and CC.Colored(d.name, d.class) or (W.Hex("dim") .. d.name .. "|r"))
        row.s:SetText(d.info)
    end)
    P.who:SetPoint("BOTTOMRIGHT", -12, 12)
    P.empty = W.Text(P, 12, "mute", "body", "CENTER"); P.empty:SetPoint("CENTER"); P.empty:SetWidth(PANEL_W - 40); P.empty:SetWordWrap(true)

    local function daysAgo(last)
        if not last then return "offline" end
        local d = math.floor(last)
        if d < 1 then return "offline · today" end
        return "offline · " .. d .. (d == 1 and " day" or " days")
    end
    local function fillPanel(e, members)
        local show = e ~= nil
        for _, f in ipairs({ P.icon, P.name, P.sub, P.matT, P.whoT, P.who }) do f:SetShown(show) end
        P.empty:SetText(show and "" or "Pick an item to see what it takes and who can make it.")
        if not show then for _, r in pairs(P.mats) do r:Hide() end; P.noMats:Hide(); return end
        local link = e.i and e.i > 0 and ("item:" .. e.i) or nil
        P.icon:SetItem(link)
        if not link then P.icon.tex:SetTexture(C_Spell and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(e.s) or 134400) end
        P.name:SetText(e.name)
        local q = link and select(2, CC.ItemInfo(link))
        local c = q and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[q]
        if c then P.name:SetTextColor(c.r, c.g, c.b) else P.name:SetTextColor(W.Color("text")) end
        P.sub:SetText(PR.IconText(e.prof, 14) .. W.Hex("mute") .. "  ·  " .. e.cat .. "|r")
        -- materials, when the recipe list knows them
        local top = math.max(64, 16 + 44 + 14, 20 + (P.name:GetStringHeight() or 16) + 26)
        P.matT:ClearAllPoints(); P.matT:SetPoint("TOPLEFT", 16, -top)
        local mats = PR.Materials(e.s) or {}
        local y = top + 18
        for k, m in ipairs(mats) do
            if k > 8 then break end
            local r = mat(k)
            r:ClearAllPoints(); r:SetPoint("TOPLEFT", 16, -y); r:SetPoint("RIGHT", -16, 0)
            r.icon:SetItem("item:" .. m[1])
            r.n:SetText(CC.ItemInfo("item:" .. m[1]) or ("Item " .. m[1]))
            r.c:SetText("x" .. m[2])
            r:Show()
            y = y + 24
        end
        for k = math.min(#mats, 8) + 1, #P.mats do P.mats[k]:Hide() end
        P.noMats:SetShown(#mats == 0)
        if #mats == 0 then
            P.noMats:ClearAllPoints(); P.noMats:SetPoint("TOPLEFT", 16, -y); P.noMats:SetPoint("RIGHT", -16, 0)
            P.noMats:SetText("Not known yet: they show once a crafter opens the recipe, or with FojjiCore Professions.")
            y = y + 30
        end
        -- everyone who can make it: online first, each with a Whisper button
        P.whoT:ClearAllPoints(); P.whoT:SetPoint("TOPLEFT", 16, -(y + 10))
        P.whoT:SetText(("WHO CAN MAKE IT · %d"):format(#e.crafters))
        P.who:ClearAllPoints(); P.who:SetPoint("TOPLEFT", 12, -(y + 28)); P.who:SetPoint("BOTTOMRIGHT", -12, 12)
        local rows = {}
        for _, n in ipairs(e.crafters) do
            local m = members[n] or members[CC.FirstName(n):lower()]
            local p = RO.Get(n)
            local skill
            for _, x in ipairs(p and p.pf or {}) do if x.n == e.prof and (x.r or 0) > 0 then skill = x.r .. ((x.m or 0) > 0 and (" / " .. x.m) or "") end end
            local online = m and m.online
            local bits = {}
            bits[#bits + 1] = online and (W.Hex("mint") .. "online|r" .. (m.zone and m.zone ~= "" and (" · " .. m.zone) or "")) or daysAgo(m and m.last)
            if skill then bits[#bits + 1] = e.prof .. " " .. skill end
            rows[#rows + 1] = { name = n, online = online, class = m and m.class, info = table.concat(bits, "  ·  ") }
        end
        P.who:SetData(rows)
    end

    local function fillGuild()
        local members = {}
        for _, m in ipairs(RO.Members()) do
            members[m.name] = m
            members[CC.FirstName(m.name):lower()] = members[CC.FirstName(m.name):lower()] or m
        end
        local isOn = function(n) local m = members[n]; return m and m.online end
        local all, counts = PR.All()
        -- the profession filters, wrapping onto more lines when they don't fit
        local items = { { nil, "All" } }
        for _, c in ipairs(counts) do items[#items + 1] = { c[1], PR.IconText(c[1], 16) .. " " .. W.Hex("mute") .. c[2] .. "|r" } end
        local width = math.max(300, G2:GetWidth() or 600)
        local x, y = 0, -46
        for k, it in ipairs(items) do
            local c = chip(k)
            c.prof = it[1]
            c:SetLabel(it[2])
            local w = math.max(60, c.label:GetStringWidth() + 24)
            c:SetWidth(w)
            if x > 0 and x + w > width then x = 0; y = y - 36 end
            c:ClearAllPoints(); c:SetPoint("TOPLEFT", x, y)
            c:SetOn(pfProf == it[1])
            c:Show()
            x = x + w + 6
        end
        for k = #items + 1, #G2.chips do G2.chips[k]:Hide() end
        G2.cols:ClearAllPoints(); G2.cols:SetPoint("TOPLEFT", 0, y - 42); G2.cols:SetPoint("TOPRIGHT", 0, y - 42)
        G2.list:ClearAllPoints(); G2.list:SetPoint("TOPLEFT", G2.cols, "BOTTOMLEFT", 0, -4); G2.list:SetPoint("BOTTOMRIGHT", 0, 22)
        -- the results
        local rows, byKey = {}, {}
        for _, e in ipairs(all) do
            e.name = PR.Name(e)
            e.cat = PR.Category(e, e.prof)
            byKey[e.key] = e
            if not pfProf or e.prof == pfProf then
                if pfSearch == "" or e.name:lower():find(pfSearch, 1, true) or e.cat:lower():find(pfSearch, 1, true) then
                    table.sort(e.crafters, function(a, b)
                        local oa, ob = isOn(a) and true or false, isOn(b) and true or false
                        if oa ~= ob then return oa end
                        return a < b
                    end)
                    e.nOnline = 0
                    for _, n in ipairs(e.crafters) do if isOn(n) then e.nOnline = e.nOnline + 1 end end
                    rows[#rows + 1] = e
                end
            end
        end
        table.sort(rows, function(a, b)
            if a.cat ~= b.cat then return a.cat < b.cat end
            return a.name < b.name
        end)
        -- each category gets a header row; a folded one keeps only its header
        local shown, hd = {}, nil
        for _, e in ipairs(rows) do
            if not hd or hd.cat ~= e.cat then
                hd = { header = true, cat = e.cat, n = 0 }
                shown[#shown + 1] = hd
            end
            hd.n = hd.n + 1
            if not folded[e.cat] or pfSearch ~= "" then shown[#shown + 1] = e end
        end
        -- the panel: the item picked, or the first one in the list
        local inList = false
        for _, e in ipairs(rows) do if e.key == selKey then inList = true end end
        if not inList then selKey = rows[1] and rows[1].key or nil end
        G2.list:SetData(shown)
        local sel = selKey and byKey[selKey]
        if sel and not sel.nOnline then sel.nOnline = 0 end
        fillPanel(sel, members)
        local nCrafters = 0
        for _ in pairs(CC.DB().recipeLists or {}) do nCrafters = nCrafters + 1 end
        G2.none:SetText(#all == 0 and "No recipes yet. Everyone with Zugnomics shares theirs when asked: Ask for recipes, top right. Your own show after you open each profession window once."
            or (#rows == 0 and "Nobody in the guild can make that yet, as far as Zugnomics knows." or ""))
        G2.foot:SetText(("%d recipes from %d players · offline players show what they shared last time"):format(#all, nCrafters))
    end

    function page.refresh()
        PR.FetchAll()   -- at most once every 10 minutes
        fillGuild()
    end
    return page.refresh
end

CC:On("PROFESSIONS", function() CC.Refresh("professions") end)
CC:On("ROSTER", function() CC.Refresh("professions") end)

CC.RegisterPage("professions", "Professions", "plan", build)
