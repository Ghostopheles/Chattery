local Events = Chattery.Events;
local Registry = Chattery.EventRegistry;
local ChatLog = Chattery.ChatLog;
local Utils = Chattery.Utils;
local LogSearch = Chattery.LogSearch;
local Setting = Chattery.Setting;
local Settings = Chattery.Settings;
local Strings = Chattery.Strings;

------------

local cornerOffset = 8;
local BORDER_NINESLICE = {
	mirrorLayout = true,
	TopLeftCorner =	{
		atlas = "editmode-actionbar-highlight-nineslice-corner",
		x = -cornerOffset,
		y = cornerOffset,
	},
	TopRightCorner = {
		atlas = "editmode-actionbar-highlight-nineslice-corner",
		x = cornerOffset,
		y = cornerOffset,
	},
	BottomLeftCorner = {
		atlas = "editmode-actionbar-highlight-nineslice-corner",
		x = -cornerOffset,
		y = -cornerOffset,
	},
	BottomRightCorner = {
		atlas = "editmode-actionbar-highlight-nineslice-corner",
		x = cornerOffset,
		y = -cornerOffset,
	},
	TopEdge = {
		atlas = "_editmode-actionbar-highlight-nineslice-edgetop",
	},
	BottomEdge = {
		atlas = "_editmode-actionbar-highlight-nineslice-edgebottom",
		mirrorLayout = false,
	},
	LeftEdge = {
		atlas = "!editmode-actionbar-highlight-nineslice-edgeleft",
		mirrorLayout = false,
	},
	RightEdge = {
		atlas = "!editmode-actionbar-highlight-nineslice-edgeright",
		mirrorLayout = false,
	},
};

ChatteryHistorySearchBarMixin = {};

function ChatteryHistorySearchBarMixin:OnLoad()
	local eb = self.EditBox;
	local function SetScript(script)
		assert(self[script], "No handler for script " .. script);

		eb:SetScript(script, function(_, ...)
			self[script](self, ...);
		end);
	end

	local events = {
		"OnTextChanged",
		"OnEnterPressed",
		"OnTabPressed",
		"OnEditFocusGained",
		"OnEditFocusLost",
		"OnArrowPressed",
	};
	for _, event in pairs(events) do
		SetScript(event);
	end

	NineSliceUtil.ApplyLayout(self.Border, BORDER_NINESLICE);
	self.Border:DesaturateHierarchy(1);

	instructions = Strings.CHAT_LOG_SEARCH_INSTRUCTIONS;
	self.EditBox.Instructions:SetText(instructions);

	self.EditBox.ClearButton:SetScript("OnClick", function()
		self.EditBox:SetText("");
		self:Search();
	end);

	Registry:RegisterCallback(Events.CHAT_LOG_SET_SEARCH_QUERY, self.OnSetSearchQuery, self);
end

function ChatteryHistorySearchBarMixin:OnTextChanged(userInput)
	local text = self.EditBox:GetText();
	local shouldShow = not text or text == "";

	self.EditBox.Instructions:SetShown(shouldShow);
	self.EditBox.SearchIcon:SetShown(shouldShow);
	self.EditBox.ClearButton:SetShown(not shouldShow);
end

function ChatteryHistorySearchBarMixin:OnEnterPressed()
	self:Search(self.EditBox:GetText());
end

function ChatteryHistorySearchBarMixin:OnTabPressed()
end

function ChatteryHistorySearchBarMixin:OnEditFocusGained()
	self.Border:DesaturateHierarchy(0);
end

function ChatteryHistorySearchBarMixin:OnEditFocusLost()
	self.Border:DesaturateHierarchy(1);
end

function ChatteryHistorySearchBarMixin:OnArrowPressed(key)
end

function ChatteryHistorySearchBarMixin:OnSetSearchQuery(query)
	self.EditBox:SetText(query);
	self:Search(query);
end

function ChatteryHistorySearchBarMixin:Search(query)
	Registry:TriggerEvent(Events.CHAT_LOG_SEARCH_QUERY_CHANGED, query or "");
end

------------

local HEADER_COLOR = CreateColor(0.75, 0.75, 0.75, 1);

ChatteryHistoryChatFrameHeaderMixin = {};

