local _, CC = ...
local W = CC.W
local L = CC.Ledger

-- SK list: the Suicide Kings lists, one per raid. Everyone sees them; officers can reorder.
local KNOWN = { "Barrow Deeps", "Hyjal Summit", "Onyxia's Lair" }

local function build(page)
    local SK = CC.SuicideKings
    local raid, filter = nil, ""
    local head = CC.PageHeader(page, "SK list", "One list per raid · whoever wants an item and is highest wins it, then drops to the bottom")

    local add = head:AddRight(W.Button(page, "Add player", 110, 36, "ghost", "plus"))
    local shuffle = head:AddRight(W.Button(page, "Shuffle", 92, 36, "ghost"))
    local fill = head:AddRight(W.Button(page, "Add my raid", 120, 36, "ghost"))
    local undo = head:AddRight(W.Button(page, "Undo", 80, 36, "ghost"))
    W.Tip(undo, function() return "Undo" end, function()
        local last = SK.LastChange(raid)
        if not last then return "Nothing to undo on this list." end
        return "Puts the list back to before: " .. (last.why or "the last change")
            .. (last.by and (" (" .. last.by .. (last.t and (", " .. date("%a %H:%M", last.t)) or "") .. ")") or "")
            .. ". Up to 8 changes can be undone, one at a time."
    end)
    undo:SetScript("OnClick", function()
        local last = SK.LastChange(raid)
        if not last then return end
        W.Confirm("Undo on " .. raid .. "?", "The list goes back to how it was before: " .. (last.why or "the last change") .. ".", "Undo", function()
            SK.Undo(raid); page.refresh()
        end)
    end)
    head:AddRight(W.Input(page, 180, "Search players", nil, function(t) filter = CC.Trim(t or ""):lower(); page.refresh() end))
    W.Tip(fill, "Add my raid", "Everyone in your raid group who isn't on this list joins at the bottom, in random order. A raid with no list yet gets one, in random order.")
    W.Tip(shuffle, "Shuffle", "Puts the whole list in a new random order.")
    fill:SetScript("OnClick", function()
        if not (IsInGroup and IsInGroup()) then CC.Print("Join your raid group first."); return end
        SK.Ensure(raid, L.RaidNames()); page.refresh()
    end)
    shuffle:SetScript("OnClick", function()
        W.Confirm("Shuffle " .. raid .. "?", "Every player gets a new random spot on the " .. raid .. " list. This can't be undone.", "Shuffle", function() SK.Shuffle(raid); page.refresh() end)
    end)
    add:SetScript("OnClick", function()
        W.Prompt("Add to " .. raid, "A player's name. They join at the bottom of the list.", "", "Add", function(v)
            v = CC.Trim(v or "")
            if v ~= "" then SK.Add(raid, v); page.refresh() end
        end)
    end)

    -- the raids, as chips
    local chips = {}
    local function chip(k)
        if chips[k] then return chips[k] end
        local c = W.Button(page, "", 120, 30, "quiet")
        c:SetScript("OnClick", function(self) raid = self.raid; page.refresh() end)
        chips[k] = c
        return c
    end

    local cols = W.Columns(page, { { "#", 50, "RIGHT" }, { "Player", nil }, { "Tonight", 120 }, { "", 120 } })
    cols:SetPoint("TOPLEFT", 24, -128); cols:SetPoint("TOPRIGHT", -24, -128)
    local list = W.List(page, 38, function(row)
        row.line = W.Line(row, "lineSoft"); row.line:SetPoint("BOTTOMLEFT"); row.line:SetPoint("BOTTOMRIGHT")
        row.sel = W.Box(row, "selRow", nil, 8)
        row.pos = W.Text(row, 14, "sunset", "mono", "RIGHT")
        row.name = W.Text(row, 13, "text", "bold"); row.name:SetWordWrap(false)
        row.here = W.Text(row, 11, "dim")
        row.act = CreateFrame("Frame", nil, row); row.act:SetHeight(30)
        row.up = W.IconButton(row.act, "up", 26); row.up:SetPoint("RIGHT", -64, 0)
        row.down = W.IconButton(row.act, "down", 26); row.down:SetPoint("RIGHT", -32, 0)
        row.del = W.IconButton(row.act, "close", 26); row.del:SetPoint("RIGHT", 0, 0)
        W.Tip(row.up, "Move up", "Shift-click: to the top.")
        W.Tip(row.down, "Move down", "Shift-click: to the bottom.")
        W.Tip(row.del, "Remove from the list")
    end, function(row, d)
        cols:Layout(row, function(i) return ({ row.pos, row.name, row.here, row.act })[i] end)
        local me = CC.SameName(d.name, CC.Me())
        if me then row.sel:Show() else row.sel:Hide() end
        row.pos:SetText(d.pos)
        row.name:SetText(CC.Colored(d.name, d.class or CC.ClassOf(d.name)) .. (me and (W.Hex("mute") .. "  you|r") or ""))
        row.here:SetText(d.here and (W.Hex("mint") .. "in the raid|r") or (d.online and (W.Hex("dim") .. "online|r") or ""))
        local edit = L.CanEdit()
        row.act:SetShown(edit)
        row.up:SetScript("OnClick", function() SK.Move(raid, d.name, IsShiftKeyDown() and -999 or -1); page.refresh() end)
        row.down:SetScript("OnClick", function() SK.Move(raid, d.name, IsShiftKeyDown() and 999 or 1); page.refresh() end)
        row.del:SetScript("OnClick", function()
            W.Confirm("Remove " .. d.name .. "?", d.name .. " leaves the " .. raid .. " list. Adding them back puts them at the bottom.", "Remove", function() SK.Remove(raid, d.name); page.refresh() end)
        end)
    end)
    list:SetPoint("TOPLEFT", cols, "BOTTOMLEFT", 0, -4); list:SetPoint("BOTTOMRIGHT", -24, 44)
    local empty = W.Text(page, 13, "mute", "body", "CENTER")
    empty:SetPoint("TOP", list, "TOP", 0, -50); empty:SetWidth(560); empty:SetWordWrap(true)
    local foot = W.Text(page, 11, "mute"); foot:SetPoint("BOTTOMLEFT", 24, 16); foot:SetPoint("RIGHT", -24, 0); foot:SetWordWrap(false)

    function page.refresh()
        -- the raids: known ones, plus any list the guild has
        local raids, seen = {}, {}
        if SK.Options().one then raids[#raids + 1] = SK.ALL; seen[SK.ALL] = true
        else for _, r in ipairs(KNOWN) do raids[#raids + 1] = r; seen[r] = true end end
        for _, r in ipairs(SK.Raids()) do if not seen[r] then raids[#raids + 1] = r; seen[r] = true end end
        if not raid then
            local here = SK.RaidKey()
            raid = seen[here] and here or raids[1]
        end
        local x = 0
        for k, r in ipairs(raids) do
            local c = chip(k)
            c.raid = r
            local n = #SK.List(r)
            c:SetLabel(r .. (n > 0 and (" " .. W.Hex("mute") .. n .. "|r") or ""))
            local w = math.max(80, c.label:GetStringWidth() + 26)
            c:SetWidth(w)
            c:ClearAllPoints(); c:SetPoint("TOPLEFT", page, "TOPLEFT", 24 + x, -84)
            c:SetOn(r == raid)
            c:Show()
            x = x + w + 6
        end
        for k = #raids + 1, #chips do chips[k]:Hide() end

        local edit = L.CanEdit()
        add:SetShown(edit); shuffle:SetShown(edit); fill:SetShown(edit); undo:SetShown(edit)
        undo:SetUsable(SK.LastChange(raid) ~= nil)
        local names = SK.List(raid)
        shuffle:SetUsable(#names > 1)
        local inRaid, online = {}, {}
        for _, n in ipairs(L.RaidNames()) do inRaid[CC.Short(n):lower()] = true end
        -- the guild roster gives online players and classes, also for players the addon hasn't seen yet
        local class = {}
        for _, m in ipairs(CC.Roster and CC.Roster.Members and CC.Roster.Members() or {}) do
            local full = CC.Short(m.name):lower()
            if m.online then online[full] = true; online[CC.FirstName(full)] = true end
            if m.class then class[full] = m.class; class[CC.FirstName(full)] = class[CC.FirstName(full)] or m.class end
        end
        local rows = {}
        for k, n in ipairs(names) do
            if filter == "" or n:lower():find(filter, 1, true) then
                local low = n:lower()
                rows[#rows + 1] = { pos = k, name = n, here = inRaid[low] or inRaid[CC.FirstName(low)], online = online[low],
                    class = class[low] or class[CC.FirstName(low)] }
            end
        end
        list:SetData(rows)
        if #names == 0 then
            empty:SetText(edit and ("No " .. raid .. " list yet. It starts by itself, in random order, the first time an officer runs a Suicide Kings session there. Or press Add my raid while you're in the group.")
                or ("No " .. raid .. " list yet. It starts the first time an officer runs a Suicide Kings session there."))
        else
            empty:SetText(#rows == 0 and "Nobody on this list matches." or "")
        end
        local t, by = SK.Changed(raid)
        local lastChange = SK.LastChange(raid)
        local why = lastChange and lastChange.why
        local mine = SK.Pos(raid, CC.Me())
        foot:SetText((mine and ("You're #" .. mine .. " of " .. #names .. "  ·  ") or "")
            .. (t and ("Last change " .. date("%a %d %b %H:%M", t) .. (by and (" by " .. by) or "") .. (why and (": " .. why) or "")) or "")
            .. "  ·  " .. (function()
                local o = SK.Options()
                return (o.os and "Off-spec wins move down too" or "Off-spec wins don't move anyone") .. "; "
                    .. (o.keep and "players who aren't in the raid keep their spot" or "everyone below the winner moves up")
            end)())
    end
    return page.refresh
end

CC:On("SK", function() CC.Refresh("sk") end)
CC.RegisterPage("sk", "SK list", "standings", build)
