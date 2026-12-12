local Utils = Chattery.Utils;
local ChatLog = Chattery.ChatLog;

------------

local OUTGOING_ATLAS = "NPE_ArrowRight";
local INCOMING_ATLAS = "NPE_ArrowLeft";
local DIRECTION_ICON_SIZE_X = 17;
local DIRECTION_ICON_SIZE_Y = 20;

local OUTGOING_ATLAS_MARKUP = CreateAtlasMarkup(OUTGOING_ATLAS, DIRECTION_ICON_SIZE_X, DIRECTION_ICON_SIZE_Y);
local INCOMING_ATLAS_MARKUP = CreateAtlasMarkup(INCOMING_ATLAS, DIRECTION_ICON_SIZE_X, DIRECTION_ICON_SIZE_Y);

------------

local CLASS_COLOR_CACHE = {};

------------

ChatteryHistoryChatLineMixin = {};

function ChatteryHistoryChatLineMixin:OnLoad()
	local r, g, b = BLUE_FONT_COLOR:GetRGB();
	self.Background:SetVertexColor(r, g, b, 0.3);
end

---@param data ChatteryChatLogEntryInfo
function ChatteryHistoryChatLineMixin:Init(data)
	self.Text:SetText(self:FormatText(data));
end

function ChatteryHistoryChatLineMixin:FormatTime(timestamp)
	return C_Intl.FormatTime(timestamp, Enum.DateTimeStyle.Short, "");
end

---@param data ChatteryChatLogEntryInfo
function ChatteryHistoryChatLineMixin:FormatText(data)
	local str = Chattery.StringBuilder.New();
	str:AppendWithColor(self:FormatTime(data.Timestamp), GRAY_FONT_COLOR);
	str:Space();

	local isOutgoingWhisper = ChatLog.IsOutgoingWhisperChatEntry(data);
	local nameFmt, name, class;
	if isOutgoingWhisper then
		nameFmt = "To [%s]:";
		name = data.TargetName;
		class = data.TargetClass;
	else
		nameFmt = "[%s]:";
		name = data.SenderName;
		class = data.SenderClass;
	end

	local classColor = C_ClassColor.GetClassColor(class);
	assert(classColor, "No class color for " .. format("'%s'", class));
	name = format(nameFmt, classColor:WrapTextInColorCode(name));

	str:Append(name);
	str:Space();

	local chatColor = C_ChatInfo.GetColorForChatType(data.ChatTypeName);
	assert(chatColor, "No chat color for chat type " .. format("'%s'", data.ChatTypeName));
	str:SetColor(chatColor);


	self:UpdateBackground(isOutgoing, chatColor);

	str:Append(data.Text);
	return tostring(str);
end

function ChatteryHistoryChatLineMixin:UpdateBackground(isOutgoing, chatColor)
	self.Background:SetShown(isOutgoing);
	self.Background:SetVertexColor(chatColor.r, chatColor.g, chatColor.b, 0.3);
end