function ChatteryHistoryChatFrameHeaderMixin:OnLoad()
	local left = self:CreateLine(nil, "ARTWORK"); ---@type Line
	left:SetStartPoint("LEFT", 5, 0);
	left:SetEndPoint("LEFT", self.Text, -5, 0);
	left:SetColorTexture(HEADER_COLOR:GetRGBA());
	left:SetThickness(1);
	self.LeftLine = left;

	local right = self:CreateLine(nil, "ARTWORK"); ---@type Line
	right:SetStartPoint("RIGHT", self.Text, 5, 0);
	right:SetEndPoint("RIGHT", -5, 0);
	right:SetColorTexture(HEADER_COLOR:GetRGBA());
	right:SetThickness(1);
	self.RightLine = right;

	self.Text:SetTextColor(HEADER_COLOR:GetRGBA());
end

function ChatteryHistoryChatFrameHeaderMixin:Init(data)
	self:SetText(data.Text);
end

function ChatteryHistoryChatFrameHeaderMixin:SetText(text)
	self.Text:SetText(text);
end

------------

local CLIPBOARD = CreateFrame("EditBox");
CLIPBOARD:SetAutoFocus(false);
CLIPBOARD:SetMultiLine(true);
CLIPBOARD:Hide();

function CLIPBOARD:OnKeyDown(key)
	self:SetPropagateKeyboardInput(key ~= "C");
	local text = self:GetText();
	if not text or not self:IsShown() or not self:HasFocus() then
		return;
	end
end

function CLIPBOARD:OnKeyUp(key)
	local text = self:GetText();
	if not text or not self:IsShown() then
		return;
	end

	if IsControlKeyDown() and key == "C" and text ~= "" then
		self:SetText("");
		self:Hide();
		Registry:TriggerEvent(Events.CHAT_LOG_TEXT_COPIED, text);
	end
end

CLIPBOARD:SetScript("OnKeyDown", CLIPBOARD.OnKeyDown);
CLIPBOARD:SetScript("OnKeyUp", CLIPBOARD.OnKeyUp);

local function SetupClipboard(text)
	CLIPBOARD:Show();
	CLIPBOARD:SetText(strtrim(text));
	CLIPBOARD:SetFocus();
	CLIPBOARD:HighlightText();
end

local function HideClipboard()
	CLIPBOARD:ClearFocus();
	CLIPBOARD:Hide();
end

ChatteryHistoryChatFrameMixin = {};

