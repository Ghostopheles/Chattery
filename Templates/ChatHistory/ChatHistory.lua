local addonName = ...;

local Events = Chattery.Events;
local Registry = Chattery.EventRegistry;
local ChatLog = Chattery.ChatLog;

------------

ChatteryHistoryFrameMixin = {};

function ChatteryHistoryFrameMixin:OnLoad()
	ButtonFrameTemplate_HidePortrait(self);

    tinsert(UISpecialFrames, self:GetName());

    local titleText = _G[self:GetName() .. "TitleText"];
    titleText:SetFontObject(GameFontWhite);

    local iconAtlas = C_AddOns.GetAddOnMetadata("Chattery", "IconAtlas");
    local atlasMarkup = CreateAtlasMarkup(iconAtlas, 16, 16);

    local name = Chattery.GetColoredAddonName();
    self:SetTitle(atlasMarkup .. " " .. name .. " Chat History");

    self.CloseButton:SetScript("OnClick", function()
        self:ToggleShown();
    end);

    self.Anim.HideOnAnimFinish = true;

	EventUtil.ContinueOnAddOnLoaded(addonName, function() self:OnAddonLoaded(); end);
	Registry:RegisterCallback(Events.CHAT_LOG_SESSION_CREATED, self.UpdateSessions, self);
end

function ChatteryHistoryFrameMixin:OnShow()
	if not self.ChatFrame.CurrentSession then
		local liveSession = ChatLog.GetLiveSessionIndex();
		self.Sidebar:SelectSessionByIndex(liveSession);
	end
end

function ChatteryHistoryFrameMixin:OnAddonLoaded()
	self:UpdateSessions();
end

function ChatteryHistoryFrameMixin:ToggleShown()
    if self:IsShown() then
        self.Anim:SlideOutToBottom();
    else
        self.Anim:SlideInFromBottom();
    end
end

function ChatteryHistoryFrameMixin:UpdateSessions()
	self.Sidebar:Reset();

	local sessions = ChatLog.GetSessions();
	self.Sidebar:AddSessions(sessions);
end

------------

function Chattery_ToggleHistoryFrame()
    ChatteryHistoryFrame:ToggleShown();
end

SLASH_HISTORY1 = "/history";
SlashCmdList["HISTORY"] = Chattery_ToggleHistoryFrame;
