local games = {}

local gameList = {
    {
        id = "klondike", title = "Klondike", decks = 1, summary = "Classic draw-one solitaire",
        howTo = "Goal: build four foundations from Ace to King, one suit per pile.\n\nTableau: build downward in alternating colors. Only Kings can start empty columns. You may move any correctly ordered face-up sequence.\n\nStock: draw one card to the waste. When the stock is empty, recycle the waste and draw again.",
    },
    {
        id = "freecell", title = "FreeCell", decks = 1, summary = "Plan with four open cells",
        howTo = "Goal: move all cards to the four foundations, building each suit from Ace to King.\n\nAll cards start face-up in eight columns. Build the tableau downward in alternating colors. Any card may start an empty column.\n\nThe four free cells each hold one card. Move cards between columns in ordered sequences. The number of cards in a sequence is limited by the empty free cells and columns.",
    },
    {
        id = "spider1", title = "Spider (1 Suit)", decks = 2, summary = "Build eight same-suit runs",
        howTo = "Goal: remove eight complete King-to-Ace runs.\n\nBuild columns downward by rank. You may move a face-up sequence only when its cards are all in the same suit.\n\nA complete same-suit King-to-Ace run is removed automatically. Click the stock to deal one new face-up card to every column; every column must have a card first.",
    },
    {
        id = "spider2", title = "Spider (2 Suits)", decks = 2, summary = "Spider with two suit types",
        howTo = "Goal: remove eight complete King-to-Ace runs.\n\nBuild columns downward by rank. A moved sequence must be in one suit; mixed-suit cards can be placed on a descending column but cannot move together as a run.\n\nA complete same-suit King-to-Ace run is removed automatically. Click the stock to deal one new face-up card to every column; every column must have a card first.",
    },
    {
        id = "spider4", title = "Spider (4 Suits)", decks = 2, summary = "The full Spider challenge",
        howTo = "Goal: remove eight complete King-to-Ace runs.\n\nBuild columns downward by rank. A moved sequence must be in one suit; mixed-suit cards can be placed on a descending column but cannot move together as a run.\n\nA complete same-suit King-to-Ace run is removed automatically. Click the stock to deal one new face-up card to every column; every column must have a card first.",
    },
    {
        id = "yukon", title = "Yukon", decks = 1, summary = "Move any face-up group",
        howTo = "Goal: build four foundations from Ace to King by suit.\n\nBuild tableau columns downward in alternating colors; only Kings can start empty columns.\n\nUnlike Klondike, any face-up card may move with every card above it, even if those cards are not in sequence. There is no stock: all cards are dealt to the tableau.",
    },
    {
        id = "australian", title = "Australian Patience", decks = 1, summary = "Yukon-style play with a stock",
        howTo = "Goal: build four foundations from Ace to King by suit.\n\nBuild down in the same suit. Any exposed card can move with all cards covering it; the moved group itself need not be in sequence. Only Kings can start empty columns.\n\nClick the stock to turn one card onto the waste. The stock cannot be recycled.",
    },
    {
        id = "castle", title = "Beleaguered Castle", decks = 1, summary = "Eight suit-building columns",
        howTo = "Goal: build four foundations from Ace to King by suit. The Aces begin on the foundations.\n\nBuild the eight tableau columns downward by suit. Only the exposed card can move, and any card can fill an empty column.\n\nThere is no stock or waste; plan with the cards dealt face-up.",
    },
    {
        id = "forty", title = "Forty Thieves", decks = 2, summary = "Two decks, strict suit building",
        howTo = "Goal: build eight foundations from Ace to King, two per suit.\n\nBuild tableau columns downward by suit. Move only one exposed card at a time; any card can fill an empty column.\n\nClick the stock to turn one card onto the waste. The stock cannot be recycled.",
    },
    {
        id = "canfield", title = "Canfield", decks = 1, summary = "Build around a changing base rank",
        howTo = "Goal: build four foundations by suit, starting at the shared base rank and wrapping from King to Ace.\n\nBuild tableau columns downward in alternating colors, wrapping from Ace to King. The reserve's top card can move to the tableau or foundations. Empty columns are filled from the reserve first.\n\nDraw three stock cards at a time; play the exposed waste card and recycle the waste when the stock is empty.",
    },
}

