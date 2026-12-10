local Events = Chattery.Events;
local Registry = Chattery.EventRegistry;

------------

ChatteryHistorySidebarMixin = {};

function ChatteryHistorySidebarMixin:OnLoad()
	local anchorsWithScrollBar = {
        CreateAnchor("TOPLEFT", self.HeaderText, "BOTTOMLEFT", -5, -10),
        CreateAnchor("TOPRIGHT", self.ScrollBar, "TOPLEFT", -5, -5),
        CreateAnchor("BOTTOM", self, "BOTTOM", 0, 5);
    };

    local anchorsWithoutScrollBar = {
        anchorsWithScrollBar[1],
		CreateAnchor("BOTTOMRIGHT", self, "BOTTOMRIGHT", -10, 0);
    };

    ScrollUtil.AddManagedScrollBarVisibilityBehavior(self.ScrollBox, self.ScrollBar, anchorsWithScrollBar, anchorsWithoutScrollBar);

    self.ScrollView = CreateScrollBoxListLinearView();

	---@param frame ChatteryHistorySessionButtonTemplate
	---@param data ChatteryChatLogSessionInfo
    local function Initializer(frame, data)
		frame:Init(data);
		frame:SetScript("OnClick", function()
			self.SelectionBehavior:Select(frame);
		end);
    end
    self.ScrollView:SetElementInitializer("ChatteryHistorySessionButtonTemplate", Initializer);

	self.ScrollBar.canInterpolateScroll = true;
	self.ScrollBox.canInterpolateScroll = true;

	ScrollUtil.InitScrollBoxListWithScrollBar(self.ScrollBox, self.ScrollBar, self.ScrollView);

	local function OnSelectionChanged(_, elementData, selected)
		-- TODO: add visuals to selection
		if selected then
			Registry:TriggerEvent(Events.CHAT_LOG_SESSION_SELECTED, elementData.Index);
		end
	end

	self.SelectionBehavior = ScrollUtil.AddSelectionBehavior(self.ScrollBox);
	self.SelectionBehavior:RegisterCallback(SelectionBehaviorMixin.Event.OnSelectionChanged, OnSelectionChanged);

	Registry:RegisterCallback(Events.CHAT_LOG_ENTRY_ADDED, self.OnChatLogEntryAdded, self);
end

---@param sessionIndex number
---@param numEntries number
function ChatteryHistorySidebarMixin:OnChatLogEntryAdded(sessionIndex, numEntries)
	if not self.DataProvider then
		return;
	end

	local data = self.DataProvider:FindElementDataByPredicate(function(session)
		return session.Index == sessionIndex;
	end);
	if not data then
		return;
	end

	data.EntryCount = numEntries;

	local frame = self.ScrollBox:FindFrame(data);
	if frame then
		frame:SetNumEntries(numEntries);
	end
end

function ChatteryHistorySidebarMixin:Reset()
	self.DataProvider = CreateDataProvider();
	self.ScrollView:SetDataProvider(self.DataProvider);
end

function ChatteryHistorySidebarMixin:AddSession(session)
	if not self.DataProvider then
		self:Reset();
	end

	self.DataProvider:Insert(session);
end

function ChatteryHistorySidebarMixin:AddSessions(sessions)
	if not self.DataProvider then
		self:Reset();
	end

	self.DataProvider:InsertTable(sessions);
end
