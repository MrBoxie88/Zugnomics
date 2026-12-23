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

-- the raid a session is for: the instance you're in, else the next raid night's title
function SK.RaidKey()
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

local function share(raid)
    local l = data().lists[raid]
    if not l or not (IsInGuild and IsInGuild()) then return end
    CC.Send("SK", { r = raid, n = l.n, t = l.t, by = l.by }, "GUILD")
end
-- write a list: officers only, shared with the guild
local function save(raid, names, why)
    if not L.CanEdit() then CC.Print("Only officers can change a Suicide Kings list."); return false end
    if type(raid) ~= "string" or raid == "" then return false end
    local old = data().lists[raid]
    data().lists[raid] = { n = clean(names), t = math.max(time(), (old and old.t or 0) + 1), by = CC.Me(), why = why }
    share(raid)
    CC:Fire("SK", raid)
    return true
end
SK.Set = save

-- a new list in random order, or newcomers added at the bottom (also in random order)
function SK.Ensure(raid, names)
    local have = SK.List(raid)
    local add = {}
    for _, n in ipairs(clean(names)) do if not SK.Pos(raid, n) then add[#add + 1] = n end end
    if #add == 0 and data().lists[raid] then return false end
    local list = {}
    for _, n in ipairs(have) do list[#list + 1] = n end
    for _, n in ipairs(shuffle(add)) do list[#list + 1] = n end
    return save(raid, list, #have == 0 and "new list" or ("added " .. #add))
end
function SK.Shuffle(raid) return save(raid, shuffle(clean(SK.List(raid))), "shuffled") end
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
function SK.Suicide(raid, winner, present)
    local list = clean(SK.List(raid))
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
    return save(raid, list, winner .. " won an item")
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
    if kind ~= "SK" or channel == "LOCAL" or who == CC.Me() or type(d) ~= "table" then return end
    if type(d.r) ~= "string" or #d.r > 60 or type(d.n) ~= "table" then return end
    if not L.IsOfficer(who) then return end
    local t = tonumber(d.t) or 0
    local old = data().lists[d.r]
    if old and t <= (old.t or 0) then return end
    data().lists[d.r] = { n = clean(d.n), t = t, by = type(d.by) == "string" and d.by or who }
    CC:Fire("SK", d.r)
end)
CC:On("LOGIN", function()
    C_Timer.After(55 + math.random(0, 20), function()
        if not L.CanEdit() then return end
        for _, r in ipairs(SK.Raids()) do share(r) end
    end)
end)
