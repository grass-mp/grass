--!strict
-- ui-demo: a page that opens from a command and talks to its server script (ADR 0011, task UI-5).
--
--   /ui    opens the page for the player who typed it. The page shows their name, how many players are online and
--          a board of the last notes anyone wrote, and the player writes notes on it.
--
-- The way in is FiveM's: every event the server sends with `emitClient` reaches the page as a `message` event whose
-- `data` is the event's first argument, here a table with an `action`, as `SendNUIMessage` delivers it. The way back
-- needs client scripts in FiveM (`fetch` callbacks answered by `RegisterNUICallback`); until Sawgrass has them, the
-- page sends its events with `sawgrass.emitServer` and takes the input itself with `sawgrass.setFocus`.
--
-- Client events: `ui-demo:note(text)` writes a note, `ui-demo:close()` stops the board's updates to that player.
-- Server to client: `ui-demo:open({action = "open", name, online, notes})` and `ui-demo:notes({action = "notes",
-- online, notes})`, each note `{from, text}`.

local MAX_NOTES = 8
-- Characters in a note; the wire's own limit is 256 bytes a string.
local MAX_TEXT = 120
-- Players who get the board's updates; each update is one event per viewer, sent at most once a tick.
local MAX_VIEWERS = 256

type Note = { from: string, text: string }

local notes: { Note } = {}
local viewers: { [number]: boolean } = {}
local viewerCount = 0
local changed = false

local function nameOf(player: number): string
	return sawgrass.getPlayerName(player) or ("player " .. player)
end

local function forget(player: number)
	if viewers[player] then
		viewers[player] = nil
		viewerCount -= 1
	end
end

sawgrass.registerCommand("ui", function(source: number?)
	if source == nil then
		print("ui: a player's command; the console has no page")
		return
	end
	if not viewers[source] then
		if viewerCount >= MAX_VIEWERS then
			sawgrass.notify(source, "ui: too many players have the page open, try again later")
			return
		end
		viewers[source] = true
		viewerCount += 1
	end
	sawgrass.emitClient(source, "ui-demo:open", {
		action = "open",
		name = nameOf(source),
		online = #sawgrass.getPlayers(),
		notes = notes,
	})
end)

sawgrass.registerNetEvent("ui-demo:note", { "string" }, { perSecond = 1, burst = 3 })
sawgrass.on("ui-demo:note", function(player: number, text: string)
	-- Control characters become spaces and the ends are trimmed; an empty note, a note over MAX_TEXT characters or
	-- text that is not UTF-8 is dropped.
	local clean = string.gsub(text, "%c", " ")
	clean = string.match(clean, "^%s*(.-)%s*$") or ""
	local length = utf8.len(clean)
	if clean == "" or length == nil or length > MAX_TEXT then
		return
	end
	table.insert(notes, { from = nameOf(player), text = clean })
	if #notes > MAX_NOTES then
		table.remove(notes, 1)
	end
	changed = true
end)

sawgrass.registerNetEvent("ui-demo:close", {}, { perSecond = 2, burst = 4 })
sawgrass.on("ui-demo:close", function(player: number)
	forget(player)
end)

sawgrass.on("playerLeave", forget)

sawgrass.on("tick", function()
	if not changed then
		return
	end
	changed = false
	local update = { action = "notes", online = #sawgrass.getPlayers(), notes = notes }
	for viewer in viewers do
		sawgrass.emitClient(viewer, "ui-demo:notes", update)
	end
end)
