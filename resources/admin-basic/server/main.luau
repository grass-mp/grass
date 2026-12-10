--!strict
-- admin-basic: restricted admin commands over the resource API (ADR 0008). Every command works from the server
-- console too, where `source` is nil and the player to act on is named in the arguments.
--
--   /car <model> [player]           spawn a vehicle next to the player, which then belongs to it
--   /dv [vehicle]                   remove the vehicle you sit in, or the nearest within 10 m; your own only, any
--                                   vehicle with `command.dvany` (from the console: dv <vehicle>)
--   /tp <x> <y> <z>                 teleport yourself; /tp <player> <x> <y> <z> another player
--   /tp <player>                    go to a player; /tp <player> <to player> send one player to another
--   /kick <player> [reason]
--   /weapon <weapon> [ammo] [player]
--   /nametags <none|name|id|name_and_id> [player]   everyone's mode, or one player's (`reset` for theirs)
--   /clock <HH:MM|off>              hold the shared world's time of day there for everyone; `off` lets it run again
--
-- Convars: `admin_vehicle_limit` (integer, default 3) vehicles a player spawned this session, `/car` and the
-- developer menu alike; past it the oldest is removed, and the player is told which. Cars kept from before a
-- reconnect do not count;
-- `admin_welcome` (text) greets players who join; `admin_clock` (text, `HH:MM`) holds the shared world's time of
-- day from the start, as `/clock` does. It emits `admin:kicked(player, by, reason)` for other resources.

local MODES = "none, name, id, name_and_id"

-- Each player's vehicles from this session, oldest first, and the ones kept from before it reconnected.
local vehicles: { [number]: { number } } = {}
local kept: { [number]: { number } } = {}
local requests: { [number]: number } = {}

-- How near a vehicle must be for /dv to take it when the player sits in none, in metres.
local DV_REACH = 10

local function reply(source: number?, text: string)
	sawgrass.notify(source, text)
end

-- Takes `vehicle` out of every player's lists.
local function forget(vehicle: number)
	for _, lists in { vehicles, kept } do
		for _, list in lists do
			local at = table.find(list, vehicle)
			if at then
				table.remove(list, at)
			end
		end
	end
end

-- Removes `vehicle` and says so: to its owner, and to `by` (a player, or the console for nil) when it is someone
-- else. `reason` goes to the server's log with the removal.
local function remove(vehicle: number, reason: string, by: number?)
	local owner = sawgrass.getVehicleOwner(vehicle)
	forget(vehicle)
	if not sawgrass.getVehicleModel(vehicle) then
		return -- already gone
	end
	sawgrass.deleteVehicle(vehicle, reason)
	print("removed vehicle", vehicle, "of", tostring(owner), reason)
	local text = "removed vehicle " .. vehicle .. " (" .. reason .. ")"
	if owner and sawgrass.getPlayerName(owner) then
		reply(owner, if by and by ~= owner then text .. " by player " .. by else text)
	end
	if by ~= owner or not owner then
		reply(by, text)
	end
end

-- Removes the player's oldest vehicles of this session past `admin_vehicle_limit`.
local function keepLimit(who: number)
	local list = vehicles[who] or {}
	local limit = sawgrass.getConvarInt("admin_vehicle_limit", 3)
	while #list > limit do
		remove(list[1], "limit " .. limit, nil)
	end
end

