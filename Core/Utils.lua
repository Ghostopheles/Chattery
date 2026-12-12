---@class ChatteryUtils
local Utils = {};

function Utils.IsInOpenWorld()
    return not IsInInstance();
end

function Utils.IsInCombatInstance()
    local inInstance, instanceType = IsInInstance();
    return inInstance and instanceType ~= "neighborhood" and instanceType ~= "interior";
end

function Utils.IsInChatLockdown()
    local isRestricted = C_ChatInfo.InChatMessagingLockdown();
    return isRestricted;
end

function Utils.IsDelving()
	return select(4, GetInstanceInfo()) == "Delves";
end

function Utils.IsInGarrison()
	return C_Garrison.IsOnGarrisonMap() or C_Garrison.IsOnShipyardMap();
end

-- returns true if the user is in a situation in which /say (and friends) will require hardware input, probably
function Utils.IsInPrecariousSituation()
	return Utils.IsInOpenWorld() or (Utils.IsDelving() or Utils.IsInGarrison());
end

---@param playerName string
function Utils.PlayerIsMe(playerName)
	if RegionalUniqueNamesEnabled() then
		local first, surname = NameUtil.SplitPlayerNameIntoParts(playerName);
		return NameUtil.IsPlayerMe(first, surname);
	else
		local name, realm = UnitFullName("player");
		local fullName = (realm and realm ~= "") and format("%s-%s", name, realm) or name;
		return playerName == name or playerName == fullName;
	end
end

---@param startTimestamp number
---@param endTimestamp number
---@return number diff
function Utils.GetDaysDifference(startTimestamp, endTimestamp)
	local startDate = C_DateAndTime.GetCalendarTimeFromEpoch(startTimestamp * 1000000);
	local endDate = C_DateAndTime.GetCalendarTimeFromEpoch(endTimestamp * 1000000);
	return endDate.monthDay - startDate.monthDay;
end

---@param timestamp number
---@param timeStyle Enum.DateTimeStyle?
---@param timeZone string?
function Utils.FormatTime(timestamp, timeStyle, timeZone)
	timeStyle = timeStyle or Enum.DateTimeStyle.Short;
	timeZone = timeZone or "";
	local time = C_Intl.FormatTime(timestamp, timeStyle, timeZone);

	-- cleanup the evil square
	time = time:gsub("\226\128\175", " "):gsub("\194\160", " ");
	return time;
end

---@param timestamp number
---@param dateStyle Enum.DateTimeStyle?
---@param timeStyle Enum.DateTimeStyle?
---@param timeZone string?
function Utils.FormatDateTime(timestamp, dateStyle, timeStyle, timeZone)
	timeStyle = timeStyle or Enum.DateTimeStyle.Short;
	timeZone = timeZone or "";
	local time = C_Intl.FormatDateTime(timestamp, timeStyle, timeStyle, timeZone);

	-- cleanup the evil square
	time = time:gsub("\226\128\175", " "):gsub("\194\160", " ");
	return time;
end

---@param startTimestamp number
---@param endTimestamp number
---@param timeStyle Enum.DateTimeStyle?
---@return string
function Utils.GetRelativeTimeDescription(startTimestamp, endTimestamp, timeStyle)
	local diff = Utils.GetDaysDifference(startTimestamp, endTimestamp);

	maxDays = maxDays or 5;
	local descriptor;
	if diff == 0 then
		descriptor = HONOR_TODAY;
	elseif diff == 1 then
		descriptor = HONOR_YESTERDAY;
	elseif diff <= maxDays then
		descriptor = format("%d days ago", diff);
	else
		timeStyle = timeStyle or Enum.DateTimeStyle.Short;
		descriptor = C_Intl.FormatDateTime(startTimestamp, timeStyle, timeStyle, "");
		descriptor = descriptor:gsub("\226\128\175", " "):gsub("\194\160", " ");
	end

	return descriptor;
end

------------

Chattery.Utils = Utils;
