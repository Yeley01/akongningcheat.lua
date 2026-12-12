--[[ ============================================================
     DOMINION PANEL  —  IMGUI-style build   v2.7
     Tab 1: EXAM (auto + manual, 104 ka Q&A sa bank)
     Tab 2: TOOLS (ESP, freecam, invis, ilalom, aim, noclip, loot)
     K = tago / buhay sa panel   F = aimbot + bighead (MOUSE2 = lock)
     T = auto kuha sa patay   V = invis   Q = ilalom   N = noclip
     G = ayo lawas   M = mapa   J = admin detect
     v2.7: big head sa TARGET ra gyud kung nag-lock
============================================================= ]]

local Players    = game:GetService("Players")
local UIS        = game:GetService("UserInputService")
local RUN        = game:GetService("RunService")
local LIGHT      = game:GetService("Lighting")
local GRP        = game:GetService("GroupService")
local GuiService = game:GetService("GuiService")
local RS         = game:GetService("ReplicatedStorage")
local HS         = game:GetService("HttpService")
local CAM        = workspace.CurrentCamera
local LP         = Players.LocalPlayer
local LET        = {"A","B","C","D"}

local function c(r,g,b) return Color3.fromRGB(r,g,b) end
local C_BG    = c(9, 9, 11)
local C_PANEL = c(17, 17, 20)
local C_CARD  = c(24, 24, 28)
local C_HEAD  = c(13, 13, 16)
local C_LINE  = c(42, 42, 50)
local C_TXT   = c(232, 232, 236)
local C_MUT   = c(122, 122, 134)
local C_RED   = c(230, 56, 74)
local C_RED_D = c(146, 30, 42)
local C_OFF   = c(52, 54, 62)
local C_OK, C_BAD, C_BLUE, C_GOLD = C_RED, C_RED_D, C_RED, C_TXT

local SANS     = Enum.Font.Gotham
local SANS_MED = Enum.Font.GothamMedium
local SANS_B   = Enum.Font.GothamBold

-- forwards
local addNames, refreshList

-- ================= EXAM STATE =================
local Events = RS:WaitForChild("Network"):WaitForChild("Events")
local Update = Events:WaitForChild("ComServUpdate")

local EXFILE = "exam_txt.json"
local autoOn, logging = true, true
local LOOP, RETRY = 0.01, 0.04
local good, bad = {}, {}
local learned, exPend = {}, nil
local lastRev, lastMsg = -1, "-"
local shown = {"-","-","-","-"}
local autoQ, autoRev, autoT = "", -1, 0
local bankN = 0

local BANK = {
    {"what happens to heist or hostage demands if robbers initiate a shootout during a car chase?", "the demands are automatically voided"},
    {"what color is the sun on the philippine flag?", "yellow"},
    {"which day is observed as rizal day?", "december 30"},
    {"what does the philippine flag have inside its white triangle?", "a sun and three stars"},
    {"what is the opposite of 'big'?", "small"},
    {"what is the stated penalty for violating the airdrop rules?", "250 community service"},
    {"what do we call water in its solid form?", "ice"},
    {"what is the minimum clip length required for a hold-up?", "30 seconds"},
    {"which body part do we use to smell?", "nose"},
    {"which tool shows directions such as north and south?", "compass"},
    {"in which province was philippine independence declared in 1898?", "cavite"},
    {"what is the penalty for a first minor offense?", "250 community service"},
    {"what must gangs do during an active kos to warn civilians?", "place templates warning civilians about the conflict area"},
    {"what is the maximum number of robbers allowed in a small store robbery?", "4"},
    {"what may the defending gang do if attackers fail to enter their base within 5 minutes?", "template the situation and be declared the winner"},
    {"what do we call land next to the sea, often covered with sand?", "beach"},
    {"how long is the allowance for natural reactions or background noise after death?", "natural reactions or background noise are allowed for up to 5 seconds"},
    {"why should you avoid playing on the road?", "moving vehicles can hit you"},
    {"which word means the same as 'happy'?", "glad"},
    {"what is required before an official war can take place?", "provide a valid rp reason and obtain high table approval"},
    {"what happens if the person who declared a hold-up cannot provide a clip?", "it is considered fail rp"},
    {"which sense helps you know whether food is sweet or salty?", "taste"},
    {"what is the plural of 'book'?", "books"},
    {"which city is located in luzon?", "manila"},
    {"during an active base raid, what are defending gang members prohibited from doing?", "using permitted weapons"},
    {"what causes day and night on earth?", "earth rotating"},
    {"which of these is a solid?", "a stone"},
    {"which word is spelled correctly?", "school"},
    {"a crossing guard tells you to wait. what should you do?", "wait safely until allowed to cross"},
    {"what is the stated penalty for violating weed farm rules?", "250 community service"},
    {"how many stars are on the philippine flag?", "3"},
    {"after the third warning, where may officers aim during the permitted drive-by shootout?", "the tires only"},
    {"what is a globe a model of?", "earth"},
    {"how many getaway vehicles are allowed during a small store robbery?", "1 vehicle"},
    {"which location is prohibited for hold-ups?", "a legal/grinding area"},
    {"what should you fasten when riding in a car?", "seat belt"},
    {"is using a soundboard allowed inside the city?", "no, soundboard use is prohibited inside the city"},
    {"choose the correct word: 'the birds ___ in the sky.'", "fly"},
    {"which situation is an example of cross rp?", "a citizen unnecessarily joining an ongoing engagement"},
    {"what do we call land that rises very high above the surrounding land?", "mountain"},
    {"what do we call a natural stream of flowing water?", "river"},
    {"what is the maximum number of ammo boxes allowed as a resource demand?", "5 ammo boxes"},
    {"which weapon class is permitted during weekend airdrops?", "class 2 weapons"},
    {"can you return to the scene of your death after respawning?", "no, you cannot return to the scene of your death"},
    {"which part of a plant usually makes food using sunlight?", "leaves"},
    {"in 'the girl sings,' which word names a person?", "girl"},
    {"what do we call a drawing that shows places and locations?", "map"},
    {"what may police do when robbers have not fired first during a car chase?", "use tasers and attempt apprehension, subject to the stated exceptions"},
    {"what is the maximum number of members per team allowed at a weed farm?", "4 members"},
    {"which body part do we use to hear?", "ears"},
    {"which department's members cannot be taken hostage under the hostage rules?", "ems department"},
    {"which of these is a country?", "philippines"},
    {"which of these animals lays eggs?", "chicken"},
    {"what must a player do to properly initiate a hold-up?", "shout to declare the hold-up"},
    {"what does a caterpillar become after changing into a pupa and then an adult?", "a butterfly or moth"},
    {"what must both gangs agree on before the golden rules street war begins?", "the golden rules"},
    {"what is the past tense of 'play'?", "played"},
    {"what do filipinos traditionally raise while singing the national anthem?", "the philippine flag"},
    {"which of the following is prohibited while roleplay is ongoing?", "mentioning discord, other games, or real-life topics"},
    {"when are car chases permitted under the rules?", "during big heists, small store robberies, and hostage situations"},
    {"which of these is a body of water?", "lake"},
    {"choose the correct sentence.", "they are playing."},
    {"how long must robbers allow police/sheriff to secure hostages before engaging?", "5 minutes"},
    {"which direction is opposite to east?", "west"},
    {"what do we call the force that pulls objects toward earth?", "gravity"},
    {"which language did spanish colonizers bring to the philippines?", "spanish"},
    {"who should a young child ask to help them cross a busy road?", "a trusted adult"},
    {"what happens to your character's memories when ems successfully revives you?", "you retain your memories after an ems revival"},
    {"where should you walk when a sidewalk is available?", "on the sidewalk"},
    {"what does ooc mean?", "out of character"},
    {"can robbers change their demands after communicating them to negotiators?", "no, demands cannot be changed once communicated to negotiators"},
    {"what is the maximum duration of a kos?", "1 hour"},
    {"what is prohibited during patron talks or rolling paper meetings?", "shooting"},
    {"what is the minimum number of police/sheriff officers required for a hostage situation?", "10"},
    {"how many throwables may be used in a hostage situation, and what is the cooldown?", "three throwables with a 3-minute cooldown for each throw"},
    {"which groups are allowed to participate in or intercept an airdrop?", "gangs and police"},
    {"what should you do before opening a car door beside a road?", "check for approaching vehicles and cyclists"},
    {"which weapon class is allowed during a small store robbery?", "class 1 weapons only, including permitted single-fire exclusives"},
    {"how many demands may be made for one hostage?", "2 demands"},
    {"what helps drivers see you when walking near roads at night?", "bright or reflective clothing"},
    {"which vehicles are prohibited at the traphouse?", "exclusive vehicles and gang vehicles"},
    {"which punctuation mark ends a question?", "question mark"},
    {"which of these is a living thing?", "a tree"},
    {"what should you do if another player breaks a rule during an active roleplay scene?", "continue roleplaying and report through the proper ooc process"},
    {"what is the minimum number of police officers required for a small store robbery?", "2"},
    {"what must you forget after respawning under the new life rule?", "who killed you, why you were killed, and where you died"},
    {"who must approve an official war before it can take place?", "the high table"},
    {"what should you avoid while crossing a road?", "looking at your phone"},
    {"what should you do when the pedestrian signal says not to cross?", "wait on the sidewalk"},
    {"which weapons are allowed during weekday airdrops?", "silenced pistols only"},
    {"which of the following is an example of fail rp?", "going afk during active roleplay without a valid reason"},
    {"which day is observed as bonifacio day?", "november 30"},
    {"which of the following is classified as a grave offense?", "evading a pc check"},
    {"how many verbal warnings must officers give before shooting a vehicle's tires?", "3 warnings"},
    {"which of these is a living thing? (2)", "a plant"},
    {"what is 5 + 5?", "10"},
    {"how many days are in a week?", "7"},
    {"What is the minimum number of EMS personnel required for a small store robbery?", "1"},
    {"What is the penalty for a second Moderate Offense?", "750 Community Service"},
    {"Choose the correct article: 'I ate ___ apple.'", "an"},
}

local function norm(s) return tostring(s or ""):lower():gsub("%s+"," "):gsub("^%s+",""):gsub("%s+$","") end

for _, pair in ipairs(BANK) do
    local qk, ak = norm(pair[1]), norm(pair[2])
    good[qk] = good[qk] or {}
    good[qk][ak] = true
end

pcall(function()
    if isfile and isfile(EXFILE) then
        local o, d = pcall(function() return HS:JSONDecode(readfile(EXFILE)) end)
        if o and type(d) == "table" and d.good then
            for qk, t in pairs(d.good) do
                good[qk] = good[qk] or {}
                for ak, v in pairs(t) do good[qk][ak] = v end
            end
            bad = d.bad or {}
        end
    end
end)

local function bankSize()
    local n = 0
    for _, t in pairs(good) do for _ in pairs(t) do n = n + 1 end end
    return n
end
bankN = bankSize()

local function exSave()
    pcall(function() if writefile then writefile(EXFILE, HS:JSONEncode({good = good, bad = bad})) end end)
end

-- ================= CONFIG =================
local CFG = {}
local FILE = "DCConfig.txt"
local FSok = (writefile ~= nil and readfile ~= nil)

if FSok then
    local ok, data = pcall(function()
        if isfile and isfile(FILE) then return readfile(FILE) end
        return nil
    end)
    if ok and type(data) == "string" then
        for k, v in string.gmatch(data, "([%w_]+)=([^\r\n]*)") do CFG[k] = v end
    end
end

local function cfgNum(k, d)
    local v = tonumber(CFG[k])
    if v then return v end
    return d
end

local function cfgBool(k, d)
    if CFG[k] == "1" then return true end
    if CFG[k] == "0" then return false end
    return d
end

local allRange, on = cfgBool("allrange", true), cfgBool("esp", false)
local range = cfgNum("range", 6000)
local maxShow = cfgNum("chams", 25)
local hue = 0

local invis = false
local camSpeed = cfgNum("speed", 55)
local speedMul = 1
local BOOST = 3
local sens = cfgNum("sens", 4) / 1000
local yaw, pitch = 0, 0
local freeMouse = false
local hidden = {}
local savedWalk = 16
local savedJump = 50
local noclip = cfgBool("noclip", false)

local under = false
local realDepth = 4
local silent = cfgBool("silent", true)
local audible = cfgBool("audible", true)
local voiceDepth = cfgNum("depth", 4)
local underSaved = {}
local groundY = nil
local walkPos = nil
local savedGrav = nil
local EXTRA = 2.9
local miss = 0
local muted = {}
local targets = {}
local logoOn = cfgBool("logo", true)
local scanning = false
local tagConns = {}

local fading = false
local fadeT, fadeDur = 0, cfgNum("fade", 0) / 1000

local mapView = false
local mapH = cfgNum("maph", 260)
local savedFov = nil
local lastGround, lastGroundT = nil, 0

local clr = false
local saved = {}
local savedStream = nil
local savedQual = nil

local hooked = false
local origChange = nil

-- AIMBOT + BIGHEAD
local aimOn = false
local aiming = false
local aimFov = cfgNum("aimfov", 150)
local aimHead = cfgNum("aimhead", 15)
local aimOrig = {}
local aimLockCh = nil

local admOn = cfgBool("adm", false)
local admNames = {}
local admList = {}
local groupId = cfgNum("groupid", 0)
local minRank = cfgNum("minrank", 1)
local admTag = {}
local grpCache = {}

local stealAuto, stealBusy, stealTotal = false, false, 0
local lootDist = cfgNum("lootdist", 18)
local FN = nil

local cacheQ, cacheG = nil, nil
local cardY = 6
local G = {}

local function margin()
    return silent and 1.2 or 2.0
end

local function saveCfg()
    if not FSok then return end
    local out = {
        "names=" .. table.concat(admList, ","),
        "speed=" .. math.floor(camSpeed),
        "sens=" .. math.floor(sens * 1000),
        "fade=" .. math.floor(fadeDur * 1000),
        "maph=" .. math.floor(mapH),
        "depth=" .. math.floor(voiceDepth),
        "range=" .. math.floor(range),
        "chams=" .. math.floor(maxShow),
        "aimfov=" .. math.floor(aimFov),
        "aimhead=" .. math.floor(aimHead),
        "lootdist=" .. math.floor(lootDist),
        "silent=" .. (silent and "1" or "0"),
        "audible=" .. (audible and "1" or "0"),
        "allrange=" .. (allRange and "1" or "0"),
        "adm=" .. (admOn and "1" or "0"),
        "esp=" .. (on and "1" or "0"),
        "noclip=" .. (noclip and "1" or "0"),
        "logo=" .. (logoOn and "1" or "0"),
        "groupid=" .. math.max(0, math.floor(groupId)),
        "minrank=" .. math.max(1, math.floor(minRank)),
    }
    pcall(function() writefile(FILE, table.concat(out, "\n")) end)
