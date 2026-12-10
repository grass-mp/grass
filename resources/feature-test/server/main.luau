--!strict
-- feature-test: commands that call the resource API of looks (CLIENT-77), vehicle looks and sirens (CLIENT-63),
-- trunks (CLIENT-64), vehicle appearance, locks and lights (CLIENT-78), weapons and ammo (CLIENT-79) and routing
-- buckets (SRV-29), so a test server can try each one from the game. Every command acts on the player who runs it
-- and the vehicle it sits in; from the server console the player is the first argument. Numbers are the game
-- build's asset ids and keys, as the asset table names them. Start it only on test servers.
--
--   /model <model>                     your ped model (0: the server's default)
--   /wear <item> [variant]             put an item of clothing on; /unwear [item] takes one or all off
--   /looks                             what the server holds of your looks
--   /vlook <look>                      your vehicle's look (0: its model's own), e.g. a police look
--   /siren <on|off>                    your vehicle's siren
--   /trunk <item> [quantity]           put items in your vehicle's trunk; /trunkclear empties it
--   /paint <primary> [secondary]       your vehicle's colours; /plate <text>; /vmod <slot> <item>
--   /extra <extra> <on|off>            a vehicle extra
--   /lock <on|off>                     lock or unlock your vehicle
--   /lights <off|on|high>              your vehicle's lights
--   /vlooks                            what the server holds of your vehicle's appearance
--   /ammo <weapon> <rounds>            the rounds of a weapon you hold; /unarm [weapon] takes one or all
--   /weapons                           what the server holds of your weapons
--   /bucket <bucket>                   move into a routing bucket (0: the shared world)
--   /bucketclock <bucket> <hour> [weather]   a bucket's hour and weather

local function reply(source: number?, text: string)
	if source then
		sawgrass.notify(source, text)
	else
		print(text)
	end
end

-- The player a command acts on and the arguments after it: the runner, or the first argument from the console.
local function target(source: number?, args: { string }): (number?, { string })
	if source then
		return source, args
	end
	local id = tonumber(args[1])
	if id and sawgrass.getPlayerName(id) then
		return id, { table.unpack(args, 2) }
	end
	return nil, args
end

-- Registers a command for a player; `usage` is shown when `run` returns false.
local function command(name: string, usage: string, run: (who: number, args: { string }) -> (boolean, string?))
	sawgrass.registerCommand(name, function(source: number?, args: { string })
		local who, rest = target(source, args)
		if not who then
			reply(source, "from the console: " .. name .. " <player> ...")
			return
		end
		local ok, result, text = pcall(run, who, rest)
		if not ok then
			reply(source, name .. ": " .. tostring(result))
		elseif not result then
			reply(source, "usage: " .. usage)
		else
			reply(source, text or (name .. ": done"))
		end
	end)
end

-- Registers a command for the vehicle the player sits in.
local function vehicleCommand(
	name: string,
	usage: string,
	run: (vehicle: number, args: { string }) -> (boolean, string?)
)
	command(name, usage, function(who: number, args: { string }): (boolean, string?)
		local vehicle = sawgrass.getPlayerVehicle(who)
		if not vehicle then
			return true, name .. ": sit in a vehicle first"
		end
		return run(vehicle, args)
	end)
end

local function onOff(text: string?): boolean?
	if text == "on" then
		return true
	elseif text == "off" then
		return false
	end
	return nil
end

local function describe(value: any): string
	if type(value) ~= "table" then
		return tostring(value)
	end
	local parts = {}
	for k, v in value do
		table.insert(parts, tostring(k) .. "=" .. describe(v))
	end
	table.sort(parts)
	return "{" .. table.concat(parts, ", ") .. "}"
end

command("model", "model <model>", function(who, args)
	local model = tonumber(args[1])
	if not model then
		return false
	end
	sawgrass.setPlayerModel(who, model)
	return true, "model " .. model
end)

command("wear", "wear <item> [variant]", function(who, args)
	local item = tonumber(args[1])
	if not item then
		return false
	end
	sawgrass.setPlayerItem(who, item, tonumber(args[2]) or 0)
	return true, "wearing " .. item
end)

command("unwear", "unwear [item]", function(who, args)
	sawgrass.removePlayerItem(who, tonumber(args[1]))
	return true, if args[1] then "took off " .. args[1] else "took everything off"
end)

