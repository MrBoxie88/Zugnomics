# Zugnomics

## 0.14.3

- Lighter on big raids: opening Professions only asks for recipe lists that changed since you last had them, instead of everyone sending everything again
- The automatic version check when a raid forms is done by the leader, assists and officers only, and each raider answers once, a moment apart
- More room for messages arriving together, so busy moments don't drop any
- Boss names and loot links the game keeps hidden are skipped safely everywhere they're read

## 0.14.2

- Fixed an error when hovering something whose tooltip had a name the game keeps hidden (a boss name from the loot window, for example); the tooltip now just skips it
- Settings: the "You" line (Raider · loot settings are read-only) shows in full instead of being cut off

## 0.14.1

- Suicide Kings undo: the SK list page has an Undo button (officers) that puts the list back one change at a time, up to 8 changes, shared with every officer. Changing an award puts the old winner back where they were and drops the new winner instead; undoing an award puts the list back too (when nothing else changed the list since)
- Professions: pick an item and a panel on the right shows it with its materials and everyone who can make it (online first, where they are or when they were last on, their skill), each with a Whisper button. The profession filters wrap onto another line when the window is narrow
- Loot popup: tags that don't fit on the line drop out instead of running off the edge; under Suicide Kings your list spot ("List #2 of 3") shows next to the BiS tag
- Roster: your 3D character follows when you change gear
- SK list: names are in class colors for everyone in the guild, also players the addon hasn't seen yet
- Text boxes (copy, Raid-Helper paste, import, assignments) scroll with the thin Zugnomics bar instead of the game's grey scroll bar
- The bot link's copy box is small, so it no longer covers the setup wizard's Finish button; its help text wraps cleanly
## 0.14.0

- New loot system: Suicide Kings. One list per raid, in random order to start. Whoever wants an item (Need) and is highest on the list wins it and drops to the bottom of tonight's raiders; players who aren't in the raid keep their spot. Off-spec wins don't move anyone. The new SK list page shows each raid's list; officers can move players, add them, add the whole raid group or shuffle. Whisper "dkp" to see where you stand
- Hard reserves: officers right-click an item in the Loot plan and give it to one player ahead of time. Everyone sees it (in the Loot plan and on the loot popup), the council still votes, and the suggestion puts the hard reserve first. It clears when that player gets the item
- Officer notes: right-click an item in the Loot plan to leave a note ("tanks first", "save for Bob"). Only officers see it, in the Loot plan and on the live session when the item drops
- The Loot plan's right-click is now a small menu: priority list, hard reserve, officer note, price
- DKP and EP/GP are kept apart: Standings, the Ledger and My stats only show the points your guild uses (the DKP / EP/GP switch on Standings is gone, the Ledger only awards and lists your kind, and My stats shows your last 30 days instead of the other system). Guilds without points see their own tiles on My stats
- Suicide Kings options (Settings, and the setup wizard): one list per raid or one for all raids; new lists start in random order, by attendance or A to Z; absent players keep their spot or classic SK (everyone below the winner moves up); the bench counts as here; off-spec wins move down too
## 0.13.1

- Raid-Helper names: when you paste an event's JSON and press Read, anyone whose Discord name isn't a character in the guild is listed. Type their character once and it's remembered: the list is shared between officers and used for pastes and the Zugnomics bot
- Zugnomics bot 1.2.0: night reports are posted as cards with the guild crest, and the bot uses the in-game name list
- README brought up to date
## 0.13.0

- Sign-ups: import a Raid-Helper event by pasting its JSON (Import Raid-Helper, next to Post raid, or /zug raidhelper paste). The raid goes on the calendar with everyone who signed up, their class, role and answer; Raid-Helper's description becomes the raid note. Pasting the same event again updates it
- Settings › Tabs: the guild master can hide Sign-ups, Roster, Professions, Loot plan, My stats and Loot history for the whole guild
- Professions: recipes are grouped under category headers (Helms, Gloves, Elixirs, Potions…) on the Professions page and each player's Professions tab. Click a header to fold it; searching a category ("gloves") finds it
- Sign-ups: click a raid's note to copy it, and long notes get room to show
- Roster: the 3D character shows on your own page only (the game can't draw players it can't see)
## 0.12.1

- Windows: the Zugnomics window, Raid check and Boss assignments now share the game's window layer, so clicking your bags, character sheet or another window brings it to the front. Popups (loot vote, ready check, prompts) still stay on top
- Page headers: the line under a page's title stops before the buttons (it used to run under them on the Loot plan), and hovering shows the full text when it's cut off
- Standings: the title no longer covers the crest
- Settings: the DKP auction style has a shorter description, with all three styles explained on hover. Any setting whose description gets cut off shows the full text on hover
## 0.12.0

