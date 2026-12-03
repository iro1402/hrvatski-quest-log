local _, Q = ...
QuestHrvatski = Q
-- Use the client font with confirmed Croatian glyphs at a more readable size.
Q.hrFont = "Fonts\\ARIALN.TTF"
Q.hrFontScale = 1.2
Q.originals = setmetatable({}, {__mode = "k"})
Q.hooked = setmetatable({}, {__mode = "k"})
Q.bindings = setmetatable({}, {__mode = "k"})
Q.fonts = setmetatable({}, {__mode = "k"})
Q.phase = "accept"
local function db()
    QuestHrvatskiDB = QuestHrvatskiDB or {}
    local d = QuestHrvatskiDB
    if d.enabled == nil then d.enabled = true end
    d.captured = d.captured or {}
    return d
end
Q.DB = db

local classesHR = {
    warrior = {"ratnik", "ratnica"}, paladin = {"paladin", "paladinka"},
    hunter = {"lovac", "lovkinja"}, rogue = {"lupež", "lupežica"},
    priest = {"svećenik", "svećenica"}, shaman = {"šaman", "šamanka"},
    mage = {"mag", "čarobnica"}, warlock = {"vještac", "vještica"},
    druid = {"druid", "druidica"}, ["death knight"] = {"vitez smrti", "vitezica smrti"},
}
local racesHR = {
    human = {"čovjek", "čovjek"}, dwarf = {"patuljak", "patuljčica"},
    ["night elf"] = {"noćni vilenjak", "noćna vilenjakinja"}, gnome = {"gnom", "gnomkinja"},
    orc = {"ork", "orkinja"}, undead = {"nemrtvi", "nemrtva"}, scourge = {"nemrtvi", "nemrtva"},
    tauren = {"tauren", "taurenka"}, troll = {"trol", "trolkinja"},
    ["blood elf"] = {"krvavi vilenjak", "krvava vilenjakinja"},
    goblin = {"goblin", "goblinka"}, skyborne = {"Skyborne", "Skyborne"},
}

function Q:Format(text, translated, sourceName)
    if type(text) ~= "string" then return text end
    local name = sourceName or (UnitName and UnitName("player") or "junak")
    local class = string.lower(UnitClass and UnitClass("player") or "warrior")
    local race = string.lower(UnitRace and UnitRace("player") or "dwarf")
    local female = UnitSex and UnitSex("player") == 3
    if translated then
        local index = female and 2 or 1
        class = classesHR[class] and classesHR[class][index] or class
        race = racesHR[race] and racesHR[race][index] or race
    end
    -- A few confirmed legacy quest sources use angle-bracket placeholders.
    -- Expand only these known markers; narrative stage directions stay intact.
    text = text:gsub("<[Nn][Aa][Mm][Ee]>", function() return name end)
        :gsub("<[Cc][Ll][Aa][Ss][Ss]>", function() return class end)
        :gsub("<[Rr][Aa][Cc][Ee]>", function() return race end)
        :gsub("<[Ff]ella/[Ll]ady>", female and "lady" or "fella")
        :gsub("<[Ll]ad/[Ll]ass>", female and "lass" or "lad")
    text = text:gsub("%$[Bb]", "\n"):gsub("%$[Nn]", function() return name end)
        :gsub("%$[Cc]", function() return class end):gsub("%$[Rr]", function() return race end)
    text = text:gsub("%$[Gg]%s*([^:;]*):([^;]*);", function(m, f)
        local value = UnitSex and UnitSex("player") == 3 and f or m
        return value:match("^%s*(.-)%s*$")
    end)
    return text
end

local function normalize(text)
    return type(text) == "string" and text:gsub("\r", ""):gsub("%s+", " "):match("^%s*(.-)%s*$") or ""
end

-- Only the player-name substitution may change case. Every other word, ID,
-- number, class/race and punctuation still has to match the recorded source.
function Q:SourceTextMatches(source, original)
    if type(source) ~= "string" or type(original) ~= "string" then return false end
    local actual = normalize(original)
    if normalize(self:Format(source)) == actual then return true end
    if not (source:find("%$[Nn]") or source:find("<[Nn][Aa][Mm][Ee]>")) then return false end
    local name = UnitName and UnitName("player") or "junak"
    local upper = (strupper or string.upper)(name)
    local lower = (strlower or string.lower)(name)
    return normalize(self:Format(source, false, upper)) == actual
        or normalize(self:Format(source, false, lower)) == actual
