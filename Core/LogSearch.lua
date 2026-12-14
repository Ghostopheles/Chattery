local ChatLog = Chattery.ChatLog;

local ENTRY_FIELD = ChatLog.EntryField;
local CHAT_TYPE = ChatLog.ChatType;

local SECONDS_PER_DAY = 86400;

------------

---@param text string
---@return string
local function NormalizeText(text)
	text = text:gsub("|c%x%x%x%x%x%x%x%x", "");
	text = text:gsub("|cn.-:", "");
	text = text:gsub("|r", "");
	text = text:gsub("|H.-|h(.-)|h", "%1");
	return text:lower();
end

---@param name string?
---@param needle string
---@return boolean
local function StartsWith(name, needle)
	return name ~= nil and name:lower():sub(1, #needle) == needle;
end

---@param character ChatteryChatLogCharacter
---@param needle string
---@return boolean
local function CharacterMatches(character, needle)
	if StartsWith(character.Name, needle) or StartsWith(character.BattleTag, needle) then
		return true;
	end

	if character.RealmOrSurname and StartsWith(character.Name .. "-" .. character.RealmOrSurname, needle) then
		return true;
	end

	if character.RPName and StartsWith(NormalizeText(character.RPName), needle) then
		return true;
	end

	for _, pastName in ipairs(character.PastNames or {}) do
		if StartsWith(pastName, needle) then
			return true;
		end
	end

	return false;
end

---@param needle string
---@return table<number, boolean>?
---@return string? err
local function ResolveCharacterSet(needle)
	if needle == "@me" then
		local current = ChatLog.GetCurrentCharacter();
		if not current then
			return nil, "No current character";
		end
		return { [current] = true };
	end

	local set = {};
	for index, character in ipairs(ChatLog.GetCharacters()) do
		if CharacterMatches(character, needle) then
			set[index] = true;
		end
	end
	return set;
end

---@param needle string
---@return table<number, boolean>
local function ResolveChannelSet(needle)
	local set = {};
	for index, channel in ipairs(ChatLog.GetChannels()) do
		if StartsWith(channel, needle) then
			set[index] = true;
		end
	end
	return set;
end

---@class ChatteryLogSearchDayRange
---@field Start number
---@field End number exclusive

---@param value string
---@return ChatteryLogSearchDayRange?
---@return string? err
local function ResolveDay(value)
	local start;
	if value == "today" or value == "yesterday" then
		local day = date("*t", value == "today" and time() or time() - SECONDS_PER_DAY);
		start = time({ year = day.year, month = day.month, day = day.day, hour = 0 });
	else
		local year, month, dayOfMonth = value:match("^(%d%d%d%d)%-(%d%d?)%-(%d%d?)$");
		if year then
			start = time({ year = year, month = month, day = dayOfMonth, hour = 0 });
		end
	end

	if not start then
		return nil, format("Invalid date '%s' (use YYYY-MM-DD, today, yesterday)", value);
	end

	-- time() normalizes day + 1 across month/year boundaries and DST
	local day = date("*t", start);
	return {
		Start = start,
		End = time({ year = day.year, month = day.month, day = day.day + 1, hour = 0 }),
	};
end

------------

---@class ChatteryLogSearchContext
---@field Owner number?

---@class ChatteryLogSearchFilter
---@field Cost number lower runs first
---@field Resolve fun(value: string): any?, string?
---@field Match fun(entry: table, resolved: any, context: ChatteryLogSearchContext): boolean
---@field Options table<string, any>? fixed values the filter accepts, used for autocomplete

---@param field ChatteryChatLogEntryField
---@param resolve fun(value: string): table<number, boolean>
---@return ChatteryLogSearchFilter
local function CreateFieldSetFilter(field, resolve)
	return {
		Cost = 1,
		Resolve = resolve,
		Match = function(entry, set)
			return set[entry[field]] == true;
		end,
	};
end

---@param label string
---@param options table<string, any>
---@param match fun(entry: table, resolved: any, context: ChatteryLogSearchContext): boolean
---@param cost number?
---@return ChatteryLogSearchFilter
local function CreateOptionFilter(label, options, match, cost)
	return {
		Cost = cost or 1,
		Options = options,
		Resolve = function(value)
			local resolved = options[value];
			if resolved == nil then
				return nil, format("Unknown %s '%s'", label, value);
			end
			return resolved;
		end,
		Match = match,
	};
end

---@param match fun(timestamp: number, range: ChatteryLogSearchDayRange): boolean
---@return ChatteryLogSearchFilter
local function CreateDayFilter(match)
	return {
		Cost = 0,
		Resolve = ResolveDay,
		Match = function(entry, range)
			return match(entry[ENTRY_FIELD.Timestamp], range);
		end,
	};
end

------------

local CHAT_TYPE_SETS = {
	say = { [CHAT_TYPE.SAY] = true },
	yell = { [CHAT_TYPE.YELL] = true },
	emote = { [CHAT_TYPE.EMOTE] = true, [CHAT_TYPE.TEXT_EMOTE] = true },
	whisper = { [CHAT_TYPE.WHISPER] = true, [CHAT_TYPE.WHISPER_INFORM] = true, [CHAT_TYPE.BN_WHISPER] = true, [CHAT_TYPE.BN_WHISPER_INFORM] = true },
	party = { [CHAT_TYPE.PARTY] = true, [CHAT_TYPE.PARTY_LEADER] = true },
	raid = { [CHAT_TYPE.RAID] = true, [CHAT_TYPE.RAID_LEADER] = true, [CHAT_TYPE.RAID_WARNING] = true },
	instance = { [CHAT_TYPE.INSTANCE] = true, [CHAT_TYPE.INSTANCE_LEADER] = true },
	guild = { [CHAT_TYPE.GUILD] = true },
	officer = { [CHAT_TYPE.OFFICER] = true },
	channel = { [CHAT_TYPE.CHANNEL] = true },
};

local LINK_PREFIXES = {
	link = "|H",
	item = "|Hitem:",
	quest = "|Hquest:",
	spell = "|Hspell:",
	achievement = "|Hachievement:",
};

local DIRECTIONS = {
	outgoing = true,
	incoming = false,
};

---@type table<string, ChatteryLogSearchFilter>
local FILTERS = {
	from = CreateFieldSetFilter(ENTRY_FIELD.Sender, ResolveCharacterSet),
	to = CreateFieldSetFilter(ENTRY_FIELD.Target, ResolveCharacterSet),
	channel = CreateFieldSetFilter(ENTRY_FIELD.Channel, ResolveChannelSet),

	type = CreateOptionFilter("chat type", CHAT_TYPE_SETS, function(entry, set)
		return set[entry[ENTRY_FIELD.ChatType]] == true;
	end),

	is = CreateOptionFilter("is: value", DIRECTIONS, function(entry, wantOutgoing, context)
		return (entry[ENTRY_FIELD.Sender] == context.Owner) == wantOutgoing;
	end),

	has = CreateOptionFilter("has: value", LINK_PREFIXES, function(entry, prefix)
		return entry[ENTRY_FIELD.Text]:find(prefix, 1, true) ~= nil;
	end, 2),

	before = CreateDayFilter(function(timestamp, range)
		return timestamp < range.Start;
	end),

	after = CreateDayFilter(function(timestamp, range)
		return timestamp >= range.End;
	end),

	during = CreateDayFilter(function(timestamp, range)
		return timestamp >= range.Start and timestamp < range.End;
	end),
};

FILTERS["in"] = FILTERS.type;

------------

---@class ChatteryLogSearchToken
---@field Filter ChatteryLogSearchFilter? nil for free text
---@field Value string
---@field Negated boolean
---@field Start number
---@field End number

---@param query string
---@return ChatteryLogSearchToken[]
local function Tokenize(query)
	local tokens = {};
	local length = #query;
	local position = 1;

	while position <= length do
		local start = query:find("%S", position);
		if not start then
			break;
		end

		local cursor = start;
		local negated = query:find("^%-[^%s%-]", cursor) ~= nil;
		if negated then
			cursor = cursor + 1;
		end

		local filter;
		local _, keyEnd, key = query:find("^(%a+):", cursor);
		if key then
			filter = FILTERS[key:lower()];
			if filter then
				cursor = keyEnd + 1;
			end
		end

		local value, finish;
		if query:sub(cursor, cursor) == "\"" then
			local close = query:find("\"", cursor + 1, true);
			finish = close or length;
			value = query:sub(cursor + 1, close and close - 1 or length);
		else
			finish = (query:find("%s", cursor) or length + 1) - 1;
			value = query:sub(cursor, finish);
		end

		tinsert(tokens, {
			Filter = filter,
			Value = value,
			Negated = negated,
			Start = start,
			End = finish,
		});

		position = finish + 1;
	end

	return tokens;
end

------------

---@class ChatteryLogSearchGroup
---@field Filter ChatteryLogSearchFilter
---@field Negated boolean
---@field Values any[] any one matching satisfies the group

---@class ChatteryLogSearchTerm
---@field Text string
---@field Negated boolean

---@class ChatteryLogSearchQuery
---@field Groups ChatteryLogSearchGroup[]
---@field Terms ChatteryLogSearchTerm[]
---@field Errors string[]
---@field IsEmpty boolean
local QueryMixin = {};

---@param group ChatteryLogSearchGroup
---@param entry table
---@param context ChatteryLogSearchContext
---@return boolean
local function GroupMatches(group, entry, context)
	local match = group.Filter.Match;
	for _, resolved in ipairs(group.Values) do
		if match(entry, resolved, context) then
			return true;
		end
	end
	return false;
end

---@param entry table raw positional entry
---@param context ChatteryLogSearchContext
---@return boolean
function QueryMixin:Matches(entry, context)
	for _, group in ipairs(self.Groups) do
		if GroupMatches(group, entry, context) == group.Negated then
			return false;
		end
	end

	if #self.Terms == 0 then
		return true;
	end

	local text = NormalizeText(entry[ENTRY_FIELD.Text]);
	for _, term in ipairs(self.Terms) do
		local found = text:find(term.Text, 1, true) ~= nil;
		if found == term.Negated then
			return false;
		end
	end

	return true;
end

---@param filter ChatteryLogSearchFilter
---@param negated boolean
---@param value string
function QueryMixin:AddFilter(filter, negated, value)
	local resolved, err = filter.Resolve(value);
	if resolved == nil then
		tinsert(self.Errors, err);
		return;
	end

	for _, group in ipairs(self.Groups) do
		if group.Filter == filter and group.Negated == negated then
			tinsert(group.Values, resolved);
			return;
		end
	end

	tinsert(self.Groups, { Filter = filter, Negated = negated, Values = { resolved } });
end

------------

---@param sessionIndex number
---@return ChatteryLogSearchContext
local function CreateContext(sessionIndex)
	return { Owner = ChatLog.GetSessionOwner(sessionIndex) };
end

---@class ChatteryLogSearchResult
---@field SessionIndex number
---@field EntryIndex number

---@class ChatteryLogSearch
local LogSearch = {};

LogSearch.Tokenize = Tokenize;

---@param queryText string?
---@return ChatteryLogSearchQuery
function LogSearch.Compile(queryText)
	local query = CreateFromMixins(QueryMixin);
	query.Groups = {};
	query.Terms = {};
	query.Errors = {};

	for _, token in ipairs(Tokenize(queryText or "")) do
		local value = token.Value:lower();
		if value ~= "" then
			if token.Filter then
				query:AddFilter(token.Filter, token.Negated, value);
			else
				tinsert(query.Terms, { Text = value, Negated = token.Negated });
			end
		end
	end

	table.sort(query.Groups, function(a, b)
		return a.Filter.Cost < b.Filter.Cost;
	end);

	query.IsEmpty = #query.Groups == 0 and #query.Terms == 0;
	return query;
end

---@param query ChatteryLogSearchQuery
---@param sessionIndex number
---@param entryIndex number
---@return boolean
function LogSearch.MatchesEntry(query, sessionIndex, entryIndex)
	local entry = ChatLog.GetRawEntry(sessionIndex, entryIndex);
	return entry ~= nil and query:Matches(entry, CreateContext(sessionIndex));
end

---@param query ChatteryLogSearchQuery
---@param sessionIndices number[]
---@return ChatteryLogSearchResult[]
function LogSearch.Run(query, sessionIndices)
	local results = {};

	for _, sessionIndex in ipairs(sessionIndices) do
		local context = CreateContext(sessionIndex);
		for entryIndex, entry in ChatLog.EnumerateRawEntries(sessionIndex) do
			if query:Matches(entry, context) then
				tinsert(results, { SessionIndex = sessionIndex, EntryIndex = entryIndex });
			end
		end
	end

	return results;
end

------------

Chattery.LogSearch = LogSearch;
