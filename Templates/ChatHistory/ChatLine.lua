ChatteryHistoryChatLineTemplate = {};

function ChatteryHistoryChatLineTemplate:OnLoad()
end

---@param data ChatteryChatLogEntryInfo
function ChatteryHistoryChatLineTemplate:Init(data)
	self.Text:SetText(self:FormatText(data));
end

---@param data ChatteryChatLogEntryInfo
function ChatteryHistoryChatLineTemplate:FormatText(data)
	if not data.Timestamp then
		DevTools_Dump(data);
		return;
	end

	local timestampFormat = GRAY_FONT_COLOR:WrapTextInColorCode("%s");
	local textFormat = timestampFormat .. " [%s]: %s";

	local timestamp = C_Intl.FormatTime(data.Timestamp, Enum.DateTimeStyle.Short, "");
	local sender = C_ClassColor.GetClassColor(data.SenderClass):WrapTextInColorCode(data.SenderName);

	local chatColor = C_ChatInfo.GetColorForChatType(data.ChatTypeName);
	local text = format(textFormat, timestamp, sender, data.Text);
	return chatColor:WrapTextInColorCode(text);
end