- New Professions page in the sidebar, under Roster: search "Who can make…" across the whole guild, filter by profession (with how many crafters each has), hover for the item and its materials, click to whisper the first crafter online
- The player panel has a Professions tab: each profession with its skill bar and recipe count, and a searchable list of what they can make
- Your recipes are saved when you open a profession window (the game only shows an addon the recipe list then). With FojjiCore Professions installed, Zugnomics checks its recipe list at login, so no window is needed
- Recipe lists are only sent when someone asks (opening the Professions view asks the guild, at most once every 10 minutes), and are kept for players who are offline
## 0.11.1

- Raid check: your own gear and consumables show again (your name has a surname, the group list leaves it out, so your own row said "no answer"). The same goes for your own name everywhere Zugnomics lists the group: attendance, council, version check, groups
- The On-time bonus button only shows when the guild uses points (DKP, EP/GP, Council + points)
- Boss assignments: the line count no longer runs behind the buttons
- Roster: a sharp class icon in a smooth ring next to the player's name (the old one was blurry)
- Sign-ups: the colour squares in the legend are filled in (the font has no square character), and the Tonight bar's tooltip no longer shows a missing arrow

## 0.11.0

- **New look** to match the Zugnomics logo: dark purple with gold trim, gold corner ornaments on every window, painted icons for every page in the sidebar, and the Zugnomics crest beside each page title
- The Zugnomics name in chat and in the AddOns list is purple and gold
- **Zugnomics bot 1.1.0:** raid nights posted in game go to Discord with their invite time and note, and the bot shows its version when it starts and in `/zugnomics status`. To update, copy the new `zugnomics-bot.js` and `package.json` over the old ones and keep `config.json` and `state.json`

## 0.10.1

- Tonight bar: shows the last five sessions (earlier ones are counted, and all are in the night report) and no longer covers the Night report button
- Adding an item while a test session is still open (from `/zug test`) in a group starts a real session, so the group gets it, instead of adding it to the test only you can see
- Surnames: a loot session from a leader whose name came without its surname was ignored by everyone else, and raiders who answered could still show as "No addon". Names are now matched with and without the surname
- Two characters on one account with the same first name (Coconut Crackalot and Coconut Dotalot) shared one saved full name, so one of them sent loot sessions under the other's name and nobody accepted them. The full name is now kept per character, learned from the server at login, and corrected as soon as one of your own messages comes back under another name
- `/zug comm` checks whether Zugnomics messages get through between players (what the game answered for each send, and what arrived)

## 0.10.0

