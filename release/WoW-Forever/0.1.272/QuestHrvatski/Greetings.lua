local _, Q = ...
local saved = setmetatable({}, {__mode = "k"})

-- EllesmereUI's Blizzard skin recolors embedded dark text after translation.
-- Recognize only its two exact cosmetic substitutions, preserving the recolor
-- when restoring EN. Changed wording, IDs and other markup stay untrusted.
local function recolor(text)
    if type(text) ~= "string" then return text end
    return (text:gsub("|c[fF][fF](%x%x%x%x%x%x)", function(hex)
        local replacement = ({["000000"] = "ffffff", ["414141"] = "b0b8bc"})[hex:lower()]
        if replacement then return "|cff" .. replacement end
    end))
end

local function originalText(frame, current)
    local old = saved[frame]
    if old and current ~= old.translated and current == recolor(old.translated) then
        old.original = recolor(old.original)
        old.translated = current
    end
    if old and current == old.translated then return old.original end
    return current
end

-- Greetings are separate from quest dialogue: one NPC can offer many quests.
Q.greetings = {
    [3649] = {
        source = "Dark forces encroach upon our borders, ancient taints resurface, and new evils emerge to topple the delicate balance of the land. In times of such darkness, we all must be vigilant.",
        text = "Mračne sile nadiru na naše granice, drevna se iskvarenost ponovno budi, a nova zla prijete narušiti krhku ravnotežu ove zemlje. U ovako mračnim vremenima svi moramo biti na oprezu.",
    },
    [3702] = {
        source = "Hello $r, it is a pleasure to make your acquaintance.",
        text = "Pozdrav, drago mi je upoznati te.",
    },
    [2930] = {
        source = "Corruption sneaks into nature's grove. The forest must be protected at all costs.",
        text = "Iskvarenost se uvlači u prirodni gaj. Šumu moramo zaštititi pod svaku cijenu.",
    },
    [10219] = {
        source = "May Elune walk with you, $c. The Temple of the Moon has come to help the troubled citizens of Auberdine.",
        text = "Neka te Elune prati. Mjesečev hram došao je pomoći stanovnicima Auberdinea koje su snašle nevolje.",
    },
    [3693] = {
        source = "$N, I've come to find out how rampant the effects of Fel Moss are throughout Darkshore. The corruption of Teldrassil and our surrounding lands really concerns the druids of the Cenarian Circle, and all Night elves.\n\nIt is my goal to find out why this has happened and to put an end to it.",
        text = "$N, došao sam istražiti koliko su se učinci demonske mahovine proširili Darkshoreom. Iskvarenost Teldrassila i okolnih krajeva silno zabrinjava druide Cenarionova kruga i sve noćne vilenjake.\n\nMoj je cilj otkriti zašto se to dogodilo i stati tome na kraj.",
    },
    [3701] = {
        source = "Greetings $R, I am Tharnariun Treetender.",
        text = "Pozdrav. Ja sam Tharnariun Treetender.",
    },
    [7232] = {
        source = "What are ye daft? That's not a weapon, that's a dinner knife. I don't train amateurs.",
        text = "Jesi li ti lud? To nije oružje, to je nož za jelo. Ne obučavam amatere.",
    },
    [253092] = {
        source = "I am told the farms of Westfall once supplied a bounty of crops for Stormwind. But now, the soil is barren and most of the farmers have fled.\n\nOn behalf of Darnassus I would like to offer my aid in replenishing this land. Will you assist me?",
        text = "Čula sam da su farme Westfalla nekoć opskrbljivale Stormwind obiljem usjeva. No sada je tlo neplodno, a većina je farmera pobjegla.\n\nU ime Darnassusa želim pomoći obnoviti ovu zemlju. Hoćeš li mi pomoći?",
    },
    [234] = {
        source = "A foul corruption has crept into Westfall. While I was upholding my duty on the battlefields of Lordaeron these honest farms were overrun and made into hide-outs for thugs and murderers. The People's Militia needs your help.",
        text = "Podla se iskvarenost uvukla u Westfall. Dok sam izvršavao svoju dužnost na bojištima Lordaerona, ova su poštena imanja pregažena i pretvorena u skrovišta razbojnika i ubojica. Narodna milicija treba tvoju pomoć.",
    },
    [235] = {
        source = "Welcome to our humble abode! It's always nice to see a friendly face. And what strong arms you have. My husband and I are always looking for help around the farm. Now that most the good folk have left, it's hard to find an able body to help out.",
        text = "Dobro došao u naš skromni dom! Uvijek je lijepo vidjeti prijateljsko lice. A kako samo snažne ruke imaš. Moj suprug i ja uvijek tražimo pomoć na farmi. Sada kad je većina poštenog svijeta otišla, teško je naći nekoga sposobnog da nam pomogne.",
    },
    [233] = {
        source = "Rough times, huh, $N? No matter where you turn someone needs help, and my wife and I are no exception.",
        text = "Teška vremena, zar ne, $N? Kamo god se okreneš, nekome treba pomoć, a ni moja supruga i ja nismo iznimka.",
    },
    [237] = {
        source = "Nothing but trouble in these parts. I tried to tell that fool Saldean to get out while he still could be he won't hear of it. But I ain't no fool. Verna and I are gonna mosey on out as soon as we get this wagon fixed.",
        text = "U ovim krajevima same nevolje. Pokušao sam reći onoj budali Saldeanu da ode dok još može, ali on neće ni čuti za to. No ja nisam budala. Verna i ja odlazimo čim popravimo ova kola.",
    },
    [238] = {
        source = "Sometimes I think there's a big gray cloud in the sky, just raining down bad luck upon us. First, we're driven off our land, and now we can't even get out of Westfall. Everything's a mess. Something needs to be done.",
        text = "Ponekad mi se čini da je na nebu velik sivi oblak iz kojeg na nas pljušti nesreća. Najprije su nas otjerali s naše zemlje, a sada ne možemo ni otići iz Westfalla. Sve je u rasulu. Nešto se mora poduzeti.",
    },
    [240] = {
        source = "Ach, it's hard enough keeping order around here without all these new troubles popping up! I hope you have good news, $N...",
        text = "Eh, i bez svih ovih novih nevolja dovoljno je teško održavati red ovdje! Nadam se da donosiš dobre vijesti, $N...",
    },
    [261] = {
        source = "Hello, citizen. You look like a $Gman:woman; with a purpose - do you have business with the Stormwind Army?",
        text = "Pozdrav. Izgledaš kao netko tko zna što želi. Imaš li posla s vojskom Stormwinda?",
    },
}
Q.menuTitles = {
    [12] = {source = "The People's Militia", text = "Narodna milicija"},
    [65] = {source = "The Defias Brotherhood", text = "Bratstvo Defias"},
    [64] = {source = "The Forgotten Heirloom", text = "Zaboravljena obiteljska dragocjenost"},
    [36] = {source = "Westfall Stew", text = "Varivo iz Westfalla"},
    [52] = {source = "Protect the Frontier", text = "Zaštiti granicu"},
    [109] = {source = "Report to Gryan Stoutmantle", text = "Izvještaj Gryanu Stoutmantleu"},
}

