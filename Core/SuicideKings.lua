local _, CC = ...
local L = CC.Ledger

-- Suicide Kings: one list per raid. Whoever wants an item and stands highest on the list wins it,
-- then drops to the bottom of the players who are there tonight. Players who aren't in the raid
-- keep their spot. Off-spec wins don't move anyone. New lists start in a random order.
local SK = {}
CC.SuicideKings = SK

local function key()
    return (GetGuildInfo and GetGuildInfo("player") or "none") .. "-" .. (GetRealmName and GetRealmName() or "?")
end
local function data()
    local d = CC.DB()
    d.sk = d.sk or {}
    d.sk[key()] = d.sk[key()] or { lists = {} }
    return d.sk[key()]
end

------------------------------------------------------------------------
-- the guild's options (officers set them, everyone follows)
------------------------------------------------------------------------
local DEFAULTS = { os = false, keep = true, bench = true, start = "random", one = false }
SK.ALL = "All raids"
function SK.Options()
    local o = data().opt or {}
    local out = {}
    for k, v in pairs(DEFAULTS) do if o[k] == nil then out[k] = v else out[k] = o[k] end end
    return out
end
local function cleanOpt(o)
    o = type(o) == "table" and o or {}
    return { os = o.os == true, keep = o.keep ~= false, bench = o.bench ~= false,
        start = (o.start == "attendance" or o.start == "alpha") and o.start or "random", one = o.one == true }
end
function SK.SetOption(k, v)
    if not L.CanEdit() then CC.Print("Only officers can change the Suicide Kings options."); return false end
    local o = SK.Options()
    o[k] = v
    local db = data()
    db.opt = cleanOpt(o)
    db.ot = math.max(time(), (db.ot or 0) + 1)
    if IsInGuild and IsInGuild() then CC.Send("SKO", { o = db.opt, t = db.ot }, "GUILD") end
    CC:Fire("SK")
    return true
end

-- the raid a session is for: the instance you're in, else the next raid night's title
-- (or the one shared list, when the guild uses a single list for every raid)
function SK.RaidKey()
    if SK.Options().one then return SK.ALL end
    local name, kind = nil, nil
    if GetInstanceInfo then name, kind = GetInstanceInfo() end
    if name and name ~= "" and (kind == "raid" or kind == "party") then return name end
    local ev = CC.RaidNight and CC.RaidNight.TonightRaid and CC.RaidNight.TonightRaid()
    if ev and ev.title then return ev.title end
    return "Raid"
end

