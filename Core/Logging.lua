local Events = Chattery.Events;
local Registry = Chattery.EventRegistry;
local Utils = Chattery.Utils;

------------

---@enum ChatteryChatLogSenderType
local SENDER_TYPE = {
	Player = 1,
	BattleNet = 2,
};

---@class ChatteryChatLogCharacter
---@field Type ChatteryChatLogSenderType
---@field Name string
---@field RealmOrSurname string?
---@field GUID string?
---@field Class string?
---@field BattleTag string?
---@field PastNames string[]?
---@field RPName string?

---@class ChatteryChatLogSegment
---@field Start number segment start timestamp
---@field Owner number character index
---@field Entries table[] positional: { timestamp, chatTypeID, senderID, text, targetID, languageID, channelID, flags }

---@class ChatteryChatLogs
---@field Version number
---@field Characters ChatteryChatLogCharacter[]
---@field Channels string[]
---@field Segments ChatteryChatLogSegment[]

if not ChatteryLogs then
	ChatteryLogs = {
		Version = 1,
		Characters = {},
		Channels = {},
		Segments = {}
	};
end

------------

local LOOKUP_KEY_PREFIX = {
	[SENDER_TYPE.Player] = "P",
	[SENDER_TYPE.BattleNet] = "B"
};

---@param senderType ChatteryChatLogSenderType
---@param id string
---@return string
local function MakeKey(senderType, id)
	return LOOKUP_KEY_PREFIX[senderType] .. id;
end

---@param sender ChatteryChatLogCharacter
---@return string?
local function GetKeyForSender(sender)
	local id;
	if sender.Type == SENDER_TYPE.Player then
		id = sender.GUID;
	elseif sender.Type == SENDER_TYPE.BattleNet then
		id = sender.BattleTag;
	else
		return nil;
	end
	return MakeKey(sender.Type, id);
end

---@param characterName string
---@return string? rpName
local function TryGetRPNameForCharacter(characterName)
	if not msp then
		return;
	end

	local char = msp.char[characterName];
	if not char then
		return;
	end

	local rpName = char.field.NA;
	if rpName and rpName ~= "" then
		return rpName;
	end
end

---@class ChatteryChatLogLookup
---@field Senders table<string, number>
---@field Channels table<string, number>
---@field BattleNetAccounts table<number, number> bnetAccountID -> index, session only
local Lookup = {
	Senders = {},
	Channels = {},
	BattleNetAccounts = {},
};

function Lookup:Init()
	self.Senders = {};
	self.Channels = {};
	self.BattleNetAccounts = {};

	for index, sender in ipairs(ChatteryLogs.Characters) do
		local key = GetKeyForSender(sender);
		if key then
			Lookup.Senders[key] = index;
		end
	end

	for index, channel in ipairs(ChatteryLogs.Channels) do
		Lookup.Channels[channel] = index;
	end
end

---@param sender ChatteryChatLogCharacter
---@return number index
function Lookup:AddSender(sender)
	local characters = ChatteryLogs.Characters;
	tinsert(characters, sender);
	local index = #characters;
	self.Senders[GetKeyForSender(sender)] = index;
	return index;
end

---@param guid string
---@param name string?
---@param realmOrSurname string?
---@return number? index
function Lookup:InternPlayer(guid, name, realmOrSurname)
	local index = self.Senders[MakeKey(SENDER_TYPE.Player, guid)];
	if index then
		local sender = ChatteryLogs.Characters[index];
		if name and sender.Name ~= name then
			sender.PastNames = sender.PastNames or {};
			tinsert(sender.PastNames, sender.Name);
			sender.Name = name;
			sender.RealmOrSurname = realmOrSurname;
		end
		if not sender.Class then
			sender.Class = select(2, GetPlayerInfoByGUID(guid));
		end
		local rpName = TryGetRPNameForCharacter(name);
		if rpName and rpName ~= sender.RPName then
			sender.RPName = rpName;
		end
		return index;
	end

	local _, class, _, _, _, guidFullName, guidRealm = GetPlayerInfoByGUID(guid);

	if (not name or not realmOrSurname) then
		if RegionalUniqueNamesEnabled() then
			name, realmOrSurname = NameUtil.SplitPlayerNameIntoParts(guidFullName);
		else
			name = guidFullName;
			realmOrSurname = guidRealm or GetNormalizedRealmName();
		end
	end

	local sender = {
		Type = SENDER_TYPE.Player,
		GUID = guid,
		Name = name,
		RealmOrSurname = realmOrSurname,
		Class = class,
		RPName = TryGetRPNameForCharacter(name),
	};
	return self:AddSender(sender);