end

-- ================= UI HELPERS =================
function uiSetToggle(h, label, state)
    if not h then return end
    if h.pill then
        h.pill.BackgroundColor3 = state and C_RED or C_OFF
        h.knob.Position = UDim2.fromOffset(state and 18 or 2, 2)
    end
    if h.check then
        h.check.BackgroundColor3 = state and C_RED or C_CARD
        h.check.Text = state and "x" or ""
        h.stroke.Color = state and C_RED or C_LINE
    end
end

function uiBtn(par, t, x, y, w, h, cb, col, txtcol)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(w, h); b.Position = UDim2.fromOffset(x, y)
    b.BackgroundColor3 = col or C_CARD; b.BorderSizePixel = 0
    b.Font = SANS_MED; b.TextSize = 10; b.TextColor3 = txtcol or C_TXT
    b.Text = t; b.TextXAlignment = Enum.TextXAlignment.Left
    b.AutoButtonColor = false
    local p = Instance.new("UIPadding"); p.PaddingLeft = UDim.new(0, 7); p.Parent = b
    b.Parent = par
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
    b.MouseButton1Click:Connect(function() cb() end)
    return b
end

function uiCard(title, withCheck)
    local f = Instance.new("Frame")
    f.Position = UDim2.fromOffset(8, cardY)
    f.Size = UDim2.fromOffset(328, 30)
    f.BackgroundColor3 = C_CARD
    f.BorderSizePixel = 0
    f.Parent = G.tools
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)
    local stroke = Instance.new("UIStroke"); stroke.Color = C_LINE; stroke.Thickness = 1; stroke.Parent = f

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -46, 0, 18); lbl.Position = UDim2.fromOffset(withCheck and 34 or 12, 6)
    lbl.BackgroundTransparency = 1; lbl.Text = title; lbl.TextColor3 = C_RED
    lbl.Font = SANS_B; lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Parent = f

    local api = {}
    local y = 28

    if withCheck then
        local box = Instance.new("TextButton")
        box.Size = UDim2.fromOffset(14, 14); box.Position = UDim2.fromOffset(12, 8)
        box.BackgroundColor3 = C_CARD; box.BorderSizePixel = 0
        box.Text = ""; box.TextColor3 = c(255, 255, 255)
        box.Font = SANS_B; box.TextSize = 9; box.AutoButtonColor = false; box.Parent = f
        Instance.new("UICorner", box).CornerRadius = UDim.new(0, 3)
        local bs = Instance.new("UIStroke"); bs.Color = C_LINE; bs.Parent = box
        api.head = { check = box, stroke = bs }
    end

    function api.switch(label, state, cb)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -16, 0, 20); btn.Position = UDim2.fromOffset(8, y)
        btn.BackgroundTransparency = 1; btn.Text = ""; btn.AutoButtonColor = false; btn.Parent = f

        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(1, -72, 0, 20); l.Position = UDim2.fromOffset(14, y)
        l.BackgroundTransparency = 1; l.Text = label; l.TextColor3 = C_TXT
        l.Font = SANS; l.TextSize = 11
        l.TextXAlignment = Enum.TextXAlignment.Left; l.Parent = f

        local pill = Instance.new("Frame")
        pill.Size = UDim2.fromOffset(32, 16); pill.Position = UDim2.new(1, -46, 0, y + 2)
        pill.BackgroundColor3 = state and C_RED or C_OFF
        pill.BorderSizePixel = 0; pill.Parent = f
        Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

        local knob = Instance.new("Frame")
        knob.Size = UDim2.fromOffset(12, 12); knob.Position = UDim2.fromOffset(state and 18 or 2, 2)
        knob.BackgroundColor3 = c(255, 255, 255); knob.BorderSizePixel = 0; knob.Parent = pill
        Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

        btn.MouseButton1Click:Connect(function() cb() end)
        y = y + 21
        return { pill = pill, knob = knob }
    end

    function api.slider(label, min, max, init, cb)
        local y0 = y
        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(1, -80, 0, 12); l.Position = UDim2.fromOffset(14, y0)
        l.BackgroundTransparency = 1; l.Text = label; l.TextColor3 = C_TXT
        l.Font = SANS; l.TextSize = 10
        l.TextXAlignment = Enum.TextXAlignment.Left; l.Parent = f

        local val = Instance.new("TextLabel")
        val.Size = UDim2.fromOffset(50, 12); val.Position = UDim2.new(1, -64, 0, y0)
        val.BackgroundTransparency = 1; val.TextColor3 = C_MUT
        val.Font = SANS_MED; val.TextSize = 10
        val.TextXAlignment = Enum.TextXAlignment.Right; val.Parent = f

        local tr = Instance.new("Frame")
        tr.Size = UDim2.new(1, -28, 0, 4); tr.Position = UDim2.fromOffset(14, y0 + 15)
        tr.BackgroundColor3 = C_OFF; tr.BorderSizePixel = 0; tr.Parent = f
        Instance.new("UICorner", tr).CornerRadius = UDim.new(1, 0)

        local fl = Instance.new("Frame")
        fl.BorderSizePixel = 0; fl.BackgroundColor3 = C_RED; fl.Parent = tr
        Instance.new("UICorner", fl).CornerRadius = UDim.new(1, 0)

        local dot = Instance.new("Frame")
        dot.Size = UDim2.fromOffset(9, 9); dot.AnchorPoint = Vector2.new(0.5, 0.5)
        dot.Position = UDim2.new(0, 0, 0.5, 0)
        dot.BackgroundColor3 = c(255, 255, 255); dot.BorderSizePixel = 0; dot.Parent = tr
        Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

        local function set(v)
            local n = math.clamp(math.floor(v + 0.5), min, max)
            local a = (n - min) / math.max(max - min, 1)
            fl.Size = UDim2.new(a, 0, 1, 0)
            dot.Position = UDim2.new(a, 0, 0.5, 0)
            val.Text = tostring(n)
            cb(n)
        end

        local drag = false
        tr.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                drag = true
                local rel = math.clamp((i.Position.X - tr.AbsolutePosition.X) / math.max(tr.AbsoluteSize.X, 1), 0, 1)
                set(min + rel * (max - min))
            end
        end)
        UIS.InputChanged:Connect(function(i)
            if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                local rel = math.clamp((i.Position.X - tr.AbsolutePosition.X) / math.max(tr.AbsoluteSize.X, 1), 0, 1)
                set(min + rel * (max - min))
            end
        end)
        UIS.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                drag = false
            end
        end)

        set(init)
        y = y0 + 26
        return set
    end

    function api.input(ph, val)
        local box = Instance.new("TextBox")
        box.Size = UDim2.new(1, -28, 0, 20); box.Position = UDim2.fromOffset(14, y)
        box.BackgroundColor3 = c(15, 15, 18); box.BorderSizePixel = 0
        box.TextColor3 = C_TXT; box.Font = SANS; box.TextSize = 10
        box.TextXAlignment = Enum.TextXAlignment.Left; box.ClearTextOnFocus = false
        box.PlaceholderText = ph; box.PlaceholderColor3 = c(88, 88, 98)
        box.Text = val or ""; box.Parent = f
        local p = Instance.new("UIPadding"); p.PaddingLeft = UDim.new(0, 8); p.Parent = box
        Instance.new("UICorner", box).CornerRadius = UDim.new(0, 5)
        local s = Instance.new("UIStroke"); s.Color = C_LINE; s.Thickness = 1; s.Parent = box
        y = y + 24
        return box
    end

    function api.chips(list, cb)
        local w = math.floor((304 - (#list - 1) * 6) / #list)
        for i, txt in ipairs(list) do
            local b = Instance.new("TextButton")
            b.Size = UDim2.fromOffset(w, 19); b.Position = UDim2.fromOffset(14 + (i - 1) * (w + 6), y)
            b.BackgroundColor3 = c(34, 34, 40); b.BorderSizePixel = 0
            b.Text = txt; b.TextColor3 = C_MUT; b.Font = SANS_MED; b.TextSize = 9
            b.AutoButtonColor = false; b.Parent = f
            Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4)
            local s = Instance.new("UIStroke"); s.Color = C_LINE; s.Thickness = 1; s.Parent = b
            b.MouseButton1Click:Connect(function() cb(i, txt, b, s) end)
        end
        y = y + 23
    end

    function api.button(txt, cb, col, txtcol)
        local b = uiBtn(f, txt, 14, y, 304, 20, cb, col or c(34, 34, 40), txtcol or C_TXT)
        b.TextXAlignment = Enum.TextXAlignment.Center
        y = y + 23
        return b
    end

    function api.hint(txt)
        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(1, -28, 0, 24); l.Position = UDim2.fromOffset(14, y)
        l.BackgroundTransparency = 1; l.Font = SANS
        l.TextSize = 9; l.TextWrapped = true
        l.TextColor3 = C_MUT
        l.TextXAlignment = Enum.TextXAlignment.Left; l.TextYAlignment = Enum.TextYAlignment.Top
        l.Text = txt; l.Parent = f
        y = y + 26
        return l
    end

    function api.line(txt, col)
        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(1, -28, 0, 14); l.Position = UDim2.fromOffset(14, y)
        l.BackgroundTransparency = 1; l.Font = Enum.Font.Code
        l.TextSize = 10; l.TextXAlignment = Enum.TextXAlignment.Left
        l.TextColor3 = col or C_MUT; l.Text = txt; l.Parent = f
        y = y + 15
        return l
    end

    function api.body(h) local yy = y; y = y + h; return yy end

    function api.close()
        f.Size = UDim2.fromOffset(328, y + 8)
        cardY = cardY + y + 8 + 8
    end

    return api
end

function uiNote(txt, col)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 12); l.AutomaticSize = Enum.AutomaticSize.Y
    l.BackgroundTransparency = 1; l.Font = SANS
    l.TextSize = 9; l.TextWrapped = true; l.Text = tostring(txt)
    l.TextXAlignment = Enum.TextXAlignment.Left; l.TextYAlignment = Enum.TextYAlignment.Top
    l.TextColor3 = col or C_MUT; l.Parent = G.noteHold
    local h = 0
    for _, ch in ipairs(G.noteHold:GetChildren()) do
        if ch:IsA("TextLabel") then h = h + ch.AbsoluteSize.Y + 2 end
    end
    G.noteHold.CanvasSize = UDim2.new(0, 0, 0, h + 4)
end

function uiPage(p)
    G.examPage.Visible = (p == "exam")
    G.tools.Visible = (p == "tools")
    G.tabExam.TextColor3 = (p == "exam") and C_RED or C_MUT
    G.tabTools.TextColor3 = (p == "tools") and C_RED or C_MUT
end

-- ================= BUILD PANEL =================
function buildPanel()
    for _, nm in ipairs({"DCEspAll100", "DCEspAll100Marks"}) do
        local o = ((gethui and gethui()) or LP:WaitForChild("PlayerGui")):FindFirstChild(nm)
        if o then pcall(function() o:Destroy() end) end
    end
    local oH = workspace:FindFirstChild("DCEspHolder")
    if oH then pcall(function() oH:Destroy() end) end

    local parent = (gethui and gethui()) or LP:WaitForChild("PlayerGui")

    G.ov = Instance.new("ScreenGui")
    G.ov.Name = "DCEspAll100"; G.ov.ResetOnSpawn = false; G.ov.DisplayOrder = 996
    G.ov.IgnoreGuiInset = true; G.ov.Parent = parent

    G.espGui = Instance.new("ScreenGui")
    G.espGui.Name = "DCEspAll100Marks"; G.espGui.ResetOnSpawn = false; G.espGui.DisplayOrder = 995
    G.espGui.IgnoreGuiInset = true; G.espGui.Parent = parent

    G.board = Instance.new("Frame")
    G.board.Size = UDim2.fromScale(1, 1); G.board.BackgroundTransparency = 1
    G.board.Active = false; G.board.Parent = G.espGui

    G.panel = Instance.new("Frame")
    G.panel.Size = UDim2.fromOffset(344, 640)
    G.panel.Position = UDim2.fromOffset(16, 34)
    G.panel.BackgroundColor3 = C_PANEL
    G.panel.BorderSizePixel = 0
    G.panel.Active = true; G.panel.Draggable = true; G.panel.Parent = G.ov
    Instance.new("UICorner", G.panel).CornerRadius = UDim.new(0, 9)
    local pst = Instance.new("UIStroke"); pst.Color = C_LINE; pst.Thickness = 1; pst.Parent = G.panel

    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 44)
    header.BackgroundColor3 = C_HEAD
    header.BorderSizePixel = 0
    header.Parent = G.panel
    Instance.new("UICorner", header).CornerRadius = UDim.new(0, 9)
    local hmask = Instance.new("Frame")
    hmask.Size = UDim2.new(1, 0, 0, 14); hmask.Position = UDim2.new(0, 0, 1, -14)
    hmask.BackgroundColor3 = C_HEAD; hmask.BorderSizePixel = 0; hmask.Parent = header

    local ttlA = Instance.new("TextLabel")
    ttlA.Size = UDim2.fromOffset(90, 18); ttlA.Position = UDim2.fromOffset(12, 6)
    ttlA.BackgroundTransparency = 1; ttlA.Text = "DOMINION"
    ttlA.TextColor3 = C_TXT; ttlA.Font = SANS_B
    ttlA.TextSize = 13; ttlA.TextXAlignment = Enum.TextXAlignment.Left; ttlA.Parent = header

    local ttlB = Instance.new("TextLabel")
    ttlB.Size = UDim2.fromOffset(70, 18); ttlB.Position = UDim2.fromOffset(84, 6)
    ttlB.BackgroundTransparency = 1; ttlB.Text = "PANEL"
    ttlB.TextColor3 = C_RED; ttlB.Font = SANS_B
    ttlB.TextSize = 13; ttlB.TextXAlignment = Enum.TextXAlignment.Left; ttlB.Parent = header

    local sub = Instance.new("TextLabel")
    sub.Size = UDim2.fromOffset(180, 12); sub.Position = UDim2.fromOffset(12, 24)
    sub.BackgroundTransparency = 1; sub.Text = "K = tago / buhay sa panel"
    sub.TextColor3 = C_MUT; sub.Font = SANS
    sub.TextSize = 9; sub.TextXAlignment = Enum.TextXAlignment.Left; sub.Parent = header

    for i, ic in ipairs({"☰", "◉", "◑", "◇", "⚙"}) do
        local box = Instance.new("Frame")
        box.Size = UDim2.fromOffset(20, 20)
        box.Position = UDim2.fromOffset(146 + (i - 1) * 26, 12)
        box.BackgroundColor3 = (i == 2) and C_RED_D or C_CARD
        box.BackgroundTransparency = (i == 2) and 0 or 0.35
        box.BorderSizePixel = 0; box.Parent = header
        Instance.new("UICorner", box).CornerRadius = UDim.new(0, 4)
        if i == 2 then
            local s = Instance.new("UIStroke"); s.Color = C_RED; s.Thickness = 1; s.Parent = box
        end
        local g = Instance.new("TextLabel")
        g.Size = UDim2.fromScale(1, 1); g.BackgroundTransparency = 1
        g.Text = ic; g.Font = SANS; g.TextSize = 11
        g.TextColor3 = (i == 2) and C_RED or C_MUT; g.Parent = box
    end

    local tabBar = Instance.new("Frame")
    tabBar.Size = UDim2.new(1, 0, 0, 20); tabBar.Position = UDim2.fromOffset(0, 44)
    tabBar.BackgroundColor3 = C_PANEL; tabBar.BorderSizePixel = 0; tabBar.Parent = G.panel

    local tabBarLine = Instance.new("Frame")
    tabBarLine.Size = UDim2.new(1, 0, 0, 1); tabBarLine.Position = UDim2.new(0, 0, 1, -1)
    tabBarLine.BackgroundColor3 = C_LINE; tabBarLine.BorderSizePixel = 0; tabBarLine.Parent = tabBar

    local secLbl = Instance.new("TextLabel")
    secLbl.Size = UDim2.fromOffset(100, 20); secLbl.Position = UDim2.fromOffset(12, 0)
    secLbl.BackgroundTransparency = 1; secLbl.Text = "GENERAL"
    secLbl.TextColor3 = C_MUT; secLbl.Font = SANS
    secLbl.TextSize = 9; secLbl.TextXAlignment = Enum.TextXAlignment.Left; secLbl.Parent = tabBar

    G.tabExam = Instance.new("TextButton")
    G.tabExam.Size = UDim2.fromOffset(46, 20); G.tabExam.Position = UDim2.new(1, -116, 0, 0)
    G.tabExam.BackgroundTransparency = 1; G.tabExam.BorderSizePixel = 0
    G.tabExam.Text = "EXAM"; G.tabExam.TextColor3 = C_RED; G.tabExam.Font = SANS_B
    G.tabExam.TextSize = 9; G.tabExam.AutoButtonColor = false; G.tabExam.Parent = tabBar

    local sep = Instance.new("TextLabel")
    sep.Size = UDim2.fromOffset(12, 20); sep.Position = UDim2.new(1, -70, 0, 0)
    sep.BackgroundTransparency = 1; sep.Text = "|"
    sep.TextColor3 = C_LINE; sep.Font = SANS; sep.TextSize = 9; sep.Parent = tabBar

    G.tabTools = Instance.new("TextButton")
    G.tabTools.Size = UDim2.fromOffset(56, 20); G.tabTools.Position = UDim2.new(1, -58, 0, 0)
    G.tabTools.BackgroundTransparency = 1; G.tabTools.BorderSizePixel = 0
    G.tabTools.Text = "TOOLS"; G.tabTools.TextColor3 = C_MUT; G.tabTools.Font = SANS_B
    G.tabTools.TextSize = 9; G.tabTools.AutoButtonColor = false; G.tabTools.Parent = tabBar

    G.examPage = Instance.new("Frame")
    G.examPage.Size = UDim2.new(1, 0, 1, -86); G.examPage.Position = UDim2.fromOffset(0, 64)
    G.examPage.BackgroundTransparency = 1; G.examPage.Parent = G.panel

    G.tools = Instance.new("ScrollingFrame")
    G.tools.Size = UDim2.new(1, 0, 1, -86); G.tools.Position = UDim2.fromOffset(0, 64)
    G.tools.BackgroundTransparency = 1; G.tools.BorderSizePixel = 0
    G.tools.ScrollBarThickness = 4; G.tools.ScrollBarImageColor3 = C_LINE
    G.tools.CanvasSize = UDim2.new(0, 0, 0, 1400)
    G.tools.Visible = false; G.tools.Parent = G.panel

    local footer = Instance.new("Frame")
    footer.Size = UDim2.new(1, 0, 0, 22); footer.Position = UDim2.new(0, 0, 1, -22)
    footer.BackgroundColor3 = C_HEAD; footer.BorderSizePixel = 0; footer.Parent = G.panel
    Instance.new("UICorner", footer).CornerRadius = UDim.new(0, 9)
    local fmask = Instance.new("Frame")
    fmask.Size = UDim2.new(1, 0, 0, 12); fmask.Position = UDim2.fromOffset(0, 0)
    fmask.BackgroundColor3 = C_HEAD; fmask.BorderSizePixel = 0; fmask.Parent = footer

    local fby = Instance.new("TextLabel")
    fby.Size = UDim2.fromOffset(160, 22); fby.Position = UDim2.fromOffset(12, 0)
    fby.BackgroundTransparency = 1; fby.Text = "BY DOMINION RP"
    fby.TextColor3 = C_MUT; fby.Font = SANS_B; fby.TextSize = 8
    fby.TextXAlignment = Enum.TextXAlignment.Left; fby.Parent = footer

    local fver = Instance.new("TextLabel")
    fver.Size = UDim2.fromOffset(60, 22); fver.Position = UDim2.new(1, -72, 0, 0)
    fver.BackgroundTransparency = 1; fver.Text = "v2.7"
    fver.TextColor3 = C_RED; fver.Font = SANS_B; fver.TextSize = 8
    fver.TextXAlignment = Enum.TextXAlignment.Right; fver.Parent = footer

    G.tabExam.MouseButton1Click:Connect(function() uiPage("exam") end)
    G.tabTools.MouseButton1Click:Connect(function() uiPage("tools") end)

    -- EXAM PAGE
    local exCard = Instance.new("Frame")
    exCard.Size = UDim2.new(1, -20, 0, 64); exCard.Position = UDim2.fromOffset(10, 8)
    exCard.BackgroundColor3 = C_CARD; exCard.BorderSizePixel = 0; exCard.Parent = G.examPage
    Instance.new("UICorner", exCard).CornerRadius = UDim.new(0, 7)
    local exBar = Instance.new("Frame")
    exBar.Size = UDim2.fromOffset(3, 44); exBar.Position = UDim2.fromOffset(0, 10)
    exBar.BackgroundColor3 = C_RED; exBar.BorderSizePixel = 0; exBar.Parent = exCard
    Instance.new("UICorner", exBar).CornerRadius = UDim.new(0, 2)

    G.exQ = Instance.new("TextLabel")
    G.exQ.Size = UDim2.new(1, -24, 1, -16); G.exQ.Position = UDim2.fromOffset(14, 8)
    G.exQ.BackgroundTransparency = 1
    G.exQ.Font = SANS; G.exQ.TextSize = 11; G.exQ.TextWrapped = true
    G.exQ.TextXAlignment = Enum.TextXAlignment.Left; G.exQ.TextYAlignment = Enum.TextYAlignment.Top
    G.exQ.TextColor3 = C_TXT; G.exQ.Text = "Q: -"; G.exQ.Parent = exCard

    G.pick = {}
    for i = 1, 4 do
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, -20, 0, 30)
        b.Position = UDim2.fromOffset(10, 80 + (i - 1) * 34)
        b.BackgroundColor3 = C_CARD; b.BorderSizePixel = 0
        b.Font = SANS; b.TextSize = 10; b.TextWrapped = true
        b.TextXAlignment = Enum.TextXAlignment.Left
        b.TextColor3 = c(198, 208, 220); b.Text = LET[i] .. ") -"
        b.AutoButtonColor = false
        local p = Instance.new("UIPadding"); p.PaddingLeft = UDim.new(0, 28); p.Parent = b
        b.Parent = G.examPage
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
        local s = Instance.new("UIStroke"); s.Color = C_LINE; s.Thickness = 1; s.Parent = b

        local badge = Instance.new("TextLabel")
        badge.Size = UDim2.fromOffset(16, 16); badge.Position = UDim2.fromOffset(7, 7)
        badge.BackgroundColor3 = C_OFF; badge.BorderSizePixel = 0
        badge.Text = LET[i]; badge.Font = SANS_B; badge.TextSize = 9
        badge.TextColor3 = c(190, 195, 205); badge.Parent = b
        Instance.new("UICorner", badge).CornerRadius = UDim.new(0, 3)

        b.MouseButton1Click:Connect(function() onPick(i, false) end)
        G.pick[i] = b
    end

    G.exInfo = Instance.new("TextLabel")
    G.exInfo.Size = UDim2.new(1, -20, 0, 14); G.exInfo.Position = UDim2.fromOffset(10, 218)
    G.exInfo.BackgroundTransparency = 1; G.exInfo.Font = SANS
    G.exInfo.TextSize = 9; G.exInfo.TextXAlignment = Enum.TextXAlignment.Left
    G.exInfo.TextColor3 = c(240, 150, 130); G.exInfo.Text = "-"; G.exInfo.Parent = G.examPage

    G.autoBtn = uiBtn(G.examPage, "AUTO ON", 10, 236, 78, 22, function() end, C_RED_D, C_TXT)
    G.logBtn  = uiBtn(G.examPage, "TALA ON", 92, 236, 74, 22, function() end, C_RED_D, C_TXT)
    uiBtn(G.examPage, "KOPYA", 170, 236, 70, 22, function() exCopy() end)
    uiBtn(G.examPage, "LIMPYO", 244, 236, 78, 22, function()
        table.clear(learned); exPend = nil; exRebuild(); lastMsg = "gilimpyohan"
    end)

    G.autoBtn.MouseButton1Click:Connect(function()
        autoOn = not autoOn
        autoQ = ""
        G.autoBtn.Text = autoOn and "AUTO ON" or "AUTO OFF"
        G.autoBtn.BackgroundColor3 = autoOn and C_RED_D or C_OFF
    end)

    G.logBtn.MouseButton1Click:Connect(function()
        logging = not logging
        G.logBtn.Text = logging and "TALA ON" or "TALA OFF"
        G.logBtn.BackgroundColor3 = logging and C_RED_D or C_OFF
    end)

    local exListTitle = Instance.new("TextLabel")
    exListTitle.Size = UDim2.new(1, -20, 0, 12); exListTitle.Position = UDim2.fromOffset(10, 266)
    exListTitle.BackgroundTransparency = 1; exListTitle.Font = SANS_B
    exListTitle.TextSize = 9; exListTitle.TextXAlignment = Enum.TextXAlignment.Left
    exListTitle.TextColor3 = C_RED; exListTitle.Text = "HUSTO (bag-ong natun-an)"
    exListTitle.Parent = G.examPage

    G.exListFrame = Instance.new("ScrollingFrame")
    G.exListFrame.Size = UDim2.new(1, -20, 0, 176); G.exListFrame.Position = UDim2.fromOffset(10, 280)
    G.exListFrame.BackgroundColor3 = C_CARD; G.exListFrame.BorderSizePixel = 0
    G.exListFrame.ScrollBarThickness = 4; G.exListFrame.CanvasSize = UDim2.new(0, 0, 0, 176)
    G.exListFrame.Parent = G.examPage
    Instance.new("UICorner", G.exListFrame).CornerRadius = UDim.new(0, 6)

    G.exHold = Instance.new("Frame")
    G.exHold.Size = UDim2.new(1, -10, 0, 0); G.exHold.BackgroundTransparency = 1; G.exHold.Parent = G.exListFrame
    G.exLay = Instance.new("UIListLayout"); G.exLay.Parent = G.exHold

    local exTip = Instance.new("TextLabel")
    exTip.Size = UDim2.new(1, -20, 0, 26); exTip.Position = UDim2.fromOffset(10, 462)
    exTip.BackgroundTransparency = 1; exTip.Font = SANS
    exTip.TextSize = 9; exTip.TextWrapped = true
    exTip.TextXAlignment = Enum.TextXAlignment.Left; exTip.TextColor3 = C_MUT
    exTip.Text = "mo-auto kung naa sa bank. kung wala, maghulat nga motubag ka."
    exTip.Parent = G.examPage

    G.copyFrame = Instance.new("Frame")
    G.copyFrame.Size = UDim2.new(1, -16, 0, 300); G.copyFrame.Position = UDim2.fromOffset(8, 40)
    G.copyFrame.BackgroundColor3 = C_CARD; G.copyFrame.BorderSizePixel = 0
    G.copyFrame.Visible = false; G.copyFrame.Parent = G.examPage
    Instance.new("UICorner", G.copyFrame).CornerRadius = UDim.new(0, 7)
    local exCopyStroke = Instance.new("UIStroke"); exCopyStroke.Color = C_LINE; exCopyStroke.Parent = G.copyFrame

    G.copyBox = Instance.new("TextBox")
    G.copyBox.Size = UDim2.new(1, -10, 1, -34); G.copyBox.Position = UDim2.fromOffset(5, 5)
    G.copyBox.BackgroundTransparency = 1; G.copyBox.Font = Enum.Font.Code
    G.copyBox.TextSize = 10; G.copyBox.TextWrapped = true
    G.copyBox.TextXAlignment = Enum.TextXAlignment.Left; G.copyBox.TextYAlignment = Enum.TextYAlignment.Top
    G.copyBox.MultiLine = true; G.copyBox.ClearTextOnFocus = false
    G.copyBox.TextColor3 = c(190, 225, 195); G.copyBox.Text = ""; G.copyBox.Parent = G.copyFrame

    uiBtn(G.copyFrame, "BALIK", 5, 268, 90, 24, function()
        G.copyFrame.Visible = false
    end)

    -- TOOLS PAGE
    G.noteHold = Instance.new("ScrollingFrame")
    G.noteHold.BackgroundTransparency = 1; G.noteHold.BorderSizePixel = 0
    G.noteHold.Size = UDim2.new(1, -20, 0, 56); G.noteHold.CanvasSize = UDim2.new(0, 0, 0, 0)
    G.noteHold.ScrollBarThickness = 3; G.noteHold.Parent = G.tools
    G.noteLay = Instance.new("UIListLayout"); G.noteLay.Parent = G.noteHold

    local espCard = uiCard("PLAYER ASSISTANCE", true)
    G.espHead = espCard.head
    G.espRow = espCard.switch("Enabled", on, function() setEsp(not on) end)
    G.espHead.check.MouseButton1Click:Connect(function() setEsp(not on) end)

    espCard.slider("Range (kung OFF ang TANAN)", 100, 20000, range, function(v) range = v; saveCfg() end)
    espCard.slider("Ihap sa chams (max 30)", 1, 30, maxShow, function(v) maxShow = v; saveCfg() end)
    G.allBtn = espCard.switch("Tanan bisan unsa ka layo", allRange, function()
        allRange = not allRange
        uiSetToggle(G.allBtn, "", allRange)
        saveCfg()
    end)
    espCard.hint("Chams: 30 lang ang tugotan sa engine. Ang tanan makita sa marker + gilay-on. Patay = (x) ug gray.")
    espCard.close()

    local aimCard = uiCard("AIMBOT + BIG HEAD", true)
    G.aimHeadCard = aimCard.head
    G.aimBtn = aimCard.switch("Armado  [F]  (MOUSE2 = lock)", aimOn, function() toggleAim() end)
    G.aimHeadCard.check.MouseButton1Click:Connect(function() toggleAim() end)
    aimCard.slider("Big head gidak-on", 4, 40, aimHead, function(v) aimHead = v; saveCfg() end)
    aimCard.slider("Lock FOV (px sa screen)", 30, 600, aimFov, function(v) aimFov = v; saveCfg() end)
    G.aimStat = aimCard.line("aim: OFF  bighead: OFF")
    aimCard.hint("F = arm/disarm. Wala nag-lock = buhi tanan ang burot. Nag-hold sa MOUSE2 = ang target ra ang burot ug mo-lock sa ulo duol sa cursor.")
    aimCard.close()

    local admCard = uiCard("ADMIN DETECT", true)
    G.admHead = admCard.head
    G.admBtn = admCard.switch("Enabled", admOn, function() toggleAdm() end)
    G.admHead.check.MouseButton1Click:Connect(function() toggleAdm() end)

    G.addBox = admCard.input("ngalan (o daghan: a,b,c)")

    G.listF = Instance.new("ScrollingFrame")
    G.listF.Size = UDim2.new(1, -28, 0, 70); G.listF.Position = UDim2.fromOffset(14, admCard.body(74))
    G.listF.BackgroundColor3 = c(15, 15, 18); G.listF.BorderSizePixel = 0
    G.listF.CanvasSize = UDim2.new(0, 0, 0, 0); G.listF.ScrollBarThickness = 3
    G.listF.Parent = G.tools

    G.cnt = admCard.line("0 ka ngalan", c(160, 200, 160))
    G.grpBox = admCard.input("Group ID", groupId > 0 and tostring(groupId) or "")
    G.rankBox = admCard.input("Min rank", minRank > 1 and tostring(minRank) or "")
    admCard.hint("Auto-save ang tanan. Timailhan ra ang detect, dili 100% (client-side).")
    admCard.close()

    local camCard = uiCard("FREECAM / INVIS")
    G.invisBtn = camCard.switch("Invis + view cam  [V]", false, function()
        if invis then setInvis(false) else setInvis(true) end
    end)
    local spdSet = camCard.slider("Lakaw / cam speed (Shift = x3)", 5, 600, camSpeed, function(v) camSpeed = v; saveCfg() end)
    camCard.chips({ "SAKTO", "DAGAN", "BALA" }, function(i)
        spdSet(({ 16, 55, 180 })[i])
    end)
    camCard.slider("Mouse sens", 1, 30, math.floor(sens * 1000), function(v) sens = v / 1000; saveCfg() end)
    camCard.slider("Fade ms (0 = walay fade)", 0, 800, math.floor(fadeDur * 1000), function(v) fadeDur = v / 1000; saveCfg() end)
    camCard.slider("Mapa gitas-on", 60, 1200, mapH, function(v) mapH = v; saveCfg() end)
    G.mapBtn = camCard.switch("Tanan mapa  [M]", mapView, function()
        if not invis then uiNote("Pindota una ang V (INVIS) usa ang TANAN MAPA.") return end
        setMapView(not mapView)
    end)
    G.clrBtn = camCard.switch("Klaro / bunta", clr, function() clearLight(not clr) end)
    G.underBtn = camCard.switch("Lakaw sa ilalom (tago)  [Q]", under, function() setUnder(not under) end)
    G.noclipBtn = camCard.switch("No clip  [N]", noclip, function() setNoclip(not noclip) end)
    G.fixBtn = camCard.switch("AYO SA LAWAS (kung burot)  [G]", false, function() fixBody() end)
    camCard.close()

    local detCard = uiCard("DETECT / AUDIO")
    G.audBtn = detCard.switch("Tingog max", audible, function()
        audible = not audible
        uiSetToggle(G.audBtn, "", audible)
        saveCfg()
    end)
    G.silBtn = detCard.switch("Silent tikang (way tunob)", silent, function()
        silent = not silent
        uiSetToggle(G.silBtn, "", silent)
        local ch = LP.Character
        local h = ch and ch:FindFirstChildOfClass("Humanoid")
        if silent then
            muteSteps(true)
            if h and under then pcall(function() h:ChangeState(Enum.HumanoidStateType.Physics) end) end
        else
            muteSteps(false)
            if h and under then pcall(function() h:ChangeState(Enum.HumanoidStateType.Running) end) end
        end
        saveCfg()
    end)
    detCard.slider("Kailadmon sa ilalom (fixed)", 2, 20, voiceDepth, function(v) voiceDepth = v; saveCfg() end)
    G.logoBtn = detCard.switch("Patay logo", logoOn, function() setLogo(not logoOn) end)
    detCard.button("SCAN LOGO", function() scanLogos() end, c(34, 34, 40), C_MUT)
    G.depLbl = detCard.line("hook: wala pa")
    G.hidLbl = detCard.line("tingog: -")
    detCard.close()

    local stealCard = uiCard("AUTO LUOT (patay)")
    G.stealBtn = stealCard.switch("Auto abli + kuha sa patay  [T]", false, function() setSteal(not stealAuto) end)
    stealCard.slider("Gilay-on sa pagpangita", 6, 60, lootDist, function(v) lootDist = v; saveCfg() end)
    stealCard.button("KUHA TANAN KARON", function() loot() end, C_RED_D, C_TXT)
    G.stealLbl = stealCard.line("kuha: 0", c(160, 200, 160))
    stealCard.hint("Mo-pangita siyag patay duol, moabli sa inventory ug mokuha sa tanan. Wala nay /steal.")
    stealCard.close()

    G.noteHold.Position = UDim2.fromOffset(10, cardY)
    G.tools.CanvasSize = UDim2.new(0, 0, 0, cardY + 70)

    G.plusBtn = Instance.new("TextButton")
    G.plusBtn.Size = UDim2.new(1, -28, 0, 20)
    G.plusBtn.BackgroundColor3 = C_RED_D; G.plusBtn.BorderSizePixel = 0
    G.plusBtn.Text = "+ ADD NGALAN"; G.plusBtn.TextColor3 = C_TXT
    G.plusBtn.Font = SANS_MED; G.plusBtn.TextSize = 9; G.plusBtn.AutoButtonColor = false
    G.plusBtn.Parent = G.tools
    Instance.new("UICorner", G.plusBtn).CornerRadius = UDim.new(0, 4)
    G.plusBtn.MouseButton1Click:Connect(function()
        local n = addNames(G.addBox.Text)
        if n > 0 then
            G.addBox.Text = ""
            uiNote(n .. " ka ngalan ang na-dugang.", c(160, 200, 160))
        end
    end)
    task.defer(function()
        G.plusBtn.Position = UDim2.new(0, 22, 0, G.addBox.AbsolutePosition.Y - G.tools.AbsolutePosition.Y + 24)
        G.listF.Position = UDim2.fromOffset(14, G.plusBtn.Position.Y.Offset + 24)
    end)

    G.addBox.FocusLost:Connect(function()
        local n = addNames(G.addBox.Text)
        if n > 0 then G.addBox.Text = "" end
    end)
    G.grpBox.FocusLost:Connect(function()
        groupId = tonumber(G.grpBox.Text) or 0
        table.clear(grpCache)
        saveCfg()
    end)
    G.rankBox.FocusLost:Connect(function()
        minRank = math.max(1, tonumber(G.rankBox.Text) or 1)
        table.clear(grpCache)
        saveCfg()
    end)

    if CFG.names and #CFG.names > 0 then addNames(CFG.names) else refreshList() end

    -- ESP markers
    local holder = Instance.new("Folder")
    holder.Name = "DCEspHolder"; holder.Parent = workspace
    G.holder = holder

    G.pool = {}
    for _ = 1, 30 do
        local hl = Instance.new("Highlight")
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.FillTransparency = 0.55
        hl.OutlineTransparency = 0
        hl.Enabled = false
        hl.Parent = holder
        G.pool[#G.pool + 1] = { hl = hl, char = nil }
    end

    G.marks = {}
    for _ = 1, 140 do
        local box = Instance.new("Frame")
        box.Size = UDim2.fromOffset(160, 34)
        box.AnchorPoint = Vector2.new(0.5, 0.5)
        box.BackgroundTransparency = 1; box.Visible = false
        box.Parent = G.board

        local dot = Instance.new("Frame")
        dot.Size = UDim2.fromOffset(9, 9)
        dot.AnchorPoint = Vector2.new(0.5, 0.5)
        dot.Position = UDim2.fromScale(0.5, 0.5)
        dot.BorderSizePixel = 0; dot.Rotation = 45
        dot.Parent = box

        local nm = Instance.new("TextLabel")
        nm.Size = UDim2.fromOffset(160, 15)
        nm.Position = UDim2.fromOffset(0, 19)
        nm.BackgroundTransparency = 1
        nm.Font = SANS_MED; nm.TextSize = 10
        nm.TextStrokeTransparency = 0
        nm.TextStrokeColor3 = Color3.new(0, 0, 0)
        nm.Parent = box

        G.marks[#G.marks + 1] = { box = box, dot = dot, name = nm }
    end

    uiPage("exam")
end

-- ================= ADMIN LIST =================
local PAT = { "admin", "staff", "owner", "moderat", "cmdr", "supervisor" }

function refreshList()
    for _, ch in ipairs(G.listF:GetChildren()) do
        if ch:IsA("TextLabel") or ch:IsA("TextButton") then ch:Destroy() end
    end
    G.cnt.Text = #admList .. " ka ngalan"
    G.cnt.TextColor3 = #admList > 0 and c(160, 200, 160) or C_MUT
    G.listF.CanvasSize = UDim2.new(0, 0, 0, math.max(#admList * 16 + 4, 70))

    for i, name in ipairs(admList) do
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.fromOffset(270, 16); lbl.Position = UDim2.fromOffset(4, (i - 1) * 16)
        lbl.BackgroundTransparency = 1; lbl.Text = i .. ". " .. name
        lbl.TextColor3 = c(232, 224, 208); lbl.Font = Enum.Font.Code
        lbl.TextSize = 9; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Parent = G.listF

        local del = Instance.new("TextButton")
        del.Size = UDim2.fromOffset(34, 14); del.Position = UDim2.fromOffset(276, (i - 1) * 16)
        del.BackgroundColor3 = c(48, 20, 24); del.BorderSizePixel = 0
        del.Text = "X"; del.TextColor3 = c(255, 170, 170)
        del.Font = SANS_B; del.TextSize = 8; del.AutoButtonColor = false; del.Parent = G.listF
        del.MouseButton1Click:Connect(function()
            table.remove(admList, i)
            admNames = {}
            for _, n in ipairs(admList) do admNames[string.lower(n)] = true end
            refreshList()
            saveCfg()
        end)
    end
end

function addNames(text)
    local added = 0
    for part in string.gmatch(tostring(text), "[^,%s]+") do
        local low = string.lower(part)
        if #low > 1 and not admNames[low] then
            admNames[low] = true
            admList[#admList + 1] = part
            added = added + 1
        end
    end
    if added > 0 then
        refreshList()
        saveCfg()
    end
    return added
end

-- ================= AUTO LUOT =================
local SKIPNAME = {
    UIListLayout = true, UIGridLayout = true, UIPadding = true,
    UICorner = true, UIStroke = true, UIAspectRatioConstraint = true,
    UISizeConstraint = true, UIPageLayout = true,
}

function stealRemote()
    if FN and FN.Parent then return FN end
    local ok, r = pcall(function()
        return RS:WaitForChild("Network", 10):WaitForChild("Functions", 10)
            :WaitForChild("TransferItem", 10)
    end)
    FN = (ok and r) or nil
    return FN
end

function invGui()
    local g = LP:FindFirstChild("PlayerGui")
    local m = g and g:FindFirstChild("Menu")
    local cc = m and m:FindFirstChild("Container")
    return cc and cc:FindFirstChild("Inventory")
end

function rightFrame()
    local i = invGui()
    if not i or not i.Visible then return nil end
    local r = i:FindFirstChild("Right")
    if not r or not r.Visible then return nil end
    return r
end

function idOf(obj)
    if obj:IsA("GuiButton") then
        local n = obj.Name
        if n ~= "" and n ~= "Button" and n ~= "Proceed" then return n end
        local p = obj.Parent
        return p and p.Name or n
    end
    return obj.Name
end

function slotList(r)
    local out = {}
    for _, ch in ipairs(r:GetChildren()) do
        if not SKIPNAME[ch.ClassName] then
            local b = ch
            if not ch:IsA("GuiButton") then b = ch:FindFirstChildWhichIsA("GuiButton") end
            if b then out[#out + 1] = b end
        end
    end
    return out
end

function stillThere(r, id)
    for _, ch in ipairs(r:GetChildren()) do
        if ch.Name == id then return true end
        local b = ch:FindFirstChildWhichIsA("GuiButton")
        if b and b.Name == id then return true end
    end
    return false
end

function pushItem(id)
    local fn = stealRemote()
    if not fn then return false end
    local o1, r1 = pcall(function() return fn:InvokeServer("Left", nil, id, 1, nil, false, false) end)
    if o1 and r1 then return true end
    local o2, r2 = pcall(function() return fn:InvokeServer("Right", nil, id, 1, nil, false, false) end)
    return (o2 and r2 == true)
end

function nearestCorpse(maxDist)
    local ch = LP.Character
    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    local best, bd = nil, maxDist or lootDist
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            local h = p.Character:FindFirstChildOfClass("Humanoid")
            local r = p.Character:FindFirstChild("HumanoidRootPart")
            if h and r and (h.Health <= 0 or h:GetState() == Enum.HumanoidStateType.Dead) then
                local d = (r.Position - hrp.Position).Magnitude
                if d < bd then best, bd = p.Character, d end
            end
        end
    end
    return best
end

function tryOpen()
    local target = nearestCorpse(lootDist)
    if not target then return false end

    for _, d in ipairs(target:GetDescendants()) do
        if d:IsA("ProximityPrompt") then
            pcall(function() fireproximityprompt(d) end)
            return true
        end
    end

    for _, d in ipairs(target:GetDescendants()) do
        if d:IsA("ClickDetector") then
            pcall(function() fireclickdetector(d) end)
            return true
        end
    end

    local net = RS:FindFirstChild("Network")
    local fns = net and net:FindFirstChild("Functions")
    if fns then
        for _, nm in ipairs({ "OpenInventory", "Open", "OpenCorpse", "Interact", "Loot", "Steal" }) do
            local rf = fns:FindFirstChild(nm, true)
            if rf and rf:IsA("RemoteFunction") then
                if pcall(function() return rf:InvokeServer(target) end) then return true end
            end
        end
    end

    for _, d in ipairs(RS:GetDescendants()) do
        if d:IsA("RemoteFunction") and string.find(string.lower(d.Name), "open") then
            if pcall(function() return d:InvokeServer(target) end) then return true end
        end
    end

    return false
end

function loot()
    if stealBusy then return end
    stealBusy = true

    local guard = 0
    while not rightFrame() and guard < 20 do
        guard = guard + 1
        if not tryOpen() then break end
        task.wait(0.15)
    end

    if not rightFrame() then
        if G.stealLbl then G.stealLbl.Text = "wala koy makita nga patay duol" end
        stealBusy = false
        return
    end

    local fails = 0
    while true do
        local r = rightFrame()
        if not r then break end
        local items = slotList(r)
        if #items == 0 then break end

        for _, b in ipairs(items) do
            local id = idOf(b)
            if id and id ~= "" then
                local n = 0
                while n < 300 do
                    n = n + 1
                    if pushItem(id) then
                        fails = 0
                        stealTotal = stealTotal + 1
                        if G.stealLbl then G.stealLbl.Text = "kuha: " .. stealTotal end
                        task.wait(0.02)
                    else
                        fails = fails + 1
                        task.wait(0.03)
                        if fails >= 6 then break end
                    end
                    local rr = rightFrame()
                    if not rr or not stillThere(rr, id) then break end
                end
            end
        end

        if not stealAuto then break end
        task.wait(0.08)
    end

    stealBusy = false
end

function setSteal(state)
    stealAuto = state
    if G.stealBtn then uiSetToggle(G.stealBtn, "Auto abli + kuha sa patay  [T]", state) end
    if state then loot() end
end

function stealWatch()
    while G.ov.Parent do
        task.wait(0.15)
        if stealAuto and not stealBusy and (rightFrame() or nearestCorpse(lootDist)) then loot() end
    end
end

-- ================= ESP ENGINE =================
function releaseAll()
    for _, slot in ipairs(G.pool) do
        slot.hl.Enabled = false
        slot.hl.Adornee = nil
        slot.char = nil
    end
    for _, m in ipairs(G.marks) do m.box.Visible = false end
end

function paintEsp(v)
    uiSetToggle(G.espHead, "ESP", v)
    uiSetToggle(G.espRow, "Enabled", v)
end

function setEsp(state)
    on = state
    paintEsp(state)
    if not state then releaseAll() end
    saveCfg()
end

function charTag(p)
    local ch = p.Character
    if not ch then return nil end
    local h = ch:FindFirstChildOfClass("Humanoid")
    if h then
        local s = string.lower(h.DisplayName)
        for _, k in ipairs(PAT) do
            if string.find(s, k) then return "STAFF" end
        end
    end
    for _, d in ipairs(ch:GetDescendants()) do
        if d:IsA("BillboardGui") then
            for _, t in ipairs(d:GetDescendants()) do
                if t:IsA("TextLabel") then
                    local s = string.lower(t.Text)
                    for _, k in ipairs(PAT) do
                        if string.find(s, k) then return "STAFF" end
                    end
                end
            end
        end
    end
    return nil
end

function teamTag(p)
    local t = p.Team
    if not t then return nil end
    local s = string.lower(t.Name)
    if string.find(s, "owner") then return "OWNER" end
    for _, k in ipairs(PAT) do
        if string.find(s, k) then return "STAFF" end
    end
    return nil
end

function tagOf(p)
    if game.CreatorType == Enum.CreatorType.User and p.UserId == game.CreatorId then
        return "OWNER"
    end
    if admNames[string.lower(p.Name)] then return "ADMIN" end
    local t = teamTag(p)
    if t then return t end
    local g = grpCache[p.UserId]
    if g and g >= minRank then
        return g >= 200 and "OWNER" or "STAFF"
    end
    return charTag(p)
end

function toggleAdm()
    admOn = not admOn
    uiSetToggle(G.admBtn, "Enabled", admOn)
    uiSetToggle(G.admHead, "ADMIN", admOn)
    if not admOn then table.clear(admTag) end
    saveCfg()
end

function admScan()
    while true do
        task.wait(1.5)
        if admOn then
            table.clear(admTag)
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP then
                    local t = tagOf(p)
                    if t then admTag[p] = t end
                end
            end
        end
    end
end

function grpScan()
    while true do
        task.wait(8)
        if admOn and groupId > 0 then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP and grpCache[p.UserId] == nil then
                    local ok, rank = pcall(function()
                        return GRP:GetUserRankInGroupAsync(p.UserId, groupId)
                    end)
                    grpCache[p.UserId] = (ok and tonumber(rank)) or 0
                end
            end
        end
    end
end

function rayParams()
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances = { LP.Character, G.holder }
    return rp
end

function isObstacle(part)
    local n = part
    local k = 0
    while n and n ~= workspace and k < 6 do
        if n:IsA("Model") then
            if n:FindFirstChildWhichIsA("VehicleSeat", true) then return true end
            if n:FindFirstChildWhichIsA("Seat", true) then return true end
            if n:FindFirstChildWhichIsA("Humanoid", true) then return true end
        end
        n = n.Parent
        k = k + 1
    end
    return false
end

function sampleGround(x, refY, z, anchor)
    local ys, hits = {}, 0
    local startY = refY + (anchor and 2 or 8)
    local pts = { { 0, 0 }, { 2.5, 0 }, { -2.5, 0 }, { 0, 2.5 }, { 0, -2.5 } }
    for _, p in ipairs(pts) do
        local r = workspace:Raycast(Vector3.new(x + p[1], startY, z + p[2]), Vector3.new(0, -60, 0), rayParams())
        if r and r.Normal.Y > 0.85 then
            local part = r.Instance
            local wide = math.max(part.Size.X, part.Size.Z)
            if wide >= 4 and not isObstacle(part) then
                hits = hits + 1
                ys[#ys + 1] = r.Position.Y
            end
        end
    end
    if hits < 2 then return nil end
    table.sort(ys)
    return ys[math.max(1, math.floor(#ys * 0.25) + 1)]
end

function floorAt(x, refY, z)
    local r = workspace:Raycast(Vector3.new(x, refY + 1.5, z), Vector3.new(0, -8, 0), rayParams())
    if r then return r.Position.Y end
    return nil
end

function groundNear(x, fromY, z)
    local r = workspace:Raycast(Vector3.new(x, fromY, z), Vector3.new(0, -40, 0), rayParams())
    if r then return r.Position.Y end
    return nil
end

function surfaceUnder(x, y, z)
    local r = workspace:Raycast(Vector3.new(x, y + 2, z), Vector3.new(0, -30, 0), rayParams())
    if r then return r.Position.Y end
    r = workspace:Raycast(Vector3.new(x, y + 2, z), Vector3.new(0, -250, 0), rayParams())
    if r then return r.Position.Y end
    return nil
end

function bodyTop(ch, hrp)
    local top = hrp.Position.Y
    for _, d in ipairs(ch:GetDescendants()) do
        if d:IsA("BasePart") then
            local y = d.Position.Y + math.max(d.Size.Y, math.max(d.Size.X, d.Size.Z)) * 0.5
            if y > top then top = y end
        end
    end
    return math.clamp(top - hrp.Position.Y, 2, 9)
end

function setCollide(state)
    local ch = LP.Character
    if not ch then return end
    for _, d in ipairs(ch:GetDescendants()) do
        if d:IsA("BasePart") then d.CanCollide = state end
    end
end

function setNoclip(state)
    noclip = state
    uiSetToggle(G.noclipBtn, "No clip", state)
    if state then
        setCollide(false)
    elseif not under then
        setCollide(true)
    end
    saveCfg()
end

-- ====== AYO SA LAWAS ======
local BODYNAMES = {}
for _, n in ipairs({
    "Head","Torso","Left Arm","Right Arm","Left Leg","Right Leg",
    "UpperTorso","LowerTorso","LeftUpperArm","RightUpperArm",
    "LeftLowerArm","RightLowerArm","LeftHand","RightHand",
    "LeftUpperLeg","RightUpperLeg","LeftLowerLeg","RightLowerLeg",
    "LeftFoot","RightFoot","HumanoidRootPart"
}) do BODYNAMES[n] = true end

local TRUE_SIZE = {
    Head = Vector3.new(1.1,1.2,1.1), Torso = Vector3.new(2,2,1),
    ["Left Arm"] = Vector3.new(1,2,1), ["Right Arm"] = Vector3.new(1,2,1),
    ["Left Leg"] = Vector3.new(1,2,1), ["Right Leg"] = Vector3.new(1,2,1),
    UpperTorso = Vector3.new(2,1.6,1), LowerTorso = Vector3.new(2,0.6,1),
    LeftUpperArm = Vector3.new(1,1.2,1), RightUpperArm = Vector3.new(1,1.2,1),
    LeftLowerArm = Vector3.new(1,1.2,1), RightLowerArm = Vector3.new(1,1.2,1),
    LeftHand = Vector3.new(1,0.6,1), RightHand = Vector3.new(1,0.6,1),
    LeftUpperLeg = Vector3.new(1,1.6,1), RightUpperLeg = Vector3.new(1,1.6,1),
    LeftLowerLeg = Vector3.new(1,1.6,1), RightLowerLeg = Vector3.new(1,1.6,1),
    LeftFoot = Vector3.new(1,0.6,1), RightFoot = Vector3.new(1,0.6,1),
}

function killStray()
    local ch = LP.Character
    if not ch then return end
    for _, d in ipairs(ch:GetDescendants()) do
        if d:IsA("BasePart") and not BODYNAMES[d.Name] then
            if not d:FindFirstAncestorOfClass("Tool") then
                if d:FindFirstAncestorOfClass("Accessory") then
                    pcall(function() d.Transparency = 1 end)
                else
                    local welded = false
                    for _, w in ipairs(d:GetJoints()) do
                        local other = (w.Part0 == d) and w.Part1 or w.Part0
                        if other and BODYNAMES[other.Name] then welded = true end
                    end
                    if welded then pcall(function() d:Destroy() end) end
                end
            end
        end
    end
end

function restoreBody()
    local ch = LP.Character
    if ch then
        for _, d in ipairs(ch:GetDescendants()) do
            if d:IsA("BasePart") then
                d.Transparency = hidden[d] or (d.Name == "HumanoidRootPart" and 1 or 0)
            end
        end
    end
    for d, orig in pairs(hidden) do
        if d.Parent then d.Transparency = orig end
    end
    table.clear(hidden)
end

function unfreeze()
    local ch = LP.Character
    if not ch then return end
    local h = ch:FindFirstChildOfClass("Humanoid")
    local hrp = ch:FindFirstChild("HumanoidRootPart")

    if hrp then
        hrp.Anchored = false
        hrp.CanCollide = true
        hrp.Transparency = 1
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end
    if h then
        h.PlatformStand = false
        h.AutoRotate = true
        h.WalkSpeed = (savedWalk > 0) and savedWalk or 16
        h.JumpPower = (savedJump > 0) and savedJump or 50
        pcall(function() h:ChangeState(Enum.HumanoidStateType.Running) end)
    end
end

function fixBody()
    local ch = LP.Character
    local h = ch and ch:FindFirstChildOfClass("Humanoid")
    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
    if not hrp or not h then return end

    killStray()
    hidden = {}

    for _, d in ipairs(ch:GetDescendants()) do
        if d:IsA("BasePart") and BODYNAMES[d.Name] then
            local sz = TRUE_SIZE[d.Name]
            pcall(function()
                if sz then d.Size = sz end
                d.Transparency = (d.Name == "HumanoidRootPart") and 1 or 0
                d.Massless = false
                d.CanCollide = (d.Name == "Head" or d.Name == "Torso"
                    or d.Name == "UpperTorso" or d.Name == "LowerTorso")
            end)
        end
    end

    unfreeze()
    uiNote("gi-ayo ang lawas. kung burot pa, pindota ang G usab o respawn.", c(160, 220, 170))
end

function muteSteps(state)
    local ch = LP.Character
    if not ch then return end
    if state then
        for _, d in ipairs(ch:GetDescendants()) do
            if d:IsA("Sound") then
                local low = string.lower(d.Name)
                if string.find(low, "run") or string.find(low, "step")
                    or string.find(low, "walk") or string.find(low, "foot") then
                    if not muted[d] then muted[d] = d.Volume end
                    d.Volume = 0
                end
            end
        end
    else
        for s, v in pairs(muted) do
            if s.Parent then pcall(function() s.Volume = v end) end
        end
        table.clear(muted)
    end
end

-- ================= AIMBOT V3 (target-only bighead) =================
function aimAlive(ch)
    if not ch or not ch.Parent then return false end
    local h = ch:FindFirstChildOfClass("Humanoid")
    if not h then return false end
    if h.Health <= 0 then return false end
    local st = h:GetState()
    if st == Enum.HumanoidStateType.Dead
        or st == Enum.HumanoidStateType.FallingDown
        or st == Enum.HumanoidStateType.Ragdoll
        or st == Enum.HumanoidStateType.Physics then return false end
    if not ch:FindFirstChild("HumanoidRootPart") then return false end
    return true
end

function aimStore(head)
    if aimOrig[head] then return end
    aimOrig[head] = { size = head.Size, tr = head.Transparency, col = head.CanCollide, mass = head.Massless }
end

function aimRestore(head)
    local o = aimOrig[head]
    aimOrig[head] = nil
    if not o or not head or not head.Parent then return end
    pcall(function()
        head.Size = o.size
        head.Transparency = o.tr
        head.CanCollide = o.col
        head.Massless = o.mass
    end)
end

function aimRestoreAll()
    for h in pairs(aimOrig) do aimRestore(h) end
end

function aimAnchor(ch)
    local head = ch and ch:FindFirstChild("Head")
    if not head or not head.Parent then return nil end
    local base = aimOrig[head] and aimOrig[head].size or head.Size
    local lift = (base.Y * 0.5) * 0.35 + 0.36
    if head:FindFirstChild("HairAttachment") then lift = lift + 0.4 end
    return head.Position + Vector3.new(0, lift, 0)
end

function aimTarget()
    local best, bestCh, bestD = nil, nil, aimFov
    local m = UIS:GetMouseLocation()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and aimAlive(p.Character) then
            local pt = aimAnchor(p.Character)
            if pt then
                local sp, onscr = CAM:WorldToViewportPoint(pt)
                if onscr and sp.Z > 0 then
                    local d = (Vector2.new(sp.X, sp.Y) - m).Magnitude
                    if d < bestD then best, bestCh, bestD = pt, p.Character, d end
                end
            end
        end
    end
    return best, bestCh
end

function aimBig(head, want)
    if not head then return end
    if want then
        if aimOrig[head] then return end
        aimStore(head)
        pcall(function()
            head.Size = Vector3.new(aimHead, aimHead, aimHead)
            head.Transparency = 1
            head.CanCollide = false
            head.Massless = true
        end)
    elseif aimOrig[head] then
        aimRestore(head)
    end
end

function paintAim()
    local t
    if not aimOn then
        t = "aim: OFF  bighead: OFF"
    elseif aiming then
        t = "aim: LOCK  bighead: TARGET RA"
    else
        t = "aim: ARMADO  bighead: TANAN BUHI"
    end
    if G.aimBtn then uiSetToggle(G.aimBtn, "Armado  [F]  (MOUSE2 = lock)", aimOn) end
    if G.aimHeadCard then uiSetToggle(G.aimHeadCard, "AIM", aimOn) end
    if G.aimStat then G.aimStat.Text = t end
end

function setAim(state)
    aimOn = state
    aiming = false
    aimLockCh = nil
    if not state then aimRestoreAll() end
    paintAim()
    saveCfg()
end

function toggleAim() setAim(not aimOn) end

function aimLoop()
    while G.ov.Parent do
        task.wait(0.04)
        if not aimOn then
            if next(aimOrig) then aimRestoreAll() end
        elseif aiming then
            -- NAG-LOCK: target ra gyud ang burot, ibalik ang uban
            local keep = nil
            if aimLockCh and aimAlive(aimLockCh) then
                keep = aimLockCh:FindFirstChild("Head")
            else
                aimLockCh = nil
            end

            for h in pairs(aimOrig) do
                if h ~= keep then aimRestore(h) end
            end
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP and p.Character then
                    local head = p.Character:FindFirstChild("Head")
                    if head and head ~= keep and aimOrig[head] then aimRestore(head) end
                end
            end
            if keep then aimBig(keep, true) end
        else
            -- WALA NAG-LOCK: buhi lang ang burot
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP and p.Character then
                    local head = p.Character:FindFirstChild("Head")
                    if aimAlive(p.Character) then
                        aimBig(head, true)
                    elseif head then
                        aimRestore(head)
                    end
                end
            end
            for h in pairs(aimOrig) do
                if not h.Parent or not aimAlive(h.Parent) then aimRestore(h) end
            end
        end
    end
end

function aimTick()
    if not aimOn or not aiming then return end
    local t, ch = aimTarget()
    if t then
        aimLockCh = ch
        CAM.CFrame = CFrame.new(CAM.CFrame.Position, t)
    end
end

-- ================= FREECAM / INVIS =================
function hideLoop()
    while true do
        task.wait(0.15)
        if noclip or under then
            local ch = LP.Character
            if ch then
                for _, d in ipairs(ch:GetDescendants()) do
                    if d:IsA("BasePart") then
                        if d.CanCollide then d.CanCollide = false end
                        if under and d.Transparency < 1 then d.Transparency = 1 end
                    elseif under and d:IsA("BillboardGui") and d.Enabled then
                        d.Enabled = false
                    end
                end
                if under then
                    local h = ch:FindFirstChildOfClass("Humanoid")
                    if h and h.DisplayDistanceType ~= Enum.HumanoidDisplayDistanceType.None then
                        h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
                    end
                    if silent then muteSteps(true) end
                end
            end
        end
    end
end

function installHook()
    if hooked then return end
    local ch = LP.Character
    local h = ch and ch:FindFirstChildOfClass("Humanoid")
    if not h then return end
    if not hookfunction then
        G.depLbl.Text = "hook: walay hookfunction"
        return
    end
    local ok, res = pcall(function()
        return hookfunction(h.ChangeState, function(self, newState)
            if under and (
                newState == Enum.HumanoidStateType.Freefall
                or newState == Enum.HumanoidStateType.FallingDown
                or newState == Enum.HumanoidStateType.Landed
                or newState == Enum.HumanoidStateType.Climbing
                or (silent and newState == Enum.HumanoidStateType.Running)
            ) then
                return
            end
            return origChange(self, newState)
        end)
    end)
    if ok and res then
        origChange = res
        hooked = true
        G.depLbl.Text = "hook: ON"
    else
        G.depLbl.Text = "hook: ni-fail"
    end
end

function removeHook()
    if not hooked or not origChange then return end
    local ch = LP.Character
    local h = ch and ch:FindFirstChildOfClass("Humanoid")
    if h then pcall(function() hookfunction(h.ChangeState, origChange) end) end
    hooked = false
    origChange = nil
    G.depLbl.Text = "hook: gi-restore"
end

function boostRender(state)
    pcall(function()
        local gs = settings().GameSettings
        if state then
            savedQual = gs.SavedQualityLevel
            gs.SavedQualityLevel = Enum.SavedQualitySetting.High
        elseif savedQual then
            gs.SavedQualityLevel = savedQual
        end
    end)
    pcall(function()
        if state then
            if workspace.StreamingEnabled then
                savedStream = workspace.StreamingTargetRadius
                workspace.StreamingTargetRadius = 100000
                workspace.StreamingMinRadius = 100000
            end
        elseif savedStream then
            workspace.StreamingTargetRadius = savedStream
        end
    end)
end

function applyClear()
    LIGHT.ClockTime = 14
    LIGHT.Brightness = 3
    LIGHT.Ambient = Color3.fromRGB(190, 190, 190)
    LIGHT.OutdoorAmbient = Color3.fromRGB(210, 210, 210)
    LIGHT.EnvironmentDiffuseScale = 1
    LIGHT.EnvironmentSpecularScale = 1
    for _, v in ipairs(LIGHT:GetChildren()) do
        if v:IsA("Atmosphere") then
            v.Density = 0
            v.Haze = 0
        elseif v:IsA("DepthOfField") or v:IsA("BlurEffect")
            or v:IsA("ColorCorrectionEffect") or v:IsA("SunRaysEffect") then
            v.Enabled = false
        end
    end
end

function clearLight(state)
    if state then
        if clr then return end
        clr = true
        saved.ClockTime = LIGHT.ClockTime
        saved.Brightness = LIGHT.Brightness
        saved.Ambient = LIGHT.Ambient
        saved.OutdoorAmbient = LIGHT.OutdoorAmbient
        saved.EnvD = LIGHT.EnvironmentDiffuseScale
        saved.EnvS = LIGHT.EnvironmentSpecularScale
        saved.FogEnd = LIGHT.FogEnd
        saved.FogStart = LIGHT.FogStart
        applyClear()
    else
        if not clr then return end
        clr = false
        LIGHT.ClockTime = saved.ClockTime
        LIGHT.Brightness = saved.Brightness
        LIGHT.Ambient = saved.Ambient
        LIGHT.OutdoorAmbient = saved.OutdoorAmbient
        LIGHT.EnvironmentDiffuseScale = saved.EnvD
        LIGHT.EnvironmentSpecularScale = saved.EnvS
        LIGHT.FogEnd = saved.FogEnd
        LIGHT.FogStart = saved.FogStart
    end
    uiSetToggle(G.clrBtn, "Klaro", clr)
end

function clrLoop()
    while true do
        task.wait(0.4)
        if clr then applyClear() end
    end
end

function hideOwn(ch)
    for _, d in ipairs(ch:GetDescendants()) do
        if d:IsA("BasePart") then
            if hidden[d] == nil then hidden[d] = d.Transparency end
            d.Transparency = 1
        end
    end
end

function setHidden(hide)
    local ch = LP.Character
    if not ch then return end
    if hide then
        hideOwn(ch)
        killStray()
    else
        restoreBody()
    end
end

function ownGui(d)
    local n = d
    while n do
        if n == G.ov then return true end
        n = n.Parent
    end
    return false
end

function addTarget(d)
    if not d:IsA("BillboardGui") then return end
    if ownGui(d) then return end
    if targets[d] then return end
    targets[d] = true
    d:GetPropertyChangedSignal("Enabled"):Connect(function()
        if logoOn and d.Enabled and (under or invis) then
            pcall(function() d.Enabled = false end)
        end
    end)
    d:GetPropertyChangedSignal("Adornee"):Connect(function()
        if logoOn and (under or invis) and d.Enabled then
            pcall(function() d.Enabled = false end)
        end
    end)
    if logoOn then pcall(function() d.Enabled = false end) end
end

function roots()
    local out = {}
    local ok, cg = pcall(function() return game:GetService("CoreGui") end)
    if ok and cg then out[#out + 1] = cg end
    local pg = LP:FindFirstChild("PlayerGui")
    if pg then out[#out + 1] = pg end
    local ch = LP.Character
    if ch then out[#out + 1] = ch end
    return out
end

function collect()
    for _, root in ipairs(roots()) do
        for _, d in ipairs(root:GetDescendants()) do
            if d:IsA("BillboardGui") then addTarget(d) end
        end
    end
end

function watchRoot(root)
    if not root then return end
    tagConns[#tagConns + 1] = root.DescendantAdded:Connect(function(d)
        if d:IsA("BillboardGui") then addTarget(d) end
    end)
end

function killHumanoid()
    local ch = LP.Character
    if not ch then return end
    local h = ch:FindFirstChildOfClass("Humanoid")
    if h then
        pcall(function()
            h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
            h.NameDisplayDistance = 0
            h.HealthDisplayDistance = 0
        end)
    end
end

function setTags(state)
    if state then
        tagConns = {}
        watchRoot(LP:FindFirstChild("PlayerGui"))
        watchRoot(LP.Character)
        local ok, cg = pcall(function() return game:GetService("CoreGui") end)
        if ok and cg then watchRoot(cg) end
        killHumanoid()
        if not scanning then
            scanning = true
            task.spawn(function()
                collect()
                local ch = LP.Character
                if ch and not invis then watchRoot(ch) end
                scanning = false
            end)
        end
    else
        for _, con in ipairs(tagConns) do pcall(function() con:Disconnect() end) end
        tagConns = {}
        for d in pairs(targets) do
            if d.Parent then pcall(function() d.Enabled = true end) end
        end
        table.clear(targets)
        local ch = LP.Character
        if ch then
            local h = ch:FindFirstChildOfClass("Humanoid")
            if h then
                pcall(function()
                    h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer
                    h.NameDisplayDistance = 100
                    h.HealthDisplayDistance = 100
                end)
            end
        end
    end
end

function setLogo(state)
    logoOn = state
    uiSetToggle(G.logoBtn, "Logo", state)
    if state then
        if under or invis then setTags(true) end
    else
        for d in pairs(targets) do
            if d.Parent then pcall(function() d.Enabled = true end) end
        end
    end
    saveCfg()
end

function logoLoop()
    while true do
        task.wait(1)
        if (under or invis) and logoOn then
            killHumanoid()
            collect()
        end
    end
end

function tagLoop()
    while true do
        task.wait(5)
        if not (under or invis) and #tagConns > 0 then
            for _, con in ipairs(tagConns) do pcall(function() con:Disconnect() end) end
            tagConns = {}
        end
    end
end

function pathOf(d)
    local s = d.Name
    local n = d.Parent
    local k = 0
    while n and k < 8 do
        s = n.Name .. "/" .. s
        n = n.Parent
        k = k + 1
    end
    return s
end

function scanLogos()
    print("=== SCAN LOGO ===")
    local total, count = 0, 0
    for _, root in ipairs(roots()) do
        for _, d in ipairs(root:GetDescendants()) do
            total = total + 1
            if d:IsA("BillboardGui") then
                count = count + 1
                print(count, d.ClassName, "|", pathOf(d), "| Enabled:", d.Enabled)
            end
        end
    end
    print("=== END | billboard:", count, "| sulod:", total, "===")
    for d in pairs(targets) do
        if d.Parent and d.Enabled then print("LUSOT:", pathOf(d)) end
    end
end

function poolLoop()
    while true do
        task.wait(0.7)
        for _, slot in ipairs(G.pool) do
            if slot.hl.Parent ~= G.holder then pcall(function() slot.hl.Parent = G.holder end) end
            if slot.hl.Adornee and not slot.hl.Adornee.Parent then
                slot.hl.Adornee = nil
                slot.hl.Enabled = false
                slot.char = nil
            end
        end
    end
end

function exitUnder()
    local ch = LP.Character
    local h = ch and ch:FindFirstChildOfClass("Humanoid")
    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
    if not hrp or not h then return end

    local p = hrp.Position
    local g = floorAt(p.X, groundY or p.Y, p.Z) or groundY or (p.Y + 2.9)

    for d, s in pairs(underSaved) do
        if d.Parent then
            d.CanCollide = (noclip and false) or s.col
            d.Transparency = s.tr
        end
    end
    underSaved = {}
    under = false
    groundY = nil
    walkPos = nil
    realDepth = 4
    miss = 0
    muteSteps(false)

    removeHook()
    if savedGrav then workspace.Gravity = savedGrav end
    pcall(function() h:Move(Vector3.zero, false) end)
    h.CameraOffset = Vector3.zero
    h.WalkSpeed = savedWalk
    h.JumpPower = savedJump
    h.PlatformStand = false

    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    hrp.CFrame = CFrame.new(Vector3.new(p.X, g + 2.9, p.Z)) * CFrame.fromEulerAnglesYXZ(0, yaw, 0)

    CAM.CameraSubject = h
    CAM.CameraType = Enum.CameraType.Custom
    UIS.MouseBehavior = Enum.MouseBehavior.Default
    UIS.MouseIconEnabled = true
    G.hidLbl.Text = "tingog: -"

    if not invis then setTags(false) end

    task.defer(function()
        if h.Parent and hrp.Parent then
            hrp.AssemblyLinearVelocity = Vector3.zero
            h:ChangeState(Enum.HumanoidStateType.Landed)
        end
    end)
end

function enterUnder()
    local ch = LP.Character
    local h = ch and ch:FindFirstChildOfClass("Humanoid")
    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
    if not hrp or not h then return end
    if invis then setInvis(false) end
    if mapView then setMapView(false) end

    local p = hrp.Position
    local gy = sampleGround(p.X, p.Y, p.Z, false) or surfaceUnder(p.X, p.Y, p.Z)
    if not gy then return end

    groundY = gy
    realDepth = bodyTop(ch, hrp) + voiceDepth
    walkPos = Vector3.new(p.X, 0, p.Z)
    miss = 0

    savedWalk = h.WalkSpeed
    savedJump = h.JumpPower
    h.JumpPower = 0

    for _, d in ipairs(ch:GetDescendants()) do
        if d:IsA("BasePart") then
            underSaved[d] = { col = d.CanCollide, tr = d.Transparency }
            d.CanCollide = false
            d.Transparency = 1
        end
    end

    setTags(true)
    if silent then muteSteps(true) end

    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    hrp.CFrame = CFrame.new(Vector3.new(p.X, gy - realDepth, p.Z))
        * CFrame.fromEulerAnglesYXZ(0, yaw, 0)

    local lv = CAM.CFrame.LookVector
    yaw = math.atan2(-lv.X, -lv.Z)
    pitch = math.rad(-10)
    freeMouse = false
    speedMul = 1

    CAM.CameraType = Enum.CameraType.Scriptable
    CAM.CameraSubject = nil
    CAM.CFrame = CFrame.new(Vector3.new(p.X, gy + 8, p.Z))
        * CFrame.fromEulerAnglesYXZ(pitch, yaw, 0)
    UIS.MouseBehavior = Enum.MouseBehavior.LockCenter
    UIS.MouseIconEnabled = false

    under = true

    savedGrav = workspace.Gravity
    workspace.Gravity = 0
    installHook()
    pcall(function()
        h.PlatformStand = false
        h:ChangeState(silent and Enum.HumanoidStateType.Physics or Enum.HumanoidStateType.Running)
    end)

    clearLight(true)
    boostRender(true)
end

function setUnder(state)
    local ch = LP.Character
    if not (ch and ch:FindFirstChildOfClass("Humanoid")) then return end
    if state == under then return end
    if state then enterUnder() else exitUnder() end
    uiSetToggle(G.underBtn, "Ilalom", under)
end

function finishFade()
    fading = false
    local ch = LP.Character
    local h = ch and ch:FindFirstChildOfClass("Humanoid")
    restoreBody()
    unfreeze()
    if h then CAM.CameraSubject = h end
    CAM.CameraType = Enum.CameraType.Custom
    UIS.MouseBehavior = Enum.MouseBehavior.Default
    UIS.MouseIconEnabled = true
    if noclip then setCollide(false) end
end

function doSnap()
    local ch = LP.Character
    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
    local h = ch and ch:FindFirstChildOfClass("Humanoid")
    if not hrp or not h then return end

    local camPos = CAM.CFrame.Position
    local g = groundNear(camPos.X, camPos.Y + 8, camPos.Z) or (camPos.Y - 3)
    local rot = CAM.CFrame - CAM.CFrame.Position

    hrp.CFrame = CFrame.new(Vector3.new(camPos.X, g + 2.9, camPos.Z)) * rot
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero

    if fadeDur <= 0.001 then
        finishFade()
        task.defer(function()
            if h.Parent and hrp.Parent then
                hrp.AssemblyLinearVelocity = Vector3.zero
                pcall(function() h:ChangeState(Enum.HumanoidStateType.Landed) end)
            end
        end)
        return
    end

    fadeT = 0
    fading = true
    CAM.CameraSubject = nil
    CAM.CameraType = Enum.CameraType.Scriptable
    UIS.MouseBehavior = Enum.MouseBehavior.LockCenter
    UIS.MouseIconEnabled = false
end

function setMapView(state)
    if state == mapView then return end
    if state and not invis then return end
    mapView = state
    uiSetToggle(G.mapBtn, "Mapa", state)

    if state then
        savedFov = CAM.FieldOfView
        if not clr then clearLight(true) end
        local p = CAM.CFrame.Position
        lastGround = groundNear(p.X, p.Y + 8, p.Z) or p.Y
        pitch = math.rad(-72)
        CAM.FieldOfView = 95
        CAM.CFrame = CFrame.new(Vector3.new(p.X, lastGround + mapH, p.Z))
            * CFrame.fromEulerAnglesYXZ(pitch, yaw, 0)
    else
        CAM.FieldOfView = savedFov or 70
        local ch = LP.Character
        local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
        local target = hrp and hrp.Position or CAM.CFrame.Position
        pitch = math.rad(-12)
        CAM.CFrame = CFrame.new(target + Vector3.new(0, 8, 0))
            * CFrame.fromEulerAnglesYXZ(pitch, yaw, 0)
    end
end

function setInvis(state)
    local ch = LP.Character
    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
    local h = ch and ch:FindFirstChildOfClass("Humanoid")
    if not hrp or not h then return end
    if fading then finishFade() end
    if mapView then setMapView(false) end
    if state and under then setUnder(false) end

    invis = state
    uiSetToggle(G.invisBtn, "Invis", state)

    if state then
        savedWalk = (h.WalkSpeed > 0) and h.WalkSpeed or 16
        savedJump = (h.JumpPower > 0) and h.JumpPower or 50
        h.WalkSpeed = 0
        h.JumpPower = 0
        hrp.Anchored = true
        setHidden(true)
        setTags(true)
        fading = false
        clearLight(true)
        boostRender(true)

        local lv = CAM.CFrame.LookVector
        yaw = math.atan2(-lv.X, -lv.Z)
        pitch = math.rad(-12)
        freeMouse = false
        speedMul = 1

        CAM.CameraType = Enum.CameraType.Scriptable
        CAM.CameraSubject = nil
        CAM.CFrame = CFrame.new(hrp.Position + Vector3.new(0, 4, 0))
            * CFrame.fromEulerAnglesYXZ(pitch, yaw, 0)
        UIS.MouseBehavior = Enum.MouseBehavior.LockCenter
        UIS.MouseIconEnabled = false
    else
        clearLight(false)
        boostRender(false)
        setTags(false)
        doSnap()

        task.spawn(function()
            for _ = 1, 4 do
                task.wait(0.25)
                if invis then return end
                local ch2 = LP.Character
                local h2 = ch2 and ch2:FindFirstChildOfClass("Humanoid")
                local hrp2 = ch2 and ch2:FindFirstChild("HumanoidRootPart")
                if hrp2 and hrp2.Anchored then
                    hrp2.Anchored = false
                    hrp2.CanCollide = true
                    hrp2.AssemblyLinearVelocity = Vector3.zero
                end
                if h2 then
                    if h2.WalkSpeed <= 0 then h2.WalkSpeed = (savedWalk > 0) and savedWalk or 16 end
                    if h2.JumpPower <= 0 then h2.JumpPower = (savedJump > 0) and savedJump or 50 end
                    if h2.PlatformStand then h2.PlatformStand = false end
                end
                killStray()
                for _, d in ipairs((ch2 and ch2:GetDescendants()) or {}) do
                    if d:IsA("BasePart") and d.Transparency >= 1 then
                        d.Transparency = hidden[d] or ((d.Name == "HumanoidRootPart") and 1 or 0)
                    end
                end
                if hrp2 and not hrp2.Anchored and h2 and h2.WalkSpeed > 0 then return end
            end
        end)
    end
end

-- ================= EXAM LOGIC =================
function examFolder()
    local g = LP:FindFirstChild("PlayerGui")
    local m = g and g:FindFirstChild("Menu")
    local cc = m and m:FindFirstChild("Container")
    local cm = cc and cc:FindFirstChild("Community")
    return cm and cm:FindFirstChild("Exam")
end

function deepText(o)
    if not o then return nil end
    local best = nil
    local function check(obj)
        if obj:IsA("TextLabel") or obj:IsA("TextButton") then
            local t = tostring(obj.Text or ""):gsub("^%s+", ""):gsub("%s+$", "")
            if t ~= "" and not t:match("^[ABCDabcd][%)%.]?$") then
                if not best or #t > #best then best = t end
            end
        end
    end
    for _, ch in ipairs(o:GetDescendants()) do check(ch) end
    check(o)
    return best
end

function readFresh()
    local ex = examFolder()
    if not ex or not ex.Visible then return nil end
    local qc = ex:FindFirstChild("QuestionCard")
    local qt = qc and qc:FindFirstChild("QuestionText")
    local ans = ex:FindFirstChild("Answers")
    if not qt or not ans then return nil end
    local t = {}
    for i = 1, 4 do t[i] = deepText(ans:FindFirstChild("Answer" .. LET[i])) end
    return qt.Text, t, ans
end

function pressReal(i, ans)
    if not ans then
        local _, _, a = readFresh()
        ans = a
    end
    local b = ans and ans:FindFirstChild("Answer" .. LET[i])
    if not b then return end

    if firesignal then
        local ok = pcall(firesignal, b.MouseButton1Click)
        pcall(firesignal, b.Activated)
        if ok then return end
    end

    if pcall(function() b:Activate() end) then return end

    pcall(function()
        local VIM = game:GetService("VirtualInputManager")
        local inset = GuiService:GetGuiInset()
        local p = b.AbsolutePosition
        local s = b.AbsoluteSize
        local x = p.X + s.X / 2
        local y = p.Y + s.Y / 2 + inset.Y
        VIM:SendMouseButtonEvent(x, y, 0, true, game, 0)
        VIM:SendMouseButtonEvent(x, y, 0, false, game, 0)
    end)
end

function onPick(i, isAuto, ans, q, a)
    if not ans then
        local qq, arr, aa = readFresh()
        q, ans = qq, aa
    end
    if not q then lastMsg = "wala makabasa" return end
    if not a then a = ans and deepText(ans:FindFirstChild("Answer" .. LET[i])) end
    if not a or a == "" then a = "(walay teksto)" end

    local nq, na = norm(q), norm(a)
    local alreadyKnown = good[nq] and good[nq][na]

    if logging and not isAuto and not alreadyKnown then
        local e = {q = q, a = a}
        table.insert(learned, e)
        exPend = {key = nq, t = na, e = e}
        exRebuild()
    end

    if isAuto then
        lastMsg = "AUTO: " .. tostring(a):sub(1, 20)
    else
        lastMsg = "gi-tap: " .. tostring(a):sub(1, 20)
    end
    pressReal(i, ans)
end

function onUpdate(st)
    if type(st) ~= "table" then return end
    if type(st.Revision) ~= "number" or st.Revision <= lastRev then return end
    lastRev = st.Revision
    autoQ = ""

    if exPend then
        if st.WrongAnswer then
            for n, e in ipairs(learned) do
                if e == exPend.e then table.remove(learned, n) break end
            end
            bad[exPend.key] = bad[exPend.key] or {}
            bad[exPend.key][exPend.t] = true
            lastMsg = "SAYOP - gilabay"
        else
            good[exPend.key] = good[exPend.key] or {}
            good[exPend.key][exPend.t] = true
            local b = bad[exPend.key]; if b then b[exPend.t] = nil end
            lastMsg = "HUSTO - natipig"
        end
        exSave(); exRebuild()
        exPend = nil
    end
end

function exOrderPut(s, col)
    G.exOrder = (G.exOrder or 0) + 1
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 14); l.AutomaticSize = Enum.AutomaticSize.Y
    l.BackgroundTransparency = 1; l.Font = SANS
    l.TextSize = 10; l.TextWrapped = true
    l.TextXAlignment = Enum.TextXAlignment.Left; l.TextYAlignment = Enum.TextYAlignment.Top
    l.Text = tostring(s); l.TextColor3 = col or C_TXT
    l.LayoutOrder = G.exOrder; l.Parent = G.exHold
end

function exRebuild()
    G.exHold:ClearAllChildren()
    G.exLay = Instance.new("UIListLayout"); G.exLay.Parent = G.exHold
    G.exOrder = 0
    if #learned == 0 then exOrderPut("wala pay bag-o. mo-auto kung naa sa bank.", C_MUT) end
    for n, e in ipairs(learned) do
        exOrderPut(n .. ". " .. e.q, c(160, 195, 235))
        exOrderPut("   = " .. e.a, c(140, 220, 150))
    end
    bankN = bankSize()
    task.defer(function()
        local h = 0
        for _, ch in ipairs(G.exHold:GetChildren()) do
            if ch:IsA("TextLabel") then h = h + ch.AbsoluteSize.Y + 2 end
        end
        G.exHold.Size = UDim2.new(1, -10, 0, h)
        G.exListFrame.CanvasSize = UDim2.new(0, 0, 0, h + 10)
    end)
end

function exCopy()
    local s = {}
    for n, e in ipairs(learned) do table.insert(s, n .. ". " .. e.q .. " = " .. e.a) end
    local t = table.concat(s, "\n")
    G.copyFrame.Visible = true
    G.copyBox.Text = t ~= "" and t or "(walay sulod)"
    if t ~= "" then
        local ok = pcall(function() setclipboard(t) end)
        lastMsg = ok and "nakopya na" or "i-screenshot lang"
    end
end

function examLoop()
    while G.ov.Parent do
        local q, arr, ans = readFresh()
        if q and arr then
            G.exQ.Text = "Q: " .. q
            for i = 1, 4 do shown[i] = arr[i] or "-" end

            local nq = norm(q)
            if nq ~= cacheQ then
                cacheQ = nq
                cacheG = good[nq]
            end

            if autoOn and nq ~= "" and cacheG then
                local due = (nq ~= autoQ) or (lastRev ~= autoRev)
                    or (os.clock() - autoT) >= RETRY
                if due then
                    local found = nil
                    for i = 1, 4 do
                        local t = arr[i]
                        if t and t ~= "" and cacheG[norm(t)] then
                            found = i
                            break
                        end
                    end
                    if found then
                        autoQ, autoRev, autoT = nq, lastRev, os.clock()
                        onPick(found, true, ans, q, arr[found])
                    end
                end
            elseif autoOn and nq ~= "" then
                lastMsg = "WALA SA BANK - ikaw tubag"
            end

            local g = cacheG
            for i = 1, 4 do
                local t = tostring(shown[i])
                local mark = (g and g[norm(t)]) and "  *" or ""
                local txt = LET[i] .. ") " .. (t == "nil" and "-" or t) .. mark
                if G.pick[i].Text ~= txt then G.pick[i].Text = txt end
                G.pick[i].TextColor3 = (g and g[norm(t)]) and c(150, 225, 150) or c(198, 208, 220)
            end
            local line = ("bag-o:%d  bank:%d  %s"):format(#learned, bankN, lastMsg)
            if G.exInfo.Text ~= line then G.exInfo.Text = line end
        end
        task.wait(LOOP)
    end
end

-- ================= RENDER =================
function tickTags()
    if not (under or invis) or not logoOn then return end
    for d in pairs(targets) do
        if not d.Parent then
            targets[d] = nil
        elseif d.Enabled then
            d.Enabled = false
        end
    end
end

function tickMove(dt)
    if fading and fadeT >= fadeDur then finishFade() end
    if fadeDur > 0.001 then fadeT = fadeT + dt end

    if under then
        local ch = LP.Character
        local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
        local h = ch and ch:FindFirstChildOfClass("Humanoid")
        if not hrp or not h or not walkPos then return end

        if not freeMouse then
            local md = UIS:GetMouseDelta()
            yaw -= md.X * sens
            pitch = math.clamp(pitch - md.Y * sens, math.rad(-85), math.rad(80))
        end

        local yawRot = CFrame.fromEulerAnglesYXZ(0, yaw, 0)

        local mv = Vector3.zero
        local shift = false
        if not (UIS.GetFocusedTextBox and UIS:GetFocusedTextBox()) then
            if UIS:IsKeyDown(Enum.KeyCode.W) then mv = mv + yawRot.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.S) then mv = mv - yawRot.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.D) then mv = mv + yawRot.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.A) then mv = mv - yawRot.RightVector end
            shift = UIS:IsKeyDown(Enum.KeyCode.LeftShift)
        end

        local want = (mv.Magnitude > 0) and (shift and BOOST or 1) or 0
        speedMul = speedMul + (want - speedMul) * math.min(dt / 0.18, 1)
        h.WalkSpeed = camSpeed * (shift and BOOST or 1)

        if mv.Magnitude > 0 then
            walkPos = walkPos + mv.Unit * camSpeed * speedMul * dt
        end

        h:Move(mv.Magnitude > 0 and mv.Unit or Vector3.zero, false)

        if groundY then
            local probe = sampleGround(walkPos.X, groundY, walkPos.Z, true)
            if probe then
                miss = 0
                groundY = groundY + math.clamp(probe - groundY, -8, 0.35)
            else
                miss = miss + 1
                if miss >= 4 then
                    miss = 0
                    local high = sampleGround(walkPos.X, groundY, walkPos.Z, false)
                    if high then
                        groundY = groundY + math.clamp(high - groundY, -8, 0.6)
                    end
                end
            end
        end

        local g = groundY or (hrp.Position.Y + realDepth)

        local off = bodyTop(ch, hrp)
        local trip
        if audible then
            trip = off + voiceDepth
        else
            trip = off + margin() + EXTRA
        end

        local hrpY = g - trip
        realDepth = g - hrpY

        local headAbove = (hrpY + off) - g
        if audible then
            G.hidLbl.Text = string.format("tingog: KLARO | ulo %.1f st ilawom", math.abs(headAbove))
        else
            G.hidLbl.Text = string.format("tago: %d st sa ilawom", math.floor(realDepth))
        end
        G.hidLbl.TextColor3 = c(120, 220, 140)

        G.depLbl.Text = "hook: " .. (hooked and "ON" or "OFF") .. " | lawom: " ..
            math.floor(realDepth) .. " | tunob: " .. (silent and "HILOM" or "DUNGOG") ..
            " | logo: " .. (logoOn and "PATAY" or "BUHI")

        hrp.CFrame = CFrame.new(Vector3.new(walkPos.X, hrpY, walkPos.Z)) * yawRot

        CAM.CFrame = CFrame.new(Vector3.new(walkPos.X, g + 8, walkPos.Z))
            * CFrame.fromEulerAnglesYXZ(pitch, yaw, 0)
        return
    end

    if not invis then return end

    if not freeMouse then
        local md = UIS:GetMouseDelta()
        yaw -= md.X * sens
        pitch = math.clamp(pitch - md.Y * sens, math.rad(-89), math.rad(85))
    end

    local rot = CFrame.fromEulerAnglesYXZ(pitch, yaw, 0)
    local pos = CAM.CFrame.Position

    local mv = Vector3.zero
    if not (UIS.GetFocusedTextBox and UIS:GetFocusedTextBox()) then
        if UIS:IsKeyDown(Enum.KeyCode.W) then mv = mv + rot.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then mv = mv - rot.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then mv = mv + rot.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then mv = mv - rot.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then mv = mv + Vector3.new(0, 1, 0) end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then mv = mv - Vector3.new(0, 1, 0) end
    end

    local want = (mv.Magnitude > 0) and (UIS:IsKeyDown(Enum.KeyCode.LeftShift) and BOOST or 1) or 0
    speedMul = speedMul + (want - speedMul) * math.min(dt / 0.18, 1)

    if mv.Magnitude > 0 then
        pos = pos + mv.Unit * camSpeed * speedMul * dt
    end

    if mapView then
        if lastGround and tick() - lastGroundT > 0.1 then
            lastGroundT = tick()
            lastGround = groundNear(pos.X, pos.Y + 8, pos.Z) or lastGround
        end
        if lastGround then
            pos = Vector3.new(pos.X, lastGround + mapH, pos.Z)
        end
    end

    CAM.CFrame = CFrame.new(pos) * rot
end

function tickEsp(dt)
    if not on then return end
    hue = (hue + dt * 0.3) % 1

    local vx, vy = CAM.ViewportSize.X, CAM.ViewportSize.Y
    local list = {}

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            local ch = p.Character
            if ch then
                local hrp = ch:FindFirstChild("HumanoidRootPart")
                local h = ch:FindFirstChildOfClass("Humanoid")
                if hrp and h then
                    local dead = not aimAlive(ch)
                    local dist = (hrp.Position - CAM.CFrame.Position).Magnitude
                    if allRange or dist <= range then
                        local sp = CAM:WorldToViewportPoint(hrp.Position + Vector3.new(0, 3.1, 0))
                        local x, y, off
                        if sp.Z <= 0 then
                            x, y, off = vx - sp.X, vy - sp.Y, true
                        else
                            x, y = sp.X, sp.Y
                            off = (x < 0 or y < 0 or x > vx or y > vy)
                        end
                        list[#list + 1] = {
                            p = p, char = ch, d = dist, dead = dead,
                            x = math.clamp(x, 8, vx - 8),
                            y = math.clamp(y, 8, vy - 8),
                            off = off,
                        }
                    end
                end
            end
        end
    end

    table.sort(list, function(a, b) return a.d < b.d end)

    local n = math.min(#list, maxShow, 30)
    for i = 1, 30 do
        local slot = G.pool[i]
        if i <= n then
            local e = list[i]
            if slot.char ~= e.char then
                slot.char = e.char
                slot.hl.Adornee = e.char
            end
            local hh = (hue + i * 0.07) % 1
            slot.hl.Enabled = true
            if e.dead then
                slot.hl.FillColor = c(120, 120, 130)
                slot.hl.OutlineColor = c(190, 190, 200)
            elseif admOn and admTag[e.p] then
                slot.hl.FillColor = c(255, 200, 60)
                slot.hl.OutlineColor = c(255, 255, 255)
            else
                slot.hl.FillColor = Color3.fromHSV(hh, 1, 1)
                slot.hl.OutlineColor = Color3.fromHSV((hh + 0.5) % 1, 0.75, 1)
            end
        elseif slot.hl.Enabled then
            slot.hl.Enabled = false
            slot.hl.Adornee = nil
            slot.char = nil
        end
    end

    local vis = math.min(#list, 140)
    for i = 1, 140 do
        local m = G.marks[i]
        if i <= vis then
            local e = list[i]
            local hh = (hue + (e.p.UserId % 20) * 0.05) % 1
            local col = Color3.fromHSV(hh, 1, 1)
            local tag = admOn and admTag[e.p]
            local txt = string.format("%s  %dm", e.p.Name, math.floor(e.d))
            if e.dead then
                txt = "(x)  " .. txt
                col = c(150, 150, 160)
            end
            if e.off then txt = "^ " .. txt end
            if tag then
                txt = "*" .. tag .. " " .. txt
                col = c(255, 215, 0)
            end
            m.box.Visible = true
            m.box.Position = UDim2.fromOffset(e.x, e.y)
            m.dot.BackgroundColor3 = col
            m.dot.Size = tag and UDim2.fromOffset(13, 13) or (e.off and UDim2.fromOffset(7, 7) or UDim2.fromOffset(9, 9))
            m.name.TextColor3 = col
            m.name.Text = txt
        elseif m.box.Visible then
            m.box.Visible = false
        end
    end
end

-- ================= KEYS =================
function onKeyDown(i, g)
    if g then return end
    local focused = UIS.GetFocusedTextBox and UIS:GetFocusedTextBox()

    if i.KeyCode == Enum.KeyCode.K then
        if not focused then G.ov.Enabled = not G.ov.Enabled end
        return
    end

    if focused then return end

    if i.KeyCode == Enum.KeyCode.F then
        toggleAim()
    elseif i.KeyCode == Enum.KeyCode.T then
        if stealAuto then setSteal(false) else setSteal(true) end
    elseif i.KeyCode == Enum.KeyCode.V then
        if invis then setInvis(false) else setInvis(true) end
    elseif i.KeyCode == Enum.KeyCode.Q then
        setUnder(not under)
    elseif i.KeyCode == Enum.KeyCode.N then
        setNoclip(not noclip)
    elseif i.KeyCode == Enum.KeyCode.G then
        fixBody()
    elseif i.KeyCode == Enum.KeyCode.J then
        toggleAdm()
    elseif i.KeyCode == Enum.KeyCode.M and invis then
        setMapView(not mapView)
    elseif i.KeyCode == Enum.KeyCode.LeftAlt and (invis or under) then
        freeMouse = true
        UIS.MouseBehavior = Enum.MouseBehavior.Default
    end
end

function onKeyUp(i)
    if i.KeyCode == Enum.KeyCode.LeftAlt and (invis or under) then
        freeMouse = false
        UIS.MouseBehavior = Enum.MouseBehavior.LockCenter
    end
end

function onCharAdded(ch)
    releaseAll()
    aimRestoreAll()
    aimLockCh = nil
    aiming = false
    fading = false
    under = false
    invis = false
    hooked = false
    origChange = nil
    underSaved = {}
    muted = {}
    table.clear(hidden)
    table.clear(targets)
    table.clear(admTag)
    table.clear(grpCache)
    tagConns = {}
    groundY = nil
    walkPos = nil
    realDepth = 4
    miss = 0
    stealBusy = false
    if savedGrav then workspace.Gravity = savedGrav end
    G.depLbl.Text = "hook: wala pa"
    G.hidLbl.Text = "tingog: -"
    task.spawn(function()
        ch:WaitForChild("HumanoidRootPart", 10)
        ch:WaitForChild("Humanoid", 10)
        task.wait(0.8)
        if noclip then setNoclip(true) end
    end)
end

function doStart()
    task.wait(1.5)
    if noclip then setNoclip(true) end
    if not logoOn then setLogo(false) end
    paintEsp(on)
    paintAim()
end

-- ================= RUN =================
buildPanel()
exRebuild()

Update.OnClientEvent:Connect(onUpdate)
UIS.InputBegan:Connect(function(i, g)
    onKeyDown(i, g)
    if g then return end
    local focused = UIS.GetFocusedTextBox and UIS:GetFocusedTextBox()
    if not focused and i.UserInputType == Enum.UserInputType.MouseButton2 then
        aiming = aimOn
        paintAim()
    end
end)
UIS.InputEnded:Connect(function(i, g)
    onKeyUp(i)
    if i.UserInputType == Enum.UserInputType.MouseButton2 then
        aiming = false
        aimLockCh = nil
        paintAim()
    end
end)
RUN.RenderStepped:Connect(tickTags)
RUN.RenderStepped:Connect(tickMove)
RUN.RenderStepped:Connect(tickEsp)
RUN.RenderStepped:Connect(aimTick)
LP.CharacterAdded:Connect(onCharAdded)

task.spawn(poolLoop)
task.spawn(admScan)
task.spawn(grpScan)
task.spawn(hideLoop)
task.spawn(clrLoop)
task.spawn(logoLoop)
task.spawn(tagLoop)
task.spawn(examLoop)
task.spawn(stealWatch)
task.spawn(aimLoop)
task.spawn(doStart)

print("[DOMINION PANEL v2.7] andam. F=aimbot+bighead (MOUSE2=lock sa target ra) T=loot sa patay V=invis Q=ilalom N=noclip G=ayo lawas K=tago")
