# Ambient population: removed, not synced

In multiplayer every player must see the same world. The game's own ambient life (pedestrians, scenario peds on
benches and at stalls, traffic, parked cars, cars from vehicle generators, garbage trucks, boats, trains, patrolling
police) is made by each client's game on its own, at random, around its own camera. Left alone, two players standing
side by side see different people and cars, and a car one of them hits does not exist for the other. The client
module therefore keeps the world empty of anything the server did not send. This note says how, and why that beats
syncing the ambient population for now.

## What the module does

`crates/sawgrass-client-module/src/ambient.rs`, run from `Module::frame` while the module is connected:

1. **Hold every ambient control off, every frame.** `GameApi::suppress_ambient` for each `AmbientControl` the
   function table locates: ped, scenario ped, vehicle, random vehicle and parked vehicle densities at zero, vehicle
   generators, garbage trucks, random boats, random trains and random cops off. In earlier games on this engine the
   densities are per-frame settings and the switches can be turned back on by the game's own scripts, so all of
   them are set again on every frame. A control the game refuses is recorded once and not called again.
2. **Remove what the creation hook reports.** A ped or vehicle the game creates by itself is removed on the next
   frame (this was already in `module.rs`).
3. **Sweep.** On the first frame and then every `SWEEP_FRAMES` frames, `GameApi::live_entities` lists every live ped
   and vehicle and the module removes those that are neither the server's (bound in the `EntityPool`), nor the local
   player's ped, nor the vehicle it sits in, at most `SWEEP_BUDGET` per sweep. This clears what existed before the
   module connected and whatever a control not located yet still lets through. Objects are never removed: they
   include the map's props. A removal the game refuses (a ped the title keeps) is counted and skipped while that
   entity lives; it neither ends the sweep nor fails the frame, so one kept ped never stands in front of the rest.

The police's wanted-level response stays a `SinglePlayerSystem` switch, set once; besides it, the ambient control
`ambient_max_wanted_level` holds the most a player can be wanted at 0 on every frame, so no crime brings a police
response while the switch is not located.

`Module::set_ambient_population_allowed(true)` turns all three off, for a resource that wants a living city later.
Nothing on the wire carries that switch yet: a server or script setting would be a new world-state field and a
protocol version bump, left for when a resource needs it.

## What is still needed from the game

Each control and the sweep need one game function per build, in the function table (never in this repository):
the twelve `ambient_*` natives, a way to list live peds and vehicles (the game's pools), and entity removal that works
on an ambient entity. Under VIctory, `NativeGame` calls the ambient natives when the table locates and checks them,
with the argument shapes read from the handlers of the build the tables target (`victory/game.rs`: one float for
every density, the scenario ped density included; one boolean for a switch; for the vehicle generators an area
given as two vector corners and one boolean). Each checked native is logged once as `native ambient_... checked`.
Until an entry is located that life keeps coming; a missing entry is listed by `Module::missing_functions` and
logged as "off until found".

What test builds showed in the game (developer runs on the build the tables target, 2026-12-02 and 03):

- The vehicle generators control crashed the game, first during the load and then with the world up: its native
  asks for the calling script, and the module's thread is not one. Its table line stays off. The adapter also waits
  for the world now (`Module::set_world_ready`: no loading screen or fade, the title's scripts running, the start
  settle over) before it calls any ambient native. With that, every located control is called each frame without
  a crash.
- `ambient_max_wanted_level` held at 0 keeps the local player from being wanted.
- The densities at 0 do not empty the streets. Some pedestrians keep appearing: the game makes them on request of
  its own systems, which no density multiplier reaches. Cutting those needs another control, not located yet.

What the game does with them, read statically from that build:

- The densities are per-frame: the game sets them back to its own value every frame, so the streets fill again by
  themselves on the first frame after the module stops holding them (disconnected, or ambient life allowed).
- The vehicle generators are not: an area switched off stays in the game's list until the game's own scripts turn
  every generator back on. Setting the same area every frame keeps it listed once.
- Garbage trucks have no located native yet; the trucks that still come are traffic like any other, held off by the
  vehicle densities.

Under VIctory the sweep reads the title's entity pools, since no native lists every ped or vehicle (the
nearby-entity natives answer with an array the title allocates for its scripts). `victory/sweep.rs` walks the ped
and vehicle pools with the layout the function table gives and lists only the live entities whose population type
the table marks as ambient: the population types of players and of mission and script entities, which include every
networked clone and the server's vehicles, are never listed. The local player's ped, the vehicle it is in and the
last one it drove, the peds spawned for remote players and the server's vehicles are left out as well, read again on
every call, and nothing is listed or removed while the local player cannot be read. A listed entity is named by its
pool id, never by a script handle, and `NativeGame::remove` finds it again and checks all of that before asking the
title to remove it: a ped through the title's entity removal, a vehicle through its vehicle removal (the generic
removal leaves vehicles standing), under the native lock when the table has it. Without the vehicle removal in the
table only peds are swept.

