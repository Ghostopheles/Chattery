---@class ChatteryStringBuilderMeta : ChatteryStringBuilder
local StringBuilderMeta = {};

function StringBuilderMeta:__tostring()
	local string = "";
	for _, part in ipairs(self.__parts) do
		if string ~= "" and self.__separator then
			string = string .. self.__separator;
		end
		string = string .. part;
	end
	if self.__multi > 0 then
		string = strrep(string, self.__multi);
	end

	if self.__color then
		string = self.__color:WrapTextInColorCode(string);
	end
	return string;
end

---@param other ChatteryStringBuilder | string | number
function StringBuilderMeta:__add(other)
	local otherType = type(other);
	if otherType ~= "string" and otherType ~= "number" then
		assert(other.__stringbuilder, "Can only add strings, numbers and other StringBuilders via addition.");
	end

	if otherType == "string" then
		self:Append(other);
	elseif otherType == "number" then
		self:Append(tostring(other));
	else
		self:Append(unpack(other.__parts));
	end
	return self;
end

---@param value number
function StringBuilderMeta:__mul(value)
	assert(value > 0, "Cannot multiply a string by a value less than 0.");

	if self.__multi == 0 then
		self.__multi = value;
	else
		self.__multi = self.__multi * value;
	end
	return self;
end

function StringBuilderMeta:__concat(other)
	return self + other;
end

function StringBuilderMeta:__call()
	return tostring(self);
end

function StringBuilderMeta:__len()
	local str = tostring(self);
	return #str;
end

------------

---@class ChatteryStringBuilder
local StringBuilder = {};

function StringBuilder.New(baseString)
	local t = CreateFromMixins(StringBuilder);
	t = setmetatable(t, StringBuilderMeta);
	t.__stringbuilder = true;
	t.__parts = {baseString};
	t.__multi = 0;
	t.__separator = "";
	t.__color = nil;
	return t;
end

---@param ... string
function StringBuilder:Append(...)
	local parts = {...};
	for _, part in ipairs(parts) do
		tinsert(self.__parts, part);
	end
	return self;
end

---@param part string
---@param bool boolean
function StringBuilder:AppendIf(part, bool)
	if bool then
		self:Append(part);
	end
	return self;
end

---@param part string
---@param color ColorMixin
function StringBuilder:AppendWithColor(part, color)
	assert(color, "A ColorMixin is required.");
	tinsert(self.__parts, color:WrapTextInColorCode(part));
	return self;
end

function StringBuilder:Space()
	return self:Append(" ");
end

---@param separator string?
function StringBuilder:SetSeparator(separator)
	self.__separator = separator;
end

---@return string?
function StringBuilder:GetSeparator()
	return self.__separator;
end

---@param color ColorMixin?
function StringBuilder:SetColor(color)
	self.__color = color;
end

---@return ColorMixin? color
function StringBuilder:GetColor()
	return self.__color;
end

------------

Chattery.StringBuilder = StringBuilder;
