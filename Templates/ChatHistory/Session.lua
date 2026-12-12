local Utils = Chattery.Utils;

------------

ChatteryHistorySessionButtonMixin = {};

function ChatteryHistorySessionButtonMixin:OnLoad()

end

---@param session ChatteryChatLogSessionInfo
function ChatteryHistorySessionButtonMixin:Init(session)
	local text;
	if session.IsCurrent then
		text = GREEN_FONT_COLOR:WrapTextInColorCode("[Current Session]");
	else
		text = Utils.FormatDateTime(session.Start);
	end

	self:SetTitle(text);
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
