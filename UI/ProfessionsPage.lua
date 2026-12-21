local _, CC = ...
local W = CC.W
local PR = CC.Professions
local RO = CC.Roster

-- Professions: who in the guild can make what. Recipes come from everyone's own Zugnomics
-- (see Core/Professions.lua); a player's own list is also on their Roster panel.
local function build(page)
    local pfSearch, pfProf, pfCat = "", nil, nil
    local head = CC.PageHeader(page, "Professions", "Who in the guild can make what")
    local ask = head:AddRight(W.Button(page, "Ask for recipes", 140, 36, "ghost"))
    W.Tip(ask, "Ask for recipes", "Asks everyone online with Zugnomics for their recipe lists. Players who are offline keep what they shared last time.")
    ask:SetScript("OnClick", function()
        if PR.FetchAll(true) then CC.Print("Asked the guild for their recipes.") else CC.Print("You're not in a guild.") end
    end)

    ------------------------------------------------------------------
    -- the whole guild: who can make what
    ------------------------------------------------------------------
    local G2 = CreateFrame("Frame", nil, page)
    G2:SetPoint("TOPLEFT", 16, -84); G2:SetPoint("BOTTOMRIGHT", -16, 16)
    G2.find = W.Input(G2, 320, "Who can make… (item or kind, like gloves)", nil, function(t) pfSearch = (t or ""):lower(); page.refresh() end)
    G2.find:SetPoint("TOPLEFT", 0, 0)
    G2.chips = {}
    local function chip(k)
        local c = G2.chips[k]
        if c then return c end
        c = W.Button(G2, "", 100, 30, "quiet")
        c:SetScript("OnClick", function(self) pfProf = self.prof; pfCat = nil; page.refresh() end)
        G2.chips[k] = c
        return c
    end
    -- the second row: what kind of thing (Helms, Gloves, Elixirs…), within the profession picked above
    G2.cats = {}
    local function catChip(k)
        local c = G2.cats[k]
        if c then return c end
        c = W.Button(G2, "", 100, 26, "quiet")
        c:SetScript("OnClick", function(self) pfCat = self.cat; page.refresh() end)
        G2.cats[k] = c
        return c
    end
    G2.cols = W.Columns(G2, { { "Item", nil }, { "Category", 120 }, { "Profession", 150 }, { "Who can make it", 330 } })
    G2.list = W.List(G2, 30, function(row)
        row.line = W.Line(row, "lineSoft"); row.line:SetPoint("BOTTOMLEFT"); row.line:SetPoint("BOTTOMRIGHT")
        row.icon = W.ItemIcon(row, 22); row.icon:EnableMouse(false)
        row.getLink = function(self) return self.data and self.data.i and self.data.i > 0 and select(2, C_Item.GetItemInfo(self.data.i)) end
        row.cells = { W.Text(row, 12, "text", "bold"), W.Text(row, 11, "sub"), W.Text(row, 11, "dim"), W.Text(row, 12, "sub") }
        for _, c in ipairs(row.cells) do c:SetWordWrap(false) end
        row:SetScript("OnEnter", function(self) if self.data then PR.Tip(self, self.data, self.data.who) end end)
        row:SetScript("OnLeave", function() GameTooltip:Hide() end)
        row:SetScript("OnClick", function(self)
            local e = self.data
            if not e then return end
            local target = e.firstOnline or e.crafters[1]
            if target and ChatFrame_OpenChat then ChatFrame_OpenChat("/w " .. target .. " ") end
        end)
    end, function(row, e)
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
        row.cells[2]:SetText(e.cat)
        row.cells[3]:SetText(PR.IconText(e.prof, 16))
        row.cells[4]:SetText(e.whoText)
    end)
    G2.list:SetPoint("TOPLEFT", G2.cols, "BOTTOMLEFT", 0, -4); G2.list:SetPoint("BOTTOMRIGHT", 0, 22)
    G2.none = W.Text(G2, 12, "mute", "body", "CENTER"); G2.none:SetPoint("TOP", G2.list, "TOP", 0, -40); G2.none:SetWidth(520); G2.none:SetWordWrap(true)
    G2.foot = W.Text(G2, 10, "mute"); G2.foot:SetPoint("BOTTOMLEFT", 2, 2)

    local onlineNow = {}
    local function fillGuild()
        wipe(onlineNow)
        for _, m in ipairs(RO.Members()) do if m.online then onlineNow[m.name] = m.class or true end end
        local all, counts = PR.All()
        -- the profession chips
        local x = 0
        local items = { { nil, "All" } }
        for _, c in ipairs(counts) do items[#items + 1] = { c[1], PR.IconText(c[1], 16) .. " " .. W.Hex("mute") .. c[2] .. "|r" } end
        for k, it in ipairs(items) do
            local c = chip(k)
            c.prof = it[1]
            c:SetLabel(it[2])
            local w = math.max(60, c.label:GetStringWidth() + 24)
            c:SetWidth(w)
            c:ClearAllPoints(); c:SetPoint("TOPLEFT", x, -46)
            c:SetOn(pfProf == it[1])
            c:Show()
            x = x + w + 6
        end
        for k = #items + 1, #G2.chips do G2.chips[k]:Hide() end
        -- the category chips, counted within the profession picked
        local catCount = {}
        for _, e in ipairs(all) do
            e.name = PR.Name(e)
            e.cat = PR.Category(e, e.prof)
            if not pfProf or e.prof == pfProf then catCount[e.cat] = (catCount[e.cat] or 0) + 1 end
        end
        if pfCat and not catCount[pfCat] then pfCat = nil end
        local cats = {}
        for c in pairs(catCount) do cats[#cats + 1] = c end
        table.sort(cats)
        local citems = { { nil, "All kinds" } }
        for _, c in ipairs(cats) do citems[#citems + 1] = { c, c .. " " .. W.Hex("mute") .. catCount[c] .. "|r" } end
        local width = math.max(400, G2:GetWidth() or 900)
        local cx, cy = 0, -82
        for k, it in ipairs(citems) do
            local c = catChip(k)
            c.cat = it[1]
            c:SetLabel(it[2])
            local w = math.max(50, c.label:GetStringWidth() + 20)
            c:SetWidth(w)
            if cx > 0 and cx + w > width then cx = 0; cy = cy - 32 end   -- wrap onto another line
            c:ClearAllPoints(); c:SetPoint("TOPLEFT", cx, cy)
            c:SetOn(pfCat == it[1])
            c:Show()
            cx = cx + w + 5
        end
        for k = #citems + 1, #G2.cats do G2.cats[k]:Hide() end
        G2.cols:ClearAllPoints()
        G2.cols:SetPoint("TOPLEFT", 0, cy - 40); G2.cols:SetPoint("TOPRIGHT", 0, cy - 40)
        -- the results
        local rows, crafterSet = {}, {}
        for _, e in ipairs(all) do
            if (not pfProf or e.prof == pfProf) and (not pfCat or e.cat == pfCat) then
                if pfSearch == "" or e.name:lower():find(pfSearch, 1, true) or e.cat:lower():find(pfSearch, 1, true) then
                    table.sort(e.crafters, function(a, b)
                        local oa, ob = onlineNow[a] ~= nil, onlineNow[b] ~= nil
                        if oa ~= ob then return oa end
                        return a < b
                    end)
                    local shown, off = {}, 0
                    e.firstOnline = nil
                    for _, n in ipairs(e.crafters) do
                        crafterSet[n] = true
                        if onlineNow[n] then
                            e.firstOnline = e.firstOnline or n
                            if #shown < 4 then shown[#shown + 1] = CC.Colored(n, type(onlineNow[n]) == "string" and onlineNow[n] or nil) end
                        else off = off + 1 end
                    end
                    if #shown == 0 then
                        for k = 1, math.min(3, #e.crafters) do shown[#shown + 1] = W.Hex("mute") .. e.crafters[k] .. "|r" end
                        off = off - #shown
                    end
                    e.whoText = table.concat(shown, ", ") .. (off > 0 and (W.Hex("mute") .. "  +" .. off .. " offline|r") or "")
                    e.who = table.concat(e.crafters, ", ")
                    rows[#rows + 1] = e
                end
            end
        end
        table.sort(rows, function(a, b)
            if a.cat ~= b.cat then return a.cat < b.cat end
            return a.name < b.name
        end)
        G2.list:SetData(rows)
        local nCrafters = 0
        for _ in pairs(CC.DB().recipeLists or {}) do nCrafters = nCrafters + 1 end
        G2.none:SetText(#all == 0 and "No recipes yet. Everyone with Zugnomics shares theirs when asked: Ask for updates, top right. Your own show after you open each profession window once."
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