local function visible(frame)
    return frame and (frame.IsVisible and frame:IsVisible() or not frame.IsVisible and frame:IsShown())
end

local function npcID()
    local guid = UnitGUID and (UnitGUID("npc") or UnitGUID("questnpc"))
    return guid and tonumber((select(6, strsplit("-", guid))))
end

local function apply(frame, english, croatian)
    if not frame or not frame.SetText or not frame.GetText then return end
    local current = frame:GetText()
    current = originalText(frame, current)
    if type(current) ~= "string" then return end
    if english and current ~= english then return end
    local nextText = Q.DB().enabled and croatian or current
    saved[frame] = {original = current, translated = nextText}
    -- Buttons store their font on a child FontString, unlike plain text fields.
    local fontFrame = frame.GetFontString and frame:GetFontString() or frame
    if fontFrame and fontFrame.GetFont and fontFrame.SetFont then
        if nextText ~= current then
            if not Q.fonts[fontFrame] then Q.fonts[fontFrame] = {fontFrame:GetFont()} end
            local font = Q.fonts[fontFrame]
            if font[2] then fontFrame:SetFont(Q.hrFont, font[2] * Q.hrFontScale, font[3] or "") end
        elseif Q.fonts[fontFrame] then
            fontFrame:SetFont(unpack(Q.fonts[fontFrame])); Q.fonts[fontFrame] = nil
        end
    end
    if frame:GetText() ~= nextText then frame:SetText(nextText) end
end

function Q:MenuTitle(id, english)
    local row = self.translations[tonumber(id)]
    if row and row.title and row.source.title == english then return row.title end
    row = self.menuTitles[tonumber(id)]
    if row and row.source == english then return row.text end
end

