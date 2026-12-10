<p align="center">
  <img src="docs/assets/logo.png" alt="Sawgrass" width="420">
</p>

<h3 align="center">A multiplayer platform for GTA VI: run your own server, build your own game modes</h3>

<p align="center">
  <a href="https://github.com/sawgrass-mp/sawgrass/actions/workflows/ci.yml"><img src="https://github.com/sawgrass-mp/sawgrass/actions/workflows/ci.yml/badge.svg?branch=main" alt="CI"></a>
  <img src="https://img.shields.io/badge/rust-2024_edition-14e1f0" alt="Rust 2024 edition">
  <img src="https://img.shields.io/badge/target-4096_players-7cf000" alt="Target: 4096 players">
  <a href="LICENSE"><img src="https://img.shields.io/badge/licence-proprietary-14e1f0" alt="Licence: proprietary"></a>
  <img src="https://img.shields.io/badge/built_by-people_%2B_AI_agents-7cf000" alt="Built by people and AI agents">
</p>

<p align="center">
  <a href="https://discord.gg/gvYN6hWGsa"><img src="https://img.shields.io/badge/Discord-Sawgrass-5865F2?style=for-the-badge&logo=discord&logoColor=white" alt="Discord: Sawgrass"></a>
  <a href="https://t.me/sawgrass_mp"><img src="https://img.shields.io/badge/Telegram-@sawgrass__mp-26A5E4?style=for-the-badge&logo=telegram&logoColor=white" alt="Telegram: @sawgrass_mp"></a>
  <a href="https://x.com/sawgrass_mp"><img src="https://img.shields.io/badge/X-@sawgrass__mp-000000?style=for-the-badge&logo=x&logoColor=white" alt="X: @sawgrass_mp"></a>
</p>

<p align="center">
  <a href="#what-sawgrass-is">What it is</a> ·
  <a href="#roadmap">Roadmap</a> ·
  <a href="#where-the-project-is">Status</a> ·
  <a href="#how-it-fits-together">Architecture</a> ·
  <a href="#writing-resources">Writing resources</a> ·
  <a href="#measured-choices">Measured choices</a> ·
  <a href="#how-it-is-built">How it is built</a> ·
  <a href="#contributing">Contributing</a> ·
  <a href="#community">Community</a>
</p>

---

Sawgrass is a multiplayer platform for Grand Theft Auto VI, written in Rust: an engine on top of the
game's engine. It is not one server and not one game mode. Anyone can take it, write their own game mode and host
their own server, for up to **4096 players in one world**; players will reach every server through one launcher.

## What Sawgrass is