- New Zugnomics logo: the Z chest in the title bar, minimap button and AddOns list, the full emblem in Settings › About
- **SR+** (Settings › Soft reserve): reserve rolls get a bonus for each raid a raider signed up for and came to while reserving the same item. Officers set the bonus per raid and how high it can go; it starts over when they win the item or reserve something else. Counted once a night at the first boss kill, kept in the officers' ledger (officers can fix a count by hand), added to rolls automatically and announced: "Rafa rolls 63 +20 (SR+) = 83"
- **Import softres.it** on a raid in Sign-ups (officers): paste the raid's CSV export and each reserve goes onto that raider's sign-up; guild members who reserved but hadn't answered are signed up as coming, and names that don't match anyone are listed
- **New loot plan:** the raid's bosses on the left, then one compact row per item with who reserved it (and their SR+ bonus), wishlists and priority; filter All, Reserved or Mine, and search. A new **Raiders** tab shows each raider's reserve for the next raid, their SR+ so far and their wishlist
- **The Raid night page is gone.** Its tools are on the Live session page now: a Raid tools strip for leaders (Raid check, Assignments, Bench, On-time bonus, plus the ready check result and when the bonus was paid) and **Reserved tonight**, which shows what's reserved on each boss and by whom, with their SR+ bonus; it starts on the next boss. The bench has its own small window (`/zug bench`). Boss kills are still recorded by themselves; `/zug kill <boss>` saves one that was missed
- **Tonight bar** along the bottom of Live session: when a loot session ends it drops down into the bar as its boss with the items' icons, so the bar fills up session by session over the raid night. The page clears for the next boss. Hover a tile for who got what and how; click it (or Night report) for the night report. It's empty again the next raid night
- **Night report card:** bosses, items, raiders and points paid at a glance, every item with its winner, how they got it (answer, roll and SR+ bonus, price) and the boss, then who came, who was late, the bench and who signed up but didn't come. Copy or Post to Discord. It opens for officers by itself when they leave the raid, and with `/zug report`
- **Import BiS from FojjiCore** (Loot plan): pick one of your FojjiCore BiS Manager plans and its items from Barrow Deeps, Hyjal and Onyxia go on your wishlist in slot order, added after what's there or replacing it
- Hyjal shows on the loot plan again (its loot table calls it Mount Hyjal)
- **Sign-ups are back, as a calendar.** Every raid sits on its day, colored by your answer (coming, maybe, not answered, absent); several raids on one day stack and get tabs. Pick a raid to answer, choose your spec, add a note, and pick your soft reserve when the guild uses soft reserves (it's already reserved when the raid leader opens reserves that night)
- Raids never close: once a raid is full, new sign-ups go on standby in order and move up when someone drops out (your Zugnomics tells you; players without the addon get a whisper). Officers can move anyone in or onto standby
- Officers: Post raid (or right-click a day) picks the raid, day, start time, invite time, size, roles and a note; Edit and Delete; Remind whispers everyone online who hasn't answered; Invite all (shift-click for standby and bench too); Make groups sorts the raid from the sign-ups; Add player for anyone without the addon. See all lists everyone with role, spec, note and soft reserve
- At login, a small window asks about raids in the next week you haven't answered (`/zug signups remind` turns it off or on). `/zug signups` opens the calendar
- **New Roster page:** the whole guild with the raid team (signed up or raided in the last four weeks) first, item level and last seen. Pick someone for three tabs: **Gear**, a character sheet with every slot's icon, item level and missing enchants (and their character in 3D when they're close by); **Talents**, their three trees with every talent and its rank; and **Overview**, their raid record, professions, resistances, attunements and notes (officers can edit notes there). Gear and talents come from each raider's own Zugnomics when they log in and whenever they change; players without it can be inspected when they're close by. `/zug roster`
- **New setup wizard** (`/zug setup`): loot system, officers (the guild master can add officers by name), then the settings of the system you picked (council voters and answer time, DKP auctions, EP/GP costs, Council + points, or soft reserve and SR+), then where to get the Discord bot. Raid nights are no longer asked here: they're set when you post raids on the calendar. It ends with Post your first raid or a test session
- Settings › Import & export: a Discord row links to the Zugnomics bot
- Fixes for WoW Forever's API: item names, icons and item levels now use `C_Item` (the old `GetItemInfo` and `GetItemIcon` don't exist there), and professions come from `GetProfessions`
- No more Lua errors when chat is hidden from addons (when you die or in combat): those lines are skipped
- Loot window: your DKP sits under the timer, and the subtitle no longer runs under it

## 0.9.0

- **Coconomics is now Zugnomics**, after the guild. It's a new addon folder (Zugnomics): install it, log in once with the old Coconomics folder still there, and Zugnomics copies all your Coconomics data (ledger, history, settings, wishlists, raid nights) and turns Coconomics off. Then `/reload` and delete the Coconomics folder. `/zugnomics` or `/zug` opens it. Zugnomics and older Coconomics versions still talk to each other in raids
- The Discord bot is now the Zugnomics bot (`/zugnomics setup` in Discord). Copy `config.json` and `state.json` from your old bot folder into the new one to keep its setup
- New Zugnomics logo: the helmet badge in the title bar, minimap button and AddOns list, the full emblem in Settings › About
- Loot plan shows only the raids open on WoW Forever: Barrow Deeps, Hyjal Summit and Onyxia's Lair (no dungeons or classic raids)
- Boss kills are recorded automatically by every raider's Zugnomics, not just the points officer's: the boss shows as killed on the loot plan and in tonight's kills. Attendance and points are still written by the points officer only
- Loot plan: search box for items, bosses and players (on a priority list, wishlist or reserve) across every raid; `/zug plan <text>` opens it searching. Smaller, tighter loot cards
- New Roster page: everyone in the guild with their level, rank and attendance. Pick someone to see their raid record (attendance, items won, last item), professions, resistances, attunements and guild notes. Raiders with Zugnomics share their profile when they log in. `/zug roster`
- Removed the Sign-ups and Groups pages
- Smaller minimap button
- Ready check: the consumables check shows in a popup (who has no flask or elixirs, who has no food, with "Tell the raid" and "Open raid check") instead of a line in chat. Drag it where you like; it closes by itself when everyone is ready
- The Zugnomics bot replaces Zugnomics Sync: a Discord bot that runs on an officer's PC (GitHub repo, `companion` folder). It watches your raid channels and syncs as soon as Raid-Helper posts, edits or deletes an event, keeps syncing raid nights both ways, and posts the night report
- Night reports for Discord: saved when an officer leaves the raid group or logs out after a raid (or with `/zug report discord`), then posted by the bot; a later report the same night edits the post

