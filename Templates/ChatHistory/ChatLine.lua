local Utils = Chattery.Utils;
local ChatLog = Chattery.ChatLog;
local Events = Chattery.Events;
local Registry = Chattery.EventRegistry;
local Setting = Chattery.Setting;
local Settings = Chattery.Settings;
local Strings = Chattery.Strings;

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

function ChatteryHistoryChatLineMixin:OnHyperlinkClick(link, text, button, region, left, bottom, width, height)
	local handled = false;
	local linkType, linkOptions = LinkUtil.SplitLinkData(link);
	if linkType == LinkTypes.Player then
		local name = LinkUtil.SplitLinkOptions(linkOptions);
		if button == "RightButton" then
			MenuUtil.CreateContextMenu(region, function(owner, rootDescription)
				rootDescription:CreateTitle(text);
				rootDescription:CreateButton(WHISPER, function()
					ChatFrameUtil.SendTell(name, DEFAULT_CHAT_FRAME);
				end);
				rootDescription:CreateButton("Filter by messages from this player", function()
					Registry:TriggerEvent(Events.CHAT_LOG_SET_SEARCH_QUERY, format("from:%s", name));
				end);
			end);
			handled = true;
		end
	end

	if not handled then
		SetItemRef(link, text, button, region);
	end
end

function ChatteryHistoryChatLineMixin:OnHyperlinkEnter(link, text, region, left, bottom, width, height)
	local handled = false;
	local linkType, linkOptions = LinkUtil.SplitLinkData(link);
	GameTooltip:SetOwner(region, "ANCHOR_TOPLEFT", left + width, -(bottom + height));
	if linkType == LinkTypes.Player and self.OriginalName then
		GameTooltip:SetText(self.OriginalName);
		handled = true;
	end

	if not handled then
		GameTooltip:SetHyperlink(text);
	end

	GameTooltip:Show();
end

function ChatteryHistoryChatLineMixin:OnHyperlinkLeave(link, text, button, region, left, bottom, width, height)
	GameTooltip:Hide();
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
	local nameFmt, name, class, usingRPName, linkName;
	if isOutgoingWhisper then
		nameFmt = "To [%s]:";
		name = data.TargetRPName or data.TargetName;
		class = data.TargetClass;
		usingRPName = data.TargetRPName ~= nil;
		linkName = data.TargetName;
	else
		nameFmt = "[%s]:";
		name = data.SenderRPName or data.SenderName;
		class = data.SenderClass;
		usingRPName = data.SenderRPName ~= nil;
		linkName = data.SenderName;
	end
	if class then
		local classColor = C_ClassColor.GetClassColor(class);
		self.OriginalName = usingRPName and classColor:WrapTextInColorCode(linkName) or nil;
		name = not usingRPName and classColor:WrapTextInColorCode(name) or name;
	end
	local playerLink = GetPlayerLink(linkName, name, nil, data.ChatType, data.TargetName);
	name = format(nameFmt, playerLink);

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