What test builds showed first: the listing works (it finds the ambient peds the densities do not stop), but the
ped removal does not take. The same peds, with the same pool id and generation, are listed again on the next sweep:
the script removal only removes an entity the calling script owns and otherwise just forgets the handle.

So peds now go through the title's direct ped removal when the table locates it (`ped_delete_now`, the function the
script removal reaches once the owner check passes). It removes at once and answers whether it did; it keeps a ped
whose network object or state refuses, and that answer is a refusal the sweep counts. Without it, peds go through
the script removal as before. In test builds with it, ambient peds vanish as the sweep reaches them and the streets
stay empty while connected. Still open: the population keeps making peds far away (each is removed as the sweep
reaches it, so peds can be glimpsed at a distance), and police that come with a wanted level or dispatch are not
held off by any located control yet.

The log says what each sweep does: `sawgrass: empty world sweep: N sweeps; the last listed P peds and V vehicles,
kept K, removed R, U not removable, L left for the next; ...` after the first sweep and with every frame report,
with the last refusal's reason. A sweep that lists nothing says so: the game layer lists no entities, most often
because the table has no pool layout (the log at the start then says `empty world sweep off: ...`). The teleport
file's test line `world sweep` runs one sweep at once and logs the same counts.

One interaction to check in the game: a client that makes remote players' peds by borrowing the game's own
population path (copying a pedestrian request the population made) has nothing to borrow once ped density is zero.
`GameApi::spawn` must create peds without the ambient population for the empty world to work.

## Why not sync the ambient population instead

Syncing would mean the server, or one owning client per area, decides which ambient peds and cars exist, and every
other client shows copies.

- **Ownership.** Ambient life would become ordinary NPCs and vehicles under ADR 0006: each needs an owner that runs
  its AI and sends its state, with hand-offs as players move. Ambient life is spawned around cameras and despawned
  behind them, so owners would change constantly, and two players' games would both want to spawn into the same
  street. The server would have to take over the game's population logic (what spawns where, at what density, with
  which model) or accept one client's choice and override everyone else's game, which still spawns its own.
- **Bandwidth.** The architecture budgets about 40 KB/s downstream per player at 100 visible entities and 20 Hz.
  A busy street holds tens of peds and tens of cars per player; syncing them would double or triple that, and the
  owners' upstream grows the same way. With 4096 players in one world, the server's tick and interest management
  would carry several times the entities for scenery nobody asked for.
- **Determinism is not an option.** The game's population is random per client and depends on what each client has
  streamed in, so there is no cheap "same seed, same city" shortcut.
- **Correctness surface.** Every ambient entity becomes something to validate (hits, damage, theft of a parked car)
  with no gameplay reason to exist.

Removing is a few calls per frame and a sweep, with no protocol change, and gives the guarantee the server needs:
everything a player sees exists on the server. **Recommendation: keep the world empty now.** When roleplay needs a
living city, add it as server-owned NPCs and vehicles that resources spawn on purpose (a few per area, through the
existing entity sync and ownership rules), with density chosen by the server, rather than syncing the game's random
population.
