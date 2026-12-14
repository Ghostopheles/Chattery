local Utils = Chattery.Utils;
local ChatLog = Chattery.ChatLog;

------------

local cornerOffset = 7;
local BORDER_NINESLICE = {
	mirrorLayout = true,
	TopLeftCorner =	{
		atlas = "editmode-actionbar-selected-nineslice-corner",
		x = -cornerOffset,
		y = cornerOffset,
	},
	TopRightCorner = {
		atlas = "editmode-actionbar-selected-nineslice-corner",
		x = cornerOffset,
		y = cornerOffset,
	},
	BottomLeftCorner = {
		atlas = "editmode-actionbar-selected-nineslice-corner",
		x = -cornerOffset,
		y = -cornerOffset,
	},
	BottomRightCorner = {
		atlas = "editmode-actionbar-selected-nineslice-corner",
		x = cornerOffset,
		y = -cornerOffset,
	},
	TopEdge = {
		atlas = "_editmode-actionbar-selected-nineslice-edgetop",
	},
	BottomEdge = {
		atlas = "_editmode-actionbar-selected-nineslice-edgebottom",
		mirrorLayout = false,
	},
	LeftEdge = {
		atlas = "!editmode-actionbar-selected-nineslice-edgeleft",
		mirrorLayout = false,
	},
	RightEdge = {
		atlas = "!editmode-actionbar-selected-nineslice-edgeright",
		mirrorLayout = false,
	},
};

ChatteryHistoryChatLineMixin = {};

function ChatteryHistoryChatLineMixin:OnLoad()
	local r, g, b = BLUE_FONT_COLOR:GetRGB();
	self.Background:SetVertexColor(r, g, b, 0.3);

	NineSliceUtil.ApplyLayout(self.Border, BORDER_NINESLICE);
end

---@param data ChatteryChatLogEntryInfo
function ChatteryHistoryChatLineMixin:Init(data)
	local text = self:FormatText(data);
	self.Text:SetText(text);
	data.RawText = text;
end

---@param data ChatteryChatLogEntryInfo
function ChatteryHistoryChatLineMixin:FormatText(data)
	local str = Chattery.StringBuilder.New();
	local time = Utils.FormatTime(data.Timestamp);
	str:AppendWithColor(time, GRAY_FONT_COLOR);
	str:Space();

	local isOutgoingWhisper = ChatLog.IsOutgoingWhisperChatEntry(data);
	local nameFmt, name, class, usingRPName;
	if isOutgoingWhisper then
		nameFmt = "To [%s]:";
		name = data.TargetRPName or data.TargetName;
		class = data.TargetClass;
		usingRPName = data.TargetRPName ~= nil;
	else
		nameFmt = "[%s]:";
		name = data.SenderRPName or data.SenderName;
		class = data.SenderClass;
		usingRPName = data.SenderRPName ~= nil;
	end

	self.UsingRPName = usingRPName;

	if class and not usingRPName then
		local classColor = C_ClassColor.GetClassColor(class);
		name = classColor:WrapTextInColorCode(name);
	end
	name = format(nameFmt, name);

	str:Append(name);
	str:Space();

	local chatColor = C_ChatInfo.GetColorForChatType(data.ChatTypeName);
	assert(chatColor, "No chat color for chat type " .. format("'%s'", data.ChatTypeName));
	str:SetColor(chatColor);

	str:Append(data.Text);
	return tostring(str);
end

function ChatteryHistoryChatLineMixin:UpdateBackground(isOutgoing, chatColor)
	self.Background:SetShown(isOutgoing);
	self.Background:SetVertexColor(chatColor.r, chatColor.g, chatColor.b, 0.3);
end

function ChatteryHistoryChatLineMixin:SetSelected(selected)
	self.Border:SetShown(selected);
end