end

local function visible(frame)
    if not frame then return false end
    if frame.IsVisible then return frame:IsVisible() end
    return frame.IsShown and frame:IsShown()
end

-- Only the confirmed Blizzard dungeon-title prefix is presentation metadata.
-- The linked quest ID must agree with the actual quest context.
local function titleParts(id, text)
    if type(text) ~= "string" then return "", text end
    local prefix, linkedID, label = text:match("^(|HDungeon:(%d+)|h|A:questlog%-questtypeicon%-dungeon:%d+:%d+:%-?%d+:%-?%d+|a|h%s*)(.*)$")
    if prefix and tonumber(linkedID) == tonumber(id) then return prefix, label end
    -- Let Blizzard confirm other title decorations (for example recurring quests).
    -- Match the complete decorated canonical title for this ID, retaining its prefix.
    local row = Q.translations and Q.translations[tonumber(id)]
    local source = row and row.source and row.source.title
    if source and type(QuestUtils_DecorateQuestText) == "function" then
        source = Q:Format(source)
        local ok, decorated = pcall(QuestUtils_DecorateQuestText, tonumber(id), source, true)
        if ok and decorated == text and #source > 0 and text:sub(-#source) == source then
            return text:sub(1, #text - #source), source
        end
    end
    return "", text
end

function Q:MatchesSource(row, field, original, id)
    if field == "title" and id then original = select(2, titleParts(id, original)) end
    local expected = row.source and row.source[field]
    if not expected or self:SourceTextMatches(expected, original) then return true end
    -- Some API surfaces retain the literal legacy marker; accept only the
    -- exact confirmed raw source for this quest and field as well.
    local lower = expected:lower()
    if (lower:find("<name>", 1, true) or lower:find("<class>", 1, true) or lower:find("<race>", 1, true)
        or lower:find("<fella/lady>", 1, true) or lower:find("<lad/lass>", 1, true))
        and normalize(expected) == normalize(original) then return true end
    local variants = id and self.sourceVariants and self.sourceVariants[tonumber(id)]
    for _, source in ipairs(variants and variants[field] or {}) do
        if self:SourceTextMatches(source, original) then return true end
    end
    return false
end

function Q:Translate(id, field, original)
    if not db().enabled or type(original) ~= "string" or original == "" then return original end
    local row = self.translations[tonumber(id)]
    if not row or not row[field] then return original end
    -- A changed Forever quest must never receive an older, mismatched story.
    if not self:MatchesSource(row, field, original, id) then return original end
    local prefix = field == "title" and titleParts(id, original) or ""
    return prefix .. self:Format(row[field], true)
end

function Q:Context()
    local greeting = QuestFrameGreetingPanel or QuestFrame and QuestFrame.GreetingPanel
    if greeting and greeting.IsVisible and greeting:IsVisible() then return nil, "greeting" end
    if QuestFrame and QuestFrame:IsShown() then
        local id = GetQuestID and GetQuestID()
        local phase = self.phase
        -- IsShown on a scroll child can stay true while its parent panel is hidden.
        if visible(QuestFrameDetailPanel) then phase = "accept"
        elseif visible(QuestFrameRewardPanel) then phase = "complete"
        elseif visible(QuestFrameProgressPanel) then phase = "progress"
        elseif visible(QuestProgressFrame) then phase = "progress"
        elseif visible(QuestRewardScrollFrame) then phase = "complete" end
        if id and id > 0 then return id, phase end
    end
    if QuestMapFrame and QuestMapFrame:IsShown() then
        local id = QuestMapFrame.DetailsFrame and QuestMapFrame.DetailsFrame.questID
        if not id and C_QuestLog and C_QuestLog.GetSelectedQuest then id = C_QuestLog.GetSelectedQuest() end
        if id and id > 0 then return id, "log" end
    end
    if QuestLogFrame and QuestLogFrame:IsShown() and GetQuestLogSelection and GetQuestLogTitle then
        local _, _, _, _, _, _, _, id = GetQuestLogTitle(GetQuestLogSelection())
        if id and id > 0 then return id, "log" end
    end
end

function Q:BodyField(id, phase, text)
    local preferred = (phase == "log" or phase == "accept") and "accept" or phase
    local row = self.translations[id]
    -- During panel transitions the event may arrive after Blizzard writes text.
    -- A match against the known original identifies its stage unambiguously.
    if row and row.source then
        for _, field in ipairs({preferred, "accept", "complete", "progress"}) do
            if row.source[field] and self:MatchesSource(row, field, text, id) then return field end
        end
    end
    return preferred
end

function Q:RepairCaptures()
    for id, captured in pairs(db().captured) do
        local row = self.translations[tonumber(id)]
        if row and row.source and row.source.accept and row.source.complete and captured.complete then
            local text = normalize(captured.complete)
            if text == normalize(self:Format(row.source.accept)) and text ~= normalize(self:Format(row.source.complete)) then
                captured.complete = nil
            end
        end
    end
end

function Q:Capture(id, field, text)
    if not id or type(text) ~= "string" or text == "" or #text > 40000 then return end
    local d = db()
    local key = tostring(id)
    local row = d.captured[key]
    if not row then
        -- Bound growth, while continuing to update existing quests.
        local n = 0
        for _ in pairs(d.captured) do n = n + 1 end
        if n >= 12000 then return end
        row = {}; d.captured[key] = row
    end
    row[field] = text
    row.locale = GetLocale and GetLocale() or "enUS"
end

-- Read original game text at dialogue events, including quests Zygor handles quickly.
-- This also works when another addon replaces the standard quest FontStrings.
function Q:CaptureDialogue(phase)
    local id = GetQuestID and GetQuestID()
    if not id or id <= 0 then return end
    if GetTitleText then self:Capture(id, "title", GetTitleText()) end
    if phase == "accept" then
        if GetQuestText then self:Capture(id, "accept", GetQuestText()) end
        if GetObjectiveText then self:Capture(id, "objectives", GetObjectiveText()) end
    elseif phase == "progress" then
        if GetProgressText then self:Capture(id, "progress", GetProgressText()) end
    elseif phase == "complete" then
        if GetRewardText then self:Capture(id, "complete", GetRewardText()) end
    end
end

function Q:OnText(frame, field, original)
    if self.changing then return end
    local previous = self.originals[frame]
    local id, phase = self:Context()
    if previous and previous.id == id and original == previous.translated and original ~= previous.original then return end
    if not id then self.originals[frame] = nil; return end
    local declaredField = field
    if field == "body" then field = self:BodyField(id, phase, original) end
    self:Capture(id, field, original)
    local translated = self:Translate(id, field, original)
    self.originals[frame] = {id = id, field = field, declaredField = declaredField, original = original, translated = translated}
    if frame.GetFont and frame.SetFont then
        if translated ~= original then
            if not self.fonts[frame] then self.fonts[frame] = {frame:GetFont()} end
            local font = self.fonts[frame]
            if font[2] then frame:SetFont(self.hrFont, font[2] * self.hrFontScale, font[3] or "") end
        elseif self.fonts[frame] then
            frame:SetFont(unpack(self.fonts[frame])); self.fonts[frame] = nil
        end
    end
    if translated ~= original then
        self.changing = true
        frame:SetText(translated)
        self.changing = false
    end
end

function Q:HookText(frame, field)
    if not frame or not frame.SetText or self.hooked[frame] then return end
    self.bindings[frame] = field
    self.hooked[frame] = true
    hooksecurefunc(frame, "SetText", function(f, text) Q:OnText(f, field, text) end)
end

function Q:InstallHooks()
    if self.InstallDialogueUI then self:InstallDialogueUI() end
    if self.InstallGreetingHooks then self:InstallGreetingHooks() end
    if QuestInfo_Display and not self.displayHooked then
        self.displayHooked = true
        hooksecurefunc("QuestInfo_Display", function(...)
            Q.displayArgs = {...}
            Q.displayID, Q.displayPhase = Q:Context()
        end)
    end
    self:HookText(QuestInfoTitleHeader, "title")
    self:HookText(QuestInfoDescriptionText, "body")
    self:HookText(QuestInfoObjectivesText, "objectives")
    self:HookText(QuestInfoRewardText, "complete")
    self:HookText(QuestProgressTitleText, "title")
    self:HookText(QuestProgressText, "progress")
    self:HookText(QuestRewardTitleText, "title")
    self:HookText(QuestRewardText, "complete")
    self:HookText(QuestLogQuestTitle, "title")
    self:HookText(QuestLogQuestDescription, "accept")
    self:HookText(QuestLogObjectivesText, "objectives")
    local details = QuestMapFrame and QuestMapFrame.DetailsFrame
    local child = details and details.ScrollFrame and details.ScrollFrame.Child
    if child then
        self:HookText(child.Title, "title")
        self:HookText(child.DescriptionText, "accept")
        self:HookText(child.ObjectivesText, "objectives")
    end
    if self.EnsureMapButton then self:EnsureMapButton() end
end

function Q:Refresh()
    self:InstallHooks()
    local id = self:Context()
    if id then for frame, field in pairs(self.bindings) do
        -- Blizzard can populate FontStrings before our context exists, or through
        -- native code which does not call a hooked Lua SetText member.
        local visible = not frame.IsVisible or frame:IsVisible()
        if visible and frame.GetText then
            local row = self.originals[frame]
            local text = frame:GetText()
            if row and row.id == id and text == row.translated then text = row.original end
            self:OnText(frame, field, text)
            if not db().enabled and row and row.id == id then
                self.changing = true; frame:SetText(text); self.changing = false
            end
        end
    end end
    if self.UpdateButton then self:UpdateButton() end
    if self.RefreshGreeting then self:RefreshGreeting() end
end

function Q:SetEnabled(value)
    db().enabled = value and true or false
    self:Refresh()
    if self.RefreshDialogueUI then self:RefreshDialogueUI() end
    -- Re-run Blizzard layout so a longer translation also receives scroll space.
    local id, phase = self:Context()
    if id and self.displayID == id and self.displayPhase == phase and self.displayArgs and QuestInfo_Display then
        QuestInfo_Display(unpack(self.displayArgs))
    end
    if QuestMapFrame_UpdateQuestDetails and QuestMapFrame and QuestMapFrame:IsShown() then
        QuestMapFrame_UpdateQuestDetails()
    end
end

function Q:Status()
    local n = 0; for _ in pairs(self.translations) do n = n + 1 end
    print("Hrvatski Quest Log: " .. n .. " prevedenih questova. Jezik: " .. (db().enabled and "HR" or "EN") .. ". /qhr help")
end

local frame = CreateFrame("Frame")
Q.events = frame
for _, event in ipairs({"ADDON_LOADED", "PLAYER_LOGIN", "GOSSIP_SHOW", "QUEST_GREETING", "QUEST_DETAIL", "QUEST_PROGRESS", "QUEST_COMPLETE", "QUEST_FINISHED", "QUEST_LOG_UPDATE"}) do
    frame:RegisterEvent(event)
end
frame:SetScript("OnEvent", function(_, event)
    db()
    if event == "QUEST_DETAIL" then Q.phase = "accept"
    elseif event == "QUEST_PROGRESS" then Q.phase = "progress"
    elseif event == "QUEST_COMPLETE" then Q.phase = "complete" end
    if event == "QUEST_DETAIL" or event == "QUEST_PROGRESS" or event == "QUEST_COMPLETE" then
        Q:CaptureDialogue(Q.phase)
    end
    Q:InstallHooks()
    if event == "PLAYER_LOGIN" then Q:RepairCaptures(); Q:CreateUI(); Q:Status() end
    if C_Timer and C_Timer.After then
        C_Timer.After(0, function() Q:Refresh() end)
    else Q:Refresh() end
end)

SLASH_QUESTHRVATSKI1 = "/qhr"
SlashCmdList.QUESTHRVATSKI = function(message)
    local command, rest = (message or ""):match("^%s*(%S*)%s*(.-)%s*$")
    command = command:lower()
    if command == "en" then Q:SetEnabled(false)
    elseif command == "hr" then Q:SetEnabled(true)
    elseif command == "show" then Q:ShowQuest(tonumber(rest))
    elseif command == "export" then Q:ShowExport()
    elseif command == "status" then Q:Status()
    elseif command == "help" then print("/qhr hr | en | show [questID] | export | status. Bez naredbe: HR/EN.")
    else Q:SetEnabled(not db().enabled) end
end