## 0.8.3

- WoW Forever surnames: players are told apart by first name and surname, so two players with the same first name stay separate
- Fixed players showing twice on sign-ups: the game gives your own name without your surname, so your own messages coming back from the server counted as someone else. Coconomics now learns your full name from the server when you log in
- Old raid nights are cleaned up: an answer saved under a bare first name moves to the one player with that first name and a surname
- Add player and `/coco officer add` take a full name with surname
- Raid-Helper, both ways, with the new Coconomics Sync companion app (in the GitHub repo's `companion` folder): Raid-Helper events and sign-ups from Discord become raid nights, and raid nights posted, moved or deleted in Coconomics are posted, edited or deleted in Raid-Helper. `/coco raidhelper` imports again and shows when it last synced. A Discord channel per raid size: nights posted in game go to the 10-man, 20-man or Onyxia channel, and Discord events get the raid size of their channel

## 0.8.2

- Post a raid night from a calendar: pick the raid, day, start time, raid size and roles
- Raid sizes (10, 20 or 40-man) on every raid night, with the usual roles filled in; the night shows "12 of 40 signed"
- Raid buttons for the raids open on WoW Forever: Barrow Deeps (10), Hyjal Summit (20), Onyxia's Lair (40)
- Officers can edit a raid night after posting it (name, day, time, size, roles); answers stay
- Officers can click a name on a raid night to change their role or move them (coming, late, bench...), and add players by name
- The date line on a raid night is no longer cut off by the buttons
- Gear check only checks the Onyxia attunement

## 0.8.1

- Raid check no longer looks for world buffs, which don't work in WoW Forever raids

## 0.8.0

- Only officers can change settings. Raiders see their own options (auto-pass, window) and who the officers are
- The guild master sets the officer rank for the whole guild and can add officers by name (Settings › Officers, or `/coco officer add Name`); other clients ignore officer changes that don't come from the guild master
- Shift-click any item in Coconomics to link it in chat (opens the chat box if it's closed); Ctrl-click tries it on
- Re-award and refund: right-click an award in History (or "Change winner" in the session) to give it to someone else or undo it; points follow through the ledger
- Tier tokens and set progress: tokens show which classes they're for, and every set piece shows how many of the set you already wear
- Automatic weekly decay on your reset day (Settings › Points), `/coco decay`
- Anti-snipe for open DKP auctions: a late top bid puts the clock back (Settings › DKP bidding)
- Auto-invite: invite every sign-up from the Sign-ups page or `/coco invite`; guild members can whisper "inv"
- Roles on sign-ups: tank, healer or DPS, counted against the night's targets ("BWL (2/6/17) @ Fri 19:30"); `signup coming tank` works by whisper
- Boss assignments: a job list per boss, posted to the raid and whispered to each player (`/coco assign`, Raids › Assignments)
- Gear check: missing enchants, resistances and attunements (Raid check › Gear, `/coco gear`)
- Discord export: ready-made posts for standings, tonight's loot and sign-ups (`/coco discord`)
- First-time setup wizard for new guilds (`/coco setup`)
- Settings follow the loot system: rows it doesn't use (DKP or EP/GP values, decay, boss and on-time points, point imports, item prices, anonymous votes) are hidden, and the cards close up

## 0.7.0

First public release.

### Loot
- Loot council, DKP (open, sealed, second price), EP/GP, council + points, and soft reserve
- Every item from a boss in one session, with a popup for raiders
- Officers pick the loot system for the whole guild; pages it doesn't use are hidden
- `/coco testsystem` tries any system on your own client
- Item price overrides, proxy bids in open DKP auctions, auto-pass on items you can't use
- Trade timers: awarded items go into the trade window with their winner

### Points
- Synced points ledger with decay, alts, imports (CSV, officer notes, MonolithDKP, RCLootCouncil) and backups
- Automatic boss-kill points, on-time bonus, attendance and bench

### Planning
- Loot plan: tonight's bosses in kill order with priorities, wishlists, reserves and prices
- That's My BiS and softres.it imports
- Boss loot learned in game and shared across the guild
- Sign-ups, group setups, My stats, raid check, end-of-night report

### Everyone else
- Whisper commands for raiders without the addon
- Update notice when a guildmate runs a newer version (`/coco update`)
