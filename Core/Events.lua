---@enum ChatteryEvents
local Events = {
    SHOW_HARDWARE_INPUT_PROMPT = "SHOW_HARDWARE_INPUT_PROMPT",
    HIDE_HARDWARE_INPUT_PROMPT = "HIDE_HARDWARE_INPUT_PROMPT",
	SHOW_WAITING_MESSAGE = "SHOW_WAITING_MESSAGE",
	HIDE_WAITING_MESSAGE = "HIDE_WAITING_MESSAGE",
    MESSAGE_SENT = "MESSAGE_SENT",
    SETTING_CHANGED = "SETTING_CHANGED",
	ACTIVE_CHAT_TYPE_CHANGED = "ACTIVE_CHAT_TYPE_CHANGED",
	CHAT_EDIT_BOX_LIMITS_CHANGED = "CHAT_EDIT_BOX_LIMITS_CHANGED",
	CHAT_LOG_ENTRY_ADDED = "CHAT_LOG_ENTRY_ADDED",
	CHAT_LOG_ENTRY_SELECTED = "CHAT_LOG_ENTRY_SELECTED",
	CHAT_LOG_TEXT_COPIED = "CHAT_LOG_TEXT_COPIED",
	CHAT_LOG_SESSION_CREATED = "CHAT_LOG_SESSION_CREATED",
	CHAT_LOG_SESSION_SELECTED = "CHAT_LOG_SESSION_SELECTED",
	CHAT_LOG_SEARCH_QUERY_CHANGED = "CHAT_LOG_SEARCH_QUERY_CHANGED",
	CHAT_LOG_SET_SEARCH_QUERY = "CHAT_LOG_SET_SEARCH_QUERY"
};

---@class ChatteryEventRegistry : CallbackRegistryMixin
local Registry = CreateFromMixins(CallbackRegistryMixin);
Registry:OnLoad();
Registry.Event = Events;

--@do-not-package@
local function OnCallbackEventFired(registry, event, ...)
	if not EventTrace or not EventTrace.LogLine then
		return;
	end

	local qualifiedEventName = "Chattery_" .. event;

	if not EventTrace:CanLogEvent(qualifiedEventName) or not EventTrace:IsLoggingCREvents() then
		return;
	end

	local registryText = format("[%s]", Chattery.GetColoredAddonName());

	local elementData = {
		event = qualifiedEventName,
		args = SafePack(...),
		displayEvent = string.join(" ", event, TRANSMOGRIFY_FONT_COLOR:WrapTextInColorCode("(Chattery)")),
		displayMessage = string.join(" ", event, registryText),
	};

	EventTrace:LogLine(elementData);
end

hooksecurefunc(Registry, "TriggerEvent", OnCallbackEventFired);
--@end-do-not-package@

------------

Chattery.Events = Events;
Chattery.EventRegistry = Registry;