end

---@param bnetAccountID number
---@return number? index
function Lookup:InternBNet(bnetAccountID)
	local cached = self.BattleNetAccounts[bnetAccountID];
	if cached then
		return cached;
	end

	local info = C_BattleNet.GetAccountInfoByID(bnetAccountID);
	local battleTag = info and info.battleTag;
	if not battleTag then
		return;
	end

	local index = self.Senders[MakeKey(SENDER_TYPE.BattleNet, battleTag)];
	if not index then
		index = self:AddSender({
			Type = SENDER_TYPE.BattleNet,
			BattleTag = battleTag,
			Name = strmatch(battleTag, "^(.-)#") or battleTag
		});
	end

	self.BattleNetAccounts[bnetAccountID] = index;
	return index;
end

---@param channelName string?
---@return number?
function Lookup:InternChannel(channelName)
	local index = self.Channels[channelName];
	if index then
		return index;
	end

	local channels = ChatteryLogs.Channels;
	tinsert(channels, channelName);
	index = #channels;
	self.Channels[channelName] = index;
	return index;
end

---@param index number?
---@return ChatteryChatLogCharacter?
function Lookup:GetSender(index)
	return ChatteryLogs.Characters[index];
end

---@param index number?
---@return string
function Lookup:GetSenderNameForDisplay(index)
	local sender = self:GetSender(index);
	if not sender then
		return UNKNOWN;
	end

	local sep = RegionalUniqueNamesEnabled() and Constants.CharacterNameSeparatorConsts.CHARACTERNAME_SURNAME_SEPARATOR or Constants.CharacterNameSeparatorConsts.CHARACTERNAME_REALMNAME_SEPARATOR;
	if sender.RealmOrSurname then
		return sender.Name .. sep .. sender.RealmOrSurname;
	end

	return sender.Name;
end

---@param guid string?
---@return number? index nil if the GUID is empty or the client has no name for it yet
function Lookup:InternBNetCharacter(guid)
	if not guid or issecretvalue(guid) or guid == "" then
		return nil;
	end

	local index = self.Senders[MakeKey(SENDER_TYPE.Player, guid)];
	if index or select(6, GetPlayerInfoByGUID(guid)) then
		return self:InternPlayer(guid);
	end
end

---@param playerName string
---@param guid string
---@param bnetSenderID number?
---@return number? index
function Lookup:ResolveSender(playerName, guid, bnetSenderID)
	if bnetSenderID ~= 0 then
		return self:InternBNet(bnetSenderID);
	else
		return self:InternPlayer(guid, NameUtil.SplitPlayerNameIntoParts(playerName));
	end
end

------------

---@enum ChatteryChatLogChatType
local LOG_CHAT_TYPE = {
	SAY = 1,
	YELL = 2,
	EMOTE = 3,
	TEXT_EMOTE = 4,
	WHISPER = 5,
	WHISPER_INFORM = 6,
	BN_WHISPER = 7,
	BN_WHISPER_INFORM = 8,
	PARTY = 9,
	PARTY_LEADER = 10,
	RAID = 11,
	RAID_LEADER = 12,
	RAID_WARNING = 13,
	INSTANCE = 14,
	INSTANCE_LEADER = 15,
	GUILD = 16,
	OFFICER = 17,
	CHANNEL = 18
};

local CHAT_TYPE_NAMES = tInvert(LOG_CHAT_TYPE);

