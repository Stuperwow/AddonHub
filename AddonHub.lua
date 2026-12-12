-- AddonHub
-- One window for all your addons: what each one does, one-click buttons for its main actions,
-- and every slash command (click to run, or to drop it into the chat box if it needs a value).
-- Open it with the minimap button, /hub, or a keybind (Options > Keybindings > AddOns).

local ADDON_NAME = ...
local db

local function Print(msg) print("|cff66ccffAddonHub|r: " .. msg) end

------------------------------------------------------------------------
-- Catalog
-- actions:  { label, "/command", tooltip }       - buttons
-- commands: { "/command <value>", "what it does" } - the list; anything with <...> goes to chat
------------------------------------------------------------------------

local MINE = {
	{ name = "AltMail", blurb = "Mailbox side panel: click an alt to fill in the name, pick bag items to mass-attach, and route items to alts or your bank alt with Prep mail. Opens by itself at a mailbox.",
		actions = {
			{ "Routes", "/altmail routes", "Open the Routes window (at a mailbox)" },
			{ "List alts", "/altmail list", "Print your saved alts in chat" },
		},
		commands = {
			{ "/altmail", "Help" },
			{ "/altmail routes", "Routes window (at a mailbox)" },
			{ "/altmail list", "List saved alts" },
		},
		tips = "At the mailbox: right-click an alt to make it your bank alt. Alt-click a bag item to make a route for it.",
	},
	{ name = "AutoBoop", blurb = "Automatically /boops friendly players as you pass them.",
		actions = {
			{ "On / off", "/autoboop" }, { "Stats", "/autoboop stats" }, { "Forget booped", "/autoboop reset", "Everyone becomes boopable again" },
			{ "Close only", "/autoboop range", "Only boop people within ~10 yards (toggle)" },
			{ "Cities", "/autoboop cities", "Pause in cities and inns (toggle)" },
			{ "Dungeons", "/autoboop instances", "Pause in dungeons and raids (toggle)" },
			{ "My group", "/autoboop group", "Skip your party/raid (toggle)" },
			{ "Nameplates", "/autoboop plates", "Turn on friendly nameplates (needed to see people)" },
		},
		commands = {
			{ "/autoboop", "Turn on or off" },
			{ "/autoboop cooldown <minutes>", "How often the same player can be booped" },
			{ "/autoboop gap <seconds>", "Time between boops" },
			{ "/autoboop range", "Toggle close-range only" },
			{ "/autoboop cities", "Toggle pausing in cities and inns" },
			{ "/autoboop instances", "Toggle pausing in dungeons and raids" },
			{ "/autoboop group", "Toggle skipping your group" },
			{ "/autoboop plates", "Turn on friendly nameplates" },
			{ "/autoboop reset", "Forget who's been booped" },
			{ "/autoboop stats", "Boops delivered" },
		},
	},
	{ name = "CarrotSwap", blurb = "Puts on Carrot on a Stick when you mount and swaps your old trinket back when you dismount. Checks itself every few seconds.",
		actions = {
			{ "Turn on", "/carrot on" }, { "Turn off", "/carrot off" },
			{ "Put trinket back", "/carrot back", "Swap your saved trinket back on right now" },
			{ "Quiet", "/carrot quiet", "Turn swap messages on or off" },
			{ "Debug", "/carrot debug", "Explain each swap step in chat" },
		},
		commands = {
			{ "/carrot", "Status and help" },
			{ "/carrot on", "Turn on" },
			{ "/carrot off", "Turn off" },
			{ "/carrot slot <1 or 2>", "Which trinket slot the carrot goes in" },
			{ "/carrot item <shift-click an item>", "Use a different mount trinket" },
			{ "/carrot item reset", "Back to Carrot on a Stick" },
			{ "/carrot back", "Put your saved trinket back now" },
			{ "/carrot quiet", "Toggle chat messages" },
			{ "/carrot debug", "Toggle step-by-step debug messages" },
		},
	},
	{ name = "CCCheck", blurb = "Shows which crowd control works on an NPC - on its tooltip and as icons by your target - flags bosses, and learns which mobs are immune from your own casts.",
		actions = {
			{ "Check target", "/cccheck", "List what works on your target in chat" },
			{ "All classes", "/cccheck all", "Show every class's CC, not just yours" },
			{ "Icon strip", "/cccheck strip", "Turn the target icons on or off" },
			{ "Tooltip line", "/cccheck tooltip" },
			{ "Reset strip", "/cccheck reset" },
		},
		commands = {
			{ "/cccheck", "Check your target" },
			{ "/cccheck all", "Toggle every class's CC" },
			{ "/cccheck strip", "Toggle the target icon strip" },
			{ "/cccheck tooltip", "Toggle the tooltip line" },
			{ "/cccheck reset", "Move the strip back above the target frame" },
			{ "/cccheck forget", "Forget learned immunities" },
		},
		tips = "Shift-drag the icon strip to move it. Green = should work, blue = seen working, red = boss or seen immune.",
	},
	{ name = "CraftCooldowns", blurb = "Tracks crafting cooldowns (Mooncloth, transmutes, Salt Shaker...) on all your characters and pops up when one is ready - on whoever you're playing.",
		actions = {
			{ "Overview", "/ccd", "Every character's cooldowns" },
			{ "List in chat", "/ccd list" },
			{ "Pop-ups", "/ccd popup", "Turn ready pop-ups on or off" },
			{ "Sound", "/ccd sound" },
			{ "Test pop-up", "/ccd test" },
		},
		commands = {
			{ "/ccd", "Open the overview" },
			{ "/ccd list", "Print all cooldowns" },
			{ "/ccd popup", "Toggle pop-ups" },
			{ "/ccd sound", "Toggle sound" },
			{ "/ccd test", "Sample pop-up" },
			{ "/ccd min <hours>", "Shortest cooldown worth tracking (default 3)" },
		},
		tips = "Log into each crafter once and open their profession window - after that it tracks itself.",
	},
	{ name = "ElixirStack", blurb = "Shows which Forever flasks and elixirs stack - on item tooltips and in a planner - and learns the real rules from your own buffs.",
		actions = {
			{ "Planner", "/stack", "Tick flasks and elixirs to see if they stack" },
			{ "What it learned", "/stack learned" },
			{ "Tooltip lines", "/stack tooltip", "Turn the tooltip lines on or off" },
		},
		commands = {
			{ "/stack", "Open the planner" },
			{ "/stack <item> + <item>", "Check two items, e.g. Elixir of the Mongoose + Elixir of Greater Agility" },
			{ "/stack learned", "Conflicts learned from your buffs" },
			{ "/stack forget", "Forget what it learned" },
			{ "/stack tooltip", "Toggle tooltip lines" },
		},
		tips = "Forever: flasks stack with elixirs, no Battle/Guardian slots. Avoid two elixirs for the same stat.",
	},
	{ name = "GuildSpamFilter", blurb = "Hides guild recruitment spam from Trade chat and keeps a log of everything it hid, so you can put back anything it got wrong.",
		actions = {
			{ "Open log", "/gspam", "See what's been hidden, and change settings" },
			{ "Turn on", "/gspam on" }, { "Turn off", "/gspam off" },
			{ "Relaxed", "/gspam relaxed", "Only hide obvious recruitment" },
			{ "Normal", "/gspam normal", "The default balance" },
			{ "Strict", "/gspam strict", "Hide more" },
			{ "Show lists", "/gspam list", "Print your block and allow lists" },
		},
		commands = {
			{ "/gspam", "Open the log and settings" },
			{ "/gspam on", "Turn on" },
			{ "/gspam off", "Turn off" },
			{ "/gspam relaxed", "Only hide obvious recruitment" },
			{ "/gspam normal", "Default" },
			{ "/gspam strict", "Hide more" },
			{ "/gspam block <word or guild>", "Always hide messages containing this" },
			{ "/gspam allow <player, word or guild>", "Never hide this" },
			{ "/gspam unblock <word or guild>", "Undo a block" },
			{ "/gspam unallow <player, word or guild>", "Undo an allow" },
			{ "/gspam list", "Show block and allow lists" },
			{ "/gspam test <message>", "Score a message" },
			{ "/gspam quiet", "Toggle the first-hide notice" },
		},
		tips = "In the log: hover a message to see why it was hidden. Not spam puts it back and stops hiding that player.",
	},
	{ name = "LevelLedger", blurb = "A ledger of every level, zone and play session: time played (from /played, kept across logouts), XP and XP per hour, kills, quests, deaths, rep per faction, and gold earned and spent by source.",
		actions = {
			{ "Open ledger", "/ledger", "Sortable table with search, level filter and every character" },
			{ "Zones", "/ledger zones", "Time, XP and gold per zone" },
			{ "Sessions", "/ledger sessions", "Each play session" },
			{ "Reputation", "/ledger rep", "Rep gained and rep/hour per faction" },
			{ "Gold sources", "/ledger gold", "Where your money came from and went" },
			{ "XP/hr now", "/ledger xp", "This session's XP per hour and time to next level" },
			{ "This level", "/ledger level", "Time, XP and gold for the level you're on" },
			{ "Re-sync /played", "/ledger played", "Show /played and refresh the level timer" },
		},
		commands = {
			{ "/ledger", "Open or close the ledger" },
			{ "/ledger levels | zones | sessions | rep | gold", "Open straight to a view" },
			{ "/ledger xp", "XP/hr this session and time to next level" },
			{ "/ledger level", "Current level so far" },
			{ "/ledger played", "Show /played and re-sync" },
		},
		tips = "Click a column header to sort. Click a level for its full breakdown. Share posts a summary to party or guild.",
	},
	{ name = "PocketTimer", blurb = "Countdown timers on your screen. Type \"5m Food\" and press Enter; you get an alert when it's done.",
		actions = {
			{ "Show / hide", "/timer" }, { "Clear all", "/timer clear" }, { "Lock", "/timer lock", "Lock or unlock moving" },
			{ "Reset spot", "/timer reset" }, { "Stack up/down", "/timer up" }, { "Sound", "/timer sound", "Toggle the sound" },
			{ "Big alert", "/timer rw", "Toggle the on-screen alert" },
		},
		commands = {
			{ "/timer", "Show or hide" },
			{ "/timer <time> <label>", "Start a timer, e.g. /timer 5m Food or /timer 1h30m Buff" },
			{ "/timer clear", "Clear all timers" },
			{ "/timer lock", "Lock or unlock" },
			{ "/timer reset", "Reset position" },
			{ "/timer scale <0.5-3>", "Resize" },
			{ "/timer up", "Bars stack up or down" },
			{ "/timer sound", "Toggle sound" },
			{ "/timer rw", "Toggle on-screen alert" },
		},
		tips = "On a bar: left-click to pause or resume, right-click to cancel.",
	},
	{ name = "QuestBags", blurb = "Finds quest items in your bags and tells you which ones are safe to delete because their quests are done.",
		actions = {
			{ "Open list", "/qb" }, { "Unhide all", "/qb unhide", "Show items you hid again" },
			{ "Tooltip line", "/qb tooltip", "Toggle the tooltip line" }, { "Chat notices", "/qb announce", "Toggle chat notices" },
		},
		commands = {
			{ "/qb", "Open the list" },
			{ "/qb unhide", "Show hidden items again" },
			{ "/qb tooltip", "Toggle the tooltip line" },
			{ "/qb announce", "Toggle chat notices" },
		},
	},
	{ name = "QuickMacros", blurb = "Make character macros in a click: pick a spell, pick a template (heal on mouseover, attack + /startattack, interrupt...), and create it - straight onto your cursor if you like.",
		actions = {
			{ "Open", "/qm" },
		},
		commands = {
			{ "/qm", "Open the macro maker" },
			{ "/qm stance <spell>", "Warriors: swap to the right stance, then cast" },
			{ "/qm heal <spell>", "Mouseover / target / self heal macro" },
			{ "/qm attack <spell>", "Cast + /startattack macro" },
			{ "/qm mouseattack <spell>", "Mouseover enemy, else target" },
			{ "/qm interrupt <spell>", "/stopcasting first" },
			{ "/qm self <spell>", "Always on yourself" },
			{ "/qm plain <spell>", "Just /cast" },
		},
		tips = "Create & put on cursor saves the macro and picks it up - click an action bar slot to place it. Warriors get stance-swap macros and Charge/Intercept, Bash/Pummel combos.",
	},
	{ name = "QuickTarget", blurb = "Type a name into a box, then click or keybind to target it, put a raid marker on it, and ping it.",
		actions = {
			{ "Show / hide", "/qt" }, { "Make macro", "/qt macro", "Create or refresh the QuickTarget macro" }, { "Help", "/qt help" },
		},
		commands = {
			{ "/qt", "Show or hide the window" },
			{ "/qt <name>", "Set the name (use ; for several)" },
			{ "/qt mark <0-8>", "Raid marker (8 = skull, 0 = none)" },
			{ "/qt ping <type>", "none, attack, warning, assist, onmyway or ping" },
			{ "/qt macro", "Create or refresh the macro" },
		},
	},
	{ name = "ScrollReader", class = "MAGE", blurb = "One button that casts Comprehend Scroll on the next unread mage scroll in your bags. Click (or tap its keybind) once per scroll.",
		actions = {
			{ "On / off", "/scrolls" }, { "Always show", "/scrolls always", "Keep the button visible even with no scrolls" },
			{ "List scrolls", "/scrolls list" }, { "Reset spot", "/scrolls reset" },
			{ "Macro mode", "/scrolls macro", "Use if clicking starts the cast but doesn't pick the scroll" },
		},
		commands = {
			{ "/scrolls", "Turn the button on or off" },
			{ "/scrolls always", "Always show the button" },
			{ "/scrolls list", "List unread scrolls" },
			{ "/scrolls scale <0.5-2.5>", "Resize" },
			{ "/scrolls reset", "Reset position" },
			{ "/scrolls macro", "Toggle macro mode" },
		},
		tips = "Bind a key in Options > Keybindings > AddOns > ScrollReader and tap it through your scrolls. Shift-drag the button to move it.",
	},
	{ name = "SleepingBagTimer", blurb = "Countdown for the sleeping bag's Well Rested buff, a \"stay in bed\" banner until 3/3 stacks, and warnings before it runs out.",
		actions = {
			{ "Show / hide", "/sbt" }, { "Test warning", "/sbt test" }, { "Lock", "/sbt lock", "Lock or unlock moving" },
			{ "Reset spot", "/sbt reset" }, { "Sound", "/sbt sound", "Toggle the sound" },
			{ "Big warning", "/sbt rw", "Toggle the on-screen warning" }, { "Nap banner", "/sbt nap", "Toggle the stay-in-bed banner" },
		},
		commands = {
			{ "/sbt", "Show or hide" },
			{ "/sbt warn <minutes>", "Early warning time (0 turns it off)" },
			{ "/sbt scale <0.5-3>", "Resize" },
			{ "/sbt lock", "Lock or unlock" },
			{ "/sbt reset", "Reset position" },
			{ "/sbt sound", "Toggle sound" },
			{ "/sbt rw", "Toggle on-screen warning" },
			{ "/sbt nap", "Toggle the stay-in-bed banner" },
			{ "/sbt buff <name>", "Watch a different buff" },
			{ "/sbt test", "Preview the warning" },
		},
		tips = "Click the icon to use your sleeping bag.",
	},
	{ name = "StuperCheck", blurb = "Price checks from your Auctionator scans. Type !SC or !PC <item> in guild, party, raid or a whisper to post the price there, or /sc <item> to check privately.",
		actions = {
			{ "Price check...", "/sc <item>", "Type an item name (or shift-click a link) to check its price privately" },
			{ "Last AH scan", "/sc scan", "When you last ran a full auction house scan" },
			{ "Settings", "/sc", "Show help and the current settings" },
			{ "Index status", "/sc status", "How many scanned items are indexed by name" },
		},
		commands = {
			{ "!SC <item>  or  !PC <item>", "In guild, party, raid or a whisper: posts the price there" },
			{ "/sc <item>", "Private price check" },
			{ "!SC scan  /  /sc scan", "When the AH was last fully scanned" },
			{ "/sc stale <hours>", "When prices count as out of date (default 24)" },
			{ "/sc scaninfo always|stale|off", "Show the last-scan note on answers" },
			{ "/sc others", "Toggle answering other people's !SC" },
			{ "/sc private", "Toggle private mode (answers only shown to you)" },
			{ "/sc on | off", "Turn !SC in chat on or off" },
			{ "/sc reindex", "Rebuild the item name index" },
		},
		tips = "Answers include an item link and when the AH was last scanned. Works with partial names, item links and random-enchant gear (\"Forest Buckler of the Bear\"). Needs Auctionator.",
	},
	{ name = "StuperTranslate", blurb = "Rough English translations under Spanish chat messages, a window to copy them into Google Translate, and /es to reply in Spanish.",
		actions = {
			{ "Translator window", "/tr", "Recent Spanish messages with Copy buttons, and a box to translate either way" },
			{ "Translate...", "/tr <text>", "Translate Spanish to English (or English to Spanish), just for you" },
			{ "Reply in Spanish...", "/es <english>", "Post a Spanish version to your group (/say when solo)" },
			{ "Copy last message", "/tr copy", "Copy the last Spanish message to paste into a full translator" },
		},
		commands = {
			{ "/tr", "Open the Translator window" },
			{ "/tr <text>", "Private translation, either direction" },
			{ "/es <english>", "Post Spanish to instance, raid or party (/say when solo)" },
			{ "/esg <english>", "Post Spanish to guild" },
			{ "/esp <english>", "Preview the Spanish without sending" },
			{ "/tr on | off", "Translations under chat messages" },
			{ "/tr channels", "Also translate General/Trade/LFG (off by default)" },
			{ "/tr mine", "Also translate your own messages" },
			{ "/tr copy", "Copy the last Spanish message" },
		},
		tips = "Uses a built-in gamer-Spanish dictionary (no internet in WoW), so translations are rough but quick. Slang like q, xq, tmb, porfa and jaja is understood. Use Copy for anything it gets wrong.",
	},
	{ name = "TotemSets", class = "SHAMAN", blurb = "Shows all three totem sets at once. Left-click to drop, right-click a totem to swap it.",
		actions = {
			{ "Show / hide", "/tsets" }, { "Move", "/tsets move", "Turn the bar into a drag handle" },
			{ "Lock", "/tsets lock" }, { "Reset spot", "/tsets reset" }, { "All rows", "/tsets all", "Show sets you haven't learned yet too" },
		},
		commands = {
			{ "/tsets", "Show or hide" },
			{ "/tsets move", "Move mode" },
			{ "/tsets lock", "Lock or unlock" },
			{ "/tsets scale <0.5-2.5>", "Resize" },
			{ "/tsets reset", "Reset position and size" },
			{ "/tsets all", "Toggle rows for unlearned sets" },
		},
	},
	{ name = "WowheadLookup", blurb = "A little Wowhead window: type or shift-click something to get its Wowhead link ready to copy.",
		actions = {
			{ "Open", "/wh" }, { "Clear history", "/wh clear" },
		},
		commands = {
			{ "/wh", "Show or hide the window" },
			{ "/wh <search or shift-click>", "Get a Wowhead link" },
			{ "/wh base <url>", "Change the site address" },
			{ "/wh base reset", "Back to the Forever site" },
			{ "/wh clear", "Clear history" },
		},
	},
	{ name = "ZoneNotes", blurb = "Reminder notes that pop up when you walk into a zone, a city with an Auction House, or an inn.",
		actions = {
			{ "Open notes", "/zn" }, { "Show here", "/zn test", "Show the notes for where you're standing" },
			{ "List", "/zn list" }, { "Sound", "/zn sound", "Toggle the sound" },
		},
		commands = {
			{ "/zn", "Open the notes window" },
			{ "/zn city <note>", "Quick note for any Auction House city" },
			{ "/zn inn <note>", "Quick note for any inn" },
			{ "/zn here <note>", "Quick note for this zone" },
			{ "/zn test", "Show notes for where you are" },
			{ "/zn list", "List notes in chat" },
			{ "/zn sound", "Toggle sound" },
		},
	},
}

