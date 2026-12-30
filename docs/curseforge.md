![Zugnomics](https://raw.githubusercontent.com/MrBoxie88/Zugnomics/main/docs/images/logo.png)

# Zugnomics · Loot Economy for WoW Forever

**Loot council, DKP, EP/GP and soft reserve in one addon, with the raid-night tools around it: sign-ups, raid check, boss assignments, a guild roster with gear and professions, and the night report.**

Built by the guild **Zug** for WoW Forever. Officers pick the guild's loot system once; everyone follows it, and tabs the system doesn't use disappear.

> ✨ **New in 0.14** · **Suicide Kings** with undo · **Hard reserves** · Officer-only **item notes** · a **Professions** page that lists every crafter with a Whisper button · lighter on 40-player raids

---

## 🚀 Your first raid in 5 steps

1. **Everyone installs Zugnomics.** Raiders who don't can still answer by whisper.
2. **The GM or an officer runs the setup wizard.** It opens by itself the first time an officer logs in, or type `/zug setup`. Pick the loot system and your officers, and that's it for the guild.
3. **Form the raid and set master loot** to whoever hands out items.
4. **Loot the boss.** The loot master gets a **Start council** banner (or bid window, or roll, depending on your system). One click and every raider gets a popup for each item.
5. **Raiders answer, the loot master clicks Award.** The winner is announced in raid chat, the item goes in the trade window when you open a trade, and it all lands in Loot history.

After the raid, `/zug report` posts the night's summary, and the Discord bot can send it to your server as a card.

---

## ![](https://raw.githubusercontent.com/MrBoxie88/Zugnomics/main/docs/images/session.png) Live loot

![session](https://raw.githubusercontent.com/MrBoxie88/Zugnomics/main/docs/screenshots/session.png)

Every item from a boss goes up at once. Raiders answer, the council votes or players bid, and Zugnomics suggests the winner.

- 🏆 **Loot council**: answers (BiS, upgrade, minor, off spec, xmog), notes, votes, equipped gear and each candidate's loot history side by side
- 💰 **DKP**: open, sealed or second-price auctions, anti-snipe, proxy bids, weekly decay, item price overrides
- ⚖️ **EP/GP**: EP for attendance and boss kills, GP per item, decay
- 🤝 **Council + points**: the council votes with points shown on every row
- 🎲 **Soft reserve** with **SR+**, and softres.it import
- 👑 **Suicide Kings**: one list per raid. Highest on the list wins and drops to the bottom; players who aren't there keep their spot
- 📌 **Hard reserves**: an item meant for one player, shown to all and suggested first, still voted
- 📣 Awards announced in raid chat
- Re-award and refund, tier tokens, auto-pass and trade timers

## ![](https://raw.githubusercontent.com/MrBoxie88/Zugnomics/main/docs/images/plan.png) Loot plan

![plan](https://raw.githubusercontent.com/MrBoxie88/Zugnomics/main/docs/screenshots/plan.png)

- Wishlists and priority lists, with **BiS import** from That's My BiS and FojjiCore
- What drops from each boss, and who has it reserved tonight
- Search every raid's loot
- 📝 Officer notes on items ("tanks first"), seen only by officers, also when the item drops

## ![](https://raw.githubusercontent.com/MrBoxie88/Zugnomics/main/docs/images/signups.png) Sign-ups and raid night

![signups](https://raw.githubusercontent.com/MrBoxie88/Zugnomics/main/docs/screenshots/signups.png)

- 📅 **Calendar**: officers right-click a day to post a raid, and each day is colored by your answer. You can still sign up after a raid fills, in case someone doesn't show
- 🔗 **Raid-Helper import**: paste an event's JSON and the raid comes in with everyone's class, role and answer. Discord names that aren't characters are linked once and remembered
- 📋 **Raid check** popup: flasks, food, gear, enchants and resistances for the whole group
- 🛡️ Boss assignments, role composition, auto-invite, and a bench with an on-time bonus
- ⚔️ **Boss kills recorded automatically**: the Tonight bar fills boss by boss, and the night report is one click away
- Click a raid's note to copy it (Discord links, guides)

## ![](https://raw.githubusercontent.com/MrBoxie88/Zugnomics/main/docs/images/roster.png) Roster

![roster](https://raw.githubusercontent.com/MrBoxie88/Zugnomics/main/docs/screenshots/roster.png)

- Every guild member's gear as a character sheet, plus their talents and raid record (attendance, loot, attunements, notes)
- Raiders listed first, then the rest of the guild
- Your own page shows your 3D character

## ![](https://raw.githubusercontent.com/MrBoxie88/Zugnomics/main/docs/images/professions.png) Professions

![professions](https://raw.githubusercontent.com/MrBoxie88/Zugnomics/main/docs/screenshots/professions.png)

- 🔍 **"Who can make…"** across the whole guild: search an item, or a kind like *gloves*
- 📂 Recipes grouped by **category** (Helms, Gloves, Elixirs, Potions…) under headers you can fold
- Filter by profession, hover for materials, click to whisper the first crafter online
- Recipes are saved when you open a profession window, or automatically with FojjiCore Professions

## ![](https://raw.githubusercontent.com/MrBoxie88/Zugnomics/main/docs/images/standings.png) Standings, history and stats

![history](https://raw.githubusercontent.com/MrBoxie88/Zugnomics/main/docs/screenshots/history.png)
![stats](https://raw.githubusercontent.com/MrBoxie88/Zugnomics/main/docs/screenshots/stats.png)

- **Standings** and **Ledger** for the point systems: an append-only record synced between officers, with forgery protection
- **Loot history**: every award, searchable, exportable to CSV and Discord
- **My stats**: your points, attendance, items won and wishlist

## ![](https://raw.githubusercontent.com/MrBoxie88/Zugnomics/main/docs/images/settings.png) Built for guilds

![settings](https://raw.githubusercontent.com/MrBoxie88/Zugnomics/main/docs/screenshots/settings.png)

- 🧭 **Setup wizard**: loot system, officers, settings, Discord
- 🔒 **Only officers and the GM change settings**. The GM can add officers by name, and **hide tabs** the guild doesn't use, for everyone
- 💬 **Whisper commands** for raiders who don't run the addon
- 🔔 **Version check** tells everyone when an update is out
- 🤖 **Zugnomics bot** (optional): keeps Raid-Helper and the addon in sync both ways, and posts each night report as a card with the guild crest
- Handles WoW Forever surnames everywhere

---

## 💬 Commands

`/zug` opens Zugnomics. The ones you'll use most:

- `/zug plan [search]` · the Loot plan
- `/zug sr [item]` · soft-reserve an item (shift-click it in)
- `/zug signups` · the next raid's sign-up
- `/zug roster` · the guild roster
- `/zug trade` · items you still need to trade
- `/zug version` · versions in your group

**Officers:** `/zug add [items]` start a session · `/zug end` · `/zug check` raid check · `/zug gear` gear check · `/zug invite` · `/zug report` night report · `/zug raidhelper paste` import from Raid-Helper · `/zug settings`

**No addon?** Whisper the loot master: `loot`, `need`, `1 os`, `pass all`, `bid 50 on 1`, `sr [item]`, `help`. Whisper an officer: `dkp`, `signup coming tank`, `bench`, `inv`.

📖 Every command is in the [full list on GitHub](https://github.com/MrBoxie88/Zugnomics#slash-commands).

---

## 🐉 Supported raids

| Raid | Size |
|---|---|
| Barrow Deeps | 10 |
| Hyjal Summit | 20 |
| Onyxia's Lair | 40 |

More as they release.

## 🐛 Feedback

Found a bug or have an idea? [Open an issue on GitHub](https://github.com/MrBoxie88/Zugnomics/issues).

*Formerly **Coconomics**. Works alongside players still on older versions.*
