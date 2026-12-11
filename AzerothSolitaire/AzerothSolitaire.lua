local addonName = ...
local frame

local FRAME_WIDTH = 1120
local FRAME_HEIGHT = 760
local CARD_WIDTH = 82
local CARD_HEIGHT = 112
local STOCK_X = 32
local WASTE_X = 134
local FOUNDATION_X = 462
local FOUNDATION_GAP = 100
local PILE_Y = 138
local TABLEAU_X = 32
local TABLEAU_Y = 270
local TABLEAU_GAP = 114
local FACEUP_STEP = 22
local FACEDOWN_STEP = 14
local TABLEAU_BOTTOM_MARGIN = 22
local DOUBLE_CLICK_WINDOW = 0.45
local GAME_MENU_COLUMNS = 3
local GAME_MENU_ROWS = 8
local GAME_MENU_PAGE_SIZE = GAME_MENU_COLUMNS * GAME_MENU_ROWS

local function isMatchRemovalMode(mode)
    return mode == "elevens" or mode == "fourteenout" or mode == "montecarlo"
end

local function getMatchGridPosition(mode, index)
    local columns = mode == "elevens" and 3 or mode == "fourteenout" and 4 or 5
    local gapX = mode == "elevens" and 40 or mode == "fourteenout" and 26 or 14
    local span = columns * CARD_WIDTH + (columns - 1) * gapX
    local column = (index - 1) % columns
    local row = math.floor((index - 1) / columns)
    local rowStep = mode == "montecarlo" and CARD_HEIGHT or 140
    local top = mode == "montecarlo" and 190 or TABLEAU_Y
    return (FRAME_WIDTH - span) / 2 + column * (CARD_WIDTH + gapX), top + row * rowStep
end

local function isTriPeaksMode(mode)
    return mode == "tripeaks"
end

local function getTriPeaksPosition(index)
    local base = (FRAME_WIDTH - (CARD_WIDTH + 9 * 72)) / 2
    local xOffsets = {
        [1] = 108, [2] = 324, [3] = 540,
        [4] = 72, [5] = 144, [6] = 288, [7] = 360, [8] = 504, [9] = 576,
        [10] = 36, [11] = 108, [12] = 180, [13] = 252, [14] = 324,
        [15] = 396, [16] = 468, [17] = 540, [18] = 612,
        [19] = 0, [20] = 72, [21] = 144, [22] = 216, [23] = 288,
        [24] = 360, [25] = 432, [26] = 504, [27] = 576, [28] = 648,
    }
    local row = index <= 3 and 0 or index <= 9 and 1 or index <= 18 and 2 or 3
    return base + xOffsets[index], TABLEAU_Y + row * 26
end

local function getPokerSquaresPosition(index)
    local gapX, stepY = 20, 110
    local span = (5 * CARD_WIDTH) + (4 * gapX)
    local column = (index - 1) % 5
    local row = math.floor((index - 1) / 5)
    return (FRAME_WIDTH - span) / 2 + column * (CARD_WIDTH + gapX), 200 + row * stepY
end

local function isPyramidMode(mode)
    return mode == "pyramid"
end

local function getPyramidPosition(index)
    local row = 1
    while index > (row * (row + 1) / 2) do row = row + 1 end
    local rowStart = ((row - 1) * row / 2) + 1
    local column = index - rowStart
    local step = CARD_WIDTH + 16
    local base = (FRAME_WIDTH - (7 * CARD_WIDTH + 6 * 16)) / 2
    return base + ((7 - row) * step / 2) + column * step, TABLEAU_Y + ((row - 1) * 25)
end

local function getAcesKingsPosition(index)
    if index <= 4 then
        return 470 + ((index - 1) * 112), TABLEAU_Y
    end
    return 230 + ((index - 5) * 104), TABLEAU_Y
end

local function getClockPosition(index)
    local centerX, centerY = 560, 430
    local radiusX, radiusY = 280, 210
    local angle = ((index - 1) * 30 - 90) * (math.pi / 180)
    local x, y
    if index == 13 then
        x, y = centerX, centerY
    else
        x = centerX + radiusX * math.cos(angle)
        y = centerY + radiusY * math.sin(angle)
    end
    return x - CARD_WIDTH / 2, y - CARD_HEIGHT / 2
end

local function getGrandfathersClockFoundationPosition(index)
    local centerX, centerY = FRAME_WIDTH / 2, 195
    local radiusX = math.min(285, (FRAME_WIDTH - CARD_WIDTH - 36) / 2)
    local radiusY = 70
    local angle = (index * 30 - 90) * (math.pi / 180)
    local x = centerX + radiusX * math.cos(angle)
    local y = centerY + radiusY * math.sin(angle)
    return x - CARD_WIDTH / 2, y - CARD_HEIGHT / 2
end

local function getCrescentPosition(index)
    local gap = math.min(130, (FRAME_WIDTH - 48 - CARD_WIDTH) / 7)
    local span = CARD_WIDTH + 7 * gap
    local column = (index - 1) % 8
    local row = math.floor((index - 1) / 8)
    return (FRAME_WIDTH - span) / 2 + column * gap, 285 + row * 230
end

local function getGapsCardScale()
    return math.min(1, (FRAME_WIDTH - 48) / (13 * CARD_WIDTH + 12 * 6))
end

local function getGapsPosition(index)
    local scale = getGapsCardScale()
    local width = CARD_WIDTH * scale
    local gap = 6
    local span = 13 * width + 12 * gap
    local row = math.floor((index - 1) / 13)
    local column = (index - 1) % 13
    return (FRAME_WIDTH - span) / 2 + column * (width + gap), 225 + row * 132, scale
end

local function getRoyalCotillionPosition(index)
    if index <= 16 then
        local scale, gap = 0.80, 20
        local width = CARD_WIDTH * scale
        local span = 8 * width + 7 * gap
        local column = (index - 1) % 8
        local row = math.floor((index - 1) / 8)
        return (FRAME_WIDTH - span) / 2 + column * (width + gap), 455 + row * 132, scale
    end
    return 182 + (index - 17) * 190, 280, 1
end

local function getSultanFoundationPosition(index)
    local column = (index - 1) % 3
    local row = math.floor((index - 1) / 3)
    return 420 + column * 100, 195 + row * 122
end

local function getSultanReservePosition(index)
    local gap = 12
    local span = 8 * CARD_WIDTH + 7 * gap
    return (FRAME_WIDTH - span) / 2 + (index - 1) * (CARD_WIDTH + gap), 590
end

local ranks = {
    [1] = "A", [2] = "2", [3] = "3", [4] = "4", [5] = "5",
    [6] = "6", [7] = "7", [8] = "8", [9] = "9", [10] = "10",
    [11] = "J", [12] = "Q", [13] = "K",
}

local suits = {
    { name = "Clubs", symbol = "♣", icon = "INV_Mace_10", color = "black", r = 0.15, g = 0.17, b = 0.19 },
    { name = "Diamonds", symbol = "♦", icon = "INV_Stone_01", color = "red", r = 0.67, g = 0.16, b = 0.12 },
    { name = "Hearts", symbol = "♥", icon = "INV_Misc_Gem_Sapphire_01", color = "red", r = 0.67, g = 0.16, b = 0.12 },
    { name = "Spades", symbol = "♠", icon = "INV_Misc_Gem_Pearl_01", color = "black", r = 0.15, g = 0.17, b = 0.19 },
}

local game = {
    mode = "klondike",
    stock = {},
    waste = {},
    cells = {},
    cellCount = 0,
    reserve = {},
    foundations = { {}, {}, {}, {} },
    tableau = { {}, {}, {}, {}, {}, {}, {} },
    tableauCount = 7,
    foundationSuits = { 1, 2, 3, 4 },
    foundationBase = 1,
    deckSize = 52,
    completedRuns = 0,
    completedRunTarget = 8,
    clockRevealedCount = 0,
    clockKingsSeen = 0,
    clockGameOver = false,
    selected = nil,
    matchSelection = {},
    moves = 0,
    startedAt = 0,
    elapsed = 0,
    active = false,
    finished = false,
    initialized = false,
    hint = nil,
    recentTransfers = {},
    hintStateHistory = {},
    undoHistory = {},
    message = "Loading deal...",
}

local database
local rules = _G.AzerothSolitaireGames
local contentFrame
local hintArrowFrame
local resizeHandle
local minimapButton
local hintButton
local undoButton
local toggleWindow
local cardPool = {}
local cardPoolUsed = 0
local slots = {}
local refreshUI
local showHint
local undoLastMove
local startNewDeal
local onCardClicked
local onCardDoubleClicked
local handleSlotClick
local beginCardDrag
local finishCardDrag
local dragPreview
local statusText
local statsText
local stockLabel
local wasteLabel
local modeLabel
local foundationLabel
local tableauLabel
local completedLabel
local gameMenu
local menuTiles = {}
local menuPage = 1
local menuPageLabel
local menuPreviousButton
local menuNextButton
local refreshGameMenu
local helpPanel
local helpTitle
local helpText
local showGameMenu
local showHowTo
local gamesButton
local howToButton
local resumeButton

local undoStateFields = {
    "mode", "stock", "waste", "cells", "cellCount", "reserve",
    "foundations", "tableau", "tableauCount", "foundationSuits",
    "foundationBase", "deckSize", "completedRuns", "completedRunTarget",
    "clockRevealedCount", "clockKingsSeen", "clockGameOver",
    "redealsRemaining", "moves",
    "startedAt", "elapsed", "active", "finished", "initialized",
    "recentTransfers",
}

local function cloneValue(value)
    if type(value) ~= "table" then
        return value
    end
    local copy = {}
    for key, child in pairs(value) do
        copy[key] = cloneValue(child)
    end
    return copy
end

local function captureUndoState()
    local snapshot = {}
    for _, field in ipairs(undoStateFields) do
        snapshot[field] = cloneValue(game[field])
    end
    if database then
        snapshot.databaseGamesWon = database.gamesWon
        snapshot.databaseBestTime = database.bestTime
    end
    return snapshot
end

