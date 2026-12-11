ChatteryHistorySessionButtonMixin = {};

function ChatteryHistorySessionButtonMixin:OnLoad()

end

---@param session ChatteryChatLogSessionInfo
function ChatteryHistorySessionButtonMixin:Init(session)
	local datetime = C_Intl.FormatDateTime(session.Start, Enum.DateTimeStyle.Medium, Enum.DateTimeStyle.Short, "");

	if session.IsCurrent then
		datetime = datetime .. " " .. GREEN_FONT_COLOR:WrapTextInColorCode("[Current]");
	end

	self:SetTitle(datetime);
	self:SetNumEntries(session.EntryCount);
end

function ChatteryHistorySessionButtonMixin:SetTitle(text)
	self.TitleText:SetText(text);
end

function ChatteryHistorySessionButtonMixin:SetNumEntries(numEntries)
	self.NumEntriesText:SetFormattedText("Messages: %d", numEntries);
end

function ChatteryHistorySessionButtonMixin:SetSelected(selected)
	self.Pointer:SetShown(selected);
end