-- Other addons you have, with the commands they register.
local OTHERS = {
	{ name = "AtlasLootClassic", label = "AtlasLoot", actions = { { "Open", "/atlasloot" } }, commands = { { "/atlasloot", "Open AtlasLoot" } } },
	{ name = "Auctionator", label = "Auctionator", actions = { { "/atr", "/atr", "Auctionator commands" } }, commands = { { "/atr", "Auctionator commands" } } },
	{ name = "AutoBiographer", label = "AutoBiographer", actions = { { "Open", "/autobiographer" } }, commands = { { "/autobiographer", "Open AutoBiographer" }, { "/abnote <text>", "Add a note" }, { "/abtask <text>", "Add a task" } } },
	{ name = "BugSack", label = "BugSack", actions = { { "Open", "/bugsack" } }, commands = { { "/bugsack", "Show caught Lua errors" } } },
	{ name = "DisenchantBuddy", label = "Disenchant Buddy", actions = { { "/debuddy", "/debuddy" } }, commands = { { "/debuddy", "Disenchant Buddy commands" } } },
	{ name = "FishFry", label = "FishFry" },
	{ name = "ForeverDungeonJournal", label = "DungeonJournal", actions = { { "Open", "/dj" } }, commands = { { "/dj", "Open the dungeon journal" } } },
	{ name = "ForeverLootSparkles", label = "Forever Loot Sparkles" },
	{ name = "ForeverQuestTint", label = "Forever Quest Tint", actions = { { "/fqt", "/fqt" } }, commands = { { "/fqt", "Forever Quest Tint commands" } } },
	{ name = "LayerSwap", label = "LayerSwap" },
	{ name = "Leatrix_Maps", label = "Leatrix Maps", actions = { { "Open", "/ltm" } }, commands = { { "/ltm", "Open Leatrix Maps settings" } } },
	{ name = "Leatrix_Plus", label = "Leatrix Plus", actions = { { "Open", "/ltp" } }, commands = { { "/ltp", "Open Leatrix Plus" } } },
	{ name = "Manners", label = "Manners", actions = { { "/manners", "/manners" } }, commands = { { "/manners", "Manners commands" } } },
	{ name = "OlympusMute", label = "OlympusMute", actions = { { "/omute", "/omute" } }, commands = { { "/omute", "OlympusMute commands" } } },
	{ name = "OpenMap", label = "OpenMap", actions = { { "/openmap", "/openmap" } }, commands = { { "/openmap", "OpenMap commands" } } },
	{ name = "Questie", label = "Questie", actions = { { "Options", "/questie" } }, commands = { { "/questie", "Open Questie options" } } },
	{ name = "RareScanner", label = "RareScanner" },
	{ name = "Syndicator", label = "Syndicator", actions = { { "/syn", "/syn" } }, commands = { { "/syn", "Syndicator commands" } } },
	{ name = "TomTom", label = "TomTom", actions = { { "Options", "/tomtom" }, { "Closest waypoint", "/cway" } }, commands = { { "/tomtom", "TomTom options" }, { "/way <x> <y> <note>", "Add a waypoint" }, { "/cway", "Point at the closest waypoint" } } },
	{ name = "UltimateMouseCursor", label = "Ultimate Mouse Cursor", actions = { { "Options", "/umc" } }, commands = { { "/umc", "Cursor settings" } } },
}

