# Zugnomics

**Loot economy for WoW Forever raids.** Loot council, DKP, EP/GP and soft reserve in one addon, plus the raid-night tools around it: sign-ups, raid check, boss assignments, a guild roster with gear and professions, and the end-of-night report.

Built by the guild **Zug**. Type `/zug` in game to open it.

## Quick start: your first raid

1. **Everyone installs Zugnomics.** Raiders who don't can still answer by whisper.
2. **The GM or an officer runs the setup wizard.** It opens by itself the first time an officer logs in, or type `/zug setup`. Pick the loot system and your officers, and that's it for the guild.
3. **Form the raid and set master loot** to whoever hands out items.
4. **Loot the boss.** The loot master gets a **Start council** banner (or bid window, or roll, depending on your system). One click and every raider gets a popup for each item.
5. **Raiders answer, the loot master clicks Award.** The winner is announced in raid chat, the item goes in the trade window when you open a trade, and it all lands in Loot history.

After the raid, `/zug report` posts the night's summary, and the Discord bot can send it to your server as a card.

## Screenshots

| | |
|---|---|
| ![Live session](docs/screenshots/session.png)<br>Live session | ![Loot plan](docs/screenshots/plan.png)<br>Loot plan |
| ![Sign-ups](docs/screenshots/signups.png)<br>Sign-ups | ![Roster](docs/screenshots/roster.png)<br>Roster |
| ![Professions](docs/screenshots/professions.png)<br>Professions | ![My stats](docs/screenshots/stats.png)<br>My stats |
| ![Loot history](docs/screenshots/history.png)<br>Loot history | ![Settings](docs/screenshots/settings.png)<br>Settings |

## Loot systems

The guild's officers pick one in Settings, and everyone in the guild with Zugnomics follows it. Pages and settings a system doesn't use are hidden.

| System | How loot is decided |
|---|---|
| Loot council | Raiders answer (BiS, upgrade, minor, off spec, xmog), the council votes |
| DKP | Open, sealed or second-price auctions, with anti-snipe, proxy bids and optional zero-sum |
| EP/GP | Highest priority (EP ÷ GP) among Need wins; GP is priced per item |
| Council + points | The council votes with DKP or priority shown on every row |
| Soft reserve | Raiders reserve items before the raid and reservers roll; SR+ adds a roll bonus for every raid you attend reserving the same item. softres.it import |
| Suicide Kings | One list per raid, in random order to start. Whoever wants an item and is highest on the list wins it and drops to the bottom of tonight's raiders; players who aren't there keep their spot, and off-spec wins don't move anyone |