local function saveUndoState()
    game.undoHistory[#game.undoHistory + 1] = captureUndoState()
end

local function createHintArrowTexture()
    local texture = hintArrowFrame:CreateTexture(nil, "OVERLAY")
    texture:SetTexture("Interface\\Buttons\\WHITE8X8")
    texture:Hide()
    return texture
end

local function getHintCardCenter(kind, index, cardIndex)
    local x, y
    if kind == "tableau" then
        local column = game.tableau[index]
        if not column then return nil end
        local cardScale = 1
        if game.mode == "crescent" then
            x, y = getCrescentPosition(index)
        elseif game.mode == "gaps" then
            x, y, cardScale = getGapsPosition(index)
        elseif game.mode == "royalcotillion" then
            x, y, cardScale = getRoyalCotillionPosition(index)
            if index >= 17 and cardIndex and cardIndex > 1 then
                y = y + (cardIndex - 1) * FACEUP_STEP
            end
        else
            x = TABLEAU_X + (index - 1) * TABLEAU_GAP
            y = TABLEAU_Y
        end
        if cardIndex and cardIndex > 1 and game.mode ~= "gaps" and game.mode ~= "royalcotillion" then
            local totalOffset = 0
            for i = 1, #column - 1 do
                totalOffset = totalOffset + (column[i].faceUp and FACEUP_STEP or FACEDOWN_STEP)
            end
            local availableHeight = FRAME_HEIGHT - TABLEAU_Y - CARD_HEIGHT - TABLEAU_BOTTOM_MARGIN
            local scale = totalOffset > availableHeight and (availableHeight / totalOffset) or 1
            for i = 1, cardIndex - 1 do
                y = y + ((column[i].faceUp and FACEUP_STEP or FACEDOWN_STEP) * scale)
            end
        end
    elseif kind == "waste" then
        local wasteStart = math.max(1, #game.waste - 2)
        local visibleCardIndex = cardIndex or #game.waste
        x = 132 + (visibleCardIndex - wasteStart) * 18
        y = PILE_Y
    elseif kind == "foundation" then
        local foundationGap = 92
        local foundationCount = #game.foundations
        local foundationSpan = foundationCount > 0
            and (CARD_WIDTH + (foundationCount - 1) * foundationGap)
            or 0
        local foundationStart = FRAME_WIDTH - 28 - foundationSpan
        if game.mode == "grandfathersclock" then
            x, y = getGrandfathersClockFoundationPosition(index)
        elseif game.mode == "sultan" then
            x, y = getSultanFoundationPosition(index)
        else
            x = foundationStart + (index - 1) * foundationGap
            y = PILE_Y
        end
    elseif kind == "cell" then
        if game.mode == "sultan" then
            x, y = getSultanReservePosition(index)
        else
            x = 230 + (index - 1) * 92
            y = PILE_Y
        end
    elseif kind == "reserve" then
        if game.mode == "missmilligan" then
            x = 132
            y = PILE_Y + ((cardIndex or 1) - 1) * FACEUP_STEP
        elseif game.mode == "kingalbert" or game.mode == "flowergarden" then
            x = 32 + ((cardIndex or 1) - 1) * 40
            y = PILE_Y
        else
            x = 260
            y = PILE_Y
        end
    else
        return nil
    end
    local scale = kind == "tableau" and game.mode == "gaps" and getGapsCardScale()
        or kind == "tableau" and game.mode == "royalcotillion" and index <= 16 and 0.80
        or 1
    return x + (CARD_WIDTH * scale) / 2, y + (CARD_HEIGHT * scale) / 2
end

local function drawHintArrowSegment(texture, x1, y1, x2, y2, thickness, color)
    local dx = x2 - x1
    local dyUp = y1 - y2
    local length = math.sqrt(dx * dx + dyUp * dyUp)
    if length < 1 then
        texture:Hide()
        return
    end
    texture:ClearAllPoints()
    texture:SetPoint("CENTER", contentFrame, "TOPLEFT", (x1 + x2) / 2, -((y1 + y2) / 2))
    texture:SetSize(length, thickness)
    texture:SetRotation(math.atan2(dyUp, dx))
    texture:SetVertexColor(color[1], color[2], color[3], color[4])
    texture:Show()
end

local function drawHintArrow(source, destinationKind, destinationIndex)
    local sourceX, sourceY = getHintCardCenter(source.kind, source.index, source.cardIndex)
    local destinationCardIndex
    if destinationKind == "tableau" then
        local column = game.tableau[destinationIndex]
        destinationCardIndex = column and #column > 0 and #column or nil
    elseif destinationKind == "foundation" then
        local pile = game.foundations[destinationIndex]
        destinationCardIndex = pile and #pile > 0 and #pile or nil
    end
    local destinationX, destinationY = getHintCardCenter(destinationKind, destinationIndex, destinationCardIndex)
    if not sourceX or not destinationX then
        return
    end

    local dx, dy = destinationX - sourceX, destinationY - sourceY
    local length = math.sqrt(dx * dx + dy * dy)
    if length < 1 then
        return
    end
    local sourceEdge = math.min((CARD_WIDTH / 2) / math.max(math.abs(dx), 0.001),
        (CARD_HEIGHT / 2) / math.max(math.abs(dy), 0.001))
    local destinationEdge = math.min((CARD_WIDTH / 2) / math.max(math.abs(dx), 0.001),
        (CARD_HEIGHT / 2) / math.max(math.abs(dy), 0.001))
    if sourceEdge + destinationEdge >= 0.95 then
        sourceEdge, destinationEdge = 0.18, 0.18
    end
    local startX, startY = sourceX + dx * sourceEdge, sourceY + dy * sourceEdge
    local endX, endY = destinationX - dx * destinationEdge, destinationY - dy * destinationEdge
    local shaftDX, shaftDY = endX - startX, startY - endY
    local shaftLength = math.sqrt(shaftDX * shaftDX + shaftDY * shaftDY)
    if shaftLength < 1 then
        return
    end

    local shadow = { 0.02, 0.035, 0.025, 0.92 }
    local glow = { 0.95, 0.78, 0.28, 0.96 }
    drawHintArrowSegment(hintArrowFrame.shaftShadow, startX, startY, endX, endY, 7, shadow)
    drawHintArrowSegment(hintArrowFrame.shaft, startX, startY, endX, endY, 3, glow)

    local angle = math.atan2(startY - endY, endX - startX)
    local headLength = math.min(14, shaftLength * 0.5)
    local headSpread = math.rad(150)
    local firstAngle, secondAngle = angle + headSpread, angle - headSpread
    local firstX = endX + headLength * math.cos(firstAngle)
    local firstY = endY - headLength * math.sin(firstAngle)
    local secondX = endX + headLength * math.cos(secondAngle)
    local secondY = endY - headLength * math.sin(secondAngle)
    drawHintArrowSegment(hintArrowFrame.headLeftShadow, firstX, firstY, endX, endY, 7, shadow)
    drawHintArrowSegment(hintArrowFrame.headRightShadow, secondX, secondY, endX, endY, 7, shadow)
    drawHintArrowSegment(hintArrowFrame.headLeft, firstX, firstY, endX, endY, 3, glow)
    drawHintArrowSegment(hintArrowFrame.headRight, secondX, secondY, endX, endY, 3, glow)
    hintArrowFrame:Show()
end

local function getElapsed()
    if game.active then
        return math.max(0, math.floor(GetTime() - game.startedAt))
    end
    return game.elapsed or 0
end

local function formatTime(seconds)
    seconds = math.max(0, math.floor(seconds or 0))
    return string.format("%02d:%02d", math.floor(seconds / 60), seconds % 60)
end

local function refreshStats()
    if not statsText then
        return
    end

    local stats = "Moves: " .. game.moves .. "  Time: " .. formatTime(getElapsed())
    if database then
        stats = stats .. "  Wins: " .. database.gamesWon
        if database.bestTime then
            stats = stats .. "  Best: " .. formatTime(database.bestTime)
        end
    end
    statsText:SetText(stats)
end
local function cardName(card)
    if not card then
        return ""
    end
    local suit = suits[card.suit]
    return ranks[card.rank] .. " of " .. suit.name
end

local function setBorderColor(border, r, g, b, a)
    for _, edge in ipairs(border) do
        edge:SetColorTexture(r, g, b, a or 1)
    end
end

local function addBorder(button, thickness, r, g, b, a)
    local edges = {}

    local top = button:CreateTexture(nil, "OVERLAY")
    top:SetPoint("TOPLEFT", button, "TOPLEFT", 0, 0)
    top:SetPoint("TOPRIGHT", button, "TOPRIGHT", 0, 0)
    top:SetHeight(thickness)
    table.insert(edges, top)

    local bottom = button:CreateTexture(nil, "OVERLAY")
    bottom:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT", 0, 0)
    bottom:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", 0, 0)
    bottom:SetHeight(thickness)
    table.insert(edges, bottom)

    local left = button:CreateTexture(nil, "OVERLAY")
    left:SetPoint("TOPLEFT", button, "TOPLEFT", 0, 0)
    left:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT", 0, 0)
    left:SetWidth(thickness)
    table.insert(edges, left)

    local right = button:CreateTexture(nil, "OVERLAY")
    right:SetPoint("TOPRIGHT", button, "TOPRIGHT", 0, 0)
    right:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", 0, 0)
    right:SetWidth(thickness)
    table.insert(edges, right)

    setBorderColor(edges, r, g, b, a)
    return edges
end

local function addBorderToTexture(parent, target, thickness)
    local edges = {}

    local top = parent:CreateTexture(nil, "OVERLAY")
    top:SetPoint("TOPLEFT", target, "TOPLEFT", 0, 0)
    top:SetPoint("TOPRIGHT", target, "TOPRIGHT", 0, 0)
    top:SetHeight(thickness)
    table.insert(edges, top)

    local bottom = parent:CreateTexture(nil, "OVERLAY")
    bottom:SetPoint("BOTTOMLEFT", target, "BOTTOMLEFT", 0, 0)
    bottom:SetPoint("BOTTOMRIGHT", target, "BOTTOMRIGHT", 0, 0)
    bottom:SetHeight(thickness)
    table.insert(edges, bottom)

    local left = parent:CreateTexture(nil, "OVERLAY")
    left:SetPoint("TOPLEFT", target, "TOPLEFT", 0, 0)
    left:SetPoint("BOTTOMLEFT", target, "BOTTOMLEFT", 0, 0)
    left:SetWidth(thickness)
    table.insert(edges, left)

    local right = parent:CreateTexture(nil, "OVERLAY")
    right:SetPoint("TOPRIGHT", target, "TOPRIGHT", 0, 0)
    right:SetPoint("BOTTOMRIGHT", target, "BOTTOMRIGHT", 0, 0)
    right:SetWidth(thickness)
    table.insert(edges, right)

    return edges
end

local function createLabel(parent, text, fontObject)
    local label = parent:CreateFontString(nil, "OVERLAY", fontObject or "GameFontNormal")
    label:SetText(text or "")
    return label
end

local function makeSlot(x, y, kind, index, placeholder, placeholderIcon)
    local button = CreateFrame("Button", nil, contentFrame)
    button:SetSize(CARD_WIDTH, CARD_HEIGHT)
    button:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", x, -y)
    button:SetFrameLevel(contentFrame:GetFrameLevel() + 2)

    local background = button:CreateTexture(nil, "BACKGROUND")
    background:SetAllPoints(button)
    background:SetColorTexture(0.04, 0.11, 0.10, 0.72)
    button.background = background
    button.border = addBorder(button, 2, 0.48, 0.43, 0.30, 0.9)

    local mark = createLabel(button, placeholder or "", "GameFontNormalLarge")
    mark:SetPoint("CENTER", button, "CENTER", 0, 0)
    mark:SetTextColor(0.65, 0.60, 0.46, 0.58)
    button.mark = mark
    if placeholderIcon then
        local icon = button:CreateTexture(nil, "ARTWORK")
        icon:SetSize(18, 18)
        icon:SetPoint("TOPRIGHT", button, "TOPRIGHT", -5, -5)
        icon:SetTexture("Interface\\Icons\\" .. placeholderIcon)
        icon:SetAlpha(0.62)
        button.placeholderIcon = icon
    end
    button.kind = kind
    button.index = index
    if kind == "tableau" or kind == "foundation" or kind == "cell" or kind == "reserve" then
        button.dropTargetKind = kind
        button.dropTargetIndex = index
    end
    button:SetScript("OnClick", function(self)
        if handleSlotClick then
            handleSlotClick(self.kind, self.index)
        end
    end)

    return button
end

local function createCardButton()
    local button = CreateFrame("Button", nil, contentFrame)
    button:SetSize(CARD_WIDTH, CARD_HEIGHT)

    local background = button:CreateTexture(nil, "BACKGROUND")
    background:SetAllPoints(button)
    button.background = background
    button.border = addBorder(button, 2, 0.23, 0.22, 0.18, 1)

    local cornerTop = createLabel(button, "", "GameFontNormal")
    cornerTop:SetPoint("TOPLEFT", button, "TOPLEFT", 6, -5)
    cornerTop:SetJustifyH("LEFT")
    button.cornerTop = cornerTop

    local cornerBottom = createLabel(button, "", "GameFontNormal")
    cornerBottom:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -6, 5)
    cornerBottom:SetJustifyH("RIGHT")
    button.cornerBottom = cornerBottom

    local suitIconTop = button:CreateTexture(nil, "OVERLAY")
    suitIconTop:SetSize(17, 17)
    suitIconTop:SetPoint("TOPRIGHT", button, "TOPRIGHT", -5, -5)
    button.suitIconTop = suitIconTop

    local suitIconBottom = button:CreateTexture(nil, "OVERLAY")
    suitIconBottom:SetSize(17, 17)
    suitIconBottom:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT", 5, 5)
    button.suitIconBottom = suitIconBottom

    local artPlate = button:CreateTexture(nil, "BORDER")
    artPlate:SetPoint("CENTER", button, "CENTER", 0, 0)
    artPlate:SetSize(54, 54)
    artPlate:SetColorTexture(0.16, 0.14, 0.11, 1)
    button.artPlate = artPlate

    local art = button:CreateTexture(nil, "ARTWORK")
    art:SetPoint("CENTER", button, "CENTER", 0, 0)
    art:SetSize(48, 48)
    art:SetTexCoord(0.06, 0.94, 0.06, 0.94)
    button.art = art
    button.artBorder = addBorderToTexture(button, artPlate, 2)

    local centerRankShadow = createLabel(button, "", "GameFontNormalLarge")
    centerRankShadow:SetPoint("CENTER", button, "CENTER", 1, -1)
    centerRankShadow:SetTextColor(0.02, 0.02, 0.02, 1)
    button.centerRankShadow = centerRankShadow

    local centerRank = createLabel(button, "", "GameFontNormalLarge")
    centerRank:SetPoint("CENTER", button, "CENTER", 0, 0)
    button.centerRank = centerRank
    button:SetScript("OnClick", function(self)
        if self.suppressClick or game.dragging then
            self.suppressClick = false
            return
        end
        if onCardClicked and self.entry then
            local entry = self.entry
            local canDoubleClick = entry.card and entry.card.faceUp
                and not isMatchRemovalMode(game.mode)
                and (entry.kind == "tableau"
                    or (entry.kind == "waste" and entry.cardIndex == #game.waste)
                    or entry.kind == "cell"
                    or (entry.kind == "reserve" and (entry.cardIndex == #game.reserve
                        or game.mode == "kingalbert" or game.mode == "flowergarden")))
            local clickedAgain = canDoubleClick
                and self.lastClickCard == entry.card
                and self.lastClickKind == entry.kind
                and self.lastClickIndex == entry.index
                and self.lastClickCardIndex == entry.cardIndex
                and self.lastClickTime
                and GetTime() - self.lastClickTime <= DOUBLE_CLICK_WINDOW

            if clickedAgain then
                self.lastClickTime = nil
                self.lastClickCard = nil
                if onCardDoubleClicked then
                    onCardDoubleClicked(entry)
                else
                    onCardClicked(entry)
                end
                return
            elseif canDoubleClick then
                self.lastClickTime = GetTime()
                self.lastClickCard = entry.card
                self.lastClickKind = entry.kind
                self.lastClickIndex = entry.index
                self.lastClickCardIndex = entry.cardIndex
            else
                self.lastClickTime = nil
                self.lastClickCard = nil
            end

            onCardClicked(entry)
        end
    end)

    button:RegisterForDrag("LeftButton")
    button:SetScript("OnMouseDown", function(self)
        self.suppressClick = false
    end)
    button:SetScript("OnDragStart", function(self)
        self.lastClickTime = nil
        self.lastClickCard = nil
        if beginCardDrag then
            beginCardDrag(self)
        end
    end)
    button:SetScript("OnDragStop", function(self)
        if finishCardDrag then
            finishCardDrag(self)
        end
    end)

    button:SetScript("OnEnter", function(self)
        if not self.entry or not self.entry.card or self.entry.kind == "stock" or not self.entry.card.faceUp then
            return
        end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(string.upper(cardName(self.entry.card)), 1, 1, 1)
        GameTooltip:Show()
    end)

    button:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    return button
end

local function getCardButton()
    cardPoolUsed = cardPoolUsed + 1
    local button = cardPool[cardPoolUsed]
    if not button then
        button = createCardButton()
        cardPool[cardPoolUsed] = button
    end
    return button
end

local function selectedMatches(entry)
    if isMatchRemovalMode(game.mode) then
        for _, index in ipairs(game.matchSelection or {}) do
            if entry.kind == "tableau" and entry.index == index then return true end
        end
        return false
    end
    local selected = game.selected
    return selected
        and entry.kind == selected.kind
        and entry.index == selected.index
        and entry.cardIndex == selected.cardIndex
end

local function drawCard(entry, x, y, cardScale)
    local button = getCardButton()
    local scale = cardScale or 1
    button:ClearAllPoints()
    button:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", x, -y)
    button:SetSize(CARD_WIDTH * scale, CARD_HEIGHT * scale)
    button.artPlate:SetSize(54 * scale, 54 * scale)
    button.art:SetSize(48 * scale, 48 * scale)
    button.suitIconTop:SetSize(17 * scale, 17 * scale)
    button.suitIconBottom:SetSize(17 * scale, 17 * scale)
    button:SetFrameLevel(contentFrame:GetFrameLevel() + 10 + cardPoolUsed)
    button.entry = entry

    local card = entry.card
    local isFaceUp = entry.kind ~= "stock" and card and card.faceUp
    button:SetAlpha(1)

    if isFaceUp then
        button.background:SetColorTexture(0.91, 0.89, 0.80, 1)
        button.artPlate:SetColorTexture(0.16, 0.14, 0.11, 1)
        button.art:SetTexture("Interface\\Icons\\" .. suits[card.suit].icon)
        button.art:SetAlpha(1)
        setBorderColor(button.artBorder, suits[card.suit].r, suits[card.suit].g, suits[card.suit].b, 1)
        button.centerRank:SetText(ranks[card.rank])
        button.centerRankShadow:SetText(ranks[card.rank])
        button.centerRank:SetTextColor(1, 0.95, 0.78, 1)
        button.cornerTop:SetText(ranks[card.rank])
        button.cornerBottom:SetText(ranks[card.rank])
        local suitTexture = "Interface\\Icons\\" .. suits[card.suit].icon
        button.suitIconTop:SetTexture(suitTexture)
        button.suitIconBottom:SetTexture(suitTexture)
        button.suitIconTop:Show()
        button.suitIconBottom:Show()
        button.cornerTop:SetTextColor(suits[card.suit].r, suits[card.suit].g, suits[card.suit].b)
        button.cornerBottom:SetTextColor(suits[card.suit].r, suits[card.suit].g, suits[card.suit].b)
    else
        button.background:SetColorTexture(0.08, 0.15, 0.24, 1)
        button.artPlate:SetColorTexture(0.13, 0.18, 0.23, 1)
        button.art:SetTexture("Interface\\Icons\\INV_Misc_Rune_01")
        button.art:SetAlpha(0.92)
        setBorderColor(button.artBorder, 0.30, 0.50, 0.68, 1)
        button.centerRank:SetText("")
        button.centerRankShadow:SetText("")
        button.cornerTop:SetText("")
        button.cornerBottom:SetText("")
        button.suitIconTop:Hide()
        button.suitIconBottom:Hide()
    end

    local hintedSource = game.hint and game.hint.kind == "move" and entry.kind == game.hint.source.kind
        and entry.index == game.hint.source.index
        and entry.cardIndex == game.hint.source.cardIndex
    local hintedFlip = game.hint and game.hint.kind == "flip"
        and entry.kind == "tableau"
        and entry.index == game.hint.destinationIndex
        and entry.cardIndex == #game.tableau[entry.index]
    local hintedDestination = game.hint and game.hint.kind == "move"
        and entry.kind == game.hint.destinationKind
        and entry.index == game.hint.destinationIndex
        and (entry.kind ~= "tableau" or entry.cardIndex == #game.tableau[entry.index])
    local hintedStock = game.hint and game.hint.kind == "draw" and entry.kind == "stock"
    local hintedMatch = false
    if game.hint and game.hint.kind == "match" and entry.kind == "tableau"
        and entry.cardIndex == #game.tableau[entry.index] then
        for _, index in ipairs(game.hint.indices) do
            if index == entry.index then hintedMatch = true break end
        end
    end
    if game.hint and game.hint.kind == "match" and game.hint.waste
        and entry.kind == "waste" and entry.cardIndex == #game.waste then
        hintedMatch = true
    end
    if hintedSource or hintedFlip or hintedDestination or hintedStock or hintedMatch then
        setBorderColor(button.border, 0.28, 0.92, 0.55, 1)
    elseif selectedMatches(entry) then
        setBorderColor(button.border, 0.97, 0.78, 0.26, 1)
    elseif isFaceUp then
        setBorderColor(button.border, 0.25, 0.22, 0.17, 1)
    else
        setBorderColor(button.border, 0.72, 0.57, 0.28, 1)
    end

    button:Show()
end

local function updateContentScale()
    if not frame or not contentFrame then
        return
    end
    local scale = math.min(frame:GetWidth() / FRAME_WIDTH, frame:GetHeight() / FRAME_HEIGHT)
    contentFrame:SetScale(math.max(0.80, scale))
end

local function createWindow()
    frame = CreateFrame("Frame", "AzerothSolitaireFrame", UIParent, "BackdropTemplate")
    frame:SetSize(FRAME_WIDTH, FRAME_HEIGHT)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("DIALOG")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:SetUserPlaced(true)
    frame:EnableMouse(true)
    frame:SetBackdrop({
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile = true,
        tileSize = 32,
        edgeSize = 32,
        insets = { left = 11, right = 11, top = 11, bottom = 11 },
    })
    frame:SetBackdropColor(0.035, 0.055, 0.052, 0.98)
    frame:SetBackdropBorderColor(0.65, 0.53, 0.30, 1)
    frame:SetResizable(true)
    if frame.SetResizeBounds then
        frame:SetResizeBounds(900, 640, 1400, 1000)
    else
        frame:SetMinResize(900, 640)
        frame:SetMaxResize(1400, 1000)
    end

    contentFrame = CreateFrame("Frame", nil, frame)
    contentFrame:SetSize(FRAME_WIDTH, FRAME_HEIGHT)
    contentFrame:SetPoint("CENTER", frame, "CENTER", 0, 0)
    contentFrame:SetFrameLevel(frame:GetFrameLevel() + 1)

    frame:SetScript("OnSizeChanged", function(self, width, height)
        updateContentScale()
        if database then
            database.windowWidth = width
            database.windowHeight = height
        end
    end)
    frame:Hide()

    local dragHandle = CreateFrame("Frame", nil, frame)
    dragHandle:SetPoint("TOPLEFT", frame, "TOPLEFT", 14, -8)
    dragHandle:SetSize(630, 58)
    dragHandle:EnableMouse(true)
    dragHandle:RegisterForDrag("LeftButton")
    dragHandle:SetScript("OnDragStart", function()
        frame:StartMoving()
    end)
    dragHandle:SetScript("OnDragStop", function()
        frame:StopMovingOrSizing()
    end)

    local function createGameLogo(parent)
        local logo = parent:CreateTexture(nil, "ARTWORK")
        logo:SetSize(50, 50)
        logo:SetTexture("Interface\\AddOns\\AzerothSolitaire\\AzerothSolitaire-Logo.tga")
        return logo
    end

    local logo = createGameLogo(contentFrame)
    logo:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", 32, -12)

    local title = createLabel(contentFrame, "Azeroth Solitaire", "GameFontNormalHuge")
    title:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", 90, -19)
    title:SetTextColor(0.95, 0.83, 0.52, 1)

    modeLabel = createLabel(contentFrame, "Choose a solitaire game", "GameFontNormalSmall")
    modeLabel:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", 92, -48)
    modeLabel:SetTextColor(0.70, 0.69, 0.61, 1)

    local closeButton = CreateFrame("Button", nil, contentFrame)
    closeButton:SetSize(28, 28)
    closeButton:SetPoint("TOPRIGHT", contentFrame, "TOPRIGHT", -22, -15)
    local closeText = createLabel(closeButton, "X", "GameFontNormalLarge")
    closeText:SetPoint("CENTER")
    closeText:SetTextColor(0.85, 0.73, 0.48, 1)
    closeButton:SetScript("OnClick", function()
        frame:Hide()
    end)

    local newDeal = CreateFrame("Button", nil, contentFrame, "UIPanelButtonTemplate")
    newDeal:SetSize(104, 26)
    newDeal:SetPoint("TOPRIGHT", contentFrame, "TOPRIGHT", -39, -46)
    newDeal:SetText("New Deal")
    newDeal:SetScript("OnClick", function()
        if startNewDeal then
            startNewDeal(game.mode)
        end
    end)

    hintButton = CreateFrame("Button", nil, contentFrame, "UIPanelButtonTemplate")
    hintButton:SetSize(64, 26)
    hintButton:SetPoint("TOPRIGHT", newDeal, "TOPLEFT", -8, 0)
    hintButton:SetText("Hint")
    hintButton:SetScript("OnClick", function()
        if showHint then
            showHint()
        end
    end)

    howToButton = CreateFrame("Button", nil, contentFrame, "UIPanelButtonTemplate")
    howToButton:SetSize(28, 26)
    howToButton:SetPoint("TOPRIGHT", hintButton, "TOPLEFT", -6, 0)
    howToButton:SetText("?")
    howToButton:SetScript("OnClick", function()
        if showHowTo then showHowTo(game.mode) end
    end)

    gamesButton = CreateFrame("Button", nil, contentFrame, "UIPanelButtonTemplate")
    gamesButton:SetSize(84, 26)
    gamesButton:SetPoint("TOPRIGHT", howToButton, "TOPLEFT", -6, 0)
    gamesButton:SetText("Games")
    gamesButton:SetScript("OnClick", function()
        if showGameMenu then showGameMenu() end
    end)

    undoButton = CreateFrame("Button", nil, contentFrame, "UIPanelButtonTemplate")
    undoButton:SetSize(64, 26)
    undoButton:SetPoint("TOPRIGHT", gamesButton, "TOPLEFT", -6, 0)
    undoButton:SetText("Undo")
    undoButton:SetScript("OnClick", function()
        if undoLastMove then undoLastMove() end
    end)

    statusText = createLabel(contentFrame, "", "GameFontHighlightSmall")
    statusText:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", 34, -78)
    statusText:SetWidth(535)
    statusText:SetHeight(20)
    statusText:SetJustifyH("LEFT")

    statsText = createLabel(contentFrame, "", "GameFontNormalSmall")
    statsText:SetPoint("TOPRIGHT", contentFrame, "TOPRIGHT", -34, -78)
    statsText:SetWidth(270)
    statsText:SetHeight(20)
    statsText:SetJustifyH("RIGHT")
    statsText:SetTextColor(0.79, 0.74, 0.59, 1)

    stockLabel = createLabel(contentFrame, "", "GameFontNormalSmall")
    stockLabel:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", STOCK_X, -101)
    stockLabel:SetTextColor(0.85, 0.79, 0.63, 1)

    wasteLabel = createLabel(contentFrame, "", "GameFontNormalSmall")
    wasteLabel:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", WASTE_X, -101)
    wasteLabel:SetTextColor(0.85, 0.79, 0.63, 1)

    foundationLabel = createLabel(contentFrame, "FOUNDATIONS", "GameFontNormalSmall")
    foundationLabel:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", FOUNDATION_X, -101)
    foundationLabel:SetTextColor(0.85, 0.79, 0.63, 1)

    tableauLabel = createLabel(contentFrame, "TABLEAU", "GameFontNormalSmall")
    tableauLabel:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", TABLEAU_X, -(TABLEAU_Y - 16))
    tableauLabel:SetTextColor(0.85, 0.79, 0.63, 1)
    completedLabel = createLabel(contentFrame, "", "GameFontNormalSmall")
    completedLabel:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", STOCK_X, -101)
    completedLabel:SetTextColor(0.85, 0.79, 0.63, 1)

    slots.stock = makeSlot(STOCK_X, PILE_Y, "stock", 1, "DRAW")
    slots.waste = makeSlot(WASTE_X, PILE_Y, "waste", 1, "")
    slots.foundations = {}
    for foundationIndex = 1, 12 do
        slots.foundations[foundationIndex] = makeSlot(0, PILE_Y, "foundation", foundationIndex, "A", suits[1].icon)
    end
    slots.tableau = {}
    for columnIndex = 1, 52 do
        slots.tableau[columnIndex] = makeSlot(0, TABLEAU_Y, "tableau", columnIndex, "K")
    end
    slots.cells = {}
    for cellIndex = 1, 8 do
        slots.cells[cellIndex] = makeSlot(0, PILE_Y, "cell", cellIndex, "·")
    end
    slots.reserve = makeSlot(0, PILE_Y, "reserve", 1, "RES")

    hintArrowFrame = CreateFrame("Frame", nil, contentFrame)
    hintArrowFrame:SetAllPoints(contentFrame)
    hintArrowFrame:SetFrameLevel(contentFrame:GetFrameLevel() + 130)
    hintArrowFrame:EnableMouse(false)
    hintArrowFrame.shaftShadow = createHintArrowTexture()
    hintArrowFrame.shaft = createHintArrowTexture()
    hintArrowFrame.headLeftShadow = createHintArrowTexture()
    hintArrowFrame.headRightShadow = createHintArrowTexture()
    hintArrowFrame.headLeft = createHintArrowTexture()
    hintArrowFrame.headRight = createHintArrowTexture()
    hintArrowFrame:Hide()

    gameMenu = CreateFrame("Frame", nil, contentFrame, "BackdropTemplate")
    gameMenu:SetAllPoints(contentFrame)
    gameMenu:SetFrameLevel(contentFrame:GetFrameLevel() + 100)
    gameMenu:EnableMouse(true)
    gameMenu:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile = true, tileSize = 32, edgeSize = 32,
        insets = { left = 11, right = 11, top = 11, bottom = 11 },
    })
    gameMenu:SetBackdropColor(0.025, 0.04, 0.038, 1)
    gameMenu:SetBackdropBorderColor(0.65, 0.53, 0.30, 1)

    local menuLogo = createGameLogo(gameMenu)
    menuLogo:SetPoint("TOPLEFT", gameMenu, "TOPLEFT", 32, -16)

    local menuTitle = createLabel(gameMenu, "Choose a Solitaire Game", "GameFontNormalHuge")
    menuTitle:SetPoint("TOPLEFT", gameMenu, "TOPLEFT", 90, -24)
    menuTitle:SetTextColor(0.95, 0.83, 0.52, 1)
    local menuSubtitle = createLabel(gameMenu, "Choose Play for an available game, or press ? to read its rules.", "GameFontNormalSmall")
    menuSubtitle:SetPoint("TOPLEFT", gameMenu, "TOPLEFT", 92, -56)
    menuSubtitle:SetTextColor(0.75, 0.73, 0.65, 1)

    for slotIndex = 1, GAME_MENU_PAGE_SIZE do
        local column = math.floor((slotIndex - 1) / GAME_MENU_ROWS)
        local row = (slotIndex - 1) % GAME_MENU_ROWS
        local tile = CreateFrame("Frame", nil, gameMenu, "BackdropTemplate")
        tile:SetSize(340, 64)
        tile:SetPoint("TOPLEFT", gameMenu, "TOPLEFT", 32 + column * 350, -(82 + row * 72))
        tile:SetBackdrop({
            bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true, tileSize = 16, edgeSize = 12,
            insets = { left = 3, right = 3, top = 3, bottom = 3 },
        })
        tile:SetBackdropColor(0.035, 0.07, 0.065, 0.96)
        tile:SetBackdropBorderColor(0.45, 0.37, 0.24, 0.9)

        tile.gameTitle = createLabel(tile, "", "GameFontNormal")
        tile.gameTitle:SetPoint("TOPLEFT", tile, "TOPLEFT", 10, -8)
        tile.gameTitle:SetTextColor(0.95, 0.85, 0.63, 1)
        tile.gameSummary = createLabel(tile, "", "GameFontNormalSmall")
        tile.gameSummary:SetPoint("TOPLEFT", tile, "TOPLEFT", 10, -34)
        tile.gameSummary:SetWidth(238)
        tile.gameSummary:SetHeight(16)
        tile.gameSummary:SetJustifyH("LEFT")
        tile.gameSummary:SetWordWrap(false)
        tile.gameSummary:SetTextColor(0.78, 0.77, 0.69, 1)

        tile.playButton = CreateFrame("Button", nil, tile, "UIPanelButtonTemplate")
        tile.playButton:SetSize(48, 24)
        tile.playButton:SetPoint("RIGHT", tile, "RIGHT", -35, 0)
        tile.playButton:SetText("Play")
        tile.playButton:SetScript("OnClick", function(self)
            local info = self:GetParent().gameInfo
            if info and startNewDeal then startNewDeal(info.id) end
        end)

        tile.helpButton = CreateFrame("Button", nil, tile, "UIPanelButtonTemplate")
        tile.helpButton:SetSize(24, 24)
        tile.helpButton:SetPoint("RIGHT", tile, "RIGHT", -6, 0)
        tile.helpButton:SetText("?")
        tile.helpButton:SetScript("OnClick", function(self)
            local info = self:GetParent().gameInfo
            if info and showHowTo then showHowTo(info.id) end
        end)

        tile:Hide()
        menuTiles[slotIndex] = tile
    end

    resumeButton = CreateFrame("Button", nil, gameMenu, "UIPanelButtonTemplate")
    resumeButton:SetSize(126, 28)
    resumeButton:SetPoint("BOTTOMLEFT", gameMenu, "BOTTOMLEFT", 34, 24)
    resumeButton:SetText("Resume Game")
    resumeButton:SetScript("OnClick", function()
        gameMenu:Hide()
        if helpPanel then helpPanel:Hide() end
        refreshUI()
    end)
    resumeButton:Hide()

    menuPageLabel = createLabel(gameMenu, "", "GameFontNormalSmall")
    menuPageLabel:SetSize(72, 24)
    menuPageLabel:SetPoint("BOTTOM", gameMenu, "BOTTOM", 0, 25)
    menuPageLabel:SetJustifyH("CENTER")
    menuPageLabel:SetJustifyV("MIDDLE")
    menuPageLabel:SetTextColor(0.85, 0.79, 0.63, 1)

    menuPreviousButton = CreateFrame("Button", nil, gameMenu, "UIPanelButtonTemplate")
    menuPreviousButton:SetSize(82, 26)
    menuPreviousButton:SetPoint("RIGHT", menuPageLabel, "LEFT", -8, 0)
    menuPreviousButton:SetText("Previous")
    menuPreviousButton:SetScript("OnClick", function()
        menuPage = math.max(1, menuPage - 1)
        if refreshGameMenu then refreshGameMenu() end
    end)

    menuNextButton = CreateFrame("Button", nil, gameMenu, "UIPanelButtonTemplate")
    menuNextButton:SetSize(64, 26)
    menuNextButton:SetPoint("LEFT", menuPageLabel, "RIGHT", 8, 0)
    menuNextButton:SetText("Next")
    menuNextButton:SetScript("OnClick", function()
        menuPage = menuPage + 1
        if refreshGameMenu then refreshGameMenu() end
    end)

    helpPanel = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    helpPanel:SetSize(650, 470)
    helpPanel:SetPoint("CENTER", frame, "CENTER", 0, 0)
    helpPanel:SetFrameLevel(frame:GetFrameLevel() + 200)
    helpPanel:EnableMouse(true)
    helpPanel:SetBackdrop({
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile = true, tileSize = 32, edgeSize = 32,
        insets = { left = 11, right = 11, top = 11, bottom = 11 },
    })
    helpPanel:SetBackdropColor(0.025, 0.04, 0.038, 0.99)
    helpPanel:SetBackdropBorderColor(0.65, 0.53, 0.30, 1)
    helpPanel:Hide()

    helpTitle = createLabel(helpPanel, "How to Play", "GameFontNormalHuge")
    helpTitle:SetPoint("TOPLEFT", helpPanel, "TOPLEFT", 28, -24)
    helpTitle:SetTextColor(0.95, 0.83, 0.52, 1)
    local helpClose = CreateFrame("Button", nil, helpPanel, "UIPanelButtonTemplate")
    helpClose:SetSize(78, 26)
    helpClose:SetPoint("BOTTOMRIGHT", helpPanel, "BOTTOMRIGHT", -28, 24)
    helpClose:SetText("Close")
    helpClose:SetScript("OnClick", function() helpPanel:Hide() end)
    helpText = createLabel(helpPanel, "", "GameFontHighlight")
    helpText:SetPoint("TOPLEFT", helpPanel, "TOPLEFT", 30, -70)
    helpText:SetPoint("BOTTOMRIGHT", helpPanel, "BOTTOMRIGHT", -30, 68)
    helpText:SetJustifyH("LEFT")
    helpText:SetJustifyV("TOP")

    resizeHandle = CreateFrame("Button", nil, frame)
    resizeHandle:SetSize(16, 16)
    resizeHandle:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -8, 8)
    resizeHandle:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    resizeHandle:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
    resizeHandle:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    resizeHandle:SetScript("OnMouseDown", function(_, mouseButton)
        if mouseButton == "LeftButton" then
            frame:StartSizing("BOTTOMRIGHT")
        end
    end)
    resizeHandle:SetScript("OnMouseUp", function()
        frame:StopMovingOrSizing()
    end)
    resizeHandle:SetScript("OnHide", function()
        frame:StopMovingOrSizing()
    end)

    updateContentScale()
    frame:SetScript("OnUpdate", function(_, elapsed)
        if not game.active or not statusText then
            return
        end
        frame.elapsedRefresh = (frame.elapsedRefresh or 0) + elapsed
        if frame.elapsedRefresh >= 1 then
            frame.elapsedRefresh = frame.elapsedRefresh - 1
            refreshStats()
        end
    end)
