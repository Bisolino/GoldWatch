# GoldWatch v2.1.0

Professional gold tracker for World of Warcraft with a clean,
modular architecture and per-language files.

## ✅ Supported Versions

GoldWatch runs on **every WoW version**:

- 🟢 Retail
- 🟢 Forever
- 🟢 MoP Classic
- 🟢 Cata Classic
- 🟢 Titan Reforged Classic
- 🟢 WotLK Classic
- 🟢 Classic Era
- 🟢 TBC Classic

## Features

- **Real-time gold tracking (GPH)** — pure liquid gold, no item inflation
- **Item value projections** — separately shows Auction House and vendor value of looted items (never mixed into the gold total)
- **Personal gold goals** — per character, with visual + sound alert on completion
- **Session history & dungeon rankings** — top-performing zones by average GPH
- **Hyperspawn detection** — three modes: Alert Only, Adjust Values, Pause Temporarily. Sessions flagged as hyperspawn are excluded from zone averages to protect long-term history.
- **Loot log** — persistent record of every looted item with zone, AH price and NPC price
- **Floating HUD** — compact on-screen widget with Start/Stop and Reset controls
- **Faction crest** — Alliance or Horde emblem as a watermark on the main window
- **Customizable skin** — background color and opacity
- **Minimap icon** — LDB/LibDBIcon integration with manual fallback
- **6 languages** — English, Portuguese, Spanish, German, Russian, Chinese
- **Cross-version support** — runs on all versions listed above

## Commands

| Command | Action |
|---------|--------|
| `/gw` | Toggle main window |
| `/gw config` | Open settings |
| `/gw summary` | Session summary in chat |
| `/gw summary all` | Full session history in chat |
| `/gw history` | Session history window |
| `/gw ranking` | Dungeon rankings |
| `/gw goal` | Gold goal window |
| `/gw hud` | Toggle floating HUD |
| `/gw faction` | Change faction crest |
| `/gw loot` | Show loot log in chat |
| `/gw sold` | Reset item projections (mark as sold) |
| `/gw minimap` | Toggle minimap icon |
| `/gw reset` | Reset current session |
| `/gw reset data` | Delete learning data |
| `/gw reset all` | Delete ALL character data (nuclear) |
| `/gw reset global` | Delete global shared data |
| `/gw reset goal` | Reset gold goal |
| `/gw debug` | Toggle debug mode |
| `/gw state` | Show internal state |
| `/gw version` | Show version info |
| `/gw test <ID>` | (Debug) Simulate looting a specific item |

## The GoldWatch philosophy

GoldWatch tracks **pure liquid gold** — every copper that flows in or
out of your character while a session is active:

- ✅ Gold drops
- ✅ Quest rewards
- ✅ Vendor sales
- ✅ Auction House payouts
- ➖ Repairs
- ➖ Vendor purchases

Item drops are **never added to this total**. Instead, they are shown
separately as two projections ("if you sold everything on the AH" and
"if you vendored everything"), so you always know how much of your
profit is real gold vs. potential gold sitting in your bags.

### Hyperspawn protection

When the game spawns mobs at a much higher rate than usual (hyperspawn),
your session may produce far more gold than the zone's historical
average. GoldWatch detects this and:

1. **Shows an alert** so you know it's happening.
2. **Marks the session as atypical.** You still see the real earnings in
   the History window (with a `*` next to the date), but that session
   is **excluded from the zone's average GPH**. This keeps your long-term
   history meaningful — a single hyperspawn won't distort the rankings
   for weeks.

You don't lose the gold in the tracker, and you don't lose your history
baseline. The best of both worlds.

## Architecture

| Folder | Purpose |
|--------|---------|
| `Locales/` | One file per language + registry |
| `Core/` | Database, settings, migrations, init |
| `Modules/` | Business logic (no UI code) |
| `UI/` | Widgets only (no business logic) |
| `Media/` | Faction crest images |
| `Commands.lua` | Slash command dispatch |
| `Core/Init.lua` | Single entry point |

## SavedVariables

- `GoldWatchDB` — global data (shared across all characters)
- `GoldWatchCharDB` — per-character data (sessions, loot log, goals, settings)

## Optional Dependencies

- [LibStub](https://www.curseforge.com/wow/addons/libstub)
- [LibDataBroker-1.1](https://www.curseforge.com/wow/addons/libdatabroker-1-1)
- [LibDBIcon-1.0](https://www.curseforge.com/wow/addons/libdbicon-1-0)
- [TradeSkillMaster](https://www.curseforge.com/wow/addons/tradeskill-master) (for AH prices)
- [Auctionator](https://www.curseforge.com/wow/addons/auctionator) (alternative AH source)

GoldWatch works without any of them — the minimap icon falls back to a
manual button, and item AH projections simply show 0.

## License

MIT — see [`LICENSE`](LICENSE) for details.

## Author

Levindo