------------------------------------------------------------------------
-- Helpers
------------------------------------------------------------------------

local function IsLoaded(name)
	if C_AddOns and C_AddOns.IsAddOnLoaded then return C_AddOns.IsAddOnLoaded(name) end
	return IsAddOnLoaded and IsAddOnLoaded(name)
end

local function Meta(name, field)
	local f = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
	if not f then return nil end
	local ok, v = pcall(f, name, field)
	return ok and v or nil
end

local function Clean(s)
	if not s then return s end
	return (s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", ""):gsub("^%s+", ""):gsub("%s+$", ""))
end

local function IconFor(entry)
	return Meta(entry.name, "IconTexture") or "Interface\\Icons\\INV_Misc_QuestionMark"
end

local function TitleFor(entry)
	return entry.label or Clean(Meta(entry.name, "Title")) or entry.name
end

-- Find and run a slash command the same way typing it in chat would.
local function FindSlash(cmd)
	cmd = cmd:lower()
	for key, fn in pairs(SlashCmdList) do
		local i = 1
		while true do
			local v = _G["SLASH_" .. key .. i]
			if not v then break end
			if type(v) == "string" and v:lower() == cmd then return fn end
			i = i + 1
		end
	end
end

local function OpenChat(text)
	local open = (ChatFrameUtil and ChatFrameUtil.OpenChat) or ChatFrame_OpenChat
	if open then open(text) else Print("type: " .. text) end
end

local function RunSlash(line)
	local cmd, rest = line:match("^(/%S+)%s*(.-)$")
	if not cmd then return end
	local fn = FindSlash(cmd)
	if fn then
		local ok, err = pcall(fn, rest or "", (ChatFrame1 and ChatFrame1.editBox) or ChatFrame1EditBox)
		if not ok then Print("that command hit an error: " .. tostring(err)) end
	else
		-- Not something we can call directly (or the addon isn't ready) - put it in the chat box.
		OpenChat(line)
	end
end

-- Commands that need a value go to the chat box with everything up to the first <...>.
local function UseCommand(line)
	local before = line:match("^(.-)%s*<")
	if before then
		OpenChat(before .. " ")
	else
		RunSlash(line)
	end
end

local function Visible(entry)
	if not IsLoaded(entry.name) then return false end
	if entry.class then
		local _, class = UnitClass("player")
		if class ~= entry.class then return false end
	end
	return true
end

------------------------------------------------------------------------
-- Window
------------------------------------------------------------------------

local W, H, LIST_W = 620, 470, 190
local frame, listChild, listRows, detail
local selected

local function Button(parent, text, w, onClick)
	local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
	b:SetSize(w, 22)
	b:SetText(text)
	b:SetScript("OnClick", onClick)
	return b
end

local ShowDetail -- forward

local function ListRow(i)
	local r = listRows[i]
	if r then return r end
	r = CreateFrame("Button", nil, listChild)
	r:SetSize(LIST_W - 26, 24)
	r.icon = r:CreateTexture(nil, "ARTWORK")
	r.icon:SetSize(20, 20)
	r.icon:SetPoint("LEFT", 4, 0)
	r.text = r:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	r.text:SetPoint("LEFT", r.icon, "RIGHT", 6, 0)
	r.text:SetPoint("RIGHT", -2, 0)
	r.text:SetJustifyH("LEFT")
	r.text:SetWordWrap(false)
	r.sel = r:CreateTexture(nil, "BACKGROUND")
	r.sel:SetAllPoints()
	r.sel:SetColorTexture(0.2, 0.5, 1, 0.3)
	r:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
	r:SetScript("OnClick", function(self) if self.entry then ShowDetail(self.entry) end end)
	listRows[i] = r
	return r
end

local function RefreshList()
	local i, y = 0, 0
	local first
	local function Header(text)
		i = i + 1
		local r = ListRow(i)
		r.entry = nil
		r.icon:Hide()
		r.text:SetFontObject("GameFontNormal")
		r.text:SetText(text)
		r.sel:Hide()
		r:EnableMouse(false)
		r:ClearAllPoints()
		r:SetPoint("TOPLEFT", 0, -y)
		r:Show()
		y = y + 24
	end
	local function Entry(e)
		i = i + 1
		local r = ListRow(i)
		r.entry = e
		r.icon:SetTexture(IconFor(e))
		r.icon:Show()
		r.text:SetFontObject("GameFontHighlight")
		r.text:SetText(TitleFor(e))
		r.sel:SetShown(selected == e)
		r:EnableMouse(true)
		r:ClearAllPoints()
		r:SetPoint("TOPLEFT", 0, -y)
		r:Show()
		y = y + 24
		first = first or e
	end
	Header("My addons")
	for _, e in ipairs(MINE) do if Visible(e) then Entry(e) end end
	local any = false
	for _, e in ipairs(OTHERS) do
		if Visible(e) then
			if not any then y = y + 6; Header("Other addons"); any = true end
			Entry(e)
		end
	end
	for k = i + 1, #listRows do listRows[k]:Hide() end
	listChild:SetHeight(math.max(1, y))
	return first
end

local function CreateDetail()
	detail = CreateFrame("Frame", nil, frame)
	detail:SetPoint("TOPLEFT", frame, "TOPLEFT", LIST_W + 22, -30)
	detail:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -12, 12)

	detail.icon = detail:CreateTexture(nil, "ARTWORK")
	detail.icon:SetSize(44, 44)
	detail.icon:SetPoint("TOPLEFT", 4, -4)
	detail.title = detail:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
	detail.title:SetPoint("TOPLEFT", detail.icon, "TOPRIGHT", 10, -2)
	detail.title:SetPoint("RIGHT", -6, 0)
	detail.title:SetJustifyH("LEFT")
	detail.version = detail:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
	detail.version:SetPoint("TOPLEFT", detail.title, "BOTTOMLEFT", 0, -4)
	detail.blurb = detail:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	detail.blurb:SetPoint("TOPLEFT", detail.icon, "BOTTOMLEFT", 0, -10)
	detail.blurb:SetPoint("RIGHT", -6, 0)
	detail.blurb:SetJustifyH("LEFT")
	detail.blurb:SetSpacing(2)

	detail.actionsHead = detail:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	detail.actionsHead:SetText("Quick actions")
	detail.actionButtons = {}

	detail.cmdHead = detail:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	detail.cmdHead:SetText("Commands  |cff888888(click to run - ones with <...> open in chat for you to finish)|r")

	local sf = CreateFrame("ScrollFrame", "AddonHubCmdScroll", detail, "UIPanelScrollFrameTemplate")
	sf:SetPoint("TOPLEFT", detail.cmdHead, "BOTTOMLEFT", 0, -6)
	sf:SetPoint("BOTTOMRIGHT", detail, "BOTTOMRIGHT", -24, 24)
	detail.cmdScroll = sf
	detail.cmdChild = CreateFrame("Frame", nil, sf)
	detail.cmdChild:SetSize(W - LIST_W - 70, 1)
	sf:SetScrollChild(detail.cmdChild)
	detail.cmdRows = {}

	detail.tips = detail:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
	detail.tips:SetPoint("BOTTOMLEFT", 2, 4)
	detail.tips:SetPoint("RIGHT", -6, 0)
	detail.tips:SetJustifyH("LEFT")
end

local function CmdRow(i)
	local r = detail.cmdRows[i]
	if r then return r end
	r = CreateFrame("Button", nil, detail.cmdChild)
	r:SetSize(W - LIST_W - 70, 20)
	r:SetPoint("TOPLEFT", 0, -(i - 1) * 21)
	r.bg = r:CreateTexture(nil, "BACKGROUND")
	r.bg:SetAllPoints()
	r.bg:SetColorTexture(1, 1, 1, i % 2 == 0 and 0.03 or 0.07)
	r:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
	r.cmd = r:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	r.cmd:SetPoint("LEFT", 6, 0)
	r.cmd:SetWidth(190)
	r.cmd:SetJustifyH("LEFT")
	r.cmd:SetWordWrap(false)
	r.desc = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	r.desc:SetPoint("LEFT", r.cmd, "RIGHT", 8, 0)
	r.desc:SetPoint("RIGHT", -4, 0)
	r.desc:SetJustifyH("LEFT")
	r.desc:SetWordWrap(false)
	r:SetScript("OnClick", function(self) UseCommand(self.line) end)
	r:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:SetText(self.line, 1, 0.82, 0)
		GameTooltip:AddLine(self.descText, 1, 1, 1, true)
		GameTooltip:AddLine(self.line:find("<") and "Click: put it in the chat box to finish" or "Click: run it", 0.6, 0.6, 0.6)
		GameTooltip:Show()
	end)
	r:SetScript("OnLeave", GameTooltip_Hide)
	detail.cmdRows[i] = r
	return r