function Q:GreetingTranslation(english)
    local id = npcID()
    local d = self.DB()
    d.greetings = d.greetings or {}
    if id and type(english) == "string" and #english <= 40000 then d.greetings[tostring(id)] = english end
    local function matches(row)
        if not row or type(english) ~= "string" then return false end
        -- Gossip preserves the localized class/race case for $C/$R.
        -- Default formatting stays English for source checks and capture.
        local source = row.source:gsub("%$R", function()
            return UnitRace and UnitRace("player") or "Dwarf"
        end):gsub("%$C", function()
            return UnitClass and UnitClass("player") or "Warrior"
        end)
        return self:SourceTextMatches(source, english)
    end
    local row = self.greetings[id]
    if matches(row) then return self:Format(row.text, true) end
    for _, variant in ipairs(self.greetingVariants and self.greetingVariants[id] or {}) do
        if matches(variant) then return self:Format(variant.text, true) end
    end
    return english
end

function Q:RefreshGossip()
    if not visible(GossipFrame) then return end
    local english = C_GossipInfo and C_GossipInfo.GetText and C_GossipInfo.GetText()
        or GetGossipText and GetGossipText()
    if type(english) ~= "string" then return end
    local text = self:GreetingTranslation(english)
    apply(GossipGreetingText, english, text)
    local panel = GossipFrame.GreetingPanel
    if panel and panel.ScrollBox and panel.ScrollBox.ForEachFrame then
        panel.ScrollBox:ForEachFrame(function(b)
            if b.GreetingText then
                apply(b.GreetingText, english, text)
                if b.SetHeight and b.GreetingText.GetStringHeight then b:SetHeight(b.GreetingText:GetStringHeight()) end
            else
                local data = b.GetElementData and b:GetElementData()
                local info = data and data.info
                if info and (data.availableQuestButton or data.activeQuestButton) and b.GetText then
                    local hr = self:MenuTitle(info.questID, info.title)
                    local current = b:GetText()
                    current = originalText(b, current)
                    local first, last
                    if current then first, last = current:find(info.title, 1, true) end
                    if hr and first then
                        apply(b, current, current:sub(1, first-1) .. hr .. current:sub(last+1))
                    else apply(b, current, current) end
                end
            end
        end)
    end
end

function Q:RefreshGreeting()
    self:RefreshGossip()
    local panel = QuestFrameGreetingPanel or QuestFrame and QuestFrame.GreetingPanel
    if not visible(panel) then return end
    local english = GetGreetingText and GetGreetingText()
    local text = self:GreetingTranslation(english)
    apply(GreetingText or QuestGreetingText, english, text)
    apply(CurrentQuestsText, CURRENT_QUESTS or "Current Quests", "Trenutačni zadaci")
    apply(AvailableQuestsText, AVAILABLE_QUESTS or "Available Quests", "Dostupni zadaci")
    apply(QuestFrameGoodbyeButton, GOODBYE or "Goodbye", "Doviđenja")

    local function updateButton(b)
        if not visible(b) or not b.GetID or not b.GetText then return end
        local index = b:GetID()
        local title, questID
        if b.isActive == 1 or b.isActive == true then
            title = GetActiveTitle and GetActiveTitle(index)
            questID = GetActiveQuestID and GetActiveQuestID(index)
        else
            title = GetAvailableTitle and GetAvailableTitle(index)
            if GetAvailableQuestInfo then questID = select(5, GetAvailableQuestInfo(index)) end
        end
        if not title then return end
        local hr = self:MenuTitle(questID, title)
        local original = b:GetText()
        original = originalText(b, original)
        if not original then return end
        local translated = original
        local startAt, endAt = original:find(title, 1, true)
        if hr and startAt then translated = original:sub(1, startAt-1) .. hr .. original:sub(endAt+1) end
        apply(b, original, translated)
        -- Only text is changed: button IDs, isActive and click handlers stay intact.
        if b.SetHeight and b.GetTextHeight then
            local h = b:GetTextHeight() + 2
            if b.Icon and b.Icon.GetHeight then h = math.max(h, b.Icon:GetHeight()) end
            b:SetHeight(h)
        end
    end
    if panel.titleButtonPool and panel.titleButtonPool.EnumerateActive then
        for b in panel.titleButtonPool:EnumerateActive() do updateButton(b) end
    else
        for i = 1, 64 do
            local b = _G["QuestTitleButton" .. i]
            if b then updateButton(b) end
        end
    end
end

function Q:InstallGreetingHooks()
    if GossipFrame and GossipFrame.Update and not self.gossipHooked then
        self.gossipHooked = true
        hooksecurefunc(GossipFrame, "Update", function() Q:RefreshGossip() end)
    end
    if QuestFrameGreetingPanel_OnShow and not self.greetingHooked then
        self.greetingHooked = true
        hooksecurefunc("QuestFrameGreetingPanel_OnShow", function() Q:RefreshGreeting() end)
    end
end