end

local function selectedCards()
    return rules.SelectedCards(game, game.selected)
end

local function canPlaceOnTableau(card, column)
    return rules.CanPlaceOnTableau(game, card, column)
end

local function getCardKey(card)
    return card and (card.suit .. ":" .. (card.copy or 1) .. ":" .. card.rank) or ""
end

local HINT_STATE_HISTORY_LIMIT = 48

local function getHintStateKey(state)
    local parts = { state.mode or "" }
    local function addPile(label, pile)
        parts[#parts + 1] = label .. "="
        for _, card in ipairs(pile or {}) do
            parts[#parts + 1] = getCardKey(card) .. (card.faceUp and "u" or "d") .. ","
        end
        parts[#parts + 1] = ";"
    end

    addPile("stock", state.stock)
    addPile("waste", state.waste)
    addPile("reserve", state.reserve)
    for index, pile in ipairs(state.tableau or {}) do
        addPile("t" .. index, pile)
    end
    for index = 1, state.cellCount or 0 do
        local card = state.cells and state.cells[index]
        parts[#parts + 1] = "c" .. index .. "=" .. (card and (getCardKey(card) .. (card.faceUp and "u" or "d")) or "-") .. ";"
    end
    for index, pile in ipairs(state.foundations or {}) do
        addPile("f" .. index, pile)
    end
    parts[#parts + 1] = "base=" .. tostring(state.foundationBase or "")
    parts[#parts + 1] = "redeals=" .. tostring(state.redealsRemaining or 0)
    parts[#parts + 1] = "runs=" .. tostring(state.completedRuns or 0)
    return table.concat(parts)
end

local function rememberHintState()
    if not game.active then
        return
    end
    game.hintStateHistory = game.hintStateHistory or {}
    local key = getHintStateKey(game)
    if game.hintStateHistory[#game.hintStateHistory] == key then
        return
    end
    game.hintStateHistory[#game.hintStateHistory + 1] = key
    if #game.hintStateHistory > HINT_STATE_HISTORY_LIMIT then
        table.remove(game.hintStateHistory, 1)
    end
end

local function getCandidateStateKey(candidate)
    if not candidate.source or not candidate.destinationKind then
        return nil
    end

    local simulated = {}
    for _, field in ipairs({
        "mode", "stock", "waste", "cells", "cellCount", "reserve",
        "foundations", "tableau", "tableauCount", "foundationSuits",
        "foundationBase", "foundationBaseRanks", "redealsRemaining",
        "completedRuns", "completedRunTarget", "clockRevealedCount",
        "clockKingsSeen", "clockGameOver",
    }) do
        simulated[field] = cloneValue(game[field])
    end

    local moving = rules.MoveSelected(simulated, candidate.source)
    if not moving or #moving == 0 then
        return nil
    end

    if simulated.mode == "accordion" and candidate.destinationKind == "tableau" then
        table.remove(simulated.tableau, candidate.source.index)
        simulated.tableauCount = #simulated.tableau
    end

    local destinationKind = candidate.destinationKind
    local destinationIndex = candidate.destinationIndex
    if destinationKind == "tableau" then
        local destination = simulated.tableau[destinationIndex]
        if not destination then return nil end
        for _, card in ipairs(moving) do
            destination[#destination + 1] = card
        end
    elseif destinationKind == "foundation" then
        local destination = simulated.foundations[destinationIndex]
        if not destination then return nil end
        for _, card in ipairs(moving) do
            destination[#destination + 1] = card
        end
    elseif destinationKind == "cell" then
        simulated.cells[destinationIndex] = moving[1]
    elseif destinationKind == "reserve" then
        simulated.reserve[#simulated.reserve + 1] = moving[1]
    else
        return nil
    end

    if simulated.mode == "sultan" and destinationKind == "foundation" and candidate.source.kind == "cell" then
        local replacement = table.remove(simulated.waste)
        if not replacement and #simulated.stock > 0 then
            replacement = table.remove(simulated.stock)
        end
        if replacement then
            replacement.faceUp = true
            simulated.cells[candidate.source.index] = replacement
        end
    end
    if simulated.mode == "aceskings" and destinationKind == "foundation"
        and candidate.source.kind == "tableau" and candidate.source.index <= 4
        and #simulated.stock > 0 then
        local replacement = table.remove(simulated.stock)
        replacement.faceUp = true
        simulated.tableau[candidate.source.index][1] = replacement
    end

    rules.FillCanfieldColumns(simulated)
    if destinationKind == "tableau" then
        rules.CompleteSpiderRuns(simulated)
    end
    return getHintStateKey(simulated)
end

local function candidateRepeatsHintState(candidate)
    local key = getCandidateStateKey(candidate)
    if not key then
        return false
    end
    for _, previousKey in ipairs(game.hintStateHistory or {}) do
        if previousKey == key then
            return true
        end
    end
    return false
end

local function isRecentReverse(candidate)
    local history = game.recentTransfers
    local firstRecent = math.max(1, #history - 7)
    for i = #history, firstRecent, -1 do
        local previous = history[i]
        if previous.cardKey == candidate.cardKey
            and previous.cardCount == candidate.cardCount
            and previous.sourceKind == candidate.destinationKind
            and previous.sourceIndex == candidate.destinationIndex
            and previous.destinationKind == candidate.source.kind
            and previous.destinationIndex == candidate.source.index then
            return true
        end
    end
    return false
end

local alternatingColorFoundationModes = {
    klondike = true,
    doubleklondike = true,
    freecell = true,
    easthaven = true,
    yukon = true,
    thievesegypt = true,
    missmilligan = true,
    kingalbert = true,
}

local function hasOppositeColorFoundationPredecessors(card)
    local requiredSuits = {}
    local requiredCopies = #game.foundations >= 8 and 2 or 1
    for suitIndex, suitInfo in ipairs(suits) do
        if suitInfo.color ~= card.color then
            requiredSuits[suitIndex] = 0
        end
    end

    for _, pile in ipairs(game.foundations) do
        local top = pile[#pile]
        if top and requiredSuits[top.suit] ~= nil and top.color ~= card.color
            and top.rank >= card.rank - 1 then
            requiredSuits[top.suit] = requiredSuits[top.suit] + 1
        end
    end

    for _, completedCopies in pairs(requiredSuits) do
        if completedCopies < requiredCopies then
            return false
        end
    end
    return true
end

local function foundationHintPriority(card, foundationIndex)
    local pile = game.foundations[foundationIndex]
    if #pile == 0 or card.rank <= 2 then
        return 100
    end
    if alternatingColorFoundationModes[game.mode] then
        return hasOppositeColorFoundationPredecessors(card) and 30 or nil
    end
    return 60
end

local function findNewDestinationForCard(card, sourceIndex, destinationIndex, allowCell)
    if not card or not card.faceUp then
        return nil
    end
    for foundationIndex = 1, #game.foundations do
        if rules.CanPlaceOnFoundation(game, card, foundationIndex) then
            return { kind = "foundation", index = foundationIndex }
        end
    end
    for columnIndex, column in ipairs(game.tableau) do
        if columnIndex ~= sourceIndex and columnIndex ~= destinationIndex
            and canPlaceOnTableau(card, column) then
            return { kind = "tableau", index = columnIndex }
        end
    end
    if allowCell ~= false then
        for cellIndex = 1, game.cellCount do
            if rules.CanPlaceInCell(game, card, cellIndex) then
                return { kind = "cell", index = cellIndex }
            end
        end
    end
    return nil
end

local freeCellColumnModes = {
    freecell = true,
    bakersgame = true,
    eightoff = true,
    seahaven = true,
}

local function hasUsefulCardForNewEmptyColumn(candidate)
    local source = candidate.source
    if not source or source.kind ~= "tableau" or source.cardIndex ~= 1
        or candidate.destinationKind ~= "tableau"
        or #game.tableau[candidate.destinationIndex] == 0 then
        return false
    end

    if not freeCellColumnModes[game.mode] then
        for _, column in ipairs(game.tableau) do
            if #column == 0 then
                return false
            end
        end
    end

    local emptyColumn = {}
    local function canStart(card, selected, moving)
        return card and canPlaceOnTableau(card, emptyColumn)
            and (not selected or rules.CanMoveStack(game, selected, moving, source.index))
    end

    local wasteTop = game.waste[#game.waste]
    if canStart(wasteTop) then return true end
    for cellIndex = 1, game.cellCount do
        if canStart(game.cells[cellIndex]) then return true end
    end

    if #game.reserve > 0 then
        if game.mode == "kingalbert" or game.mode == "flowergarden" then
            for reserveIndex, card in ipairs(game.reserve) do
                local reserveSource = { kind = "reserve", index = 1, cardIndex = reserveIndex }
                if canStart(card, reserveSource, rules.SelectedCards(game, reserveSource)) then return true end
            end
        else
            local reserveSource = { kind = "reserve", index = 1, cardIndex = #game.reserve }
            local card = game.reserve[#game.reserve]
            if canStart(card, reserveSource, rules.SelectedCards(game, reserveSource)) then return true end
        end
    end

    for columnIndex, column in ipairs(game.tableau) do
        if columnIndex ~= source.index then
            for cardIndex, card in ipairs(column) do
                if card.faceUp then
                    local tableauSource = { kind = "tableau", index = columnIndex, cardIndex = cardIndex }
                    local moving = rules.SelectedCards(game, tableauSource)
                    if #moving > 0 and canStart(card, tableauSource, moving) then return true end
                end
            end
        end
    end
    return false
end

local function getHintCandidatePriority(kind, index, cardIndex, card, cardCount,
    destinationKind, destinationIndex, uncoversHidden, followUpDestination)
    if uncoversHidden and destinationKind ~= "foundation" then
        return 120
    end

    if destinationKind == "foundation" then
        if kind == "foundation" then
            return 15
        end
        local priority = foundationHintPriority(card, destinationIndex)
        if priority and uncoversHidden then
            return 120
        end
        return priority
    end

    if destinationKind == "tableau" then
        if kind == "tableau" then
            if followUpDestination then
                if followUpDestination.kind == "foundation" then return 90 end
                if followUpDestination.kind == "tableau" then return 65 end
                return 25
            end

            local column = game.tableau[index]
            local candidate = {
                source = { kind = kind, index = index, cardIndex = cardIndex },
                destinationKind = destinationKind,
                destinationIndex = destinationIndex,
                cardCount = cardCount,
            }
            if cardIndex == 1 and cardCount == #column
                and hasUsefulCardForNewEmptyColumn(candidate) then
                return 60
            end
            return nil
        elseif kind == "foundation" then
            return game.mode == "crescent" and 15 or nil
        elseif kind == "cell" then
            return 60
        elseif kind == "waste" or kind == "reserve" then
            return 60
        end
    elseif destinationKind == "cell" then
        if kind == "cell" then
            return nil
        elseif kind == "tableau" then
            if followUpDestination then
                if followUpDestination.kind == "foundation" then return 90 end
                if followUpDestination.kind == "tableau" then return 65 end
                return 25
            end
            return 20
        elseif game.mode == "sultan" then
            return kind == "waste" and 60 or nil
        end
        return 20
    end

    return nil
end

local function rememberTransfer(source, destinationKind, destinationIndex, cards)
    game.recentTransfers[#game.recentTransfers + 1] = {
        sourceKind = source.kind,
        sourceIndex = source.index,
        destinationKind = destinationKind,
        destinationIndex = destinationIndex,
        cardKey = getCardKey(cards[1]),
        cardCount = #cards,
    }
    if #game.recentTransfers > 8 then
        table.remove(game.recentTransfers, 1)
    end
end

local function findHintMove()
    if game.mode == "acesup" then
        return nil
    end
    if isMatchRemovalMode(game.mode) then
        return nil
    end
    if game.mode == "pokersquares" then
        return nil
    end
    if isPyramidMode(game.mode) then return nil end
    if game.mode == "calculation" then
        for columnIndex, column in ipairs(game.tableau) do
            local card = column[#column]
            if card then
                for foundationIndex = 1, #game.foundations do
                    if rules.CanPlaceOnFoundation(game, card, foundationIndex) then
                        return {
                            kind = "move",
                            source = { kind = "tableau", index = columnIndex, cardIndex = #column },
                            destinationKind = "foundation",
                            destinationIndex = foundationIndex,
                            card = card,
                            cardKey = getCardKey(card),
                            cardCount = 1,
                            priority = 70,
                        }
                    end
                end
            end
        end
        local current = game.waste[#game.waste]
        if current then
            local destinationIndex = 1
            for columnIndex = 2, #game.tableau do
                if #game.tableau[columnIndex] < #game.tableau[destinationIndex] then
                    destinationIndex = columnIndex
                end
            end
            return {
                kind = "move",
                source = { kind = "waste", index = 1, cardIndex = #game.waste },
                destinationKind = "tableau",
                destinationIndex = destinationIndex,
                card = current,
                cardKey = getCardKey(current),
                cardCount = 1,
                priority = 50,
            }
        end
        return nil
    end
    if isTriPeaksMode(game.mode) then
        for columnIndex = 1, #game.tableau do
            if rules.CanPlayTriPeaks(game, columnIndex) then
                local card = game.tableau[columnIndex][1]
                local source = { kind = "waste", index = 1, cardIndex = #game.waste }
                return {
                    kind = "move",
                    source = source,
                    destinationKind = "tableau",
                    destinationIndex = columnIndex,
                    card = card,
                    cardKey = getCardKey(card),
                    cardCount = 1,
                    priority = 55,
                }
            end
        end
        return nil
    end
    local candidates = {}

    if game.mode == "royalcotillion" and game.waste[#game.waste] then
        for tableauIndex = 1, 16 do
            if #game.tableau[tableauIndex] == 0 then
                local card = game.waste[#game.waste]
                return {
                    kind = "move",
                    source = { kind = "waste", index = 1, cardIndex = #game.waste },
                    destinationKind = "tableau",
                    destinationIndex = tableauIndex,
                    card = card,
                    cardKey = getCardKey(card),
                    cardCount = 1,
                    priority = 50,
                }
            end
        end
    end

    if game.mode == "accordion" then
        for sourceIndex = 2, #game.tableau do
            for _, distance in ipairs({ 1, 3 }) do
                local destinationIndex = sourceIndex - distance
                if destinationIndex >= 1 and rules.CanAccordionMove(game, sourceIndex, destinationIndex) then
                    local sourceColumn = game.tableau[sourceIndex]
                    local card = sourceColumn[#sourceColumn]
                    local source = { kind = "tableau", index = sourceIndex, cardIndex = #sourceColumn }
                    local candidate = {
                        kind = "move",
                        source = source,
                        destinationKind = "tableau",
                        destinationIndex = destinationIndex,
                        card = card,
                        cardKey = getCardKey(card),
                        cardCount = #sourceColumn,
                        priority = 75,
                    }
                    if not isRecentReverse(candidate) and not candidateRepeatsHintState(candidate) then
                        candidates[#candidates + 1] = candidate
                    end
                end
            end
        end
        table.sort(candidates, function(a, b) return a.priority > b.priority end)
        return candidates[1]
    end

    if game.mode == "golf" then
        for columnIndex, column in ipairs(game.tableau) do
            if rules.CanPlayGolf(game, columnIndex) then
                local card = column[#column]
                return {
                    kind = "move",
                    source = { kind = "tableau", index = columnIndex, cardIndex = #column },
                    destinationKind = "waste",
                    destinationIndex = 1,
                    card = card,
                    cardKey = getCardKey(card),
                    cardCount = 1,
                    priority = 80,
                }
            end
        end
        return nil
    end

    local function addCandidate(kind, index, cardIndex, card)
        if not card or not card.faceUp then
            return
        end
        local source = { kind = kind, index = index, cardIndex = cardIndex }
        local moving = rules.SelectedCards(game, source)
        if #moving == 0 then
            return
        end
        local cardCount = #moving
        local exposedCard = kind == "tableau" and cardIndex > 1
            and game.tableau[index][cardIndex - 1] or nil
        local uncoversHidden = exposedCard and not exposedCard.faceUp

        for destinationIndex = 1, #game.tableau do
            if not (game.mode == "crescent" and kind == "foundation")
                and not (kind == "tableau" and index == destinationIndex)
                and canPlaceOnTableau(card, game.tableau[destinationIndex])
                and rules.CanMoveStack(game, source, moving, destinationIndex) then
                local followUpDestination = exposedCard
                    and findNewDestinationForCard(exposedCard, index, destinationIndex)
                local candidatePriority = getHintCandidatePriority(kind, index, cardIndex, card,
                    cardCount, "tableau", destinationIndex, uncoversHidden, followUpDestination)
                if candidatePriority then
                    local candidate = {
                        kind = "move",
                        source = source,
                        destinationKind = "tableau",
                        destinationIndex = destinationIndex,
                        card = card,
                        cardKey = getCardKey(card),
                        cardCount = cardCount,
                        priority = candidatePriority,
                        followUp = followUpDestination and {
                            card = exposedCard,
                            destinationKind = followUpDestination.kind,
                            destinationIndex = followUpDestination.index,
                        } or nil,
                    }
                    if not isRecentReverse(candidate) and not candidateRepeatsHintState(candidate) then
                        candidates[#candidates + 1] = candidate
                    end
                end
            end
        end

        if #moving == 1 then
            for foundationIndex = 1, #game.foundations do
                if rules.CanPlaceOnFoundation(game, card, foundationIndex)
                    and not (kind == "foundation" and index == foundationIndex) then
                    local candidatePriority = getHintCandidatePriority(kind, index, cardIndex, card,
                        cardCount, "foundation", foundationIndex, uncoversHidden)
                    local candidate = {
                        kind = "move",
                        source = source,
                        destinationKind = "foundation",
                        destinationIndex = foundationIndex,
                        card = card,
                        cardKey = getCardKey(card),
                        cardCount = 1,
                        priority = candidatePriority or 0,
                    }
                    if candidatePriority and not isRecentReverse(candidate)
                        and not candidateRepeatsHintState(candidate) then
                        candidates[#candidates + 1] = candidate
                    end
                end
            end

            for cellIndex = 1, game.cellCount do
                if rules.CanPlaceInCell(game, card, cellIndex) then
                    local followUpDestination = exposedCard
                        and findNewDestinationForCard(exposedCard, index, nil, false)
                    local candidatePriority = getHintCandidatePriority(kind, index, cardIndex, card,
                        cardCount, "cell", cellIndex, uncoversHidden, followUpDestination)
                    local candidate = {
                        kind = "move",
                        source = source,
                        destinationKind = "cell",
                        destinationIndex = cellIndex,
                        card = card,
                        cardKey = getCardKey(card),
                        cardCount = 1,
                        priority = candidatePriority or 0,
                        followUp = followUpDestination and {
                            card = exposedCard,
                            destinationKind = followUpDestination.kind,
                            destinationIndex = followUpDestination.index,
                        } or nil,
                    }
                    if candidatePriority and not isRecentReverse(candidate)
                        and not candidateRepeatsHintState(candidate) then
                        candidates[#candidates + 1] = candidate
                    end
                end
            end
        end
    end

    if #game.waste > 0 then
        addCandidate("waste", 1, #game.waste, game.waste[#game.waste])
    end

    for columnIndex, column in ipairs(game.tableau) do
        for cardIndex, card in ipairs(column) do
            if card.faceUp then
                addCandidate("tableau", columnIndex, cardIndex, card)
            end
        end
    end

    for cellIndex = 1, game.cellCount do
        local card = game.cells[cellIndex]
        if card then
            addCandidate("cell", cellIndex, 1, card)
        end
    end

    if #game.reserve > 0 then
        if game.mode == "kingalbert" or game.mode == "flowergarden" then
            for reserveIndex, card in ipairs(game.reserve) do
                addCandidate("reserve", 1, reserveIndex, card)
            end
        else
            addCandidate("reserve", 1, #game.reserve, game.reserve[#game.reserve])
        end
    end

    for foundationIndex, pile in ipairs(game.foundations) do
        local card = pile[#pile]
        if card then
            addCandidate("foundation", foundationIndex, #pile, card)
        end
    end

    table.sort(candidates, function(a, b)
        if a.priority ~= b.priority then return a.priority > b.priority end
        if a.source.kind ~= b.source.kind then return a.source.kind < b.source.kind end
        if a.source.index ~= b.source.index then return a.source.index < b.source.index end
        if a.source.cardIndex ~= b.source.cardIndex then return a.source.cardIndex < b.source.cardIndex end
        if a.destinationKind ~= b.destinationKind then return a.destinationKind < b.destinationKind end
        return a.destinationIndex < b.destinationIndex
    end)
    if candidates[1] and candidates[1].priority <= 20 and #game.stock > 0 then
        return nil
    end
    return candidates[1]
end

showHint = function()
    if game.finished then
        game.message = "This deal is already complete. Start a new deal for more hints."
        refreshUI()
        return
    end

    game.hint = nil
    game.selected = nil
    game.matchSelection = {}

    if game.mode == "gaps" then
        local move = rules.FindGapsMove(game, true, candidateRepeatsHintState)
        if move then
            game.hint = move
            game.selected = move.source
            game.message = "Hint: Move " .. cardName(move.card) .. " into gap "
                .. move.destinationIndex .. ". Click the highlighted gap."
        elseif (game.redealsRemaining or 0) > 0 then
            game.hint = { kind = "draw" }
            game.message = "Hint: No useful non-repeating Gaps move is available. Click REDEAL to reshuffle the unlocked cards."
        elseif rules.FindGapsMove(game) then
            game.message = "Every legal Gaps move repeats a recent move or board position, and no redeals remain. Start a new deal."
        else
            game.message = "No legal gap move or redeal remains. Start a new deal."
        end
        refreshUI()
        return
    end

    if game.mode == "pokersquares" then
        for index = 1, #game.tableau do
            if #game.tableau[index] == 0 then
                game.hint = { kind = "place", destinationIndex = index }
                game.message = "Hint: Place " .. cardName(game.waste[#game.waste])
                    .. " in open square " .. index .. "."
                refreshUI()
                return
            end
        end
    end

    if game.mode == "clock" then
        local card = game.waste[#game.waste]
        local destination = card and card.rank
        game.hint = { kind = "clock" }
        game.message = destination and #game.tableau[destination] > 0
            and ("Hint: Click the current card to place it at clock pile " .. destination .. " and reveal the next card.")
            or "Hint: Click the current card to continue. The matching pile is empty, so this deal will end."
        refreshUI()
        return
    end

    if isPyramidMode(game.mode) then
        local move = rules.FindPyramidMove(game)
        if move then
            game.hint = { kind = "match", indices = move.indices, waste = move.waste }
            if move.king then
                game.message = move.waste
                    and "Hint: Remove the King on the waste pile."
                    or "Hint: Remove the exposed King."
            else
                local function getSourceCard(source)
                    return source.kind == "waste"
                        and game.waste[#game.waste]
                        or game.tableau[source.index][1]
                end
                game.message = "Hint: Pair " .. cardName(getSourceCard(move.sources[1]))
                    .. " with " .. cardName(getSourceCard(move.sources[2])) .. "."
            end
        elseif #game.stock > 0 then
            game.hint = { kind = "draw" }
            game.message = "Hint: Draw a card; there are no available Kings or pairs."
        else
            game.message = "No available King, pair, or stock card. Start a new deal."
        end
        refreshUI()
        return
    end

    for columnIndex, column in ipairs(game.tableau) do
        local top = column[#column]
        if top and not top.faceUp and not isTriPeaksMode(game.mode) then
            game.hint = { kind = "flip", destinationIndex = columnIndex }
            game.message = "Hint: Turn over the face-down card in tableau column " .. columnIndex .. "."
            refreshUI()
            return
        end
    end

    if game.mode == "acesup" then
        for columnIndex = 1, #game.tableau do
            if rules.CanDiscardAcesUp(game, columnIndex) then
                game.hint = { kind = "discard", destinationIndex = columnIndex }
                game.message = "Hint: Click the lower exposed card in tableau pile " .. columnIndex .. " to discard it."
                refreshUI()
                return
            end
        end
    end

    if isMatchRemovalMode(game.mode) then
        local match = rules.FindMatchingCards(game)
        if match then
            game.hint = { kind = "match", indices = match }
            if #match == 3 then
                game.message = "Hint: Remove the three exposed Kings together."
            else
                local first = game.tableau[match[1]][1]
                local second = game.tableau[match[2]][1]
                game.message = "Hint: Remove " .. cardName(first) .. " with " .. cardName(second) .. "."
            end
        elseif game.mode == "montecarlo" then
            local hasEmptySlot, gapBeforeCard, foundGap = false, false, false
            for _, column in ipairs(game.tableau) do
                if #column == 0 then
                    hasEmptySlot = true
                    foundGap = true
                elseif foundGap then
                    gapBeforeCard = true
                end
            end
            if #game.stock > 0 and hasEmptySlot then
                game.hint = { kind = "draw" }
                game.message = "Hint: Click DEAL to close the gaps and deal into the empty spaces."
            elseif #game.stock == 0 and gapBeforeCard then
                game.hint = { kind = "draw" }
                game.message = "Hint: Click SHIFT to close the gaps and reveal new neighboring pairs."
            else
                game.message = "No neighboring pair or available deal. Start a new game."
            end
        else
            game.message = "No matching cards are exposed. Start a new deal."
        end
        refreshUI()
        return
    end

    local move = findHintMove()
    if move then
        game.hint = move
        game.selected = move.source
        local destination
        if move.destinationKind == "foundation" then
            destination = suits[game.foundationSuits[move.destinationIndex]].name .. " foundation"
        elseif move.destinationKind == "cell" then
            destination = "free cell " .. move.destinationIndex
        elseif move.destinationKind == "waste" then
            destination = "waste pile"
        elseif move.destinationKind == "reserve" then
            destination = "reserve pile"
        else
            destination = "tableau column " .. move.destinationIndex
        end
        local message = "Hint: Move " .. cardName(move.card) .. " to the " .. destination .. "."
        if move.followUp then
            local followUpDestination
            if move.followUp.destinationKind == "foundation" then
                followUpDestination = suits[game.foundationSuits[move.followUp.destinationIndex]].name .. " foundation"
            elseif move.followUp.destinationKind == "cell" then
                followUpDestination = "free cell " .. move.followUp.destinationIndex
            else
                followUpDestination = "tableau column " .. move.followUp.destinationIndex
            end
            message = "Hint: Move " .. cardName(move.card) .. " to the " .. destination
                .. " to expose " .. cardName(move.followUp.card) .. " for the " .. followUpDestination .. "."
        end
        game.message = message .. " Click the highlighted destination."
        refreshUI()
        return
    end

    if #game.stock > 0 then
        game.hint = { kind = "draw" }
        game.message = "Hint: Click the highlighted stock to draw a card."
        refreshUI()
        return
    end

    if game.mode == "missmilligan" and #game.reserve == 0 then
        for columnIndex, column in ipairs(game.tableau) do
            local cardIndex = #column
            local card = column[cardIndex]
            if card and card.faceUp then
                local source = { kind = "tableau", index = columnIndex, cardIndex = cardIndex }
                game.hint = {
                    kind = "move", source = source, destinationKind = "reserve",
                    destinationIndex = 1, card = card,
                }
                game.selected = source
                game.message = "Hint: Move a face-up card to the empty reserve."
                refreshUI()
                return
            end
        end
    end

    if game.mode == "cruel" then
        game.hint = { kind = "draw" }
        game.message = "Hint: Click the empty stock to restack the tableau."
        refreshUI()
        return
    end
    if game.mode == "labellelucie" and (game.redealsRemaining or 0) > 0 then
        game.hint = { kind = "draw" }
        game.message = "Hint: Click REDEAL to shuffle the cards still outside the foundations."
        refreshUI()
        return
    end

    if (game.mode == "klondike" or game.mode == "canfield" or game.mode == "doubleklondike"
        or game.mode == "thievesegypt")
        and #game.waste > 0
        and ((game.mode ~= "doubleklondike" and game.mode ~= "thievesegypt")
            or (game.redealsRemaining or 0) > 0) then
        game.hint = { kind = "draw" }
        game.message = "Hint: Click the highlighted stock to recycle the waste pile."
        refreshUI()
        return
    end

    if game.mode == "osmosis" and #game.waste > 0 then
        game.hint = { kind = "draw" }
        game.message = "Hint: Click REDEAL to cycle the waste and deal the next packet."
        refreshUI()
        return
    end
    if game.mode == "crescent" and (game.redealsRemaining or 0) > 0 then
        game.hint = { kind = "draw" }
        game.message = "Hint: Click SHUFFLE to rotate each pile's bottom card to the top."
        refreshUI()
        return
    end
    if game.mode == "sultan" and (game.redealsRemaining or 0) > 0 and #game.waste > 0 then
        game.hint = { kind = "draw" }
        game.message = "Hint: Click REDEAL to shuffle the waste back into the stock."
        refreshUI()
        return
    end

    game.message = "No other move found. Try a different move or start a new deal."
    refreshUI()
end

local function takeSelectedCards()
    local moving = rules.MoveSelected(game, game.selected)
    return moving
end

local function finishIfWon()
    if not rules.IsWon(game) then return false end

    if not game.finished then
        local elapsed = getElapsed()
        game.finished = true
        game.active = false
        game.elapsed = elapsed
        game.message = game.mode == "acesup"
            and "Victory! The four Aces remain."
            or game.mode == "clock"
            and "Victory! The fourth King was the final card revealed."
            or game.mode == "golf"
            and "Victory! The tableau is clear."
            or game.mode == "blackhole"
            and "Victory! The Black Hole is clear."
            or game.mode == "accordion"
            and "Victory! All cards are in one pile."
            or game.mode == "pyramid"
            and "Victory! The pyramid is clear."
            or game.mode == "pokersquares"
            and ("Poker Squares complete. Score: " .. rules.GetPokerSquaresScore(game) .. "/90.")
            or game.mode == "tripeaks"
            and "Victory! All three peaks are clear."
            or game.mode == "montecarlo"
            and "Victory! All cards are removed."
            or isMatchRemovalMode(game.mode)
            and "Victory! The entire layout is clear."
            or (game.mode == "scorpion" or game.mode == "wasp" or game.mode == "simplesimon")
            and "Victory! Four complete same-suit runs are arranged."
            or game.mode:find("spider")
            and ("Victory! All " .. game.completedRunTarget .. " Spider runs are complete.")
            or "Victory! All foundations are complete."
        if database then
            database.gamesWon = database.gamesWon + 1
            if not database.bestTime or game.elapsed < database.bestTime then
                database.bestTime = game.elapsed
            end
        end
    end
    return true
end

local function removeMatchingCards(indices)
    if not rules.CanRemoveMatchingCards(game, indices) then
        return false
    end
    saveUndoState()
    game.selected = nil
    game.matchSelection = {}
    game.hint = nil
    for _, index in ipairs(indices) do
        table.remove(game.tableau[index])
    end
    local dealt = 0
    if game.mode ~= "montecarlo" then
        for _, index in ipairs(indices) do
            if #game.stock > 0 then
                local card = table.remove(game.stock)
                card.faceUp = true
                game.tableau[index][1] = card
                dealt = dealt + 1
            end
        end
    end
    game.moves = game.moves + 1
    if not finishIfWon() then
        game.message = game.mode == "montecarlo"
            and "Removed the matching pair. Clear all neighboring pairs before dealing again."
            or "Removed the match and dealt " .. dealt .. " replacement card(s)."
    end
    refreshUI()
    return true
end

local function removePyramidCards(sources)
    if not rules.CanRemovePyramidCards(game, sources) then return false end
    saveUndoState()
    for _, source in ipairs(sources) do
        if source.kind == "waste" then
            table.remove(game.waste)
        else
            table.remove(game.tableau[source.index])
        end
    end
    game.selected = nil
    game.hint = nil
    game.moves = game.moves + 1
    game.message = "Removed the King or pair totaling 13."
    finishIfWon()
    refreshUI()
    return true
end

local function tryMoveToTableau(columnIndex)
    if not game.selected then
        return false
    end
    if game.mode == "royalcotillion" then
        local destination = game.tableau[columnIndex]
        local moving = selectedCards()
        if columnIndex > 16 or #destination > 0 or game.selected.kind ~= "waste" or #moving ~= 1 then
            game.message = "Royal Cotillion spaces are filled from the waste or stock only."
            refreshUI()
            return false
        end
        saveUndoState()
        moving = rules.MoveSelected(game, game.selected)
        destination[1] = moving[1]
        rememberTransfer({ kind = "waste", index = 1 }, "tableau", columnIndex, moving)
        game.moves = game.moves + 1
        game.selected = nil
        game.hint = nil
        game.message = "Filled tableau space " .. columnIndex .. " with " .. cardName(moving[1]) .. "."
        finishIfWon()
        refreshUI()
        return true
    end
    if game.selected.kind == "tableau" and game.selected.index == columnIndex then
        game.selected = nil
        game.hint = nil
        game.message = "Selection cleared."
        refreshUI()
        return true
    end

    local selected = game.selected
    local moving = selectedCards()
    if game.mode == "crescent" and selected.kind == "foundation" then
        game.message = "Foundation cards can only move to another matching foundation."
        refreshUI()
        return false
    end
    if game.mode == "calculation" then
        if selected.kind ~= "waste" or #moving ~= 1 then
            game.message = "Only the current stock card can be placed on a Calculation pile."
            refreshUI()
            return false
        end
        saveUndoState()
        moving = rules.MoveSelected(game, selected)
        local destination = game.tableau[columnIndex]
        destination[#destination + 1] = moving[1]
        game.moves = game.moves + 1
        game.selected = nil
        game.hint = nil
        game.message = "Placed " .. cardName(moving[1]) .. " on tableau pile " .. columnIndex .. "."
        refreshUI()
        return true
    end
    if game.mode == "accordion" then
        if selected.kind ~= "tableau" or #moving == 0
            or not rules.CanAccordionMove(game, selected.index, columnIndex) then
            game.message = "Move this pile one or three places left onto a matching rank or suit."
            refreshUI()
            return false
        end

        saveUndoState()
        moving = rules.MoveSelected(game, selected)
        table.remove(game.tableau, selected.index)
        game.tableauCount = #game.tableau
        local accordionDestination = game.tableau[columnIndex]
        for _, card in ipairs(moving) do
            accordionDestination[#accordionDestination + 1] = card
        end
        rememberTransfer(selected, "tableau", columnIndex, moving)
        game.moves = game.moves + 1
        if not finishIfWon() then
            game.message = "Moved the pile onto a matching rank or suit."
        end
        refreshUI()
        return true
    end
    local destination = game.tableau[columnIndex]
    if #moving == 0 or not rules.CanMoveStack(game, game.selected, moving, columnIndex)
        or not canPlaceOnTableau(moving[1], destination) then
        game.message = "That card or stack cannot go there."
        refreshUI()
        return false
    end

    saveUndoState()
    moving = rules.MoveSelected(game, selected)
    for _, card in ipairs(moving) do
        destination[#destination + 1] = card
    end

    rememberTransfer(selected, "tableau", columnIndex, moving)
    rules.FillCanfieldColumns(game)
    if rules.CompleteSpiderRuns(game) then
        game.message = "Completed a Spider run."
    end
    game.moves = game.moves + 1
    if not finishIfWon() then
        game.message = "Moved " .. cardName(moving[1]) .. " to the tableau."
    end
    refreshUI()
    return true
end

local function tryMoveToWaste()
    if game.mode ~= "golf" or not game.selected then
        return false
    end
    local selected = game.selected
    local moving = selectedCards()
    local column = selected.kind == "tableau" and game.tableau[selected.index]
    if #moving ~= 1 or not column or selected.cardIndex ~= #column
        or not rules.CanPlayGolf(game, selected.index) then
        game.message = "Play a top card one rank above or below the waste card."
        refreshUI()
        return false
    end

    saveUndoState()
    moving = rules.MoveSelected(game, selected)
    game.waste[#game.waste + 1] = moving[1]
    game.selected = nil
    game.hint = nil
    game.moves = game.moves + 1
    if not finishIfWon() then
        game.message = "Played " .. cardName(moving[1]) .. " onto the waste."
    end
    refreshUI()
    return true
end

local function tryMoveToFoundation(suitIndex)
    if not game.selected then
        game.message = "Select a card first."
        refreshUI()
        return false
    end

    local selected = game.selected
    local moving = selectedCards()
    if #moving ~= 1 then
        game.message = "Only a single card can move to a foundation."
        refreshUI()
        return false
    end

    local card = moving[1]
    local refillSultanCell = game.mode == "sultan" and selected.kind == "cell" and selected.index
    local destination = game.foundations[suitIndex]
    if not rules.CanPlaceOnFoundation(game, card, suitIndex) then
        game.message = game.mode == "canfield"
            and "Foundations build upward from the base rank, wrapping King to Ace."
            or "That card does not fit this foundation."
        refreshUI()
        return false
    end

    saveUndoState()
    moving = rules.MoveSelected(game, selected)
    destination[#destination + 1] = moving[1]
    if refillSultanCell then
        local replacement = table.remove(game.waste)
        if not replacement and #game.stock > 0 then
            replacement = table.remove(game.stock)
        end
        if replacement then
            replacement.faceUp = true
            game.cells[refillSultanCell] = replacement
        end
    end
    if game.mode == "aceskings" and selected.kind == "tableau"
        and selected.index <= 4 and #game.stock > 0 then
        local replacement = table.remove(game.stock)
        replacement.faceUp = true
        game.tableau[selected.index][1] = replacement
    end
    rememberTransfer(selected, "foundation", suitIndex, moving)
    rules.FillCanfieldColumns(game)
    game.moves = game.moves + 1

    if not finishIfWon() then
        game.message = "Moved " .. cardName(card) .. " to its foundation."
    end
    refreshUI()
    return true
end

local function tryMoveToCell(cellIndex)
    if not game.selected then
        return false
    end
    if game.mode == "sultan" and game.selected.kind ~= "waste" then
        game.message = "Only the current waste card can fill an empty Sultan reserve."
        refreshUI()
        return false
    end
    local moving = selectedCards()
    if #moving ~= 1 or not rules.CanPlaceInCell(game, moving[1], cellIndex) then
        game.message = "A FreeCell can hold one card, and the cell must be empty."
        refreshUI()
        return false
    end
    saveUndoState()
    local selected = game.selected
    local cards = takeSelectedCards()
    game.cells[cellIndex] = cards[1]
    rememberTransfer(selected, "cell", cellIndex, cards)
    game.moves = game.moves + 1
    game.message = "Moved " .. cardName(cards[1]) .. " to a free cell."
    refreshUI()
    return true
end

local function tryMoveToMissMilliganReserve()
    if game.mode ~= "missmilligan" or not game.selected then return false end
    local moving = selectedCards()
    if #game.stock > 0 or #game.reserve > 0 or game.selected.kind ~= "tableau" or #moving == 0 then
        game.message = "The reserve opens after the stock is empty and must be empty before you store a sequence."
        refreshUI()
        return false
    end
    saveUndoState()
    local selected = game.selected
    moving = rules.MoveSelected(game, selected)
    game.reserve = moving
    rememberTransfer(selected, "reserve", 1, moving)
    game.moves = game.moves + 1
    game.selected = nil
    game.hint = nil
    game.message = "Stored a valid sequence in the reserve."
    refreshUI()
    return true
end

local function findDropTarget(sourceButton)
    if not GetMouseFoci then
        return nil
    end

    local foci = GetMouseFoci() or {}
    for _, focus in ipairs(foci) do
        local current = focus
        while current and current ~= frame do
            if current ~= sourceButton and current.dropTargetKind then
                return { kind = current.dropTargetKind, index = current.dropTargetIndex }
            end

            local entry = current.entry
            if current ~= sourceButton and entry and entry.kind == "tableau" then
                return { kind = "tableau", index = entry.index }
            elseif current ~= sourceButton and entry and entry.kind == "foundation" then
                return { kind = "foundation", index = entry.index }
            elseif current ~= sourceButton and entry and entry.kind == "cell" then
                return { kind = "cell", index = entry.index }
            elseif current ~= sourceButton and entry and entry.kind == "waste" and game.mode == "golf" then
                return { kind = "waste", index = 1 }
            end

            if not current.GetParent then
                break
            end
            current = current:GetParent()
        end
    end

    return nil
end

local function createDragPreview()
    if dragPreview then
        return
    end

    dragPreview = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    dragPreview:SetSize(CARD_WIDTH + 8, CARD_HEIGHT + 8)
    dragPreview:SetFrameStrata("TOOLTIP")
    dragPreview:EnableMouse(false)
    dragPreview:SetBackdrop({
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true,
        tileSize = 16,
        edgeSize = 12,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    dragPreview:SetBackdropColor(0.08, 0.10, 0.12, 0.96)
    dragPreview:SetBackdropBorderColor(0.82, 0.67, 0.35, 1)

    local icon = dragPreview:CreateTexture(nil, "ARTWORK")
    icon:SetPoint("CENTER", dragPreview, "CENTER", 0, -1)
    icon:SetSize(58, 58)
    icon:SetTexCoord(0.06, 0.94, 0.06, 0.94)
    dragPreview.icon = icon

    local title = createLabel(dragPreview, "", "GameFontNormalSmall")
    title:SetPoint("TOPLEFT", dragPreview, "TOPLEFT", 7, -6)
    dragPreview.title = title

    local count = createLabel(dragPreview, "", "GameFontNormalSmall")
    count:SetPoint("BOTTOMRIGHT", dragPreview, "BOTTOMRIGHT", -7, 6)
    count:SetTextColor(1, 0.91, 0.65, 1)
    dragPreview.count = count

    dragPreview:SetScript("OnUpdate", function(self)
        local cursorX, cursorY = GetCursorPosition()
        local scale = UIParent:GetEffectiveScale()
        self:ClearAllPoints()
        self:SetPoint("CENTER", UIParent, "BOTTOMLEFT", cursorX / scale, cursorY / scale)
    end)
end

beginCardDrag = function(button)
    local entry = button.entry
    if game.finished or not entry or not entry.card or not entry.card.faceUp then
        return
    end
    if isMatchRemovalMode(game.mode) or isTriPeaksMode(game.mode)
        or game.mode == "pokersquares" then return end
    if entry.kind == "waste" and entry.cardIndex ~= #game.waste then
        return
    end
    if game.mode == "golf" and entry.kind == "waste" then
        return
    end
    if game.mode == "accordion" and entry.kind == "tableau"
        and entry.cardIndex ~= #game.tableau[entry.index] then
        return
    end
    if game.mode == "royalcotillion" and entry.kind == "tableau"
        and entry.index >= 17 and entry.cardIndex ~= #game.tableau[entry.index] then
        return
    end
    if game.mode == "crescent" and entry.kind == "tableau"
        and entry.cardIndex ~= #game.tableau[entry.index] then
        return
    end

    if entry.kind == "tableau" then
        game.selected = { kind = "tableau", index = entry.index, cardIndex = entry.cardIndex }
    elseif entry.kind == "waste" then
        game.selected = { kind = "waste", index = 1, cardIndex = #game.waste }
    elseif entry.kind == "foundation" then
        local pile = game.foundations[entry.index]
        if entry.cardIndex ~= #pile then
            return
        end
        game.selected = { kind = "foundation", index = entry.index, cardIndex = #pile }
    elseif entry.kind == "cell" then
        if not game.cells[entry.index] then return end
        game.selected = { kind = "cell", index = entry.index, cardIndex = 1 }
    elseif entry.kind == "reserve" then
        local openReserve = game.mode == "kingalbert" or game.mode == "flowergarden"
        local sequenceReserve = game.mode == "missmilligan"
        if not openReserve and not sequenceReserve and entry.cardIndex ~= #game.reserve then return end
        game.selected = { kind = "reserve", index = 1,
            cardIndex = (openReserve or sequenceReserve) and entry.cardIndex or #game.reserve }
    else
        return
    end

    local moving = selectedCards()
    if #moving == 0 then
        game.selected = nil
        return
    end

    game.dragging = { source = button }
    button:SetAlpha(0.42)
    setBorderColor(button.border, 0.97, 0.78, 0.26, 1)
    if statusText then
        statusText:SetText(game.mode == "golf"
            and "Drop on the waste pile."
            or "Drop on a tableau column or foundation.")
    end

    createDragPreview()
    dragPreview.icon:SetTexture("Interface\\Icons\\" .. suits[entry.card.suit].icon)
    dragPreview.title:SetText(ranks[entry.card.rank] .. suits[entry.card.suit].symbol)
    dragPreview.title:SetTextColor(suits[entry.card.suit].r, suits[entry.card.suit].g, suits[entry.card.suit].b)
    dragPreview.count:SetText(#moving > 1 and ("x" .. #moving) or "")
    dragPreview:Show()
end

finishCardDrag = function(button)
    local dragging = game.dragging
    if not dragging then
        return
    end

    local target = findDropTarget(dragging.source)
    game.dragging = nil
    button.suppressClick = true
    button:SetAlpha(1)
    if dragPreview then
        dragPreview:Hide()
    end

    if target and target.kind == "tableau" and game.mode == "gaps" then
        onCardClicked({ kind = "tableau", index = target.index })
    elseif target and target.kind == "reserve" and game.mode == "missmilligan" then
        tryMoveToMissMilliganReserve()
    elseif target and target.kind == "tableau" then
        tryMoveToTableau(target.index)
    elseif target and target.kind == "foundation" then
        tryMoveToFoundation(target.index)
    elseif target and target.kind == "cell" then
        tryMoveToCell(target.index)
    elseif target and target.kind == "waste" and game.mode == "golf" then
        tryMoveToWaste()
    else
        game.message = game.mode == "golf"
            and "Drop the card onto the waste pile."
            or "Drop onto a tableau column or foundation."
        refreshUI()
    end
end

local function drawFromStock()
    if game.finished then
        return
    end
    local undoSnapshot = captureUndoState()
    game.selected = nil
    game.hint = nil
    local ok, message = rules.DrawStock(game)
    if ok then
        game.undoHistory[#game.undoHistory + 1] = undoSnapshot
        rules.CompleteSpiderRuns(game)
        if not finishIfWon() then
            game.message = message
        end
    else
        game.message = message
    end
    refreshUI()
end

onCardClicked = function(entry)
    if not entry or game.finished then
        return
    end

    if entry.kind == "stock" then
        drawFromStock()
        return
    end

    if game.mode == "gaps" then
        if entry.kind ~= "tableau" then return end
        local column = game.tableau[entry.index]
        local card = column and column[1]
        if not card then
            if game.selected and game.selected.kind == "tableau"
                and rules.CanMoveGapsCard(game, game.selected.index, entry.index) then
                saveUndoState()
                local selected = game.selected
                local moving = rules.MoveSelected(game, selected)
                game.tableau[entry.index][1] = moving[1]
                rememberTransfer(selected, "tableau", entry.index, moving)
                game.moves = game.moves + 1
                game.selected = nil
                game.hint = nil
                if not finishIfWon() then
                    game.message = "Moved " .. cardName(moving[1]) .. " into gap " .. entry.index .. "."
                end
            else
                game.message = "That gap needs the next same-suit rank to its left, or any Two at a row start."
            end
            refreshUI()
            return
        end
        if entry.cardIndex and entry.cardIndex ~= 1 then return end
        if game.selected and game.selected.kind == "tableau" and game.selected.index == entry.index then
            game.selected = nil
            game.hint = nil
            game.message = "Selection cleared."
        else
            game.selected = { kind = "tableau", index = entry.index, cardIndex = 1 }
            game.hint = nil
            game.message = "Selected " .. cardName(card) .. ". Choose a legal open gap."
        end
        refreshUI()
        return
    end

    if game.mode == "royalcotillion" and entry.kind == "tableau"
        and entry.index >= 17 and entry.cardIndex ~= #game.tableau[entry.index] then
        game.message = "Only the top card of a Royal Cotillion reserve pile can move."
        refreshUI()
        return
    end
    if game.mode == "crescent" and entry.kind == "tableau"
        and entry.cardIndex ~= #game.tableau[entry.index] then
        game.message = "Only the exposed top card of a Crescent pile can move."
        refreshUI()
        return
    end

    if game.mode == "clock" and entry.kind == "waste" then
        saveUndoState()
        local ok, message, terminal = rules.PlayClockCard(game)
        if ok then
            if terminal and rules.IsWon(game) then
                finishIfWon()
            elseif terminal then
                game.finished = true
                game.active = false
                game.elapsed = getElapsed()
                game.message = message
            else
                game.message = message
            end
        else
            game.message = message
        end
        refreshUI()
        return
    end

    if entry.kind == "waste" and entry.cardIndex ~= #game.waste then
        return
    end

    if game.mode == "golf" and entry.kind == "waste" then
        if game.selected then tryMoveToWaste() end
        return
    end

    if game.mode == "acesup" then
        if entry.kind == "tableau" and entry.card and entry.cardIndex == #game.tableau[entry.index] then
            if rules.CanDiscardAcesUp(game, entry.index) then
                saveUndoState()
                local discarded = table.remove(game.tableau[entry.index])
                game.selected = nil
                game.hint = nil
                game.moves = game.moves + 1
                game.message = "Discarded " .. cardName(discarded) .. "."
                if not finishIfWon() then refreshUI() end
            else
                game.message = "No higher exposed card of the same suit can discard this card."
                refreshUI()
            end
        end
        return
    end

    if isPyramidMode(game.mode) then
        local source, card
        if entry.kind == "tableau" then
            local column = game.tableau[entry.index]
            card = column and column[1]
            if not card then return end
            if not rules.IsPyramidExposed(game, entry.index) then
                game.message = "That card is covered by the row below it."
                refreshUI()
                return
            end
            source = { kind = "tableau", index = entry.index, cardIndex = 1 }
        elseif entry.kind == "waste" and #game.waste > 0 then
            card = game.waste[#game.waste]
            source = { kind = "waste", index = 1, cardIndex = #game.waste }
        else
            return
        end

        if card.rank == 13 then
            removePyramidCards({ source })
            return
        end
        if game.selected and selectedMatches(entry) then
            game.selected = nil
            game.hint = nil
            game.message = "Selection cleared."
            refreshUI()
            return
        end
        if game.selected then
            local prior = game.selected
            if rules.CanRemovePyramidCards(game, { prior, source }) then
                removePyramidCards({ prior, source })
                return
            end
            game.selected = source
            game.message = "Those cards do not total 13. Select another card."
        else
            game.selected = source
            game.message = "Selected " .. cardName(card) .. ". Choose another exposed card totaling 13."
        end
        game.hint = nil
        refreshUI()
        return
    end

    if game.mode == "calculation" then
        if entry.kind == "tableau" then
            local column = game.tableau[entry.index]
            if #game.waste > 0 then
                game.selected = { kind = "waste", index = 1, cardIndex = #game.waste }
                tryMoveToTableau(entry.index)
            elseif entry.card and column and entry.cardIndex == #column then
                if selectedMatches(entry) then
                    game.selected = nil
                    game.message = "Selection cleared."
                else
                    game.selected = { kind = "tableau", index = entry.index, cardIndex = #column }
                    game.message = "Selected " .. cardName(entry.card) .. ". Play it to a matching foundation."
                end
                game.hint = nil
                refreshUI()
            end
        elseif entry.kind == "foundation" and game.selected then
            tryMoveToFoundation(entry.index)
        end
        return
    end

    if isTriPeaksMode(game.mode) then
        if entry.kind == "tableau" and entry.card then
            if rules.CanPlayTriPeaks(game, entry.index) then
                saveUndoState()
                local card = table.remove(game.tableau[entry.index])
                game.waste[#game.waste + 1] = card
                for columnIndex = 1, #game.tableau do
                    local candidate = game.tableau[columnIndex][1]
                    if candidate and not candidate.faceUp and rules.IsTriPeaksExposed(game, columnIndex) then
                        candidate.faceUp = true
                    end
                end
                game.selected = nil
                game.hint = nil
                game.moves = game.moves + 1
                game.message = "Played " .. cardName(card) .. " to the waste."
                finishIfWon()
                refreshUI()
            elseif not entry.card.faceUp then
                game.message = "That card is still covered by cards below it."
                refreshUI()
            else
                game.message = "Play an exposed card one rank above or below the waste."
                refreshUI()
            end
        end
        return
    end

    if game.mode == "pokersquares" then
        if entry.kind == "tableau" then
            if rules.CanPlacePokerSquare(game, entry.index) then
                saveUndoState()
                local card = table.remove(game.waste)
                card.faceUp = true
                game.tableau[entry.index][1] = card
                game.moves = game.moves + 1
                game.selected = nil
                game.hint = nil
                if not rules.IsWon(game) and #game.stock > 0 then
                    local nextCard = table.remove(game.stock)
                    nextCard.faceUp = true
                    game.waste[#game.waste + 1] = nextCard
                    game.message = "Placed " .. cardName(card) .. ". Place the next card in an empty square."
                else
                    game.message = "Placed " .. cardName(card) .. "."
                end
                finishIfWon()
                refreshUI()
            else
                game.message = "Choose an empty square for the current card."
                refreshUI()
            end
        end
        return
    end

    if isMatchRemovalMode(game.mode) then
        local column = entry.kind == "tableau" and game.tableau[entry.index]
        if not column or not entry.card or not entry.card.faceUp or entry.cardIndex ~= #column then
            return
        end
        local indices = game.matchSelection or {}
        for selectedIndex, index in ipairs(indices) do
            if index == entry.index then
                table.remove(indices, selectedIndex)
                game.matchSelection = indices
                game.hint = nil
                game.message = "Match selection cleared."
                refreshUI()
                return
            end
        end

        local proposed = {}
        for _, index in ipairs(indices) do proposed[#proposed + 1] = index end
        proposed[#proposed + 1] = entry.index
        if rules.CanRemoveMatchingCards(game, proposed) then
            removeMatchingCards(proposed)
            return
        end

        local isThreeKings = game.mode == "elevens" and #proposed == 2
        if isThreeKings then
            for _, index in ipairs(proposed) do
                local card = game.tableau[index][1]
                if not card or card.rank ~= 13 then isThreeKings = false break end
            end
        end
        if #proposed < 2 or isThreeKings then
            game.matchSelection = proposed
            game.hint = nil
            game.message = isThreeKings
                and "Two Kings selected. Select a third King to remove them."
                or ("Selected " .. cardName(entry.card) .. ". Choose a matching card.")
        else
            game.matchSelection = { entry.index }
            game.hint = nil
            game.message = "Those cards do not make a pair. Choose another card."
        end
        refreshUI()
        return
    end

    if game.selected and selectedMatches(entry) then
        game.selected = nil
        game.hint = nil
        game.message = "Selection cleared."
        refreshUI()
        return
    end

    if entry.kind == "tableau" and entry.card and not entry.card.faceUp then
        local column = game.tableau[entry.index]
        if entry.cardIndex == #column and not game.selected then
            saveUndoState()
            entry.card.faceUp = true
            game.hint = nil
            game.moves = game.moves + 1
            game.message = "Turned over " .. cardName(entry.card) .. "."
            refreshUI()
        end
        return
    end

    if game.selected then
        if entry.kind == "tableau" then
            tryMoveToTableau(entry.index)
            return
        elseif entry.kind == "foundation" then
            tryMoveToFoundation(entry.index)
            return
        elseif entry.kind == "cell" then
            tryMoveToCell(entry.index)
            return
        elseif entry.kind == "waste" and game.mode == "golf" then
            tryMoveToWaste()
            return
        end
    end

    if game.mode == "accordion" and entry.kind == "tableau"
        and entry.cardIndex ~= #game.tableau[entry.index] then
        game.message = "Select the top card of the pile to move it."
        refreshUI()
        return
    end

    game.hint = nil
    if entry.kind == "tableau" and entry.card and entry.card.faceUp then
        game.selected = {
            kind = "tableau",
            index = entry.index,
            cardIndex = entry.cardIndex,
        }
        game.message = "Selected " .. cardName(entry.card) .. ". Choose a destination."
    elseif entry.kind == "waste" then
        game.selected = { kind = "waste", index = 1, cardIndex = #game.waste }
        game.message = "Selected " .. cardName(entry.card) .. ". Choose a destination."
    elseif entry.kind == "cell" and game.cells[entry.index] then
        game.selected = { kind = "cell", index = entry.index, cardIndex = 1 }
        game.message = "Selected " .. cardName(entry.card) .. ". Choose a destination."
    elseif entry.kind == "reserve"
        and ((game.mode == "kingalbert" or game.mode == "flowergarden" or game.mode == "missmilligan")
            or entry.cardIndex == #game.reserve) then
        local openReserve = game.mode == "kingalbert" or game.mode == "flowergarden"
        game.selected = { kind = "reserve", index = 1,
            cardIndex = (openReserve or game.mode == "missmilligan") and entry.cardIndex or #game.reserve }
        game.message = "Selected " .. cardName(entry.card) .. ". Choose a destination."
    elseif entry.kind == "foundation" then
        local pile = game.foundations[entry.index]
        if game.mode ~= "sultan" and #pile > 0 and entry.cardIndex == #pile then
            game.selected = {
                kind = "foundation",
                index = entry.index,
                cardIndex = #pile,
            }
            game.message = "Selected " .. cardName(entry.card) .. ". Choose a tableau column."
        end
    end

    refreshUI()
end

onCardDoubleClicked = function(entry)
    if game.finished or not entry or not entry.card or not entry.card.faceUp then
        return
    end
    if game.mode == "acesup" then
        game.message = "Click a lower exposed card when a higher card of its suit is showing."
        refreshUI()
        return
    end
    if game.mode == "golf" then
        local column = entry.kind == "tableau" and game.tableau[entry.index]
        if column and entry.cardIndex == #column then
            game.selected = { kind = "tableau", index = entry.index, cardIndex = entry.cardIndex }
            tryMoveToWaste()
        else
            game.message = "Only a top tableau card can be played in Golf."
            refreshUI()
        end
        return
    end
    if game.mode == "accordion" then
        game.message = "Select a pile, then move it one or three positions left onto a matching rank or suit."
        refreshUI()
        return
    end
    if game.mode == "gaps" then
        game.message = "Select a card, then click the legal gap beside its same-suit predecessor."
        refreshUI()
        return
    end
    if game.mode == "sultan" and entry.kind == "foundation" and entry.index == 5 then
        game.message = "The King of Hearts is the Sultan and cannot be moved or built upon."
        refreshUI()
        return
    end
    if #game.foundations == 0 then
        game.message = "Spider completes full King-to-Ace runs automatically."
        refreshUI()
        return
    end

    if entry.kind == "tableau" then
        local column = game.tableau[entry.index]
        if entry.cardIndex ~= #column then
            game.message = "Double-click moves a single card to its foundation."
            refreshUI()
            return
        end
        game.selected = {
            kind = "tableau",
            index = entry.index,
            cardIndex = entry.cardIndex,
        }
    elseif entry.kind == "waste" and entry.cardIndex == #game.waste then
        game.selected = { kind = "waste", index = 1, cardIndex = #game.waste }
    elseif entry.kind == "cell" and game.cells[entry.index] then
        game.selected = { kind = "cell", index = entry.index, cardIndex = 1 }
    elseif entry.kind == "reserve"
        and ((game.mode == "kingalbert" or game.mode == "flowergarden") or entry.cardIndex == #game.reserve) then
        local openReserve = game.mode == "kingalbert" or game.mode == "flowergarden"
        game.selected = { kind = "reserve", index = 1,
            cardIndex = openReserve and entry.cardIndex or #game.reserve }
    else
        return
    end

    local foundationIndex
    for i = 1, #game.foundations do
        if rules.CanPlaceOnFoundation(game, entry.card, i) then
            foundationIndex = i
            break
        end
    end
    game.hint = nil
    if foundationIndex then
        tryMoveToFoundation(foundationIndex)
    else
        game.message = "That card is not ready for a foundation yet."
        refreshUI()
    end
end

handleSlotClick = function(kind, index)
    if game.finished then
        return
    end
    if kind == "stock" then
        drawFromStock()
    elseif kind == "tableau" then
        if game.mode == "pokersquares" or game.mode == "gaps" then
            onCardClicked({ kind = "tableau", index = index })
        elseif game.mode == "calculation" then
            onCardClicked({ kind = "tableau", index = index })
        else
            tryMoveToTableau(index)
        end
    elseif kind == "foundation" then
        tryMoveToFoundation(index)
    elseif kind == "cell" then
        tryMoveToCell(index)
    elseif kind == "reserve" and game.mode == "missmilligan" then
        tryMoveToMissMilliganReserve()
    elseif kind == "waste" and game.selected then
        if game.mode == "golf" then
            tryMoveToWaste()
        else
            game.selected = nil
            game.hint = nil
            game.message = "Selection cleared."
            refreshUI()
        end
    end
end

refreshUI = function()
    if not frame then
        return
    end
    rememberHintState()

    for _, button in ipairs(cardPool) do
        button:Hide()
        button.entry = nil
    end
    cardPoolUsed = 0
    if hintArrowFrame then
        hintArrowFrame:Hide()
    end

    local modeInfo = rules.GetInfo(game.mode)
    local modeId = game.mode
    TABLEAU_Y = modeId == "grandfathersclock" and 365 or 270
    modeLabel:SetText(modeInfo and modeInfo.title or "Solitaire")
    tableauLabel:SetText("TABLEAU")
    tableauLabel:Show()
    local function placeSlot(button, x, y, slotScale)
        button:ClearAllPoints()
        button:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", x, -y)
        local scale = slotScale or 1
        button:SetSize(CARD_WIDTH * scale, CARD_HEIGHT * scale)
        button:Show()
    end
    local function hideSlot(button)
        button:Hide()
        setBorderColor(button.border, 0.48, 0.43, 0.30, 0.9)
    end

    hideSlot(slots.stock)
    hideSlot(slots.waste)
    hideSlot(slots.reserve)
    for index = 1, #slots.foundations do hideSlot(slots.foundations[index]) end
    for index = 1, #slots.tableau do hideSlot(slots.tableau[index]) end
    for index = 1, #slots.cells do hideSlot(slots.cells[index]) end

    local hasStock = modeId == "montecarlo" or (modeId ~= "freecell" and modeId ~= "clock" and modeId ~= "grandfathersclock" and modeId ~= "crescent" and modeId ~= "gaps" and modeId ~= "pokersquares" and modeId ~= "bakersdozen"
        and modeId ~= "bakersgame" and modeId ~= "eightoff" and modeId ~= "seahaven"
        and modeId ~= "yukon" and modeId ~= "russian" and modeId ~= "alaska" and modeId ~= "castle"
        and modeId ~= "simplesimon" and modeId ~= "penguin"
        and modeId ~= "kingalbert" and modeId ~= "flowergarden" and modeId ~= "blackhole"
        and modeId ~= "accordion"
        and not isMatchRemovalMode(modeId))
    local hasWaste = modeId == "klondike" or modeId == "australian" or modeId == "tripeaks"
        or modeId == "pyramid"
        or modeId == "osmosis"
        or modeId == "pokersquares"
        or modeId == "clock"
        or modeId == "aceskings"
        or modeId == "forty" or modeId == "busyaces" or modeId == "canfield" or modeId == "doubleklondike"
        or modeId == "josephine" or modeId == "thievesegypt" or modeId == "golf"
        or modeId == "royalcotillion" or modeId == "sultan"
    local foundationCount = #game.foundations
    local foundationGap = 92
    local foundationSpan = foundationCount > 0
        and (CARD_WIDTH + (foundationCount - 1) * foundationGap)
        or 0
    local foundationStart = FRAME_WIDTH - 28 - foundationSpan
    local cellStartX = game.cellCount > 4 and 32 or 230
    local cellGap = game.cellCount > 4 and 84 or 92

    if hasStock then
        placeSlot(slots.stock, 32, PILE_Y)
        stockLabel:ClearAllPoints()
        stockLabel:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", 32, -101)
        stockLabel:SetText(modeId == "labellelucie"
            and ("REDEALS  (" .. (game.redealsRemaining or 0) .. ")")
            or (modeId == "montecarlo" and "DEAL / SHIFT  (" .. #game.stock .. ")"
                or modeId == "osmosis" and ("STOCK / REDEAL  (" .. #game.stock .. ")")
                or modeId == "sultan" and ("STOCK " .. #game.stock .. "  R" .. (game.redealsRemaining or 0))
                or modeId == "missmilligan" and ("STOCK  (" .. #game.stock .. ")  |  RESERVE "
                    .. (#game.reserve > 0 and "IN USE" or (#game.stock == 0 and "OPEN" or "LOCKED")))
                or "STOCK  (" .. #game.stock .. ")"))
        stockLabel:Show()
        local stockMark = ""
        if #game.stock > 0 then
            stockMark = modeId == "montecarlo" and "DEAL"
                or modeId == "osmosis" and "DRAW 3"
                or modeId == "missmilligan" and "DEAL"
                or (modeId:find("spider") or modeId == "easthaven"
                or modeId == "scorpion" or modeId == "wasp") and "DEAL" or "DRAW"
        elseif modeId == "missmilligan" then
            stockMark = "EMPTY"
        elseif modeId == "cruel" then
            stockMark = "REDEAL"
        elseif modeId == "montecarlo" then
            stockMark = "SHIFT"
        elseif modeId == "labellelucie" and (game.redealsRemaining or 0) > 0 then
            stockMark = "REDEAL"
        elseif modeId == "osmosis" and #game.waste > 0 then
            stockMark = "REDEAL"
        elseif modeId == "sultan" and (game.redealsRemaining or 0) > 0 and #game.waste > 0 then
            stockMark = "REDEAL"
        elseif (modeId == "klondike" or modeId == "canfield"
            or ((modeId == "doubleklondike" or modeId == "thievesegypt")
                and (game.redealsRemaining or 0) > 0))
            and #game.waste > 0 then
            stockMark = "R"
        end
        slots.stock.mark:SetText(stockMark)
    elseif modeId == "kingalbert" or modeId == "flowergarden" then
        stockLabel:ClearAllPoints()
        stockLabel:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", 32, -101)
        stockLabel:SetText("OPEN RESERVE  (" .. #game.reserve .. ")")
        stockLabel:Show()
    elseif isMatchRemovalMode(modeId) then
        stockLabel:ClearAllPoints()
        stockLabel:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", 32, -101)
        stockLabel:SetText("REMAINING DECK  (" .. #game.stock .. ")")
        stockLabel:Show()
    elseif modeId == "pokersquares" then
        stockLabel:ClearAllPoints()
        stockLabel:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", 32, -101)
        stockLabel:SetText("NEXT CARDS  (" .. #game.stock .. ")")
        stockLabel:Show()
    elseif modeId == "clock" then
        stockLabel:ClearAllPoints()
        stockLabel:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", 32, -101)
        stockLabel:SetText("CURRENT CARD")
        stockLabel:Show()
    elseif modeId == "crescent" then
        placeSlot(slots.stock, 32, PILE_Y)
        slots.stock.mark:SetText("SHUFFLE")
        stockLabel:ClearAllPoints()
        stockLabel:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", 32, -101)
        stockLabel:SetText("SHUFFLES  (" .. (game.redealsRemaining or 0) .. ")")
        stockLabel:Show()
    elseif modeId == "gaps" then
        placeSlot(slots.stock, 32, PILE_Y)
        slots.stock.mark:SetText((game.redealsRemaining or 0) > 0 and "REDEAL" or "DONE")
        stockLabel:ClearAllPoints()
        stockLabel:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", 32, -101)
        stockLabel:SetText("REDEALS  (" .. (game.redealsRemaining or 0) .. ")")
        stockLabel:Show()
    else
        stockLabel:Hide()
    end

    if hasWaste then
        placeSlot(slots.waste, 132, PILE_Y)
        wasteLabel:ClearAllPoints()
        wasteLabel:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", 132, -101)
        wasteLabel:SetText(modeId == "clock" and "PLAY THIS CARD" or "WASTE  (" .. #game.waste .. ")")
        wasteLabel:Show()
    else
        wasteLabel:Hide()
    end

    if modeId == "canfield" then
        placeSlot(slots.reserve, 260, PILE_Y)
        slots.reserve.mark:SetText("RES " .. #game.reserve)
    end

    for cellIndex = 1, game.cellCount do
        local x, y = cellStartX + (cellIndex - 1) * cellGap, PILE_Y
        if modeId == "sultan" then
            x, y = getSultanReservePosition(cellIndex)
        end
        placeSlot(slots.cells[cellIndex], x, y)
        if modeId == "sultan" then
            slots.cells[cellIndex].mark:SetText("DIVAN")
        else
            slots.cells[cellIndex].mark:SetText("CELL")
        end
    end

    foundationLabel:ClearAllPoints()
    foundationLabel:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", math.max(32, foundationStart), -101)
    local hasRunGoal = modeId:find("spider") or modeId == "scorpion"
        or modeId == "wasp" or modeId == "simplesimon"
    foundationLabel:SetText(modeId == "blackhole" and "BLACK HOLE"
        or modeId == "aceskings" and "FOUNDATIONS (UP / DOWN)"
        or hasRunGoal and "COMPLETED RUNS" or "FOUNDATIONS")
    if modeId == "acesup" or (#game.foundations == 0 and not hasRunGoal) then
        foundationLabel:Hide()
        completedLabel:Hide()
    elseif hasRunGoal then
        foundationLabel:Hide()
        completedLabel:ClearAllPoints()
        completedLabel:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", 132, -101)
        completedLabel:SetText("COMPLETED RUNS  " .. game.completedRuns .. "/" .. game.completedRunTarget)
        completedLabel:Show()
    else
        foundationLabel:Show()
        completedLabel:Hide()
        for foundationIndex, pile in ipairs(game.foundations) do
            local x, y
            if modeId == "grandfathersclock" then
                x, y = getGrandfathersClockFoundationPosition(foundationIndex)
            elseif modeId == "sultan" then
                x, y = getSultanFoundationPosition(foundationIndex)
            else
                x, y = foundationStart + (foundationIndex - 1) * foundationGap, PILE_Y
            end
            placeSlot(slots.foundations[foundationIndex], x, y)
            local suitIndex = game.foundationSuits[foundationIndex]
            local base = game.foundationBase or 1
            local foundationMark = #pile == 0 and ranks[base] or ""
            if modeId == "aceskings" then
                foundationMark = #pile == 0 and (foundationIndex <= 4 and "A" or "K") or ""
            elseif modeId == "royalcotillion" then
                foundationMark = #pile == 0 and (foundationIndex <= 4 and "A" or "2") or ""
            elseif modeId == "sultan" then
                foundationMark = #pile == 0 and ranks[game.foundationBaseRanks[foundationIndex]] or ""
            end
            slots.foundations[foundationIndex].mark:SetText(foundationMark)
            if slots.foundations[foundationIndex].placeholderIcon then
                if modeId == "aceskings" or modeId == "sultan" then
                    slots.foundations[foundationIndex].placeholderIcon:SetTexture(nil)
                else
                    slots.foundations[foundationIndex].placeholderIcon:SetTexture("Interface\\Icons\\" .. suits[suitIndex].icon)
                end
            end
        end
        if modeId == "grandfathersclock" then foundationLabel:Hide() end
        if modeId == "sultan" then
            foundationLabel:SetText("SULTAN  |  BUILD THE EIGHT OUTER FOUNDATIONS")
            foundationLabel:ClearAllPoints()
            foundationLabel:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", 404, -153)
        end
    end

    local tableauCount = #game.tableau
    if isMatchRemovalMode(modeId) then
        TABLEAU_X = getMatchGridPosition(modeId, 1)
        TABLEAU_GAP = 0
    else
        local tableauGap = tableauCount > 1
            and math.min(114, (FRAME_WIDTH - 48 - CARD_WIDTH) / (tableauCount - 1))
            or 114
        local tableauSpan = CARD_WIDTH + math.max(0, tableauCount - 1) * tableauGap
        TABLEAU_X = (FRAME_WIDTH - tableauSpan) / 2
        TABLEAU_GAP = tableauGap
    end
    tableauLabel:ClearAllPoints()
    local tableauLabelY = modeId == "montecarlo" and 174 or (TABLEAU_Y - 16)
    if isTriPeaksMode(modeId) then
        TABLEAU_X = getTriPeaksPosition(1)
        TABLEAU_GAP = 0
        tableauLabelY = TABLEAU_Y - 16
    elseif isPyramidMode(modeId) then
        TABLEAU_X = getPyramidPosition(1)
        TABLEAU_GAP = 0
        tableauLabelY = TABLEAU_Y - 16
    elseif modeId == "pokersquares" then
        TABLEAU_X = getPokerSquaresPosition(1)
        TABLEAU_GAP = 0
        tableauLabelY = 184
    elseif modeId == "aceskings" then
        TABLEAU_X = getAcesKingsPosition(5)
        TABLEAU_GAP = 0
        tableauLabelY = TABLEAU_Y - 16
        tableauLabel:SetText("RESERVES  |  TABLEAU")
    elseif modeId == "clock" then
        TABLEAU_X = getClockPosition(1)
        TABLEAU_GAP = 0
        tableauLabel:Hide()
    elseif modeId == "grandfathersclock" then
        tableauLabelY = TABLEAU_Y - 16
    elseif modeId == "crescent" then
        tableauLabel:SetText("CRESCENT TABLEAU")
        tableauLabelY = 269
    elseif modeId == "gaps" then
        tableauLabel:SetText("GAPS  |  MOVE CARDS INTO OPEN SPACES")
        tableauLabelY = 209
    elseif modeId == "royalcotillion" then
        tableauLabel:SetText("TABLEAU  |  RESERVE PILES ABOVE")
        tableauLabelY = 425
    elseif modeId == "sultan" then
        tableauLabel:SetText("DIVAN  |  OPEN RESERVES")
        tableauLabelY = 565
        tableauLabel:ClearAllPoints()
        tableauLabel:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", 176, -tableauLabelY)
    end
    tableauLabel:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", TABLEAU_X, -tableauLabelY)
    if modeId == "sultan" then
        tableauLabel:ClearAllPoints()
        tableauLabel:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", 176, -tableauLabelY)
    end
    for columnIndex = 1, tableauCount do
        local x, y, slotScale
        if isTriPeaksMode(modeId) then
            x, y = getTriPeaksPosition(columnIndex)
        elseif isPyramidMode(modeId) then
            x, y = getPyramidPosition(columnIndex)
        elseif modeId == "pokersquares" then
            x, y = getPokerSquaresPosition(columnIndex)
        elseif modeId == "aceskings" then
            x, y = getAcesKingsPosition(columnIndex)
        elseif modeId == "clock" then
            x, y = getClockPosition(columnIndex)
        elseif modeId == "crescent" then
            x, y = getCrescentPosition(columnIndex)
        elseif modeId == "gaps" then
            x, y, slotScale = getGapsPosition(columnIndex)
        elseif modeId == "royalcotillion" then
            x, y, slotScale = getRoyalCotillionPosition(columnIndex)
        elseif isMatchRemovalMode(modeId) then
            x, y = getMatchGridPosition(modeId, columnIndex)
        else
            x, y = TABLEAU_X + (columnIndex - 1) * TABLEAU_GAP, TABLEAU_Y
        end
        placeSlot(slots.tableau[columnIndex], x, y, slotScale)
        if modeId == "gaps" then
            slots.tableau[columnIndex].mark:SetText(#game.tableau[columnIndex] == 0 and "GAP" or "")
            if slots.tableau[columnIndex].placeholderIcon then
                slots.tableau[columnIndex].placeholderIcon:SetTexture(nil)
            end
        elseif modeId == "royalcotillion" then
            slots.tableau[columnIndex].mark:SetText(columnIndex <= 16 and "OPEN" or "RES")
        end
    end

    setBorderColor(slots.stock.border, 0.48, 0.43, 0.30, 0.9)
    setBorderColor(slots.waste.border, 0.48, 0.43, 0.30, 0.9)
    for index = 1, #slots.foundations do setBorderColor(slots.foundations[index].border, 0.48, 0.43, 0.30, 0.9) end
    for index = 1, #slots.tableau do setBorderColor(slots.tableau[index].border, 0.48, 0.43, 0.30, 0.9) end
    for index = 1, #slots.cells do setBorderColor(slots.cells[index].border, 0.48, 0.43, 0.30, 0.9) end
    setBorderColor(slots.reserve.border, 0.48, 0.43, 0.30, 0.9)

    local stats = "Moves: " .. game.moves .. "  Time: " .. formatTime(getElapsed())
    if database then
        stats = stats .. "  Wins: " .. database.gamesWon
        if database.bestTime then
            stats = stats .. "  Best: " .. formatTime(database.bestTime)
        end
    end
    statsText:SetText(stats)
    statusText:SetText(game.message or "")
    undoButton:SetEnabled(#game.undoHistory > 0)

    if hasStock and #game.stock > 0 then
        drawCard({ kind = "stock", card = game.stock[#game.stock] }, STOCK_X, PILE_Y)
    end

    if hasWaste then
        local wasteStart = math.max(1, #game.waste - 2)
        for cardIndex = wasteStart, #game.waste do
            drawCard({
                kind = "waste",
                index = 1,
                cardIndex = cardIndex,
                card = game.waste[cardIndex],
            }, 132 + ((cardIndex - wasteStart) * 18), PILE_Y)
        end
    end

    for foundationIndex, pile in ipairs(game.foundations) do
        if #pile > 0 and not modeId:find("spider") then
            local x, y
            if modeId == "grandfathersclock" then
                x, y = getGrandfathersClockFoundationPosition(foundationIndex)
            elseif modeId == "sultan" then
                x, y = getSultanFoundationPosition(foundationIndex)
            else
                x, y = foundationStart + ((foundationIndex - 1) * foundationGap), PILE_Y
            end
            drawCard({
                kind = "foundation",
                index = foundationIndex,
                cardIndex = #pile,
                card = pile[#pile],
            }, x, y)
        end
    end

    for cellIndex = 1, game.cellCount do
        local cellX, cellY = cellStartX + (cellIndex - 1) * cellGap, PILE_Y
        if modeId == "sultan" then cellX, cellY = getSultanReservePosition(cellIndex) end
        if game.cells[cellIndex] then
            drawCard({ kind = "cell", index = cellIndex, cardIndex = 1, card = game.cells[cellIndex] },
                cellX, cellY)
        end
    end

    if modeId == "canfield" and #game.reserve > 0 then
        drawCard({ kind = "reserve", index = 1, cardIndex = #game.reserve, card = game.reserve[#game.reserve] }, 260, PILE_Y)
    elseif modeId == "kingalbert" or modeId == "flowergarden" then
        for reserveIndex, card in ipairs(game.reserve) do
            drawCard({ kind = "reserve", index = 1, cardIndex = reserveIndex, card = card },
                32 + ((reserveIndex - 1) * 40), PILE_Y)
        end
    end

    local availableHeight = FRAME_HEIGHT - TABLEAU_Y - CARD_HEIGHT - TABLEAU_BOTTOM_MARGIN
    local firstColumn, lastColumn, stepColumn = 1, #game.tableau, 1
    for columnIndex = firstColumn, lastColumn, stepColumn do
        local column = game.tableau[columnIndex]
        local totalOffset = 0
        for cardIndex = 1, #column - 1 do
            totalOffset = totalOffset + (column[cardIndex].faceUp and FACEUP_STEP or FACEDOWN_STEP)
        end
        local scale = totalOffset > availableHeight and (availableHeight / totalOffset) or 1
        local x, y, cardScale
        if isTriPeaksMode(modeId) then
            x, y = getTriPeaksPosition(columnIndex)
        elseif isPyramidMode(modeId) then
            x, y = getPyramidPosition(columnIndex)
        elseif modeId == "pokersquares" then
            x, y = getPokerSquaresPosition(columnIndex)
        elseif modeId == "aceskings" then
            x, y = getAcesKingsPosition(columnIndex)
        elseif modeId == "clock" then
            x, y = getClockPosition(columnIndex)
        elseif modeId == "crescent" then
            x, y = getCrescentPosition(columnIndex)
        elseif modeId == "gaps" then
            x, y, cardScale = getGapsPosition(columnIndex)
        elseif modeId == "royalcotillion" then
            x, y, cardScale = getRoyalCotillionPosition(columnIndex)
        elseif isMatchRemovalMode(modeId) then
            x, y = getMatchGridPosition(modeId, columnIndex)
        else
            x, y = TABLEAU_X + ((columnIndex - 1) * TABLEAU_GAP), TABLEAU_Y
        end

        for cardIndex, card in ipairs(column) do
            drawCard({
                kind = "tableau",
                index = columnIndex,
                cardIndex = cardIndex,
                card = card,
            }, x, y, cardScale)

            if cardIndex < #column then
                y = y + ((card.faceUp and FACEUP_STEP or FACEDOWN_STEP) * scale)
            end
        end
    end

    if modeId == "missmilligan" then
        if #game.reserve == 0 then
            placeSlot(slots.reserve, 132, PILE_Y)
            slots.reserve.mark:SetText(#game.stock == 0 and "RESERVE" or "LOCKED")
        else
            for cardIndex, card in ipairs(game.reserve) do
                drawCard({ kind = "reserve", index = 1, cardIndex = cardIndex, card = card },
                    132, PILE_Y + (cardIndex - 1) * FACEUP_STEP)
            end
        end
    end

    if game.hint then
        local highlightedSlot
        if game.hint.kind == "draw" then
            highlightedSlot = slots.stock
        elseif game.hint.kind == "flip" then
            highlightedSlot = slots.tableau[game.hint.destinationIndex]
        elseif game.hint.kind == "place" then
            highlightedSlot = slots.tableau[game.hint.destinationIndex]
        elseif game.hint.kind == "clock" then
            highlightedSlot = slots.waste
        elseif game.hint.kind == "move" then
            if game.hint.destinationKind == "foundation" then
                highlightedSlot = slots.foundations[game.hint.destinationIndex]
            elseif game.hint.destinationKind == "cell" then
                highlightedSlot = slots.cells[game.hint.destinationIndex]
            elseif game.hint.destinationKind == "waste" then
                highlightedSlot = slots.waste
            elseif game.hint.destinationKind == "reserve" then
                highlightedSlot = slots.reserve
            else
                highlightedSlot = slots.tableau[game.hint.destinationIndex]
            end
        elseif game.hint.kind == "discard" then
            highlightedSlot = slots.tableau[game.hint.destinationIndex]
        end
        if highlightedSlot then
            setBorderColor(highlightedSlot.border, 0.28, 0.92, 0.55, 1)
        end
        if game.hint.kind == "move" then
            drawHintArrow(game.hint.source, game.hint.destinationKind, game.hint.destinationIndex)
        end
    end
end

undoLastMove = function()
    if #game.undoHistory == 0 then
        return
    end

    local completedElapsed = game.finished and game.elapsed or nil
    local snapshot = table.remove(game.undoHistory)
    for _, field in ipairs(undoStateFields) do
        game[field] = snapshot[field]
    end
    if game.active and completedElapsed ~= nil then
        game.elapsed = completedElapsed
        game.startedAt = GetTime() - completedElapsed
    end
    if database then
        database.gamesWon = snapshot.databaseGamesWon or database.gamesWon
        database.bestTime = snapshot.databaseBestTime
    end

    game.selected = nil
    game.matchSelection = {}
    game.hint = nil
    game.dragging = nil
    game.hintStateHistory = {}
    game.message = "Undid the last move."
    refreshUI()
end

startNewDeal = function(modeId)
    rules.NewDeal(game, modeId or game.mode)
    game.undoHistory = {}
    game.hintStateHistory = {}
    local info = rules.GetInfo(game.mode)
    game.message = (info and info.title or "Solitaire") .. " deal started."
    if database then
        database.gamesPlayed = database.gamesPlayed + 1
    end
    if gameMenu then gameMenu:Hide() end
    if helpPanel then helpPanel:Hide() end
    refreshUI()
end

createWindow()

refreshGameMenu = function()
    if not menuPageLabel then
        return
    end
    local list = rules.GetList()
    local pageCount = math.max(1, math.ceil(#list / GAME_MENU_PAGE_SIZE))
    menuPage = math.max(1, math.min(menuPage, pageCount))
    local firstIndex = (menuPage - 1) * GAME_MENU_PAGE_SIZE

    menuPageLabel:SetText(menuPage .. " / " .. pageCount)
    menuPreviousButton:SetEnabled(menuPage > 1)
    menuNextButton:SetEnabled(menuPage < pageCount)
    for slotIndex = 1, GAME_MENU_PAGE_SIZE do
        local tile = menuTiles[slotIndex]
        local info = list[firstIndex + slotIndex]
        if info then
            tile.gameInfo = info
            tile.gameTitle:SetText(info.title)
            local deckCount = info.decks or 1
            local deckLabel = deckCount == 1 and "1 DECK" or (deckCount .. " DECKS")
            tile.gameSummary:SetText(deckLabel .. "  |  " .. info.summary)
            tile.playButton:SetText(info.playable and "Play" or "Soon")
            tile.playButton:SetEnabled(info.playable == true)
            tile:Show()
        else
            tile.gameInfo = nil
            tile:Hide()
        end
    end
end

showGameMenu = function()
    if helpPanel then helpPanel:Hide() end
    if hintArrowFrame then hintArrowFrame:Hide() end
    if gameMenu then
        if refreshGameMenu then refreshGameMenu() end
        if resumeButton then
            if game.initialized then resumeButton:Show() else resumeButton:Hide() end
        end
        gameMenu:Show()
    end
end

showHowTo = function(modeId)
    local info = rules.GetInfo(modeId or game.mode)
    if not info or not helpPanel then
        return
    end
    helpTitle:SetText(info.title .. " — How to Play")
    helpText:SetText(info.howTo)
    helpPanel:Show()
end

local function updateMinimapButtonPosition()
    if not minimapButton or not Minimap then
        return
    end

    local angle = database and tonumber(database.minimapAngle) or math.rad(225)
    local radius = Minimap:GetWidth() / 2 + 7
    minimapButton:ClearAllPoints()
    minimapButton:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * radius, math.sin(angle) * radius)
end

local function createMinimapButton()
    if minimapButton or not Minimap then
        return
    end

    minimapButton = CreateFrame("Button", "AzerothSolitaireMinimapButton", Minimap)
    minimapButton:SetSize(31, 31)
    minimapButton:SetFrameStrata("MEDIUM")
    minimapButton:SetFrameLevel(Minimap:GetFrameLevel() + 8)
    minimapButton:RegisterForClicks("LeftButtonUp")
    minimapButton:RegisterForDrag("LeftButton")
    minimapButton:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    local icon = minimapButton:CreateTexture(nil, "BACKGROUND")
    icon:SetSize(20, 20)
    icon:SetPoint("CENTER", minimapButton, "CENTER", 0, 1)
    icon:SetTexture("Interface\\Icons\\INV_Misc_Rune_01")
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    minimapButton.icon = icon

    local border = minimapButton:CreateTexture(nil, "OVERLAY")
    border:SetSize(52, 52)
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    border:SetPoint("TOPLEFT", minimapButton, "TOPLEFT", 0, 0)

    minimapButton:SetScript("OnMouseDown", function(self)
        self.suppressClick = false
    end)
    minimapButton:SetScript("OnClick", function(self)
        if self.suppressClick then
            self.suppressClick = false
            return
        end
        if toggleWindow then
            toggleWindow()
        end
    end)
    minimapButton:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetText("Azeroth Solitaire")
        GameTooltip:AddLine("Click to open or close the game.", 1, 1, 1)
        GameTooltip:AddLine("Drag to move this button.", 0.8, 0.8, 0.8)
        GameTooltip:Show()
    end)
    minimapButton:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    minimapButton:SetScript("OnDragStart", function(self)
        self:SetScript("OnUpdate", function()
            local centerX, centerY = Minimap:GetCenter()
            local cursorX, cursorY = GetCursorPosition()
            local scale = Minimap:GetEffectiveScale()
            cursorX, cursorY = cursorX / scale, cursorY / scale
            local angle = math.atan2(cursorY - centerY, cursorX - centerX)
            if database then
                database.minimapAngle = angle
            end
            updateMinimapButtonPosition()
        end)
    end)
    minimapButton:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
        self.suppressClick = true
    end)

    updateMinimapButtonPosition()
end
local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:SetScript("OnEvent", function(_, event, loadedAddon)
    if event ~= "ADDON_LOADED" or loadedAddon ~= addonName then
        return
    end

    if type(_G.AzerothSolitaireDB) ~= "table" then
        _G.AzerothSolitaireDB = {}
    end
    database = _G.AzerothSolitaireDB
    database.gamesPlayed = tonumber(database.gamesPlayed) or 0
    database.gamesWon = tonumber(database.gamesWon) or 0
    database.bestTime = tonumber(database.bestTime)
    database.minimapAngle = tonumber(database.minimapAngle) or math.rad(225)

    if database.windowWidth and database.windowHeight then
        frame:SetSize(
            math.max(900, math.min(1400, database.windowWidth)),
            math.max(640, math.min(1000, database.windowHeight))
        )
    end
    updateContentScale()
    createMinimapButton()
    game.message = "Choose a game from the start screen."
    refreshUI()
    showGameMenu()
    eventFrame:UnregisterEvent("ADDON_LOADED")
end)

toggleWindow = function()
    if frame:IsShown() then
        frame:Hide()
    else
        frame:Show()
        if not game.initialized then showGameMenu() end
        refreshUI()
    end
end
SLASH_AZEROTHSOLITAIRE1 = "/solitaire"
SLASH_AZEROTHSOLITAIRE2 = "/azerothsolitaire"
SlashCmdList.AZEROTHSOLITAIRE = toggleWindow
