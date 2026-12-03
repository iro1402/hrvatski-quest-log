local _, Q = ...

-- Dialogue UI owns its layout. Feed its public translator API rather than
-- replacing GetQuestText/GetRewardText or writing into pooled paragraphs.
function Q:DialogueQuestData(id)
    if not self.DB().enabled or tonumber(id) ~= (GetQuestID and GetQuestID()) then return end
    local row = self.translations[tonumber(id)]
    if not row then return end
    local data, any = {}, false
    local fields = {
        {"title", "title", GetTitleText},
        {"description", "accept", GetQuestText},
        {"objective", "objectives", GetObjectiveText},
        {"progress", "progress", GetProgressText},
        {"completion", "complete", GetRewardText},
    }
    for _, item in ipairs(fields) do
        local original = item[3] and item[3]()
        if type(original) == "string" then
            local text = self:Translate(id, item[2], original)
            data[item[1]] = text
            if text ~= original then any = true end
        end
    end
    if any then return data end
end

local function croatianFont(fs)
    if fs and fs.GetFont and fs.SetFont then
        local _, size, flags = fs:GetFont()
        if size then fs:SetFont("Fonts\\ARIALN.TTF", size, flags or "") end
    end
end

local function installMenuButton(button)
    if not button or not button.SetQuestName or button.qhrNameHooked then return end
    button.qhrNameHooked = true
    local original = button.SetQuestName
    button.SetQuestName = function(self, info, ...)
        local fs = self.Name
        if self.qhrMenuFont and fs and fs.GetFont and fs.SetFont then
            if fs:GetFont() == "Fonts\\ARIALN.TTF" then fs:SetFont(unpack(self.qhrMenuFont)) end
            self.qhrMenuFont = nil
        end
        local title = Q.DB().enabled and info and Q:MenuTitle(info.questID, info.title)
        if title then
            -- Do not change questInfo, its metatable, selection ID or click action.
            local display = {}
            for key, value in pairs(info) do display[key] = value end
            display.title = title
            if fs and fs.GetFont then self.qhrMenuFont = {fs:GetFont()} end
            croatianFont(self.Name)
            return original(self, display, ...)
        end
        return original(self, info, ...)
    end
end

function Q:InstallDialogueUI()
    local api = DialogueUIAPI
    if api and type(api.SetTranslator) == "function" and not self.dialogueTranslatorInstalled then
        self.dialogueTranslatorInstalled = true
        api.SetTranslator({
            name = "Hrvatski Quest Log",
            font = "Fonts\\ARIALN.TTF",
            questDataGetter = function(id) return Q:DialogueQuestData(id) end,
        })
    end

    local frame = DUIQuestFrame
    if not frame or self.dialogueFrame == frame then return end
    self.dialogueFrame = frame
    -- Gossip is not covered by SetTranslator. Translate the complete confirmed
    -- greeting before Dialogue UI splits it and measures each paragraph.
    if frame.FormatParagraph and frame.AcquireLeftFontString then
        local format = frame.FormatParagraph
        local acquire = frame.AcquireLeftFontString
        frame.AcquireLeftFontString = function(self, ...)
            local fs = acquire(self, ...)
            if self.qhrGreetingFont then croatianFont(fs) end
            return fs
        end
        frame.FormatParagraph = function(self, offset, text, ...)
            local english
            if self.handler == "HandleGossip" then
                english = C_GossipInfo and C_GossipInfo.GetText and C_GossipInfo.GetText()
                    or GetGossipText and GetGossipText()
            elseif self.handler == "HandleQuestGreeting" then
                english = GetGreetingText and GetGreetingText()
            end
            local translated = type(english) == "string" and Q:GreetingTranslation(english)
            local prefix = ""
            -- Preserve the optional NPC name; never search/replace substrings
            -- inside unknown gossip, confirmation prompts, or hint text.
            if type(text) == "string" and text ~= english and UnitName then
                local name = UnitName("npc")
                if name and text == name .. ": " .. (english or "") then prefix = name .. ": " end
            end
            local use = Q.DB().enabled and translated and translated ~= english and text == prefix .. english
            local previous = self.qhrGreetingFont
            self.qhrGreetingFont = use
            local a, b, c = format(self, offset, use and prefix .. translated or text, ...)
            self.qhrGreetingFont = previous
            return a, b, c
        end
    end
    if frame.AcquireOptionButton then
        local acquire = frame.AcquireOptionButton
        frame.AcquireOptionButton = function(self, ...)
            local button = acquire(self, ...)
            installMenuButton(button)
            return button
        end
    end
end

function Q:RefreshDialogueUI()
    local frame = self.dialogueFrame
    if frame and frame.IsShown and frame:IsShown() and frame.OnSettingsChanged then
        -- Let Dialogue UI rebuild its own scroll range, rewards and buttons.
        frame:OnSettingsChanged()
    end
end