Every system: several items up at once, **hard reserves** (an officer gives an item to one player ahead of time: everyone sees it, the council still votes, and it's suggested first), re-award and refund, tier tokens, auto-pass, trade timers, awards announced in raid chat, and weekly decay for the point systems.

## Pages

- **Live session**: every item from a boss at once, with answers, votes, bids, rolls, equipped gear and suggested winners. When the session ends it moves to the Tonight bar, which fills up boss by boss
- **Loot plan**: every boss's loot with priorities, wishlists, reserves and prices. Search, plus BiS import from That's My BiS and FojjiCore. Officers right-click an item for its priority list, hard reserve, price, or an officer note ("tanks first") that only officers see, here and when it drops
- **Sign-ups**: a month calendar. Officers right-click a day to post a raid (several on one day is fine) and can edit its time, size and roles later, or import one from Raid-Helper. Days are colored by your answer, sign-ups stay open after the raid fills, and clicking a raid's note copies it
- **Roster**: the whole guild, raiders first. Each player's gear as a character sheet, talents, professions, and their raid record (attendance, loot, attunements, notes). Your own page shows your 3D character
- **Professions**: who in the guild can make what, grouped by category (Helms, Gloves, Elixirs, Potions…) under headers you can fold. Search an item or a kind ("gloves"), filter by profession, hover for materials, click to whisper a crafter who's online
- **Standings** and **Ledger** (point systems): an append-only record of awards, decay and item costs, synced between officers, with forgery protection
- **SK list** (Suicide Kings): each raid's list, with who's in the raid tonight. Officers can move players, add them or shuffle a list
- **Loot history**: every award, searchable, exportable to CSV and Discord
- **My stats**: your points, standing, attendance, items won and wishlist
- **Settings**: officers and the GM only. The GM can also add officers by name, and hide tabs the guild doesn't use (Sign-ups, Roster, Professions, Loot plan, My stats, Loot history) for everyone

## Raid-night tools

- **Raid check** popup: flasks, elixirs and food, gear, enchants, resistances and attunements for the whole group
- **Boss assignments**, role composition, auto-invite from sign-ups, and a bench with an on-time bonus
- **Boss kills recorded automatically**, with points for the point systems
- **Night report**: bosses, loot, points and attendance, ready for Discord
- **Version check**: tells everyone when a guildmate runs a newer version
- **Setup wizard** for new guilds: loot system, officers, the system's settings, Discord

## Professions: where the recipes come from

The game only shows an addon your recipes while a profession window is open, so open each of yours once and Zugnomics remembers them. With **FojjiCore Professions** installed it reads them at login instead. Recipe lists are only sent when someone asks (opening the Professions page asks the guild, at most every 10 minutes) and are kept for players who are offline.

## Discord and Raid-Helper

Two ways to bring Raid-Helper sign-ups in:

- **Paste** (no setup): copy an event's JSON from Raid-Helper, then **Sign-ups › Import Raid-Helper** (or `/zug raidhelper paste`), paste and press **Read**, then **Import**. The raid goes on the calendar with everyone's class, role and answer, and Raid-Helper's description becomes its note. Pasting the same event again updates it.
- **The Zugnomics bot** in [`companion`](companion): a Discord bot that runs on an officer's PC. It keeps Raid-Helper events and Zugnomics raid nights in sync both ways (one channel per raid size if you like) and posts the night report as a card with the guild crest. It walks you through setup in Discord when it joins your server. See its README.

**Names**: Raid-Helper lists people by their Discord name. When you press Read, anyone who isn't a character in the guild is listed: type their character once and it's remembered. The list is shared between officers, and the bot uses it too.

## Slash commands

Every command works with `/zug` or `/zugnomics`.

**Everyone**

| Command | Does |
|---|---|
| `/zug` | Open or close Zugnomics |
| `/zug plan [search]` | Open the Loot plan, or search it |
| `/zug sr [item]` | Soft-reserve an item (shift-click it in) |
| `/zug wish [item]` | Add an item to your wishlist |
| `/zug me` | Your stats |
| `/zug signups` · `/zug signups remind` | The next raid's sign-up · login reminder on or off |
| `/zug roster` | Open the Roster |
| `/zug history` | Loot history |
| `/zug popup` | Bring back the loot vote popup |
| `/zug trade` | Items you still need to trade, with time left |
| `/zug version` · `/zug update` | Versions in your group · download links |
| `/zug minimap` | Show or hide the minimap button |
| `/zug setup` | The setup wizard |

**Officers and raid leaders**

| Command | Does |
|---|---|
| `/zug add [item] [item]…` | Start a loot session with these items |
| `/zug end` | End the live session |
| `/zug check` · `/zug gear` | Raid check: consumables · gear and enchants |
| `/zug assign [boss]` | Boss assignments |
| `/zug bench` | Bench and on-time bonus |
| `/zug invite` · `/zug invite bench` | Invite the next raid's sign-ups (and the bench) |
| `/zug kill <boss>` | Save a boss kill the addon missed |
| `/zug report [hours]` · `/zug report discord` | Night report · send it to the Discord bot |
| `/zug discord [loot \| signups]` | Copy standings, tonight's loot or sign-ups for Discord |
| `/zug raidhelper` · `/zug raidhelper paste` | Raid-Helper bot sync status and import · paste an event's JSON |
| `/zug decay` · `/zug decay now` | Weekly decay status · run it now |
| `/zug sync <name>` | Pull loot history from an officer |
| `/zug import` · `/zug backup` | Import a CSV · back up or restore |
| `/zug settings` | Open Settings |
| `/zug officer [add \| remove <Name>]` | List officers · the GM adds or removes one |

**Testing and troubleshooting**

| Command | Does |
|---|---|
| `/zug test` | A practice loot session |
| `/zug testsystem council \| dkp \| epgp \| hybrid \| sr \| off` | Try a loot system on your own client only (nothing is sent to the guild) |
| `/zug whoami` | Your rank, officer status and the guild's loot system |
| `/zug comm` | Check addon messages between players |
| `/zug dump` | Debug output for bug reports |

## Whisper commands (no addon needed)

Whisper the loot master. A `!` in front is optional.

| Whisper | Does |
|---|---|
| `loot` | Lists the items, numbered |
| `need` · `os` · `greed` · `pass` | Answers for the only item up |
| `1 need` · `1 minor` · `1 os` · `1 pass` | Answers for item 1 (anything after becomes a note) |
| `1 bid 50` or `bid 50 on 1` | DKP bid |
| `pass all` | Passes on everything |
| `sr [item]` · `sr` · `sr clear` | Soft-reserve an item · see yours · remove them |
| `help` | The commands for the current session |

Whisper any officer: `dkp` (your points), `signup coming tank` (or late, tentative, bench, absent, with an optional role), `bench` to join the bench, `inv` for an invite.

## Supported raids

Barrow Deeps (10), Hyjal Summit (20) and Onyxia's Lair (40). More as they release.

## Install

Through the CurseForge app, or download the zip from [Releases](https://github.com/MrBoxie88/Zugnomics/releases) and put the `Zugnomics` folder in `World of Warcraft\_forever_\Interface\AddOns`.

Works with FojjiCore when it's installed (BiS lists, loot tables, attendance, recipes), but doesn't need it. Formerly **Coconomics**: it works alongside players still on older versions.

## License

MIT. See [LICENSE](LICENSE). The fonts in Media/Fonts are under the SIL Open Font License.