function ChatteryHistoryChatFrameMixin:OnLoad()
	local anchorsWithScrollBar = {
        CreateAnchor("TOPLEFT", self, "TOPLEFT", 5, -60),
        CreateAnchor("TOPRIGHT", self.ScrollBar, "TOPLEFT", -8, -5),
        CreateAnchor("BOTTOM", self, "BOTTOM", 0, 5);
    };

    local anchorsWithoutScrollBar = {
        anchorsWithScrollBar[1],
		CreateAnchor("BOTTOMRIGHT", self, "BOTTOMRIGHT", -10, 0);
    };

    ScrollUtil.AddManagedScrollBarVisibilityBehavior(self.ScrollBox, self.ScrollBar, anchorsWithScrollBar, anchorsWithoutScrollBar);

    self.ScrollView = CreateScrollBoxListLinearView();

    local function Initializer(frame, data)
		frame:Init(data);
		if not data.Template then
			frame:SetSelected(self.SelectionBehavior:IsElementDataSelected(data));
			frame:SetScript("OnMouseUp", function(_, button)
				if button ~= "LeftButton" then
					return;
				end
				self.SelectionBehavior:ToggleSelect(frame);
				local selected = self.SelectionBehavior:IsElementDataSelected(data);
				if IsShiftKeyDown() then
					if selected then
						if self.LastSelection then
							local startData = self.LastSelection;
							local endData = data;
							local startIndex = self.DataProvider:FindIndex(startData);
							local endIndex = self.DataProvider:FindIndex(endData);

							if startIndex > endIndex then
								startIndex, endIndex = endIndex, startIndex;
							end

							for index, elementData in self.DataProvider:Enumerate(startIndex, endIndex) do
								if not elementData.IsHeader then
									self.SelectionBehavior:SelectElementData(elementData);
								end
							end
							self.LastSelection = nil;
						else
							self.LastSelection = data;
						end
					end
				elseif selected then
					self.LastSelection = data;
				end
			end);
		end
    end

	self.ScrollView:SetElementFactory(function(factory, data)
		local template = data.Template or "ChatteryHistoryChatLineTemplate";
		return factory(template, Initializer);
	end);

	self.ScrollBar.canInterpolateScroll = true;
	self.ScrollBox.canInterpolateScroll = true;

	ScrollUtil.InitScrollBoxListWithScrollBar(self.ScrollBox, self.ScrollBar, self.ScrollView);

	local function OnSelectionChanged(_, elementData, selected)
		local frame = self.ScrollBox:FindFrame(elementData);
		if selected then
			Registry:TriggerEvent(Events.CHAT_LOG_ENTRY_SELECTED, elementData.Index);
		end

		if frame then
			frame:SetSelected(selected);
		end
	end

	local flags = FlagsUtil.Combine(SelectionBehaviorFlags.MultiSelect, SelectionBehaviorFlags.Deselectable);
	self.SelectionBehavior = ScrollUtil.AddSelectionBehavior(self.ScrollBox, flags);
	self.SelectionBehavior:RegisterCallback(SelectionBehaviorMixin.Event.OnSelectionChanged, OnSelectionChanged, self);

	Registry:RegisterCallback(Events.CHAT_LOG_SESSION_SELECTED, self.OnSessionSelected, self);
	Registry:RegisterCallback(Events.CHAT_LOG_ENTRY_ADDED, self.OnChatLogEntryAdded, self);

	self.ScrollToEndButton:SetScript("OnClick", function()
		self.ScrollBox:ScrollToEnd();
	end);
	self.ScrollToEndButton.Anim.HideOnAnimFinish = true;
	self.CopyNotification.Anim.HideOnAnimFinish = true;

	self.ScrollBox:RegisterCallback(BaseScrollBoxEvents.OnScroll, self.OnScroll, self);

	Registry:RegisterCallback(Events.CHAT_LOG_SEARCH_QUERY_CHANGED, self.OnSearchQueryChanged, self);

	self.ScrollBox:SetPanExtent(75);

	--- auto scroll checkbox
	local autoScrollCheckbox = self.AutoScrollCheckbox;
	autoScrollCheckbox.Text:SetText("Auto-scroll");
	autoScrollCheckbox:SetChecked(Settings.GetSetting(Setting.ChatLogAutoScrollEnabled));
	autoScrollCheckbox:HookScript("OnClick", function()
		Settings.SetSetting(Setting.ChatLogAutoScrollEnabled, autoScrollCheckbox:GetChecked());
	end);
	autoScrollCheckbox:HookScript("OnEnter", function()
		GameTooltip:SetOwner(autoScrollCheckbox, "ANCHOR_TOPLEFT");
		GameTooltip:SetText(Strings.CHAT_LOG_AUTO_SCROLL_CHECKBOX_TOOLTIP, 1, 1, 1);
		GameTooltip:Show();
	end);
	autoScrollCheckbox:HookScript("OnLeave", function()
		GameTooltip:Hide();
	end);

	self:RegisterEvent("MODIFIER_STATE_CHANGED");
	Registry:RegisterCallback(Events.CHAT_LOG_TEXT_COPIED, self.OnChatLogTextCopied, self);
end

function ChatteryHistoryChatFrameMixin:OnEvent(event, ...)
	if self[event] then
		self[event](self, ...);
	end
end

local NO_PROPAGATE_KEYS = {
	LCTRL = true,
	RCTRL = true,
	A = true,
};

local CTRL_KEYS = {
	LCTRL = true,
	RCTRL = true,
};

function ChatteryHistoryChatFrameMixin:OnKeyDown(key)
	if not self:IsVisible() then
		return;
	end

	local propagate = NO_PROPAGATE_KEYS[key] == nil;
	if key == "A" and not IsControlKeyDown() then
		propagate = not propagate;
	end
	self:SetPropagateKeyboardInput(propagate)

	local hasSelection = self.SelectionBehavior:HasSelection();

	if CTRL_KEYS[key] then
		if hasSelection then
			self.PendingCopy = true;
			local selections = self.SelectionBehavior:GetSelectedElementData();
			local str = "";
			for _, entry in ipairs(selections) do
				if entry.RawText then
					str = str .. entry.RawText .. "\n";
				end
			end
			SetupClipboard(str);
		end
	end