local additionalGameList = {
    { id = "pyramid", title = "Pyramid", decks = 1, summary = "Clear pairs that total 13", howTo = "Deal 28 face-up cards in seven overlapping rows. Remove exposed pairs that total 13; Kings are removed alone. You may pair two exposed tableau cards or pair an exposed card with the top waste card. Draw one stock card when no removal is available. Clear the pyramid to win." },
    { id = "tripeaks", title = "TriPeaks", decks = 1, summary = "Clear three overlapping peaks", howTo = "Deal 28 cards into three overlapping peaks; only the bottom row starts exposed. Play an exposed card one rank above or below the waste card, regardless of suit. Aces and Kings wrap. When no exposed card fits, draw one stock card. Clear all three peaks to win." },
    { id = "golf", title = "Golf", decks = 1, summary = "Build a run from the waste", howTo = "Move any exposed tableau card one rank above or below the waste card. Aces and Kings wrap. Turn over stock cards when no move is available. Clear the tableau to win." },
    { id = "scorpion", title = "Scorpion", decks = 1, summary = "Build four same-suit runs", howTo = "Build tableau sequences down by suit. Any face-up card may move with all cards above it, even if that group is mixed. Only Kings start empty columns. Arrange four complete King-to-Ace suit runs in the tableau. Deal the three reserve cards to the first three columns when useful." },
    { id = "russian", title = "Russian Solitaire", decks = 1, summary = "Yukon with same-suit builds", howTo = "Move any face-up card together with all cards above it. Tableau sequences build down by suit, and only Kings can start empty columns. Build foundations up by suit from Ace to King." },
    { id = "bakersdozen", title = "Baker's Dozen", decks = 1, summary = "Thirteen open columns", howTo = "Move only the exposed card of each column. Tableau builds down by rank without regard to suit; empty columns cannot be refilled. Build four foundations up by suit from Ace to King." },
    { id = "bakersgame", title = "Baker's Game", decks = 1, summary = "FreeCell with suit sequences", howTo = "All cards begin face-up in eight columns. Build tableau sequences down by suit. Four free cells hold one card each; any card may start an empty column. Use empty cells and columns to move sequences. Build foundations up by suit from Ace to King." },
    { id = "eightoff", title = "Eight Off", decks = 1, summary = "Eight cells, suit-only building", howTo = "All cards begin face-up in eight columns. Build down by suit; only Kings start empty columns. Eight cells hold one card each, with four occupied at the start. Build foundations up by suit from Ace to King." },
    { id = "seahaven", title = "Seahaven Towers", decks = 1, summary = "Ten columns and four cells", howTo = "Build tableau sequences down by suit. Four free cells each hold one card, and only Kings can start empty columns. Move all cards to the four foundations, building up by suit from Ace to King." },
    { id = "acesup", title = "Aces Up", decks = 1, summary = "Discard lower cards of matching suits", howTo = "Deal one card to each of four piles. When two exposed cards share a suit, discard the lower one; Aces are high. Deal again when no more cards can be removed. Keep only the four Aces to win." },
    { id = "clock", title = "Clock Solitaire", decks = 1, summary = "Reveal cards around the clock", howTo = "Deal four face-down cards to each of thirteen piles: twelve arranged as clock hours and one in the center. Reveal the center card, then click each current card to place it under the pile matching its rank and reveal that pile's next card. Aces go to one o'clock, Queens to twelve, and Kings to the center. Win only if the fourth King is the final card revealed." },
    { id = "montecarlo", title = "Monte Carlo", decks = 1, summary = "Remove adjacent matching pairs", howTo = "Deal a five-by-five grid face-up. Remove pairs of equal rank that touch horizontally, vertically, or diagonally. When no matching pair remains, click DEAL to close gaps and fill open spaces from the stock. Clear all cards to win." },
    { id = "accordion", title = "Accordion", decks = 1, summary = "Collapse a row into one pile", howTo = "Deal cards into a row. Move a pile onto the pile immediately to its left or three places left when their top cards match in rank or suit. Close gaps after each move. Reduce the row to one pile to win." },
    { id = "gaps", title = "Gaps (Montana)", decks = 1, summary = "Arrange four suited sequences", howTo = "Deal all cards face up in four rows of thirteen, then remove the four Aces. Fill a gap with the same-suit card one rank higher than the card immediately to its left; a gap at the start of a row accepts any Two. Gaps after Kings cannot be filled. When stuck, redeal up to twice: keep each row's correct sequence beginning with a Two, then shuffle the remaining cards into the open spaces." },
    { id = "calculation", title = "Calculation", decks = 1, summary = "Build four different sequences", howTo = "Four foundations begin with Ace, 2, 3, and 4. Draw one card at a time and place it on any of four tableau piles. Only a pile's top card can move to a foundation: the foundations advance by 1, 2, 3, and 4 ranks respectively, wrapping after King. Move the whole deck to the foundations to win." },
    { id = "flowergarden", title = "Flower Garden", decks = 1, summary = "Play from six columns and a reserve", howTo = "Build tableau columns down by rank regardless of suit. Only each column's top card may move, and any card may fill an empty column. All sixteen garden reserve cards are playable at any time. Build foundations up by suit from Ace to King." },
    { id = "labellelucie", title = "La Belle Lucie", decks = 1, summary = "Build from eighteen small fans", howTo = "Deal the deck face up into seventeen three-card fans and one single-card fan. Move only each fan's top card, building down by suit; empty fans stay empty. When no legal move remains, shuffle and redeal the cards still outside foundations. You get two redeals. Build foundations up by suit from Ace to King." },
    { id = "spiderette", title = "Spiderette", decks = 1, summary = "Single-deck Spider", howTo = "Build columns downward by rank. Move same-suit descending sequences as a group. Deal one row from the stock to all seven columns when every column is occupied. Complete four King-to-Ace same-suit runs to win." },
    { id = "doubleklondike", title = "Double Klondike", decks = 2, summary = "Klondike with two decks", howTo = "Build eight foundations up by suit from Ace to King. Tableau sequences descend in alternating colors; only Kings start empty columns. Draw one card at a time. The waste can be recycled once." },
    { id = "pokersquares", title = "Poker Squares", decks = 1, summary = "Score five rows and five columns", howTo = "Place the current card into any empty square of a five-by-five grid. Each row and column becomes a five-card poker hand. Fill all 25 squares; the addon scores each hand from high card through straight flush for a total out of 90." },
    { id = "wasp", title = "Wasp", decks = 1, summary = "Scorpion with open empty columns", howTo = "Build tableau sequences down by suit. Any face-up card may move with all cards above it, even if that group is mixed. Any card or group may fill an empty column. Arrange four complete King-to-Ace suit runs in the tableau. Deal the three reserve cards to the first three columns when useful." },
    { id = "simplesimon", title = "Simple Simon", decks = 1, summary = "Build suit sequences without a stock", howTo = "All cards start face-up in ten columns. Tableau builds descend regardless of suit, and you may move a same-suit descending sequence as a group. Assemble four full King-to-Ace suit runs in the tableau to win. There is no stock." },
    { id = "penguin", title = "Penguin", decks = 1, summary = "FreeCell with a shared base rank", howTo = "The first card in the first column is the beak; its rank starts all four foundations and sets the rank allowed in an empty column. The other three cards of that rank begin on the foundations. Build columns down by suit, with wraparound, and use seven free cells. Move all cards to the foundations to win." },
    { id = "alaska", title = "Alaska", decks = 1, summary = "Yukon with same-suit sequences", howTo = "Move any face-up card with all cards above it. Tableau sequences build up or down by suit, and only Kings can start empty columns. Build foundations up by suit from Ace to King." },
    { id = "blackhole", title = "Black Hole", decks = 1, summary = "Build a sequence around a base card", howTo = "A single base card starts the foundation. Move exposed tableau cards one rank above or below the foundation's top card; Aces and Kings wrap. Clear all tableau cards to win." },
    { id = "cruel", title = "Cruel", decks = 1, summary = "Build suit foundations from twelve piles", howTo = "Move exposed cards from twelve tableau piles to foundations, building up by suit from Ace to King. Tableau builds down by suit. Redeal the tableau by gathering and redistributing its top cards when no useful move remains." },
    { id = "elevens", title = "Elevens", decks = 1, summary = "Remove pairs that total eleven", howTo = "Remove exposed pairs whose ranks total 11. Jacks, Queens, and Kings are removed as a set of three. Replace cleared spaces from the stock. Clear the layout to win." },
    { id = "fourteenout", title = "Fourteen Out", decks = 1, summary = "Remove pairs that total fourteen", howTo = "Remove exposed pairs whose ranks total 14; Jacks, Queens, and Kings count as 11, 12, and 13. Replace cleared spaces from the stock. Clear all cards to win." },
    { id = "kingalbert", title = "King Albert", decks = 1, summary = "Nine open columns and a reserve", howTo = "All cards are face up in nine columns and a seven-card open reserve. Move one card at a time, building down in alternating colors. Any available card can fill an empty column. Build four foundations up by suit from Ace to King." },
    { id = "osmosis", title = "Osmosis", decks = 1, summary = "Ranks flow through four foundations", howTo = "Four reserve piles hold four cards each; only each pile's top card is available. The first card from the stock starts the first foundation, and its rank sets the starting rank for the other three. Foundations build by suit regardless of order: the first accepts any card of its suit, while each lower foundation accepts a rank only after that rank appears in the foundation immediately above it. Draw three stock cards to the waste; when the stock runs out, recycle the waste without limit." },
    { id = "easthaven", title = "Easthaven", decks = 1, summary = "Klondike with row deals", howTo = "Build tableau sequences down in alternating colors; only Kings start empty columns. Click the stock to deal one face-up card to each tableau column (or to each remaining column when fewer cards remain). Move all cards to the foundations from Ace to King by suit." },
    { id = "josephine", title = "Josephine", decks = 2, summary = "Forty Thieves with movable runs", howTo = "Build tableau sequences down by suit. Any valid descending same-suit group may move together, and any card may fill an empty column. Draw one card from the stock at a time. Build eight foundations up by suit from Ace to King. The stock cannot be redealt." },
    { id = "thievesegypt", title = "Thieves of Egypt", decks = 2, summary = "Open pyramid and one stock redeal", howTo = "All 55 tableau cards are face up in ten uneven piles. Build down in alternating colors and move any valid descending run. Only Kings or runs headed by Kings can fill empty columns. Draw one card to the waste; the stock may be redealt once. Build eight foundations up by suit from Ace to King." },
    { id = "busyaces", title = "Busy Aces", decks = 2, summary = "Sort two decks into eight foundations", howTo = "Build eight foundations up by suit from Ace to King. Move one exposed card at a time, building tableau piles down by suit; any card can fill an empty pile. When there are no useful tableau or foundation moves, draw one stock card to the waste. The stock cannot be redealt." },
    { id = "aceskings", title = "Aces and Kings", decks = 2, summary = "Build foundations from both ends", howTo = "Four foundations build up from Ace and four build down from King, regardless of suit. Two reserve piles expose one card each; four tableau spaces are refilled from the stock whenever a card moves to a foundation. The waste top and exposed reserve cards may also move to a fitting foundation. All 104 cards must reach foundations to win." },
    { id = "missmilligan", title = "Miss Milligan", decks = 2, summary = "Build alternating-color sequences", howTo = "Use two decks, eight tableau piles, eight foundations, one stock, and one reserve. Build down in alternating colors and move any correctly ordered face-up group. Only Kings or King-led groups start empty columns. When no more moves are available, deal one card to every tableau pile from the stock. After the stock is empty, you can store a card or valid sequence from the tableau in the empty reserve, then move it back to the tableau or to a foundation. Build all foundations up by suit from Ace to King." },
    { id = "royalcotillion", title = "Royal Cotillion", decks = 2, summary = "Sort two decks into odd and even runs", howTo = "Use two decks, sixteen one-card tableau spaces, four reserve piles of three cards, and eight foundations. The left four foundations build by suit in odd steps from Ace; the right four build by suit in even steps from Two, wrapping after King. Move exposed tableau cards, reserve tops, and the waste top to a fitting foundation. Fill empty tableau spaces from the waste. Draw stock cards one at a time; there is no redeal." },
    { id = "crescent", title = "Crescent Solitaire", decks = 2, summary = "Build both ways and rotate the piles", howTo = "One Ace and one King of each suit start eight foundations. Build the Ace foundations up to King and the King foundations down to Ace, by suit. Sixteen face-up tableau piles build up or down by one rank in the same suit, wrapping between King and Ace; empty piles stay empty. You may move foundation top cards between matching suit foundations when they fit. Use up to three shuffles: each moves the bottom card of every tableau pile to its top." },
    { id = "grandfathersclock", title = "Grandfather's Clock", decks = 1, summary = "Build twelve foundations around a clock", howTo = "Twelve foundations form a clock face, each starting with a fixed card. Build upward by suit, wrapping from King to Ace, until the top card matches that pile's hour: Ace at one, 2 at two, through Queen at twelve. The first four foundations need five cards each; the other eight need four. The remaining 40 face-up cards are dealt into eight tableau piles of five. Tableau builds down by rank regardless of suit, one card at a time; any card may fill an empty pile." },
    { id = "sultan", title = "Sultan Solitaire", decks = 2, summary = "Surround the Sultan with eight Queens", howTo = "Use two decks. The center King of Hearts is the Sultan and can never be built upon. Seven surrounding foundations start with Kings; the eighth starts with the Ace of Hearts. Build each foundation in suit through Queen, wrapping King to Ace. Eight one-card divan reserves hold available cards. Play from the waste or divan to foundations; when a divan card moves, refill its space from the waste or stock. Draw one stock card at a time and redeal the waste up to twice. Win when all cards reach the foundations and eight Queens surround the Sultan." },
}

