local Events = Chattery.Events;
local Registry = Chattery.EventRegistry;
local ChatLog = Chattery.ChatLog;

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
end

function ChatteryHistorySearchBarMixin:OnTextChanged(userInput)
	local text = self.EditBox:GetText();
	self.EditBox.Instructions:SetShown(not text or text == "");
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

function ChatteryHistorySearchBarMixin:Search(query)
	if not query or query == "" then
		return;
	end
end

------------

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
    end
    self.ScrollView:SetElementInitializer("ChatteryHistoryChatLineTemplate", Initializer);

	self.ScrollBar.canInterpolateScroll = true;
	self.ScrollBox.canInterpolateScroll = true;

	ScrollUtil.InitScrollBoxListWithScrollBar(self.ScrollBox, self.ScrollBar, self.ScrollView);

	local function OnSelectionChanged(_, elementData, selected)
		local frame = self.ScrollBox:FindFrame(elementData);
		if selected then
		end

		if frame then
		end
	end

	self.SelectionBehavior = ScrollUtil.AddSelectionBehavior(self.ScrollBox, SelectionBehaviorFlags.Intrusive);
	self.SelectionBehavior:RegisterCallback(SelectionBehaviorMixin.Event.OnSelectionChanged, OnSelectionChanged, self);

	Registry:RegisterCallback(Events.CHAT_LOG_SESSION_SELECTED, self.OnSessionSelected, self);
	Registry:RegisterCallback(Events.CHAT_LOG_ENTRY_ADDED, self.OnChatLogEntryAdded, self);
end

function ChatteryHistoryChatFrameMixin:OnSessionSelected(sessionIndex)
	if self.CurrentSession == sessionIndex then
		return;
	end

	local entries = ChatLog.GetSessionEntries(sessionIndex);
	self:SetEntries(entries);
end

function ChatteryHistoryChatFrameMixin:OnChatLogEntryAdded(sessionIndex, numEntries)
	local entries = ChatLog.GetSessionEntries(sessionIndex);
	self:SetEntries(entries);
end

function ChatteryHistoryChatFrameMixin:SetEntries(entries)
	self.DataProvider = CreateDataProvider(entries);

	local retainScrollPosition = true;
	self.ScrollView:SetDataProvider(self.DataProvider, retainScrollPosition);
end