end

function ChatteryHistoryChatFrameMixin:OnKeyUp(key)
	if not self:IsVisible() then
		return;
	end

	local pending, hasSelection = self.PendingCopy, self.SelectionBehavior:HasSelection();
	if IsControlKeyDown() and key == "A" then
		HideClipboard();

		for index, elementData in self.DataProvider:EnumerateEntireRange() do
			if not self.SelectionBehavior:IsElementDataSelected(elementData) and not elementData.IsHeader then
				self.SelectionBehavior:SelectElementData(elementData);
			end
		end
		local selections = self.SelectionBehavior:GetSelectedElementData();
		local str = "";
		for _, entry in ipairs(selections) do
			if entry.RawText then
				str = str .. entry.RawText .. "\n";
			end
		end

		SetupClipboard(str);
	end

	if CTRL_KEYS[key] then
		if pending and hasSelection then
			self.PendingCopy = false;
			HideClipboard();
		end
	end
end

function ChatteryHistoryChatFrameMixin:OnChatLogTextCopied(text)
	self.SelectionBehavior:ClearSelections();
	PlaySound(SOUNDKIT.TUTORIAL_POPUP);

	if self.WaitingOnCopyNotificationFade then
		return;
	end

	local isMultiLine = string.contains(text, "\n");
	local message = (isMultiLine and "Messages" or "Message") .. " copied to clipboard.";
	self.CopyNotification.Text:SetText(message);
	self.CopyNotification.Anim:SlideInFromRight();
	self.WaitingOnCopyNotificationFade = true;
	C_Timer.After(4, function()
		self.WaitingOnCopyNotificationFade = false;
		self.CopyNotification.Anim:SlideOutToRight();
	end);

	HideClipboard();
	self.LastSelection = nil;
end

function ChatteryHistoryChatFrameMixin:OnSessionSelected(sessionIndex)
	if sessionIndex == self.CurrentSession then
		return;
	end

	self.CurrentSession = sessionIndex;
	self:Refresh(true);
end

function ChatteryHistoryChatFrameMixin:OnScroll(scrollPercentage, visibleExtentPercentage)
	local button = self.ScrollToEndButton;
	local isShown = button:IsShown();

	local shouldShow;
	if visibleExtentPercentage >= 1 then
		shouldShow = false;
	elseif scrollPercentage < 0.95 then
		shouldShow = true;
	else
		shouldShow = false;
	end

	if shouldShow == isShown then
		return;
	end

	if shouldShow and not isShown then
		button.Anim:SlideInFromBottom();
	elseif not shouldShow and isShown then
		button.Anim:SlideOutToBottom();
	end
end

function ChatteryHistoryChatFrameMixin:OnSearchQueryChanged(queryText)
	local query = LogSearch.Compile(queryText);
	self.ActiveQuery = not query.IsEmpty and query or nil;
	self:Refresh(true);
end

function ChatteryHistoryChatFrameMixin:Refresh(scrollToEnd)
	if self.ActiveQuery then
		self:ShowSearchResults();
	elseif ChatLog.IsLiveSession(self.CurrentSession) then
		self:ShowAllSessions();
	else
		self:ShowSession(self.CurrentSession);
	end

	if scrollToEnd then
		self.ScrollBox:ScrollToEnd();
	end

	self.SelectionBehavior:ClearSelections();
end

---@return number[]
function ChatteryHistoryChatFrameMixin:GetScopeSessions()
	if not ChatLog.IsLiveSession(self.CurrentSession) then
		return { self.CurrentSession };
	end

	local indices = {};
	for _, session in ipairs(ChatLog.GetSessions()) do
		tinsert(indices, session.Index);
	end
	return indices;
end

---@param sessionIndex number
---@return boolean
function ChatteryHistoryChatFrameMixin:IsSessionInScope(sessionIndex)
	return sessionIndex == self.CurrentSession or ChatLog.IsLiveSession(self.CurrentSession);
end

