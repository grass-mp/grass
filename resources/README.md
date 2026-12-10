# Resources

Game modes live here, one folder per resource, starting with the reference roleplay server: an example of a game
mode built on Sawgrass, not the platform itself. A resource uses only the public scripting API, the same one every
server owner gets; it never reaches into server internals. CI will enforce that boundary once the scripting runtime exists (stage 2), so that
this folder can later move to its own repository without changes.

- `hello`: the smallest resource; it greets players, counts ticks and answers the client event `hello:ping(text)`
  with `hello:pong(text, online)`, for testing the script events' round trip.
- `admin-basic`: restricted admin commands (`/car`, `/tp`, `/kick`, `/weapon`, `/nametags`, `/clock`), `/dv` for
  everyone (their own car; anyone's with `command.dvany`), convars and events.
- `ui-demo`: a web page (ADR 0011) that `/ui` opens, with a board of notes players write on it: the server sends
  the page events, the page sends the server registered client events. Its front end listens the way a FiveM NUI
  page does (`message` events, `GetParentResourceName()`).
- `feature-test`: commands for test servers that call the looks, vehicle look and lock, trunk, ammo and bucket
  functions for the player who runs them and the vehicle it sits in (`/model`, `/wear`, `/vlook`, `/siren`,
  `/trunk`, `/paint`, `/plate`, `/lock`, `/lights`, `/ammo`, `/bucket`, ...; the list is at the top of its script).
  Its commands are open to every player, so start it only on a test server.
- `server.cfg.example`: a server config that starts all three and makes local players admins.

## Running them

```sh
sawgrass-server --listen 127.0.0.1:4433 --cert cert.der --key key.der --resources resources --config server.cfg
```

Lines typed on the server's console run as commands: `help` lists them, `restart admin-basic` reloads a resource,
`set sv_nametags id` changes a convar, `car 1234 65537` runs a resource's command with the console as `source` (`nil`).

## The API (ADR 0008)

A resource is a folder with a `resource.toml` (`server = [...]` scripts, optional `api = 1`, `description`, and
`client = [...]` kept for the client scripts to come). Each runs in its own sandboxed Luau instance under a deadline
and a memory cap. Everything is in the global table `sawgrass`. Reads see the world as it stood at the end of the
server's last tick; changes are queued and applied at the start of the next one.

| Area | Entries |
|---|---|
| Lifecycle | events `onResourceStart(name)`, `onResourceStop(name)`; `sawgrass.resourceName`, `sawgrass.version` |
| Events | `on(name, fn)`, `emit(name, ...)` (every resource, next tick), `emitClient(player, name, ...)` (`-1` all), `emitAllClients(name, ...)`, `notify(player, text)` |
| Server events | `tick(tick, dt)`, `playerJoin(p)`, `playerLeave(p)`, `playerDeath(victim, killer, weapon)`, `playerRespawn(p)`, `convarChanged(name, old, new)`, `vehicleSpawned(request, vehicle)`, `vehicleRemoved(vehicle, reason, owner, detail)` (`reason` one of `script`, `test_cleared`, `test_owner_left`, `test_unseen`, `server`; `owner` `nil` for nobody; `detail` the reason a resource gave `deleteVehicle`, or `nil`), `stateChanged(entity, key, value, by)` (`entity` `nil` for global state, `by` the writing player or `nil`) |
| Commands | `registerCommand(name, fn(source, args, raw), {restricted = true})`; `source` is `nil` for the console (`0` is an entity id like any other) |
| Permissions | `isAllowed(player, "command.kick")`, `getPlayerGroup(p)`, `setPlayerGroup(p, group or nil)` |
| Convars | `getConvar(name, default)`, `getConvarInt`, `getConvarFloat`, `getConvarBool`, `setConvar(name, value)` |
| Players | `getPlayers()`, `getPlayerName`, `setPlayerName`, `getPlayerPosition`, `getPlayerHealth`, `getPlayerArmour`, `getPlayerVehicle`, `getPlayerIdentifiers`, `kickPlayer(p, reason)`, `teleportPlayer(p, x, y, z)` |
| Vehicles | `spawnVehicle(model, x, y, z, heading, owner)` (returns a request; see `vehicleSpawned`), `deleteVehicle(vehicle, reason)` (`reason` optional, at most 64 bytes, for the log and `vehicleRemoved`), `getVehicles`, `getVehicleModel`, `getVehiclePosition`, `getVehicleOwner`, `setVehicleOwner`, `repairVehicle`, `setVehicleDamage` |
| Weapons | `giveWeapon(p, weapon, ammo)`, `removeWeapon(p, weapon or nil)`, `getPlayerWeapons(p)` |
| Looks | `setPlayerModel(p, model)` (an asset id, 0 the default), `setPlayerItem(p, item, variant or nil)`, `removePlayerItem(p, item or nil)`, `getPlayerAppearance(p)` (`{model, items = {{item, variant}, ...}}`); items are the game's clothing item keys, at most 16 worn; a look reaches the players in the player's routing bucket |
| Name tags | `setNameTags(mode)` for everyone (the `sv_nametags` convar), `setNameTags(mode or nil, player)` for one viewer, `getNameTags(player?)`; modes `none`, `name`, `id`, `name_and_id` |
| State | `state(entity).key = value`, `playerState(p).key`, `globalState.key` (read and write; `nil` removes); `stateKey(key, {scope = "server" or "owner" or "visible", clientWritable = true, type = "string"})`. Entity keys reach the players who see the entity, global keys everyone; a client writes only `clientWritable` keys of its own player, and a joining player's keys wait for its first update |

Models and weapons are asset ids (numbers). The server config (`server.cfg.example`) sets convars with `set`, starts
resources with `ensure`, and gives groups permissions with `add_ace group.admin command allow` and
`add_principal ip:127.0.0.1 group.admin`. The console may run everything; a restricted command needs
`command.<name>`, as do the host's own commands (`start`, `stop`, `restart`, `ensure`, `set`, ...).

## The runtime (ADR 0010)

- `dependencies = ["base"]` in `resource.toml` starts `base` first; stopping or restarting `base` stops its
  dependents first and brings them back after a restart. A cycle or a missing dependency fails the resource.
- A resource is `running`, `stopped` or `failed`. One whose calls fail 64 times in a row is stopped and marked
  failed; the others run on. `resources` on the console shows each one's memory and calls.
- Scripts start and stop resources with `startResource`, `stopResource` and `restartResource` (applied after the
  call) and read `getResources()` and `getResourceState(name)`.
- `set sv_hotreload true` restarts a resource about two seconds after its manifest or server scripts change.
- `export(name, fn)` and `callExport(resource, name, ...)` call between resources at once, data copied, under the
  caller's deadline; `A -> B -> A` is an error.
- `registerNetEvent(name, {"integer", "string?"}, {perSecond = 5, burst = 10})` lets clients send an event, heard as
  `on(name, function(player, ...))`; anything else from a client is refused.
- `files = ["html/*.css", "ui.json"]` lists what clients will download (scripts, interface files, images, sounds,
  fonts); executables, archives and files over 2 MiB are refused. `ui_page = "html/index.html"` names one of them
  as the resource's page, which the client shows over the game (ADR 0011; `ui-demo` is an example).

Not on the wire yet, so held by the server only: names, weapons, kick reasons and name tags. Events to and from
clients and the commands players type are on the wire (NET-26).