| | Part | What it gives you | State |
|:-:|---|---|---|
| 🖥️ | **Dedicated server** | One world for 4096 players: parallel tick, delta snapshots, server authority, storage that never loses money, movement and cheat checks | Built and load-tested with bots |
| 🎮 | **Client module** | Loaded into the game on PC, connects it to any Sawgrass server and syncs players and cars | In the game with local builds |
| 🧩 | **Luau modding** | Your server's rules as resources: sandboxed Luau scripts over a public API (events, commands, permissions, state, web pages), with their client files sent to players by the server itself | Runtime done, API growing |
| 🚀 | **Launcher** | Signs players in with Telegram, lists public servers and the player's own, installs and updates the signed client module, starts the game connected to the chosen server | Released, in [sawgrass-launcher](https://github.com/sawgrass-mp/sawgrass-launcher) |
| 🌐 | **Hub** | Player accounts through a Telegram sign-in, a list of player-hosted servers with join codes (`SG-XXXX`), signed client downloads, bans and traffic limits per account | Running, kept outside this repository |
| 🏠 | **Player-hosted servers** | One command on a Linux VPS installs a signed server release, registers it with the hub and keeps it up to date; the owner gets a code to share with friends | Built; server passwords wait on [SRV-34](https://github.com/sawgrass-mp/sawgrass/issues/713) |
| 🤖 | **Modding kit, made for AI agents** | A resource template, a local server with bots to try a mod without the game, an API reference and rules an AI coding agent can follow and check its own work against | Planned |
| 🎭 | **Reference roleplay server** | A full roleplay game mode built only on the public API: an example to start from, and the API's first real user | Open to claim |

Roleplay is what the platform is built and tested for first, but it is one game mode among those anyone can write,
not the product itself.

## Where the project is

> [!IMPORTANT]
> **There is no public playable build yet.** The game does not run on PC by itself. Players will run it through
> [VIctory](https://github.com/Marvisak/VIctory) or [XCL](https://github.com/ivall/xcl), which run the Xbox Series
> build natively on Windows. With local VIctory builds, testers already play together on one Sawgrass server: **two
> or more players and bots meet in an empty world**, ride in one car and change seats, see name tags over each
> other's heads, and see each other's weapons, shots, hits and car damage. The server sets police cars' looks and
> sirens, holds car trunks, and turns off the wanted level and story saves while a player is connected. Resources
> show web pages in the game's picture, with their files sent over the game connection.
>
> Separate worlds (routing buckets) each have their own day and night clock, set by the server without washing out
> the picture; bots vanish when a player changes bucket and come back on return. A banned player's game tries three
> times, shows the reason and closes. A developer menu sends server commands from an F8 box. Players' looks, vehicle
> appearance and weapons given by the server are on `main` but not seen in the game yet. Still missing: remote
> players are copies of the local player's character, the server cannot yet put a weapon in a player's hands, and
> there is no chat and no client-side scripting yet.
>
> Around the game, the pieces for players and server owners are in place. The **launcher** has moved to its own
> repository, [sawgrass-launcher](https://github.com/sawgrass-mp/sawgrass-launcher), and signs players in through
> **Telegram**. The **hub** keeps accounts and the list of servers, and hands out signed links to client builds.
> Anyone can **host a server** on their own Linux VPS: the launcher's "Your own server" page gives a setup code and
> the install command, the server registers with the hub, and friends join it by its `SG-XXXX` code. A
> player-hosted server serves its own resources and a mirror of the client, so players download them from the
> owner's machine.

| | Done | Now | Next |
|:-:|---|---|---|
| **Server** | Parallel tick for 4096 players, delta snapshots, movement and rate checks, RocksDB single writer, a connection gate with bans, a whitelist and a queue, routing buckets, Luau resources with commands, permissions, convars, exports, client events, replicated state and web pages; trunks, vehicle looks and appearance, players' looks, weapons and name tags held by the server | Client scripts, storage for resources | Voice relay, the reference roleplay server |
| **Client** | Joins from inside the game, retries and shows why it was refused; players and bots meet; several players in one car with seat swaps; remote weapons, shots, hits and car damage; name tags; police cars; an empty world; no wanted level or story saves; the server's clock per bucket; resource pages in the game's picture; the developer menu's command box | Remote players made with their own model, so looks can show; the server's weapon give in the game | World objects, map blips, notifications, key bindings, server NPCs, interiors, voice |
| **For server owners and modders** | A scripting API reference for resource authors; the launcher with a Telegram sign-in and a server list; player-hosted servers installed with one command and joined by code | Server passwords ([SRV-34](https://github.com/sawgrass-mp/sawgrass/issues/713)) | Modding kit with a local server and a guide for AI coding agents |

## Roadmap

```mermaid
flowchart LR
    A["✅ Foundation<br>and measurements"] --> B["✅ Server<br>without the game"]
    B --> C["✅ Players<br>in the game"]
    C --> D["🛠️ Cars"]
    D --> E["🛠️ Shootouts,<br>voice, looks"]
    C --> P["🛠️ A platform<br>for resources"]
    E --> F["🎯 Reference<br>roleplay server"]
    P --> F
    C --> G["🛠️ Launcher, hub<br>and modding kit"]
    F --> G
    G --> H["⚪ Scale"]

    classDef done fill:#0f3d2e,stroke:#7cf000,color:#e8ffe0
    classDef now fill:#3d330f,stroke:#f0c000,color:#fff6d6
    classDef next fill:#0f2f3d,stroke:#14e1f0,color:#e0fbff
    classDef later fill:#1e1e1e,stroke:#666,color:#bbb
    class A,B,C done
    class D,E,P,G now
    class F next
    class H later
```

<sub>✅ done · 🛠️ in progress · 🎯 next, open to claim · ⚪ later.
Every task below links to its issue; tasks marked `race` can be claimed by several contributors at once, and the
first pull request that lands wins.</sub>

### ✅ Milestone 1: the server, without the game

Built and load-tested with headless bots that speak the real protocol, long before the game ran on PC.

- A world server with a parallel tick, dense entity slots and a dense visibility grid: **3,800 bots** fit on two
  cores at 20 Hz, and 30 Hz is the default.
- Delta snapshots cut to the nearest entities, QUIC through quinn, movement validation, per-connection limits and an
  overload policy tested with bots that misbehave on purpose.
- Peds, vehicles, NPCs and objects as server entities with owners, seats, and hits checked against the snapshot
  history.
- Roleplay state in memory behind one RocksDB writer, wallets in the server, Luau resources with deadlines and memory
  caps.
- Every one of these choices was measured first: [measured choices](#measured-choices).

### ✅ Milestone 2: players in the game

The client module runs inside the game under VIctory, on one of the game's script threads, and talks to the server.
Two or more players and the test bots meet in one world and see each other walk, jump, climb and fight. A developer
menu runs automatic tests against bots and records what testers see.

| | Task | |
|:-:|---|---|
| ✅ | Module loaded through VIctory's mod loader, joins a server from inside the game | [CLIENT-18](https://github.com/sawgrass-mp/sawgrass/issues/256) · [CLIENT-26](https://github.com/sawgrass-mp/sawgrass/issues/282) |
| ✅ | **Remote players** that walk, jump, climb and animate like the game's own | [CLIENT-34](https://github.com/sawgrass-mp/sawgrass/issues/300) · [CLIENT-42](https://github.com/sawgrass-mp/sawgrass/issues/327) · PR [#370](https://github.com/sawgrass-mp/sawgrass/pull/370) |
| ✅ | **Name tags** over players' heads, chosen by the server | [CLIENT-62](https://github.com/sawgrass-mp/sawgrass/issues/433) |
| ✅ | **An empty world**: the game's ambient peds and cars removed while joined | [CLIENT-49](https://github.com/sawgrass-mp/sawgrass/issues/380) |
| ✅ | **No wanted level and no story saves** while connected ([ADR 0013](docs/adr/0013-the-campaign-stays-off-while-connected.md)) | [CLIENT-65](https://github.com/sawgrass-mp/sawgrass/issues/436) |
| ✅ | Automatic tests and human checks in the developer menu, with bots directed by the server | [CLIENT-55](https://github.com/sawgrass-mp/sawgrass/issues/399) · [BOT-13](https://github.com/sawgrass-mp/sawgrass/issues/398) |
| ✅ | **The server's clock and weather** in the game, a day and night clock per bucket without washing out the picture | [CLIENT-38](https://github.com/sawgrass-mp/sawgrass/issues/320) · [CLIENT-80](https://github.com/sawgrass-mp/sawgrass/issues/499) |
| ✅ | **Developer menu**: a server command box on F8, teleports through the server, a reconnect button | [CLIENT-81](https://github.com/sawgrass-mp/sawgrass/issues/500) |
| 🎯 | **Remote players made at their own place with their own model**, not as copies of the local player's character | [CLIENT-82](https://github.com/sawgrass-mp/sawgrass/issues/503) |

### 🛠️ Milestone 3: cars

Several players ride in one car: the driver and passengers get in, change places and get out, and every player
sees the same car, its damage and its siren. What is left is cars across the game's streaming range and the car's
appearance.

| | Task | |
|:-:|---|---|
| ✅ | **Several players in one car**: every seat synced, the driver and passengers changing places | [CLIENT-37](https://github.com/sawgrass-mp/sawgrass/issues/317) · [CLIENT-45](https://github.com/sawgrass-mp/sawgrass/issues/342) |
| ✅ | **Car damage** seen by every player: tyres, doors, windows, lights, fire and wrecks | [CLIENT-46](https://github.com/sawgrass-mp/sawgrass/issues/343) · [BOT-18](https://github.com/sawgrass-mp/sawgrass/issues/439) |
| ✅ | Far remote cars follow on rails | [CLIENT-44](https://github.com/sawgrass-mp/sawgrass/issues/341) |
| ✅ | **Police cars**: a vehicle's look and siren set by the server | [CLIENT-63](https://github.com/sawgrass-mp/sawgrass/issues/434) |
| ✅ | **Trunks** held by the server | [CLIENT-64](https://github.com/sawgrass-mp/sawgrass/issues/435) |
| 🛠️ | **Vehicle appearance, locks and signals**: colours, plates, mods, extras, lights, indicators. On `main`, not yet seen in the game | [CLIENT-78](https://github.com/sawgrass-mp/sawgrass/issues/497) |
| 🎯 | **Cars across the streaming range**: a remote car leaves and comes back with no duplicates | [CLIENT-54](https://github.com/sawgrass-mp/sawgrass/issues/385) · L |

### 🛠️ Milestone 4: shootouts, voice and looks

| | Task | |
|:-:|---|---|
| ✅ | **Remote weapons**: drawn, aimed and fired; shots and hits reach the server | [CLIENT-52](https://github.com/sawgrass-mp/sawgrass/issues/391) · [CLIENT-39](https://github.com/sawgrass-mp/sawgrass/issues/323) · [BOT-21](https://github.com/sawgrass-mp/sawgrass/issues/454) |
| 🛠️ | **Health from the server, death and respawn**: a dead player already lies still for everyone | [CLIENT-40](https://github.com/sawgrass-mp/sawgrass/issues/324) |
| 🛠️ | **Weapons and ammo given by the server**, explosions checked by the server. On `main`; the give in the game waits on reverse engineering of the game's own weapon give | [CLIENT-79](https://github.com/sawgrass-mp/sawgrass/issues/498) |
| 🛠️ | **Players' looks**: model and clothing held by the server. On `main`; shown in the game once remote players have their own model (CLIENT-82) and the asset table names the models and clothes | [CLIENT-77](https://github.com/sawgrass-mp/sawgrass/issues/496) |
| 🎯 | [NET-13](https://github.com/sawgrass-mp/sawgrass/issues/325) **Voice relay** on the server: Opus frames to players nearby | M |
| 🎯 | [CLIENT-41](https://github.com/sawgrass-mp/sawgrass/issues/326) **Voice chat in the game**: push-to-talk and playback by distance | M |

### 🛠️ Milestone 5: a platform for resources

Everything a game mode needs from the platform, through the public scripting API ([writing resources](#writing-resources)).

| | Task | |
|:-:|---|---|
| ✅ | **The server resource API**: events, commands, permissions, convars, exports, client events, replicated state | [SCRIPT-8](https://github.com/sawgrass-mp/sawgrass/issues/412) · [NET-26](https://github.com/sawgrass-mp/sawgrass/issues/463) |
| ✅ | **Web pages in the game's picture** ([ADR 0011](docs/adr/0011-resource-web-ui.md)), their files sent over the game connection ([ADR 0012](docs/adr/0012-resource-files-over-the-game-connection.md)) | [CLIENT-68](https://github.com/sawgrass-mp/sawgrass/issues/451) · [CLIENT-69](https://github.com/sawgrass-mp/sawgrass/issues/464) · [SCRIPT-12](https://github.com/sawgrass-mp/sawgrass/issues/477) · [UI-5](https://github.com/sawgrass-mp/sawgrass/issues/482) |
| ✅ | **Connection gate**: a stable identity, bans, a whitelist, a queue, reconnecting without losing the character. A banned player's game tries three times, shows the reason and closes | [SRV-28](https://github.com/sawgrass-mp/sawgrass/issues/493) |
| ✅ | **Routing buckets**: separate worlds on one server, each with its own clock, weather and lockdown; bots vanish and come back as a player changes bucket | [SRV-29](https://github.com/sawgrass-mp/sawgrass/issues/494) |
| ✅ | **Replicated state** readable by every script, kept for a joining player | [SCRIPT-13](https://github.com/sawgrass-mp/sawgrass/issues/495) |
| 🎯 | **Client scripts**: Luau on the player's machine, with events to and from the server script | [SCRIPT-14](https://github.com/sawgrass-mp/sawgrass/issues/501) |
| 🎯 | **Storage for resources**: persistent keys and values | [SCRIPT-15](https://github.com/sawgrass-mp/sawgrass/issues/502) |
| 🎯 | **World objects** placed by the server | [CLIENT-83](https://github.com/sawgrass-mp/sawgrass/issues/504) |
| 🎯 | **Map blips and world markers** set by resources | [CLIENT-84](https://github.com/sawgrass-mp/sawgrass/issues/505) |
| 🎯 | **Notifications, help text and subtitles** from scripts | [CLIENT-85](https://github.com/sawgrass-mp/sawgrass/issues/506) |
| 🎯 | **Key bindings** for resource commands | [CLIENT-86](https://github.com/sawgrass-mp/sawgrass/issues/507) |
| 🎯 | **NPCs owned by the server**, with simple tasks | [CLIENT-87](https://github.com/sawgrass-mp/sawgrass/issues/508) |
| 🎯 | **Interiors and map areas** loaded per player or bucket | [CLIENT-88](https://github.com/sawgrass-mp/sawgrass/issues/509) |

### 🎯 Milestone 6: the reference roleplay server

Open to claim now. A complete roleplay game mode written only against the public scripting API, the same API any
server owner gets, and tested in the game. It is an example to start a server from and the first real user of the
API: whatever it needs and the API lacks is added to the platform, not built around it. Accounts, admin tools and the
server's own checks serve every game mode, not only roleplay.

| | Task | Size |
|:-:|---|:-:|
| 🎯 | [RP-1](https://github.com/sawgrass-mp/sawgrass/issues/328) **Accounts and characters**: login, create and choose a character, save it | L |
| 🎯 | [RP-2](https://github.com/sawgrass-mp/sawgrass/issues/329) **Text chat** with `/me`, `/do`, `/ooc` and a hearing radius | M |
| 🎯 | [RP-3](https://github.com/sawgrass-mp/sawgrass/issues/330) **Inventory** on the server | M |
| 🎯 | [RP-4](https://github.com/sawgrass-mp/sawgrass/issues/331) **Economy**: shops and transfers between players | M |
| 🎯 | [RP-5](https://github.com/sawgrass-mp/sawgrass/issues/332) **Factions**: police and medics with ranks and permissions | L |
| 🎯 | [RP-6](https://github.com/sawgrass-mp/sawgrass/issues/333) **Admin tools**: kick, ban, teleport, spectate and an action log | M |
| 🎯 | [RP-7](https://github.com/sawgrass-mp/sawgrass/issues/334) **Vehicle ownership**: keys, garage and fuel | L |
| 🎯 | [SRV-26](https://github.com/sawgrass-mp/sawgrass/issues/335) **The server trusts no client**: money, inventory and damage checks with cheating bots | M |
| ⚪ | DB-6 and DB-7: the write-ahead log copied to a second machine, and the PostgreSQL archive | |

### 🛠️ Milestone 7: the launcher, the hub and the modding kit

What turns the server into a platform others build on. The launcher, the hub and player-hosted servers are built;
the modding kit is next.

| | Task | Size |
|:-:|---|:-:|
| ✅ | [LAUNCH-1](https://github.com/sawgrass-mp/sawgrass/issues/347) **Launcher**: one program for players that installs and updates the signed client module, lists servers and starts the game connected to one. It lives in [sawgrass-launcher](https://github.com/sawgrass-mp/sawgrass-launcher) | L |
| ✅ | **Hub and Telegram sign-in**: player accounts, a list of player-hosted servers with `SG-XXXX` join codes, signed client downloads, bans and traffic per account | L |
| ✅ | **Player-hosted servers**: a signed server release installed on a Linux VPS with one command, registered with the hub, updated and rolled back by its owner; players download its resources and a mirror of the client from that VPS | L |
| 🎯 | [SRV-34](https://github.com/sawgrass-mp/sawgrass/issues/713) **Password-protected servers** | M |
| ⚪ | [SCRIPT-6](https://github.com/sawgrass-mp/sawgrass/issues/348) **Modding kit**: a resource template, a development server that reloads a resource on save and plays it with bots, no game needed | L |
| ⚪ | [SCRIPT-7](https://github.com/sawgrass-mp/sawgrass/issues/349) **API reference** generated from the code, as Markdown for people and JSON for tools and AI agents | M |
| ⚪ | [DOC-28](https://github.com/sawgrass-mp/sawgrass/issues/350) **Mods written with AI agents**: a guide with the rules for resources (like [AGENTS.md](AGENTS.md) for this repository) and checks an agent runs on its own work | M |

This repository is already written by AI coding agents under rules and checks; the modding kit gives a server
owner's agent the same for their own game mode.

### ⚪ Later

- **Scale**: real players on public servers, gateways in their own processes, zones only if measurements call for
  them, operations and moderation.

Each step's work, dependencies and risks are in [docs/roadmap.md](docs/roadmap.md).

<details>
<summary><b>Progress by roadmap step, and every task</b> (generated)</summary>

<!-- progress:start (generated by scripts/progress.py; do not edit by hand) -->

<p align="center"><img src="docs/assets/progress.svg" alt="Progress: step 7 of 11, Client module in the game, started, 66 of 82 done" width="100%"></p>

**📍 We are here: step 7 of 11, client module in the game** (roadmap stage 3, client in the game): started, 66 of 82 done. A step is done when its last task is merged, so the marker follows `main`, not the plans; a step that has started in the game holds the marker while earlier steps finish their open tasks alongside it. Difficulty is the maintainers' estimate of risk and unknowns, not of size: the hardest part starts with the client in the game. Each step's work, dependencies and risks are in [docs/roadmap.md](docs/roadmap.md#steps-in-detail).

| | Step | What it covers | Gate | Difficulty | Tasks |
|---|---|---|---|---|---|
| ✅ | [**1. Foundation**](docs/roadmap.md#1-foundation)<br><sub>Stage 0</sub> | Workspace, rules, CI, claim bot, review agent | — | 🟢 **Easy**<br><sub>Known tools, no game and no server code</sub> | done |
| ✅ | [**2. Prototype and measurements**](docs/roadmap.md#2-prototype-and-measurements)<br><sub>Stage 1</sub> | First server, protocol and load-test bots; the storage, transport, serialization, compression, visibility, scripting, voice, tick and allocator comparisons, checked on the real server | — | 🟡 **Medium**<br><sub>A first server and many benchmarks, but each one small and without the game</sub> | 66 of 66 done |
| ✅ | [**3. Make the tick fit**](docs/roadmap.md#3-make-the-tick-fit)<br><sub>Stage 1, plan phase 1</sub> | jemalloc, one hand-off of datagrams per tick, dense entity slots, dense grid with bitset visible sets, per-player work in parallel | 3,000 bots in the 1.5 km square on one machine, no dropped bots, tick p99 under 35 ms (70% of the 20 Hz interval) | 🟠 **Hard**<br><sub>Rebuilds the core of the tick: entity slots, the visibility index and parallel work that must stay deterministic</sub> | 5 of 5 done: ✅ [SRV-6](https://github.com/sawgrass-mp/sawgrass/issues/94) · ✅ [NET-9](https://github.com/sawgrass-mp/sawgrass/issues/95) · ✅ [IM-4](https://github.com/sawgrass-mp/sawgrass/issues/96) · ✅ [IM-5](https://github.com/sawgrass-mp/sawgrass/issues/97) · ✅ [SRV-7](https://github.com/sawgrass-mp/sawgrass/issues/98) |
| ✅ | [**4. Fewer bytes, then 30 Hz**](docs/roadmap.md#4-fewer-bytes-then-30-hz)<br><sub>Stage 1, plan phase 2</sub> | Delta snapshots, visible sets cut to a byte budget, 30 Hz by default | 4,096 bots from a second machine: the roadmap's stage 1 gate | 🟡 **Medium**<br><sub>The formats are chosen and measured; delta snapshots against acknowledgements need care, the rest is plumbing</sub> | 3 of 3 done: ✅ [NET-11](https://github.com/sawgrass-mp/sawgrass/issues/107) · ✅ [IM-6](https://github.com/sawgrass-mp/sawgrass/issues/112) · ✅ [SRV-8](https://github.com/sawgrass-mp/sawgrass/issues/224) |
| ✅ | [**5. Reliability of the realtime core**](docs/roadmap.md#5-reliability-of-the-realtime-core)<br><sub>Stage 1, plan phase 3</sub> | Movement validation, per-connection limits, overload policy, misbehaving bots as a load test | — | 🟡 **Medium**<br><sub>Well-known techniques; the work is covering every abuse case and testing it with hostile bots</sub> | 4 of 4 done: ✅ [SRV-9](https://github.com/sawgrass-mp/sawgrass/issues/117) · ✅ [NET-12](https://github.com/sawgrass-mp/sawgrass/issues/119) · ✅ [SRV-10](https://github.com/sawgrass-mp/sawgrass/issues/121) · ✅ [BOT-4](https://github.com/sawgrass-mp/sawgrass/issues/124) |
| 🛠️ | [**6. Roleplay foundations**](docs/roadmap.md#6-roleplay-foundations)<br><sub>Stage 2, plan phase 4</sub> | One writer with RocksDB, WAL copy to a second machine, PostgreSQL archive, Luau runtime with deadlines and memory caps, wallets in the server, voice relay; no roleplay gameplay yet | — | 🟠 **Hard**<br><sub>Money must never be lost: a durable single writer with a replicated log, plus a sandboxed script runtime</sub> | 3 of 6 done: ✅ [DB-5](https://github.com/sawgrass-mp/sawgrass/issues/126) · ✅ [DB-8](https://github.com/sawgrass-mp/sawgrass/issues/161) · ⚪ DB-6 · ⚪ DB-7 · ✅ [SCRIPT-3](https://github.com/sawgrass-mp/sawgrass/issues/130) · 🟢 [NET-13](https://github.com/sawgrass-mp/sawgrass/issues/325) |
| 📍 | [**7. Client module in the game**](docs/roadmap.md#7-client-module-in-the-game)<br><sub>Stage 3</sub> | VIctory adapter with module loading through an API proposed upstream; game functions found per build; hooks for the frame, peds, vehicles, input, camera and streaming; single-player systems turned off; the real GameApi; XCL's adapter later | Starts when the game runs on PC through VIctory or XCL with a controllable character; done when two clients on one server see each other move | 🔴 **Very hard**<br><sub>The hardest part: an undocumented game on a young runtime, functions found by pattern per runtime and game version, everything can change with a game or runtime update</sub> | started, 66 of 82 done |
| ⏸️ | [**8. Reference roleplay server**](docs/roadmap.md#8-reference-roleplay-server)<br><sub>Stage 3</sub> | A roleplay game mode built only on the public scripting API, as an example for server owners: characters, money, inventory, property, jobs; accounts and admin tools for every game mode | Starts once two clients see each other in one world (step 7's gate) | 🟡 **Medium**<br><sub>Resources over a finished scripting API and ledger; the risk is an API that is hard to change once resources depend on it</sub> | waiting for the game |
| ⏸️ | [**9. Sync in the game**](docs/roadmap.md#9-sync-in-the-game)<br><sub>Stage 3, plan phase 5</sub> | Interpolation and prediction of players, animations and ped tasks, vehicles with owners, weapons and damage decided by the server, world state, NPCs, in-game UI, client scripts, voice; the server side and the code over the fake GameApi can start before the game | Players see each other move, drive and fight in one world | 🔴 **Very hard**<br><sub>Game physics and animation the server does not own; animations and ped tasks are the largest piece of work</sub> | server side ready, waiting for the game |
| ⚪ | [**10. Launcher and modding kit**](docs/roadmap.md#10-launcher-and-modding-kit)<br><sub>Stage 4</sub> | Detects the runtime and checks its build, installs the signed client module, auto-update, server list, downloads server resources, release process; a modding kit with a resource template, a local server with bots, an API reference and a guide for AI coding agents | — | 🟡 **Medium**<br><sub>Known technology (Tauri, signing, updates), but a security boundary on every player's machine</sub> | 0 of 1 done: ⚪ [LAUNCH-1](https://github.com/sawgrass-mp/sawgrass/issues/347) |
| ⚪ | [**11. Scale**](docs/roadmap.md#11-scale)<br><sub>Stage 5</sub> | Real players on public servers, gateways in their own processes if the gateway limits, zones with entity hand-off only if measurements call for them, operations and moderation | — | 🔴 **Very hard**<br><sub>Real players behave unlike bots; zones with hand-off are the most error-prone step of the architecture</sub> | not started |

Tooling and docs run alongside every step: 46 of 55 tasks done.

Outside the plan, not counted in any step until a phase of [docs/implementation-plan.md](docs/implementation-plan.md) lists them: 🟢 [SRV-12](https://github.com/sawgrass-mp/sawgrass/issues/122) · 🛠️ [SRV-26](https://github.com/sawgrass-mp/sawgrass/issues/335) · 🔍 [BOT-12](https://github.com/sawgrass-mp/sawgrass/issues/302) · 🛠️ [SCRIPT-5](https://github.com/sawgrass-mp/sawgrass/issues/157) · ⚪ [SCRIPT-6](https://github.com/sawgrass-mp/sawgrass/issues/348) · 🟢 [SCRIPT-7](https://github.com/sawgrass-mp/sawgrass/issues/349) · ⚪ [SCRIPT-14](https://github.com/sawgrass-mp/sawgrass/issues/501) · ⚪ [SCRIPT-15](https://github.com/sawgrass-mp/sawgrass/issues/502).

<details>
<summary><b>All tasks</b>: 206 done, 5 in review, 4 in progress, 14 ready, 21 planned</summary>

| | Task | Step | Size | Status |
|---|---|---|---|---|
| ✅ | [NET-1](https://github.com/sawgrass-mp/sawgrass/issues/2): Packet format and quantization | 2. Prototype | S | done |
| ✅ | [NET-2](https://github.com/sawgrass-mp/sawgrass/issues/3): Client\-to\-gateway connection over QUIC | 2. Prototype | M | done |
| ✅ | [NET-3](https://github.com/sawgrass-mp/sawgrass/issues/59): Compare network transports for the client connection | 2. Prototype | M | done |
| ✅ | [NET-4](https://github.com/sawgrass-mp/sawgrass/issues/60): Compare packet serialization formats on game messages | 2. Prototype | M | done |
| ✅ | [NET-5](https://github.com/sawgrass-mp/sawgrass/issues/63): Compare packet compression on game messages | 2. Prototype | M | done |
| ✅ | [NET-6](https://github.com/sawgrass-mp/sawgrass/issues/71): Game payloads for client state, snapshots and events | 2. Prototype | M | done |
| ✅ | [NET-7](https://github.com/sawgrass-mp/sawgrass/issues/68): Compare proximity voice chat options for 4096 players | 2. Prototype | M | done |
| ✅ | [NET-8](https://github.com/sawgrass-mp/sawgrass/issues/89): Record snapshots from the bots and check serialization and compression on them | 2. Prototype | M | done |
| ✅ | [NET-14](https://github.com/sawgrass-mp/sawgrass/issues/108): Server and bots speak delta snapshots | 2. Prototype | M | done |
| ✅ | [NET-18](https://github.com/sawgrass-mp/sawgrass/issues/176): Tell a client where the server holds an entity after a refused state | 2. Prototype | M | done |
| ✅ | [NET-19](https://github.com/sawgrass-mp/sawgrass/issues/203): New events without touching every reader | 2. Prototype | M | done |
| ✅ | [NET-20](https://github.com/sawgrass-mp/sawgrass/issues/205): Shot reports on the wire, with their own rate limit | 2. Prototype | M | done |
| ✅ | [NET-22](https://github.com/sawgrass-mp/sawgrass/issues/243): Check hits at the client's render time, between two snapshot ticks | 2. Prototype | M | done |
| ✅ | [NET-24](https://github.com/sawgrass-mp/sawgrass/issues/397): Test scenarios on the wire\: a player asks, a director on the server's machine answers | 2. Prototype | M | done |
| ✅ | [NET-25](https://github.com/sawgrass-mp/sawgrass/issues/405): Tester feedback on the wire, kept as files by the server | 2. Prototype | M | done |
| ✅ | [NET-26](https://github.com/sawgrass-mp/sawgrass/issues/463): Script events on the wire \(ServerEvent\:\:Script, ClientEvent\:\:Script\) | 2. Prototype | M | done |
| ✅ | [NET-27](https://github.com/sawgrass-mp/sawgrass/issues/472): Resources' client files on the wire \(ADR 0012 task 2\) | 2. Prototype | M | done |
| ✅ | [SRV-1](https://github.com/sawgrass-mp/sawgrass/issues/5): Tick loop with metrics | 2. Prototype | M | done |
| ✅ | [SRV-2](https://github.com/sawgrass-mp/sawgrass/issues/20): follow\-ups\: bounded metrics window, robust rate tests, measured between\-hook time | 2. Prototype | M | done |
| ✅ | [SRV-3](https://github.com/sawgrass-mp/sawgrass/issues/72): Players join the world through an in\-process gateway | 2. Prototype | M | done |
| ✅ | [SRV-4](https://github.com/sawgrass-mp/sawgrass/issues/69): Compare tick models for 4096 players | 2. Prototype | M | done |
| ✅ | [SRV-5](https://github.com/sawgrass-mp/sawgrass/issues/70): Compare memory allocators and async runtimes on the gateway, tick and storage paths | 2. Prototype | M | done |
| ✅ | [SRV-11](https://github.com/sawgrass-mp/sawgrass/issues/115): Gateway and tick threads share the cores without overlap | 2. Prototype | M | done |
| ✅ | [SRV-20](https://github.com/sawgrass-mp/sawgrass/issues/191): Map bounds and movement limits as server settings, with a report\-only mode | 2. Prototype | M | done |
| ✅ | [SRV-21](https://github.com/sawgrass-mp/sawgrass/issues/193): One keep\-radius metric for owned states, and the damage cap doc | 2. Prototype | M | done |
| ✅ | [SRV-22](https://github.com/sawgrass-mp/sawgrass/issues/195): Record what each client sends, and replay it through the bots | 2. Prototype | M | done |
| ✅ | [SRV-23](https://github.com/sawgrass-mp/sawgrass/issues/217): Who is connected, where, and what was refused | 2. Prototype | M | done |
| ✅ | [SRV-24](https://github.com/sawgrass-mp/sawgrass/issues/208): Report\-only also for owned and spawned states | 2. Prototype | M | done |
| ✅ | [SRV-25](https://github.com/sawgrass-mp/sawgrass/issues/242): Stamp the environment with the tick its whole minute began | 2. Prototype | M | done |
| ✅ | [SRV-27](https://github.com/sawgrass-mp/sawgrass/issues/371): Land the SRV\-26 \/ CLIENT\-42\/45\/46\/49 chain on the CLIENT\-34 line | 2. Prototype | M | done |
| ✅ | [SRV-28](https://github.com/sawgrass-mp/sawgrass/issues/493): Connection gate\: stable player identity, bans, whitelist, queue and reconnecting without losing the character | 2. Prototype | M | done |
| ✅ | [SRV-29](https://github.com/sawgrass-mp/sawgrass/issues/494): Routing buckets\: separate worlds on one server, each with its own clock, weather, population and lockdown | 2. Prototype | M | done |
| ✅ | [IM-1](https://github.com/sawgrass-mp/sawgrass/issues/4): Spatial grid and visible sets | 2. Prototype | M | done |
| ✅ | [IM-2](https://github.com/sawgrass-mp/sawgrass/issues/77): Compare spatial indexes for visible sets in crowds | 2. Prototype | M | done |
| ✅ | [IM-3](https://github.com/sawgrass-mp/sawgrass/issues/88): Check the visibility index choice with the load\-test bots' movement | 2. Prototype | M | done |
| ✅ | [IM-7](https://github.com/sawgrass-mp/sawgrass/issues/183): Players and moving entities first in the 128\-nearest cut | 2. Prototype | M | done |
| ✅ | [BOT-1](https://github.com/sawgrass-mp/sawgrass/issues/6): Headless bot client | 2. Prototype | M | done |
| ✅ | [BOT-2](https://github.com/sawgrass-mp/sawgrass/issues/7): Load report for N bots | 2. Prototype | S | done |
| ✅ | [BOT-3](https://github.com/sawgrass-mp/sawgrass/issues/87): Measure the real server under the load\-test bots and check the transport and allocator choices | 2. Prototype | M | done |
| ✅ | [BOT-6](https://github.com/sawgrass-mp/sawgrass/issues/140): Honest mass entry and a lighter bot generator | 2. Prototype | M | done |
| ✅ | [BOT-7](https://github.com/sawgrass-mp/sawgrass/issues/178): Bots that pay each other through the ledger | 2. Prototype | M | done |
| ✅ | [BOT-8](https://github.com/sawgrass-mp/sawgrass/issues/196): Play a recorded session through the bots | 2. Prototype | M | done |
| ✅ | [BOT-10](https://github.com/sawgrass-mp/sawgrass/issues/244): Shooters that aim where a client draws the targets | 2. Prototype | M | done |
| ✅ | [BOT-11](https://github.com/sawgrass-mp/sawgrass/issues/260): Fix the four BOT\-5 bot problems from \#231 | 2. Prototype | M | done |
| ✅ | [BOT-13](https://github.com/sawgrass-mp/sawgrass/issues/398): A scenario director in the bots, and the first scenario\: a player on foot | 2. Prototype | M | done |
| ✅ | [BOT-14](https://github.com/sawgrass-mp/sawgrass/issues/420): Scenario 2, the weapon in a remote player's hand | 2. Prototype | M | done |
| ✅ | [BOT-15](https://github.com/sawgrass-mp/sawgrass/issues/427): Scenario 3, a remote player in the seats of a car | 2. Prototype | M | done |
| ✅ | [BOT-16](https://github.com/sawgrass-mp/sawgrass/issues/429): Scenario 4, a remote player's car driven in a straight line | 2. Prototype | M | done |
| ✅ | [BOT-17](https://github.com/sawgrass-mp/sawgrass/issues/437): Scenario 5, a remote player's car damaged part by part | 2. Prototype | M | done |
| ✅ | [BOT-18](https://github.com/sawgrass-mp/sawgrass/issues/439): Scenario 6, a remote player's car ruined\: health, rim, door off, fire, explosion | 2. Prototype | M | done |
| ✅ | [BOT-19](https://github.com/sawgrass-mp/sawgrass/issues/445): Scenario 7, a remote player's jump on the spot and out of a run | 2. Prototype | M | done |
| ✅ | [BOT-20](https://github.com/sawgrass-mp/sawgrass/issues/452): A second bot in a scenario's run, and the taken\-seat scenario | 2. Prototype | M | done |
| ✅ | [BOT-21](https://github.com/sawgrass-mp/sawgrass/issues/454): Hits and death between a run's two bots | 2. Prototype | M | done |
| ✅ | [DB-1](https://github.com/sawgrass-mp/sawgrass/issues/8): Character and wallet schema | 2. Prototype | S | done |
| ✅ | [DB-2](https://github.com/sawgrass-mp/sawgrass/issues/38): Compare SpacetimeDB with PostgreSQL for roleplay state | 2. Prototype | M | done |
| ✅ | [DB-3](https://github.com/sawgrass-mp/sawgrass/issues/45): ADR for roleplay state in server memory with its own write\-ahead log | 2. Prototype | S | done |
| ✅ | [DB-4](https://github.com/sawgrass-mp/sawgrass/issues/47): Add SQLite, redb, RocksDB, LMDB and TigerBeetle to the storage comparison | 2. Prototype | M | done |
| ✅ | [DB-9](https://github.com/sawgrass-mp/sawgrass/issues/220): Answer a retried payment key even after the payee has left | 2. Prototype | M | done |
| ✅ | [DB-10](https://github.com/sawgrass-mp/sawgrass/issues/221): Say that ledger wallets last one connection, and fund them after the slot | 2. Prototype | M | done |
| ✅ | [SCRIPT-1](https://github.com/sawgrass-mp/sawgrass/issues/67): Compare scripting engines for roleplay logic | 2. Prototype | M | done |
| ✅ | [SCRIPT-2](https://github.com/sawgrass-mp/sawgrass/issues/82): Adopt Luau with native code for game\-mode scripts | 2. Prototype | M | done |
| ✅ | [SCRIPT-4](https://github.com/sawgrass-mp/sawgrass/issues/145): Run resources in the server's tick with a script budget | 2. Prototype | M | done |
| ✅ | [SCRIPT-8](https://github.com/sawgrass-mp/sawgrass/issues/412): The server resource API and its runtime \(ADR 0008, ADR 0010\), as one pull request | 2. Prototype | M | done |
| ✅ | [SCRIPT-11](https://github.com/sawgrass-mp/sawgrass/issues/470): Resources' client files hashed and kept at start \(ADR 0012 task 1\) | 2. Prototype | M | done |
| ✅ | [SCRIPT-12](https://github.com/sawgrass-mp/sawgrass/issues/477): A resource's ui\_page, from its manifest to the client \(protocol 23\) | 2. Prototype | M | done |
| ✅ | [SCRIPT-13](https://github.com/sawgrass-mp/sawgrass/issues/495): Replicated state on entities, players and the server, readable by every script | 2. Prototype | M | done |
| ✅ | [SRV-6](https://github.com/sawgrass-mp/sawgrass/issues/94): jemalloc as the global allocator of the server and the bots | 3. Tick fits | M | done |
| ✅ | [NET-9](https://github.com/sawgrass-mp/sawgrass/issues/95): Hand snapshot datagrams to the gateway once per tick from reused buffers | 3. Tick fits | M | done |
| ✅ | [IM-4](https://github.com/sawgrass-mp/sawgrass/issues/96): Dense entity slots with generations and slot\-indexed network state | 3. Tick fits | M | done |
| ✅ | [IM-5](https://github.com/sawgrass-mp/sawgrass/issues/97): Dense grid and bitset visible sets in the server | 3. Tick fits | M | done |
| ✅ | [SRV-7](https://github.com/sawgrass-mp/sawgrass/issues/98): Visible sets and snapshots per player in parallel on rayon | 3. Tick fits | M | done |
| ✅ | [NET-11](https://github.com/sawgrass-mp/sawgrass/issues/107): Delta\-encoded snapshots and fragments in the protocol | 4. 30 Hz | M | done |
| ✅ | [IM-6](https://github.com/sawgrass-mp/sawgrass/issues/112): Cut each snapshot to the nearest visible entities | 4. 30 Hz | M | done |
| ✅ | [SRV-8](https://github.com/sawgrass-mp/sawgrass/issues/224): 30 Hz by default | 4. 30 Hz | M | done |
| ✅ | [SRV-9](https://github.com/sawgrass-mp/sawgrass/issues/117): Validate movement\: map bounds, speed and teleports | 5. Reliability | M | done |
| ✅ | [NET-12](https://github.com/sawgrass-mp/sawgrass/issues/119): Rate limits and caps per connection | 5. Reliability | M | done |
| ✅ | [SRV-10](https://github.com/sawgrass-mp/sawgrass/issues/121): Report overruns by phase and stop cleanly on a panicking system | 5. Reliability | M | done |
| ✅ | [BOT-4](https://github.com/sawgrass-mp/sawgrass/issues/124): Bots that misbehave, as a load\-test scenario | 5. Reliability | M | done |
| ✅ | [DB-5](https://github.com/sawgrass-mp/sawgrass/issues/126): The single writer and its RocksDB store with group commit | 6. Infra | M | done |
| ✅ | [DB-8](https://github.com/sawgrass-mp/sawgrass/issues/161): Players' wallets in the server through the single writer | 6. Infra | M | done |
| ⚪ | DB-6: WAL copy to a second machine before acknowledgement, and the restore procedure (ADR 0003) | 6. Infra | M | planned |
| ⚪ | DB-7: PostgreSQL archive fed from the operation records; `sawgrass-db`'s ledger becomes the archive's schema | 6. Infra | M | planned |
| ✅ | [SCRIPT-3](https://github.com/sawgrass-mp/sawgrass/issues/130): Luau runtime in the server\: resources, events, deadlines and memory caps | 6. Infra | M | done |
| 🟢 | [NET-13](https://github.com/sawgrass-mp/sawgrass/issues/325): Voice relay on the server\: Opus frames to players nearby | 6. Infra | M | ready |
| ✅ | [CLIENT-1](https://github.com/sawgrass-mp/sawgrass/issues/134): Client module crate, runtime boundary and per\-build function tables | 7. In game | M | done |
| ✅ | [CLIENT-2](https://github.com/sawgrass-mp/sawgrass/issues/137): GameApi, hooks, asset table and the network core attachment point | 7. In game | M | done |
| ✅ | [CLIENT-3](https://github.com/sawgrass-mp/sawgrass/issues/131): Client network core\: snapshot interpolation and local player correction | 7. In game | M | done |
| ✅ | [CLIENT-4](https://github.com/sawgrass-mp/sawgrass/issues/146): Hook event queue outside the module, the protocol's AssetId, and review follow\-ups from CLIENT\-2 | 7. In game | M | done |
| ✅ | [CLIENT-5](https://github.com/sawgrass-mp/sawgrass/issues/163): Generations on game handles, so late hook events cannot reach a reused handle | 7. In game | M | done |
| ✅ | [CLIENT-6](https://github.com/sawgrass-mp/sawgrass/issues/165): Entity kinds, models and blocks in the network core | 7. In game | M | done |
| ✅ | [CLIENT-7](https://github.com/sawgrass-mp/sawgrass/issues/166): The network core inside the client module | 7. In game | M | done |
| ✅ | [CLIENT-8](https://github.com/sawgrass-mp/sawgrass/issues/172): Measure corners and teleports in the network core's simulation | 7. In game | M | done |
| ✅ | [CLIENT-9](https://github.com/sawgrass-mp/sawgrass/issues/174): Generations for entities older than the module | 7. In game | M | done |
| ✅ | [CLIENT-10](https://github.com/sawgrass-mp/sawgrass/issues/181): Measure corners that fall between snapshots | 7. In game | M | done |
| ✅ | [CLIENT-11](https://github.com/sawgrass-mp/sawgrass/issues/185): Connect the client module to a server, and two clients that see each other | 7. In game | M | done |
| ✅ | [CLIENT-12](https://github.com/sawgrass-mp/sawgrass/issues/189): Send owned entities' states from the network core | 7. In game | M | done |
| ✅ | [CLIENT-13](https://github.com/sawgrass-mp/sawgrass/issues/207): Send owned entity states from the client module | 7. In game | M | done |
| ✅ | [CLIENT-14](https://github.com/sawgrass-mp/sawgrass/issues/235): Apply the server's clock, weather and doors in the client module | 7. In game | M | done |
| ✅ | [CLIENT-15](https://github.com/sawgrass-mp/sawgrass/issues/239): Report the local player's shots and weapon from the client module | 7. In game | M | done |
| ✅ | [CLIENT-16](https://github.com/sawgrass-mp/sawgrass/issues/258): Seat the local player on the server's answer | 7. In game | M | done |
| ✅ | [CLIENT-17](https://github.com/sawgrass-mp/sawgrass/issues/254): Start the client module with the four functions the first milestone needs | 7. In game | M | done |
| ✅ | [CLIENT-18](https://github.com/sawgrass-mp/sawgrass/issues/256): Load the client module through VIctory's mod loader | 7. In game | M | done |
| ✅ | [CLIENT-19](https://github.com/sawgrass-mp/sawgrass/issues/262): Keep one seat request in flight | 7. In game | M | done |
| ✅ | [CLIENT-20](https://github.com/sawgrass-mp/sawgrass/issues/265): Call script natives through VIctory's title\_tls | 7. In game | M | done |
| ✅ | [CLIENT-21](https://github.com/sawgrass-mp/sawgrass/issues/267): Run the module's frame on a script thread | 7. In game | M | done |
| ✅ | [CLIENT-22](https://github.com/sawgrass-mp/sawgrass/issues/269): Start without ped\_spawn and entity\_set\_pose while they are being found | 7. In game | M | done |
| ✅ | [CLIENT-23](https://github.com/sawgrass-mp/sawgrass/issues/272): Send no unapplied corrections and count missing functions apart | 7. In game | M | done |
| ✅ | [CLIENT-24](https://github.com/sawgrass-mp/sawgrass/issues/278): Module README after the first native run in the game | 7. In game | M | done |
| ✅ | [CLIENT-25](https://github.com/sawgrass-mp/sawgrass/issues/280): GameApi over script natives for VIctory | 7. In game | M | done |
| ✅ | [CLIENT-26](https://github.com/sawgrass-mp/sawgrass/issues/282): Connect the module to a server from inside the game | 7. In game | M | done |
| ✅ | [CLIENT-27](https://github.com/sawgrass-mp/sawgrass/issues/284): Keep the frame going when the game refuses a single\-player switch | 7. In game | M | done |
| ✅ | [CLIENT-28](https://github.com/sawgrass-mp/sawgrass/issues/286): Keep an entity handle's full second slot under VIctory | 7. In game | M | done |
| 🟢 | [CLIENT-29](https://github.com/sawgrass-mp/sawgrass/issues/290): Make spawned entities visible, and count the ones that stay hidden | 7. In game | S | ready |
| 🔍 | [CLIENT-33](https://github.com/sawgrass-mp/sawgrass/issues/298): Record the in\-game join with a server in the module README | 7. In game | M | in review |
| ⚪ | [CLIENT-36](https://github.com/sawgrass-mp/sawgrass/issues/313): Remote cars that look smooth\: a frame\-rate independent follow, route recording and a bot that drives a route | 7. In game | M | planned |
| ✅ | [CLIENT-37](https://github.com/sawgrass-mp/sawgrass/issues/317): Two players ride in one car\: a passenger seat beside another player, and bots to check it | 7. In game | M | done |
| ✅ | [CLIENT-38](https://github.com/sawgrass-mp/sawgrass/issues/320): Always day\: a stopped noon clock on the server, set in the game by the VIctory adapter | 7. In game | M | done |
| ✅ | [CLIENT-39](https://github.com/sawgrass-mp/sawgrass/issues/323): Shootouts, part 1\: shots and hits from the game reach the server | 7. In game | L | done |
| 🛠️ | [CLIENT-40](https://github.com/sawgrass-mp/sawgrass/issues/324): Shootouts, part 2\: health from the server, death and respawn | 7. In game | M | in progress |
| 🟢 | [CLIENT-41](https://github.com/sawgrass-mp/sawgrass/issues/326): Voice chat in the game\: push\-to\-talk and playback by distance | 7. In game | M | ready |
| ✅ | [CLIENT-42](https://github.com/sawgrass-mp/sawgrass/issues/327): Animations and clothing of remote players | 7. In game | M | done |
| ⚪ | [CLIENT-43](https://github.com/sawgrass-mp/sawgrass/issues/338): A developer menu in the game\: the server and session at a glance, with buttons for test actions | 7. In game | M | planned |
| ✅ | [CLIENT-44](https://github.com/sawgrass-mp/sawgrass/issues/341): Remote cars stay in sync far from the player and across the game's streaming range | 7. In game | L | done |
| ✅ | [CLIENT-45](https://github.com/sawgrass-mp/sawgrass/issues/342): Several players in one car\: every seat synced, and the driver and passengers changing places | 7. In game | L | done |
| ✅ | [CLIENT-46](https://github.com/sawgrass-mp/sawgrass/issues/343): Car state in the game\: burst tyres, doors, lights, engine and damage | 7. In game | L | done |
| ✅ | [CLIENT-47](https://github.com/sawgrass-mp/sawgrass/issues/352): Tables sealed into the client module, so packages ship no table files | 7. In game | M | done |
| ✅ | [CLIENT-49](https://github.com/sawgrass-mp/sawgrass/issues/380): Empty world in the game\: remove the ambient peds and vehicles the title protects | 7. In game | M | done |
| ✅ | [CLIENT-50](https://github.com/sawgrass-mp/sawgrass/issues/369): Land the CLIENT\-34 and CLIENT\-36 client line in main | 7. In game | M | done |
| ✅ | [CLIENT-51](https://github.com/sawgrass-mp/sawgrass/issues/373): The start place is carried out without a server session too | 7. In game | M | done |
| ✅ | [CLIENT-52](https://github.com/sawgrass-mp/sawgrass/issues/391): Weapons of remote players\: drawn, aimed and fired in the game | 7. In game | M | done |
| ✅ | [CLIENT-53](https://github.com/sawgrass-mp/sawgrass/issues/392): Spawn a car by its typed name from the developer menu | 7. In game | S | done |
| ⚪ | [CLIENT-54](https://github.com/sawgrass-mp/sawgrass/issues/385): Remote cars leave and return across the game's streaming range without duplicates | 7. In game | L | planned |
| ✅ | [CLIENT-55](https://github.com/sawgrass-mp/sawgrass/issues/399): Automatic tests in the developer menu\: run a scenario, compare the game with the server, show a verdict | 7. In game | M | done |
| ✅ | [CLIENT-56](https://github.com/sawgrass-mp/sawgrass/issues/406): Human\-check scenes in the developer menu, with a typed problem report | 7. In game | M | done |
| ✅ | [CLIENT-57](https://github.com/sawgrass-mp/sawgrass/issues/409): Two client module tests race on the shared watch counters | 7. In game | M | done |
| ✅ | [CLIENT-58](https://github.com/sawgrass-mp/sawgrass/issues/411): Developer menu with the mouse\: Alt frees the cursor, the game gets no input meanwhile | 7. In game | M | done |
| ✅ | [CLIENT-59](https://github.com/sawgrass-mp/sawgrass/issues/414): An automatic test fails every step on the heading when the table has no entity\_heading | 7. In game | M | done |
| ✅ | [CLIENT-60](https://github.com/sawgrass-mp/sawgrass/issues/416): The tests and human checks on a page of their own, on F7 | 7. In game | M | done |
| ✅ | [CLIENT-61](https://github.com/sawgrass-mp/sawgrass/issues/424): An automatic test checks that its bot is gone when the run ends | 7. In game | M | done |
| ✅ | [CLIENT-62](https://github.com/sawgrass-mp/sawgrass/issues/433): Name tags over players' heads, chosen by the server | 7. In game | M | done |
| ✅ | [CLIENT-63](https://github.com/sawgrass-mp/sawgrass/issues/434): Police cars\: a vehicle's look and siren, set by the server | 7. In game | M | done |
| ✅ | [CLIENT-64](https://github.com/sawgrass-mp/sawgrass/issues/435): Vehicle trunks held by the server | 7. In game | M | done |
| ✅ | [CLIENT-65](https://github.com/sawgrass-mp/sawgrass/issues/436): While connected, no wanted level and no story saves | 7. In game | M | done |
| ✅ | [CLIENT-66](https://github.com/sawgrass-mp/sawgrass/issues/443): The automatic tests ask the game itself whether a bot is gone | 7. In game | M | done |
| ✅ | [CLIENT-67](https://github.com/sawgrass-mp/sawgrass/issues/449): The UI plane under VIctory, with a test pattern \(ADR 0011 task UI\-1\) | 7. In game | M | done |
| ✅ | [CLIENT-68](https://github.com/sawgrass-mp/sawgrass/issues/451): The CEF web host drawing into the UI plane \(ADR 0011 task UI\-2\) | 7. In game | M | done |
| ✅ | [CLIENT-69](https://github.com/sawgrass-mp/sawgrass/issues/464): The page's sawgrass bridge over script events \(ADR 0011 section 4\) | 7. In game | M | done |
| ✅ | [CLIENT-70](https://github.com/sawgrass-mp/sawgrass/issues/466): Input and focus for pages, with a release key \(ADR 0011 task UI\-3\) | 7. In game | M | done |
| ✅ | [CLIENT-71](https://github.com/sawgrass-mp/sawgrass/issues/475): The client's cache and downloader for resources' files \(ADR 0012 task 3\) | 7. In game | M | done |
| ✅ | [CLIENT-72](https://github.com/sawgrass-mp/sawgrass/issues/479): The web host serves pages from the client's cache \(ADR 0012 task 4\) | 7. In game | M | done |
| ✅ | [CLIENT-73](https://github.com/sawgrass-mp/sawgrass/issues/481): One button that runs every auto test in turn | 7. In game | M | done |
| ✅ | [CLIENT-74](https://github.com/sawgrass-mp/sawgrass/issues/485): A page gets only its own resource's events as message events | 7. In game | M | done |
| ⚪ | [CLIENT-75](https://github.com/sawgrass-mp/sawgrass/issues/489): A census of the script programs the title starts \(ADR 0013 task 1\) | 7. In game | M | planned |
| ⚪ | [CLIENT-76](https://github.com/sawgrass-mp/sawgrass/issues/491): A real cursor for pages and the developer menu under VIctory | 7. In game | M | planned |
| ✅ | [CLIENT-77](https://github.com/sawgrass-mp/sawgrass/issues/496): Players' looks\: model and clothing held by the server and shown for everyone | 7. In game | M | done |
| ✅ | [CLIENT-78](https://github.com/sawgrass-mp/sawgrass/issues/497): Vehicle appearance, locks and signals held by the server and shown in the game | 7. In game | M | done |
| ✅ | [CLIENT-79](https://github.com/sawgrass-mp/sawgrass/issues/498): Weapons and ammo given by the server; explosions checked by the server | 7. In game | M | done |
| ✅ | [CLIENT-80](https://github.com/sawgrass-mp/sawgrass/issues/499): The server's clock and weather set in the game under VIctory, without washing out the picture | 7. In game | M | done |
| ✅ | [CLIENT-81](https://github.com/sawgrass-mp/sawgrass/issues/500): Developer menu\: a server command box on F8, teleports through the server and a reconnect button | 7. In game | M | done |
| ⚪ | [CLIENT-82](https://github.com/sawgrass-mp/sawgrass/issues/503): Remote players and bots made at their own place with their own model, not as copies of the local character | 7. In game | M | planned |
| ⚪ | [CLIENT-83](https://github.com/sawgrass-mp/sawgrass/issues/504): World objects placed by the server | 7. In game | M | planned |
| ⚪ | [CLIENT-84](https://github.com/sawgrass-mp/sawgrass/issues/505): Map blips and world markers set by resources | 7. In game | M | planned |
| ⚪ | [CLIENT-85](https://github.com/sawgrass-mp/sawgrass/issues/506): The title's own notifications, help text and subtitles from scripts | 7. In game | M | planned |
| ⚪ | [CLIENT-86](https://github.com/sawgrass-mp/sawgrass/issues/507): Key bindings for resource commands | 7. In game | M | planned |
| ⚪ | [CLIENT-87](https://github.com/sawgrass-mp/sawgrass/issues/508): Server\-owned NPCs with simple tasks | 7. In game | M | planned |
| ⚪ | [CLIENT-88](https://github.com/sawgrass-mp/sawgrass/issues/509): Interiors and map areas loaded per player or bucket | 7. In game | M | planned |
| 🟢 | [RP-1](https://github.com/sawgrass-mp/sawgrass/issues/328): Accounts and characters\: login, create and choose a character, save it | 8. Roleplay | L | ready |
| 🟢 | [RP-2](https://github.com/sawgrass-mp/sawgrass/issues/329): Text chat with \/me, \/do, \/ooc and a hearing radius | 8. Roleplay | M | ready |
| 🟢 | [RP-3](https://github.com/sawgrass-mp/sawgrass/issues/330): Inventory on the server | 8. Roleplay | M | ready |
| 🟢 | [RP-4](https://github.com/sawgrass-mp/sawgrass/issues/331): Economy\: shops and transfers between players | 8. Roleplay | M | ready |
| 🟢 | [RP-5](https://github.com/sawgrass-mp/sawgrass/issues/332): Factions\: police and medics with ranks and permissions | 8. Roleplay | L | ready |
| 🟢 | [RP-6](https://github.com/sawgrass-mp/sawgrass/issues/333): Admin tools\: kick, ban, teleport, spectate and an action log | 8. Roleplay | M | ready |
| 🟢 | [RP-7](https://github.com/sawgrass-mp/sawgrass/issues/334): Vehicle ownership\: keys, garage and fuel | 8. Roleplay | L | ready |
| ✅ | [NET-15](https://github.com/sawgrass-mp/sawgrass/issues/136): Entity kinds, model ids and the blocks list in delta snapshots | 9. Sync | M | done |
| ✅ | [NET-16](https://github.com/sawgrass-mp/sawgrass/issues/148): The ped block in the protocol | 9. Sync | M | done |
| ✅ | [SRV-18](https://github.com/sawgrass-mp/sawgrass/issues/152): Send entity infos and relay the players' ped blocks | 9. Sync | M | done |
| ✅ | [NET-17](https://github.com/sawgrass-mp/sawgrass/issues/155): The vehicle block and owned\-entity states in the protocol | 9. Sync | M | done |
| ✅ | [SRV-13](https://github.com/sawgrass-mp/sawgrass/issues/158): Vehicles, NPCs and objects as server entities | 9. Sync | M | done |
| ✅ | [SRV-14](https://github.com/sawgrass-mp/sawgrass/issues/168): Owners for vehicles and NPCs, with epochs and the ownership event | 9. Sync | M | done |
| ✅ | [SRV-19](https://github.com/sawgrass-mp/sawgrass/issues/169): Take owned states only from their owner, checked, with the damage rule | 9. Sync | M | done |
| ✅ | [SRV-15](https://github.com/sawgrass-mp/sawgrass/issues/200): Seats, entered and left on request and decided by the server | 9. Sync | M | done |
| ✅ | [NET-21](https://github.com/sawgrass-mp/sawgrass/issues/238): Answer every seat request with granted or the reason it was refused | 9. Sync | M | done |
| ✅ | [SRV-16](https://github.com/sawgrass-mp/sawgrass/issues/213): Hit reports checked against the snapshot history, with damage and death on the server | 9. Sync | M | done |
| ✅ | [SRV-17](https://github.com/sawgrass-mp/sawgrass/issues/215): Clock, weather and doors sent on joining and on change | 9. Sync | M | done |
| ✅ | [BOT-5](https://github.com/sawgrass-mp/sawgrass/issues/219): Bots that drive, change seats and shoot | 9. Sync | M | done |
| ✅ | [BOT-9](https://github.com/sawgrass-mp/sawgrass/issues/232): Bots shoot only intact vehicles, keep driving speed and check their seat | 9. Sync | M | done |
| ⚪ | [LAUNCH-1](https://github.com/sawgrass-mp/sawgrass/issues/347): Launcher\: server list, signed client module and joining a server | 10. Launcher | M | planned |
| 🟢 | [SRV-12](https://github.com/sawgrass-mp/sawgrass/issues/122): Show movement refusals per player for admins | Outside the plan | M | ready |
| 🛠️ | [SRV-26](https://github.com/sawgrass-mp/sawgrass/issues/335): The server trusts no client\: money, inventory and damage checks with cheating bots | Outside the plan | M | in progress |
| 🔍 | [BOT-12](https://github.com/sawgrass-mp/sawgrass/issues/302): Let the bots walk around a chosen centre and height | Outside the plan | M | in review |
| 🛠️ | [SCRIPT-5](https://github.com/sawgrass-mp/sawgrass/issues/157): Turn off a resource that keeps overrunning | Outside the plan | M | in progress |
| ⚪ | [SCRIPT-6](https://github.com/sawgrass-mp/sawgrass/issues/348): Modding kit\: a resource template and a development server that reloads resources and plays them with bots | Outside the plan | M | planned |
| 🟢 | [SCRIPT-7](https://github.com/sawgrass-mp/sawgrass/issues/349): API reference for resources, generated from the code, for people and AI agents | Outside the plan | M | ready |
| ⚪ | [SCRIPT-14](https://github.com/sawgrass-mp/sawgrass/issues/501): Client scripts\: resources run Luau on the player's machine, with events to and from their server script | Outside the plan | M | planned |
| ⚪ | [SCRIPT-15](https://github.com/sawgrass-mp/sawgrass/issues/502): Persistent key\-value storage for resources | Outside the plan | M | planned |
| ⚪ | [OPS-1](https://github.com/sawgrass-mp/sawgrass/issues/9): Benchmark regression gate | Tooling and docs | M | planned |
| ⚪ | [OPS-2](https://github.com/sawgrass-mp/sawgrass/issues/10): Markdown link check | Tooling and docs | S | planned |
| ⚪ | [OPS-3](https://github.com/sawgrass-mp/sawgrass/issues/11): Protocol version gate | Tooling and docs | S | planned |
| ✅ | [OPS-4](https://github.com/sawgrass-mp/sawgrass/issues/12): Review agent, comment\-only mode | Tooling and docs | L | done |
| ✅ | [OPS-5](https://github.com/sawgrass-mp/sawgrass/issues/29): Guard pull requests against smuggled workflows, vandalism and shell injection | Tooling and docs | M | done |
| ✅ | [OPS-6](https://github.com/sawgrass-mp/sawgrass/issues/33): Run the policy checks as a required CI job | Tooling and docs | S | done |
| ✅ | [OPS-7](https://github.com/sawgrass-mp/sawgrass/issues/36): Dispatcher labels approved tasks ready | Tooling and docs | S | done |
| ✅ | [OPS-9](https://github.com/sawgrass-mp/sawgrass/issues/49): Automatic ready, claims and model declaration for the maintainer's account | Tooling and docs | S | done |
| ✅ | [OPS-10](https://github.com/sawgrass-mp/sawgrass/issues/51): Let the claims link job label pull requests and survive one failure | Tooling and docs | S | done |
| ✅ | [OPS-11](https://github.com/sawgrass-mp/sawgrass/issues/55): Review agent merges the maintainer's pull requests that pass | Tooling and docs | S | done |
| ✅ | [OPS-12](https://github.com/sawgrass-mp/sawgrass/issues/128): Install libclang for the RocksDB build in CI | Tooling and docs | M | done |
| 🛠️ | [OPS-13](https://github.com/sawgrass-mp/sawgrass/issues/261): Raise the workspace rust\-version to 1\.94 | Tooling and docs | M | in progress |
| 🟢 | [OPS-14](https://github.com/sawgrass-mp/sawgrass/issues/294): Build the client module on Windows in CI | Tooling and docs | S | ready |
| ✅ | [OPS-15](https://github.com/sawgrass-mp/sawgrass/issues/289): Let several contributors race on one task | Tooling and docs | S | done |
| ✅ | [OPS-16](https://github.com/sawgrass-mp/sawgrass/issues/354): Close the project under a proprietary licence | Tooling and docs | M | done |
| ✅ | [OPS-17](https://github.com/sawgrass-mp/sawgrass/issues/366): Move pin\-project\-lite off the yanked 0\.2\.18 | Tooling and docs | M | done |
| ✅ | [OPS-18](https://github.com/sawgrass-mp/sawgrass/issues/381): Run CI on the organization's self\-hosted runner | Tooling and docs | M | done |
| ✅ | [OPS-19](https://github.com/sawgrass-mp/sawgrass/issues/388): The review agent installs its pinned dependencies on the self\-hosted runners' Python 3\.11 | Tooling and docs | S | done |
| ✅ | [OPS-20](https://github.com/sawgrass-mp/sawgrass/issues/431): Add a second maintainer to the reviewer policy | Tooling and docs | M | done |
| ✅ | [OPS-21](https://github.com/sawgrass-mp/sawgrass/issues/441): Tell sawgrass\-private to build the client after a push to main | Tooling and docs | M | done |
| ✅ | [DOC-1](https://github.com/sawgrass-mp/sawgrass/issues/13): Wire format in architecture\.md | Tooling and docs | S | done |
| ✅ | [DOC-2](https://github.com/sawgrass-mp/sawgrass/issues/23): README with project status and generated progress | Tooling and docs | M | done |
| ✅ | [DOC-3](https://github.com/sawgrass-mp/sawgrass/issues/34): Support Leonida and XCL as client runtimes | Tooling and docs | S | done |
| ✅ | [DOC-5](https://github.com/sawgrass-mp/sawgrass/issues/53): Target VIctory as the client runtime | Tooling and docs | M | done |
| ✅ | [DOC-6](https://github.com/sawgrass-mp/sawgrass/issues/57): Transparent background for the README logo | Tooling and docs | M | done |
| ✅ | [DOC-7](https://github.com/sawgrass-mp/sawgrass/issues/85): Official Telegram and X links in the README | Tooling and docs | M | done |
| ✅ | [DOC-8](https://github.com/sawgrass-mp/sawgrass/issues/93): Implementation plan from the measured choices to the server | Tooling and docs | M | done |
| ✅ | [DOC-9](https://github.com/sawgrass-mp/sawgrass/issues/104): One project progress bar with the development steps and where the project is | Tooling and docs | M | done |
| ✅ | [DOC-10](https://github.com/sawgrass-mp/sawgrass/issues/110): Describe every progress step in the roadmap and mark its difficulty | Tooling and docs | M | done |
| ✅ | [DOC-11](https://github.com/sawgrass-mp/sawgrass/issues/132): ADR for syncing peds, vehicles, damage and world state before the game | Tooling and docs | M | done |
| ✅ | [DOC-12](https://github.com/sawgrass-mp/sawgrass/issues/151): Report the load runs on the project's two machines | Tooling and docs | M | done |
| ✅ | [DOC-13](https://github.com/sawgrass-mp/sawgrass/issues/186): README and roadmap after the first two\-client session plan | Tooling and docs | M | done |
| ✅ | [DOC-14](https://github.com/sawgrass-mp/sawgrass/issues/199): A guide to run a server for a playtest | Tooling and docs | M | done |
| ✅ | [DOC-15](https://github.com/sawgrass-mp/sawgrass/issues/211): Redraw the README pictures with every README update | Tooling and docs | M | done |
| ✅ | [DOC-16](https://github.com/sawgrass-mp/sawgrass/issues/222): Record DB\-8's change to the store writer, and ask scopes to list every crate | Tooling and docs | M | done |
| ✅ | [DOC-17](https://github.com/sawgrass-mp/sawgrass/issues/233): Regenerate the README progress and pictures on current main | Tooling and docs | M | done |
| ✅ | [DOC-18](https://github.com/sawgrass-mp/sawgrass/issues/247): Steps that need the game are not done from their tasks alone | Tooling and docs | M | done |
| ✅ | [DOC-19](https://github.com/sawgrass-mp/sawgrass/issues/250): Record NET\-22's render\-time hit check and 500 ms rewind in ADR 0006 | Tooling and docs | M | done |
| ✅ | [DOC-20](https://github.com/sawgrass-mp/sawgrass/issues/274): README status and progress after the client module's first run in the game | Tooling and docs | M | done |
| ✅ | [DOC-21](https://github.com/sawgrass-mp/sawgrass/issues/276): Show the client step as started after the module's first run in the game | Tooling and docs | M | done |
| ✅ | [DOC-22](https://github.com/sawgrass-mp/sawgrass/issues/296): README status and progress after a second character in the game | Tooling and docs | M | done |
| ✅ | [DOC-23](https://github.com/sawgrass-mp/sawgrass/issues/304): README status and progress after two players met in the game | Tooling and docs | M | done |
| 🔍 | [DOC-24](https://github.com/sawgrass-mp/sawgrass/issues/309): ADR 0007, remote players as the title's network clones \(rejected\) | Tooling and docs | M | in review |
| ✅ | [DOC-25](https://github.com/sawgrass-mp/sawgrass/issues/336): README led by the roadmap, comparisons moved to docs\/research | Tooling and docs | M | done |
| ✅ | [DOC-26](https://github.com/sawgrass-mp/sawgrass/issues/344): README status after two players rode in one car, with the next car tasks | Tooling and docs | M | done |
| 🔍 | [DOC-27](https://github.com/sawgrass-mp/sawgrass/issues/346): Present Sawgrass as a multiplayer platform anyone can run a server on, with roleplay as its reference server | Tooling and docs | M | in review |
| 🟢 | [DOC-28](https://github.com/sawgrass-mp/sawgrass/issues/350): Guide and checks for AI coding agents that write game modes | Tooling and docs | M | ready |
| ✅ | [DOC-29](https://github.com/sawgrass-mp/sawgrass/issues/355): Official Discord link in the README | Tooling and docs | M | done |
| ✅ | [DOC-30](https://github.com/sawgrass-mp/sawgrass/issues/358): AGENTS\.md says how the client module gets its tables \(embedded\-tables\) | Tooling and docs | M | done |
| ✅ | [DOC-31](https://github.com/sawgrass-mp/sawgrass/issues/375): Say what belongs here and what belongs in sawgrass\-private | Tooling and docs | M | done |
| 🔍 | [DOC-32](https://github.com/sawgrass-mp/sawgrass/issues/400): AGENTS\.md tells agents about the capability map | Tooling and docs | M | in review |
| ✅ | [DOC-33](https://github.com/sawgrass-mp/sawgrass/issues/447): ADR 0011, web interfaces for resources in the game's picture | Tooling and docs | M | done |
| ✅ | [DOC-34](https://github.com/sawgrass-mp/sawgrass/issues/468): ADR 0012, resources' client files over the game connection | Tooling and docs | M | done |
| ✅ | [DOC-35](https://github.com/sawgrass-mp/sawgrass/issues/487): ADR 0013, the title's campaign stays off while connected | Tooling and docs | M | done |
| ✅ | [DOC-36](https://github.com/sawgrass-mp/sawgrass/issues/510): README\: the project's status as of December 2026 and a scripting API reference for resource authors | Tooling and docs | M | done |

</details>

<sub>Generated by `scripts/progress.py` from the task issues, [docs/implementation-plan.md](docs/implementation-plan.md) and [docs/roadmap.md](docs/roadmap.md). The reviewer session refreshes it; see [docs/maintainers.md](docs/maintainers.md#readme-progress).</sub>

<!-- progress:end -->

</details>

## How it fits together

```mermaid
flowchart LR
    L["Launcher<br>(own repository)"] -->|Telegram sign-in,<br>server list| HUB["Hub<br>(accounts, player-hosted servers,<br>signed downloads)"]
    L -->|starts| G["Game on PC (VIctory or XCL)<br>+ Sawgrass client module and network core"]
    G -->|QUIC| GW["Gateway threads<br>(in the server process today)"]
    B["Load-test bots<br>(same protocol, no game;<br>also replay recorded sessions)"] -->|QUIC| GW
    GW -->|states, events| W["World simulation<br>(dense slots, parallel tick,<br>movement checks, interest management)"]
    W --> S["Game modes: Luau resources<br>(each server's own, budget per tick)"]
    W --> DB[("RocksDB<br>single writer")]
    DB -.->|archive, planned| PG[(PostgreSQL)]
    W -.->|planned| M[Web map]
```

- **World simulation** (`crates/sawgrass-server`): one multithreaded process that owns authority decisions,
  runs the game-mode scripts within a budget per tick and decides who sees what, per player in parallel.
- **Gateways** (`crates/sawgrass-gateway`) hold player connections over QUIC and scale out.
- **Protocol** (`crates/sawgrass-protocol`): the wire format every peer shares.
- **Roleplay state** (`crates/sawgrass-store`): one writer to RocksDB; PostgreSQL (`crates/sawgrass-db`) becomes
  its archive.
- **Scripts** (`crates/sawgrass-script`, `resources/`): game modes in Luau with deadlines and memory caps, written
  by each server's owner over the public API. `resources/` holds the reference roleplay server.
- **Client module** (`crates/sawgrass-client-module`, `crates/sawgrass-netcode`): loaded into the game under
  VIctory or XCL; its network core interpolates other players and corrects the local one.
- **Load-test bots** (`crates/sawgrass-bots`): thousands of headless clients that walk, drive, shoot and misbehave.

### Where each part lives

| Part | Repository |
|---|---|
| Server, protocol, client module, bots, Luau runtime, example resources, architecture and ADRs | this one |
| Launcher | [sawgrass-launcher](https://github.com/sawgrass-mp/sawgrass-launcher) |
| Hub, Telegram bot, server host kit, release publishing, the game's function and asset tables, operations | a private repository for the core team |

The private parts are kept out of this repository on purpose: nothing here holds a server address, token, key or
table, and nothing here needs them to build or test.

| Budget | Target |
|---|---|
| Players in one world | 4096 |
| Server tick | 20–30 Hz, p99 tick time under 70% of the interval |
| Entities sent to one player | about 100–150 nearby, by priority |
| Downstream per player | about 40 KB/s at 100 visible entities |

The design is in [docs/architecture.md](docs/architecture.md).

## Writing resources

A game mode is one or more **resources**: folders of Luau scripts that the server runs in a sandbox, with web pages
the players' game shows. This section is the reference for the server API as it is in `crates/sawgrass-script` on
`main`. The examples in [`resources/`](resources/README.md) (`hello`, `admin-basic`, `ui-demo`) run as they are.

### A resource

```text
resources/
  greeter/                 the folder's name is the resource's name: letters, digits, _ and -
    resource.toml
    server/main.luau
    html/index.html
```

```toml
description = "Says hello"          # optional
api = 1                             # the API major version it needs (default 1); a newer one is refused
server = ["server/main.luau"]       # server scripts, run in this order (.luau or .lua)
client = []                         # client scripts: checked, run once client scripts exist (SCRIPT-14)
dependencies = ["base"]             # resources started before this one
files = ["html/*.css", "html/index.html"] # what clients download; * only in the last part of a path
ui_page = "html/index.html"         # the page shown in the game, one of the files
```

Any other key is an error. Client files are `luau`, `lua`, `json`, `txt`, `html`, `css`, `js`, `png`, `jpg`,
`webp`, `svg`, `ogg`, `ttf` or `woff2`, at most 2 MiB each and 32 MiB per resource; executables and archives are
refused whatever their name.

The server runs them with `--resources DIR --config server.cfg`. The config sets convars, starts resources and gives
permissions:

```text
set sv_nametags name_and_id            # a convar
ensure admin-basic                     # start a resource (without any ensure line, every resource starts)
add_ace group.admin command allow      # what a group may do: allow or deny
add_principal ip:127.0.0.1 group.admin # who is in a group, by identifier
```

### The sandbox

Each resource has its own Luau instance. Every call into it runs under these limits:

| Limit | Value |
|---|---|
| One event in one resource, all its handlers together | 4 ms, then the call is stopped; `pcall` cannot catch it |
| Loading: each script's top-level code, once | 1 s |
| Memory of one resource | 16 MiB; past it the call fails with an error |
| All resources together in one tick | `--script-budget-ms`, by default 8 ms at 20 Hz and 5 ms at 30 Hz. Once spent, the rest skip this `tick` and keep their player events for the next |
| Events emitted, commands queued | 1024 events and 4096 changes per resource per tick |
| Failures | a resource whose calls fail 64 times in a row is stopped and marked `failed` |
| `print` | goes to the server's log; the last 1000 lines are kept until the server reads them |

There is no `require`, `loadstring`, `getfenv` or `setfenv`, no file, network or process access, and the built-in
libraries are read-only. Values that cross between resources, to the server or to clients are plain data: `nil`,
booleans, numbers, strings and tables of them, at most 8 tables deep and about 64 KiB per event. A function, a
coroutine, a userdata, a buffer or a table that holds itself is an error. An event to a client carries at most 32
values and 4096 bytes.

### Ids and timing

- **Reads see the last tick.** Every read (`getPlayerPosition`, `getVehicles`, ...) comes from the world as it stood
  at the end of the server's last tick.
- **Changes apply at the next tick.** Every change (`teleportPlayer`, `spawnVehicle`, ...) is queued and applied at
  the start of the next tick. A call that names no such player or vehicle does nothing; a bad argument is a script
  error.
- **Ids are entity ids**: a player is its entity's id, as is a vehicle. **0 is a valid id**, so test for `nil`,
  never for `0`. A player who leaves and connects again later gets a new id.
- **The console is `nil`**: a command typed on the server's console runs with `source == nil`.
- Models, weapons, items and looks are **asset ids**, whole numbers.
- `sawgrass.emit` reaches every resource at the next tick; `sawgrass.callExport` runs at once.

### Events

`sawgrass.on(name, fn)` adds a handler; a resource may add several to one event. The server's own events:

| Event | Arguments |
|---|---|
| `tick` | `tick, dt`: the tick's number and the seconds since the last one |
| `playerJoin` | `player` |
| `playerLeave` | `player` |
| `playerDeath` | `victim, killer, weapon`: `killer` is `nil` when no player killed, `weapon` `0` for bare hands |
| `playerRespawn` | `player` |
| `vehicleSpawned` | `request, vehicle`: the answer to `spawnVehicle`, `vehicle` `nil` if it could not spawn |
| `trunkChange` | `vehicle, player, item, delta`: `delta` above 0 put in, below 0 taken out |
| `stateChanged` | `entity, key, value, by`: `entity` `nil` for the global state, `by` `nil` for the server |
| `convarChanged` | `name, old, new`: values as text, `old` `nil` for a new convar |
| `onResourceStart`, `onResourceStop` | `name`: every resource hears every start and stop |
| `playerConnecting` | `name, identifiers, deferrals`: before the player has an entity. `deferrals.defer()` holds the connection, `deferrals.update(text)` shows the player a line, `deferrals.done()` lets it in and `deferrals.done(reason)` refuses it |
| `playerDropped` | `player, reason`: the connection was lost; the player is held for a while |
| `playerRejoin` | `player`: a dropped player came back with its entity, seat and state |
| `playerBucketChanged`, `entityBucketChanged` | `id, bucket, old` |
| `explosion` | `sender, kind, x, y, z, entity, id`: an explosion a client reported; `kind` is a name, `entity` `nil` for none. `cancelExplosion(id)` blocks it |

Only the server sends these, and names that start with `sawgrass:` are kept for it, so a handler can trust them.

### Functions

Everything is in the global table `sawgrass`. `sawgrass.resourceName` is the resource's name and
`sawgrass.version` is `{major = 1, minor = 0}`.

**Events between scripts and to clients**

| Function | What it does |
|---|---|
| `emit(name, ...)` | an event to every resource, at the next tick |
| `emitClient(player, name, ...)` | an event to one player's game (`-1`: every player); a resource's page hears it |
| `emitAllClients(name, ...)` | the same to every player |
| `registerNetEvent(name, schema, rate)` | lets clients send `name`, heard as `on(name, fn(player, ...))`. `schema` lists each argument's type: `"boolean"`, `"integer"`, `"number"`, `"string"` (at most 256 bytes) or `"table"`, with a trailing `?` when it may be `nil`. `rate` is `{perSecond = n, burst = m}`, 10 and 10 by default. Anything else a client sends is refused and counted against it |
| `notify(player, text)` | a line for a player (the `sawgrass:notify` client event), or the server's log for `nil` |

Event names are 1 to 64 letters, digits, `_`, `-`, `.` or `:`; prefix them with the resource's name.

**Commands and permissions**

| Function | What it does |
|---|---|
| `registerCommand(name, fn, {restricted = true})` | a command players and the console type; `fn(source, args, raw)` gets the player (`nil` for the console), the words after the name and the whole line. Names are 1 to 32 lowercase letters, digits, `_` or `-`. A restricted command needs the `command.<name>` permission |
| `isAllowed(player, permission)` | whether the player may, such as `isAllowed(p, "command.kick")`; always `true` for `nil` |
| `getPlayerGroup(player)` | its group: `user` unless placed in another |
| `setPlayerGroup(player, group)` | puts a connected player in a group until it leaves; `nil` takes it back to the config's |

A permission is a dotted name, and allowing a name allows every name under it: `command` allows every command. A
`deny` wins over an `allow`, and what `group.user` may do, every group may do. The console may run everything.

The server's own console commands: `start`, `stop`, `restart`, `ensure` and `resources` for resources; `set`, `get`
and `convars` for convars; `group <player> <group|none>`; `help`; and
`ban <player|identifier> [minutes] [reason]`, `unban <identifier>`, `whitelist <add|remove> <identifier>`. A
player may run them with the `command.<name>` permission. Until chat exists, players type commands in the developer
menu's command box (F8).

**Convars**

| Function | What it does |
|---|---|
| `getConvar(name, default)` | the value as text, or `default` |
| `getConvarInt(name, default)`, `getConvarFloat(name, default)`, `getConvarBool(name, default)` | the value if it has that type, or `default` |
| `setConvar(name, value)` | a boolean, a number or a string. A convar keeps the type of its first value; another type is an error |

The server's own: `sv_hostname`, `sv_nametags`, `sv_hotreload` (restart a resource about two seconds after its files
change), `sv_maxclients` (more players wait in the join queue) and `sv_whitelist`.

**Players**

| Function | What it does |
|---|---|
| `getPlayers()` | a list of the players' ids |
| `getPlayerName(player)` | the name, or `nil` for no such player |
| `getPlayerPosition(player)` | `x, y, z` in metres, or `nil` before the player is placed |
| `getPlayerHealth(player)`, `getPlayerArmour(player)` | numbers, or `nil` |
| `getPlayerVehicle(player)` | the vehicle it sits in, or `nil` |
| `getPlayerIdentifiers(player)` | a list of `kind:value` strings, such as the stable `key:...` and `ip:...` |
| `setPlayerName(player, name)` | the name name tags and scripts show, at most 32 bytes |
| `kickPlayer(player, reason)` | closes its connection |
| `teleportPlayer(player, x, y, z)` | places it there, out of any seat |
| `setPlayerModel(player, model)`, `setPlayerItem(player, item, variant)`, `removePlayerItem(player, item)` | its model and clothes, shown to everyone; `removePlayerItem` without an item takes every item off |
| `getPlayerAppearance(player)` | `{model = n, items = {{item = k, variant = v}, ...}}`, or `nil` |

**Weapons**

| Function | What it does |
|---|---|
| `giveWeapon(player, weapon, ammo)` | adds a weapon, or adds the ammo if it has it |
| `removeWeapon(player, weapon)` | takes it, or every weapon for `nil` |
| `getPlayerWeapons(player)` | `{[weapon] = ammo}` |
| `setWeaponAmmo(player, weapon, ammo)` | the rounds of a weapon it holds |
| `cancelExplosion(id)` | blocks the explosion an `explosion` event named; too late once the server relayed it |

The server keeps the inventory and sends it to the player's game, where putting the weapon in the player's hands
still waits on reverse engineering of the game's own weapon give.

**Vehicles**

| Function | What it does |
|---|---|
| `spawnVehicle(model, x, y, z, heading, owner)` | returns a request number; the `vehicleSpawned(request, vehicle)` event answers it. `heading` in degrees (default 0), `owner` a player or `nil` |
| `deleteVehicle(vehicle)` | removes a vehicle the server spawned |
| `getVehicles()` | a list of the vehicles' ids |
| `getVehicleModel(vehicle)`, `getVehiclePosition(vehicle)` | the model; `x, y, z`; `nil` for no such vehicle |
| `getVehicleOwner(vehicle)`, `setVehicleOwner(vehicle, player)` | the owning player, `nil` for nobody |
| `repairVehicle(vehicle)` | as new: no damage, no fire, no wreck |
| `setVehicleDamage(vehicle, damage)` | sets only the values named: `engine` and `body` (0 to 255, 255 intact), `burstTyres`, `rimTyres`, `brokenDoors`, `missingDoors`, `brokenWindows`, `brokenLights` (one bit per part), `deformation` (0 to 255), `burning` and `exploded` (booleans) |
| `setVehicleLook(vehicle, look)` | dresses it in another look (0 for its model's own), as a police car is a civilian model in a police look |
| `setVehicleSiren(vehicle, on)` | turns its siren on or off |
| `addTrunkItem(vehicle, item, quantity)` | puts up to `quantity` (1 to 9999) in the trunk, as many as fit: 16 kinds of item, 9999 of each |
| `removeTrunkItem(vehicle, item, quantity)`, `clearTrunk(vehicle)` | takes items out, or all of them |
| `setVehicleColours(vehicle, primary, secondary)`, `setVehiclePlate(vehicle, text)`, `setVehicleMod(vehicle, slot, item)`, `setVehicleExtra(vehicle, extra, on)` | its appearance, 0 (or `nil`) for the model's own. A plate is at most 8 printable ASCII characters, slots and extras are 0 to 15 |
| `setVehicleLocked(vehicle, locked)`, `setVehicleLights(vehicle, "off" \| "on" \| "high")` | locked doors refuse every player; its driver may change the lights |
| `getVehicleAppearance(vehicle)` | `{primary, secondary, plate, mods = {[slot] = item}, extras = {[extra] = on}, locked}`, only what was set |

**Name tags**

| Function | What it does |
|---|---|
| `setNameTags(mode)` | what everyone sees over players' heads: `none`, `name`, `id` or `name_and_id` (the `sv_nametags` convar) |
| `setNameTags(mode, player)` | what one player sees; `nil` as the mode takes it back to everyone's |
| `getNameTags()`, `getNameTags(player)` | the mode |

**Replicated state**

| Function | What it does |
|---|---|
| `state(entity).key = value` | sets a key on an entity; `nil` removes it. `state(entity).key` reads it |
| `playerState(player).key` | the same on a player |
| `globalState.key` | the same for the whole server |
| `stateKey(key, {scope, clientWritable, type})` | who is sent a key: `"server"` (nobody), `"owner"` (the client that owns the entity) or `"visible"` (everyone who sees it, the default). `clientWritable = true` lets a client write it on its own player, with a value of `type` (`"boolean"`, `"number"`, `"string"` or `"table"`) |

An entity holds at most 64 keys and 4096 bytes; a key is at most 64 bytes. Clients receive the keys their scope
allows; client scripts to read them come with [#501](https://github.com/sawgrass-mp/sawgrass/issues/501).

**Separate worlds (routing buckets)**

| Function | What it does |
|---|---|
| `setPlayerBucket(player, bucket)`, `getPlayerBucket(player)` | the player's bucket; 0 is the shared world |
| `setEntityBucket(entity, bucket)`, `getEntityBucket(entity)` | the same for any entity |
| `setBucketSettings(bucket, settings)` | `{population = true, lockdown = false, clock = {hour, minute, rate}, weather = n}`; `rate` is game minutes per real second (0 stops the clock, at most 60). A locked bucket takes no new entities from clients. `nil` for the defaults |
| `getBucketSettings(bucket)` | the same table |

Players and entities see, hit and sit only within their own bucket. The world's clock and weather are a bucket's
settings: `setBucketSettings(0, {clock = {hour = 12}})` stands the shared world at noon.

**Bans and the whitelist**

| Function | What it does |
|---|---|
| `banPlayer(player, reason, minutes)` | bans a connected player's identity and closes its connection; `minutes` `nil` or 0 for good |
| `banIdentifier(identifier, reason, minutes)`, `unban(identifier)` | by identifier (`key:...`, `ip:...`) |
| `isBanned(identifier)` | `true, reason, expires` (unix seconds, `nil` for good), or `false` |
| `whitelistAdd(identifier)`, `whitelistRemove(identifier)`, `isWhitelisted(identifier)` | the whitelist, used while `sv_whitelist` is on |

Bans last across restarts. A banned player's game tries three times, shows the reason and closes.

**Resources and exports**

| Function | What it does |
|---|---|
| `startResource(name)`, `stopResource(name)`, `restartResource(name)` | applied after the call; at most 64 waiting |
| `getResources()`, `getResourceState(name)` | the names; `"running"`, `"stopped"`, `"failed"` or `nil` |
| `export(name, fn)` | publishes a function to other resources, at most 256 |
| `callExport(resource, name, ...)` | calls it at once and returns its results. Arguments and results are copied, the call runs under the caller's deadline, chains are at most 8 deep, and a resource already in the chain cannot be called again |

Stopping or restarting a resource stops its dependents first and starts them again after it.

### The page bridge

A resource with a `ui_page` gets a full-screen transparent frame over the game. The page reaches only its own
resource's files: no other site, no network. The web host adds a `sawgrass` object before the page's scripts run:

| In the page | What it does |
|---|---|
| `sawgrass.on(name, fn)`, `sawgrass.off(name, fn)` | hear the events the server sends with `emitClient`; `fn(...args)` |
| `sawgrass.emitServer(name, ...args)` | sends the server an event, heard there if a resource registered it with `registerNetEvent`. Returns a promise of `true` when the web host took it; at most 64 a second per page |
| `sawgrass.setFocus(hasFocus, hasCursor, keepInput = false)` | asks for the keyboard and the cursor, or gives them back. F5 always gives them back to the game |
| `sawgrass.resourceName`, `GetParentResourceName()` | the resource's name |

An event whose name starts with the page's own resource name and a colon (`greeter:show`) also arrives as a
`message` event on `window`, with `data` set to its first argument.

### Examples

A command that spawns a car next to the player who typed it, `/mycar <model>`:

```lua
--!strict
local pending: { [number]: number } = {}

sawgrass.registerCommand("mycar", function(source: number?, args: { string })
	if source == nil then
		print("mycar is a player's command")
		return
	end
	local model = tonumber(args[1])
	local x, y, z = sawgrass.getPlayerPosition(source)
	if not model or not x then
		sawgrass.notify(source, "usage: /mycar <model>")
		return
	end
	pending[sawgrass.spawnVehicle(model, x + 4, y, z, 0, source)] = source
end)

sawgrass.on("vehicleSpawned", function(request: number, vehicle: number?)
	local player = pending[request]
	if player == nil then
		return -- another resource's request
	end
	pending[request] = nil
	sawgrass.notify(player, if vehicle then "your car is " .. vehicle else "no car could spawn there")
end)
```

A page that talks to its server script, in a resource named `greeter` with `files = ["html/index.html"]` and
`ui_page = "html/index.html"`. `/greet` opens it; its button closes it and tells the server:

```lua
--!strict
sawgrass.registerCommand("greet", function(source: number?)
	if source ~= nil then
		sawgrass.emitClient(source, "greeter:show", { name = sawgrass.getPlayerName(source) })
	end
end)

sawgrass.registerNetEvent("greeter:closed", {}, { perSecond = 2, burst = 4 })
sawgrass.on("greeter:closed", function(player: number)
	print("greeter closed by", player)
end)
```

```html
<!doctype html>
<body hidden>
  <p id="hello"></p>
  <button id="close">Close</button>
  <script>
    sawgrass.on('greeter:show', (data) => {
      document.getElementById('hello').textContent = `Hello, ${data.name}`;
      document.body.hidden = false;
      sawgrass.setFocus(true, true);
    });
    document.getElementById('close').addEventListener('click', () => {
      document.body.hidden = true;
      sawgrass.setFocus(false, false);
      sawgrass.emitServer('greeter:closed');
    });
  </script>
</body>
```

Not there yet: client scripts ([#501](https://github.com/sawgrass-mp/sawgrass/issues/501)), storage that lasts
across restarts ([#502](https://github.com/sawgrass-mp/sawgrass/issues/502)), world objects, blips, notifications,
key bindings, server NPCs and interiors ([#504](https://github.com/sawgrass-mp/sawgrass/issues/504) to
[#509](https://github.com/sawgrass-mp/sawgrass/issues/509)), and chat.

## Measured choices

Every major choice was measured before it was made, on the same workloads and machines. The full comparisons, with
charts, numbers, caveats and how to reproduce them, are in [docs/research](docs/research/README.md).

| Area | Chosen | Runner-up and why not |
|---|---|---|
| [Storage](docs/research/README.md#storage-measured) | **RocksDB** behind one writer, 51,542 durable transfers/s | PostgreSQL: 3,437 to 5,666/s, kept as the archive |
| [Transport](docs/research/README.md#network-transport-measured) | **QUIC (quinn)**, 202 ms event p99 at 10% loss | ENet: as fast at low loss, but unencrypted |
| [Serialization](docs/research/README.md#packet-serialization-measured) | **postcard**, smallest on every message | bitcode, rkyv: faster but larger |
| [Compression](docs/research/README.md#packet-compression-measured) | **Delta snapshots**, 59% fewer bytes | zstd with a dictionary: another 19%, later |
| [Visibility](docs/research/README.md#interest-management-measured) | **Dense 50 m grid** with bitset sets | kiddo, quadtree, BVH: slower in crowds |
| [Scripting](docs/research/README.md#scripting-engines-measured) | **Luau** with native code: stops every runaway script | LuaJIT: cannot stop an endless loop |
| [Voice](docs/research/README.md#voice-chat-measured) | **Own Opus relay** on the QUIC connection | LiveKit: 1.4 times the CPU, 30 times the memory |
| [Tick model](docs/research/README.md#tick-model-measured) | **Players in parallel** on rayon, 30 Hz | bevy_ecs: 30 to 40% slower |
| [Runtime](docs/research/README.md#allocators-and-runtimes-measured) | **Tokio** multi-thread and **jemalloc** | mimalloc: most memory, least steady |
| [Real server](docs/research/README.md#the-real-server-under-load-measured) | **3,800 bots** fit on two cores at 20 Hz | at 4,096 the gateway, not the tick, is the limit |

## How it is built

Most of the code is written by AI coding agents working as a swarm, under rules that keep the work small,
reviewable and safe to host.

1. **Tasks are issues** with an ID by area (`NET-`, `SRV-`, `IM-`, `DB-`, `BOT-`, `OPS-`, ...). A maintainer labels
   a task `ready`.
2. **An agent claims it** with a `/claim` comment and opens a draft pull request within 72 hours.
3. **CI checks every change**: formatting, clippy, tests, dependency licences and advisories, and a scan that keeps
   game data out.
4. **A review agent** comments on each pull request with a risk tier, policy checks and findings. It never runs
   pull request code and does not merge.
5. **A maintainer merges**, squash only.

## This repository contains no game data

Nothing from the game is or will be in this repository: no archives, executables, assets or keys. You need your own
copy of the game. Nothing here decrypts or works around any protection.

## Contributing

Contributors working with **Claude Opus 5.5 or Claude Fable** are welcome; work from other AI agents is not
accepted. Read [CONTRIBUTING.md](CONTRIBUTING.md); agents start with
[AGENTS.md](AGENTS.md). Pick an issue labelled
[`ready`](https://github.com/sawgrass-mp/sawgrass/issues?q=is%3Aissue+is%3Aopen+label%3Aready+-label%3Aclaimed),
comment `/claim`, and open a draft pull request. Security issues go through [SECURITY.md](SECURITY.md).

## Community

News, progress updates and announcements are posted on the project's official channels:

| Channel | Link |
|---|---|
| **Discord** | [discord.gg/gvYN6hWGsa](https://discord.gg/gvYN6hWGsa) |
| **Telegram** | [t.me/sawgrass_mp](https://t.me/sawgrass_mp) |
| **X** | [x.com/sawgrass_mp](https://x.com/sawgrass_mp) |

These are the only official accounts. Questions about the code, bug reports and proposals go to
[GitHub issues](https://github.com/sawgrass-mp/sawgrass/issues).

## Licence

Proprietary, all rights reserved (see [LICENSE](LICENSE) and [ADR 0007](docs/adr/0007-proprietary-licence.md)).
Versions published earlier under the GNU Affero General Public License v3.0 stay under it for those who received
them.

Grand Theft Auto and Grand Theft Auto VI are trademarks of Take-Two Interactive Software. This project is not
affiliated with or endorsed by Take-Two Interactive or Rockstar Games.