---@param sessionIndex number
---@param entryIndex number
---@return ChatteryChatLogEntryInfo
local function CreateEntryRow(sessionIndex, entryIndex)
	local entry = ChatLog.GetEntryInfo(sessionIndex, entryIndex) --[[@as ChatteryChatLogEntryInfo]];
	entry.SessionIndex = sessionIndex;
	return entry;
end

function ChatteryHistoryChatFrameMixin:ShowSearchResults()
	self:ResetDataProvider();

	local entries = {};
	for _, result in ipairs(LogSearch.Run(self.ActiveQuery, self:GetScopeSessions())) do
		self:EnsureHeader(result.SessionIndex);
		tinsert(entries, CreateEntryRow(result.SessionIndex, result.EntryIndex));
	end

	self.DataProvider:InsertTable(entries);
end

function ChatteryHistoryChatFrameMixin:OnChatLogEntryAdded(sessionIndex, numEntries)
	if not self.DataProvider or not self:IsSessionInScope(sessionIndex) then
		return;
	end

	if self.ActiveQuery and not LogSearch.MatchesEntry(self.ActiveQuery, sessionIndex, numEntries) then
		return;
	end

	self:EnsureHeader(sessionIndex);
	self.DataProvider:Insert(CreateEntryRow(sessionIndex, numEntries));

	if Settings.GetSetting(Setting.ChatLogAutoScrollEnabled) then
		self.ScrollBox:ScrollToEnd();
	end
end

function ChatteryHistoryChatFrameMixin:ResetDataProvider()
	self.DataProvider = CreateDataProvider();
	self.DataProvider:SetSortComparator(function(a, b)
		local aSession, bSession = a.SessionIndex, b.SessionIndex;
		if aSession and bSession and aSession ~= bSession then
			return aSession < bSession;
		end

		if a.IsHeader ~= b.IsHeader then
			return a.IsHeader == true;
		end

		return a.Timestamp < b.Timestamp;
	end);

	self.HeaderSessions = {};
	self.ScrollView:SetDataProvider(self.DataProvider);
end

---@param sessionIndex number
function ChatteryHistoryChatFrameMixin:EnsureHeader(sessionIndex)
	if not self.HeaderSessions[sessionIndex] then
		self:AddHeader(sessionIndex);
	end
end

function ChatteryHistoryChatFrameMixin:AddHeader(sessionIndex)
	if not self.DataProvider then
		self:ResetDataProvider();
	end

	sessionIndex = sessionIndex or self.CurrentSession;
	local sessionInfo = ChatLog.GetSessionInfo(sessionIndex);
	local isCurrent = sessionInfo.IsCurrent;

	local startTime = Utils.FormatTime(sessionInfo.Start);
	local endTime;
	if sessionInfo.IsCurrent then
		endTime = "Now";
	else
		endTime = Utils.FormatTime(sessionInfo.End);
	end

	local descriptor = Utils.GetRelativeTimeDescription(sessionInfo.Start, sessionInfo.End);
	if descriptor == HONOR_TODAY and not isCurrent then
		descriptor = "Earlier " .. descriptor;
	end

	local text = format("%s | %s — %s", descriptor, startTime, endTime);
	local timestamp = isCurrent and math.huge or sessionInfo.Start;
	local data = {
		Text = text,
		Template = "ChatteryHistoryChatFrameHeaderTemplate",
		IsHeader = true,
		Timestamp = timestamp,
		SessionIndex = sessionIndex,
	};

	self.HeaderSessions[sessionIndex] = true;
	self.DataProvider:Insert(data);
end

function ChatteryHistoryChatFrameMixin:SetEntries(entries)
	self:ResetDataProvider();
	self:AddHeader();
	self.DataProvider:InsertTable(entries);
end

function ChatteryHistoryChatFrameMixin:ShowSession(sessionIndex)
	local entries = ChatLog.GetSessionEntries(sessionIndex);
	self:SetEntries(entries);
end

function ChatteryHistoryChatFrameMixin:ShowAllSessions()
	self:ResetDataProvider();

	local sessions = ChatLog.GetSessions();
	for _, session in ipairs(sessions) do
		self:AddHeader(session.Index);
		local entries = ChatLog.GetSessionEntries(session.Index);
		for _, entry in pairs(entries) do
			entry.SessionIndex = session.Index;
		end
		self.DataProvider:InsertTable(entries);
	end
end