function SK.Raids()
    local out = {}
    for r in pairs(data().lists) do out[#out + 1] = r end
    table.sort(out)
    return out
end
function SK.List(raid)
    local l = data().lists[raid or ""]
    return l and l.n or {}
end
function SK.Changed(raid)
    local l = data().lists[raid or ""]
    return l and l.t, l and l.by
end
function SK.Pos(raid, name)
    for k, n in ipairs(SK.List(raid)) do if CC.SameName(n, name) then return k end end
end

local function shuffle(t)
    for i = #t, 2, -1 do
        local j = math.random(1, i)
        t[i], t[j] = t[j], t[i]
    end
    return t
end
local function clean(names)
    local out, seen = {}, {}
    for _, n in ipairs(names or {}) do
        if type(n) == "string" then
            n = CC.Short(CC.Trim(n))
            if n ~= "" and #n <= 40 and not seen[n:lower()] then seen[n:lower()] = true; out[#out + 1] = n end
        end
        if #out >= 200 then break end
    end
    return out
end

local HIST = 8   -- changes that can be undone, per list
local function share(raid)
    local l = data().lists[raid]
    if not l or not (IsInGuild and IsInGuild()) then return end
    CC.Send("SK", { r = raid, n = l.n, t = l.t, by = l.by, why = l.why, h = l.h }, "GUILD")
end
-- write a list: officers only, shared with the guild. The list before the change is kept
-- (with what changed it), so any officer can undo the last few changes.
local function save(raid, names, why, key, undoing)
    if not L.CanEdit() then CC.Print("Only officers can change a Suicide Kings list."); return false end
    if type(raid) ~= "string" or raid == "" then return false end
    local old = data().lists[raid]
    local h = {}
    if undoing then
        for k = 2, #(old and old.h or {}) do h[#h + 1] = old.h[k] end
    else
        if old and old.n then h[1] = { n = old.n, why = why, k = key, t = time(), by = CC.Me() } end
        for _, x in ipairs(old and old.h or {}) do if #h < HIST then h[#h + 1] = x end end
    end
    data().lists[raid] = { n = clean(names), t = math.max(time(), (old and old.t or 0) + 1), by = CC.Me(), why = why, h = h }
    share(raid)
    CC:Fire("SK", raid)
    return true
end

-- undo: the last change to a list (what it was, and who made it)
function SK.LastChange(raid)
    local l = data().lists[raid or ""]
    return l and l.h and l.h[1]
end
function SK.Undo(raid)
    local last = SK.LastChange(raid)
    if not last then CC.Print("Nothing to undo on the " .. tostring(raid) .. " list."); return false end
    if save(raid, last.n, "undid: " .. (last.why or "a change"), nil, true) then
        CC.Print(("Suicide Kings: undid \"%s\" on the %s list."):format(last.why or "the last change", raid))
        return true
    end
    return false
end
-- an award that's changed or undone: put the list back, if that award was its last change
function SK.UndoAward(raid, key)
    local last = SK.LastChange(raid)
    if not (last and key and last.k == key) then return false end
    return save(raid, last.n, "undid: " .. (last.why or "an award"), nil, true)
end
SK.Set = save

-- raid names come without surnames: use the guild's full name when exactly one member matches
local function fullName(n)
    if CC.HasSurname and CC.HasSurname(n) then return n end
    if CC.SameName(n, CC.Me()) then return CC.Me() end
    local found
    for _, m in ipairs(CC.Roster and CC.Roster.Members and CC.Roster.Members() or {}) do
        if CC.FirstName(m.name):lower() == n:lower() then
            if found then return n end   -- two members share the first name: keep it as it is
            found = CC.Short(m.name)
        end
    end
    return found or n
end
SK.FullName = fullName

-- a new list in random order, or newcomers added at the bottom (also in random order)
function SK.Ensure(raid, names)
    local have = SK.List(raid)
    local add = {}
    for _, n in ipairs(clean(names)) do
        n = fullName(n)
        if not SK.Pos(raid, n) then add[#add + 1] = n end
    end
    if #add == 0 and data().lists[raid] then return false end
    local list = {}
    for _, n in ipairs(have) do list[#list + 1] = n end
    -- how a new list (or newcomers) are ordered: random, most attended first, or A to Z
    local how = SK.Options().start
    if how == "alpha" then table.sort(add, function(a, b) return a:lower() < b:lower() end)
    elseif how == "attendance" then
        local att = {}
        for _, n in ipairs(add) do att[n] = (L.Attendance and L.Attendance(n, 60)) or 0 end
        shuffle(add)   -- ties in random order
        table.sort(add, function(a, b) return (att[a] or 0) > (att[b] or 0) end)
    else shuffle(add) end
    for _, n in ipairs(add) do list[#list + 1] = n end
    return save(raid, list, #have == 0 and "new list" or ("added " .. #add))
end
function SK.Shuffle(raid) return save(raid, shuffle(clean(SK.List(raid))), "shuffled") end
-- who counts as "here" when someone wins: the raid, plus the bench when the guild says so
function SK.Present()
    local out = {}
    for _, n in ipairs(L.RaidNames()) do out[#out + 1] = n end
    if SK.Options().bench then
        for _, n in ipairs(L.StandbyNames and L.StandbyNames() or {}) do out[#out + 1] = n end
        for _, n in ipairs(CC.RaidNight and CC.RaidNight.Bench and CC.RaidNight.Bench() or {}) do out[#out + 1] = n end
    end
    return out
end
function SK.Add(raid, name)
    if SK.Pos(raid, name) then return false end
    local list = clean(SK.List(raid))
    list[#list + 1] = name
    return save(raid, list, "added " .. name)
end
function SK.Remove(raid, name)
    local list = {}
    for _, n in ipairs(SK.List(raid)) do if not CC.SameName(n, name) then list[#list + 1] = n end end
    return save(raid, list, "removed " .. name)
end
function SK.Move(raid, name, delta)
    local list = clean(SK.List(raid))
    local k = SK.Pos(raid, name)
    if not k then return false end
    local j = math.max(1, math.min(#list, k + delta))
    if j == k then return false end
    table.insert(list, j, table.remove(list, k))
    return save(raid, list, "moved " .. name)
end

-- the suicide: the winner takes the lowest spot held by someone who's here tonight; everyone
-- here below the winner moves up one of those spots. Absent players don't move.
function SK.Suicide(raid, winner, present, key)
    local list = clean(SK.List(raid))
    -- classic Suicide Kings: everyone below the winner moves up, here or not
    if not SK.Options().keep then present = list end
    if not SK.Pos(raid, winner) then list[#list + 1] = CC.Short(winner) end
    local here = {}
    for _, n in ipairs(present or {}) do here[CC.Short(n):lower()] = true end
    here[CC.Short(winner):lower()] = true
    local slots, people, w = {}, {}, nil
    for k, n in ipairs(list) do
        if here[n:lower()] then
            slots[#slots + 1] = k
            if CC.SameName(n, winner) then w = #people + 1 end
            people[#people + 1] = n
        end
    end
    if not w then return false end
    local who = table.remove(people, w)
    people[#people + 1] = who
    for i, k in ipairs(slots) do list[k] = people[i] end
    return save(raid, list, winner .. " won an item", key)
end
-- the pure version for tests and previews: the list after a suicide, without saving
function SK.After(list, winner, present)
    local here = {}
    for _, n in ipairs(present or {}) do here[n:lower()] = true end
    here[winner:lower()] = true
    local out, slots, people, w = {}, {}, {}, nil
    for k, n in ipairs(list) do
        out[k] = n
        if here[n:lower()] then slots[#slots + 1] = k; if n:lower() == winner:lower() then w = #people + 1 end; people[#people + 1] = n end
    end
    if not w then return out end
    local who = table.remove(people, w)
    people[#people + 1] = who
    for i, k in ipairs(slots) do out[k] = people[i] end
    return out
end

------------------------------------------------------------------------
-- sharing: officers send their lists; newer wins
------------------------------------------------------------------------
CC:On("COMM", function(kind, d, who, channel)
    if kind == "SKO" and channel ~= "LOCAL" and who ~= CC.Me() and type(d) == "table" and L.IsOfficer(who) then
        local t = tonumber(d.t) or 0
        local db = data()
        if t > (db.ot or 0) then db.opt, db.ot = cleanOpt(d.o), t; CC:Fire("SK") end
        return
    end
    if kind ~= "SK" or channel == "LOCAL" or who == CC.Me() or type(d) ~= "table" then return end
    if type(d.r) ~= "string" or #d.r > 60 or type(d.n) ~= "table" then return end
    if not L.IsOfficer(who) then return end
    local t = tonumber(d.t) or 0
    local old = data().lists[d.r]
    if old and t <= (old.t or 0) then return end
    local h = {}
    for _, x in ipairs(type(d.h) == "table" and d.h or {}) do
        if type(x) == "table" and type(x.n) == "table" and #h < HIST then
            h[#h + 1] = { n = clean(x.n), why = type(x.why) == "string" and x.why:sub(1, 80) or nil, k = type(x.k) == "string" and x.k:sub(1, 60) or nil,
                t = tonumber(x.t), by = type(x.by) == "string" and x.by or nil }
        end
    end
    data().lists[d.r] = { n = clean(d.n), t = t, by = type(d.by) == "string" and d.by or who, why = type(d.why) == "string" and d.why:sub(1, 80) or nil, h = h }
    CC:Fire("SK", d.r)
end)
CC:On("LOGIN", function()
    C_Timer.After(55 + math.random(0, 20), function()
        if not L.CanEdit() then return end
        for _, r in ipairs(SK.Raids()) do share(r) end
        local db = data()
        if db.opt and db.ot then CC.Send("SKO", { o = db.opt, t = db.ot }, "GUILD") end
    end)
end)