local EVENT_TO_TYPE = {
	CHAT_MSG_SAY = LOG_CHAT_TYPE.SAY,
	CHAT_MSG_YELL = LOG_CHAT_TYPE.YELL,
	CHAT_MSG_EMOTE = LOG_CHAT_TYPE.EMOTE,
	CHAT_MSG_TEXT_EMOTE = LOG_CHAT_TYPE.TEXT_EMOTE,
	CHAT_MSG_WHISPER = LOG_CHAT_TYPE.WHISPER,
	CHAT_MSG_WHISPER_INFORM = LOG_CHAT_TYPE.WHISPER_INFORM,
	CHAT_MSG_BN_WHISPER = LOG_CHAT_TYPE.BN_WHISPER,
	CHAT_MSG_BN_WHISPER_INFORM = LOG_CHAT_TYPE.BN_WHISPER_INFORM,
	CHAT_MSG_PARTY = LOG_CHAT_TYPE.PARTY,
	CHAT_MSG_PARTY_LEADER = LOG_CHAT_TYPE.PARTY_LEADER,
	CHAT_MSG_RAID = LOG_CHAT_TYPE.RAID,
	CHAT_MSG_RAID_LEADER = LOG_CHAT_TYPE.RAID_LEADER,
	CHAT_MSG_RAID_WARNING = LOG_CHAT_TYPE.RAID_WARNING,
	CHAT_MSG_INSTANCE_CHAT = LOG_CHAT_TYPE.INSTANCE,
	CHAT_MSG_INSTANCE_CHAT_LEADER = LOG_CHAT_TYPE.INSTANCE_LEADER,
	CHAT_MSG_GUILD = LOG_CHAT_TYPE.GUILD,
	CHAT_MSG_OFFICER = LOG_CHAT_TYPE.OFFICER,
	CHAT_MSG_CHANNEL = LOG_CHAT_TYPE.CHANNEL,
};

local OUTGOING_TYPES = {
	[LOG_CHAT_TYPE.WHISPER_INFORM] = true,
	[LOG_CHAT_TYPE.BN_WHISPER_INFORM] = true
};

local WHISPER_TYPES = {
	[LOG_CHAT_TYPE.WHISPER] = true,
	[LOG_CHAT_TYPE.BN_WHISPER] = true
};

---@enum ChatteryChatLogEntryField
local ENTRY_FIELD = {
	Timestamp = 1,
	ChatType = 2,
	Sender = 3,
	Text = 4,
	Target = 5,
	Language = 6,
	Channel = 7,
	Flags = 8,
};

local SECONDS_PER_DAY = 86400;

------------

---@type ChatteryChatLogSegment?
local CURRENT_SEGMENT;

---@type number?
local OWNER_INDEX;

---@param value string?
---@return string?
local function NilIfEmpty(value)
	if value == nil or value == "" or issecretvalue(value) then
		return nil;
	end
	return value;
end

