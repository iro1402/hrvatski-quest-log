local _, Q = ...

local function button(parent, label, x, callback)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetSize(90, 24); b:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", x, 10)
    b:SetText(label); b:SetScript("OnClick", callback)
    return b
end

local function languageButton(parent, name)
    local b = CreateFrame("Button", name, parent, "UIPanelButtonTemplate")
    b:SetSize(66, 22)
    b:SetScript("OnClick", function() Q:SetEnabled(not Q.DB().enabled) end)
    b:SetScript("OnEnter", function(self)
        if not GameTooltip then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("Hrvatski Quest Log")
        GameTooltip:AddLine("Promijeni HR / EN. Neprevedeni tekst ostaje engleski.", 1, 1, 1, true)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    b:Show()
    return b
end

function Q:EnsureMapButton()
    local details = QuestMapFrame and QuestMapFrame.DetailsFrame
    if not details or self.mapButton then return end
    local b = languageButton(details, "QuestHrvatskiMapLanguageButton")
    -- Keep the language control in the fixed toolbar, outside the scrolling text.
    b:SetPoint("TOPLEFT", details, "TOPLEFT", 100, -4)
    self.mapButton = b
    if details.HookScript then
        details:HookScript("OnShow", function() Q:Refresh() end)
    end
    self:UpdateButton()
end

function Q:CreateUI()
    if not self.button then
        local parent = QuestFrame or UIParent
        local b = languageButton(parent, "QuestHrvatskiLanguageButton")
        b:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -42, -32)
        if parent == UIParent then b:Hide() end
        self.button = b
    end
    self:EnsureMapButton()
    self:UpdateButton()
end

function Q:UpdateButton()
    if self.button then self.button:SetText(self.DB().enabled and "HR" or "EN") end
    if self.mapButton then self.mapButton:SetText(self.DB().enabled and "HR" or "EN") end
end

function Q:Panel()
    if self.panel then return self.panel end
    local p = CreateFrame("Frame", "QuestHrvatskiViewer", UIParent, "BasicFrameTemplateWithInset")
    p:SetSize(560, 520); p:SetPoint("CENTER"); p:SetClampedToScreen(true)
    p:SetMovable(true); p:EnableMouse(true); p:RegisterForDrag("LeftButton")
    p:SetScript("OnDragStart", p.StartMoving); p:SetScript("OnDragStop", p.StopMovingOrSizing)
    p.TitleText:SetText("Hrvatski Quest Log")
    local scroll = CreateFrame("ScrollFrame", nil, p, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 16, -38); scroll:SetPoint("BOTTOMRIGHT", -34, 46)
    local child = CreateFrame("Frame", nil, scroll); child:SetSize(500, 1); scroll:SetScrollChild(child)
    local text = child:CreateFontString(nil, "ARTWORK")
    text:SetFont("Fonts\\ARIALN.TTF", 15, "")
    text:SetPoint("TOPLEFT"); text:SetWidth(498); text:SetJustifyH("LEFT")
    p.text, p.child, p.scroll = text, child, scroll
    button(p, "HR / EN", 16, function() p.english = not p.english; Q:ShowQuest(p.questID, true) end)
    button(p, "Zatvori", 114, function() p:Hide() end)
    self.panel = p
    table.insert(UISpecialFrames, "QuestHrvatskiViewer")
    return p
end

function Q:ShowQuest(id, keepLanguage)
    id = id or self:Context()
    if not id then print("Hrvatski Quest Log: otvori quest ili upiši /qhr show 1679."); return end
    local p = self:Panel()
    p.questID = id
    if not keepLanguage then p.english = not self.DB().enabled end
    local translated = self.translations[id]
    local captured = self.DB().captured[tostring(id)] or {}
    local source = translated and translated.source or {}
    local spoken = SpokenQuestsText and SpokenQuestsText[id] or {}
    local parts = {"|cffffd200Quest " .. id .. " — " .. (p.english and "EN" or "HR") .. "|r"}
    local labels = {title="Naslov", accept="Opis", objectives="Ciljevi", progress="Napredak", complete="Predaja"}
    for _, field in ipairs({"title", "accept", "objectives", "progress", "complete"}) do
        local en = captured[field] or source[field] or spoken[field]
        local hr = translated and translated[field]
        if hr and en and not self:MatchesSource(translated, field, self:Format(en), id) then hr = nil end
        local value = not p.english and hr or en
        if value then
            parts[#parts+1] = "|cffffd200" .. labels[field] .. (not p.english and not hr and " (EN — prijevod nedostaje)" or "") .. "|r\n" .. self:Format(value, not p.english and hr ~= nil)
        end
    end
    if not translated and not next(captured) and not next(spoken) then
        parts[#parts+1] = "Tekst još nije dostupan. Otvori ovaj quest kod NPC-a da se spremi izvorni tekst."
    end
    p.text:SetText(table.concat(parts, "\n\n"))
    p.child:SetHeight(math.max(1, p.text:GetStringHeight() + 16))
    p.scroll:SetVerticalScroll(0); p:Show()
end

local escapes = {['"']='\\"', ['\\']='\\\\', ['\n']='\\n', ['\r']='\\r', ['\t']='\\t'}
local function quote(s)
    return '"' .. s:gsub('[%z\1-\31\\"]', function(c) return escapes[c] or string.format('\\u%04x', string.byte(c)) end) .. '"'
end
function Q:ExportJSON()
    local ids = {}; for id in pairs(self.DB().captured) do ids[#ids+1] = id end
    table.sort(ids, function(a,b) return tonumber(a) < tonumber(b) end)
    local rows = {}
    for _, id in ipairs(ids) do
        local fields = {}; local row = self.DB().captured[id]
        for _, key in ipairs({"title", "accept", "objectives", "progress", "complete", "locale"}) do
            if row[key] then fields[#fields+1] = quote(key) .. ":" .. quote(row[key]) end
        end
        rows[#rows+1] = quote(id) .. ":{" .. table.concat(fields, ",") .. "}"
    end
    return "{" .. table.concat(rows, ",\n") .. "}"
end

function Q:ShowExport()
    local payload = self:ExportJSON()
    if #payload > 1000000 then
        print("Hrvatski Quest Log: izvoz je veći od 1 MB. Koristi SavedVariables/QuestHrvatski.lua nakon /reload.")
        return
    end
    if not self.exportPanel then
        local p = CreateFrame("Frame", "QuestHrvatskiExport", UIParent, "BasicFrameTemplateWithInset")
        p:SetSize(600, 430); p:SetPoint("CENTER"); p:SetClampedToScreen(true)
        p.TitleText:SetText("Lokalni JSON izvoz — Ctrl+A, Ctrl+C")
        local s = CreateFrame("ScrollFrame", nil, p, "UIPanelScrollFrameTemplate")
        s:SetPoint("TOPLEFT", 16, -38); s:SetPoint("BOTTOMRIGHT", -34, 20)
        local e = CreateFrame("EditBox", nil, s)
        e:SetMultiLine(true); e:SetFontObject(ChatFontNormal); e:SetWidth(540); e:SetAutoFocus(false)
        e:SetScript("OnEscapePressed", function() p:Hide() end)
        e:SetScript("OnTextChanged", function(self) self:SetHeight(math.max(350, self:GetNumLetters()/70*16)) end)
        s:SetScrollChild(e); p.edit = e; self.exportPanel = p
        table.insert(UISpecialFrames, "QuestHrvatskiExport")
    end
    self.exportPanel.edit:SetText(payload); self.exportPanel:Show()
    self.exportPanel.edit:SetFocus(); self.exportPanel.edit:HighlightText()
end