for _, info in ipairs(additionalGameList) do
    gameList[#gameList + 1] = info
end

local implementedGames = {
    klondike = true,
    doubleklondike = true,
    freecell = true,
    bakersdozen = true,
    bakersgame = true,
    eightoff = true,
    seahaven = true,
    josephine = true,
    acesup = true,
    penguin = true,
    thievesegypt = true,
    kingalbert = true,
    flowergarden = true,
    golf = true,
    blackhole = true,
    labellelucie = true,
    accordion = true,
    elevens = true,
    fourteenout = true,
    montecarlo = true,
    tripeaks = true,
    pokersquares = true,
    pyramid = true,
    calculation = true,
    busyaces = true,
    aceskings = true,
    osmosis = true,
    grandfathersclock = true,
    crescent = true,
    gaps = true,
    clock = true,
    spider1 = true,
    spider2 = true,
    spider4 = true,
    spiderette = true,
    scorpion = true,
    wasp = true,
    simplesimon = true,
    cruel = true,
    yukon = true,
    russian = true,
    alaska = true,
    australian = true,
    easthaven = true,
    castle = true,
    forty = true,
    canfield = true,
    missmilligan = true,
    royalcotillion = true,
    sultan = true,
}

local byId = {}
for _, info in ipairs(gameList) do
    info.playable = implementedGames[info.id] == true
    byId[info.id] = info
end

local function shuffle(deck)
    for i = #deck, 2, -1 do
        local j = math.random(i)
        deck[i], deck[j] = deck[j], deck[i]
    end
end

local function makeDeck(copiesBySuit)
    local deck = {}
    for suit = 1, 4 do
        for copy = 1, copiesBySuit[suit] or 0 do
            for rank = 1, 13 do
                deck[#deck + 1] = {
                    suit = suit,
                    rank = rank,
                    color = (suit == 2 or suit == 3) and "red" or "black",
                    faceUp = false,
                    copy = copy,
                }
            end
        end
    end
    shuffle(deck)
    return deck
end

local function blankFoundations(count, baseRank)
    local foundations, foundationSuits = {}, {}
    for i = 1, count do
        foundations[i] = {}
        foundationSuits[i] = ((i - 1) % 4) + 1
    end
    return foundations, foundationSuits, baseRank or 1
end

local function hasOpenReserve(mode)
    return mode == "kingalbert" or mode == "flowergarden"
end

function games.GetList()
    return gameList
end

function games.GetInfo(id)
    return byId[id]
end

function games.NewDeal(state, id)
    if not byId[id] then
        id = "klondike"
    end

    state.mode = id
    state.stock = {}
    state.waste = {}
    state.tableau = {}
    state.cells = {}
    state.cellCount = 0
    state.reserve = {}
    state.completedRuns = 0
    state.completedRunTarget = 8
    state.redealsRemaining = (id == "doubleklondike" or id == "thievesegypt") and 1
        or (id == "labellelucie" or id == "gaps") and 2
        or id == "sultan" and 2
        or (id == "crescent" and 3 or nil)
    state.foundationBaseRanks = nil
    state.selected = nil
    state.matchSelection = {}
    state.hint = nil
    state.recentTransfers = {}
    state.moves = 0
    state.finished = false

    local copies = { 1, 1, 1, 1 }
    local tableauCount = 7
    local foundationCount = 4
    if id == "spider1" then
        copies = { 8, 0, 0, 0 }
        tableauCount, foundationCount = 10, 0
    elseif id == "spider2" then
        copies = { 4, 4, 0, 0 }
        tableauCount, foundationCount = 10, 0
    elseif id == "spider4" then
        copies = { 2, 2, 2, 2 }
        tableauCount, foundationCount = 10, 0
    elseif id == "spiderette" then
        tableauCount, foundationCount = 7, 0
        state.completedRunTarget = 4
    elseif id == "simplesimon" then
        tableauCount, foundationCount = 10, 0
        state.completedRunTarget = 4
    elseif id == "scorpion" or id == "wasp" then
        tableauCount, foundationCount = 7, 0
        state.completedRunTarget = 4
    elseif id == "freecell" then
        tableauCount = 8
    elseif id == "bakersgame" then
        tableauCount = 8
        state.cellCount = 4
    elseif id == "eightoff" then
        tableauCount = 8
        state.cellCount = 8
    elseif id == "seahaven" then
        tableauCount = 10
        state.cellCount = 4
    elseif id == "acesup" then
        tableauCount, foundationCount = 4, 0
    elseif id == "penguin" then
        tableauCount, foundationCount = 7, 4
        state.cellCount = 7
    elseif id == "kingalbert" then
        tableauCount = 9
    elseif id == "flowergarden" then
        tableauCount = 6
    elseif id == "osmosis" then
        tableauCount = 4
    elseif id == "grandfathersclock" then
        tableauCount, foundationCount = 8, 12
    elseif id == "crescent" then
        copies = { 2, 2, 2, 2 }
        tableauCount, foundationCount = 16, 8
    elseif id == "gaps" then
        tableauCount, foundationCount = 52, 0
    elseif id == "missmilligan" then
        copies = { 2, 2, 2, 2 }
        tableauCount, foundationCount = 8, 8
    elseif id == "royalcotillion" then
        copies = { 2, 2, 2, 2 }
        tableauCount, foundationCount = 20, 8
    elseif id == "sultan" then
        copies = { 2, 2, 2, 2 }
        tableauCount, foundationCount = 0, 9
        state.cellCount = 8
    elseif id == "golf" then
        tableauCount, foundationCount = 7, 0
    elseif id == "blackhole" then
        tableauCount, foundationCount = 17, 1
    elseif id == "labellelucie" then
        tableauCount = 18
    elseif id == "accordion" then
        tableauCount, foundationCount = 52, 0
    elseif id == "elevens" then
        tableauCount, foundationCount = 9, 0
    elseif id == "fourteenout" then
        tableauCount, foundationCount = 12, 0
    elseif id == "montecarlo" then
        tableauCount, foundationCount = 25, 0
    elseif id == "tripeaks" then
        tableauCount, foundationCount = 28, 0
    elseif id == "pokersquares" then
        tableauCount, foundationCount = 25, 0
    elseif id == "pyramid" then
        tableauCount, foundationCount = 28, 0
    elseif id == "calculation" then
        tableauCount, foundationCount = 4, 4
    elseif id == "castle" then
        tableauCount = 8
    elseif id == "forty" or id == "busyaces" then
        copies = { 2, 2, 2, 2 }
        tableauCount, foundationCount = id == "busyaces" and 12 or 10, 8
    elseif id == "aceskings" then
        copies = { 2, 2, 2, 2 }
        tableauCount, foundationCount = 6, 8
    elseif id == "clock" then
        tableauCount, foundationCount = 13, 0
    elseif id == "josephine" then
        copies = { 2, 2, 2, 2 }
        tableauCount, foundationCount = 10, 8
    elseif id == "doubleklondike" then
        copies = { 2, 2, 2, 2 }
        tableauCount, foundationCount = 9, 8
    elseif id == "thievesegypt" then
        copies = { 2, 2, 2, 2 }
        tableauCount, foundationCount = 10, 8
    elseif id == "bakersdozen" then
        tableauCount = 13
    elseif id == "russian" then
        tableauCount = 7
    elseif id == "alaska" then
        tableauCount = 7
    elseif id == "easthaven" then
        tableauCount = 7
    elseif id == "cruel" then
        tableauCount = 12
    elseif id == "canfield" then
        state.reserve = {}
    end

    state.tableauCount = tableauCount
    state.deckSize = 0
    for suit = 1, 4 do
        state.deckSize = state.deckSize + (copies[suit] or 0) * 13
    end
    state.foundations, state.foundationSuits, state.foundationBase = blankFoundations(foundationCount, 1)
    if id == "missmilligan" or id == "royalcotillion" then
        for index = 1, foundationCount do
            state.foundationSuits[index] = ((index - 1) % 4) + 1
        end
    elseif id == "sultan" then
        state.foundationBaseRanks = {}
        for index = 1, 9 do state.foundationBaseRanks[index] = 13 end
        state.foundationSuits[5] = 3
    end

    local deck = makeDeck(copies)
    local function take(faceUp)
        local card = table.remove(deck)
        if card then
            card.faceUp = faceUp or false
        end
        return card
    end
    local function dealColumn(count, faceUpCount)
        local column = {}
        for i = 1, count do
            column[#column + 1] = take(i > count - faceUpCount)
        end
        return column
    end
    local function dealRoundRobin(cardCount, columnCount)
        for i = 1, columnCount do
            state.tableau[i] = {}
        end
        for i = 1, cardCount do
            local column = state.tableau[((i - 1) % columnCount) + 1]
            column[#column + 1] = take(true)
        end
    end

    if id == "acesup" then
        for i = 1, 4 do
            state.tableau[i] = dealColumn(1, 1)
        end
    elseif id == "klondike" then
        for i = 1, 7 do
            state.tableau[i] = dealColumn(i, 1)
        end
    elseif id == "freecell" or id == "bakersgame" then
        state.cells = {}
        state.cellCount = 4
        dealRoundRobin(52, 8)
    elseif id == "eightoff" then
        state.cells = {}
        for i = 1, 4 do
            state.cells[i] = take(true)
        end
        for i = 1, 8 do
            state.tableau[i] = dealColumn(6, 6)
        end
    elseif id == "seahaven" then
        state.cells = {}
        state.cells[1] = take(true)
        state.cells[2] = take(true)
        for i = 1, 10 do
            state.tableau[i] = dealColumn(5, 5)
        end
    elseif id == "penguin" then
        state.cells = {}
        local beak = take(true)
        state.foundationBase = beak.rank
        state.tableau[1] = { beak }
        for i = #deck, 1, -1 do
            if deck[i].rank == beak.rank then
                local card = table.remove(deck, i)
                card.faceUp = true
                state.foundations[card.suit][1] = card
            end
        end
        for i = 1, 7 do
            state.tableau[i] = state.tableau[i] or {}
            while #state.tableau[i] < 7 do
                state.tableau[i][#state.tableau[i] + 1] = take(true)
            end
        end
    elseif id == "kingalbert" then
        for i = 1, 9 do
            state.tableau[i] = dealColumn(10 - i, 10 - i)
        end
        for i = 1, 7 do
            state.reserve[#state.reserve + 1] = take(true)
        end
    elseif id == "flowergarden" then
        for i = 1, 6 do
            state.tableau[i] = dealColumn(6, 6)
        end
        for i = 1, 16 do
            state.reserve[#state.reserve + 1] = take(true)
        end
    elseif id == "osmosis" then
        for i = 1, 4 do
            state.tableau[i] = dealColumn(4, 1)
        end
        local baseCard = take(true)
        state.foundationBase = baseCard.rank
        state.foundationSuits[1] = baseCard.suit
        state.foundations[1][1] = baseCard
        local nextFoundation = 2
        for suit = 1, 4 do
            if suit ~= baseCard.suit then
                state.foundationSuits[nextFoundation] = suit
                nextFoundation = nextFoundation + 1
            end
        end
    elseif id == "grandfathersclock" then
        local seeds = {
            { 10, 3 }, { 11, 4 }, { 12, 2 }, { 13, 1 },
            { 2, 3 }, { 3, 4 }, { 4, 2 }, { 5, 1 },
            { 6, 3 }, { 7, 4 }, { 8, 2 }, { 9, 1 },
        }
        for foundationIndex, seed in ipairs(seeds) do
            for deckIndex = #deck, 1, -1 do
                local candidate = deck[deckIndex]
                if candidate.rank == seed[1] and candidate.suit == seed[2] then
                    local card = table.remove(deck, deckIndex)
                    card.faceUp = true
                    state.foundationSuits[foundationIndex] = card.suit
                    state.foundations[foundationIndex][1] = card
                    break
                end
            end
        end
        for i = 1, 8 do
            state.tableau[i] = dealColumn(5, 5)
        end
    elseif id == "crescent" then
        for suit = 1, 4 do
            for deckIndex = #deck, 1, -1 do
                local candidate = deck[deckIndex]
                if candidate.suit == suit and candidate.rank == 1 then
                    local card = table.remove(deck, deckIndex)
                    card.faceUp = true
                    state.foundations[suit][1] = card
                    state.foundationSuits[suit] = suit
                    break
                end
            end
            for deckIndex = #deck, 1, -1 do
                local candidate = deck[deckIndex]
                if candidate.suit == suit and candidate.rank == 13 then
                    local card = table.remove(deck, deckIndex)
                    card.faceUp = true
                    state.foundations[suit + 4][1] = card
                    state.foundationSuits[suit + 4] = suit
                    break
                end
            end
        end
        for i = 1, 16 do
            state.tableau[i] = dealColumn(6, 6)
        end
    elseif id == "gaps" then
        for index = 1, 52 do state.tableau[index] = {} end
        local index = 0
        for row = 1, 4 do
            for column = 1, 13 do
                index = index + 1
                local card = take(true)
                if card.rank ~= 1 then
                    state.tableau[index][1] = card
                end
            end
        end
    elseif id == "missmilligan" then
        for i = 1, 8 do state.tableau[i] = dealColumn(1, 1) end
    elseif id == "royalcotillion" then
        for i = 1, 16 do state.tableau[i] = dealColumn(1, 1) end
        for i = 17, 20 do state.tableau[i] = dealColumn(3, 3) end
    elseif id == "sultan" then
        local outerPositions = { 1, 2, 3, 4, 6, 7, 8, 9 }
        local heartAcePosition = 2
        local kingCounts = { 0, 0, 0, 0 }
        for _, foundationIndex in ipairs(outerPositions) do
            if foundationIndex == heartAcePosition then
                for deckIndex = #deck, 1, -1 do
                    local candidate = deck[deckIndex]
                    if candidate.suit == 3 and candidate.rank == 1 then
                        local card = table.remove(deck, deckIndex)
                        card.faceUp = true
                        state.foundations[foundationIndex][1] = card
                        state.foundationSuits[foundationIndex] = 3
                        state.foundationBaseRanks[foundationIndex] = 1
                        break
                    end
                end
            else
                local targetSuit
                for suit = 1, 4 do
                    local needed = suit == 3 and 1 or 2
                    if kingCounts[suit] < needed then targetSuit = suit break end
                end
                for deckIndex = #deck, 1, -1 do
                    local candidate = deck[deckIndex]
                    if candidate.suit == targetSuit and candidate.rank == 13 then
                        local card = table.remove(deck, deckIndex)
                        card.faceUp = true
                        state.foundations[foundationIndex][1] = card
                        state.foundationSuits[foundationIndex] = targetSuit
                        state.foundationBaseRanks[foundationIndex] = 13
                        kingCounts[targetSuit] = kingCounts[targetSuit] + 1
                        break
                    end
                end
            end
        end
        for deckIndex = #deck, 1, -1 do
            local candidate = deck[deckIndex]
            if candidate.suit == 3 and candidate.rank == 13 then
                local card = table.remove(deck, deckIndex)
                card.faceUp = true
                state.foundations[5][1] = card
                state.foundationSuits[5] = 3
                state.foundationBaseRanks[5] = 13
                break
            end
        end
        for cellIndex = 1, 8 do
            local card = take(true)
            state.cells[cellIndex] = card
        end
    elseif id == "golf" then
        for i = 1, 7 do
            state.tableau[i] = dealColumn(5, 5)
        end
        state.waste[1] = take(true)
    elseif id == "blackhole" then
        local base = take(true)
        state.foundationBase = base.rank
        state.foundationSuits[1] = base.suit
        state.foundations[1][1] = base
        for i = 1, 17 do
            state.tableau[i] = dealColumn(3, 3)
        end
    elseif id == "labellelucie" then
        for i = 1, 17 do
            state.tableau[i] = dealColumn(3, 3)
        end
        state.tableau[18] = dealColumn(1, 1)
    elseif id == "accordion" then
        for i = 1, 52 do
            state.tableau[i] = dealColumn(1, 1)
        end
    elseif id == "elevens" then
        for i = 1, 9 do
            state.tableau[i] = dealColumn(1, 1)
        end
    elseif id == "fourteenout" then
        for i = 1, 12 do
            state.tableau[i] = dealColumn(1, 1)
        end
    elseif id == "montecarlo" then
        for i = 1, 25 do
            state.tableau[i] = dealColumn(1, 1)
        end
    elseif id == "tripeaks" then
        for i = 1, 28 do
            local faceUp = i >= 19
            state.tableau[i] = dealColumn(1, faceUp and 1 or 0)
        end
        state.waste[1] = take(true)
    elseif id == "pokersquares" then
        for i = 1, 25 do state.tableau[i] = {} end
        state.waste[1] = take(true)
    elseif id == "pyramid" then
        for i = 1, 28 do state.tableau[i] = dealColumn(1, 1) end
    elseif id == "calculation" then
        for index = 1, 4 do
            state.tableau[index] = {}
            for deckIndex = #deck, 1, -1 do
                if deck[deckIndex].rank == index then
                    local card = table.remove(deck, deckIndex)
                    card.faceUp = true
                    state.foundations[index][1] = card
                    break
                end
            end
        end
    elseif id == "spider1" or id == "spider2" or id == "spider4" then
        for i = 1, 10 do
            state.tableau[i] = dealColumn(i <= 4 and 6 or 5, 1)
        end
    elseif id == "spiderette" then
        for i = 1, 7 do
            state.tableau[i] = dealColumn(i, 1)
        end
    elseif id == "simplesimon" then
        for i = 1, 10 do
            local count = i <= 3 and 8 or (11 - i)
            state.tableau[i] = dealColumn(count, count)
        end
    elseif id == "scorpion" or id == "wasp" then
        for i = 1, 7 do
            state.tableau[i] = dealColumn(7, i <= 4 and 4 or 7)
        end
    elseif id == "yukon" then
        for i = 1, 7 do
            local count = i == 1 and 1 or i + 4
            state.tableau[i] = dealColumn(count, i == 1 and 1 or 5)
        end
    elseif id == "russian" then
        for i = 1, 7 do
            local count = i == 1 and 1 or i + 4
            state.tableau[i] = dealColumn(count, i == 1 and 1 or 5)
        end
    elseif id == "alaska" then
        for i = 1, 7 do
            local count = i == 1 and 1 or i + 4
            state.tableau[i] = dealColumn(count, i == 1 and 1 or 5)
        end
    elseif id == "australian" then
        for i = 1, 7 do
            state.tableau[i] = dealColumn(4, 4)
        end
    elseif id == "castle" then
        for i = #deck, 1, -1 do
            if deck[i].rank == 1 then
                local card = table.remove(deck, i)
                card.faceUp = true
                state.foundations[card.suit][1] = card
            end
        end
        for i = 1, 8 do
            state.tableau[i] = dealColumn(6, 6)
        end
    elseif id == "forty" then
        for i = 1, 10 do
            state.tableau[i] = dealColumn(4, 4)
        end
    elseif id == "busyaces" then
        for i = 1, 12 do state.tableau[i] = dealColumn(1, 1) end
    elseif id == "aceskings" then
        for i = 1, 4 do state.tableau[i] = dealColumn(1, 1) end
        state.tableau[5] = dealColumn(13, 1)
        state.tableau[6] = dealColumn(13, 1)
        state.waste[1] = take(true)
    elseif id == "clock" then
        for i = 1, 13 do state.tableau[i] = dealColumn(4, 0) end
        local firstCard = table.remove(state.tableau[13])
        firstCard.faceUp = true
        state.waste[1] = firstCard
        state.clockRevealedCount = 1
        state.clockKingsSeen = firstCard.rank == 13 and 1 or 0
        state.clockGameOver = false
    elseif id == "josephine" then
        for i = 1, 10 do
            state.tableau[i] = dealColumn(4, 4)
        end
    elseif id == "doubleklondike" then
        for i = 1, 9 do
            state.tableau[i] = dealColumn(i, 1)
        end
    elseif id == "thievesegypt" then
        local pileSizes = { 1, 3, 5, 7, 9, 10, 8, 6, 4, 2 }
        for i = 1, 10 do
            state.tableau[i] = dealColumn(pileSizes[i], pileSizes[i])
        end
    elseif id == "easthaven" then
        for i = 1, 7 do
            state.tableau[i] = dealColumn(i, 1)
        end
    elseif id == "bakersdozen" then
        for i = 1, 13 do
            state.tableau[i] = dealColumn(4, 4)
            local column = state.tableau[i]
            local kings, others = {}, {}
            for _, card in ipairs(column) do
                if card.rank == 13 then
                    kings[#kings + 1] = card
                else
                    others[#others + 1] = card
                end
            end
            state.tableau[i] = {}
            for _, card in ipairs(kings) do state.tableau[i][#state.tableau[i] + 1] = card end
            for _, card in ipairs(others) do state.tableau[i][#state.tableau[i] + 1] = card end
        end
    elseif id == "cruel" then
        for i = #deck, 1, -1 do
            if deck[i].rank == 1 then
                local card = table.remove(deck, i)
                card.faceUp = true
                state.foundations[card.suit][1] = card
            end
        end
        for i = 1, 12 do
            state.tableau[i] = dealColumn(4, 4)
        end
    elseif id == "canfield" then
        for i = 1, 13 do
            state.reserve[#state.reserve + 1] = take(i == 13)
        end
        local baseCard = take(true)
        state.foundationBase = baseCard.rank
        state.foundations[baseCard.suit][1] = baseCard
        for i = 1, 4 do
            state.tableau[i] = dealColumn(1, 1)
        end
        state.tableauCount = 4
    end

    for _, card in ipairs(deck) do
        card.faceUp = false
        state.stock[#state.stock + 1] = card
    end

    state.startedAt = GetTime()
    state.elapsed = 0
    state.active = true
    state.initialized = true
    state.message = "Choose your moves carefully."
    return true
end

local function sequenceAllows(state, cards)
    local mode = state.mode
    if mode == "yukon" or mode == "australian" or mode == "russian" or mode == "alaska"
        or mode == "scorpion" or mode == "wasp" then
        return true
    end
    if mode == "bakersdozen" then
        return #cards <= 1
    end
    for i = 1, #cards - 1 do
        local upper, lower = cards[i], cards[i + 1]
        if mode == "penguin" then
            local expected = upper.rank == 1 and 13 or upper.rank - 1
            if lower.rank ~= expected or lower.suit ~= upper.suit then
                return false
            end
        elseif mode == "spider1" or mode == "spider2" or mode == "spider4"
            or mode == "spiderette" or mode == "australian" or mode == "forty" or mode == "busyaces"
            or mode == "castle" or mode == "russian" or mode == "bakersgame"
            or mode == "eightoff" or mode == "seahaven" or mode == "josephine"
            or mode == "simplesimon" then
            if lower.rank ~= upper.rank - 1 or lower.suit ~= upper.suit then
                return false
            end
        elseif mode == "missmilligan" then
            if lower.rank ~= upper.rank - 1 or lower.color == upper.color then
                return false
            end
        elseif mode == "canfield" then
            local expected = upper.rank == 1 and 13 or upper.rank - 1
            if lower.rank ~= expected or lower.color == upper.color then
                return false
            end
        elseif lower.rank ~= upper.rank - 1 or lower.color == upper.color then
            return false
        end
    end
    return true
end

function games.SelectedCards(state, selected)
    if not selected then
        return {}
    end
    if selected.kind == "tableau" then
        local column = state.tableau[selected.index]
        if not column or selected.cardIndex < 1 or selected.cardIndex > #column then
            return {}
        end
        if state.mode == "royalcotillion" and selected.index >= 17
            and selected.cardIndex ~= #column then
            return {}
        end
        if state.mode == "accordion" then
            if selected.cardIndex ~= #column then return {} end
            local stack = {}
            for i, card in ipairs(column) do stack[i] = card end
            return stack
        end
        local cards = {}
        for i = selected.cardIndex, #column do
            if not column[i].faceUp then
                return {}
            end
            cards[#cards + 1] = column[i]
        end
        if state.mode == "bakersdozen" and selected.cardIndex ~= #column then
            return {}
        end
        if state.mode == "calculation" and selected.cardIndex ~= #column then
            return {}
        end
        if state.mode == "aceskings" and selected.cardIndex ~= #column then
            return {}
        end
        if state.mode == "crescent" and selected.cardIndex ~= #column then
            return {}
        end
        if (state.mode == "castle" or state.mode == "forty" or state.mode == "bakersdozen"
            or state.mode == "cruel" or state.mode == "golf" or state.mode == "blackhole"
            or state.mode == "labellelucie" or state.mode == "elevens"
            or state.mode == "fourteenout" or state.mode == "montecarlo" or state.mode == "osmosis"
            or state.mode == "grandfathersclock" or state.mode == "crescent"
            or state.mode == "busyaces"
            or state.mode == "calculation"
            or state.mode == "aceskings"
            or hasOpenReserve(state.mode)) and #cards ~= 1 then
            return {}
        end
        if (state.mode == "klondike" or state.mode == "doubleklondike" or state.mode == "easthaven"
            or state.mode == "freecell" or state.mode == "bakersgame" or state.mode == "eightoff"
            or state.mode == "seahaven" or state.mode == "spider1" or state.mode == "spider2"
            or state.mode == "spider4" or state.mode == "spiderette" or state.mode == "canfield"
            or state.mode == "josephine" or state.mode == "simplesimon"
            or state.mode == "penguin" or state.mode == "thievesegypt"
            or state.mode == "missmilligan"
            or hasOpenReserve(state.mode))
            and not sequenceAllows(state, cards) then
            return {}
        end
        return cards
    elseif selected.kind == "waste" then
        local card = state.waste[#state.waste]
        return card and { card } or {}
    elseif selected.kind == "cell" then
        local card = state.cells[selected.index]
        return card and { card } or {}
    elseif selected.kind == "reserve" then
        if state.mode == "missmilligan" then
            local cards = {}
            for i = selected.cardIndex, #state.reserve do
                if not state.reserve[i].faceUp then return {} end
                cards[#cards + 1] = state.reserve[i]
            end
            return sequenceAllows(state, cards) and cards or {}
        end
        local reserveIndex = hasOpenReserve(state.mode) and selected.cardIndex or #state.reserve
        local card = state.reserve[reserveIndex]
        return card and { card } or {}
    elseif selected.kind == "foundation" then
        if state.mode ~= "klondike" and state.mode ~= "aceskings" and state.mode ~= "crescent" then
            return {}
        end
        local pile = state.foundations[selected.index]
        if state.mode == "crescent" and (not pile or #pile <= 1) then
            return {}
        end
        local card = pile and pile[#pile]
        return card and { card } or {}
    end
    return {}
end

function games.CanMoveStack(state, selected, cards, destinationIndex)
    if state.mode == "accordion" then
        return true
    end
    if #cards <= 1 or selected.kind ~= "tableau" then
        return true
    end
    if not sequenceAllows(state, cards) then
        return false
    end
    if state.mode == "bakersdozen" or state.mode == "castle" or state.mode == "forty"
        or state.mode == "cruel" or hasOpenReserve(state.mode) then
        return #cards == 1
    end
    if state.mode == "freecell" or state.mode == "bakersgame"
        or state.mode == "eightoff" or state.mode == "seahaven" then
        local emptyCells, emptyColumns = 0, 0
        for i = 1, state.cellCount or 0 do
            if not state.cells[i] then
                emptyCells = emptyCells + 1
            end
        end
        for i, column in ipairs(state.tableau) do
            if #column == 0 and i ~= selected.index and i ~= destinationIndex then
                emptyColumns = emptyColumns + 1
            end
        end
        return #cards <= (emptyCells + 1) * (2 ^ emptyColumns)
    end
    return state.mode ~= "castle" and state.mode ~= "forty"
end

function games.CanPlaceOnTableau(state, card, column)
    if not card or not card.faceUp then
        return false
    end
    if state.mode == "golf" or state.mode == "tripeaks" or state.mode == "pyramid" or state.mode == "pokersquares"
        or state.mode == "calculation" or state.mode == "aceskings"
        or state.mode == "osmosis"
        or state.mode == "royalcotillion" or state.mode == "sultan"
        or state.mode == "blackhole" or state.mode == "accordion"
        or state.mode == "elevens" or state.mode == "fourteenout" or state.mode == "montecarlo" then
        return false
    end
    if #column == 0 then
        if state.mode == "freecell" or state.mode == "bakersgame" then
            return true
        end
        if state.mode == "bakersdozen" or state.mode == "cruel" or state.mode == "labellelucie"
            or state.mode == "crescent" then
            return false
        end
        if state.mode == "missmilligan" then return card.rank == 13 end
        if state.mode == "klondike" or state.mode == "doubleklondike" or state.mode == "easthaven"
            or state.mode == "yukon" or state.mode == "russian" or state.mode == "alaska"
            or state.mode == "australian"
            or state.mode == "eightoff" or state.mode == "seahaven" or state.mode == "scorpion"
            or state.mode == "thievesegypt" then
            return card.rank == 13
        end
        if state.mode == "penguin" then
            return card.rank == (state.foundationBase == 1 and 13 or state.foundationBase - 1)
        end
        if state.mode == "canfield" and #state.reserve > 0 then
            return false
        end
        return true
    end

    local top = column[#column]
    if state.mode == "spider1" or state.mode == "spider2" or state.mode == "spider4"
        or state.mode == "spiderette" then
        return card.rank == top.rank - 1
    elseif state.mode == "bakersdozen" or state.mode == "simplesimon" then
        return card.rank == top.rank - 1
    elseif state.mode == "alaska" then
        return card.suit == top.suit and math.abs(card.rank - top.rank) == 1
    elseif state.mode == "penguin" then
        local expected = top.rank == 1 and 13 or top.rank - 1
        return card.suit == top.suit and card.rank == expected
    elseif state.mode == "flowergarden" then
        return card.rank == top.rank - 1
    elseif state.mode == "labellelucie" then
        return card.suit == top.suit and card.rank == top.rank - 1
    elseif state.mode == "australian" or state.mode == "castle" or state.mode == "forty" or state.mode == "busyaces"
        or state.mode == "russian" or state.mode == "bakersgame"
        or state.mode == "eightoff" or state.mode == "seahaven"
        or state.mode == "scorpion" or state.mode == "wasp" or state.mode == "josephine" then
        return card.suit == top.suit and card.rank == top.rank - 1
    elseif state.mode == "canfield" then
        local expected = top.rank == 1 and 13 or top.rank - 1
        return card.color ~= top.color and card.rank == expected
    elseif state.mode == "grandfathersclock" then
        local expected = top.rank == 1 and 13 or top.rank - 1
        return card.rank == expected
    elseif state.mode == "crescent" then
        local oneAbove = top.rank == 13 and 1 or top.rank + 1
        local oneBelow = top.rank == 1 and 13 or top.rank - 1
        return card.suit == top.suit and (card.rank == oneAbove or card.rank == oneBelow)
    end
    return card.color ~= top.color and card.rank == top.rank - 1
end

function games.CanAccordionMove(state, sourceIndex, destinationIndex)
    if state.mode ~= "accordion" or destinationIndex >= sourceIndex
        or (sourceIndex - destinationIndex ~= 1 and sourceIndex - destinationIndex ~= 3) then
        return false
    end
    local source = state.tableau[sourceIndex]
    local destination = state.tableau[destinationIndex]
    local card = source and source[#source]
    local target = destination and destination[#destination]
    return card ~= nil and target ~= nil and (card.rank == target.rank or card.suit == target.suit)
end

function games.CanPlayGolf(state, tableauIndex)
    if state.mode ~= "golf" then
        return false
    end
    local column = state.tableau[tableauIndex]
    local card = column and column[#column]
    local wasteTop = state.waste[#state.waste]
    if not card or not card.faceUp or not wasteTop then
        return false
    end
    local adjacent = math.abs(card.rank - wasteTop.rank) == 1
        or (card.rank == 1 and wasteTop.rank == 13)
        or (card.rank == 13 and wasteTop.rank == 1)
    return adjacent
end

function games.IsTriPeaksExposed(state, tableauIndex)
    if state.mode ~= "tripeaks" then return false end
    local covered = {}
    if tableauIndex <= 3 then
        local first = 4 + ((tableauIndex - 1) * 2)
        covered = { first, first + 1 }
    elseif tableauIndex <= 9 then
        local offset = tableauIndex - 4
        local first = 10 + math.floor(offset / 2) * 3 + (offset % 2)
        covered = { first, first + 1 }
    elseif tableauIndex <= 18 then
        local first = 19 + tableauIndex - 10
        covered = { first, first + 1 }
    end
    for _, index in ipairs(covered) do
        if state.tableau[index] and #state.tableau[index] > 0 then
            return false
        end
    end
    return true
end

function games.CanPlayTriPeaks(state, tableauIndex)
    if state.mode ~= "tripeaks" then return false end
    local column = state.tableau[tableauIndex]
    local card = column and column[1]
    local wasteTop = state.waste[#state.waste]
    if not card or not card.faceUp or not wasteTop or not games.IsTriPeaksExposed(state, tableauIndex) then
        return false
    end
    return math.abs(card.rank - wasteTop.rank) == 1
        or (card.rank == 1 and wasteTop.rank == 13)
        or (card.rank == 13 and wasteTop.rank == 1)
end

function games.IsPyramidExposed(state, tableauIndex)
    if state.mode ~= "pyramid" or not state.tableau[tableauIndex]
        or #state.tableau[tableauIndex] == 0 then return false end
    local row = 1
    while tableauIndex > (row * (row + 1) / 2) do row = row + 1 end
    if row == 7 then return true end
    local rowStart = ((row - 1) * row / 2) + 1
    local column = tableauIndex - rowStart
    local lowerStart = rowStart + row + column
    return #state.tableau[lowerStart] == 0 and #state.tableau[lowerStart + 1] == 0
end

local function getPyramidSourceCard(state, source)
    if not source then return nil end
    if source.kind == "waste" then
        return state.waste[#state.waste]
    end
    if source.kind == "tableau" then
        local column = state.tableau[source.index]
        if column and #column == 1 and games.IsPyramidExposed(state, source.index) then
            return column[1]
        end
    end
    return nil
end

function games.CanRemovePyramidCards(state, sources)
    if state.mode ~= "pyramid" or #sources == 0 or #sources > 2 then return false end
    local cards = {}
    for _, source in ipairs(sources) do
        local card = getPyramidSourceCard(state, source)
        if not card then return false end
        cards[#cards + 1] = card
    end
    if #cards == 1 then return cards[1].rank == 13 end
    if sources[1].kind == sources[2].kind and sources[1].index == sources[2].index then
        return false
    end
    return cards[1].rank + cards[2].rank == 13
end

function games.FindPyramidMove(state)
    if state.mode ~= "pyramid" then return nil end
    for index, column in ipairs(state.tableau) do
        if column[1] and column[1].rank == 13
            and games.CanRemovePyramidCards(state, { { kind = "tableau", index = index } }) then
            return { sources = { { kind = "tableau", index = index } }, indices = { index }, king = true }
        end
    end
    local exposed = {}
    for index, column in ipairs(state.tableau) do
        if column[1] and games.IsPyramidExposed(state, index) then
            exposed[#exposed + 1] = { kind = "tableau", index = index, card = column[1] }
        end
    end
    for first = 1, #exposed - 1 do
        for second = first + 1, #exposed do
            local sources = { exposed[first], exposed[second] }
            if games.CanRemovePyramidCards(state, sources) then
                return { sources = sources, indices = { sources[1].index, sources[2].index } }
            end
        end
    end
    local wasteTop = state.waste[#state.waste]
    if wasteTop and wasteTop.rank == 13
        and games.CanRemovePyramidCards(state, { { kind = "waste" } }) then
        return { sources = { { kind = "waste" } }, indices = {}, waste = true, king = true }
    end
    if wasteTop then
        for _, source in ipairs(exposed) do
            if source.card.rank + wasteTop.rank == 13 then
                local sources = { source, { kind = "waste" } }
                return { sources = sources, indices = { source.index }, waste = true }
            end
        end
    end
    return nil
end

function games.PlayClockCard(state)
    if state.mode ~= "clock" or state.clockGameOver or #state.waste == 0 then
        return false, "There is no current Clock card to play."
    end
    local played = table.remove(state.waste)
    local destinationIndex = played.rank
    local destination = state.tableau[destinationIndex]
    state.moves = state.moves + 1
    if not destination or #destination == 0 then
        state.clockGameOver = true
        return true, "The " .. played.rank .. " pile is empty. The Clock deal is lost.", true
    end
    local nextCard = table.remove(destination)
    nextCard.faceUp = true
    state.waste[1] = nextCard
    state.clockRevealedCount = state.clockRevealedCount + 1
    if nextCard.rank == 13 then
        state.clockKingsSeen = state.clockKingsSeen + 1
        if state.clockKingsSeen == 4 then
            state.clockGameOver = true
            if state.clockRevealedCount == 52 then
                return true, "The fourth King was the final card revealed. Clock solitaire is won.", true
            end
            return true, "The fourth King appeared after " .. state.clockRevealedCount
                .. " cards. The Clock deal is lost.", true
        end
    end
    return true, "Placed the card at pile " .. destinationIndex .. " and revealed " .. nextCard.rank .. ".", false
end

function games.CanPlacePokerSquare(state, tableauIndex)
    return state.mode == "pokersquares"
        and state.waste[#state.waste] ~= nil
        and state.tableau[tableauIndex] ~= nil
        and #state.tableau[tableauIndex] == 0
end

local function scorePokerHand(cards)
    local counts, values = {}, {}
    local flush = true
    local suit = cards[1].suit
    for _, card in ipairs(cards) do
        counts[card.rank] = (counts[card.rank] or 0) + 1
        values[#values + 1] = card.rank
        if card.suit ~= suit then flush = false end
    end
    table.sort(values)
    local pairCount, three, four = 0, false, false
    for _, count in pairs(counts) do
        if count == 2 then pairCount = pairCount + 1
        elseif count == 3 then three = true
        elseif count == 4 then four = true end
    end
    local straight = true
    for index = 2, #values do
        if values[index] ~= values[index - 1] + 1 then straight = false end
    end
    if values[1] == 1 and values[2] == 2 and values[3] == 3 and values[4] == 4 and values[5] == 5 then
        straight = true
    end
    if straight and flush then
        if values[1] == 1 and values[2] == 10 and values[3] == 11
            and values[4] == 12 and values[5] == 13 then return 9 end
        return 8
    end
    if four then return 7 end
    if three and pairCount == 1 then return 6 end
    if flush then return 5 end
    if straight then return 4 end
    if three then return 3 end
    if pairCount == 2 then return 2 end
    if pairCount == 1 then return 1 end
    return 0
end

function games.GetPokerSquaresScore(state)
    if state.mode ~= "pokersquares" then return 0 end
    local score = 0
    for row = 0, 4 do
        local hand = {}
        for column = 0, 4 do
            hand[#hand + 1] = state.tableau[row * 5 + column + 1][1]
        end
        score = score + scorePokerHand(hand)
    end
    for column = 0, 4 do
        local hand = {}
        for row = 0, 4 do
            hand[#hand + 1] = state.tableau[row * 5 + column + 1][1]
        end
        score = score + scorePokerHand(hand)
    end
    return score
end

function games.CanRemoveMatchingCards(state, tableauIndexes)
    if state.mode ~= "elevens" and state.mode ~= "fourteenout" and state.mode ~= "montecarlo" then
        return false
    end
    local cards = {}
    for _, index in ipairs(tableauIndexes) do
        local column = state.tableau[index]
        local card = column and column[#column]
        if not card or #column ~= 1 then return false end
        cards[#cards + 1] = card
    end
    if state.mode == "montecarlo" then
        if #cards ~= 2 or cards[1].rank ~= cards[2].rank then return false end
        local first, second = tableauIndexes[1], tableauIndexes[2]
        local firstRow, firstColumn = math.floor((first - 1) / 5), (first - 1) % 5
        local secondRow, secondColumn = math.floor((second - 1) / 5), (second - 1) % 5
        return math.abs(firstRow - secondRow) <= 1
            and math.abs(firstColumn - secondColumn) <= 1
            and (firstRow ~= secondRow or firstColumn ~= secondColumn)
    end
    if state.mode == "elevens" and #cards == 3 then
        return cards[1].rank == 13 and cards[2].rank == 13 and cards[3].rank == 13
    end
    if #cards ~= 2 then return false end
    local target = state.mode == "elevens" and 11 or 14
    return cards[1].rank + cards[2].rank == target
end

function games.FindMatchingCards(state)
    if state.mode ~= "elevens" and state.mode ~= "fourteenout" and state.mode ~= "montecarlo" then
        return nil
    end
    for first = 1, #state.tableau - 1 do
        local firstCard = state.tableau[first][1]
        if firstCard then
            for second = first + 1, #state.tableau do
                local secondCard = state.tableau[second][1]
                if secondCard and games.CanRemoveMatchingCards(state, { first, second }) then
                    return { first, second }
                end
            end
        end
    end
    if state.mode == "elevens" then
        local kings = {}
        for index, column in ipairs(state.tableau) do
            if column[1] and column[1].rank == 13 then
                kings[#kings + 1] = index
                if #kings == 3 then return kings end
            end
        end
    end
    return nil
end

function games.CanMoveGapsCard(state, sourceIndex, destinationIndex)
    if state.mode ~= "gaps" or sourceIndex == destinationIndex
        or sourceIndex < 1 or sourceIndex > 52 or destinationIndex < 1 or destinationIndex > 52 then
        return false
    end
    local source = state.tableau[sourceIndex]
    local destination = state.tableau[destinationIndex]
    local card = source and source[1]
    if not card or not destination or #destination > 0 then
        return false
    end
    local column = ((destinationIndex - 1) % 13) + 1
    if column == 1 then
        return card.rank == 2
    end
    local left = state.tableau[destinationIndex - 1][1]
    return left ~= nil and left.rank < 13
        and card.suit == left.suit and card.rank == left.rank + 1
end

function games.FindGapsMove(state, avoidRecentReverse, avoidRepeatedState)
    if state.mode ~= "gaps" then return nil end
    for destinationIndex = 1, 52 do
        if #state.tableau[destinationIndex] == 0 then
            for sourceIndex = 1, 52 do
                if games.CanMoveGapsCard(state, sourceIndex, destinationIndex) then
                    local card = state.tableau[sourceIndex][1]
                    local candidate = {
                        kind = "move",
                        source = { kind = "tableau", index = sourceIndex, cardIndex = 1 },
                        destinationKind = "tableau",
                        destinationIndex = destinationIndex,
                        card = card,
                        cardKey = card.suit .. ":" .. (card.copy or 1) .. ":" .. card.rank,
                        cardCount = 1,
                    }
                    local reversed = false
                    if avoidRecentReverse then
                        local transfers = state.recentTransfers or {}
                        local firstRecent = math.max(1, #transfers - 7)
                        for recentIndex = #transfers, firstRecent, -1 do
                            local previous = transfers[recentIndex]
                            if previous.cardKey == candidate.cardKey
                                and previous.cardCount == candidate.cardCount
                                and previous.sourceKind == candidate.destinationKind
                                and previous.sourceIndex == candidate.destinationIndex
                                and previous.destinationKind == candidate.source.kind
                                and previous.destinationIndex == candidate.source.index then
                                reversed = true
                                break
                            end
                        end
                    end
                    if not reversed and not (avoidRepeatedState and avoidRepeatedState(candidate)) then
                        return candidate
                    end
                end
            end
        end
    end
    return nil
end

function games.CanPlaceInCell(state, card, cellIndex)
    local hasCells = state.mode == "freecell" or state.mode == "bakersgame"
        or state.mode == "eightoff" or state.mode == "seahaven" or state.mode == "penguin"
        or state.mode == "sultan"
    return hasCells and not state.cells[cellIndex] and card ~= nil
end

function games.CanPlaceOnFoundation(state, card, foundationIndex)
    if not card or not state.foundations[foundationIndex] then
        return false
    end
    if state.mode == "calculation" then
        local pile = state.foundations[foundationIndex]
        if #pile >= 13 then return false end
        local step = foundationIndex
        local expected = ((foundationIndex - 1 + (#pile * step)) % 13) + 1
        return card.rank == expected
    end
    if state.mode == "aceskings" then
        local pile = state.foundations[foundationIndex]
        if #pile >= 13 then return false end
        local expected = foundationIndex <= 4 and (#pile + 1) or (13 - #pile)
        return card.rank == expected
    end
    if state.mode == "crescent" then
        local pile = state.foundations[foundationIndex]
        if #pile >= 13 or card.suit ~= state.foundationSuits[foundationIndex] then
            return false
        end
        local expected = foundationIndex <= 4 and (#pile + 1) or (13 - #pile)
        return card.rank == expected
    end
    if state.mode == "royalcotillion" then
        local pile = state.foundations[foundationIndex]
        if #pile >= 13 or card.suit ~= state.foundationSuits[foundationIndex] then
            return false
        end
        local startRank = foundationIndex <= 4 and 1 or 2
        local expected = ((startRank - 1 + (#pile * 2)) % 13) + 1
        return card.rank == expected
    end
    if state.mode == "sultan" then
        if foundationIndex == 5 then return false end
        local pile = state.foundations[foundationIndex]
        local baseRank = state.foundationBaseRanks[foundationIndex]
        local targetLength = baseRank == 1 and 12 or 13
        if #pile >= targetLength or card.suit ~= state.foundationSuits[foundationIndex] then
            return false
        end
        local expected = ((baseRank - 1 + #pile) % 13) + 1
        return card.rank == expected
    end
    if state.mode == "osmosis" then
        local pile = state.foundations[foundationIndex]
        if #pile >= 13 or state.foundationSuits[foundationIndex] ~= card.suit then
            return false
        end
        if foundationIndex == 1 then
            return #pile > 0
        end
        if #pile == 0 then
            return card.rank == state.foundationBase
        end
        local upperFoundation = state.foundations[foundationIndex - 1]
        for _, upperCard in ipairs(upperFoundation) do
            if upperCard.rank == card.rank then return true end
        end
        return false
    end
    if state.mode == "grandfathersclock" then
        local pile = state.foundations[foundationIndex]
        local targetLength = foundationIndex <= 4 and 5 or 4
        if #pile >= targetLength or card.suit ~= state.foundationSuits[foundationIndex] then
            return false
        end
        local top = pile[#pile]
        local expected = top.rank == 13 and 1 or top.rank + 1
        return card.rank == expected
    end
    if state.mode == "blackhole" then
        if foundationIndex ~= 1 then return false end
        local top = state.foundations[1][#state.foundations[1]]
        if not top then return false end
        return math.abs(card.rank - top.rank) == 1
            or (card.rank == 1 and top.rank == 13)
            or (card.rank == 13 and top.rank == 1)
    end
    if state.foundationSuits[foundationIndex] ~= card.suit then
        return false
    end
    local pile = state.foundations[foundationIndex]
    if #pile >= 13 then
        return false
    end
    local expected = ((state.foundationBase - 1 + #pile) % 13) + 1
    return card.rank == expected
end

function games.CanDiscardAcesUp(state, tableauIndex)
    if state.mode ~= "acesup" then
        return false
    end
    local column = state.tableau[tableauIndex]
    local card = column and column[#column]
    if not card then
        return false
    end
    local cardValue = card.rank == 1 and 14 or card.rank
    for otherIndex, otherColumn in ipairs(state.tableau) do
        if otherIndex ~= tableauIndex then
            local other = otherColumn[#otherColumn]
            local otherValue = other and (other.rank == 1 and 14 or other.rank)
            if other and other.suit == card.suit and otherValue > cardValue then
                return true
            end
        end
    end
    return false
end

function games.MoveSelected(state, selected)
    local cards = games.SelectedCards(state, selected)
    if #cards == 0 then
        return nil, false
    end
    local sourceColumn = selected.kind == "tableau" and state.tableau[selected.index]
    local revealedHidden = sourceColumn
        and selected.cardIndex > 1
        and not sourceColumn[selected.cardIndex - 1].faceUp

    if selected.kind == "tableau" then
        local column = state.tableau[selected.index]
        if state.mode == "accordion" then
            state.tableau[selected.index] = {}
        else
            while #column >= selected.cardIndex do
                table.remove(column, selected.cardIndex)
            end
            if #column > 0 and not column[#column].faceUp then
                column[#column].faceUp = true
            end
        end
    elseif selected.kind == "waste" then
        table.remove(state.waste)
    elseif selected.kind == "cell" then
        state.cells[selected.index] = nil
    elseif selected.kind == "reserve" then
        if state.mode == "missmilligan" then
            while #state.reserve >= selected.cardIndex do
                table.remove(state.reserve, selected.cardIndex)
            end
        else
            local reserveIndex = hasOpenReserve(state.mode) and selected.cardIndex or #state.reserve
            table.remove(state.reserve, reserveIndex)
            if #state.reserve > 0 then
                state.reserve[#state.reserve].faceUp = true
            end
        end
    elseif selected.kind == "foundation" then
        table.remove(state.foundations[selected.index])
    end
    state.selected = nil
    state.hint = nil
    return cards, revealedHidden
end

function games.FillCanfieldColumns(state)
    if state.mode ~= "canfield" then
        return
    end
    for i = 1, #state.tableau do
        if #state.tableau[i] == 0 and #state.reserve > 0 then
            state.tableau[i][1] = table.remove(state.reserve)
            state.tableau[i][1].faceUp = true
            if #state.reserve > 0 then
                state.reserve[#state.reserve].faceUp = true
            end
        end
    end
end

function games.DrawStock(state)
    local id = state.mode
    if id == "crescent" then
        if (state.redealsRemaining or 0) <= 0 then
            return false, "No Crescent shuffles remain."
        end
        for _, column in ipairs(state.tableau) do
            if #column > 1 then
                local bottom = table.remove(column, 1)
                bottom.faceUp = true
                column[#column + 1] = bottom
            end
        end
        state.redealsRemaining = state.redealsRemaining - 1
        state.moves = state.moves + 1
        return true, "Rotated the bottom card of each Crescent pile to the top."
    end
    if id == "gaps" then
        if (state.redealsRemaining or 0) <= 0 then
            return false, "No Gaps redeals remain."
        end
        if games.FindGapsMove(state) then
            return false, "Make every available gap move before redealing."
        end

        local fixed, sequenceLengths = {}, {}
        for row = 1, 4 do
            local sequenceLength, previous = 0, nil
            for column = 1, 13 do
                local index = (row - 1) * 13 + column
                local card = state.tableau[index][1]
                local continues = card and ((column == 1 and card.rank == 2)
                    or (previous and card.suit == previous.suit and card.rank == previous.rank + 1))
                if not continues then break end
                fixed[index] = card
                sequenceLength = sequenceLength + 1
                previous = card
            end
            sequenceLengths[row] = sequenceLength
        end

        local loose = {}
        for index = 1, 52 do
            local card = state.tableau[index][1]
            if card and not fixed[index] then loose[#loose + 1] = card end
        end
        shuffle(loose)
        for index = 1, 52 do state.tableau[index] = {} end
        local gaps = {}
        for row = 1, 4 do
            local sequenceLength = sequenceLengths[row]
            for column = 1, sequenceLength do
                local index = (row - 1) * 13 + column
                state.tableau[index][1] = fixed[index]
            end
            if sequenceLength < 13 then
                gaps[(row - 1) * 13 + sequenceLength + 1] = true
            end
        end
        local gapCount = 0
        for _ in pairs(gaps) do gapCount = gapCount + 1 end
        for index = 52, 1, -1 do
            if gapCount >= 4 then break end
            if not fixed[index] and not gaps[index] then
                gaps[index] = true
                gapCount = gapCount + 1
            end
        end

        local looseIndex = 1
        for index = 1, 52 do
            if not fixed[index] and not gaps[index] then
                state.tableau[index][1] = loose[looseIndex]
                looseIndex = looseIndex + 1
            end
        end
        state.redealsRemaining = state.redealsRemaining - 1
        state.moves = state.moves + 1
        return true, "Shuffled the cards outside the correct Two-led sequences."
    end
    if id == "missmilligan" then
        if #state.stock == 0 then
            return false, "The Miss Milligan stock is empty. You can now use the reserve pile."
        end
        local dealt = 0
        for columnIndex = 1, 8 do
            if #state.stock == 0 then break end
            local card = table.remove(state.stock)
            card.faceUp = true
            state.tableau[columnIndex][#state.tableau[columnIndex] + 1] = card
            dealt = dealt + 1
        end
        state.moves = state.moves + 1
        return true, "Dealt one card to each tableau pile (" .. dealt .. " cards)."
    end
    if id == "sultan" and #state.stock == 0 then
        if #state.waste == 0 or (state.redealsRemaining or 0) <= 0 then
            return false, "The Sultan stock is empty and no redeals remain."
        end
        for i = #state.waste, 1, -1 do
            local card = table.remove(state.waste, i)
            card.faceUp = false
            state.stock[#state.stock + 1] = card
        end
        shuffle(state.stock)
        state.redealsRemaining = state.redealsRemaining - 1
        state.moves = state.moves + 1
        return true, "Shuffled the waste into the stock."
    end
    if id == "osmosis" then
        for _, column in ipairs(state.tableau) do
            local card = column[#column]
            if card then
                for foundationIndex = 1, #state.foundations do
                    if games.CanPlaceOnFoundation(state, card, foundationIndex) then
                        return false, "Play every available reserve card to a foundation before dealing."
                    end
                end
            end
        end
        local wasteTop = state.waste[#state.waste]
        if wasteTop then
            for foundationIndex = 1, #state.foundations do
                if games.CanPlaceOnFoundation(state, wasteTop, foundationIndex) then
                    return false, "Play the available waste card to a foundation before dealing."
                end
            end
        end
        if #state.stock == 0 then
            if #state.waste == 0 then return false, "There are no cards left to redeal." end
            for index = #state.waste, 1, -1 do
                state.stock[#state.stock + 1] = table.remove(state.waste, index)
            end
        end
        local dealt = 0
        while dealt < 3 and #state.stock > 0 do
            local card = table.remove(state.stock)
            card.faceUp = true
            state.waste[#state.waste + 1] = card
            dealt = dealt + 1
        end
        state.moves = state.moves + 1
        return true, "Turned " .. dealt .. " card(s) to the waste."
    end
    if id == "calculation" then
        if #state.waste > 0 then return false, "Place the current card on a tableau pile first." end
        if #state.stock == 0 then return false, "The Calculation stock is empty." end
        local card = table.remove(state.stock)
        card.faceUp = true
        state.waste[#state.waste + 1] = card
        state.moves = state.moves + 1
        return true, "Drew a card to place on a tableau pile."
    end
    if id == "pyramid" then
        if games.FindPyramidMove(state) then
            return false, "Remove an available King or pair before drawing."
        end
        if #state.stock == 0 then return false, "The Pyramid stock is empty." end
        local card = table.remove(state.stock)
        card.faceUp = true
        state.waste[#state.waste + 1] = card
        state.moves = state.moves + 1
        return true, "Drew a card to the waste."
    end
    if id == "tripeaks" then
        for index = 1, #state.tableau do
            if games.CanPlayTriPeaks(state, index) then
                return false, "Play an available exposed card before drawing."
            end
        end
        if #state.stock == 0 then return false, "The TriPeaks stock is empty." end
        local card = table.remove(state.stock)
        card.faceUp = true
        state.waste[#state.waste + 1] = card
        state.moves = state.moves + 1
        return true, "Drew a card to the waste."
    end
    if id == "montecarlo" then
        if games.FindMatchingCards(state) then
            return false, "Remove every neighboring matching pair before dealing."
        end
        local cards = {}
        local hasGapBeforeCard = false
        local foundGap = false
        for _, column in ipairs(state.tableau) do
            local card = column[1]
            if card then
                if foundGap then hasGapBeforeCard = true end
                cards[#cards + 1] = card
            else
                foundGap = true
            end
        end
        if #cards == #state.tableau then
            return false, "There are no gaps to fill. Remove an adjacent pair first."
        end
        if #state.stock == 0 and not hasGapBeforeCard then
            return false, "The tableau is already compact and the stock is empty."
        end
        for index = 1, #state.tableau do state.tableau[index] = {} end
        local index = 1
        for _, card in ipairs(cards) do
            state.tableau[index][1] = card
            index = index + 1
        end
        local dealt = 0
        while index <= #state.tableau and #state.stock > 0 do
            local card = table.remove(state.stock)
            card.faceUp = true
            state.tableau[index][1] = card
            index = index + 1
            dealt = dealt + 1
        end
        state.moves = state.moves + 1
        return true, "Closed the gaps and dealt " .. dealt .. " card(s)."
    end
    if id == "labellelucie" then
        for sourceIndex, column in ipairs(state.tableau) do
            local card = column[#column]
            if card then
                for destinationIndex, destination in ipairs(state.tableau) do
                    if sourceIndex ~= destinationIndex and games.CanPlaceOnTableau(state, card, destination) then
                        return false, "Make every available fan move before redealing."
                    end
                end
                for foundationIndex = 1, #state.foundations do
                    if games.CanPlaceOnFoundation(state, card, foundationIndex) then
                        return false, "Move every available foundation card before redealing."
                    end
                end
            end
        end
        if (state.redealsRemaining or 0) <= 0 then
            return false, "There are no redeals remaining."
        end
        local cards = {}
        for _, column in ipairs(state.tableau) do
            for _, card in ipairs(column) do cards[#cards + 1] = card end
        end
        shuffle(cards)
        for i = 1, #state.tableau do state.tableau[i] = {} end
        for cardIndex, card in ipairs(cards) do
            card.faceUp = true
            local column = state.tableau[math.ceil(cardIndex / 3)]
            column[#column + 1] = card
        end
        state.redealsRemaining = state.redealsRemaining - 1
        state.moves = state.moves + 1
        return true, "Shuffled and redealt the open fans."
    end
    if id == "golf" then
        for i = 1, #state.tableau do
            if games.CanPlayGolf(state, i) then
                return false, "Play an available tableau card before drawing again."
            end
        end
    end
    if id == "acesup" then
        for i = 1, #state.tableau do
            if games.CanDiscardAcesUp(state, i) then
                return false, "Discard an exposed lower card before dealing again."
            end
        end
        if #state.stock < #state.tableau then
            return false, "There are no more full Aces Up deals."
        end
        for i = 1, #state.tableau do
            local card = table.remove(state.stock)
            card.faceUp = true
            state.tableau[i][#state.tableau[i] + 1] = card
        end
        state.moves = state.moves + 1
        return true, "Dealt one card to each pile."
    end
    if id == "cruel" then
        local gathered = {}
        for _, column in ipairs(state.tableau) do
            for _, card in ipairs(column) do
                gathered[#gathered + 1] = card
            end
        end
        for i = 1, #state.tableau do
            state.tableau[i] = {}
        end
        for i, card in ipairs(gathered) do
            local column = state.tableau[((i - 1) % #state.tableau) + 1]
            column[#column + 1] = card
        end
        state.moves = state.moves + 1
        return true, "Restacked the tableau cards."
    end

    if id == "scorpion" or id == "wasp" then
        if #state.stock < 3 then
            return false, "The reserve has already been dealt."
        end
        for columnIndex = 1, 3 do
            local card = table.remove(state.stock)
            card.faceUp = true
            state.tableau[columnIndex][#state.tableau[columnIndex] + 1] = card
        end
        state.moves = state.moves + 1
        return true, "Dealt the reserve cards to the first three columns."
    end

    if id == "spider1" or id == "spider2" or id == "spider4" or id == "spiderette" then
        for _, column in ipairs(state.tableau) do
            if #column == 0 then
                return false, "Fill every tableau column before dealing another row."
            end
        end
        if #state.stock == 0 then
            return false, "The Spider stock is empty."
        end
        for _, column in ipairs(state.tableau) do
            if #state.stock == 0 then
                break
            end
            local card = table.remove(state.stock)
            card.faceUp = true
            column[#column + 1] = card
        end
        state.moves = state.moves + 1
        return true, "Dealt a new Spider row."
    end

    if id == "easthaven" then
        if #state.stock == 0 then
            return false, "The Easthaven stock is empty."
        end
        for _, column in ipairs(state.tableau) do
            if #state.stock == 0 then break end
            local card = table.remove(state.stock)
            card.faceUp = true
            column[#column + 1] = card
        end
        state.moves = state.moves + 1
        return true, "Dealt a face-up row to the tableau."
    end

    if #state.stock > 0 then
        local drawCount = id == "canfield" and 3 or 1
        for _ = 1, drawCount do
            local card = table.remove(state.stock)
            if not card then
                break
            end
            card.faceUp = true
            state.waste[#state.waste + 1] = card
        end
        state.moves = state.moves + 1
        return true, "Drew from the stock."
    end

    if (id == "klondike" or id == "canfield" or id == "doubleklondike" or id == "thievesegypt") and #state.waste > 0 then
        if (id == "doubleklondike" or id == "thievesegypt") and (state.redealsRemaining or 0) <= 0 then
            return false, "The one allowed redeal has been used."
        end
        for i = #state.waste, 1, -1 do
            local card = table.remove(state.waste, i)
            card.faceUp = false
            state.stock[#state.stock + 1] = card
        end
        if id == "doubleklondike" or id == "thievesegypt" then
            state.redealsRemaining = state.redealsRemaining - 1
        end
        state.moves = state.moves + 1
        return true, "Recycled the waste pile."
    end

    local message = (id == "australian" or id == "forty" or id == "thievesegypt")
        and "The stock is empty and cannot be recycled."
        or "There are no cards left to draw."
    return false, message
end

function games.CompleteSpiderRuns(state)
    if state.mode == "scorpion" or state.mode == "wasp" or state.mode == "simplesimon" then
        local completed = 0
        for _, column in ipairs(state.tableau) do
            if #column == 13 and column[1].rank == 13 and column[1].faceUp then
                local complete = true
                for i = 2, 13 do
                    if not column[i].faceUp or column[i].suit ~= column[1].suit
                        or column[i].rank ~= column[i - 1].rank - 1 then
                        complete = false
                        break
                    end
                end
                if complete then completed = completed + 1 end
            end
        end
        state.completedRuns = completed
        return false
    end

    if state.mode ~= "spider1" and state.mode ~= "spider2" and state.mode ~= "spider4"
        and state.mode ~= "spiderette" then
        return false
    end
    local madeProgress = false
    for _, column in ipairs(state.tableau) do
        local scanning = true
        while scanning and #column >= 13 do
            local start = #column - 12
            local first = column[start]
            local complete = first.faceUp and first.rank == 13
            for i = 1, 12 do
                local card = column[start + i]
                local previous = column[start + i - 1]
                if not card.faceUp or card.suit ~= first.suit or card.rank ~= previous.rank - 1 then
                    complete = false
                    break
                end
            end
            if complete then
                for _ = 1, 13 do
                    table.remove(column)
                end
                state.completedRuns = state.completedRuns + 1
                if #column > 0 and not column[#column].faceUp then
                    column[#column].faceUp = true
                end
                madeProgress = true
            else
                scanning = false
            end
        end
    end
    return madeProgress
end

function games.IsWon(state)
    if state.mode == "clock" then
        return state.clockGameOver and state.clockRevealedCount == 52 and state.clockKingsSeen == 4
    end
    if state.mode == "gaps" then
        for row = 1, 4 do
            local suit
            for column = 1, 12 do
                local card = state.tableau[(row - 1) * 13 + column][1]
                if not card or card.rank ~= column + 1 or (suit and card.suit ~= suit) then
                    return false
                end
                suit = card.suit
            end
            if #state.tableau[(row - 1) * 13 + 13] > 0 then return false end
        end
        return true
    end
    if state.mode == "pyramid" then
        for _, column in ipairs(state.tableau) do
            if #column > 0 then return false end
        end
        return true
    end
    if state.mode == "pokersquares" then
        for _, column in ipairs(state.tableau) do
            if #column == 0 then return false end
        end
        return true
    end
    if state.mode == "tripeaks" then
        for _, column in ipairs(state.tableau) do
            if #column > 0 then return false end
        end
        return true
    end
    if state.mode == "elevens" or state.mode == "fourteenout" or state.mode == "montecarlo" then
        for _, column in ipairs(state.tableau) do
            if #column > 0 then return false end
        end
        return #state.stock == 0
    end
    if state.mode == "golf" then
        for _, column in ipairs(state.tableau) do
            if #column > 0 then return false end
        end
        return true
    end
    if state.mode == "blackhole" then
        for _, column in ipairs(state.tableau) do
            if #column > 0 then return false end
        end
        return true
    end
    if state.mode == "accordion" then
        return #state.tableau == 1
    end
    if state.mode == "acesup" then
        if #state.stock > 0 then return false end
        local aces = 0
        for _, column in ipairs(state.tableau) do
            if #column ~= 1 or column[1].rank ~= 1 then
                return false
            end
            aces = aces + 1
        end
        return aces == 4
    end
    if state.mode == "spider1" or state.mode == "spider2" or state.mode == "spider4"
        or state.mode == "spiderette" then
        return state.completedRuns == state.completedRunTarget
    end
    if state.mode == "scorpion" or state.mode == "wasp" or state.mode == "simplesimon" then
        return state.completedRuns == 4
    end
    local total = 0
    for _, pile in ipairs(state.foundations) do
        total = total + #pile
    end
    return total == state.deckSize
end

function games.TableauRuleText(id)
    if id == "australian" or id == "spider1" or id == "spider2" or id == "spider4" or id == "castle" or id == "forty" or id == "penguin" then
        return "same suit"
    elseif id == "flowergarden" then
        return "descending rank, any suit"
    elseif id == "golf" then
        return "one rank above or below the waste"
    elseif id == "labellelucie" then
        return "same suit"
    elseif id == "grandfathersclock" then
        return "descending rank, any suit"
    elseif id == "crescent" then
        return "same-suit adjacent ranks, wrapping Ace and King"
    elseif id == "gaps" then
        return "same-suit sequence one rank higher to the left"
    elseif id == "missmilligan" then
        return "descending rank in alternating colors; Kings start empty piles"
    elseif id == "canfield" then
        return "alternating color, wrapping King to Ace"
    end
    return "alternating colors"
end

_G.AzerothSolitaireGames = games