-- Vehicles a player owns that admin-basic did not spawn (the developer menu's) join that player's list as they
-- appear, so the limit and /dv treat them like `/car` cars.
local function adopt()
	local grew: { [number]: boolean } = {}
	for _, vehicle in sawgrass.getVehicles() do
		local who = sawgrass.getVehicleOwner(vehicle)
		if who and not table.find(vehicles[who] or {}, vehicle) and not table.find(kept[who] or {}, vehicle) then
			local list = vehicles[who] or {}
			vehicles[who] = list
			table.insert(list, vehicle)
			grew[who] = true
		end
	end
	for who in grew do
		keepLimit(who)
	end
end

sawgrass.on("tick", function(tick: number)
	if tick % 20 == 0 then
		adopt()
	end
end)

local function player(arg: string?): number?
	local id = tonumber(arg)
	if id and sawgrass.getPlayerName(id) then
		return id
	end
	return nil
end


sawgrass.registerCommand("car", function(source: number?, args: { string })
	local model = tonumber(args[1])
	if not model then
		reply(source, "usage: car <model> [player]")
		return
	end
	local who = if args[2] then player(args[2]) else source
	if not who then
		reply(source, if source then "no such player" else "from the console: car <model> <player>")
		return
	end
	local x, y, z = sawgrass.getPlayerPosition(who)
	if not x then
		reply(source, "player " .. who .. " is not placed yet")
		return
	end
	local request = sawgrass.spawnVehicle(model, x + 4, y, z, 0, who)
	requests[request] = who
end, { restricted = true })

sawgrass.on("vehicleSpawned", function(request: number, vehicle: number?)
	local who = requests[request]
	if not who then
		return -- another resource's request
	end
	requests[request] = nil
	if not vehicle then
		print("no vehicle for", who)
		reply(who, "the vehicle could not be spawned there")
		return
	end
	print("vehicle", vehicle, "for", who)
	local list = vehicles[who] or {}
	vehicles[who] = list
	if not table.find(list, vehicle) then
		table.insert(list, vehicle)
	end
	reply(who, "your vehicle is " .. vehicle)
	adopt()
	keepLimit(who)
end)

-- The vehicle `who` sits in, or else the nearest within DV_REACH.
local function nearVehicle(who: number): number?
	local seated = sawgrass.getPlayerVehicle(who)
	if seated then
		return seated
	end
	local x, y, z = sawgrass.getPlayerPosition(who)
	if not x then
		return nil
	end
	local best: number?, bestDistance = nil, DV_REACH
	for _, vehicle in sawgrass.getVehicles() do
		local vx, vy, vz = sawgrass.getVehiclePosition(vehicle)
		if vx then
			local d = math.sqrt((vx - x) ^ 2 + (vy - y) ^ 2 + (vz - z) ^ 2)
			if d <= bestDistance then
				best, bestDistance = vehicle, d
			end
		end
	end
	return best
end

sawgrass.registerCommand("dv", function(source: number?, args: { string })
	local vehicle: number?
	if args[1] then
		vehicle = tonumber(args[1])
	elseif source then
		vehicle = nearVehicle(source)
	end
	if not vehicle or not sawgrass.getVehicleModel(vehicle) then
		if args[1] then
			reply(source, "no such vehicle")
		else
			reply(source, if source then "no vehicle within " .. DV_REACH .. " m" else "from the console: dv <vehicle>")
		end
		return
	end
	if source and sawgrass.getVehicleOwner(vehicle) ~= source and not sawgrass.isAllowed(source, "command.dvany") then
		reply(source, "vehicle " .. vehicle .. " is not yours")
		return
	end
	remove(vehicle, "/dv", source)
end)

sawgrass.registerCommand("tp", function(source: number?, args: { string })
	local n = #args
	local who: number?, to: number? = source, nil
	local x, y, z
	if n == 3 then
		x, y, z = tonumber(args[1]), tonumber(args[2]), tonumber(args[3])
	elseif n == 4 then
		who, x, y, z = player(args[1]), tonumber(args[2]), tonumber(args[3]), tonumber(args[4])
	elseif n == 1 then
		to = player(args[1])
	elseif n == 2 then
		who, to = player(args[1]), player(args[2])
	end
	if to then
		x, y, z = sawgrass.getPlayerPosition(to)
	end
	if not who or not x or not y or not z then
		reply(source, "usage: tp <x> <y> <z> | tp <player> <x> <y> <z> | tp <player> | tp <player> <to player>")
		return
	end
	sawgrass.teleportPlayer(who, x, y, z)
	print(("tp %d to %.1f %.1f %.1f"):format(who, x, y, z))
end, { restricted = true })

sawgrass.registerCommand("kick", function(source: number?, args: { string })
	local who = player(args[1])
	if not who then
		reply(source, "usage: kick <player> [reason]")
		return
	end
	local reason = table.concat(args, " ", 2)
	if reason == "" then
		reason = "kicked by an admin"
	end
	sawgrass.kickPlayer(who, reason)
	sawgrass.emit("admin:kicked", who, source, reason)
	print("kick", who, reason)
end, { restricted = true })

sawgrass.registerCommand("weapon", function(source: number?, args: { string })
	local weapon = tonumber(args[1])
	local who = if args[3] then player(args[3]) else source
	if not weapon or not who then
		reply(source, "usage: weapon <weapon> [ammo] [player]")
		return
	end
	sawgrass.giveWeapon(who, weapon, tonumber(args[2]) or 0)
	reply(source, "gave weapon " .. weapon .. " to " .. who)
end, { restricted = true })

sawgrass.registerCommand("nametags", function(source: number?, args: { string })
	local mode = args[1]
	if args[2] then
		local who = player(args[2])
		if not who then
			reply(source, "no such player")
			return
		end
		local ok, err = pcall(sawgrass.setNameTags, if mode == "reset" then nil else mode, who)
		reply(source, if ok then "name tags of " .. who .. ": " .. tostring(mode) else tostring(err))
		return
	end
	if not mode then
		reply(source, "name tags: " .. tostring(sawgrass.getNameTags()) .. " (" .. MODES .. ")")
		return
	end
	local ok, err = pcall(sawgrass.setNameTags, mode)
	reply(source, if ok then "everyone's name tags: " .. mode else tostring(err))
end, { restricted = true })

-- The shared world every player starts in.
local WORLD = 0

-- The hour and minute of `HH:MM`, or nil.
local function timeOfDay(text: string): (number?, number?)
	local hour, minute = string.match(text, "^(%d%d?):(%d%d)$")
	local h, m = tonumber(hour), tonumber(minute)
	if h and m and h < 24 and m < 60 then
		return h, m
	end
	return nil, nil
end

-- Holds the shared world's clock at a time of day, or with nil lets the server's own clock run there again.
local function holdClock(hour: number?, minute: number?)
	local settings = sawgrass.getBucketSettings(WORLD) or {}
	settings.clock = if hour then { hour = hour, minute = minute or 0, rate = 0 } else nil
	sawgrass.setBucketSettings(WORLD, settings)
end

sawgrass.registerCommand("clock", function(source: number?, args: { string })
	local text = args[1] or ""
	if text == "off" then
		holdClock(nil, nil)
		reply(source, "the clock runs again")
		return
	end
	local hour, minute = timeOfDay(text)
	if not hour then
		reply(source, "usage: /clock <HH:MM|off>")
		return
	end
	holdClock(hour, minute)
	reply(source, "the time of day is held at " .. text)
end, { restricted = true })

do
	local text = sawgrass.getConvar("admin_clock", "")
	local hour, minute = timeOfDay(text)
	if hour then
		holdClock(hour, minute)
		print("clock held at", text)
	elseif text ~= "" then
		print("admin_clock is not a time of day (HH:MM):", text)
	end
end

sawgrass.on("playerJoin", function(who: number)
	local welcome = sawgrass.getConvar("admin_welcome", "")
	if welcome ~= "" then
		reply(who, welcome)
	end
	print("join", who, sawgrass.getPlayerGroup(who))
end)

sawgrass.on("playerRejoin", function(who: number)
	-- Back within the reconnect grace with the same id: the cars it kept stay its own but do not count against the
	-- limit of this session.
	local list = kept[who] or {}
	kept[who] = list
	for _, vehicle in vehicles[who] or {} do
		table.insert(list, vehicle)
	end
	vehicles[who] = {}
	for _, vehicle in sawgrass.getVehicles() do
		if sawgrass.getVehicleOwner(vehicle) == who and not table.find(list, vehicle) then
			table.insert(list, vehicle)
		end
	end
end)

sawgrass.on("playerLeave", function(who: number)
	-- A player who comes back gets a new id, so its old vehicles would never be reached again.
	local all = table.clone(vehicles[who] or {})
	for _, vehicle in kept[who] or {} do
		table.insert(all, vehicle)
	end
	for _, vehicle in all do
		remove(vehicle, "owner left", nil)
	end
	vehicles[who] = nil
	kept[who] = nil
end)

sawgrass.on("convarChanged", function(name: string, old: string?, new: string)
	print("convar", name, tostring(old), "->", new)
end)

sawgrass.on("onResourceStart", function(name: string)
	if name == sawgrass.resourceName then
		print("admin-basic ready, API " .. sawgrass.version.major .. "." .. sawgrass.version.minor)
	end
end)

sawgrass.on("onResourceStop", function(name: string)
	if name == sawgrass.resourceName then
		for _, lists in { vehicles, kept } do
			for _, list in lists do
				for _, vehicle in list do
					sawgrass.deleteVehicle(vehicle, "admin-basic stopped")
				end
			end
		end
	end
end)