end

ShowDetail = function(e)
	selected = e
	if db then db.last = e.name end
	for _, r in ipairs(listRows) do r.sel:SetShown(r.entry ~= nil and r.entry == e) end
	detail.icon:SetTexture(IconFor(e))
	detail.title:SetText(TitleFor(e))
	local v = Meta(e.name, "Version")
	detail.version:SetText(v and ("Version " .. Clean(v)) or "")
	detail.blurb:SetText(e.blurb or Clean(Meta(e.name, "Notes")) or "")

	-- Action buttons, 3 per row
	local acts = e.actions or {}
	local y0 = -(4 + 44 + 10 + detail.blurb:GetStringHeight() + 14)
	detail.actionsHead:ClearAllPoints()
	detail.actionsHead:SetPoint("TOPLEFT", detail, "TOPLEFT", 2, y0)
	detail.actionsHead:SetShown(#acts > 0)
	local bw = math.floor((W - LIST_W - 50 - 2 * 6) / 3)
	for i, a in ipairs(acts) do
		local b = detail.actionButtons[i]
		if not b then
			b = Button(detail, "", bw, function(self) RunSlash(self.cmd) end)
			b:SetScript("OnEnter", function(self)
				GameTooltip:SetOwner(self, "ANCHOR_TOP")
				GameTooltip:SetText(self.tip or self:GetText(), 1, 1, 1, 1, true)
				GameTooltip:AddLine(self.cmd, 1, 0.82, 0)
				GameTooltip:Show()
			end)
			b:SetScript("OnLeave", GameTooltip_Hide)
			detail.actionButtons[i] = b
		end
		b:SetText(a[1])
		b.cmd, b.tip = a[2], a[3]
		local row, col = math.floor((i - 1) / 3), (i - 1) % 3
		b:ClearAllPoints()
		b:SetPoint("TOPLEFT", detail.actionsHead, "BOTTOMLEFT", col * (bw + 6), -6 - row * 26)
		b:Show()
	end
	for i = #acts + 1, #detail.actionButtons do detail.actionButtons[i]:Hide() end
	local rows = math.ceil(#acts / 3)

	-- Commands list
	local cmds = e.commands or {}
	detail.cmdHead:ClearAllPoints()
	if #acts > 0 then
		detail.cmdHead:SetPoint("TOPLEFT", detail.actionsHead, "BOTTOMLEFT", 0, -6 - rows * 26 - 10)
	else
		detail.cmdHead:SetPoint("TOPLEFT", detail, "TOPLEFT", 2, y0)
	end
	detail.cmdHead:SetShown(#cmds > 0)
	detail.cmdScroll:SetShown(#cmds > 0)
	for i, c in ipairs(cmds) do
		local r = CmdRow(i)
		r.line, r.descText = c[1], c[2]
		r.cmd:SetText(c[1])
		r.desc:SetText(c[2])
		r:Show()
	end
	for i = #cmds + 1, #detail.cmdRows do detail.cmdRows[i]:Hide() end
	detail.cmdChild:SetHeight(math.max(1, #cmds * 21))
	detail.cmdScroll:SetVerticalScroll(0)

	local tips = e.tips
	if #cmds == 0 and #acts == 0 then
		tips = "This addon doesn't have any slash commands. It works on its own, or through its own buttons and settings."
	end
	detail.tips:SetText(tips or "")
end

local function CreateFrameUI()
	frame = CreateFrame("Frame", "AddonHubFrame", UIParent, "BasicFrameTemplateWithInset")
	frame:SetSize(W, H)
	frame:SetFrameStrata("HIGH")
	frame:SetClampedToScreen(true)
	frame:SetMovable(true)
	frame:EnableMouse(true)
	frame:RegisterForDrag("LeftButton")
	frame:SetScript("OnDragStart", frame.StartMoving)
	frame:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		local p, _, rp, x, y = self:GetPoint()
		db.pos = { p, rp, x, y }
	end)
	local p = db.pos
	if p then frame:SetPoint(p[1], UIParent, p[2], p[3], p[4]) else frame:SetPoint("CENTER") end
	if frame.TitleText then frame.TitleText:SetText("AddonHub") end
	tinsert(UISpecialFrames, "AddonHubFrame")

	local sf = CreateFrame("ScrollFrame", "AddonHubListScroll", frame, "UIPanelScrollFrameTemplate")
	sf:SetPoint("TOPLEFT", 10, -30)
	sf:SetSize(LIST_W - 4, H - 44)
	listChild = CreateFrame("Frame", nil, sf)
	listChild:SetSize(LIST_W - 26, 1)
	sf:SetScrollChild(listChild)
	listRows = {}

	local divider = frame:CreateTexture(nil, "ARTWORK")
	divider:SetColorTexture(0.6, 0.5, 0.2, 0.5)
	divider:SetWidth(1)
	divider:SetPoint("TOPLEFT", frame, "TOPLEFT", LIST_W + 14, -30)
	divider:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", LIST_W + 14, 12)

	CreateDetail()
	frame:SetScript("OnShow", function()
		local first = RefreshList()
		local want
		for _, e in ipairs(MINE) do if e.name == db.last and Visible(e) then want = e end end
		for _, e in ipairs(OTHERS) do if e.name == db.last and Visible(e) then want = e end end
		want = want or (selected and Visible(selected) and selected) or first
		if want then ShowDetail(want) end
	end)
	frame:Hide()
end

function AddonHub_Toggle()
	if not db then return end
	if not frame then CreateFrameUI() end
	frame:SetShown(not frame:IsShown())
end

-- Addon compartment (the addons menu by the minimap, if the client has one)
function AddonHub_OnAddonCompartmentClick() AddonHub_Toggle() end

BINDING_HEADER_ADDONHUB = "AddonHub"
BINDING_NAME_ADDONHUB_TOGGLE = "Open / close AddonHub"

------------------------------------------------------------------------
-- Minimap button
------------------------------------------------------------------------

local mini

local function PlaceMini()
	local angle = math.rad(db.minimapAngle or 200)
	local r = (Minimap:GetWidth() / 2) + 6
	mini:ClearAllPoints()
	mini:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * r, math.sin(angle) * r)
end

local function CreateMini()
	mini = CreateFrame("Button", "AddonHubMinimapButton", Minimap)
	mini:SetSize(31, 31)
	mini:SetFrameStrata("MEDIUM")
	mini:SetFrameLevel(8)
	mini:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	mini:RegisterForDrag("LeftButton")
	mini:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
	local bg = mini:CreateTexture(nil, "BACKGROUND")
	bg:SetSize(20, 20)
	bg:SetPoint("TOPLEFT", 7, -5)
	bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
	local icon = mini:CreateTexture(nil, "ARTWORK")
	icon:SetSize(18, 18)
	icon:SetPoint("TOPLEFT", 7, -6)
	icon:SetTexture("Interface\\AddOns\\AddonHub\\AddonHub.tga")
	local border = mini:CreateTexture(nil, "OVERLAY")
	border:SetSize(53, 53)
	border:SetPoint("TOPLEFT")
	border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
	mini:SetScript("OnClick", function(_, button)
		if button == "RightButton" then
			Print("drag the button to move it around the minimap. /hub minimap hides it.")
		else
			AddonHub_Toggle()
		end
	end)
	mini:SetScript("OnDragStart", function(self)
		self:SetScript("OnUpdate", function()
			local mx, my = Minimap:GetCenter()
			local cx, cy = GetCursorPosition()
			local scale = Minimap:GetEffectiveScale()
			db.minimapAngle = math.deg(math.atan2(cy / scale - my, cx / scale - mx))
			PlaceMini()
		end)
	end)
	mini:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
	mini:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		GameTooltip:SetText("AddonHub")
		GameTooltip:AddLine("Click: open your addons", 1, 1, 1)
		GameTooltip:AddLine("Drag: move this button", 0.7, 0.7, 0.7)
		GameTooltip:Show()
	end)
	mini:SetScript("OnLeave", GameTooltip_Hide)
	PlaceMini()
	mini:SetShown(not db.hideMinimap)
end

------------------------------------------------------------------------
-- Events & slash
------------------------------------------------------------------------

local ev = CreateFrame("Frame")
ev:RegisterEvent("ADDON_LOADED")
ev:SetScript("OnEvent", function(self, event, name)
	if name ~= ADDON_NAME then return end
	AddonHubDB = AddonHubDB or {}
	db = AddonHubDB
	CreateMini()
	self:UnregisterEvent("ADDON_LOADED")
end)

SLASH_ADDONHUB1 = "/hub"
SLASH_ADDONHUB2 = "/addonhub"
SlashCmdList.ADDONHUB = function(msg)
	msg = strtrim(msg or ""):lower()
	if msg == "minimap" then
		db.hideMinimap = not db.hideMinimap
		mini:SetShown(not db.hideMinimap)
		Print(db.hideMinimap and "minimap button hidden. /hub minimap brings it back." or "minimap button shown.")
	elseif msg == "help" then
		Print("/hub - open or close   /hub minimap - show or hide the minimap button")
	else
		AddonHub_Toggle()
	end
end
