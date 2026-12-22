local _, CC = ...
local L = CC.Ledger

-- Raid-Helper events from Discord, brought in by the Zugnomics bot (it runs on an officer's PC).
-- It writes ZugnomicsRaidHelper into Sync/RaidHelper.lua; we read it at login and on /reload.
-- An officer's client turns each event into a raid night and copies the sign-ups across, and
-- the guild gets them the usual way.
local RH = {}
CC.RaidHelper = RH

local VALID = { coming = true, late = true, tentative = true, bench = true, absent = true }
local ROLE = { tank = true, healer = true, dps = true }
local SIZES = { ["barrow deeps"] = 10, ["hyjal summit"] = 20, ["onyxia's lair"] = 40, ["onyxia"] = 40, ["ony"] = 40, ["hyjal"] = 20, ["bd"] = 10 }

local function sizeFor(title)
    local t = (title or ""):lower()
    for k, n in pairs(SIZES) do if t == k or t:find(k, 1, true) then return n end end
end

function RH.Data()
    local d = ZugnomicsRaidHelper
    if type(d) ~= "table" or type(d.events) ~= "table" or not tonumber(d.at) then return nil end
    return d
end

-- the raid night that holds this Raid-Helper event
local function nightFor(id)
    for _, e in pairs(CC.SignUps.Data()) do if e.rh == id and not e.del then return e end end
end

------------------------------------------------------------------------
-- the name list: Discord names that aren't the character's name, linked by an officer.
-- Shared between officers, used for pasted JSON and the Zugnomics bot alike.
------------------------------------------------------------------------
local function namesDB()
    local d = CC.DB()
    d.rhNames = d.rhNames or { m = {}, t = 0 }
    return d.rhNames
end
function RH.Names() return namesDB().m end
-- the character a Discord name is linked to (case doesn't matter)
function RH.Linked(discord)
    if type(discord) ~= "string" then return nil end
    local m, low = RH.Names(), discord:lower()
    if m[discord] then return m[discord] end
    for k, v in pairs(m) do if k:lower() == low then return v end end
end
-- the list, written where the Zugnomics bot reads it (one "Discord\tCharacter" per line)
local function saveForBot()
    local out = {}
    for k, v in pairs(RH.Names()) do out[#out + 1] = (k:gsub("[%c]", " ")) .. "\t" .. (v:gsub("[%c]", " ")) end
    table.sort(out)
    CC.DB().rhNamesOut = table.concat(out, "\n")
end
local function shareNames()
    if L.CanEdit() and IsInGuild and IsInGuild() then CC.Send("RN", { m = RH.Names(), t = namesDB().t }, "GUILD") end
end
function RH.Link(discord, character)
    if not L.CanEdit() then CC.Print("Only officers can link names."); return false end
    discord = type(discord) == "string" and CC.Trim(discord):sub(1, 40) or ""
    if discord == "" then return false end
    character = type(character) == "string" and CC.Trim(character):sub(1, 40) or ""
    if character:lower() == discord:lower() then character = "" end
    if (RH.Linked(discord) or "") == character then return true end   -- nothing changed
    local m = RH.Names()
    for k in pairs(m) do if k:lower() == discord:lower() then m[k] = nil end end
    if character ~= "" and character:lower() ~= discord:lower() then m[discord] = character end
    local db = namesDB()
    db.t = math.max(time(), (db.t or 0) + 1)
    saveForBot()
    shareNames()
    CC:Fire("RHNAMES")
    return true
end
CC:On("COMM", function(kind, d, who)
    if kind ~= "RN" or who == CC.Me() or type(d) ~= "table" or type(d.m) ~= "table" then return end
    if not L.IsOfficer(who) then return end
    local t = tonumber(d.t) or 0
    local db = namesDB()
    if t <= (db.t or 0) then return end
    local m, n = {}, 0
    for k, v in pairs(d.m) do
        if type(k) == "string" and type(v) == "string" and #k <= 40 and #v <= 40 and n < 300 then m[k] = v; n = n + 1 end
    end
    db.m, db.t = m, t
    saveForBot()
    CC:Fire("RHNAMES")
end)
-- officers pass the list on to each other after logging in
CC:On("LOGIN", function()
    C_Timer.After(40 + math.random(0, 20), function() if next(RH.Names()) then shareNames() end end)
end)

-- is this someone in the guild (or linked to someone)?
function RH.Known(name)
    if RH.Linked(name) then return true end
    return CC.GuildRank(CC.Short(name)) ~= nil
end

local importFrom
function RH.Import(quiet)
    local data = RH.Data()
    if not data then if not quiet then CC.Print("No Raid-Helper sync yet. Run the Zugnomics bot on your PC, then /reload.") end return 0 end
    return importFrom(data, quiet, true)
end
function importFrom(data, quiet, fromBot)
    if not L.CanEdit() then
        if not quiet then CC.Print("Raid-Helper events are brought in by an officer's client.") end
        return 0
    end
    local SU = CC.SignUps
    local nights, people = 0, 0
    -- nights posted in game that the Zugnomics bot has put on Discord: link them first, so the
    -- events below find them and don't make a second night
    if type(data.created) == "table" then
        for eid, rhid in pairs(data.created) do
            local e = type(eid) == "string" and SU.Get(eid)
            if e and not e.rh and type(rhid) == "string" then e.rh = rhid:sub(1, 40); SU.Edit(e.id, e.title, e.t, nil, e.sz) end
        end
    end
    -- events deleted in Discord
    if type(data.gone) == "table" then
        for _, rhid in ipairs(data.gone) do
            local e = nightFor(rhid)
            if e and e.t > time() then SU.Delete(e.id); CC.Print(("Raid-Helper: %s was deleted in Discord, so it's gone here too."):format(e.title)) end
        end
    end
    for _, ev in ipairs(data.events) do
        local id, t = type(ev.id) == "string" and ev.id:sub(1, 40), tonumber(ev.t)
        if id and t and t > time() - 12 * 3600 then
            local title = type(ev.title) == "string" and CC.Trim(ev.title):sub(1, 60) or "Raid"
            local e = nightFor(id)
            local note = type(ev.note) == "string" and ev.note ~= "" and ev.note or nil
            if not e then
                -- the size from the raid's name, else from the Discord channel it's in
                local sz = tonumber(ev.sz)
                e = SU.Post(title, t, note, nil, sizeFor(title) or ((sz and sz >= 5 and sz <= 40) and sz or nil))
                if e then e.rh = id; SU.Edit(e.id, title, t, nil, e.sz); nights = nights + 1 end
            elseif e.t ~= t or e.title ~= title then
                SU.Edit(e.id, title, t, nil, e.sz)   -- moved or renamed in Discord
            end
            if e and type(ev.signups) == "table" then
                for _, s in ipairs(ev.signups) do
                    local name = type(s.n) == "string" and (RH.Linked(s.n) or CC.Short(s.n)) or nil
                    -- linked after an earlier import: the answer under the Discord name steps aside
                    if name and name ~= s.n and e.ans and e.ans[s.n] and e.ans[s.n].n == "Raid-Helper" and e.ans[s.n].s ~= "absent" then
                        SU.AnswerFor(e.id, s.n, "absent", nil, nil, "Raid-Helper")
                    end
                    local status = VALID[s.s] and s.s or "coming"
                    if name and #name <= 40 then
                        local have = e.ans and e.ans[name]
                        -- an answer given in game after the Discord sign-up wins
                        -- (no time from Raid-Helper: the in-game answer always wins)
                        local rhAt = tonumber(s.at) or 0
                        local fromRH = have and have.n == "Raid-Helper"
                        local changed = not have or have.s ~= status or (ROLE[s.r] and have.ro ~= s.r)
                        if changed and (not have or fromRH or (have.t or 0) < rhAt) then
                            local class = type(s.c) == "string" and s.c or nil
                            if SU.AnswerFor(e.id, name, status, class, ROLE[s.r] and s.r or nil, "Raid-Helper") then people = people + 1 end
                        end
                    end
                end
            end
        end
    end
    if fromBot then CC.DB().rhImported = data.at end
    if not quiet or nights > 0 or people > 0 then
        CC.Print(("Raid-Helper: %d new raid night%s, %d sign-up%s updated%s."):format(nights, nights == 1 and "" or "s", people, people == 1 and "" or "s",
            fromBot and (" (synced " .. date("%H:%M", data.at) .. ")") or ""))
    end
    return nights + people, nights, people
end

------------------------------------------------------------------------
-- pasting Raid-Helper's own JSON (an event's JSON export), no bot needed
------------------------------------------------------------------------
-- a small JSON reader: objects, arrays, strings, numbers, true/false/null
local function parseJSON(text)
    local pos, len = 1, #text
    local function skip() pos = text:find("[^ \t\r\n]", pos) or len + 1 end
    local value
    local function str()
        local out, i = {}, pos + 1
        while i <= len do
            local c = text:sub(i, i)
            if c == '"' then pos = i + 1; return table.concat(out) end
            if c == "\\" then
                local n = text:sub(i + 1, i + 1)
                if n == "u" then
                    local code = tonumber(text:sub(i + 2, i + 5), 16) or 63
                    if code < 128 then out[#out + 1] = string.char(code)
                    elseif code < 2048 then out[#out + 1] = string.char(192 + math.floor(code / 64), 128 + code % 64)
                    else out[#out + 1] = string.char(224 + math.floor(code / 4096), 128 + math.floor(code / 64) % 64, 128 + code % 64) end
                    i = i + 6
                else
                    out[#out + 1] = ({ n = "\n", t = " ", r = "", b = "", f = "" })[n] or n
                    i = i + 2
                end
            else
                local j = text:find('["\\]', i) or len + 1
                out[#out + 1] = text:sub(i, j - 1)
                i = j
            end
        end
        error("a string never ends")
    end
    function value(depth)
        if depth > 20 then error("nested too deep") end
        skip()
        local c = text:sub(pos, pos)
        if c == "{" then
            local t = {}
            pos = pos + 1; skip()
            if text:sub(pos, pos) == "}" then pos = pos + 1; return t end
            while true do
                skip()
                if text:sub(pos, pos) ~= '"' then error("expected a name at " .. pos) end
                local k = str(); skip()
                if text:sub(pos, pos) ~= ":" then error("expected : at " .. pos) end
                pos = pos + 1
                t[k] = value(depth + 1); skip()
                local d = text:sub(pos, pos); pos = pos + 1
                if d == "}" then return t end
                if d ~= "," then error("expected , or } at " .. (pos - 1)) end
            end
        elseif c == "[" then
            local t = {}
            pos = pos + 1; skip()
            if text:sub(pos, pos) == "]" then pos = pos + 1; return t end
            while true do
                t[#t + 1] = value(depth + 1); skip()
                local d = text:sub(pos, pos); pos = pos + 1
                if d == "]" then return t end
                if d ~= "," then error("expected , or ] at " .. (pos - 1)) end
            end
        elseif c == '"' then return str()
        elseif text:sub(pos, pos + 3) == "true" then pos = pos + 4; return true
        elseif text:sub(pos, pos + 4) == "false" then pos = pos + 5; return false
        elseif text:sub(pos, pos + 3) == "null" then pos = pos + 4; return nil
        else
            local num = text:match("^-?%d+%.?%d*[eE]?[-+]?%d*", pos)
            if not num or num == "" then error("unexpected '" .. c .. "' at " .. pos) end
            pos = pos + #num
            return tonumber(num)
        end
    end
    local ok, v = pcall(value, 0)
    if not ok then return nil, tostring(v):gsub("^.-:%d+: ", "") end
    return v
end
RH.ParseJSON = parseJSON

-- the same reading of a sign-up as the Zugnomics bot's
local STATUS_CLASSES = { absence = "absent", absent = "absent", late = "late", tentative = "tentative", bench = "bench" }
local CLASSES = { warrior = 1, paladin = 1, hunter = 1, rogue = 1, priest = 1, shaman = 1, mage = 1, warlock = 1, druid = 1, deathknight = 1 }
local function roleOf(su)
    local r = ((su.roleName or "") .. " " .. (su.specName or "")):lower()
    if r:find("tank") or r:find("protection") or r:find("guardian") or r:find("blood") then return "tank" end
    if r:find("heal") or r:find("holy") or r:find("restoration") or r:find("discipline") then return "healer" end
    return "dps"
end
local function toEvent(ev)
    if type(ev) ~= "table" then return nil end
    local t = tonumber(ev.startTime) or tonumber(ev.unixtime) or tonumber(ev.date)
    if t and t > 1e11 then t = math.floor(t / 1000) end          -- milliseconds
    if not t and type(ev.date) == "string" and type(ev.time) == "string" then
        local d, m, y = ev.date:match("^(%d+)%-(%d+)%-(%d+)$")
        local hh, mm = ev.time:match("^(%d+):(%d+)")
        if d and hh then t = time({ year = tonumber(y), month = tonumber(m), day = tonumber(d), hour = tonumber(hh), min = tonumber(mm) }) end
    end
    local id = ev.id or ev.eventId or ev.messageId
    if not (id and t) then return nil end
    local out = { id = tostring(id):sub(1, 40), t = t, title = type(ev.title) == "string" and ev.title or "Raid", signups = {} }
    if type(ev.description) == "string" then out.note = CC.Trim(ev.description:gsub("[%c]", " ")):sub(1, 200) end
    local seen = {}
    for _, su in ipairs(type(ev.signUps) == "table" and ev.signUps or type(ev.signups) == "table" and ev.signups or {}) do
        local name = type(su) == "table" and type(su.name) == "string" and CC.Trim(su.name) or nil
        if name and name ~= "" and not seen[name:lower()] then
            seen[name:lower()] = true
            local cls = tostring(su.className or ""):lower()
            local status = STATUS_CLASSES[CC.Trim(cls)] or (tostring(su.status or ""):lower() == "queued" and "bench") or "coming"
            local c = cls:gsub("[^a-z]", "")
            out.signups[#out.signups + 1] = { n = name, s = status, r = roleOf(su), c = CLASSES[c] and c:upper() or nil, at = tonumber(su.entryTime) }
        end
    end
    return out
end

-- read pasted JSON without importing: { events, unknown = { Discord names not in the guild } }
local function readJSON(text)
    if type(text) ~= "string" or not text:find("[%[{]") then return nil, "Paste Raid-Helper's JSON first." end
    local v, err = parseJSON(text)
    if not v then return nil, "That isn't JSON Raid-Helper wrote (" .. tostring(err) .. ")." end
    local list = {}
    local function add(x) local e = toEvent(x); if e then list[#list + 1] = e end end
    if type(v) == "table" and (v.signUps or v.startTime or v.title) then add(v)
    elseif type(v) == "table" and #v > 0 then for _, x in ipairs(v) do add(x) end
    elseif type(v) == "table" then
        for _, k in ipairs({ "postedEvents", "events", "data" }) do
            if type(v[k]) == "table" then for _, x in ipairs(v[k]) do add(x) end end
        end
    end
    if #list == 0 then return nil, "No Raid-Helper event in that JSON (it needs an id and a start time)." end
    return list
end
function RH.PreviewJSON(text)
    local list, err = readJSON(text)
    if not list then return nil, err end
    local unknown, seen = {}, {}
    for _, ev in ipairs(list) do
        for _, su in ipairs(ev.signups) do
            if not seen[su.n:lower()] and not RH.Known(su.n) then seen[su.n:lower()] = true; unknown[#unknown + 1] = su.n end
        end
    end
    table.sort(unknown, function(a, b) return a:lower() < b:lower() end)
    return list, unknown
end

-- the JSON may be one event, a list of them, or wrapped ({ "postedEvents": [...] } and the like)
function RH.ImportJSON(text)
    if not L.CanEdit() then return nil, "Only officers can import raids." end
    local list, err = readJSON(text)
    if not list then return nil, err end
    local total, nights, people = importFrom({ events = list, at = time() }, false, false)
    return list, nights, people
end

function RH.Status()
    local data = RH.Data()
    if not data then return "No Raid-Helper sync yet" end
    local n = 0
    for _ in ipairs(data.events) do n = n + 1 end
    return ("%d Raid-Helper event%s, synced %s"):format(n, n == 1 and "" or "s", CC.Ago and (date("%a %H:%M", data.at)) or "")
end

-- what the Zugnomics bot should do in Discord, saved with the addon's data on /reload and logout:
-- new nights I posted, and changes and deletes of nights that are on Discord
local function clean(s) return (tostring(s or ""):gsub("[%c]", " ")) end
function RH.Outbox()
    local out = {}
    if not (L.CanEdit() and RH.Data()) then return "" end
    local me = CC.Me()
    for id, e in pairs(CC.SignUps.Data()) do
        if e.del then
            if e.rh then out[#out + 1] = "D\t" .. clean(e.rh) end
        elseif e.t > time() - 3600 then
            if e.rh then
                out[#out + 1] = ("E\t%s\t%d\t%s"):format(clean(e.rh), e.t, clean(e.title))
            elseif e.o and CC.SameName(e.o, me) then
                local tg = CC.SignUps.Targets(e)
                -- invite time and note on the end: older bots just ignore them
                out[#out + 1] = ("N\t%s\t%d\t%d\t%s\t%d/%d/%d\t%d\t%s"):format(clean(id), e.t, CC.SignUps.Size(e), clean(e.title), tg.tank or 0, tg.healer or 0, tg.dps or 0,
                    tonumber(e.inv) or 0, clean(e.note))
            end
        end
    end
    table.sort(out)
    return table.concat(out, "\n")
end
local function saveOutbox() CC.DB().rhOutbox = RH.Outbox() end
CC:On("SIGNUPS", saveOutbox)

-- after login and every /reload, once the roster and sign-ups have caught up
CC:On("LOGIN", function()
    C_Timer.After(25, function() if RH.Data() then RH.Import(true) end; saveOutbox() end)
end)
