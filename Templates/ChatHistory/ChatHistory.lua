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

    -- content layout stuff
    self.ContentInitialAnchor = AnchorUtil.CreateAnchor("TOPLEFT", self.Content, "TOPLEFT", 25, 0);

    local direction = GridLayoutMixin.Direction.BottomToTop;
    local stride = 20;
    local paddingX = 5;
    local paddingY = 5;
    self.ContentGridLayout = AnchorUtil.CreateGridLayout(direction, stride, paddingX, paddingY);

    self.Anim.HideOnAnimFinish = true;
end

function ChatteryHistoryFrameMixin:ToggleShown()
    if self:IsShown() then
        self.Anim:SlideOutToBottom();
    else
        self.Anim:SlideInFromBottom();
    end
end

------------

function Chattery_ToggleHistoryFrame()
    ChatteryHistoryFrame:ToggleShown();
end

SLASH_HISTORY1 = "/history";
SlashCmdList["HISTORY"] = Chattery_ToggleHistoryFrame;
