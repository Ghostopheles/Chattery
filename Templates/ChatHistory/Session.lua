local Utils = Chattery.Utils;
local Strings = Chattery.Strings;

------------

ChatteryHistorySessionButtonMixin = {};

function ChatteryHistorySessionButtonMixin:OnLoad()

end

---@param session ChatteryChatLogSessionInfo
function ChatteryHistorySessionButtonMixin:Init(session)
	local text;
	if session.IsCurrent then
		text = GREEN_FONT_COLOR:WrapTextInColorCode(Strings.CHAT_LOG_ALL_MESSAGES_SESSION);
		self.NumEntriesText:Hide();
	else
		text = Utils.FormatDateTime(session.Start);
	end

	self:SetTitle(text);
	if not session.IsCurrent then
		self:SetNumEntries(session.EntryCount);
	end
end

function ChatteryHistorySessionButtonMixin:SetTitle(text)
	self.TitleText:SetText(text);
end

function ChatteryHistorySessionButtonMixin:SetNumEntries(numEntries)
	self.NumEntriesText:SetFormattedText("Messages: %d", numEntries);
	self.NumEntriesText:Show();
end

function ChatteryHistorySessionButtonMixin:SetSelected(selected)
	self.Pointer:SetShown(selected);
end