command("looks", "looks", function(who, _)
	return true, "looks: " .. describe(sawgrass.getPlayerAppearance(who))
end)

vehicleCommand("vlook", "vlook <look>", function(vehicle, args)
	local look = tonumber(args[1])
	if not look then
		return false
	end
	sawgrass.setVehicleLook(vehicle, look)
	return true, "vehicle " .. vehicle .. " look " .. look
end)

vehicleCommand("siren", "siren <on|off>", function(vehicle, args)
	local on = onOff(args[1])
	if on == nil then
		return false
	end
	sawgrass.setVehicleSiren(vehicle, on)
	return true, "siren " .. args[1]
end)

vehicleCommand("trunk", "trunk <item> [quantity]", function(vehicle, args)
	local item = tonumber(args[1])
	if not item then
		return false
	end
	sawgrass.addTrunkItem(vehicle, item, tonumber(args[2]) or 1)
	return true, "put " .. item .. " in the trunk of " .. vehicle
end)

vehicleCommand("trunkclear", "trunkclear", function(vehicle, _)
	sawgrass.clearTrunk(vehicle)
	return true, "emptied the trunk of " .. vehicle
end)

vehicleCommand("paint", "paint <primary> [secondary]", function(vehicle, args)
	local primary = tonumber(args[1])
	if not primary then
		return false
	end
	sawgrass.setVehicleColours(vehicle, primary, tonumber(args[2]) or primary)
	return true
end)

vehicleCommand("plate", "plate <text>", function(vehicle, args)
	if not args[1] then
		return false
	end
	sawgrass.setVehiclePlate(vehicle, args[1])
	return true
end)

vehicleCommand("vmod", "vmod <slot> <item>", function(vehicle, args)
	local slot, item = tonumber(args[1]), tonumber(args[2])
	if not slot or not item then
		return false
	end
	sawgrass.setVehicleMod(vehicle, slot, item)
	return true
end)

vehicleCommand("extra", "extra <extra> <on|off>", function(vehicle, args)
	local extra, on = tonumber(args[1]), onOff(args[2])
	if not extra or on == nil then
		return false
	end
	sawgrass.setVehicleExtra(vehicle, extra, on)
	return true
end)

vehicleCommand("lock", "lock <on|off>", function(vehicle, args)
	local locked = onOff(args[1])
	if locked == nil then
		return false
	end
	sawgrass.setVehicleLocked(vehicle, locked)
	return true, if locked then "locked " .. vehicle else "unlocked " .. vehicle
end)

vehicleCommand("lights", "lights <off|on|high>", function(vehicle, args)
	if args[1] ~= "off" and args[1] ~= "on" and args[1] ~= "high" then
		return false
	end
	sawgrass.setVehicleLights(vehicle, args[1])
	return true
end)

vehicleCommand("vlooks", "vlooks", function(vehicle, _)
	return true, "vehicle " .. vehicle .. ": " .. describe(sawgrass.getVehicleAppearance(vehicle))
end)

command("ammo", "ammo <weapon> <rounds>", function(who, args)
	local weapon, rounds = tonumber(args[1]), tonumber(args[2])
	if not weapon or not rounds then
		return false
	end
	sawgrass.setWeaponAmmo(who, weapon, rounds)
	return true
end)

command("unarm", "unarm [weapon]", function(who, args)
	sawgrass.removeWeapon(who, tonumber(args[1]))
	return true
end)

command("weapons", "weapons", function(who, _)
	return true, "weapons: " .. describe(sawgrass.getPlayerWeapons(who))
end)

command("bucket", "bucket <bucket>", function(who, args)
	local bucket = tonumber(args[1])
	if not bucket then
		return false
	end
	sawgrass.setPlayerBucket(who, bucket)
	return true, "bucket " .. bucket
end)

command("bucketclock", "bucketclock <bucket> <hour> [weather]", function(_, args)
	local bucket, hour = tonumber(args[1]), tonumber(args[2])
	if not bucket or not hour then
		return false
	end
	local settings = sawgrass.getBucketSettings(bucket) or {}
	settings.clock = { hour = hour, minute = 0, rate = 1 }
	if args[3] then
		settings.weather = tonumber(args[3])
	end
	sawgrass.setBucketSettings(bucket, settings)
	return true, "bucket " .. bucket .. " at " .. hour .. ":00"
end)