---@param segment ChatteryChatLogSegment
---@return number
local function GetSegmentEndTime(segment)
	local last = segment.Entries[#segment.Entries];
	return last and last[ENTRY_FIELD.Timestamp] or segment.Start;
end

---@class ChatteryChatLogSessionInfo
---@field Index number
---@field Start number
---@field End number timestamp of the last entry, or Start if empty
---@field OwnerName string
---@field EntryCount number
---@field IsCurrent boolean

---@param index number
---@return ChatteryChatLogSessionInfo
local function BuildSessionInfo(index)
	local segment = ChatteryLogs.Segments[index];
	return {
		Index = index,
		Start = segment.Start,
		End = GetSegmentEndTime(segment),
		OwnerName = Lookup:GetSenderNameForDisplay(segment.Owner),
		EntryCount = #segment.Entries,
		IsCurrent = segment == CURRENT_SEGMENT
	};
end

---@class ChatteryChatLogEntryInfo
---@field Timestamp number
---@field ChatType ChatteryChatLogChatType
---@field ChatTypeName string
---@field Sender number?
---@field SenderName string
---@field SenderClass string?
---@field Target number?
---@field TargetName string?
---@field TargetClass string?
---@field Text string
---@field Language string?
---@field Channel string?
---@field Flags string?

---@param entry table positional entry from a segment
---@return ChatteryChatLogEntryInfo
local function BuildEntryInfo(entry)
	local chatType = entry[ENTRY_FIELD.ChatType];
	local senderIndex = entry[ENTRY_FIELD.Sender];
	local targetIndex = entry[ENTRY_FIELD.Target];
	local channelIndex = entry[ENTRY_FIELD.Channel];
	local sender = Lookup:GetSender(senderIndex);
	local target = Lookup:GetSender(targetIndex);

	return {
		Timestamp = entry[ENTRY_FIELD.Timestamp],
		ChatType = chatType,
		ChatTypeName = CHAT_TYPE_NAMES[chatType],
		Sender = senderIndex,
		SenderName = Lookup:GetSenderNameForDisplay(senderIndex),
		SenderClass = sender and sender.Class,
		SenderRPName = sender and sender.RPName,
		Target = targetIndex,
		TargetName = targetIndex and Lookup:GetSenderNameForDisplay(targetIndex) or nil,
		TargetClass = target and target.Class,
		TargetRPName = target and target.RPName,
		Text = entry[ENTRY_FIELD.Text],
		Language = entry[ENTRY_FIELD.Language],
		Channel = channelIndex and ChatteryLogs.Channels[channelIndex] or nil,
		Flags = entry[ENTRY_FIELD.Flags]
	};
end

---@param retentionDays number
local function PruneSegments(retentionDays)
	local cutoff = time() - (retentionDays * SECONDS_PER_DAY);
	local kept = {};

	for _, segment in ipairs(ChatteryLogs.Segments) do
		if #segment.Entries > 0 and GetSegmentEndTime(segment) >= cutoff then
			tinsert(kept, segment);
		end
	end

	ChatteryLogs.Segments = kept;
end

local function BeginSegment()
	OWNER_INDEX = Lookup:InternPlayer(UnitGUID("player"), UnitFullName("player"));

	CURRENT_SEGMENT = {
		Start = time(),
		Owner = OWNER_INDEX,
		Entries = {}
	};

	tinsert(ChatteryLogs.Segments, CURRENT_SEGMENT);
	Registry:TriggerEvent(Events.CHAT_LOG_SESSION_CREATED, #ChatteryLogs.Segments);
end

---@param event string
---@param text string
---@param playerName string
---@param languageName string
---@param specialFlags string
---@param channelBaseName string
---@param guid string?
---@param bnetSenderID number?
local function OnChatMessage(event, text, playerName, languageName, specialFlags, channelBaseName, guid, bnetSenderID)
	local chatType = EVENT_TO_TYPE[event];
	if not chatType then
		return;
	end

	if not CURRENT_SEGMENT then
		return;
	end

	if issecretvalue(text) or issecretvalue(playerName) then
		return;
	end

	-- the GUID on BNet whispers is the other party's current WoW character
	local bnetCharacter;
	if chatType == LOG_CHAT_TYPE.BN_WHISPER or chatType == LOG_CHAT_TYPE.BN_WHISPER_INFORM then
		bnetCharacter = Lookup:InternBNetCharacter(guid);
	end

	local sender, target;
	if OUTGOING_TYPES[chatType] or Utils.PlayerIsMe(playerName) then
		sender, target = OWNER_INDEX, Lookup:ResolveSender(playerName, guid, bnetSenderID);
	else
		sender = Lookup:ResolveSender(playerName, guid, bnetSenderID);
	end

	local entry = {
		[ENTRY_FIELD.Timestamp] = time(),
		[ENTRY_FIELD.ChatType] = chatType,
		[ENTRY_FIELD.Sender] = sender,
		[ENTRY_FIELD.Text] = text,
		[ENTRY_FIELD.Target] = target,
		[ENTRY_FIELD.Language] = NilIfEmpty(languageName) or nil,
		[ENTRY_FIELD.Channel] = chatType == LOG_CHAT_TYPE.CHANNEL and Lookup:InternChannel(channelBaseName) or nil,
		[ENTRY_FIELD.Flags] = NilIfEmpty(specialFlags),
	};

	tinsert(CURRENT_SEGMENT.Entries, entry);
	Registry:TriggerEvent(Events.CHAT_LOG_ENTRY_ADDED, #ChatteryLogs.Segments, #CURRENT_SEGMENT.Entries);
end

------------

---@class ChatteryChatLog
local ChatLog = {};

local EventFrame = CreateFrame("Frame");
EventFrame:RegisterEvent("PLAYER_LOGIN");

EventFrame:SetScript("OnEvent", function(_, event, ...)
	if event == "PLAYER_LOGIN" then
		ChatLog.Init();
		return;
	end

	local text, playerName, languageName, _, _, specialFlags, _, _, channelBaseName, _, _, guid, bnetSenderID = ...;
	OnChatMessage(event, text, playerName, languageName, specialFlags, channelBaseName, guid, bnetSenderID);
end);

function ChatLog.RegisterChatEvents()
	for event in pairs(EVENT_TO_TYPE) do
		EventFrame:RegisterEvent(event);
	end
end

function ChatLog.UnregisterChatEvents()
	for event in pairs(EVENT_TO_TYPE) do
		EventFrame:UnregisterEvent(event);
	end
end

function ChatLog.Init()
	Lookup:Init();
	PruneSegments(Chattery.Settings.GetSetting(Chattery.Setting.ChatLogRetentionDays));
	BeginSegment();

	if Chattery.Settings.GetSetting(Chattery.Setting.EnableChatLogging) then
		ChatLog.RegisterChatEvents();
	end
end

Registry:RegisterCallback(Events.SETTING_CHANGED, function(_, setting, value)
	if setting == Chattery.Setting.EnableChatLogging then
		if value then
			ChatLog.RegisterChatEvents();
		else
			ChatLog.UnregisterChatEvents();
		end
	end
end, ChatLog);

---@return ChatteryChatLogSessionInfo[] sessions newest first
function ChatLog.GetSessions()
	local sessions = {};

	for index = #ChatteryLogs.Segments, 1, -1 do
		tinsert(sessions, BuildSessionInfo(index));
	end

	return sessions;
end

---@param sessionIndex number
---@return ChatteryChatLogEntryInfo[]?
function ChatLog.GetSessionEntries(sessionIndex)
	local segment = ChatteryLogs.Segments[sessionIndex];
	if not segment then
		return nil;
	end

	local entries = {};
	for _, entry in ipairs(segment.Entries) do
		tinsert(entries, BuildEntryInfo(entry));
	end

	return entries;
end

---@param sessionIndex number
---@return ChatteryChatLogSessionInfo?
function ChatLog.GetSessionInfo(sessionIndex)
	if not ChatteryLogs.Segments[sessionIndex] then
		return nil;
	end
	return BuildSessionInfo(sessionIndex);
end

---@param sessionIndex number
---@param entryIndex number
---@return ChatteryChatLogEntryInfo?
function ChatLog.GetEntryInfo(sessionIndex, entryIndex)
	local segment = ChatteryLogs.Segments[sessionIndex];
	local entry = segment and segment.Entries[entryIndex];
	if not entry then
		return nil;
	end
	return BuildEntryInfo(entry);
end

---@return number? index
function ChatLog.GetLiveSessionIndex()
	if CURRENT_SEGMENT then
		return #ChatteryLogs.Segments;
	end
end

---@param sessionIndex number
function ChatLog.IsLiveSession(sessionIndex)
	local live = ChatLog.GetLiveSessionIndex();
	return sessionIndex == live;
end

---@param entry ChatteryChatLogEntryInfo
---@return boolean
function ChatLog.IsOutgoingWhisperChatEntry(entry)
	local chatType = entry.ChatType;
	local playerIsSender = Utils.PlayerIsMe(entry.SenderName);
	local playerIsTarget = Utils.PlayerIsMe(entry.TargetName);

	if playerIsSender and OUTGOING_TYPES[chatType] then
		return true;
	elseif (playerIsSender and playerIsTarget) or WHISPER_TYPES[chatType] then
		return false;
	else
		return playerIsSender;
	end
end

---@param sessionIndex number
---@return fun(): number?, table?
function ChatLog.EnumerateRawEntries(sessionIndex)
	local segment = ChatteryLogs.Segments[sessionIndex];
	local entries = segment and segment.Entries or {};
	local index = 0;

	return function()
		index = index + 1;
		local entry = entries[index];
		if entry then
			return index, entry;
		end
	end;
end

---@param sessionIndex number
---@param entryIndex number
---@return table?
function ChatLog.GetRawEntry(sessionIndex, entryIndex)
	local segment = ChatteryLogs.Segments[sessionIndex];
	return segment and segment.Entries[entryIndex];
end

---@param sessionIndex number
---@return number?
function ChatLog.GetSessionOwner(sessionIndex)
	local segment = ChatteryLogs.Segments[sessionIndex];
	return segment and segment.Owner;
end

---@return number? index character index of the logged-in character
function ChatLog.GetCurrentCharacter()
	return OWNER_INDEX;
end

---@return ChatteryChatLogCharacter[]
function ChatLog.GetCharacters()
	return ChatteryLogs.Characters;
end

---@return string[]
function ChatLog.GetChannels()
	return ChatteryLogs.Channels;
end

------------

ChatLog.EntryField = ENTRY_FIELD;
ChatLog.ChatType = LOG_CHAT_TYPE;

Chattery.ChatLog = ChatLog;
