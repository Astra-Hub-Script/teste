-- - - - - - - - - - - - - - - - - - - 
-- ✦ ASTRA HUB ✦ | v0.2
-- - - - - - - - - - - - - - - - - - - 

-- - - - - - - - - - - - - - - - - - - 
-- [0] VERIFICACAO DE JOGO (OMNI X)
-- - - - - - - - - - - - - - - - - - - 
local function VerificarJogoOmniX()
    if game.PlaceId == 0 and not game:IsLoaded() then
        game.Loaded:Wait()
    end

    if game.PlaceId == 131073412590872 then
        return true
    end

    local rs = game:GetService("ReplicatedStorage")
    if rs:FindFirstChild("AliensPowerRemotes") then
        return true
    end

    return rs:WaitForChild("AliensPowerRemotes", 3) ~= nil
end

if not VerificarJogoOmniX() then
    warn("[ASTRA] Jogo não suportado. Este script é exclusivo para Omni X.")
    return
end

-- - - - - - - - - - - - - - - - - - - 
-- [1] CONFIG
-- - - - - - - - - - - - - - - - - - - 
local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local RunService       = game:GetService("RunService")
local Stats            = game:GetService("Stats")
local HttpService      = game:GetService("HttpService")
local GuiService       = game:GetService("GuiService")
local TextService      = game:GetService("TextService")

local floor            = math.floor
local sin              = math.sin
local rand             = math.random
local abs              = math.abs
local max              = math.max
local min              = math.min
local clamp            = math.clamp
local huge             = math.huge

local clock            = os.clock
local date             = os.date

local fmt              = string.format
local match            = string.match
local gsub             = string.gsub
local sub              = string.sub
local lower            = string.lower
local find             = string.find

local insert           = table.insert
local remove           = table.remove
local concat           = table.concat

local pcall_           = pcall
local tonumber_        = tonumber
local tostring_        = tostring
local type_            = type
local ipairs_          = ipairs
local pairs_           = pairs

local taskSpawn        = task.spawn
local taskWait         = task.wait
local taskDelay        = task.delay
local taskDefer        = task.defer

local Env              = (type_(getgenv) == "function" and getgenv()) or _G

local FONT_BOLD        = Enum.Font.GothamBold
local FONT_BLACK       = Enum.Font.GothamBlack
local FONT_MEDIUM      = Enum.Font.GothamMedium
local FONT_ROBOTO      = Enum.Font.Roboto

local C_TEXT_HOVER     = Color3.fromRGB(100, 100, 110)
local C_KNOB_OFF       = Color3.fromRGB(200, 200, 210)
local C_WHITE          = Color3.fromRGB(255, 255, 255)
local C_BG_TOP         = Color3.fromRGB(24, 24, 30)
local C_BLACK          = Color3.fromRGB(0, 0, 0)
local C_CLOSE_BG       = Color3.fromRGB(60, 60, 72)

local C_SEQ_SWITCH     = ColorSequence.new({
    ColorSequenceKeypoint.new(0, C_WHITE),
    ColorSequenceKeypoint.new(1, Color3.new(0.6, 0.6, 0.6))
})

local C_SEQ_SHIMMER    = ColorSequence.new({
    ColorSequenceKeypoint.new(0,   Color3.fromRGB(112, 112, 128)),
    ColorSequenceKeypoint.new(0.5, C_WHITE),
    ColorSequenceKeypoint.new(1,   Color3.fromRGB(112, 112, 128))
})

local T_SEQ_DIVIDER    = NumberSequence.new({
    NumberSequenceKeypoint.new(0,    1),
    NumberSequenceKeypoint.new(0.15, 0),
    NumberSequenceKeypoint.new(0.85, 0),
    NumberSequenceKeypoint.new(1,    1)
})

local T_SEQ_DIV_GLOW   = NumberSequence.new({
    NumberSequenceKeypoint.new(0,    1),
    NumberSequenceKeypoint.new(0.45, 1),
    NumberSequenceKeypoint.new(0.5,  0),
    NumberSequenceKeypoint.new(0.55, 1),
    NumberSequenceKeypoint.new(1,    1)
})

local R_PILL           = UDim.new(1, 0)
local R_22             = UDim.new(0, 22)
local R_14             = UDim.new(0, 14)
local R_12             = UDim.new(0, 12)
local R_10             = UDim.new(0, 10)
local R_9              = UDim.new(0, 9)
local R_6              = UDim.new(0, 6)

local BASE_W           = 420
local BASE_H           = 280
local ORDEM_TECLAS     = { "M1", "Z", "X", "C", "V", "F" }

local CIPHER_CHARS     = { "#", "*", "@", "$", "%", "&", "?", "0", "1", "7", "9", "X", "Z", "A", "F", "K", "V", "/" }

local ALIENS_CURA      = {
    { id = "aggregor",    label = "Aggregor"     },
    { id = "waterhazard", label = "Water Hazard" },
    { id = "vilgax",      label = "Vilgax"       }
}

local ALIENS_CURA_VALIDOS = {
    ["aggregor"]    = true,
    ["waterhazard"] = true,
    ["vilgax"]      = true
}

local ALIENS_RAID = {
    "aggregor", "alienx", "amphibian", "anodite", "armodrillo", "articguana",
    "bigchill", "blitzwolfer", "brainstorm", "buzzshock", "cannonbolt", "chamalien",
    "chromastone", "clockwork", "diamond", "ditto", "eatle", "echoecho", "eyeguy",
    "fasttrack", "feedback", "fourarms", "frankenstrike", "ghostfreak", "goop",
    "greymatter", "heatBlast", "highbreed", "humungosaur", "jetray", "juryrigg",
    "kryptonian", "lodestar", "malware", "monsterosmosian", "nanite", "nanomech",
    "nrg", "osmosian", "pennywise", "pixie", "rath", "ripjaws", "saiyan",
    "shocksquatch", "snareoh", "spidermonkey", "spitter", "stinkfly", "swampfire",
    "terraspin", "timewalker", "ubigchill", "ucannonbolt", "uechoecho",
    "uhumungosaur", "umonsterosmosian", "upchuck", "upgrade", "uspidermonkey",
    "uswampfire", "uwaybig", "uwildmutt", "vilgax", "waterhazard", "waybig",
    "wildmutt", "wildvine", "xrl8"
}

local ALIENS_RAID_VALIDOS = {}
for i = 1, #ALIENS_RAID do
    ALIENS_RAID_VALIDOS[ALIENS_RAID[i]] = true
end

local BOSSES_D23 = {
    "Bivalvan", "Galapagus", "P'Andor", "Andreas", "Ra'ad", "Black Knight", "Vulkanus"
}

local BOSSES_D23_VALIDOS = {}
for i = 1, #BOSSES_D23 do
    BOSSES_D23_VALIDOS[BOSSES_D23[i]] = true
end

local TEM_WRITEFILE    = (type_(writefile)  == "function")
local TEM_READFILE     = (type_(readfile)   == "function")
local TEM_ISFILE       = (type_(isfile)     == "function")
local TEM_MAKEFOLDER   = (type_(makefolder) == "function")
local TEM_ISFOLDER     = (type_(isfolder)   == "function")

local function Novo(cls, props, parent)
    local inst = Instance.new(cls)
    if props then
        for k, v in pairs_(props) do
            inst[k] = v
        end
    end
    if parent then
        inst.Parent = parent
    end
    return inst
end

local function Arredondar(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = radius
    c.Parent       = parent
    return c
end

local function GerarTextoCripto(len)
    if len <= 0 then
        return ""
    end
    local buf = {}
    for i = 1, len do
        buf[i] = CIPHER_CHARS[rand(1, #CIPHER_CHARS)]
    end
    return concat(buf)
end

local function QuebrarCharsUtf8(texto)
    local chars = {}
    if type_(texto) ~= "string" or texto == "" then
        return chars
    end
    local ok = pcall_(function()
        if type_(utf8) == "table" and type_(utf8.codes) == "function" then
            for _, cp in utf8.codes(texto) do
                insert(chars, utf8.char(cp))
            end
        else
            for i = 1, #texto do
                insert(chars, sub(texto, i, i))
            end
        end
    end)
    if not ok or #chars == 0 then
        chars = {}
        for i = 1, #texto do
            insert(chars, sub(texto, i, i))
        end
    end
    return chars
end

local function ObterInsetSeguro()
    local ok, tl, br = pcall_(function()
        return GuiService:GetGuiInset()
    end)
    if ok and typeof(tl) == "Vector2" and typeof(br) == "Vector2" then
        return tl, br
    end
    return Vector2.zero, Vector2.zero
end

local function EhNumeroValido(v)
    return type_(v) == "number" and v == v and abs(v) < huge
end

local function EhMesmoInputArrasto(dragInput, input)
    if not dragInput or not input then
        return false
    end
    if dragInput.UserInputType == Enum.UserInputType.Touch then
        return input == dragInput
    end
    if dragInput.UserInputType == Enum.UserInputType.MouseButton1 then
        return input.UserInputType == Enum.UserInputType.MouseMovement
    end
    return false
end

-- - - - - - - - - - - - - - - - - - - 
-- [2] CLASSE
-- - - - - - - - - - - - - - - - - - - 
local AstraHub = {}
AstraHub.__index = AstraHub

function AstraHub.new(className)
    local self     = setmetatable({}, AstraHub)
    self.ClassName = (type_(className) == "string" and className ~= "") and className or ""
    self.UiName    = "AstraHubUI"
    self.Vivo      = true
    self._Mounted  = false
    self._Seq      = 0

    local lp = Players.LocalPlayer
    if not lp then
        Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
        lp = Players.LocalPlayer
    end
    self.Player = lp

    if not self.Player then
        warn("[ASTRA] LocalPlayer não disponível")
    end

    self.SavePath         = "AstraHub/config.json"
    self._PastaCriada     = false
    self._ConfigCarregado = false
    self._SavePendente    = false
    self._SaveVersao      = 0
    self._TabOrder        = 0
    self._IndTween        = nil
    self.TargetScale      = 1

    self.SaveData = {
        theme            = "Branco",
        curaAlien        = "aggregor",
        raidAlien        = "",
        bossAlien        = "",
        bossSelecionados = {},
        censorName       = false,
        toggles          = {},
        sliders          = {},
        keys             = {}
    }

    self.Conexoes          = {}
    self._PosMount         = {}
    self._InitCallbacks    = {}
    self._FecharInputs     = {}
    self._CancelarArrastos = {}
    self.Particulas        = {}

    self.Colors = {
        Bg        = Color3.fromRGB(15, 15, 19),
        BgDeep    = Color3.fromRGB(9, 9, 12),
        Item      = Color3.fromRGB(27, 27, 34),
        TrackOff  = Color3.fromRGB(48, 48, 58),
        TextMain  = C_WHITE,
        TextSub   = Color3.fromRGB(172, 172, 186),
        TextDim   = Color3.fromRGB(112, 112, 128)
    }

    self.Anims = {
        Spring     = TweenInfo.new(0.55, Enum.EasingStyle.Back,  Enum.EasingDirection.Out),
        Smooth     = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
        Fast       = TweenInfo.new(0.15, Enum.EasingStyle.Quad,  Enum.EasingDirection.Out),
        Close      = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
        Theme      = TweenInfo.new(0.40, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
        ThemeFlash = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    }

    self.Themes = {
        { nome = "Branco",   cor = Color3.fromRGB(255, 255, 255) },
        { nome = "Roxo",     cor = Color3.fromRGB(160, 60, 255)  },
        { nome = "Azul",     cor = Color3.fromRGB(60, 120, 255)  },
        { nome = "Vermelho", cor = Color3.fromRGB(220, 30, 30)   }
    }

    self.CurrentThemeName = "Branco"
    self.AccentColor      = self.Themes[1].cor
    self.AccentRegistry   = {}
    self.GuiElements      = {}
    self.Pages            = {}
    self.TabEntries       = {}
    self.ActiveTab        = nil
    self.IsAnimating      = false
    self._DraggingWindow  = false
    self._DraggingSlider  = false
    self.PingItem         = nil

    self.Effects = {
        ActiveGradients  = {},
        ShimmerGradients = {},
        PulseStrokes     = {}
    }

    self.RenderVars = {
        LedRotation      = 0,
        ShimmerOffset    = 0,
        PulseValue       = 0,
        ScanOffset       = 0,
        FrameSkip        = 0,
        ClosedDtAcum     = 0,
        LedRotationBtn   = 0,
        PulseTempo       = 0,
        PartAcum         = 0,
        FpsFrames        = 0,
        FpsLastClock     = clock(),
        RelogioAcumulado = 0,
        UltimoFps        = -1,
        UltimoPingStr    = "",
        UltimoClock      = "",
        UltimaData       = ""
    }

    return self
end

-- - - - - - - - - - - - - - - - - - - 
-- [3] TEMAS
-- - - - - - - - - - - - - - - - - - - 
function AstraHub:RegisterAccent(fn)
    insert(self.AccentRegistry, fn)
end

function AstraHub:IsTemaBranco()
    return self.CurrentThemeName == "Branco"
end

function AstraHub:ApplyTheme(themeName)
    local alvo
    for _, t in ipairs_(self.Themes) do
        if t.nome == themeName then
            alvo = t
            break
        end
    end
    if not alvo then
        return
    end

    self.CurrentThemeName = themeName
    self.AccentColor      = alvo.cor

    for i = #self.AccentRegistry, 1, -1 do
        local ok = pcall_(self.AccentRegistry[i])
        if not ok then
            remove(self.AccentRegistry, i)
        end
    end

    self.SaveData.theme = themeName
    self:SalvarConfig()
end

-- - - - - - - - - - - - - - - - - - - 
-- [4] SAVE
-- - - - - - - - - - - - - - - - - - - 
function AstraHub:EscreverConfigAgora()
    if not TEM_WRITEFILE then
        Env.AstraConfigSuja = true
        return false
    end

    local okEnc, encoded = pcall_(function()
        return HttpService:JSONEncode(self.SaveData)
    end)
    if not okEnc or type_(encoded) ~= "string" then
        Env.AstraConfigSuja = true
        return false
    end

    local pastaOk = self._PastaCriada
    if not pastaOk then
        if TEM_ISFOLDER then
            local okChk, existe = pcall_(isfolder, "AstraHub")
            if okChk and existe == true then
                pastaOk = true
            end
        end
        if not pastaOk and TEM_MAKEFOLDER then
            local okMk = pcall_(makefolder, "AstraHub")
            if okMk then
                if TEM_ISFOLDER then
                    local okChk2, existe2 = pcall_(isfolder, "AstraHub")
                    pastaOk = (okChk2 and existe2 == true)
                else
                    pastaOk = true
                end
            end
        elseif not pastaOk and not TEM_ISFOLDER and not TEM_MAKEFOLDER then
            pastaOk = true
        end
        self._PastaCriada = pastaOk
    end

    if not pastaOk then
        Env.AstraConfigSuja = true
        return false
    end

    local okWrite = pcall_(writefile, self.SavePath, encoded)
    if okWrite then
        Env.AstraConfigSuja = false
        return true
    end

    self._PastaCriada   = false
    Env.AstraConfigSuja = true
    return false
end

function AstraHub:SalvarConfig(imediato)
    if not TEM_WRITEFILE then
        Env.AstraConfigSuja = true
        return
    end
    if imediato then
        self._SavePendente = false
        self._SaveVersao   = self._SaveVersao + 1
        self:EscreverConfigAgora()
        return
    end

    self._SavePendente = true
    self._SaveVersao   = self._SaveVersao + 1
    local minhaVersao  = self._SaveVersao
    taskDelay(0.25, function()
        if self._SaveVersao == minhaVersao and self._SavePendente then
            self._SavePendente = false
            self:EscreverConfigAgora()
        end
    end)
end

function AstraHub:CarregarConfig()
    self._ConfigCarregado = false
    if not TEM_READFILE or not TEM_ISFILE then
        return
    end

    pcall_(function()
        if not isfile(self.SavePath) then
            return
        end
        local okRead, data = pcall_(readfile, self.SavePath)
        if not okRead or type_(data) ~= "string" or data == "" then
            return
        end
        local okDec, decoded = pcall_(function()
            return HttpService:JSONDecode(data)
        end)
        if not okDec or type_(decoded) ~= "table" then
            return
        end

        local novo = {
            theme            = "Branco",
            curaAlien        = "aggregor",
            raidAlien        = "",
            bossAlien        = "",
            bossSelecionados = {},
            censorName       = false,
            toggles          = {},
            sliders          = {},
            keys             = {}
        }
        if type_(decoded.theme) == "string" then
            for _, t in ipairs_(self.Themes) do
                if t.nome == decoded.theme then
                    novo.theme = t.nome
                    break
                end
            end
        end

        if type_(decoded.curaAlien) == "string" and ALIENS_CURA_VALIDOS[decoded.curaAlien] then
            novo.curaAlien = decoded.curaAlien
        end

        if type_(decoded.raidAlien) == "string" and ALIENS_RAID_VALIDOS[decoded.raidAlien] then
            novo.raidAlien = decoded.raidAlien
        end

        if type_(decoded.bossAlien) == "string" and ALIENS_RAID_VALIDOS[decoded.bossAlien] then
            novo.bossAlien = decoded.bossAlien
        end

        if type_(decoded.bossSelecionados) == "table" then
            for k, v in pairs_(decoded.bossSelecionados) do
                if type_(k) == "string" and BOSSES_D23_VALIDOS[k] and type_(v) == "boolean" then
                    novo.bossSelecionados[k] = v
                end
            end
        end

        if type_(decoded.censorName) == "boolean" then
            novo.censorName = decoded.censorName
        end

        if type_(decoded.toggles) == "table" then
            for tab, bag in pairs_(decoded.toggles) do
                if type_(tab) == "string" and type_(bag) == "table" then
                    novo.toggles[tab] = {}
                    for k, v in pairs_(bag) do
                        if type_(k) == "string" and type_(v) == "boolean" then
                            novo.toggles[tab][k] = v
                        end
                    end
                end
            end
        end

        if type_(decoded.sliders) == "table" then
            for tab, bag in pairs_(decoded.sliders) do
                if type_(tab) == "string" and type_(bag) == "table" then
                    novo.sliders[tab] = {}
                    for k, v in pairs_(bag) do
                        if type_(k) == "string" and EhNumeroValido(v) then
                            novo.sliders[tab][k] = v
                        end
                    end
                end
            end
        end

        if type_(decoded.keys) == "table" then
            for k, v in pairs_(decoded.keys) do
                if type_(k) == "string" and type_(v) == "boolean" then
                    novo.keys[k] = v
                end
            end
        end

        self.SaveData         = novo
        self._ConfigCarregado = true
        if Env.AstraConfigSuja ~= true then
            Env.AstraCensorName = novo.censorName
        end
        for _, t in ipairs_(self.Themes) do
            if t.nome == novo.theme then
                self.CurrentThemeName = t.nome
                self.AccentColor      = t.cor
                break
            end
        end
    end)
end

-- - - - - - - - - - - - - - - - - - - 
-- [5] CONEXOES & EFEITOS
-- - - - - - - - - - - - - - - - - - - 
function AstraHub:RegistrarConexao(conn)
    if conn then
        insert(self.Conexoes, conn)
    end
    return conn
end

function AstraHub:LimparConexoes()
    for i = #self.Conexoes, 1, -1 do
        pcall_(function() self.Conexoes[i]:Disconnect() end)
        remove(self.Conexoes, i)
    end
end

function AstraHub:CancelarInteracoesAtivas()
    for i = 1, #self._FecharInputs do
        pcall_(self._FecharInputs[i])
    end
    for i = 1, #self._CancelarArrastos do
        pcall_(self._CancelarArrastos[i])
    end
end

function AstraHub:ApplyLedEffect(parentElement, grupo)
    local grad = Instance.new("UIGradient")
    local function updateColor()
        if not grad or not grad.Parent then
            return
        end
        grad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0,    self.Colors.Bg),
            ColorSequenceKeypoint.new(0.20, self.Colors.Bg),
            ColorSequenceKeypoint.new(0.40, self.AccentColor),
            ColorSequenceKeypoint.new(0.60, self.AccentColor),
            ColorSequenceKeypoint.new(0.80, self.Colors.Bg),
            ColorSequenceKeypoint.new(1,    self.Colors.Bg)
        })
    end
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0,    self.Colors.Bg),
        ColorSequenceKeypoint.new(0.20, self.Colors.Bg),
        ColorSequenceKeypoint.new(0.40, self.AccentColor),
        ColorSequenceKeypoint.new(0.60, self.AccentColor),
        ColorSequenceKeypoint.new(0.80, self.Colors.Bg),
        ColorSequenceKeypoint.new(1,    self.Colors.Bg)
    })
    grad.Parent = parentElement

    insert(self.Effects.ActiveGradients, {
        grad  = grad,
        host  = parentElement.Parent,
        grupo = grupo or "geral"
    })
    self:RegisterAccent(updateColor)
    return grad
end

function AstraHub:RegisterPulse(stroke, base, range, grupo)
    insert(self.Effects.PulseStrokes, {
        stroke = stroke,
        host   = stroke.Parent,
        base   = base,
        range  = range,
        grupo  = grupo or "geral"
    })
end

function AstraHub:IniciarParticulas()
    local mainFrame = self.GuiElements.MainFrame
    if not self.Vivo or not mainFrame or not mainFrame.Parent or #self.Particulas > 0 then
        return
    end

    local MF_MAX = 12
    for _ = 1, MF_MAX do
        local xPos = rand(8, 92) / 100
        local yPos = rand(0, 105) / 100
        local vel  = rand(6, 13) / 100

        local p = Novo("Frame", {
            Name                   = "Particle",
            Size                   = UDim2.new(0, 3, 0, 3),
            Position               = UDim2.new(xPos, 0, yPos, 0),
            BackgroundColor3       = self.AccentColor,
            BorderSizePixel        = 0,
            BackgroundTransparency = 1,
            ZIndex                 = 1
        })
        Arredondar(p, R_PILL)
        p.Parent = mainFrame

        insert(self.Particulas, {
            frame = p,
            x     = xPos,
            y     = yPos,
            vel   = vel
        })
    end

    self:RegisterAccent(function()
        local cor = self.AccentColor
        for i = 1, #self.Particulas do
            local f = self.Particulas[i].frame
            if f and f.Parent then
                f.BackgroundColor3 = cor
            end
        end
    end)
end

function AstraHub:StartEffectsLoop()
    local estavaAberto = false

    local conn = RunService.Heartbeat:Connect(function(dt)
        local GuiEl     = self.GuiElements
        local ScreenGui = GuiEl.ScreenGui
        if not self.Vivo or not ScreenGui or not ScreenGui.Parent then
            if self.RenderConnection then
                pcall_(function() self.RenderConnection:Disconnect() end)
                self.RenderConnection = nil
            end
            return
        end

        local Effects   = self.Effects
        local RVar      = self.RenderVars
        RVar.FrameSkip  = RVar.FrameSkip + 1
        RVar.PulseTempo = RVar.PulseTempo + dt

        local mainFrame = GuiEl.MainFrame
        local isOpen    = mainFrame and mainFrame.Parent and mainFrame.Visible

        if isOpen and not estavaAberto then
            RVar.RelogioAcumulado = 1
            RVar.PartAcum         = 0
            RVar.ClosedDtAcum     = 0
        end
        estavaAberto = isOpen

        RVar.FpsFrames = RVar.FpsFrames + 1
        local agora    = clock()
        local delta    = agora - RVar.FpsLastClock

        if delta >= 0.5 then
            local fps         = floor((RVar.FpsFrames / delta) + 0.5)
            RVar.FpsFrames    = 0
            RVar.FpsLastClock = agora

            if isOpen then
                local ping = 0
                if self.Player then
                    pcall_(function()
                        local raw = self.Player:GetNetworkPing()
                        if raw and raw > 0 then
                            ping = floor((raw * 1000) + 0.5)
                        end
                    end)
                end

                if ping <= 0 then
                    local item = self.PingItem
                    if not item then
                        pcall_(function()
                            item          = Stats.Network.ServerStatsItem["Data Ping"]
                            self.PingItem = item
                        end)
                    end

                    if item then
                        pcall_(function()
                            local v = item:GetValue()
                            if v and v > 0 then
                                ping = floor(v + 0.5)
                            end
                        end)

                        if ping <= 0 then
                            pcall_(function()
                                local s = item:GetValueString()
                                if s then
                                    local num = tonumber_(match(s, "(%d+%.?%d*)"))
                                    if num and num > 0 then
                                        ping = floor(num + 0.5)
                                    end
                                end
                            end)
                        end
                    end
                end

                local pingStr   = (ping > 0) and (ping .. " ms") or "--"
                local StatsText = GuiEl.StatsText
                if StatsText and StatsText.Parent then
                    if fps ~= RVar.UltimoFps or pingStr ~= RVar.UltimoPingStr then
                        RVar.UltimoFps     = fps
                        RVar.UltimoPingStr = pingStr
                        StatsText.Text     = fmt("FPS: %d | %s", fps, pingStr)
                    end
                end

                RVar.RelogioAcumulado = RVar.RelogioAcumulado + delta
                if RVar.RelogioAcumulado >= 1 then
                    RVar.RelogioAcumulado = 0

                    local horaAtual = date("%H:%M")
                    local dataAtual = date("%d/%m/%y")

                    local ClockText = GuiEl.ClockText
                    local DateText  = GuiEl.DateText
                    if ClockText and ClockText.Parent and horaAtual ~= RVar.UltimoClock then
                        RVar.UltimoClock = horaAtual
                        ClockText.Text   = "🕒 " .. horaAtual
                    end
                    if DateText and DateText.Parent and dataAtual ~= RVar.UltimaData then
                        RVar.UltimaData = dataAtual
                        DateText.Text   = dataAtual
                    end
                end
            end
        end

        if not isOpen then
            RVar.ClosedDtAcum = RVar.ClosedDtAcum + dt
            if RVar.FrameSkip % 2 ~= 0 then
                return
            end
            local edtBtn        = RVar.ClosedDtAcum
            RVar.ClosedDtAcum   = 0
            RVar.LedRotationBtn = (RVar.LedRotationBtn + edtBtn * 70) % 360
            RVar.ShimmerOffset  = RVar.ShimmerOffset + (edtBtn * 0.9)
            if RVar.ShimmerOffset > 1 then
                RVar.ShimmerOffset = -1
            end
            RVar.PulseValue = (sin(RVar.PulseTempo * 2) + 1) * 0.5

            for i = #Effects.ActiveGradients, 1, -1 do
                local entry = Effects.ActiveGradients[i]
                local g     = entry.grad
                if g and g.Parent then
                    if entry.grupo == "OpenBtn" and entry.host and entry.host.Visible then
                        g.Rotation = RVar.LedRotationBtn
                    end
                else
                    remove(Effects.ActiveGradients, i)
                end
            end

            for i = #Effects.ShimmerGradients, 1, -1 do
                local entry = Effects.ShimmerGradients[i]
                local s     = entry.grad
                if s and s.Parent then
                    if entry.grupo == "OpenBtn" and entry.host and entry.host.Visible then
                        s.Offset = Vector2.new(RVar.ShimmerOffset, 0)
                    end
                else
                    remove(Effects.ShimmerGradients, i)
                end
            end

            for i = #Effects.PulseStrokes, 1, -1 do
                local s = Effects.PulseStrokes[i]
                if s.stroke and s.stroke.Parent then
                    if s.grupo == "OpenBtn" and s.host and s.host.Visible then
                        s.stroke.Transparency = s.base + (RVar.PulseValue * s.range)
                    end
                else
                    remove(Effects.PulseStrokes, i)
                end
            end
            return
        end

        RVar.LedRotation    = (RVar.LedRotation    + dt * 70) % 360
        RVar.LedRotationBtn = (RVar.LedRotationBtn + dt * 70) % 360
        RVar.ShimmerOffset  = RVar.ShimmerOffset + (dt * 0.9)
        if RVar.ShimmerOffset > 1 then
            RVar.ShimmerOffset = -1
        end
        RVar.PulseValue = (sin(RVar.PulseTempo * 2) + 1) * 0.5

        for i = #Effects.ActiveGradients, 1, -1 do
            local entry = Effects.ActiveGradients[i]
            local g     = entry.grad
            if g and g.Parent then
                if entry.host and entry.host.Visible then
                    g.Rotation = (entry.grupo == "OpenBtn") and RVar.LedRotationBtn or RVar.LedRotation
                end
            else
                remove(Effects.ActiveGradients, i)
            end
        end

        for i = #Effects.ShimmerGradients, 1, -1 do
            local entry = Effects.ShimmerGradients[i]
            local s     = entry.grad
            if s and s.Parent then
                if entry.host and entry.host.Visible then
                    s.Offset = Vector2.new(RVar.ShimmerOffset, 0)
                end
            else
                remove(Effects.ShimmerGradients, i)
            end
        end

        for i = #Effects.PulseStrokes, 1, -1 do
            local s = Effects.PulseStrokes[i]
            if s.stroke and s.stroke.Parent then
                if s.host and s.host.Visible then
                    s.stroke.Transparency = s.base + (RVar.PulseValue * s.range)
                end
            else
                remove(Effects.PulseStrokes, i)
            end
        end

        local divGrad = GuiEl.DividerGlowGrad
        if divGrad and divGrad.Parent then
            RVar.ScanOffset = (RVar.ScanOffset + dt * 0.35) % 2
            local pos = RVar.ScanOffset
            if pos > 1 then
                pos = 2 - pos
            end
            divGrad.Offset = Vector2.new(0, pos * 0.5 - 0.25)
        end

        local parts = self.Particulas
        if #parts > 0 then
            RVar.PartAcum = RVar.PartAcum + dt
            if RVar.PartAcum >= 0.033 then
                local step    = min(RVar.PartAcum, 0.1)
                RVar.PartAcum = 0
                for i = 1, #parts do
                    local st = parts[i]
                    local f  = st.frame
                    if f and f.Parent then
                        local y = st.y - st.vel * step
                        if y <= -0.05 then
                            st.x   = rand(8, 92) / 100
                            y      = 1.05
                            st.vel = rand(6, 13) / 100
                        end
                        st.y = y

                        local transp
                        if y > 0.90 then
                            transp = 0.3 + clamp((y - 0.90) / 0.15, 0, 1) * 0.7
                        elseif y < 0.15 then
                            transp = 0.3 + clamp((0.15 - y) / 0.20, 0, 1) * 0.7
                        else
                            transp = 0.3
                        end

                        f.Position               = UDim2.new(st.x, 0, y, 0)
                        f.BackgroundTransparency = transp
                    end
                end
            end
        end
    end)

    self.RenderConnection = conn
    self:RegistrarConexao(conn)
end

-- - - - - - - - - - - - - - - - - - - 
-- [6] HELPERS
-- - - - - - - - - - - - - - - - - - - 
function AstraHub:ObterEscalaEfetiva(pageScale)
    local mainScale = self.GuiElements.MainScale
    local ms        = mainScale and mainScale.Scale or 1
    local ps        = pageScale and pageScale.Scale or 1
    return ms * ps
end

function AstraHub:SincronizarLayouts()
    for i = 1, #self._PosMount do
        pcall_(self._PosMount[i])
    end
end

function AstraHub:AtualizarIndicadorAba(animar)
    local globalInd = self.GuiElements.GlobalIndicator
    local overlay   = self.GuiElements.SidebarOverlay
    local entry     = self.TabEntries[self.ActiveTab]
    if not globalInd or not overlay or not entry or not entry.btn or not entry.btn.Parent then
        return
    end

    local escala = self:ObterEscalaEfetiva(nil)
    if escala < 0.05 then
        return
    end

    local targetY = (entry.btn.AbsolutePosition.Y - overlay.AbsolutePosition.Y) / escala
    local posAlvo = UDim2.new(0, 4, 0, targetY + 8)

    if self._IndTween then
        pcall_(function() self._IndTween:Cancel() end)
        self._IndTween = nil
    end

    if animar then
        self._IndTween = TweenService:Create(globalInd, self.Anims.Smooth, { Position = posAlvo })
        self._IndTween:Play()
    else
        globalInd.Position = posAlvo
    end
end

function AstraHub:CalcularPosicaoSegura(target, posBase, overrideSize)
    local screenGui = self.GuiElements.ScreenGui
    if not target or not screenGui or not screenGui.Parent then
        return posBase
    end

    local vp    = screenGui.AbsoluteSize
    local tSize = overrideSize or target.AbsoluteSize
    if vp.X <= 0 or vp.Y <= 0 or tSize.X <= 0 or tSize.Y <= 0 then
        return posBase
    end

    local insetTL, insetBR = ObterInsetSeguro()
    local pad              = 4
    local minX             = max(pad, insetTL.X)
    local maxX             = max(minX, vp.X - tSize.X - max(pad, insetBR.X))
    local minY             = max(pad, insetTL.Y)
    local maxY             = max(minY, vp.Y - tSize.Y - max(pad, insetBR.Y))

    local anchor  = target.AnchorPoint
    local originX = posBase.X.Scale * vp.X
    local originY = posBase.Y.Scale * vp.Y
    local left    = clamp(originX + posBase.X.Offset - (anchor.X * tSize.X), minX, maxX)
    local top     = clamp(originY + posBase.Y.Offset - (anchor.Y * tSize.Y), minY, maxY)
    local offX    = left - originX + (anchor.X * tSize.X)
    local offY    = top  - originY + (anchor.Y * tSize.Y)

    return UDim2.new(posBase.X.Scale, offX, posBase.Y.Scale, offY)
end

function AstraHub:AtualizarEscalaResponsiva(apenasCalcular)
    local screenGui = self.GuiElements.ScreenGui
    local mainFrame = self.GuiElements.MainFrame
    local mainScale = self.GuiElements.MainScale
    if not screenGui or not screenGui.Parent or not mainFrame or not mainScale then
        return
    end

    local vp = screenGui.AbsoluteSize
    if vp.X <= 0 or vp.Y <= 0 then
        self.TargetScale = 1
        return
    end

    local insetTL, insetBR = ObterInsetSeguro()
    local dispW            = max(1, vp.X - insetTL.X - insetBR.X - 16)
    local dispH            = max(1, vp.Y - insetTL.Y - insetBR.Y - 16)
    self.TargetScale       = clamp(min(1, dispW / BASE_W, dispH / BASE_H), 0.55, 1)

    local tamanhoBase = Vector2.new(BASE_W * self.TargetScale, BASE_H * self.TargetScale)
    if apenasCalcular then
        mainFrame.Position = self:CalcularPosicaoSegura(mainFrame, mainFrame.Position, tamanhoBase)
        return
    end

    if not self.IsAnimating and mainFrame.Visible then
        mainScale.Scale    = self.TargetScale
        mainFrame.Position = self:CalcularPosicaoSegura(mainFrame, mainFrame.Position, tamanhoBase)
    end
end

function AstraHub:CreateSwitch(parent, position, baseZ)
    local z = baseZ or 5

    local SwitchBG = Novo("Frame", {
        Name             = "SwitchBackground",
        Size             = UDim2.new(0, 36, 0, 20),
        Position         = position,
        BackgroundColor3 = self.Colors.TrackOff,
        ZIndex           = z
    })
    Arredondar(SwitchBG, R_PILL)

    local SwitchGradient = Novo("UIGradient", {
        Rotation = 90,
        Color    = C_SEQ_SWITCH,
        Enabled  = false
    }, SwitchBG)

    local ShadowCore = Novo("Frame", {
        Name                   = "Shadow",
        Size                   = UDim2.new(0, 16, 0, 16),
        Position               = UDim2.new(0, 2, 0, 3),
        BackgroundColor3       = C_BLACK,
        BackgroundTransparency = 0.35,
        BorderSizePixel        = 0,
        ZIndex                 = z + 1
    })
    Arredondar(ShadowCore, R_PILL)
    ShadowCore.Parent = SwitchBG

    local SwitchKnob = Novo("Frame", {
        Name            = "Knob",
        Size            = UDim2.new(0, 16, 0, 16),
        Position        = UDim2.new(0, 2, 0, 2),
        BorderSizePixel = 0,
        ZIndex          = z + 2
    })
    Arredondar(SwitchKnob, R_PILL)

    local SwitchKnobStroke
    if self:IsTemaBranco() then
        SwitchKnob.BackgroundColor3 = C_BLACK
        SwitchKnobStroke = Novo("UIStroke", {
            Color           = C_WHITE,
            Thickness       = 1.2,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        }, SwitchKnob)
    else
        SwitchKnob.BackgroundColor3 = C_KNOB_OFF
    end

    SwitchKnob.Parent = SwitchBG
    SwitchBG.Parent   = parent

    local toggled       = false
    local versaoCor     = 0
    local tweenCorAtual = nil

    local function aplicarCor()
        versaoCor         = versaoCor + 1
        local minhaVersao = versaoCor

        if tweenCorAtual then
            pcall_(function() tweenCorAtual:Cancel() end)
        end

        local corAlvo = toggled and self.AccentColor or self.Colors.TrackOff
        tweenCorAtual = TweenService:Create(SwitchBG, self.Anims.Smooth, { BackgroundColor3 = corAlvo })
        tweenCorAtual:Play()

        tweenCorAtual.Completed:Connect(function()
            if minhaVersao ~= versaoCor or not SwitchBG or not SwitchBG.Parent then
                return
            end
            SwitchBG.BackgroundColor3 = toggled and self.AccentColor or self.Colors.TrackOff
        end)
    end

    return {
        SetState = function(ativo, instantaneo)
            toggled = (ativo == true)
            if instantaneo then
                versaoCor = versaoCor + 1
                if tweenCorAtual then
                    pcall_(function() tweenCorAtual:Cancel() end)
                end
                SwitchBG.BackgroundColor3   = toggled and self.AccentColor or self.Colors.TrackOff
                SwitchKnob.Position         = toggled and UDim2.new(0, 18, 0, 2) or UDim2.new(0, 2, 0, 2)
                ShadowCore.Position         = toggled and UDim2.new(0, 18, 0, 3) or UDim2.new(0, 2, 0, 3)
                SwitchGradient.Enabled      = toggled
                SwitchKnob.BackgroundColor3 = self:IsTemaBranco() and C_BLACK or (toggled and self.Colors.TextMain or C_KNOB_OFF)
            else
                aplicarCor()
                SwitchGradient.Enabled = toggled
                TweenService:Create(SwitchKnob, self.Anims.Smooth, {
                    BackgroundColor3 = self:IsTemaBranco() and C_BLACK or (toggled and self.Colors.TextMain or C_KNOB_OFF)
                }):Play()
                TweenService:Create(SwitchKnob, self.Anims.Spring, {
                    Position = toggled and UDim2.new(0, 18, 0, 2) or UDim2.new(0, 2, 0, 2)
                }):Play()
                TweenService:Create(ShadowCore, self.Anims.Spring, {
                    Position = toggled and UDim2.new(0, 18, 0, 3) or UDim2.new(0, 2, 0, 3)
                }):Play()
            end
        end,
        UpdateTheme = function()
            if SwitchBG and SwitchBG.Parent then
                aplicarCor()
            end
            if not SwitchKnob or not SwitchKnob.Parent then
                return
            end
            if self:IsTemaBranco() then
                if not SwitchKnobStroke then
                    SwitchKnobStroke = Novo("UIStroke", {
                        Color           = C_WHITE,
                        Thickness       = 1.2,
                        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                    }, SwitchKnob)
                else
                    SwitchKnobStroke.Color = C_WHITE
                end
                SwitchKnob.BackgroundColor3 = C_BLACK
            else
                if SwitchKnobStroke and SwitchKnobStroke.Parent then
                    SwitchKnobStroke:Destroy()
                    SwitchKnobStroke = nil
                end
                SwitchKnob.BackgroundColor3 = toggled and self.Colors.TextMain or C_KNOB_OFF
            end
        end
    }
end

function AstraHub:ConectarFeedbackEscala(btn, scaleObj, hoverScale, pressScale)
    local hovering  = false
    local pressConn = nil
    local pressInp  = nil

    local function limparPress()
        pressInp = nil
        if pressConn then
            pressConn:Disconnect()
            pressConn = nil
        end
    end

    btn.MouseEnter:Connect(function()
        hovering = true
        if hoverScale and hoverScale ~= 1 and scaleObj and scaleObj.Parent then
            TweenService:Create(scaleObj, self.Anims.Fast, { Scale = hoverScale }):Play()
        end
    end)

    btn.MouseLeave:Connect(function()
        hovering = false
        limparPress()
        if scaleObj and scaleObj.Parent then
            TweenService:Create(scaleObj, self.Anims.Fast, { Scale = 1 }):Play()
        end
    end)

    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            limparPress()
            pressInp = input
            if scaleObj and scaleObj.Parent then
                TweenService:Create(scaleObj, self.Anims.Fast, { Scale = pressScale }):Play()
            end

            pressConn = input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End
                    or input.UserInputState == Enum.UserInputState.Cancel then
                    local eraTouch = (input.UserInputType == Enum.UserInputType.Touch)
                    limparPress()
                    if eraTouch then
                        hovering = false
                    end
                    if scaleObj and scaleObj.Parent then
                        TweenService:Create(scaleObj, self.Anims.Spring, { Scale = hovering and (hoverScale or 1) or 1 }):Play()
                    end
                end
            end)
        end
    end)

    btn.MouseButton1Up:Connect(function()
        if pressInp then
            limparPress()
        end
        if scaleObj and scaleObj.Parent then
            TweenService:Create(scaleObj, self.Anims.Spring, { Scale = hovering and (hoverScale or 1) or 1 }):Play()
        end
    end)

    btn.Destroying:Connect(limparPress)
end

function AstraHub:MakeDraggable(guiObject, moveTarget, canDragFn, onDragState)
    local target        = moveTarget or guiObject
    local dragged       = false
    local dragging      = false
    local dragInput     = nil
    local dragStart     = nil
    local startPos      = nil
    local endConnection = nil

    local function encerrarArrasto()
        if dragging and onDragState then
            onDragState(false)
        end
        dragging  = false
        dragInput = nil
        if endConnection then
            endConnection:Disconnect()
            endConnection = nil
        end
    end

    guiObject.InputBegan:Connect(function(input)
        if canDragFn and not canDragFn() then
            return
        end
        if not dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            dragging, dragInput, dragStart, startPos = true, input, input.Position, target.Position
            dragged = false
            if onDragState then
                onDragState(true)
            end
            if endConnection then
                endConnection:Disconnect()
            end
            endConnection = input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End
                    or input.UserInputState == Enum.UserInputState.Cancel then
                    encerrarArrasto()
                end
            end)
        end
    end)

    local dragConnection = UserInputService.InputChanged:Connect(function(input)
        if not dragging or not target or not target.Parent then
            return
        end
        if canDragFn and not canDragFn() then
            encerrarArrasto()
            return
        end
        if not EhMesmoInputArrasto(dragInput, input) then
            return
        end

        local delta = input.Position - dragStart
        if abs(delta.X) > 8 or abs(delta.Y) > 8 then
            dragged = true
        end

        local posBase = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
        target.Position = self:CalcularPosicaoSegura(target, posBase)
    end)
    self:RegistrarConexao(dragConnection)

    guiObject.Destroying:Connect(function()
        encerrarArrasto()
        if dragConnection then
            dragConnection:Disconnect()
        end
    end)

    return function()
        return dragged
    end
end

function AstraHub:ReconciliarBotoes()
    local mf = self.GuiElements.MainFrame
    local ob = self.GuiElements.OpenBtn
    local ms = self.GuiElements.MainScale
    local os = self.GuiElements.OpenScale
    if not mf or not ob or not mf.Parent or not ob.Parent or self.IsAnimating then
        return
    end

    if mf.Visible and ob.Visible then
        ob.Visible = false
    elseif not mf.Visible and not ob.Visible then
        if os then
            os.Scale = 1
        end
        ob.Visible = true
    end

    if mf.Visible and ms and ms.Scale < 0.05 then
        ms.Scale = self.TargetScale
    elseif ob.Visible and os and os.Scale < 0.05 then
        os.Scale = 1
    end
end

-- - - - - - - - - - - - - - - - - - - 
-- [7] ABAS
-- - - - - - - - - - - - - - - - - - - 
function AstraHub:CreateTab(tabName, iconId, layoutOrder)
    local sidebar     = self.GuiElements.Sidebar
    local contentArea = self.GuiElements.ContentArea

    if self.TabEntries[tabName] then
        warn("[ASTRA] Aba duplicada ignorada: " .. tostring_(tabName))
        return self.Pages[tabName]
    end

    self._TabOrder = self._TabOrder + 1
    local ordem    = (type_(layoutOrder) == "number") and layoutOrder or self._TabOrder

    local TabBtn = Novo("TextButton", {
        Name                   = "Tab_" .. tabName,
        LayoutOrder            = ordem,
        Size                   = UDim2.new(1, -6, 0, 32),
        BackgroundColor3       = self.Colors.Item,
        BackgroundTransparency = 1,
        Text                   = "",
        AutoButtonColor        = false,
        ZIndex                 = 4
    })
    Arredondar(TabBtn, R_10)

    local TextFrame = Novo("Frame", {
        Name                   = "TextFrame",
        Size                   = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        ZIndex                 = 4
    })
    Novo("UIPadding", { PaddingLeft = UDim.new(0, 34) }, TextFrame)

    local TabLabel = Novo("TextLabel", {
        Name                   = "Label",
        Size                   = UDim2.new(1, -6, 1, 0),
        BackgroundTransparency = 1,
        Text                   = tabName,
        TextColor3             = self.Colors.TextSub,
        Font                   = FONT_BOLD,
        TextSize               = 11,
        TextXAlignment         = Enum.TextXAlignment.Left,
        TextTruncate           = Enum.TextTruncate.AtEnd,
        ZIndex                 = 4
    }, TextFrame)
    TextFrame.Parent = TabBtn

    local isImage = (type_(iconId) == "string" and sub(iconId, 1, 13) == "rbxassetid://")
    local TabIcon
    if isImage then
        TabIcon = Novo("ImageLabel", {
            Name                   = "Icon",
            Size                   = UDim2.new(0, 18, 0, 18),
            Position               = UDim2.new(0, 11, 0.5, -9),
            BackgroundTransparency = 1,
            Image                  = iconId,
            ImageColor3            = self.Colors.TextSub,
            ZIndex                 = 4
        }, TabBtn)
    else
        TabIcon = Novo("TextLabel", {
            Name                   = "Icon",
            Size                   = UDim2.new(0, 18, 0, 18),
            Position               = UDim2.new(0, 11, 0.5, -9),
            BackgroundTransparency = 1,
            Text                   = iconId,
            TextColor3             = self.Colors.TextSub,
            Font                   = FONT_BOLD,
            TextSize               = 16,
            TextXAlignment         = Enum.TextXAlignment.Center,
            TextYAlignment         = Enum.TextYAlignment.Center,
            ZIndex                 = 4
        }, TabBtn)
    end
    TabBtn.Parent = sidebar

    local Page = Novo("ScrollingFrame", {
        Name                       = "Page_" .. tabName,
        Size                       = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency     = 1,
        ScrollBarThickness         = 1,
        ScrollBarImageTransparency = 0.5,
        ScrollBarImageColor3       = self.AccentColor,
        BorderSizePixel            = 0,
        Visible                    = false,
        ZIndex                     = 4,
        ElasticBehavior            = Enum.ElasticBehavior.WhenScrollable
    })
    self:RegisterAccent(function()
        if Page and Page.Parent then
            Page.ScrollBarImageColor3 = self.AccentColor
        end
    end)

    local PageScale = Novo("UIScale", { Scale = 1 }, Page)
    Novo("UIPadding", {
        PaddingLeft   = UDim.new(0, 10),
        PaddingRight  = UDim.new(0, 10),
        PaddingTop    = UDim.new(0, 10),
        PaddingBottom = UDim.new(0, 10)
    }, Page)

    local PageLayout = Novo("UIListLayout", {
        Padding             = UDim.new(0, 12),
        HorizontalAlignment = Enum.HorizontalAlignment.Center
    }, Page)

    local function syncPageCanvas()
        if not Page or not Page.Parent then
            return
        end
        local escala = self:ObterEscalaEfetiva(PageScale)
        if escala < 0.05 then
            return
        end
        Page.CanvasSize = UDim2.new(0, 0, 0, (PageLayout.AbsoluteContentSize.Y / escala) + 20)
    end
    self:RegistrarConexao(PageLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncPageCanvas))
    insert(self._PosMount, syncPageCanvas)

    Page.Parent         = contentArea
    self.Pages[tabName] = Page

    local entry = {
        btn        = TabBtn,
        tf         = TextFrame,
        label      = TabLabel,
        icon       = TabIcon,
        isImage    = isImage,
        page       = Page,
        scale      = PageScale,
        syncExtras = {}
    }
    self.TabEntries[tabName] = entry

    TabBtn.MouseEnter:Connect(function()
        if self.ActiveTab ~= tabName then
            TweenService:Create(TextFrame, self.Anims.Fast, { Position = UDim2.new(0, 3, 0, 0) }):Play()
        end
    end)
    TabBtn.MouseLeave:Connect(function()
        if self.ActiveTab ~= tabName then
            TweenService:Create(TextFrame, self.Anims.Fast, { Position = UDim2.new(0, 0, 0, 0) }):Play()
        end
    end)

    TabBtn.MouseButton1Click:Connect(function()
        if self.ActiveTab == tabName then
            return
        end

        self:CancelarInteracoesAtivas()

        local prev = self.TabEntries[self.ActiveTab]
        if prev then
            prev.page.Visible = false
            TweenService:Create(prev.btn, self.Anims.Fast, { BackgroundTransparency = 1 }):Play()
            TweenService:Create(prev.label, self.Anims.Fast, { TextColor3 = self.Colors.TextSub }):Play()
            TweenService:Create(prev.tf, self.Anims.Fast, { Position = UDim2.new(0, 0, 0, 0) }):Play()
            if prev.isImage then
                TweenService:Create(prev.icon, self.Anims.Fast, { ImageColor3 = self.Colors.TextSub }):Play()
            else
                TweenService:Create(prev.icon, self.Anims.Fast, { TextColor3 = self.Colors.TextSub }):Play()
            end
        end

        self.ActiveTab  = tabName
        Page.Visible    = true
        Page.Position   = UDim2.new(0, 15, 0, 0)
        PageScale.Scale = 0.95

        self:AtualizarIndicadorAba(true)
        syncPageCanvas()
        for i = 1, #entry.syncExtras do
            pcall_(entry.syncExtras[i])
        end

        TweenService:Create(TabBtn, self.Anims.Fast, { BackgroundTransparency = 0 }):Play()
        TweenService:Create(TabLabel, self.Anims.Fast, { TextColor3 = self.Colors.TextMain }):Play()
        TweenService:Create(TextFrame, self.Anims.Fast, { Position = UDim2.new(0, 3, 0, 0) }):Play()
        if isImage then
            TweenService:Create(TabIcon, self.Anims.Fast, { ImageColor3 = self.Colors.TextMain }):Play()
        else
            TweenService:Create(TabIcon, self.Anims.Fast, { TextColor3 = self.Colors.TextMain }):Play()
        end
        TweenService:Create(Page, self.Anims.Smooth, { Position = UDim2.new(0, 0, 0, 0) }):Play()
        TweenService:Create(PageScale, self.Anims.Spring, { Scale = 1 }):Play()
    end)

    if self.ActiveTab == nil then
        self.ActiveTab                = tabName
        Page.Visible                  = true
        TabBtn.BackgroundTransparency = 0
        TabLabel.TextColor3           = self.Colors.TextMain
        TextFrame.Position            = UDim2.new(0, 3, 0, 0)
        if isImage then
            TabIcon.ImageColor3 = self.Colors.TextMain
        else
            TabIcon.TextColor3 = self.Colors.TextMain
        end
    end

    return Page
end

-- - - - - - - - - - - - - - - - - - - 
-- [8] TOGGLES
-- - - - - - - - - - - - - - - - - - - 
function AstraHub:CreateToggle(tabName, name, desc, callback)
    local targetPage = self.Pages[tabName]
    if not targetPage then
        return
    end

    local ToggleFrame = Novo("Frame", {
        Name             = "Toggle_" .. name,
        Size             = UDim2.new(1, 0, 0, 56),
        BackgroundColor3 = self.Colors.Item,
        BorderSizePixel  = 0,
        ZIndex           = 5
    })
    Arredondar(ToggleFrame, R_12)

    local ToggleAura = Novo("UIStroke", {
        Color           = self.AccentColor,
        Thickness       = 1.2,
        Transparency    = 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    }, ToggleFrame)
    self:RegisterAccent(function()
        if ToggleAura and ToggleAura.Parent then
            ToggleAura.Color = self.AccentColor
        end
    end)

    local ToggleScale = Novo("UIScale", nil, ToggleFrame)

    Novo("TextLabel", {
        Name                   = "Title",
        Size                   = UDim2.new(1, -66, 0, 17),
        Position               = UDim2.new(0, 12, 0, 10),
        BackgroundTransparency = 1,
        Text                   = name,
        TextColor3             = self.Colors.TextMain,
        Font                   = FONT_BLACK,
        TextSize               = 12,
        TextXAlignment         = Enum.TextXAlignment.Left,
        TextTruncate           = Enum.TextTruncate.AtEnd,
        ZIndex                 = 5
    }, ToggleFrame)

    Novo("TextLabel", {
        Name                   = "Desc",
        Size                   = UDim2.new(1, -66, 0, 16),
        Position               = UDim2.new(0, 12, 0, 28),
        BackgroundTransparency = 1,
        Text                   = desc,
        TextColor3             = self.Colors.TextSub,
        Font                   = FONT_MEDIUM,
        TextSize               = 10,
        TextXAlignment         = Enum.TextXAlignment.Left,
        TextYAlignment         = Enum.TextYAlignment.Center,
        TextWrapped            = false,
        TextTruncate           = Enum.TextTruncate.AtEnd,
        ZIndex                 = 5
    }, ToggleFrame)

    local sw = self:CreateSwitch(ToggleFrame, UDim2.new(1, -46, 0.5, -10), 5)

    local Button = Novo("TextButton", {
        Name                   = "InteractButton",
        Size                   = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text                   = "",
        AutoButtonColor        = false,
        ZIndex                 = 8
    }, ToggleFrame)

    ToggleFrame.Parent = targetPage

    local toggled     = false
    local jaInteragiu = false

    self:ConectarFeedbackEscala(Button, ToggleScale, 1.02, 0.95)

    Button.MouseButton1Click:Connect(function()
        jaInteragiu = true
        toggled     = not toggled
        sw.SetState(toggled, false)
        TweenService:Create(ToggleAura, self.Anims.Smooth, { Transparency = toggled and 0.4 or 1 }):Play()

        self.SaveData.toggles[tabName]       = self.SaveData.toggles[tabName] or {}
        self.SaveData.toggles[tabName][name] = toggled
        self:SalvarConfig()

        if callback then
            taskSpawn(function()
                local ok, err = pcall_(callback, toggled)
                if not ok then
                    warn("[ASTRA] Erro em '" .. name .. "': " .. tostring_(err))
                end
            end)
        end
    end)

    self:RegisterAccent(function()
        sw.UpdateTheme()
    end)

    local salvo = self.SaveData.toggles[tabName]
    if type_(salvo) == "table" and salvo[name] == true then
        toggled                 = true
        ToggleAura.Transparency = 0.4
        sw.SetState(true, true)
        if callback then
            insert(self._InitCallbacks, function()
                if jaInteragiu then
                    return
                end
                local ok, err = pcall_(callback, toggled)
                if not ok then
                    warn("[ASTRA] Erro em '" .. name .. "': " .. tostring_(err))
                end
            end)
        end
    end
end

-- - - - - - - - - - - - - - - - - - - 
-- [9] MINI SLIDER
-- - - - - - - - - - - - - - - - - - - 
function AstraHub:CreateMiniSlider(parentCard, targetPage, tabName, cfg, isEnabledFn, updaters)
    local labelText = cfg.label
    local saveKey   = cfg.saveKey or labelText
    local rowPrefix = cfg.rowPrefix or "MiniRow_"
    local minVal    = EhNumeroValido(cfg.min) and cfg.min or 0
    local maxVal    = EhNumeroValido(cfg.max) and cfg.max or 100
    if maxVal < minVal then
        minVal, maxVal = maxVal, minVal
    end

    local PASSO     = (EhNumeroValido(cfg.passo) and cfg.passo > 0) and cfg.passo or 1
    local sufixo    = (type_(cfg.sufixo) == "string") and cfg.sufixo or ""
    local validarFn = (type_(cfg.validar) == "function") and cfg.validar or nil
    local aoMudar   = (type_(cfg.aoMudar) == "function") and cfg.aoMudar or nil
    local aoSoltar  = (type_(cfg.aoSoltar) == "function") and cfg.aoSoltar or nil

    local ehInteiro = (PASSO >= 1 and floor(PASSO) == PASSO)
    local casasDec  = 0
    if not ehInteiro then
        local ponto = match(tostring_(PASSO), "%.(%d+)")
        casasDec    = ponto and #ponto or 1
    end

    local function normalizarMini(v)
        local c = clamp(v, minVal, maxVal)
        if ehInteiro then
            return floor(c + 0.5)
        end
        return tonumber_(fmt("%." .. casasDec .. "f", c)) or c
    end

    local function aplicarValidacao(v)
        local n = normalizarMini(v)
        if validarFn then
            local okV, res = pcall_(validarFn, n)
            if okV and EhNumeroValido(res) then
                n = normalizarMini(res)
            end
        end
        return n
    end

    local function formatarPuro(v)
        if ehInteiro then
            return tostring_(floor(v + 0.5))
        end
        return fmt("%." .. casasDec .. "f", v)
    end

    local function formatarExibicao(v)
        return formatarPuro(v) .. sufixo
    end

    local valorAtual          = normalizarMini(EhNumeroValido(cfg.valor) and cfg.valor or minVal)
    local range               = maxVal - minVal
    local dragging            = false
    local cancelarArrastoMini = nil

    local Row = Novo("Frame", {
        Name                   = rowPrefix .. labelText,
        Size                   = UDim2.new(1, -24, 0, 22),
        Position               = UDim2.new(0, 12, 0, cfg.yPos),
        BackgroundTransparency = 1,
        ZIndex                 = 6
    })

    Novo("TextLabel", {
        Name                   = "Label",
        Size                   = UDim2.new(0, 56, 1, 0),
        Position               = UDim2.new(0, 0, 0, 0),
        BackgroundTransparency = 1,
        Text                   = labelText,
        TextColor3             = self.Colors.TextSub,
        Font                   = FONT_BOLD,
        TextSize               = 10,
        TextXAlignment         = Enum.TextXAlignment.Left,
        ZIndex                 = 7
    }, Row)

    local Track = Novo("Frame", {
        Name             = "Track",
        Size             = UDim2.new(1, -126, 0, 6),
        Position         = UDim2.new(0, 60, 0.5, -3),
        BackgroundColor3 = self.Colors.TrackOff,
        BorderSizePixel  = 0,
        ZIndex           = 7
    })
    Arredondar(Track, R_PILL)

    local Fill = Novo("Frame", {
        Name             = "Fill",
        Size             = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = self.AccentColor,
        BorderSizePixel  = 0,
        ZIndex           = 8
    })
    Arredondar(Fill, R_PILL)
    Fill.Parent = Track

    local isBrancoInit = self:IsTemaBranco()
    local Knob = Novo("Frame", {
        Name             = "Knob",
        Size             = UDim2.new(0, 12, 0, 12),
        Position         = UDim2.new(0, 0, 0.5, 0),
        AnchorPoint      = Vector2.new(0.5, 0.5),
        BackgroundColor3 = isBrancoInit and C_BLACK or C_WHITE,
        BorderSizePixel  = 0,
        ZIndex           = 9
    })
    Arredondar(Knob, R_PILL)

    local KnobStroke = Novo("UIStroke", {
        Color           = isBrancoInit and C_WHITE or self.AccentColor,
        Thickness       = isBrancoInit and 1.5 or 2.2,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    }, Knob)
    Knob.Parent  = Track
    Track.Parent = Row

    local ValorBox = Novo("Frame", {
        Name             = "ValorBox",
        Size             = UDim2.new(0, 48, 0, 18),
        Position         = UDim2.new(1, -48, 0.5, -9),
        BackgroundColor3 = self.Colors.BgDeep,
        BorderSizePixel  = 0,
        ZIndex           = 7
    })
    Arredondar(ValorBox, R_6)

    local ValorBoxStroke = Novo("UIStroke", {
        Color           = self.AccentColor,
        Thickness       = 1,
        Transparency    = 0.65,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    }, ValorBox)

    local ValorText = Novo("TextLabel", {
        Name                   = "Valor",
        Size                   = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text                   = formatarExibicao(valorAtual),
        TextColor3             = self.Colors.TextMain,
        Font                   = FONT_BOLD,
        TextSize               = 10,
        TextXAlignment         = Enum.TextXAlignment.Center,
        TextYAlignment         = Enum.TextYAlignment.Center,
        ZIndex                 = 8
    }, ValorBox)

    local ValorInput = Novo("TextBox", {
        Name                   = "ValorInput",
        Size                   = UDim2.new(1, -4, 1, 0),
        Position               = UDim2.new(0, 2, 0, 0),
        BackgroundTransparency = 1,
        Text                   = "",
        PlaceholderText        = "...",
        PlaceholderColor3      = self.Colors.TextDim,
        TextColor3             = self.Colors.TextMain,
        Font                   = FONT_BOLD,
        TextSize               = 10,
        TextXAlignment         = Enum.TextXAlignment.Center,
        TextYAlignment         = Enum.TextYAlignment.Center,
        ClearTextOnFocus       = false,
        MultiLine              = false,
        ReturnKeyType          = Enum.ReturnKeyType.Done,
        ZIndex                 = 10,
        Visible                = false
    }, ValorBox)

    local ValorClick = Novo("TextButton", {
        Name                   = "ValorClick",
        Size                   = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text                   = "",
        AutoButtonColor        = false,
        ZIndex                 = 11
    }, ValorBox)
    ValorBox.Parent = Row

    local ClickArea = Novo("TextButton", {
        Name                   = "ClickArea",
        Size                   = UDim2.new(1, -126, 0, 22),
        Position               = UDim2.new(0, 60, 0, 0),
        BackgroundTransparency = 1,
        Text                   = "",
        AutoButtonColor        = false,
        Active                 = true,
        ZIndex                 = 10
    }, Row)

    local function atualizarVisual()
        local pct      = (range > 0) and clamp((valorAtual - minVal) / range, 0, 1) or 0
        Fill.Size      = UDim2.new(pct, 0, 1, 0)
        Knob.Position  = UDim2.new(pct, 0, 0.5, 0)
        ValorText.Text = formatarExibicao(valorAtual)
    end

    local function salvarMini()
        self.SaveData.sliders[tabName]          = self.SaveData.sliders[tabName] or {}
        self.SaveData.sliders[tabName][saveKey] = valorAtual
        self:SalvarConfig()
    end

    local function fecharInputSemSalvar()
        if ValorInput.Visible then
            ValorInput.Visible = false
            ValorText.Visible  = true
            ValorClick.Visible = true
            pcall_(function() ValorInput:ReleaseFocus(false) end)
        end
    end

    local function cancelarSeAtivo()
        if cancelarArrastoMini then
            cancelarArrastoMini()
        end
    end

    insert(self._FecharInputs, fecharInputSemSalvar)
    insert(self._CancelarArrastos, cancelarSeAtivo)

    local function setFromX(inputX)
        local absPos  = Track.AbsolutePosition.X
        local absSize = Track.AbsoluteSize.X
        if absSize <= 0 or range <= 0 then
            return
        end
        local pct = clamp((inputX - absPos) / absSize, 0, 1)
        local val = aplicarValidacao(floor((minVal + range * pct) / PASSO + 0.5) * PASSO)
        if val == valorAtual then
            return
        end
        valorAtual = val
        atualizarVisual()
        if aoMudar then
            aoMudar(valorAtual)
        end
    end

    ClickArea.InputBegan:Connect(function(input)
        if not isEnabledFn() or self._DraggingWindow or self._DraggingSlider then
            return
        end
        if not dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            local dragInput             = input
            dragging                    = true
            self._DraggingSlider        = true
            targetPage.ScrollingEnabled = false

            local moveConn, endConn, endGlobalConn, destroyConn
            local function finalizarArrasto()
                if not dragging then
                    return
                end
                dragging             = false
                self._DraggingSlider = false
                cancelarArrastoMini  = nil
                dragInput            = nil
                if targetPage and targetPage.Parent then
                    targetPage.ScrollingEnabled = true
                end
                if Knob and Knob.Parent then
                    TweenService:Create(Knob, self.Anims.Fast, { Size = UDim2.new(0, 12, 0, 12) }):Play()
                end
                if ValorBoxStroke and ValorBoxStroke.Parent then
                    TweenService:Create(ValorBoxStroke, self.Anims.Fast, { Transparency = 0.65 }):Play()
                end
                if self.Vivo then
                    salvarMini()
                    if aoSoltar then
                        aoSoltar(valorAtual)
                    end
                end
                if moveConn then moveConn:Disconnect(); moveConn = nil end
                if endConn then endConn:Disconnect(); endConn = nil end
                if endGlobalConn then endGlobalConn:Disconnect(); endGlobalConn = nil end
                if destroyConn then destroyConn:Disconnect(); destroyConn = nil end
            end

            cancelarArrastoMini = finalizarArrasto

            moveConn = UserInputService.InputChanged:Connect(function(inp)
                if not self.Vivo or self._DraggingWindow then
                    finalizarArrasto()
                    return
                end
                if not dragInput
                    or dragInput.UserInputState == Enum.UserInputState.End
                    or dragInput.UserInputState == Enum.UserInputState.Cancel then
                    finalizarArrasto()
                    return
                end
                if dragging and EhMesmoInputArrasto(dragInput, inp) then
                    setFromX(inp.Position.X)
                end
            end)

            endConn = input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End
                    or input.UserInputState == Enum.UserInputState.Cancel then
                    finalizarArrasto()
                end
            end)

            endGlobalConn = UserInputService.InputEnded:Connect(function(inp)
                if not dragging or not dragInput then
                    return
                end
                if (dragInput.UserInputType == Enum.UserInputType.Touch and inp == dragInput)
                    or (dragInput.UserInputType == Enum.UserInputType.MouseButton1 and inp.UserInputType == Enum.UserInputType.MouseButton1) then
                    finalizarArrasto()
                end
            end)

            destroyConn = ClickArea.Destroying:Connect(finalizarArrasto)

            TweenService:Create(Knob, self.Anims.Fast, { Size = UDim2.new(0, 14, 0, 14) }):Play()
            TweenService:Create(ValorBoxStroke, self.Anims.Fast, { Transparency = 0.15 }):Play()
            setFromX(input.Position.X)
        end
    end)

    ValorClick.MouseButton1Click:Connect(function()
        if not isEnabledFn() then
            return
        end
        ValorClick.Visible = false
        ValorText.Visible  = false
        ValorInput.Text    = formatarPuro(valorAtual)
        ValorInput.Visible = true
        ValorInput:CaptureFocus()
    end)

    ValorInput:GetPropertyChangedSignal("Text"):Connect(function()
        local cleaned
        if ehInteiro then
            cleaned = gsub(ValorInput.Text, "%D", "")
        else
            local txt      = gsub(ValorInput.Text, ",", ".")
            txt            = gsub(txt, "[^%d%.]", "")
            local viuPonto = false
            cleaned = gsub(txt, "%.", function()
                if viuPonto then
                    return ""
                end
                viuPonto = true
                return "."
            end)
        end
        if cleaned ~= ValorInput.Text then
            ValorInput.Text = cleaned
        end
    end)

    ValorInput.FocusLost:Connect(function()
        if not self.Vivo or not ValorInput.Visible then
            return
        end
        local num = tonumber_(ValorInput.Text)
        if EhNumeroValido(num) then
            valorAtual = aplicarValidacao(num)
            atualizarVisual()
            salvarMini()
            if aoMudar then
                aoMudar(valorAtual)
            end
            if aoSoltar then
                aoSoltar(valorAtual)
            end
        else
            atualizarVisual()
        end
        ValorInput.Visible = false
        ValorText.Visible  = true
        ValorClick.Visible = true
    end)

    if updaters then
        insert(updaters, function()
            if Fill and Fill.Parent then
                Fill.BackgroundColor3 = self.AccentColor
            end
            if ValorBoxStroke and ValorBoxStroke.Parent then
                ValorBoxStroke.Color = self.AccentColor
            end
            if Knob and Knob.Parent and KnobStroke and KnobStroke.Parent then
                if self:IsTemaBranco() then
                    KnobStroke.Color      = C_WHITE
                    KnobStroke.Thickness  = 1.5
                    Knob.BackgroundColor3 = C_BLACK
                else
                    KnobStroke.Color      = self.AccentColor
                    KnobStroke.Thickness  = 2.2
                    Knob.BackgroundColor3 = C_WHITE
                end
            end
        end)
    end

    atualizarVisual()
    Row.Parent = parentCard

    return {
        setValor = function(novoVal, salvar)
            if not EhNumeroValido(novoVal) then
                return
            end
            valorAtual = aplicarValidacao(novoVal)
            atualizarVisual()
            if salvar then
                salvarMini()
            end
        end,
        getValor = function()
            return valorAtual
        end,
        salvar = salvarMini,
        fecharInput = fecharInputSemSalvar,
        cancelarArrasto = cancelarSeAtivo
    }
end

-- - - - - - - - - - - - - - - - - - - 
-- [10] PAINEL AUTO RAID (TECLAS + ORBITA + ALIEN)
-- - - - - - - - - - - - - - - - - - - 
function AstraHub:CreateAutoRaidPanel(tabName, onToggle, onKeyChange, onOrbitaChange, onAlienChange)
    local targetPage = self.Pages[tabName]
    if not targetPage then
        return
    end

    local nomeCard       = "Auto Raid"
    local descCard       = "Farm automático (M1, teclas e órbita)."
    local estadoTeclas   = {}
    local ALTURA_FECHADO = 96
    local ALTURA_ABERTO  = 214
    local ALTURA_LISTA   = 354
    local listaAberta    = false

    local alienAtual     = (type_(self.SaveData.raidAlien) == "string" and ALIENS_RAID_VALIDOS[self.SaveData.raidAlien])
        and self.SaveData.raidAlien
        or ""

    self.SaveData.sliders[tabName] = self.SaveData.sliders[tabName] or {}
    local tabSliders               = self.SaveData.sliders[tabName]

    local orbitaCfg = {
        raio       = clamp(EhNumeroValido(tabSliders["Distância"])  and floor(tabSliders["Distância"] + 0.5)            or 14,  5, 28),
        altura     = clamp(EhNumeroValido(tabSliders["Altura"])     and floor(tabSliders["Altura"] + 0.5)               or 6,   0, 15),
        velocidade = clamp(EhNumeroValido(tabSliders["Velocidade"]) and (floor(tabSliders["Velocidade"] * 10 + 0.5) / 10) or 3.2, 0, 10)
    }

    local Card = Novo("Frame", {
        Name             = "AutoRaidPanel",
        Size             = UDim2.new(1, 0, 0, ALTURA_FECHADO),
        BackgroundColor3 = self.Colors.Item,
        BorderSizePixel  = 0,
        ZIndex           = 5,
        ClipsDescendants = true
    })
    Arredondar(Card, R_12)

    local CardAura = Novo("UIStroke", {
        Color           = self.AccentColor,
        Thickness       = 1.2,
        Transparency    = 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    }, Card)
    self:RegisterAccent(function()
        if CardAura and CardAura.Parent then
            CardAura.Color = self.AccentColor
        end
    end)

    local CardScale = Novo("UIScale", nil, Card)

    local TopArea = Novo("Frame", {
        Name                   = "TopArea",
        Size                   = UDim2.new(1, 0, 0, 50),
        BackgroundTransparency = 1,
        ZIndex                 = 5
    })

    Novo("TextLabel", {
        Name                   = "Title",
        Size                   = UDim2.new(1, -66, 0, 17),
        Position               = UDim2.new(0, 12, 0, 8),
        BackgroundTransparency = 1,
        Text                   = nomeCard,
        TextColor3             = self.Colors.TextMain,
        Font                   = FONT_BLACK,
        TextSize               = 12,
        TextXAlignment         = Enum.TextXAlignment.Left,
        TextTruncate           = Enum.TextTruncate.AtEnd,
        ZIndex                 = 6
    }, TopArea)

    Novo("TextLabel", {
        Name                   = "Desc",
        Size                   = UDim2.new(1, -66, 0, 16),
        Position               = UDim2.new(0, 12, 0, 26),
        BackgroundTransparency = 1,
        Text                   = descCard,
        TextColor3             = self.Colors.TextSub,
        Font                   = FONT_MEDIUM,
        TextSize               = 10,
        TextXAlignment         = Enum.TextXAlignment.Left,
        TextYAlignment         = Enum.TextYAlignment.Center,
        TextWrapped            = false,
        TextTruncate           = Enum.TextTruncate.AtEnd,
        ZIndex                 = 6
    }, TopArea)

    local sw = self:CreateSwitch(TopArea, UDim2.new(1, -48, 0, 15), 6)

    local TopButton = Novo("TextButton", {
        Name                   = "InteractButton",
        Size                   = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text                   = "",
        AutoButtonColor        = false,
        ZIndex                 = 9
    }, TopArea)
    TopArea.Parent = Card

    local KeysWindow = Novo("Frame", {
        Name             = "KeysWindow",
        Size             = UDim2.new(1, -24, 0, 34),
        Position         = UDim2.new(0, 12, 0, 52),
        BackgroundColor3 = self.Colors.BgDeep,
        BorderSizePixel  = 0,
        ZIndex           = 6
    })
    Arredondar(KeysWindow, R_9)

    local KeysStroke = Novo("UIStroke", {
        Color           = self.AccentColor,
        Thickness       = 1,
        Transparency    = 0.78,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    }, KeysWindow)
    self:RegisterAccent(function()
        if KeysStroke and KeysStroke.Parent then
            KeysStroke.Color = self.AccentColor
        end
    end)

    Novo("UIPadding", {
        PaddingLeft   = UDim.new(0, 4),
        PaddingRight  = UDim.new(0, 4),
        PaddingTop    = UDim.new(0, 4),
        PaddingBottom = UDim.new(0, 4)
    }, KeysWindow)

    Novo("UIListLayout", {
        FillDirection       = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment   = Enum.VerticalAlignment.Center,
        Padding             = UDim.new(0, 4),
        SortOrder           = Enum.SortOrder.LayoutOrder
    }, KeysWindow)

    self.SaveData.keys = self.SaveData.keys or {}
    local keyUpdaters  = {}

    for idx, keyName in ipairs_(ORDEM_TECLAS) do
        local isKeyOn = true
        if type_(self.SaveData.keys[keyName]) == "boolean" then
            isKeyOn = self.SaveData.keys[keyName]
        end
        estadoTeclas[keyName] = isKeyOn

        local KeyBtn = Novo("TextButton", {
            Name            = "Key_" .. keyName,
            LayoutOrder     = idx,
            Size            = UDim2.new(0.166, -3.5, 1, 0),
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Font            = FONT_BLACK,
            TextSize        = 11,
            Text            = keyName,
            ZIndex          = 7
        })
        Arredondar(KeyBtn, R_6)
        local KeyScale = Novo("UIScale", { Scale = 1 }, KeyBtn)

        local function atualizarVisualTecla(animar)
            local ativo   = (estadoTeclas[keyName] == true)
            local bgAlvo  = ativo and self.AccentColor or self.Colors.Item
            local txtAlvo = ativo and (self:IsTemaBranco() and C_BLACK or C_WHITE) or self.Colors.TextDim

            if animar then
                TweenService:Create(KeyBtn, self.Anims.Fast, {
                    BackgroundColor3 = bgAlvo,
                    TextColor3       = txtAlvo
                }):Play()
            else
                KeyBtn.BackgroundColor3 = bgAlvo
                KeyBtn.TextColor3       = txtAlvo
            end
        end

        atualizarVisualTecla(false)
        insert(keyUpdaters, function()
            atualizarVisualTecla(false)
        end)

        self:ConectarFeedbackEscala(KeyBtn, KeyScale, 1, 0.90)

        KeyBtn.MouseButton1Click:Connect(function()
            local novoEstado      = not estadoTeclas[keyName]
            estadoTeclas[keyName] = novoEstado

            self.SaveData.keys[keyName] = novoEstado
            self:SalvarConfig()

            atualizarVisualTecla(true)

            if onKeyChange then
                taskSpawn(function()
                    local ok, err = pcall_(onKeyChange, keyName, novoEstado, estadoTeclas)
                    if not ok then
                        warn("[ASTRA] Erro na tecla '" .. keyName .. "': " .. tostring_(err))
                    end
                end)
            end
        end)

        KeyBtn.Parent = KeysWindow
    end

    KeysWindow.Parent = Card

    local toggled             = false
    local jaInteragiu         = false
    local fecharInputsFns     = {}
    local cancelarArrastosFns = {}

    local function estaAtivo()
        return toggled
    end

    local function notificarOrbita()
        if onOrbitaChange then
            taskSpawn(function()
                local ok, err = pcall_(onOrbitaChange, orbitaCfg)
                if not ok then
                    warn("[ASTRA] Erro na órbita: " .. tostring_(err))
                end
            end)
        end
    end

    local sDist = self:CreateMiniSlider(Card, targetPage, tabName, {
        label     = "Distância",
        rowPrefix = "OrbitRow_",
        yPos      = 94,
        min       = 5,
        max       = 28,
        valor     = orbitaCfg.raio,
        passo     = 1,
        aoMudar   = function(v)
            orbitaCfg.raio = v
            notificarOrbita()
        end
    }, estaAtivo, keyUpdaters)

    local sAlt = self:CreateMiniSlider(Card, targetPage, tabName, {
        label     = "Altura",
        rowPrefix = "OrbitRow_",
        yPos      = 120,
        min       = 0,
        max       = 15,
        valor     = orbitaCfg.altura,
        passo     = 1,
        aoMudar   = function(v)
            orbitaCfg.altura = v
            notificarOrbita()
        end
    }, estaAtivo, keyUpdaters)

    local sVel = self:CreateMiniSlider(Card, targetPage, tabName, {
        label     = "Velocidade",
        rowPrefix = "OrbitRow_",
        yPos      = 146,
        min       = 0,
        max       = 10,
        valor     = orbitaCfg.velocidade,
        passo     = 0.1,
        aoMudar   = function(v)
            orbitaCfg.velocidade = v
            notificarOrbita()
        end
    }, estaAtivo, keyUpdaters)

    local AlienHeader = Novo("TextButton", {
        Name             = "AlienSelectBtn",
        Size             = UDim2.new(1, -24, 0, 26),
        Position         = UDim2.new(0, 12, 0, 176),
        BackgroundColor3 = self.Colors.BgDeep,
        BorderSizePixel  = 0,
        AutoButtonColor  = false,
        Text             = "",
        ZIndex           = 7
    }, Card)
    Arredondar(AlienHeader, R_9)

    local AlienHeaderStroke = Novo("UIStroke", {
        Color           = self.AccentColor,
        Thickness       = 1,
        Transparency    = 0.65,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    }, AlienHeader)
    insert(keyUpdaters, function()
        if AlienHeaderStroke and AlienHeaderStroke.Parent then
            AlienHeaderStroke.Color = self.AccentColor
        end
    end)

    local AlienDot = Novo("Frame", {
        Name             = "Dot",
        Size             = UDim2.new(0, 6, 0, 6),
        Position         = UDim2.new(0, 10, 0.5, -3),
        BackgroundColor3 = self.AccentColor,
        BorderSizePixel  = 0,
        Visible          = (alienAtual ~= ""),
        ZIndex           = 8
    }, AlienHeader)
    Arredondar(AlienDot, R_PILL)
    insert(keyUpdaters, function()
        if AlienDot and AlienDot.Parent then
            AlienDot.BackgroundColor3 = self.AccentColor
        end
    end)

    local AlienStatusLabel = Novo("TextLabel", {
        Name                   = "AlienLabel",
        Size                   = UDim2.new(1, -46, 1, 0),
        Position               = UDim2.new(0, (alienAtual ~= "") and 22 or 10, 0, 0),
        BackgroundTransparency = 1,
        Text                   = (alienAtual ~= "") and ("Alien: " .. alienAtual) or "Alien: Selecionar...",
        TextColor3             = (alienAtual ~= "") and self.Colors.TextMain or self.Colors.TextSub,
        Font                   = FONT_BOLD,
        TextSize               = 10,
        TextXAlignment         = Enum.TextXAlignment.Left,
        TextTruncate           = Enum.TextTruncate.AtEnd,
        ZIndex                 = 8
    }, AlienHeader)

    local AlienArrow = Novo("TextLabel", {
        Name                   = "Arrow",
        Size                   = UDim2.new(0, 20, 1, 0),
        Position               = UDim2.new(1, -24, 0, 0),
        BackgroundTransparency = 1,
        Text                   = "▼",
        TextColor3             = self.AccentColor,
        Font                   = FONT_BOLD,
        TextSize               = 9,
        ZIndex                 = 8
    }, AlienHeader)
    insert(keyUpdaters, function()
        if AlienArrow and AlienArrow.Parent then
            AlienArrow.TextColor3 = self.AccentColor
        end
    end)

    local AlienDrop = Novo("Frame", {
        Name             = "AlienDrop",
        Size             = UDim2.new(1, -24, 0, 134),
        Position         = UDim2.new(0, 12, 0, 208),
        BackgroundColor3 = self.Colors.BgDeep,
        BorderSizePixel  = 0,
        Visible          = false,
        ClipsDescendants = true,
        ZIndex           = 7
    }, Card)
    Arredondar(AlienDrop, R_9)

    local AlienDropStroke = Novo("UIStroke", {
        Color           = self.AccentColor,
        Thickness       = 1,
        Transparency    = 0.78,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    }, AlienDrop)
    insert(keyUpdaters, function()
        if AlienDropStroke and AlienDropStroke.Parent then
            AlienDropStroke.Color = self.AccentColor
        end
    end)

    local SearchBox = Novo("TextBox", {
        Name                   = "SearchBox",
        Size                   = UDim2.new(1, -104, 0, 24),
        Position               = UDim2.new(0, 6, 0, 6),
        BackgroundColor3       = self.Colors.Item,
        BorderSizePixel        = 0,
        Text                   = "",
        PlaceholderText        = "Buscar alien...",
        PlaceholderColor3      = self.Colors.TextDim,
        TextColor3             = self.Colors.TextMain,
        Font                   = FONT_MEDIUM,
        TextSize               = 10,
        ClearTextOnFocus       = false,
        ZIndex                 = 8
    }, AlienDrop)
    Arredondar(SearchBox, R_6)
    Novo("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, SearchBox)

    local UnmorphBtn = Novo("TextButton", {
        Name             = "UnmorphBtn",
        Size             = UDim2.new(0, 88, 0, 24),
        Position         = UDim2.new(1, -94, 0, 6),
        BackgroundColor3 = self.Colors.Item,
        BorderSizePixel  = 0,
        AutoButtonColor  = false,
        Text             = "Destransformar",
        TextColor3       = self.Colors.TextDim,
        Font             = FONT_BOLD,
        TextSize         = 9,
        ZIndex           = 8
    }, AlienDrop)
    Arredondar(UnmorphBtn, R_6)

    local UnmorphStroke = Novo("UIStroke", {
        Color           = self.AccentColor,
        Thickness       = 1,
        Transparency    = 0.78,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    }, UnmorphBtn)
    local UnmorphScale = Novo("UIScale", { Scale = 1 }, UnmorphBtn)
    self:ConectarFeedbackEscala(UnmorphBtn, UnmorphScale, 1, 0.92)
    insert(keyUpdaters, function()
        if UnmorphStroke and UnmorphStroke.Parent then
            UnmorphStroke.Color = self.AccentColor
        end
    end)

    local AlienScroll = Novo("ScrollingFrame", {
        Name                       = "AlienScroll",
        Size                       = UDim2.new(1, -12, 1, -40),
        Position                   = UDim2.new(0, 6, 0, 34),
        BackgroundTransparency     = 1,
        BorderSizePixel            = 0,
        ScrollBarThickness         = 2,
        ScrollBarImageColor3       = self.AccentColor,
        CanvasSize                 = UDim2.new(0, 0, 0, 0),
        ElasticBehavior            = Enum.ElasticBehavior.WhenScrollable,
        ZIndex                     = 8
    }, AlienDrop)
    insert(keyUpdaters, function()
        if AlienScroll and AlienScroll.Parent then
            AlienScroll.ScrollBarImageColor3 = self.AccentColor
        end
    end)

    local AlienLayout = Novo("UIListLayout", {
        Padding   = UDim.new(0, 3),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, AlienScroll)

    local function syncAlienCanvas()
        if AlienScroll and AlienScroll.Parent then
            AlienScroll.CanvasSize = UDim2.new(0, 0, 0, AlienLayout.AbsoluteContentSize.Y + 4)
        end
    end
    self:RegistrarConexao(AlienLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncAlienCanvas))

    local alienBtns = {}
    local function atualizarVisualAliens(animar)
        for i = 1, #alienBtns do
            local it      = alienBtns[i]
            local ativo   = (alienAtual == it.nome)
            local bgAlvo  = ativo and self.AccentColor or self.Colors.Item
            local txtAlvo = ativo and (self:IsTemaBranco() and C_BLACK or C_WHITE) or self.Colors.TextSub
            if animar then
                TweenService:Create(it.btn, self.Anims.Fast, {
                    BackgroundColor3 = bgAlvo,
                    TextColor3       = txtAlvo
                }):Play()
            else
                it.btn.BackgroundColor3 = bgAlvo
                it.btn.TextColor3       = txtAlvo
            end
        end
        local temAlien              = (alienAtual ~= "")
        AlienDot.Visible            = temAlien
        AlienStatusLabel.Position   = UDim2.new(0, temAlien and 22 or 10, 0, 0)
        AlienStatusLabel.Size       = UDim2.new(1, temAlien and -46 or -34, 1, 0)
        AlienStatusLabel.Text       = temAlien and ("Alien: " .. alienAtual) or "Alien: Selecionar..."
        AlienStatusLabel.TextColor3 = temAlien and self.Colors.TextMain or self.Colors.TextSub
        UnmorphBtn.TextColor3       = temAlien and self.Colors.TextMain or self.Colors.TextDim
        UnmorphStroke.Transparency  = temAlien and 0.35 or 0.85
    end

    for idx, nome in ipairs_(ALIENS_RAID) do
        local btn = Novo("TextButton", {
            Name            = "RaidAlien_" .. nome,
            LayoutOrder     = idx,
            Size            = UDim2.new(1, -4, 0, 22),
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Font            = FONT_BOLD,
            TextSize        = 10,
            Text            = nome,
            TextXAlignment  = Enum.TextXAlignment.Left,
            ZIndex          = 9
        }, AlienScroll)
        Arredondar(btn, R_6)
        Novo("UIPadding", { PaddingLeft = UDim.new(0, 8) }, btn)
        insert(alienBtns, { nome = nome, btn = btn })

        btn.MouseButton1Click:Connect(function()
            alienAtual              = nome
            self.SaveData.raidAlien = nome
            self:SalvarConfig()
            atualizarVisualAliens(true)
            if onAlienChange then
                taskSpawn(function()
                    local ok, err = pcall_(onAlienChange, nome)
                    if not ok then
                        warn("[ASTRA] Erro no Alien Raid: " .. tostring_(err))
                    end
                end)
            end
        end)
    end

    UnmorphBtn.MouseButton1Click:Connect(function()
        alienAtual              = ""
        self.SaveData.raidAlien = ""
        self:SalvarConfig()
        atualizarVisualAliens(true)
        if onAlienChange then
            taskSpawn(function()
                local ok, err = pcall_(onAlienChange, "")
                if not ok then
                    warn("[ASTRA] Erro ao destransformar Alien Raid: " .. tostring_(err))
                end
            end)
        end
    end)

    atualizarVisualAliens(false)
    insert(keyUpdaters, function()
        atualizarVisualAliens(false)
    end)

    SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        local q = lower(SearchBox.Text)
        for i = 1, #alienBtns do
            local it = alienBtns[i]
            it.btn.Visible = (q == "" or find(lower(it.nome), q, 1, true) ~= nil)
        end
        syncAlienCanvas()
    end)

    local function definirListaAberta(abrir, instantaneo)
        listaAberta       = abrir
        AlienDrop.Visible = abrir
        AlienArrow.Text   = abrir and "▲" or "▼"
        if not abrir then
            pcall_(function() SearchBox:ReleaseFocus(false) end)
        else
            syncAlienCanvas()
        end
        if toggled then
            local hAlvo = abrir and ALTURA_LISTA or ALTURA_ABERTO
            if instantaneo then
                Card.Size = UDim2.new(1, 0, 0, hAlvo)
            else
                TweenService:Create(Card, self.Anims.Smooth, { Size = UDim2.new(1, 0, 0, hAlvo) }):Play()
            end
        end
    end

    AlienHeader.MouseButton1Click:Connect(function()
        if not toggled then
            return
        end
        definirListaAberta(not listaAberta, false)
    end)

    insert(fecharInputsFns, function()
        if SearchBox:IsFocused() then
            pcall_(function() SearchBox:ReleaseFocus(false) end)
        end
    end)
    insert(fecharInputsFns, sDist.fecharInput)
    insert(fecharInputsFns, sAlt.fecharInput)
    insert(fecharInputsFns, sVel.fecharInput)
    insert(cancelarArrastosFns, sDist.cancelarArrasto)
    insert(cancelarArrastosFns, sAlt.cancelarArrasto)
    insert(cancelarArrastosFns, sVel.cancelarArrasto)
    insert(self._FecharInputs, function()
        if SearchBox:IsFocused() then
            pcall_(function() SearchBox:ReleaseFocus(false) end)
        end
    end)

    Card.Parent = targetPage

    local function aplicarVisual(ativo, instantaneo)
        toggled = ativo
        if not ativo then
            definirListaAberta(false, true)
            for i = 1, #fecharInputsFns do
                fecharInputsFns[i]()
            end
            for i = 1, #cancelarArrastosFns do
                cancelarArrastosFns[i]()
            end
        end
        sw.SetState(ativo, instantaneo)
        local alturaAlvo = ativo and (listaAberta and ALTURA_LISTA or ALTURA_ABERTO) or ALTURA_FECHADO
        if instantaneo then
            CardAura.Transparency          = ativo and 0.4 or 1
            KeysStroke.Transparency        = ativo and 0.45 or 0.78
            AlienHeaderStroke.Transparency = ativo and 0.45 or 0.65
            Card.Size                      = UDim2.new(1, 0, 0, alturaAlvo)
        else
            TweenService:Create(CardAura, self.Anims.Smooth, { Transparency = ativo and 0.4 or 1 }):Play()
            TweenService:Create(KeysStroke, self.Anims.Smooth, { Transparency = ativo and 0.45 or 0.78 }):Play()
            TweenService:Create(AlienHeaderStroke, self.Anims.Smooth, { Transparency = ativo and 0.45 or 0.65 }):Play()
            TweenService:Create(Card, self.Anims.Smooth, { Size = UDim2.new(1, 0, 0, alturaAlvo) }):Play()
        end
    end

    self:ConectarFeedbackEscala(TopButton, CardScale, 1.01, 0.98)

    TopButton.MouseButton1Click:Connect(function()
        jaInteragiu = true
        local novo  = not toggled
        aplicarVisual(novo, false)

        self.SaveData.toggles[tabName]           = self.SaveData.toggles[tabName] or {}
        self.SaveData.toggles[tabName][nomeCard] = novo
        self:SalvarConfig()

        if onToggle then
            taskSpawn(function()
                local ok, err = pcall_(onToggle, novo, estadoTeclas, orbitaCfg)
                if not ok then
                    warn("[ASTRA] Erro em '" .. nomeCard .. "': " .. tostring_(err))
                end
            end)
        end
    end)

    self:RegisterAccent(function()
        sw.UpdateTheme()
        for _, fn in ipairs_(keyUpdaters) do
            pcall_(fn)
        end
    end)

    local salvo         = self.SaveData.toggles[tabName]
    local estadoInicial = (type_(salvo) == "table" and salvo[nomeCard] == true)
    aplicarVisual(estadoInicial, true)

    if estadoInicial and onToggle then
        insert(self._InitCallbacks, function()
            if jaInteragiu then
                return
            end
            local ok, err = pcall_(onToggle, toggled, estadoTeclas, orbitaCfg)
            if not ok then
                warn("[ASTRA] Erro em '" .. nomeCard .. "': " .. tostring_(err))
            end
        end)
    end
end

-- - - - - - - - - - - - - - - - - - - 
-- [10B] PAINEL AUTO CURA
-- - - - - - - - - - - - - - - - - - - 
function AstraHub:CreateAutoCuraPanel(tabName, onToggle, onCuraChange)
    local targetPage = self.Pages[tabName]
    if not targetPage then
        return
    end

    local nomeCard       = "Auto Cura"
    local descCard       = "Pausa o farm, sobe e usa a cura."
    local ALTURA_FECHADO = 56
    local ALTURA_ABERTO  = 192

    self.SaveData.sliders[tabName] = self.SaveData.sliders[tabName] or {}
    local tabSliders               = self.SaveData.sliders[tabName]

    local alienSalvo = (type_(self.SaveData.curaAlien) == "string" and ALIENS_CURA_VALIDOS[self.SaveData.curaAlien])
        and self.SaveData.curaAlien
        or "aggregor"

    local curaCfg = {
        alien      = alienSalvo,
        iniciarPct = clamp(EhNumeroValido(tabSliders["Cura Iniciar"]) and floor(tabSliders["Cura Iniciar"] + 0.5) or 40, 5, 95),
        retomarPct = clamp(EhNumeroValido(tabSliders["Cura Voltar"])  and floor(tabSliders["Cura Voltar"] + 0.5)  or 95, 5, 100),
        altura     = clamp(EhNumeroValido(tabSliders["Cura Altura"])  and floor(tabSliders["Cura Altura"] + 0.5)  or 80, 10, 200)
    }

    local function obterCuraSegura()
        return {
            alien      = curaCfg.alien,
            iniciarPct = curaCfg.iniciarPct,
            retomarPct = max(curaCfg.retomarPct, curaCfg.iniciarPct),
            altura     = curaCfg.altura
        }
    end

    local Card = Novo("Frame", {
        Name             = "AutoCuraPanel",
        Size             = UDim2.new(1, 0, 0, ALTURA_FECHADO),
        BackgroundColor3 = self.Colors.Item,
        BorderSizePixel  = 0,
        ZIndex           = 5,
        ClipsDescendants = true
    })
    Arredondar(Card, R_12)

    local CardAura = Novo("UIStroke", {
        Color           = self.AccentColor,
        Thickness       = 1.2,
        Transparency    = 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    }, Card)
    self:RegisterAccent(function()
        if CardAura and CardAura.Parent then
            CardAura.Color = self.AccentColor
        end
    end)

    local CardScale = Novo("UIScale", nil, Card)

    local TopArea = Novo("Frame", {
        Name                   = "TopArea",
        Size                   = UDim2.new(1, 0, 0, 56),
        BackgroundTransparency = 1,
        ZIndex                 = 5
    })

    Novo("TextLabel", {
        Name                   = "Title",
        Size                   = UDim2.new(1, -66, 0, 17),
        Position               = UDim2.new(0, 12, 0, 10),
        BackgroundTransparency = 1,
        Text                   = nomeCard,
        TextColor3             = self.Colors.TextMain,
        Font                   = FONT_BLACK,
        TextSize               = 12,
        TextXAlignment         = Enum.TextXAlignment.Left,
        TextTruncate           = Enum.TextTruncate.AtEnd,
        ZIndex                 = 6
    }, TopArea)

    Novo("TextLabel", {
        Name                   = "Desc",
        Size                   = UDim2.new(1, -66, 0, 16),
        Position               = UDim2.new(0, 12, 0, 28),
        BackgroundTransparency = 1,
        Text                   = descCard,
        TextColor3             = self.Colors.TextSub,
        Font                   = FONT_MEDIUM,
        TextSize               = 10,
        TextXAlignment         = Enum.TextXAlignment.Left,
        TextYAlignment         = Enum.TextYAlignment.Center,
        TextWrapped            = false,
        TextTruncate           = Enum.TextTruncate.AtEnd,
        ZIndex                 = 6
    }, TopArea)

    local sw = self:CreateSwitch(TopArea, UDim2.new(1, -48, 0, 18), 6)

    local TopButton = Novo("TextButton", {
        Name                   = "InteractButton",
        Size                   = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text                   = "",
        AutoButtonColor        = false,
        ZIndex                 = 9
    }, TopArea)
    TopArea.Parent = Card

    Novo("TextLabel", {
        Name                   = "AlienLabel",
        Size                   = UDim2.new(1, -24, 0, 14),
        Position               = UDim2.new(0, 12, 0, 54),
        BackgroundTransparency = 1,
        Text                   = "Alien de Cura",
        TextColor3             = self.Colors.TextSub,
        Font                   = FONT_BOLD,
        TextSize               = 10,
        TextXAlignment         = Enum.TextXAlignment.Left,
        ZIndex                 = 6
    }, Card)

    local AliensWindow = Novo("Frame", {
        Name             = "AliensWindow",
        Size             = UDim2.new(1, -24, 0, 30),
        Position         = UDim2.new(0, 12, 0, 70),
        BackgroundColor3 = self.Colors.BgDeep,
        BorderSizePixel  = 0,
        ZIndex           = 6
    })
    Arredondar(AliensWindow, R_9)

    local AliensStroke = Novo("UIStroke", {
        Color           = self.AccentColor,
        Thickness       = 1,
        Transparency    = 0.78,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    }, AliensWindow)
    self:RegisterAccent(function()
        if AliensStroke and AliensStroke.Parent then
            AliensStroke.Color = self.AccentColor
        end
    end)

    Novo("UIPadding", {
        PaddingLeft   = UDim.new(0, 4),
        PaddingRight  = UDim.new(0, 4),
        PaddingTop    = UDim.new(0, 4),
        PaddingBottom = UDim.new(0, 4)
    }, AliensWindow)

    Novo("UIListLayout", {
        FillDirection       = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment   = Enum.VerticalAlignment.Center,
        Padding             = UDim.new(0, 4),
        SortOrder           = Enum.SortOrder.LayoutOrder
    }, AliensWindow)

    local toggled             = false
    local jaInteragiu         = false
    local updaters            = {}
    local fecharInputsFns     = {}
    local cancelarArrastosFns = {}

    local function estaAtivo()
        return toggled
    end

    local function notificarCura()
        if onCuraChange then
            local payload = obterCuraSegura()
            taskSpawn(function()
                local ok, err = pcall_(onCuraChange, payload)
                if not ok then
                    warn("[ASTRA] Erro no Auto Cura: " .. tostring_(err))
                end
            end)
        end
    end

    local alienTextSize = 9
    for _, info in ipairs_(ALIENS_CURA) do
        local okSz, bounds = pcall_(function()
            return TextService:GetTextSize(info.label, 9, FONT_BLACK, Vector2.new(1000, 100))
        end)
        if okSz and typeof(bounds) == "Vector2" and bounds.X > 63 then
            alienTextSize = 8
            break
        end
    end

    local alienBtns = {}
    local function atualizarAliensVisual(animar)
        for i = 1, #alienBtns do
            local item    = alienBtns[i]
            local ativo   = (curaCfg.alien == item.id)
            local bgAlvo  = ativo and self.AccentColor or self.Colors.Item
            local txtAlvo = ativo and (self:IsTemaBranco() and C_BLACK or C_WHITE) or self.Colors.TextDim
            if animar then
                TweenService:Create(item.btn, self.Anims.Fast, {
                    BackgroundColor3 = bgAlvo,
                    TextColor3       = txtAlvo
                }):Play()
            else
                item.btn.BackgroundColor3 = bgAlvo
                item.btn.TextColor3       = txtAlvo
            end
        end
    end

    for idx, info in ipairs_(ALIENS_CURA) do
        local AlienBtn = Novo("TextButton", {
            Name            = "Cura_" .. info.id,
            LayoutOrder     = idx,
            Size            = UDim2.new(1 / #ALIENS_CURA, -3, 1, 0),
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Font            = FONT_BLACK,
            TextSize        = alienTextSize,
            TextScaled      = false,
            TextWrapped     = false,
            Text            = info.label,
            TextTruncate    = Enum.TextTruncate.None,
            TextXAlignment  = Enum.TextXAlignment.Center,
            TextYAlignment  = Enum.TextYAlignment.Center,
            ZIndex          = 7
        })
        Arredondar(AlienBtn, R_6)
        Novo("UIPadding", {
            PaddingLeft  = UDim.new(0, 2),
            PaddingRight = UDim.new(0, 2)
        }, AlienBtn)
        local AlienScale = Novo("UIScale", { Scale = 1 }, AlienBtn)
        self:ConectarFeedbackEscala(AlienBtn, AlienScale, 1, 0.92)

        insert(alienBtns, { id = info.id, btn = AlienBtn })

        AlienBtn.MouseButton1Click:Connect(function()
            if curaCfg.alien == info.id then
                return
            end
            curaCfg.alien           = info.id
            self.SaveData.curaAlien = info.id
            self:SalvarConfig()
            atualizarAliensVisual(true)
            notificarCura()
        end)

        AlienBtn.Parent = AliensWindow
    end

    atualizarAliensVisual(false)
    insert(updaters, function()
        atualizarAliensVisual(false)
    end)

    AliensWindow.Parent = Card

    local sIniciar = self:CreateMiniSlider(Card, targetPage, tabName, {
        label     = "Iniciar HP",
        saveKey   = "Cura Iniciar",
        rowPrefix = "CuraRow_",
        yPos      = 108,
        min       = 5,
        max       = 95,
        valor     = curaCfg.iniciarPct,
        passo     = 1,
        sufixo    = "%",
        aoMudar   = function(v)
            curaCfg.iniciarPct = v
            notificarCura()
        end
    }, estaAtivo, updaters)

    local sVoltar = self:CreateMiniSlider(Card, targetPage, tabName, {
        label     = "Voltar HP",
        saveKey   = "Cura Voltar",
        rowPrefix = "CuraRow_",
        yPos      = 134,
        min       = 5,
        max       = 100,
        valor     = curaCfg.retomarPct,
        passo     = 1,
        sufixo    = "%",
        aoMudar   = function(v)
            curaCfg.retomarPct = v
            notificarCura()
        end
    }, estaAtivo, updaters)

    local sAltura = self:CreateMiniSlider(Card, targetPage, tabName, {
        label     = "Altura",
        saveKey   = "Cura Altura",
        rowPrefix = "CuraRow_",
        yPos      = 160,
        min       = 10,
        max       = 200,
        valor     = curaCfg.altura,
        passo     = 1,
        aoMudar   = function(v)
            curaCfg.altura = v
            notificarCura()
        end
    }, estaAtivo, updaters)

    insert(fecharInputsFns, sIniciar.fecharInput)
    insert(fecharInputsFns, sVoltar.fecharInput)
    insert(fecharInputsFns, sAltura.fecharInput)
    insert(cancelarArrastosFns, sIniciar.cancelarArrasto)
    insert(cancelarArrastosFns, sVoltar.cancelarArrasto)
    insert(cancelarArrastosFns, sAltura.cancelarArrasto)

    Card.Parent = targetPage

    local function aplicarVisual(ativo, instantaneo)
        toggled = ativo
        if not ativo then
            for i = 1, #fecharInputsFns do
                fecharInputsFns[i]()
            end
            for i = 1, #cancelarArrastosFns do
                cancelarArrastosFns[i]()
            end
        end
        sw.SetState(ativo, instantaneo)
        local alturaAlvo = ativo and ALTURA_ABERTO or ALTURA_FECHADO
        if instantaneo then
            CardAura.Transparency     = ativo and 0.4 or 1
            AliensStroke.Transparency = ativo and 0.45 or 0.78
            Card.Size                 = UDim2.new(1, 0, 0, alturaAlvo)
        else
            TweenService:Create(CardAura, self.Anims.Smooth, { Transparency = ativo and 0.4 or 1 }):Play()
            TweenService:Create(AliensStroke, self.Anims.Smooth, { Transparency = ativo and 0.45 or 0.78 }):Play()
            TweenService:Create(Card, self.Anims.Smooth, { Size = UDim2.new(1, 0, 0, alturaAlvo) }):Play()
        end
    end

    self:ConectarFeedbackEscala(TopButton, CardScale, 1.01, 0.98)

    TopButton.MouseButton1Click:Connect(function()
        jaInteragiu = true
        local novo  = not toggled
        aplicarVisual(novo, false)

        self.SaveData.toggles[tabName]           = self.SaveData.toggles[tabName] or {}
        self.SaveData.toggles[tabName][nomeCard] = novo
        self:SalvarConfig()

        if onToggle then
            local payload = obterCuraSegura()
            taskSpawn(function()
                local ok, err = pcall_(onToggle, novo, payload)
                if not ok then
                    warn("[ASTRA] Erro em '" .. nomeCard .. "': " .. tostring_(err))
                end
            end)
        end
    end)

    self:RegisterAccent(function()
        sw.UpdateTheme()
        for _, fn in ipairs_(updaters) do
            pcall_(fn)
        end
    end)

    local salvo         = self.SaveData.toggles[tabName]
    local estadoInicial = (type_(salvo) == "table" and salvo[nomeCard] == true)
    aplicarVisual(estadoInicial, true)

    if estadoInicial and onToggle then
        insert(self._InitCallbacks, function()
            if jaInteragiu then
                return
            end
            local ok, err = pcall_(onToggle, toggled, obterCuraSegura())
            if not ok then
                warn("[ASTRA] Erro em '" .. nomeCard .. "': " .. tostring_(err))
            end
        end)
    end
end

-- - - - - - - - - - - - - - - - - - - 
-- [10C] PAINEL AUTO BOSS (BOSSES + ALIEN)
-- - - - - - - - - - - - - - - - - - - 
function AstraHub:CreateAutoBossPanel(tabName, onToggle, onBossChange, onAlienChange)
    local targetPage = self.Pages[tabName]
    if not targetPage then
        return
    end

    local nomeCard       = "Auto Boss"
    local descCard       = "Caça bosses da Dimensão 23."
    local ALTURA_FECHADO = 56
    local ALTURA_BASE    = 128
    local H_DROP_BOSS    = 146
    local H_DROP_ALIEN   = 134

    self.SaveData.bossSelecionados = self.SaveData.bossSelecionados or {}
    local bossSel = {}
    for _, bNome in ipairs_(BOSSES_D23) do
        if type_(self.SaveData.bossSelecionados[bNome]) == "boolean" then
            bossSel[bNome] = self.SaveData.bossSelecionados[bNome]
        else
            bossSel[bNome] = true
        end
    end

    local alienAtual = (type_(self.SaveData.bossAlien) == "string" and ALIENS_RAID_VALIDOS[self.SaveData.bossAlien])
        and self.SaveData.bossAlien
        or ""

    local bossDropAberto  = false
    local alienDropAberto = false
    local toggled         = false
    local jaInteragiu     = false
    local updaters        = {}

    local function calcularAlturaAlvo()
        if not toggled then
            return ALTURA_FECHADO
        end
        local h = ALTURA_BASE
        if bossDropAberto then
            h = h + H_DROP_BOSS + 6
        end
        if alienDropAberto then
            h = h + H_DROP_ALIEN + 6
        end
        return h
    end

    local function contarBosses()
        local qtd = 0
        for _, bNome in ipairs_(BOSSES_D23) do
            if bossSel[bNome] == true then
                qtd = qtd + 1
            end
        end
        return qtd
    end

    local function textoResumoBoss()
        local qtd = contarBosses()
        if qtd == #BOSSES_D23 then
            return "Boss: Todos (" .. qtd .. ")"
        elseif qtd == 0 then
            return "Boss: Nenhum selecionado"
        elseif qtd == 1 then
            for _, bNome in ipairs_(BOSSES_D23) do
                if bossSel[bNome] == true then
                    return "Boss: " .. bNome
                end
            end
        end
        return "Boss: " .. qtd .. " selecionados"
    end

    local Card = Novo("Frame", {
        Name             = "AutoBossPanel",
        Size             = UDim2.new(1, 0, 0, ALTURA_FECHADO),
        BackgroundColor3 = self.Colors.Item,
        BorderSizePixel  = 0,
        ZIndex           = 5,
        ClipsDescendants = true
    })
    Arredondar(Card, R_12)

    local CardAura = Novo("UIStroke", {
        Color           = self.AccentColor,
        Thickness       = 1.2,
        Transparency    = 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    }, Card)
    insert(updaters, function()
        if CardAura and CardAura.Parent then
            CardAura.Color = self.AccentColor
        end
    end)

    local CardScale = Novo("UIScale", nil, Card)

    local TopArea = Novo("Frame", {
        Name                   = "TopArea",
        Size                   = UDim2.new(1, 0, 0, 56),
        BackgroundTransparency = 1,
        ZIndex                 = 5
    })

    Novo("TextLabel", {
        Name                   = "Title",
        Size                   = UDim2.new(1, -66, 0, 17),
        Position               = UDim2.new(0, 12, 0, 10),
        BackgroundTransparency = 1,
        Text                   = nomeCard,
        TextColor3             = self.Colors.TextMain,
        Font                   = FONT_BLACK,
        TextSize               = 12,
        TextXAlignment         = Enum.TextXAlignment.Left,
        TextTruncate           = Enum.TextTruncate.AtEnd,
        ZIndex                 = 6
    }, TopArea)

    Novo("TextLabel", {
        Name                   = "Desc",
        Size                   = UDim2.new(1, -66, 0, 16),
        Position               = UDim2.new(0, 12, 0, 28),
        BackgroundTransparency = 1,
        Text                   = descCard,
        TextColor3             = self.Colors.TextSub,
        Font                   = FONT_MEDIUM,
        TextSize               = 10,
        TextXAlignment         = Enum.TextXAlignment.Left,
        TextTruncate           = Enum.TextTruncate.AtEnd,
        ZIndex                 = 6
    }, TopArea)

    local sw = self:CreateSwitch(TopArea, UDim2.new(1, -48, 0, 18), 6)

    local TopButton = Novo("TextButton", {
        Name                   = "InteractButton",
        Size                   = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text                   = "",
        AutoButtonColor        = false,
        ZIndex                 = 9
    }, TopArea)
    TopArea.Parent = Card

    local Body = Novo("Frame", {
        Name                   = "Body",
        Size                   = UDim2.new(1, -24, 1, -62),
        Position               = UDim2.new(0, 12, 0, 56),
        BackgroundTransparency = 1,
        ZIndex                 = 6
    }, Card)

    Novo("UIListLayout", {
        Padding   = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, Body)

    -- 1) DROPDOWN BOSS
    local BossHeader = Novo("TextButton", {
        Name             = "BossSelectBtn",
        LayoutOrder      = 1,
        Size             = UDim2.new(1, 0, 0, 26),
        BackgroundColor3 = self.Colors.BgDeep,
        BorderSizePixel  = 0,
        AutoButtonColor  = false,
        Text             = "",
        ZIndex           = 7
    }, Body)
    Arredondar(BossHeader, R_9)

    local BossHeaderStroke = Novo("UIStroke", {
        Color           = self.AccentColor,
        Thickness       = 1,
        Transparency    = 0.65,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    }, BossHeader)

    local BossDot = Novo("Frame", {
        Name             = "Dot",
        Size             = UDim2.new(0, 6, 0, 6),
        Position         = UDim2.new(0, 10, 0.5, -3),
        BackgroundColor3 = self.AccentColor,
        BorderSizePixel  = 0,
        Visible          = (contarBosses() > 0),
        ZIndex           = 8
    }, BossHeader)
    Arredondar(BossDot, R_PILL)

    local BossStatusLabel = Novo("TextLabel", {
        Name                   = "BossLabel",
        Size                   = UDim2.new(1, -46, 1, 0),
        Position               = UDim2.new(0, (contarBosses() > 0) and 22 or 10, 0, 0),
        BackgroundTransparency = 1,
        Text                   = textoResumoBoss(),
        TextColor3             = (contarBosses() > 0) and self.Colors.TextMain or self.Colors.TextSub,
        Font                   = FONT_BOLD,
        TextSize               = 10,
        TextXAlignment         = Enum.TextXAlignment.Left,
        TextTruncate           = Enum.TextTruncate.AtEnd,
        ZIndex                 = 8
    }, BossHeader)

    local BossArrow = Novo("TextLabel", {
        Name                   = "Arrow",
        Size                   = UDim2.new(0, 20, 1, 0),
        Position               = UDim2.new(1, -24, 0, 0),
        BackgroundTransparency = 1,
        Text                   = "▼",
        TextColor3             = self.AccentColor,
        Font                   = FONT_BOLD,
        TextSize               = 9,
        ZIndex                 = 8
    }, BossHeader)

    local BossDrop = Novo("Frame", {
        Name             = "BossDrop",
        LayoutOrder      = 2,
        Size             = UDim2.new(1, 0, 0, H_DROP_BOSS),
        BackgroundColor3 = self.Colors.BgDeep,
        BorderSizePixel  = 0,
        Visible          = false,
        ClipsDescendants = true,
        ZIndex           = 7
    }, Body)
    Arredondar(BossDrop, R_9)

    local BossDropStroke = Novo("UIStroke", {
        Color           = self.AccentColor,
        Thickness       = 1,
        Transparency    = 0.78,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    }, BossDrop)

    local TodosBtn = Novo("TextButton", {
        Name             = "TodosBtn",
        Size             = UDim2.new(1, -12, 0, 22),
        Position         = UDim2.new(0, 6, 0, 6),
        BorderSizePixel  = 0,
        AutoButtonColor  = false,
        Font             = FONT_BLACK,
        TextSize         = 10,
        Text             = "Todos os Bosses",
        ZIndex           = 8
    }, BossDrop)
    Arredondar(TodosBtn, R_6)
    local TodosScale = Novo("UIScale", { Scale = 1 }, TodosBtn)
    self:ConectarFeedbackEscala(TodosBtn, TodosScale, 1, 0.94)

    local BossScroll = Novo("ScrollingFrame", {
        Name                   = "BossScroll",
        Size                   = UDim2.new(1, -12, 1, -38),
        Position               = UDim2.new(0, 6, 0, 32),
        BackgroundTransparency = 1,
        BorderSizePixel        = 0,
        ScrollBarThickness     = 2,
        ScrollBarImageColor3   = self.AccentColor,
        CanvasSize             = UDim2.new(0, 0, 0, 0),
        ElasticBehavior        = Enum.ElasticBehavior.WhenScrollable,
        ZIndex                 = 8
    }, BossDrop)

    local BossLayout = Novo("UIListLayout", {
        Padding   = UDim.new(0, 3),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, BossScroll)

    local function syncBossCanvas()
        if BossScroll and BossScroll.Parent then
            BossScroll.CanvasSize = UDim2.new(0, 0, 0, BossLayout.AbsoluteContentSize.Y + 4)
        end
    end
    self:RegistrarConexao(BossLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncBossCanvas))

    local bossBtns = {}
    local function atualizarVisualBosses(animar)
        local qtd      = contarBosses()
        local todosOn  = (qtd == #BOSSES_D23)
        local bgTodos  = todosOn and self.AccentColor or self.Colors.Item
        local txtTodos = todosOn and (self:IsTemaBranco() and C_BLACK or C_WHITE) or self.Colors.TextSub

        if animar then
            TweenService:Create(TodosBtn, self.Anims.Fast, {
                BackgroundColor3 = bgTodos,
                TextColor3       = txtTodos
            }):Play()
        else
            TodosBtn.BackgroundColor3 = bgTodos
            TodosBtn.TextColor3       = txtTodos
        end

        for i = 1, #bossBtns do
            local it      = bossBtns[i]
            local ativo   = (bossSel[it.nome] == true)
            local bgAlvo  = ativo and self.AccentColor or self.Colors.Item
            local txtAlvo = ativo and (self:IsTemaBranco() and C_BLACK or C_WHITE) or self.Colors.TextSub
            if animar then
                TweenService:Create(it.btn, self.Anims.Fast, {
                    BackgroundColor3 = bgAlvo,
                    TextColor3       = txtAlvo
                }):Play()
            else
                it.btn.BackgroundColor3 = bgAlvo
                it.btn.TextColor3       = txtAlvo
            end
        end

        local temAlgum             = (qtd > 0)
        BossDot.Visible            = temAlgum
        BossStatusLabel.Position   = UDim2.new(0, temAlgum and 22 or 10, 0, 0)
        BossStatusLabel.Size       = UDim2.new(1, temAlgum and -46 or -34, 1, 0)
        BossStatusLabel.Text       = textoResumoBoss()
        BossStatusLabel.TextColor3 = temAlgum and self.Colors.TextMain or self.Colors.TextSub
    end

    local function notificarBoss(nomeModificado)
        if onBossChange then
            taskSpawn(function()
                local ok, err = pcall_(onBossChange, bossSel, nomeModificado)
                if not ok then
                    warn("[ASTRA] Erro na seleção de boss: " .. tostring_(err))
                end
            end)
        end
    end

    TodosBtn.MouseButton1Click:Connect(function()
        local novoEstado = (contarBosses() ~= #BOSSES_D23)
        for _, bNome in ipairs_(BOSSES_D23) do
            bossSel[bNome]                        = novoEstado
            self.SaveData.bossSelecionados[bNome] = novoEstado
        end
        self:SalvarConfig()
        atualizarVisualBosses(true)
        notificarBoss(nil)
    end)

    for idx, bNome in ipairs_(BOSSES_D23) do
        local btn = Novo("TextButton", {
            Name            = "Boss_" .. bNome,
            LayoutOrder     = idx,
            Size            = UDim2.new(1, -4, 0, 22),
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Font            = FONT_BOLD,
            TextSize        = 10,
            Text            = bNome,
            TextXAlignment  = Enum.TextXAlignment.Left,
            ZIndex          = 9
        }, BossScroll)
        Arredondar(btn, R_6)
        Novo("UIPadding", { PaddingLeft = UDim.new(0, 8) }, btn)
        insert(bossBtns, { nome = bNome, btn = btn })

        btn.MouseButton1Click:Connect(function()
            local novoEstado                      = not bossSel[bNome]
            bossSel[bNome]                        = novoEstado
            self.SaveData.bossSelecionados[bNome] = novoEstado
            self:SalvarConfig()
            atualizarVisualBosses(true)
            notificarBoss(bNome)
        end)
    end

    -- 2) DROPDOWN ALIEN
    local AlienHeader = Novo("TextButton", {
        Name             = "AlienSelectBtn",
        LayoutOrder      = 3,
        Size             = UDim2.new(1, 0, 0, 26),
        BackgroundColor3 = self.Colors.BgDeep,
        BorderSizePixel  = 0,
        AutoButtonColor  = false,
        Text             = "",
        ZIndex           = 7
    }, Body)
    Arredondar(AlienHeader, R_9)

    local AlienHeaderStroke = Novo("UIStroke", {
        Color           = self.AccentColor,
        Thickness       = 1,
        Transparency    = 0.65,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    }, AlienHeader)

    local AlienDot = Novo("Frame", {
        Name             = "Dot",
        Size             = UDim2.new(0, 6, 0, 6),
        Position         = UDim2.new(0, 10, 0.5, -3),
        BackgroundColor3 = self.AccentColor,
        BorderSizePixel  = 0,
        Visible          = (alienAtual ~= ""),
        ZIndex           = 8
    }, AlienHeader)
    Arredondar(AlienDot, R_PILL)

    local AlienStatusLabel = Novo("TextLabel", {
        Name                   = "AlienLabel",
        Size                   = UDim2.new(1, -46, 1, 0),
        Position               = UDim2.new(0, (alienAtual ~= "") and 22 or 10, 0, 0),
        BackgroundTransparency = 1,
        Text                   = (alienAtual ~= "") and ("Alien: " .. alienAtual) or "Alien: Selecionar...",
        TextColor3             = (alienAtual ~= "") and self.Colors.TextMain or self.Colors.TextSub,
        Font                   = FONT_BOLD,
        TextSize               = 10,
        TextXAlignment         = Enum.TextXAlignment.Left,
        TextTruncate           = Enum.TextTruncate.AtEnd,
        ZIndex                 = 8
    }, AlienHeader)

    local AlienArrow = Novo("TextLabel", {
        Name                   = "Arrow",
        Size                   = UDim2.new(0, 20, 1, 0),
        Position               = UDim2.new(1, -24, 0, 0),
        BackgroundTransparency = 1,
        Text                   = "▼",
        TextColor3             = self.AccentColor,
        Font                   = FONT_BOLD,
        TextSize               = 9,
        ZIndex                 = 8
    }, AlienHeader)

    local AlienDrop = Novo("Frame", {
        Name             = "AlienDrop",
        LayoutOrder      = 4,
        Size             = UDim2.new(1, 0, 0, H_DROP_ALIEN),
        BackgroundColor3 = self.Colors.BgDeep,
        BorderSizePixel  = 0,
        Visible          = false,
        ClipsDescendants = true,
        ZIndex           = 7
    }, Body)
    Arredondar(AlienDrop, R_9)

    local AlienDropStroke = Novo("UIStroke", {
        Color           = self.AccentColor,
        Thickness       = 1,
        Transparency    = 0.78,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    }, AlienDrop)

    local SearchBox = Novo("TextBox", {
        Name              = "SearchBox",
        Size              = UDim2.new(1, -104, 0, 24),
        Position          = UDim2.new(0, 6, 0, 6),
        BackgroundColor3  = self.Colors.Item,
        BorderSizePixel   = 0,
        Text              = "",
        PlaceholderText   = "Buscar alien...",
        PlaceholderColor3 = self.Colors.TextDim,
        TextColor3        = self.Colors.TextMain,
        Font              = FONT_MEDIUM,
        TextSize          = 10,
        ClearTextOnFocus  = false,
        ZIndex            = 8
    }, AlienDrop)
    Arredondar(SearchBox, R_6)
    Novo("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, SearchBox)

    local UnmorphBtn = Novo("TextButton", {
        Name             = "UnmorphBtn",
        Size             = UDim2.new(0, 88, 0, 24),
        Position         = UDim2.new(1, -94, 0, 6),
        BackgroundColor3 = self.Colors.Item,
        BorderSizePixel  = 0,
        AutoButtonColor  = false,
        Text             = "Destransformar",
        TextColor3       = self.Colors.TextDim,
        Font             = FONT_BOLD,
        TextSize         = 9,
        ZIndex           = 8
    }, AlienDrop)
    Arredondar(UnmorphBtn, R_6)

    local UnmorphStroke = Novo("UIStroke", {
        Color           = self.AccentColor,
        Thickness       = 1,
        Transparency    = 0.78,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    }, UnmorphBtn)
    local UnmorphScale = Novo("UIScale", { Scale = 1 }, UnmorphBtn)
    self:ConectarFeedbackEscala(UnmorphBtn, UnmorphScale, 1, 0.92)

    local AlienScroll = Novo("ScrollingFrame", {
        Name                   = "AlienScroll",
        Size                   = UDim2.new(1, -12, 1, -40),
        Position               = UDim2.new(0, 6, 0, 34),
        BackgroundTransparency = 1,
        BorderSizePixel        = 0,
        ScrollBarThickness     = 2,
        ScrollBarImageColor3   = self.AccentColor,
        CanvasSize             = UDim2.new(0, 0, 0, 0),
        ElasticBehavior        = Enum.ElasticBehavior.WhenScrollable,
        ZIndex                 = 8
    }, AlienDrop)

    local AlienLayout = Novo("UIListLayout", {
        Padding   = UDim.new(0, 3),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, AlienScroll)

    local function syncAlienCanvas()
        if AlienScroll and AlienScroll.Parent then
            AlienScroll.CanvasSize = UDim2.new(0, 0, 0, AlienLayout.AbsoluteContentSize.Y + 4)
        end
    end
    self:RegistrarConexao(AlienLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncAlienCanvas))

    local alienBtns = {}
    local function atualizarVisualAliens(animar)
        for i = 1, #alienBtns do
            local it      = alienBtns[i]
            local ativo   = (alienAtual == it.nome)
            local bgAlvo  = ativo and self.AccentColor or self.Colors.Item
            local txtAlvo = ativo and (self:IsTemaBranco() and C_BLACK or C_WHITE) or self.Colors.TextSub
            if animar then
                TweenService:Create(it.btn, self.Anims.Fast, {
                    BackgroundColor3 = bgAlvo,
                    TextColor3       = txtAlvo
                }):Play()
            else
                it.btn.BackgroundColor3 = bgAlvo
                it.btn.TextColor3       = txtAlvo
            end
        end
        local temAlien              = (alienAtual ~= "")
        AlienDot.Visible            = temAlien
        AlienStatusLabel.Position   = UDim2.new(0, temAlien and 22 or 10, 0, 0)
        AlienStatusLabel.Size       = UDim2.new(1, temAlien and -46 or -34, 1, 0)
        AlienStatusLabel.Text       = temAlien and ("Alien: " .. alienAtual) or "Alien: Selecionar..."
        AlienStatusLabel.TextColor3 = temAlien and self.Colors.TextMain or self.Colors.TextSub
        UnmorphBtn.TextColor3       = temAlien and self.Colors.TextMain or self.Colors.TextDim
        UnmorphStroke.Transparency  = temAlien and 0.35 or 0.85
    end

    for idx, nome in ipairs_(ALIENS_RAID) do
        local btn = Novo("TextButton", {
            Name            = "BossAlien_" .. nome,
            LayoutOrder     = idx,
            Size            = UDim2.new(1, -4, 0, 22),
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Font            = FONT_BOLD,
            TextSize        = 10,
            Text            = nome,
            TextXAlignment  = Enum.TextXAlignment.Left,
            ZIndex          = 9
        }, AlienScroll)
        Arredondar(btn, R_6)
        Novo("UIPadding", { PaddingLeft = UDim.new(0, 8) }, btn)
        insert(alienBtns, { nome = nome, btn = btn })

        btn.MouseButton1Click:Connect(function()
            alienAtual              = nome
            self.SaveData.bossAlien = nome
            self:SalvarConfig()
            atualizarVisualAliens(true)
            if onAlienChange then
                taskSpawn(function()
                    local ok, err = pcall_(onAlienChange, nome)
                    if not ok then
                        warn("[ASTRA] Erro no Alien Boss: " .. tostring_(err))
                    end
                end)
            end
        end)
    end

    UnmorphBtn.MouseButton1Click:Connect(function()
        alienAtual              = ""
        self.SaveData.bossAlien = ""
        self:SalvarConfig()
        atualizarVisualAliens(true)
        if onAlienChange then
            taskSpawn(function()
                local ok, err = pcall_(onAlienChange, "")
                if not ok then
                    warn("[ASTRA] Erro ao destransformar Alien Boss: " .. tostring_(err))
                end
            end)
        end
    end)

    SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        local q = lower(SearchBox.Text)
        for i = 1, #alienBtns do
            local it       = alienBtns[i]
            it.btn.Visible = (q == "" or find(lower(it.nome), q, 1, true) ~= nil)
        end
        syncAlienCanvas()
    end)

    insert(self._FecharInputs, function()
        if SearchBox:IsFocused() then
            pcall_(function() SearchBox:ReleaseFocus(false) end)
        end
    end)

    local function atualizarAltura(instantaneo)
        local hAlvo = calcularAlturaAlvo()
        if instantaneo then
            Card.Size = UDim2.new(1, 0, 0, hAlvo)
        else
            TweenService:Create(Card, self.Anims.Smooth, { Size = UDim2.new(1, 0, 0, hAlvo) }):Play()
        end
    end

    BossHeader.MouseButton1Click:Connect(function()
        if not toggled then
            return
        end
        bossDropAberto   = not bossDropAberto
        BossDrop.Visible = bossDropAberto
        BossArrow.Text   = bossDropAberto and "▲" or "▼"
        if bossDropAberto then
            syncBossCanvas()
        end
        atualizarAltura(false)
    end)

    AlienHeader.MouseButton1Click:Connect(function()
        if not toggled then
            return
        end
        alienDropAberto   = not alienDropAberto
        AlienDrop.Visible = alienDropAberto
        AlienArrow.Text   = alienDropAberto and "▲" or "▼"
        if not alienDropAberto then
            pcall_(function() SearchBox:ReleaseFocus(false) end)
        else
            syncAlienCanvas()
        end
        atualizarAltura(false)
    end)

    atualizarVisualBosses(false)
    atualizarVisualAliens(false)

    insert(updaters, function()
        BossHeaderStroke.Color           = self.AccentColor
        BossDot.BackgroundColor3         = self.AccentColor
        BossArrow.TextColor3             = self.AccentColor
        BossDropStroke.Color             = self.AccentColor
        BossScroll.ScrollBarImageColor3  = self.AccentColor
        AlienHeaderStroke.Color          = self.AccentColor
        AlienDot.BackgroundColor3        = self.AccentColor
        AlienArrow.TextColor3            = self.AccentColor
        AlienDropStroke.Color            = self.AccentColor
        UnmorphStroke.Color              = self.AccentColor
        AlienScroll.ScrollBarImageColor3 = self.AccentColor
        atualizarVisualBosses(false)
        atualizarVisualAliens(false)
    end)

    Card.Parent = targetPage

    local function aplicarVisual(ativo, instantaneo)
        toggled = ativo
        if not ativo then
            bossDropAberto    = false
            alienDropAberto   = false
            BossDrop.Visible  = false
            AlienDrop.Visible = false
            BossArrow.Text    = "▼"
            AlienArrow.Text   = "▼"
            pcall_(function() SearchBox:ReleaseFocus(false) end)
        end
        sw.SetState(ativo, instantaneo)
        if instantaneo then
            CardAura.Transparency          = ativo and 0.4 or 1
            BossHeaderStroke.Transparency  = ativo and 0.45 or 0.65
            AlienHeaderStroke.Transparency = ativo and 0.45 or 0.65
        else
            TweenService:Create(CardAura, self.Anims.Smooth, { Transparency = ativo and 0.4 or 1 }):Play()
            TweenService:Create(BossHeaderStroke, self.Anims.Smooth, { Transparency = ativo and 0.45 or 0.65 }):Play()
            TweenService:Create(AlienHeaderStroke, self.Anims.Smooth, { Transparency = ativo and 0.45 or 0.65 }):Play()
        end
        atualizarAltura(instantaneo)
    end

    self:ConectarFeedbackEscala(TopButton, CardScale, 1.01, 0.98)

    TopButton.MouseButton1Click:Connect(function()
        jaInteragiu = true
        local novo  = not toggled
        aplicarVisual(novo, false)

        self.SaveData.toggles[tabName]           = self.SaveData.toggles[tabName] or {}
        self.SaveData.toggles[tabName][nomeCard] = novo
        self:SalvarConfig()

        if onToggle then
            taskSpawn(function()
                local ok, err = pcall_(onToggle, novo, bossSel, alienAtual)
                if not ok then
                    warn("[ASTRA] Erro em '" .. nomeCard .. "': " .. tostring_(err))
                end
            end)
        end
    end)

    self:RegisterAccent(function()
        sw.UpdateTheme()
        for _, fn in ipairs_(updaters) do
            pcall_(fn)
        end
    end)

    local salvo         = self.SaveData.toggles[tabName]
    local estadoInicial = (type_(salvo) == "table" and salvo[nomeCard] == true)
    aplicarVisual(estadoInicial, true)

    if estadoInicial and onToggle then
        insert(self._InitCallbacks, function()
            if jaInteragiu then
                return
            end
            local ok, err = pcall_(onToggle, toggled, bossSel, alienAtual)
            if not ok then
                warn("[ASTRA] Erro em '" .. nomeCard .. "': " .. tostring_(err))
            end
        end)
    end
end

-- - - - - - - - - - - - - - - - - - - 
-- [11] SELETOR TEMA
-- - - - - - - - - - - - - - - - - - - 
function AstraHub:CreateThemeSelector(tabName)
    local targetPage = self.Pages[tabName]
    if not targetPage then
        return
    end

    local tabEntry     = self.TabEntries[tabName]
    local pageScaleRef = tabEntry and tabEntry.scale or nil

    local Card = Novo("Frame", {
        Name             = "ThemeSelector",
        Size             = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = self.Colors.Item,
        BorderSizePixel  = 0,
        ZIndex           = 5,
        ClipsDescendants = true
    })
    Arredondar(Card, R_14)

    local CardStroke = Novo("UIStroke", {
        Thickness       = 1.2,
        Color           = self.AccentColor,
        Transparency    = 0.5,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    }, Card)
    self:RegisterAccent(function()
        if CardStroke and CardStroke.Parent then
            CardStroke.Color = self.AccentColor
        end
    end)

    Novo("TextLabel", {
        Name                   = "Icon",
        Size                   = UDim2.new(0, 18, 0, 18),
        Position               = UDim2.new(0, 10, 0.5, -9),
        BackgroundTransparency = 1,
        Text                   = "🎨",
        TextColor3             = self.Colors.TextMain,
        Font                   = FONT_BOLD,
        TextSize               = 12,
        TextXAlignment         = Enum.TextXAlignment.Center,
        TextYAlignment         = Enum.TextYAlignment.Center,
        ZIndex                 = 6
    }, Card)

    Novo("TextLabel", {
        Name                   = "Title",
        Size                   = UDim2.new(0, 36, 0, 16),
        Position               = UDim2.new(0, 30, 0.5, -8),
        BackgroundTransparency = 1,
        Text                   = "Tema",
        TextColor3             = self.Colors.TextMain,
        Font                   = FONT_BLACK,
        TextSize               = 10,
        TextXAlignment         = Enum.TextXAlignment.Left,
        TextYAlignment         = Enum.TextYAlignment.Center,
        ZIndex                 = 6
    }, Card)

    Novo("Frame", {
        Name                   = "Separator",
        Size                   = UDim2.new(0, 1, 0, 18),
        Position               = UDim2.new(0, 70, 0.5, -9),
        BackgroundColor3       = self.Colors.TextDim,
        BackgroundTransparency = 0.7,
        BorderSizePixel        = 0,
        ZIndex                 = 6
    }, Card)

    local ScrollFrame = Novo("ScrollingFrame", {
        Name                   = "ScrollFrame",
        Size                   = UDim2.new(1, -82, 0, 32),
        Position               = UDim2.new(0, 78, 0.5, -16),
        BackgroundTransparency = 1,
        BorderSizePixel        = 0,
        ScrollBarThickness     = 0,
        ScrollingEnabled       = false,
        CanvasSize             = UDim2.new(0, 0, 0, 32),
        ScrollingDirection     = Enum.ScrollingDirection.X,
        ZIndex                 = 6
    })

    Novo("UIPadding", {
        PaddingLeft  = UDim.new(0, 2),
        PaddingRight = UDim.new(0, 4)
    }, ScrollFrame)

    local HLayout = Novo("UIListLayout", {
        Padding           = UDim.new(0, 4),
        FillDirection     = Enum.FillDirection.Horizontal,
        SortOrder         = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Center
    }, ScrollFrame)

    local function syncTemasScroll()
        if not ScrollFrame or not ScrollFrame.Parent then
            return
        end
        local escala = self:ObterEscalaEfetiva(pageScaleRef)
        if escala < 0.05 then
            return
        end
        local larguraTotal           = (HLayout.AbsoluteContentSize.X / escala) + 6
        local larguraVisivel         = ScrollFrame.AbsoluteSize.X / escala
        ScrollFrame.CanvasSize       = UDim2.new(0, larguraTotal, 0, 32)
        ScrollFrame.ScrollingEnabled = (larguraTotal > larguraVisivel + 1)
    end
    self:RegistrarConexao(HLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncTemasScroll))
    self:RegistrarConexao(ScrollFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncTemasScroll))
    insert(self._PosMount, syncTemasScroll)
    if tabEntry then
        insert(tabEntry.syncExtras, syncTemasScroll)
    end

    local themeAnelStrokes = {}
    local flashVersao      = 0

    for i, tema in ipairs_(self.Themes) do
        local isActive = (tema.nome == self.CurrentThemeName)

        local Anel = Novo("Frame", {
            Name                   = "Anel_" .. tema.nome,
            Size                   = UDim2.new(0, 28, 0, 28),
            BackgroundTransparency = 1,
            LayoutOrder            = i,
            ZIndex                 = 6
        })
        Arredondar(Anel, R_PILL)

        local AnelStroke = Novo("UIStroke", {
            Thickness       = 1.5,
            Color           = tema.cor,
            Transparency    = isActive and 0 or 1,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        }, Anel)
        themeAnelStrokes[tema.nome] = AnelStroke

        local btn = Novo("TextButton", {
            Name             = "Tema_" .. tema.nome,
            Size             = UDim2.new(0, 20, 0, 20),
            Position         = UDim2.new(0.5, 0, 0.5, 0),
            AnchorPoint      = Vector2.new(0.5, 0.5),
            BackgroundColor3 = tema.cor,
            Text             = "",
            AutoButtonColor  = false,
            ZIndex           = 7
        })
        Arredondar(btn, R_PILL)

        local btnScale = Novo("UIScale", { Scale = 1 }, btn)
        local btnHoverStroke = Novo("UIStroke", {
            Thickness       = 1.2,
            Color           = self.Colors.TextMain,
            Transparency    = 1,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        }, btn)

        btn.MouseEnter:Connect(function()
            TweenService:Create(btnScale, self.Anims.Fast, { Scale = 1.10 }):Play()
            TweenService:Create(btnHoverStroke, self.Anims.Fast, { Transparency = 0.4 }):Play()
        end)

        btn.MouseLeave:Connect(function()
            TweenService:Create(btnScale, self.Anims.Fast, { Scale = 1 }):Play()
            TweenService:Create(btnHoverStroke, self.Anims.Fast, { Transparency = 1 }):Play()
        end)

        btn.MouseButton1Click:Connect(function()
            if tema.nome == self.CurrentThemeName then
                return
            end

            self:ApplyTheme(tema.nome)

            for nome, s in pairs_(themeAnelStrokes) do
                if s and s.Parent then
                    TweenService:Create(s, self.Anims.Theme, {
                        Transparency = (nome == tema.nome) and 0 or 1
                    }):Play()
                end
            end

            flashVersao    = flashVersao + 1
            local meuFlash = flashVersao
            TweenService:Create(CardStroke, self.Anims.ThemeFlash, { Transparency = 0 }):Play()
            taskDelay(0.25, function()
                if meuFlash == flashVersao and CardStroke and CardStroke.Parent then
                    TweenService:Create(CardStroke, self.Anims.Theme, { Transparency = 0.5 }):Play()
                end
            end)
        end)

        btn.Parent  = Anel
        Anel.Parent = ScrollFrame
    end

    ScrollFrame.Parent = Card
    Card.Parent        = targetPage
end

-- - - - - - - - - - - - - - - - - - - 
-- [12] BUILD & MOUNT
-- - - - - - - - - - - - - - - - - - - 
function AstraHub:Build()
    local ScreenGui = Novo("ScreenGui", {
        Name           = self.UiName,
        ResetOnSpawn   = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder   = 999
    })
    self.GuiElements.ScreenGui = ScreenGui

    local MainFrame = Novo("Frame", {
        Name             = "MainFrame",
        Size             = UDim2.new(0, BASE_W, 0, BASE_H),
        Position         = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint      = Vector2.new(0.5, 0.5),
        BackgroundColor3 = self.Colors.Bg,
        BorderSizePixel  = 0,
        Active           = true,
        ClipsDescendants = true,
        Visible          = true,
        ZIndex           = 2
    })
    Arredondar(MainFrame, R_22)
    self.GuiElements.MainFrame = MainFrame

    Novo("UIGradient", {
        Rotation = 90,
        Color    = ColorSequence.new({
            ColorSequenceKeypoint.new(0,   C_BG_TOP),
            ColorSequenceKeypoint.new(0.5, self.Colors.Bg),
            ColorSequenceKeypoint.new(1,   self.Colors.BgDeep)
        })
    }, MainFrame)

    local MainScale = Novo("UIScale", { Scale = 0 }, MainFrame)
    self.GuiElements.MainScale = MainScale

    local MainLedStroke = Novo("UIStroke", {
        Thickness       = 3.5,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Color           = self.Colors.TextMain
    }, MainFrame)
    self:ApplyLedEffect(MainLedStroke)
    self:RegisterPulse(MainLedStroke, 0, 0.15)

    local function podeArrastar()
        return not self.IsAnimating and not self._DraggingSlider
    end

    local TopBar = Novo("Frame", {
        Name                   = "TopBar",
        Size                   = UDim2.new(1, 0, 0, 40),
        BackgroundTransparency = 1,
        ZIndex                 = 3,
        Active                 = true
    })
    self:MakeDraggable(TopBar, MainFrame, podeArrastar, function(ativo)
        self._DraggingWindow = ativo
    end)

    local Logo = Novo("ImageLabel", {
        Name                   = "Logo",
        Size                   = UDim2.new(0, 20, 0, 20),
        Position               = UDim2.new(0, 16, 0.5, -10),
        BackgroundTransparency = 1,
        Image                  = "rbxassetid://130955252480075",
        ZIndex                 = 3
    }, TopBar)
    local LogoShimmer = Novo("UIGradient", { Color = C_SEQ_SHIMMER }, Logo)
    insert(self.Effects.ShimmerGradients, { grad = LogoShimmer, host = Logo, grupo = "geral" })

    local Title = Novo("TextLabel", {
        Name                   = "Title",
        Size                   = UDim2.new(1, -110, 1, 0),
        Position               = UDim2.new(0, 42, 0, 0),
        BackgroundTransparency = 1,
        Text                   = (self.ClassName ~= "") and ("ASTRA | " .. self.ClassName) or "ASTRA",
        TextColor3             = self.Colors.TextMain,
        Font                   = FONT_BLACK,
        TextSize               = 12,
        TextXAlignment         = Enum.TextXAlignment.Left,
        TextTruncate           = Enum.TextTruncate.AtEnd
    }, TopBar)
    local TitleShimmer = Novo("UIGradient", { Color = C_SEQ_SHIMMER }, Title)
    insert(self.Effects.ShimmerGradients, { grad = TitleShimmer, host = Title, grupo = "geral" })

    local CloseBtn = Novo("TextButton", {
        Name                   = "CloseBtn",
        Size                   = UDim2.new(0, 26, 0, 26),
        Position               = UDim2.new(1, -32, 0.5, -13),
        BackgroundColor3       = C_CLOSE_BG,
        BackgroundTransparency = 0.9,
        AutoButtonColor        = false,
        Text                   = "X",
        TextColor3             = C_TEXT_HOVER,
        Font                   = FONT_BOLD,
        TextSize               = 12,
        ZIndex                 = 4
    })
    Arredondar(CloseBtn, R_PILL)
    CloseBtn.Parent = TopBar
    TopBar.Parent   = MainFrame

    CloseBtn.MouseEnter:Connect(function()
        TweenService:Create(CloseBtn, self.Anims.Fast, { TextColor3 = self.AccentColor }):Play()
    end)
    CloseBtn.MouseLeave:Connect(function()
        TweenService:Create(CloseBtn, self.Anims.Fast, { TextColor3 = C_TEXT_HOVER }):Play()
    end)

    local OpenBtn = Novo("TextButton", {
        Name                   = "OpenBtn",
        Size                   = UDim2.new(0, 65, 0, 26),
        Position               = UDim2.new(0, 15, 0.5, -13),
        AnchorPoint            = Vector2.new(0, 0.5),
        BackgroundColor3       = self.Colors.Bg,
        BackgroundTransparency = 0,
        AutoButtonColor        = false,
        Active                 = true,
        Text                   = "",
        Visible                = false,
        ZIndex                 = 3
    })
    Arredondar(OpenBtn, R_12)
    self.GuiElements.OpenBtn = OpenBtn

    local checkOpenBtnDragged = self:MakeDraggable(OpenBtn, OpenBtn, podeArrastar)

    local OpenText = Novo("TextLabel", {
        Size                   = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text                   = "ASTRA",
        TextColor3             = self.Colors.TextMain,
        Font                   = FONT_BLACK,
        TextSize               = 10
    }, OpenBtn)
    local OpenTextShimmer = Novo("UIGradient", { Color = C_SEQ_SHIMMER }, OpenText)
    insert(self.Effects.ShimmerGradients, { grad = OpenTextShimmer, host = OpenBtn, grupo = "OpenBtn" })

    local OpenScale = Novo("UIScale", { Scale = 0 }, OpenBtn)
    self.GuiElements.OpenScale = OpenScale

    local OpenLedStroke = Novo("UIStroke", {
        Thickness       = 3,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Color           = self.Colors.TextMain
    }, OpenBtn)
    self:ApplyLedEffect(OpenLedStroke, "OpenBtn")
    self:RegisterPulse(OpenLedStroke, 0, 0.15, "OpenBtn")

    CloseBtn.MouseButton1Click:Connect(function()
        if self.IsAnimating then
            return
        end
        self.IsAnimating = true
        self:CancelarInteracoesAtivas()
        self._DraggingWindow = false
        self._DraggingSlider = false
        local t1 = TweenService:Create(MainScale, self.Anims.Close, { Scale = 0 })
        t1:Play()
        t1.Completed:Wait()
        if not self.Vivo or not MainFrame or not MainFrame.Parent then
            self.IsAnimating = false
            return
        end
        MainFrame.Visible = false
        OpenBtn.Position  = self:CalcularPosicaoSegura(OpenBtn, OpenBtn.Position, Vector2.new(65, 26))
        OpenScale.Scale   = 0
        OpenBtn.Visible   = true
        local t2 = TweenService:Create(OpenScale, self.Anims.Spring, { Scale = 1 })
        t2:Play()
        t2.Completed:Wait()
        self.IsAnimating = false
        self:ReconciliarBotoes()
    end)

    OpenBtn.MouseButton1Click:Connect(function()
        if checkOpenBtnDragged() or self.IsAnimating then
            return
        end
        self.IsAnimating = true
        local t1 = TweenService:Create(OpenScale, self.Anims.Close, { Scale = 0 })
        t1:Play()
        t1.Completed:Wait()
        if not self.Vivo or not OpenBtn or not OpenBtn.Parent then
            self.IsAnimating = false
            return
        end
        OpenBtn.Visible = false
        self:AtualizarEscalaResponsiva(true)
        MainScale.Scale   = 0
        MainFrame.Visible = true
        local t2 = TweenService:Create(MainScale, self.Anims.Spring, { Scale = self.TargetScale })
        t2:Play()
        t2.Completed:Wait()
        self.IsAnimating = false
        if not self.Vivo or not MainFrame.Parent then
            return
        end
        self:AtualizarEscalaResponsiva(false)
        self:ReconciliarBotoes()
        self:SincronizarLayouts()
        self:AtualizarIndicadorAba(false)
    end)

    self:RegistrarConexao(MainFrame:GetPropertyChangedSignal("Visible"):Connect(function()
        self:ReconciliarBotoes()
    end))
    self:RegistrarConexao(OpenBtn:GetPropertyChangedSignal("Visible"):Connect(function()
        self:ReconciliarBotoes()
    end))

    local Sidebar = Novo("ScrollingFrame", {
        Name                   = "Sidebar",
        Size                   = UDim2.new(0, 115, 1, -100),
        Position               = UDim2.new(0, 12, 0, 40),
        BackgroundTransparency = 1,
        ScrollBarThickness     = 0,
        BorderSizePixel        = 0,
        ZIndex                 = 3
    })
    self.GuiElements.Sidebar = Sidebar

    local SidebarLayout = Novo("UIListLayout", {
        Padding   = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, Sidebar)
    local function syncSidebarCanvas()
        if not Sidebar or not Sidebar.Parent then
            return
        end
        local escala = self:ObterEscalaEfetiva(nil)
        if escala < 0.05 then
            return
        end
        Sidebar.CanvasSize = UDim2.new(0, 0, 0, SidebarLayout.AbsoluteContentSize.Y / escala)
    end
    self:RegistrarConexao(SidebarLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncSidebarCanvas))
    self:RegistrarConexao(Sidebar:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
        self:AtualizarIndicadorAba(false)
    end))
    insert(self._PosMount, syncSidebarCanvas)

    Novo("TextLabel", {
        Name                   = "SidebarHeader",
        Size                   = UDim2.new(1, -6, 0, 16),
        BackgroundTransparency = 1,
        Text                   = "> OPÇÕES",
        TextColor3             = self.Colors.TextDim,
        Font                   = FONT_MEDIUM,
        TextSize               = 9,
        TextXAlignment         = Enum.TextXAlignment.Left,
        LayoutOrder            = -1
    }, Sidebar)
    Sidebar.Parent = MainFrame

    local SidebarOverlay = Novo("Frame", {
        Name                   = "SidebarOverlay",
        Size                   = UDim2.new(0, 115, 1, -100),
        Position               = UDim2.new(0, 12, 0, 40),
        BackgroundTransparency = 1,
        ClipsDescendants       = true,
        ZIndex                 = 4
    })
    self.GuiElements.SidebarOverlay = SidebarOverlay

    local GlobalIndicator = Novo("Frame", {
        Name             = "GlobalIndicator",
        Size             = UDim2.new(0, 3, 0, 16),
        Position         = UDim2.new(0, 4, 0, 30),
        BackgroundColor3 = self.AccentColor,
        BorderSizePixel  = 0,
        ZIndex           = 4
    })
    Arredondar(GlobalIndicator, R_PILL)
    GlobalIndicator.Parent = SidebarOverlay
    SidebarOverlay.Parent  = MainFrame
    self.GuiElements.GlobalIndicator = GlobalIndicator
    self:RegisterAccent(function()
        if GlobalIndicator and GlobalIndicator.Parent then
            GlobalIndicator.BackgroundColor3 = self.AccentColor
        end
    end)

    local Footer = Novo("Frame", {
        Name                   = "SidebarFooter",
        Size                   = UDim2.new(0, 115, 0, 50),
        Position               = UDim2.new(0, 12, 1, -55),
        BackgroundTransparency = 1,
        ZIndex                 = 3
    })

    local AvatarShadow = Novo("Frame", {
        Name                   = "AvatarShadow",
        Size                   = UDim2.new(0, 24, 0, 24),
        Position               = UDim2.new(0, 2, 0, 2),
        BackgroundColor3       = C_BLACK,
        BackgroundTransparency = 0.4,
        BorderSizePixel        = 0,
        ZIndex                 = 3
    })
    Arredondar(AvatarShadow, R_PILL)
    AvatarShadow.Parent = Footer

    local Avatar = Novo("ImageLabel", {
        Name                   = "Avatar",
        Size                   = UDim2.new(0, 24, 0, 24),
        Position               = UDim2.new(0, 0, 0, 0),
        BackgroundTransparency = 1,
        Image                  = "rbxasset://textures/ui/GuiImagePlaceholder.png",
        ZIndex                 = 4
    })
    Arredondar(Avatar, R_PILL)
    local AvatarRing = Novo("UIStroke", {
        Thickness       = 1.5,
        Color           = self.AccentColor,
        Transparency    = 0.25,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    }, Avatar)
    self:RegisterAccent(function()
        if AvatarRing and AvatarRing.Parent then
            AvatarRing.Color = self.AccentColor
        end
    end)
    Avatar.Parent = Footer
    self.GuiElements.Avatar = Avatar

    local realPlayerName = "Usuário"
    if self.Player then
        local dn = self.Player.DisplayName
        realPlayerName = (type_(dn) == "string" and dn ~= "") and dn or self.Player.Name
    end
    local realNameChars = QuebrarCharsUtf8(realPlayerName)
    local nomeCensurado = (self.SaveData.censorName == true)
    local censorSeq     = 0
    local MASK_LEN      = 6

    local PlayerNameLabel = Novo("TextLabel", {
        Name                   = "PlayerName",
        Size                   = UDim2.new(1, -58, 0, 12),
        Position               = UDim2.new(0, 32, 0, 0),
        BackgroundTransparency = 1,
        Text                   = nomeCensurado and GerarTextoCripto(MASK_LEN) or realPlayerName,
        TextColor3             = nomeCensurado and self.Colors.TextSub or self.Colors.TextMain,
        Font                   = FONT_BOLD,
        TextSize               = 10,
        TextXAlignment         = Enum.TextXAlignment.Left,
        TextTruncate           = Enum.TextTruncate.AtEnd,
        ZIndex                 = 4
    }, Footer)

    local CensorBtn = Novo("TextButton", {
        Name                   = "CensorNameBtn",
        Size                   = UDim2.new(0, 26, 0, 24),
        Position               = UDim2.new(1, -32, 0, -6),
        BackgroundTransparency = 1,
        Text                   = "",
        AutoButtonColor        = false,
        ZIndex                 = 5
    }, Footer)

    local EyeHolder = Novo("Frame", {
        Name                   = "EyeIcon",
        Size                   = UDim2.new(0, 15, 0, 10),
        Position               = UDim2.new(1, -8, 0.5, 0),
        AnchorPoint            = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        ZIndex                 = 5
    }, CensorBtn)

    local EyeScale = Novo("UIScale", { Scale = 1 }, EyeHolder)
    self:ConectarFeedbackEscala(CensorBtn, EyeScale, 1.08, 0.85)

    local EyeOutline = Novo("Frame", {
        Name             = "Outline",
        Size             = UDim2.new(0, 13, 0, 8),
        Position         = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint      = Vector2.new(0.5, 0.5),
        BackgroundColor3 = C_BLACK,
        BorderSizePixel  = 0,
        ZIndex           = 6
    }, EyeHolder)
    Arredondar(EyeOutline, R_PILL)

    local EyeStroke = Novo("UIStroke", {
        Color           = C_WHITE,
        Thickness       = 1.2,
        Transparency    = 0.05,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    }, EyeOutline)

    local EyePupil = Novo("Frame", {
        Name             = "Pupil",
        Size             = UDim2.new(0, 4, 0, 4),
        Position         = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint      = Vector2.new(0.5, 0.5),
        BackgroundColor3 = C_WHITE,
        BorderSizePixel  = 0,
        ZIndex           = 7
    }, EyeOutline)
    Arredondar(EyePupil, R_PILL)

    local EyeSlashShadow = Novo("Frame", {
        Name             = "SlashShadow",
        Size             = UDim2.new(0, 15, 0, 3),
        Position         = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint      = Vector2.new(0.5, 0.5),
        BackgroundColor3 = C_BLACK,
        BorderSizePixel  = 0,
        Rotation         = -32,
        Visible          = false,
        ZIndex           = 8
    }, EyeHolder)
    Arredondar(EyeSlashShadow, R_PILL)

    local EyeSlash = Novo("Frame", {
        Name             = "Slash",
        Size             = UDim2.new(0, 14, 0, 1),
        Position         = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint      = Vector2.new(0.5, 0.5),
        BackgroundColor3 = C_WHITE,
        BorderSizePixel  = 0,
        Rotation         = -32,
        Visible          = false,
        ZIndex           = 9
    }, EyeHolder)
    Arredondar(EyeSlash, R_PILL)

    local function atualizarIconeOlho(censurado)
        EyeStroke.Transparency = censurado and 0.35 or 0.05
        EyePupil.Visible       = not censurado
        EyeSlashShadow.Visible = censurado
        EyeSlash.Visible       = censurado
    end

    local function animarCensuraNome(alvoCensurado)
        censorSeq      = censorSeq + 1
        local minhaSeq = censorSeq

        if alvoCensurado then
            local destino     = GerarTextoCripto(MASK_LEN)
            local totalPassos = 10
            taskSpawn(function()
                for passo = 1, totalPassos do
                    if not self.Vivo or censorSeq ~= minhaSeq or not PlayerNameLabel or not PlayerNameLabel.Parent then
                        return
                    end
                    local travados       = floor((passo / totalPassos) * MASK_LEN)
                    local prefixo        = (travados > 0) and sub(destino, 1, travados) or ""
                    PlayerNameLabel.Text = prefixo .. GerarTextoCripto(MASK_LEN - travados)
                    taskWait(0.032)
                end
                if self.Vivo and censorSeq == minhaSeq and PlayerNameLabel and PlayerNameLabel.Parent then
                    PlayerNameLabel.Text = destino
                    TweenService:Create(PlayerNameLabel, self.Anims.Fast, { TextColor3 = self.Colors.TextSub }):Play()
                end
            end)
        else
            local totalChars  = #realNameChars
            local totalPassos = clamp(totalChars * 2, 8, 14)
            taskSpawn(function()
                for passo = 1, totalPassos do
                    if not self.Vivo or censorSeq ~= minhaSeq or not PlayerNameLabel or not PlayerNameLabel.Parent then
                        return
                    end
                    local revelados      = floor((passo / totalPassos) * totalChars)
                    local prefixo        = (revelados > 0) and concat(realNameChars, "", 1, revelados) or ""
                    PlayerNameLabel.Text = prefixo .. GerarTextoCripto(max(0, totalChars - revelados))
                    taskWait(0.032)
                end
                if self.Vivo and censorSeq == minhaSeq and PlayerNameLabel and PlayerNameLabel.Parent then
                    PlayerNameLabel.Text = realPlayerName
                    TweenService:Create(PlayerNameLabel, self.Anims.Fast, { TextColor3 = self.Colors.TextMain }):Play()
                end
            end)
        end
    end

    atualizarIconeOlho(nomeCensurado)

    CensorBtn.MouseButton1Click:Connect(function()
        nomeCensurado            = not nomeCensurado
        self.SaveData.censorName = nomeCensurado
        Env.AstraCensorName      = nomeCensurado
        self:SalvarConfig()
        atualizarIconeOlho(nomeCensurado)
        animarCensuraNome(nomeCensurado)
    end)

    self.GuiElements.StatsText = Novo("TextLabel", {
        Name                   = "StatsText",
        Size                   = UDim2.new(1, -32, 0, 10),
        Position               = UDim2.new(0, 32, 0, 14),
        BackgroundTransparency = 1,
        Text                   = "FPS: -- | --",
        TextColor3             = self.Colors.TextSub,
        Font                   = FONT_ROBOTO,
        TextSize               = 10,
        TextXAlignment         = Enum.TextXAlignment.Left,
        ZIndex                 = 4
    }, Footer)

    self.GuiElements.ClockText = Novo("TextLabel", {
        Name                   = "ClockText",
        Size                   = UDim2.new(0, 55, 0, 14),
        Position               = UDim2.new(0, 0, 0, 34),
        BackgroundTransparency = 1,
        Text                   = "🕒 --:--",
        TextColor3             = self.Colors.TextSub,
        Font                   = FONT_MEDIUM,
        TextSize               = 10,
        TextXAlignment         = Enum.TextXAlignment.Left,
        ZIndex                 = 4
    }, Footer)

    self.GuiElements.DateText = Novo("TextLabel", {
        Name                   = "DateText",
        Size                   = UDim2.new(0, 55, 0, 14),
        Position               = UDim2.new(1, -55, 0, 34),
        BackgroundTransparency = 1,
        Text                   = "--/--/--",
        TextColor3             = self.Colors.TextSub,
        Font                   = FONT_MEDIUM,
        TextSize               = 10,
        TextXAlignment         = Enum.TextXAlignment.Right,
        ZIndex                 = 4
    }, Footer)
    Footer.Parent = MainFrame

    local Divider = Novo("Frame", {
        Name                   = "Divider",
        Size                   = UDim2.new(0, 1, 1, -55),
        Position               = UDim2.new(0, 126, 0, 45),
        BackgroundColor3       = C_WHITE,
        BackgroundTransparency = 0.85,
        BorderSizePixel        = 0,
        ZIndex                 = 3
    })
    Novo("UIGradient", { Rotation = 90, Transparency = T_SEQ_DIVIDER }, Divider)
    Divider.Parent = MainFrame

    local DividerGlow = Novo("Frame", {
        Name                   = "DividerGlow",
        Size                   = UDim2.new(0, 1, 1, -55),
        Position               = UDim2.new(0, 126, 0, 45),
        BackgroundColor3       = self.AccentColor,
        BackgroundTransparency = 0.5,
        BorderSizePixel        = 0,
        ZIndex                 = 4
    })
    self:RegisterAccent(function()
        if DividerGlow and DividerGlow.Parent then
            DividerGlow.BackgroundColor3 = self.AccentColor
        end
    end)
    self.GuiElements.DividerGlowGrad = Novo("UIGradient", { Rotation = 90, Transparency = T_SEQ_DIV_GLOW }, DividerGlow)
    DividerGlow.Parent = MainFrame

    self.GuiElements.ContentArea = Novo("Frame", {
        Name                   = "ContentArea",
        Size                   = UDim2.new(1, -145, 1, -50),
        Position               = UDim2.new(0, 136, 0, 40),
        BackgroundTransparency = 1,
        ZIndex                 = 3
    }, MainFrame)

    MainFrame.Parent = ScreenGui
    OpenBtn.Parent   = ScreenGui
end

function AstraHub:Mount()
    if self._Mounted then
        return false
    end
    local ScreenGui = self.GuiElements.ScreenGui
    if not ScreenGui or not self.Player then
        return false
    end
    self._Mounted = true

    local pg
    for _ = 1, 3 do
        pg = self.Player:WaitForChild("PlayerGui", 10)
        if pg then
            break
        end
        taskWait(1)
    end
    if not pg then
        warn("[ASTRA] PlayerGui não disponível após 3 tentativas")
        return false
    end

    if Env.AstraUiSeq ~= self._Seq then
        return false
    end

    Env.AstraUiAtiva = self
    pcall_(function()
        local antigo = pg:FindFirstChild(self.UiName)
        if antigo and antigo ~= ScreenGui then
            antigo:Destroy()
        end
    end)

    local horaInicial = date("%H:%M")
    local dataInicial = date("%d/%m/%y")
    self.GuiElements.ClockText.Text = "🕒 " .. horaInicial
    self.GuiElements.DateText.Text  = dataInicial
    self.RenderVars.UltimoClock     = horaInicial
    self.RenderVars.UltimaData      = dataInicial

    ScreenGui.Parent = pg

    self:AtualizarEscalaResponsiva(true)
    local openBtn = self.GuiElements.OpenBtn
    if openBtn then
        openBtn.Position = self:CalcularPosicaoSegura(openBtn, openBtn.Position, Vector2.new(65, 26))
    end

    self:RegistrarConexao(ScreenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        if not self.Vivo or not ScreenGui.Parent then
            return
        end
        self:AtualizarEscalaResponsiva(false)
        if openBtn and openBtn.Parent then
            openBtn.Position = self:CalcularPosicaoSegura(openBtn, openBtn.Position, Vector2.new(65, 26))
        end
        if not self.IsAnimating then
            self:SincronizarLayouts()
            self:AtualizarIndicadorAba(false)
        end
    end))

    self:StartEffectsLoop()

    self.IsAnimating = true
    local tOpen = TweenService:Create(self.GuiElements.MainScale, self.Anims.Spring, { Scale = self.TargetScale })
    tOpen.Completed:Connect(function()
        self.IsAnimating = false
        if not self.Vivo or not ScreenGui.Parent then
            return
        end
        self:AtualizarEscalaResponsiva(false)
        self:ReconciliarBotoes()
        self:SincronizarLayouts()
        self:AtualizarIndicadorAba(false)
    end)
    tOpen:Play()

    taskDefer(function()
        if not self.Vivo or not ScreenGui.Parent then
            return
        end
        self:IniciarParticulas()

        local initCbs       = self._InitCallbacks
        self._InitCallbacks = {}
        for i = 1, #initCbs do
            taskSpawn(initCbs[i])
        end
    end)

    taskSpawn(function()
        local avatar = self.GuiElements.Avatar
        if not self.Player or not avatar then
            return
        end
        local okImg, imgResult = pcall_(function()
            return Players:GetUserThumbnailAsync(self.Player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
        end)
        if okImg and imgResult and self.Vivo and avatar.Parent then
            avatar.Image = imgResult
        end
    end)

    return true
end

-- - - - - - - - - - - - - - - - - - - 
-- [13] INIT & PONTE DO MOTOR
-- - - - - - - - - - - - - - - - - - - 
Env.AstraEngine   = Env.AstraEngine or {}
local AstraEngine = Env.AstraEngine

Env.AstraUiSeq = (Env.AstraUiSeq or 0) + 1
local meuSeq   = Env.AstraUiSeq

if type_(Env.AstraUiFlushSave) == "function" then
    pcall_(Env.AstraUiFlushSave)
end

local hub = AstraHub.new("OMNI X")
hub._Seq = meuSeq
hub:CarregarConfig()

local function SincronizarSaveComMotor()
    local eng = Env.AstraEngine
    if type_(eng) ~= "table" then
        return
    end
    local usarLive = (not hub._ConfigCarregado) or (Env.AstraConfigSuja == true)
    if usarLive then
        if type_(Env.AstraCensorName) == "boolean" then
            hub.SaveData.censorName = Env.AstraCensorName
        end
        if type_(eng._AlienRaidPendente) == "string" and ALIENS_RAID_VALIDOS[eng._AlienRaidPendente] then
            hub.SaveData.raidAlien = eng._AlienRaidPendente
        end
        if type_(eng._AlienBossPendente) == "string" and ALIENS_RAID_VALIDOS[eng._AlienBossPendente] then
            hub.SaveData.bossAlien = eng._AlienBossPendente
        end
        if type_(eng._BossPendente) == "table" then
            hub.SaveData.toggles["Boss"]              = hub.SaveData.toggles["Boss"] or {}
            hub.SaveData.toggles["Boss"]["Auto Boss"] = (eng._BossPendente.ativo == true)
            if type_(eng._BossPendente.selecionados) == "table" then
                for k, v in pairs_(eng._BossPendente.selecionados) do
                    if type_(k) == "string" and BOSSES_D23_VALIDOS[k] and type_(v) == "boolean" then
                        hub.SaveData.bossSelecionados[k] = v
                    end
                end
            end
            if type_(eng._BossPendente.alien) == "string" and ALIENS_RAID_VALIDOS[eng._BossPendente.alien] then
                hub.SaveData.bossAlien = eng._BossPendente.alien
            end
        end
        if type_(eng._Pendente) == "table" then
            hub.SaveData.toggles["Farm"]              = hub.SaveData.toggles["Farm"] or {}
            hub.SaveData.toggles["Farm"]["Auto Raid"] = (eng._Pendente.ativo == true)
            if type_(eng._Pendente.teclas) == "table" then
                for _, k in ipairs_(ORDEM_TECLAS) do
                    if type_(eng._Pendente.teclas[k]) == "boolean" then
                        hub.SaveData.keys[k] = eng._Pendente.teclas[k]
                    end
                end
            end
            if type_(eng._Pendente.orbita) == "table" then
                hub.SaveData.sliders["Farm"] = hub.SaveData.sliders["Farm"] or {}
                if EhNumeroValido(eng._Pendente.orbita.raio) then
                    hub.SaveData.sliders["Farm"]["Distância"] = clamp(floor(eng._Pendente.orbita.raio + 0.5), 5, 28)
                end
                if EhNumeroValido(eng._Pendente.orbita.altura) then
                    hub.SaveData.sliders["Farm"]["Altura"] = clamp(floor(eng._Pendente.orbita.altura + 0.5), 0, 15)
                end
                if EhNumeroValido(eng._Pendente.orbita.velocidade) then
                    hub.SaveData.sliders["Farm"]["Velocidade"] = clamp(floor(eng._Pendente.orbita.velocidade * 10 + 0.5) / 10, 0, 10)
                end
            end
        end
        if type_(eng._CuraPendente) == "table" then
            hub.SaveData.toggles["Farm"]              = hub.SaveData.toggles["Farm"] or {}
            hub.SaveData.toggles["Farm"]["Auto Cura"] = (eng._CuraPendente.ativo == true)
            if type_(eng._CuraPendente.cfg) == "table" then
                local c = eng._CuraPendente.cfg
                if type_(c.alien) == "string" and ALIENS_CURA_VALIDOS[c.alien] then
                    hub.SaveData.curaAlien = c.alien
                end
                hub.SaveData.sliders["Farm"] = hub.SaveData.sliders["Farm"] or {}
                if EhNumeroValido(c.iniciarPct) then
                    hub.SaveData.sliders["Farm"]["Cura Iniciar"] = clamp(floor(c.iniciarPct + 0.5), 5, 95)
                end
                if EhNumeroValido(c.retomarPct) then
                    hub.SaveData.sliders["Farm"]["Cura Voltar"] = clamp(floor(c.retomarPct + 0.5), 5, 100)
                end
                if EhNumeroValido(c.altura) then
                    hub.SaveData.sliders["Farm"]["Cura Altura"] = clamp(floor(c.altura + 0.5), 10, 200)
                end
            end
        end
        if type_(eng._VfxPendente) == "boolean" then
            hub.SaveData.toggles["Configs"]        = hub.SaveData.toggles["Configs"] or {}
            hub.SaveData.toggles["Configs"]["VFX"] = eng._VfxPendente
        elseif Env.AstraVfxAtivo == true then
            hub.SaveData.toggles["Configs"]        = hub.SaveData.toggles["Configs"] or {}
            hub.SaveData.toggles["Configs"]["VFX"] = true
        end
    elseif eng._VfxPendente == nil and Env.AstraVfxAtivo == true then
        hub.SaveData.toggles["Configs"]        = hub.SaveData.toggles["Configs"] or {}
        hub.SaveData.toggles["Configs"]["VFX"] = true
    end
end

SincronizarSaveComMotor()
if type_(Env.AstraCensorName) ~= "boolean" then
    Env.AstraCensorName = (hub.SaveData.censorName == true)
end
hub:Build()

local function flushPendente()
    if hub._SavePendente then
        hub:SalvarConfig(true)
    end
end

if Env.AstraUiSeq == meuSeq then
    Env.AstraUiFlushSave = flushPendente
end

if hub.GuiElements.ScreenGui then
    hub.GuiElements.ScreenGui.Destroying:Connect(function()
        hub:CancelarInteracoesAtivas()
        hub.Vivo = false
        hub:LimparConexoes()
        hub._FecharInputs     = {}
        hub._CancelarArrastos = {}
        flushPendente()
        if Env.AstraUiFlushSave == flushPendente then
            Env.AstraUiFlushSave = nil
        end
        if Env.AstraUiAtiva == hub then
            Env.AstraUiAtiva = nil
            local eng = Env.AstraEngine
            if type_(eng) == "table" then
                if eng.AutoRaid then
                    pcall_(eng.AutoRaid, false)
                end
                if eng.AutoCura then
                    pcall_(eng.AutoCura, false)
                end
                if eng.AutoBoss then
                    pcall_(eng.AutoBoss, false)
                end
                if eng.VFX then
                    pcall_(eng.VFX, false)
                end
                eng._Pendente          = nil
                eng._CuraPendente      = nil
                eng._BossPendente      = nil
                eng._AlienBossPendente = nil
                eng._VfxPendente       = nil
            end
        end
    end)
end

-- - - - - - - - - - - - - - - - - - - 
-- [14] ABAS
-- - - - - - - - - - - - - - - - - - - 
hub:CreateTab("Farm",    "rbxassetid://10723407389",     1)
hub:CreateTab("Boss",    "rbxassetid://10734975486",     2)
hub:CreateTab("Quest",   "rbxassetid://120340512783205", 3)
hub:CreateTab("Configs", "rbxassetid://10734950309",     4)

-- - - - - - - - - - - - - - - - - - - 
-- [15] BOTÕES & SLIDERS
-- - - - - - - - - - - - - - - - - - - 
hub:CreateAutoRaidPanel("Farm", function(estado, teclas, orbita)
    local eng = Env.AstraEngine
    if type_(eng) ~= "table" then
        return
    end
    local raio          = type_(orbita) == "table" and orbita.raio       or nil
    local altura        = type_(orbita) == "table" and orbita.altura     or nil
    local velocidade    = type_(orbita) == "table" and orbita.velocidade or nil
    eng._Pendente       = { ativo = estado, teclas = teclas, raio = raio, altura = altura, velocidade = velocidade, orbita = orbita }
    eng._OrbitaPendente = { raio = raio, altura = altura, velocidade = velocidade }
    if eng.AutoRaid then
        eng.AutoRaid(estado, teclas, orbita)
    end
end, function(tecla, estado, teclas)
    local eng = Env.AstraEngine
    if type_(eng) ~= "table" then
        return
    end
    if eng._Pendente then
        eng._Pendente.teclas = teclas
    end
    if eng.AtualizarTecla then
        eng.AtualizarTecla(tecla, estado, teclas)
    end
end, function(orbita)
    local eng = Env.AstraEngine
    if type_(eng) ~= "table" then
        return
    end
    local raio          = type_(orbita) == "table" and orbita.raio       or nil
    local altura        = type_(orbita) == "table" and orbita.altura     or nil
    local velocidade    = type_(orbita) == "table" and orbita.velocidade or nil
    eng._OrbitaPendente = { raio = raio, altura = altura, velocidade = velocidade }
    if eng._Pendente then
        eng._Pendente.raio       = raio
        eng._Pendente.altura     = altura
        eng._Pendente.velocidade = velocidade
        eng._Pendente.orbita     = orbita
    end
    if eng.AtualizarOrbita then
        eng.AtualizarOrbita(orbita)
    elseif eng.ConfigurarOrbita then
        eng.ConfigurarOrbita(raio, altura, velocidade)
    end
end, function(nomeAlien)
    local eng = Env.AstraEngine
    if type_(eng) ~= "table" then
        return
    end
    eng._AlienRaidPendente = nomeAlien
    if eng.DefinirAlienRaid then
        eng.DefinirAlienRaid(nomeAlien)
    end
end)

hub:CreateAutoCuraPanel("Farm", function(estado, curaCfg)
    local eng = Env.AstraEngine
    if type_(eng) ~= "table" then
        return
    end
    eng._CuraPendente = { ativo = estado, cfg = curaCfg }
    if eng.AutoCura then
        eng.AutoCura(estado, curaCfg)
    end
end, function(curaCfg)
    local eng = Env.AstraEngine
    if type_(eng) ~= "table" then
        return
    end
    if eng._CuraPendente then
        eng._CuraPendente.cfg = curaCfg
    else
        eng._CuraPendente = { ativo = false, cfg = curaCfg }
    end
    if eng.AtualizarCura then
        eng.AtualizarCura(curaCfg)
    end
end)

hub:CreateAutoBossPanel("Boss", function(estado, selecionados, alien)
    local eng = Env.AstraEngine
    if type_(eng) ~= "table" then
        return
    end
    eng._BossPendente = { ativo = estado, selecionados = selecionados, alien = alien }
    if eng.AutoBoss then
        eng.AutoBoss(estado, selecionados, alien)
    end
end, function(selecionados, nomeModificado)
    local eng = Env.AstraEngine
    if type_(eng) ~= "table" then
        return
    end
    if eng._BossPendente then
        eng._BossPendente.selecionados = selecionados
    end
    if nomeModificado and eng.DefinirBossSelecionado then
        eng.DefinirBossSelecionado(nomeModificado, selecionados[nomeModificado])
    elseif eng.AtualizarBosses then
        eng.AtualizarBosses(selecionados)
    end
end, function(nomeAlien)
    local eng = Env.AstraEngine
    if type_(eng) ~= "table" then
        return
    end
    eng._AlienBossPendente = nomeAlien
    if eng._BossPendente then
        eng._BossPendente.alien = nomeAlien
    end
    if eng.DefinirAlienBoss then
        eng.DefinirAlienBoss(nomeAlien)
    end
end)

hub:CreateThemeSelector("Configs")

hub:CreateToggle("Configs", "VFX", "Remove efeitos e sombras.", function(estado)
    local eng = Env.AstraEngine
    if type_(eng) ~= "table" then
        return
    end
    eng._VfxPendente = estado
    if eng.VFX then
        eng.VFX(estado)
    end
end)

if Env.AstraUiSeq == meuSeq then
    local teclasIniciais = {}
    for _, k in ipairs_(ORDEM_TECLAS) do
        if type_(hub.SaveData.keys[k]) == "boolean" then
            teclasIniciais[k] = hub.SaveData.keys[k]
        else
            teclasIniciais[k] = true
        end
    end
    local cfgFarm    = hub.SaveData.toggles["Farm"]
    local cfgBoss    = hub.SaveData.toggles["Boss"]
    local cfgConfigs = hub.SaveData.toggles["Configs"]
    local slFarm     = hub.SaveData.sliders["Farm"]

    local raioInit       = (type_(slFarm) == "table" and EhNumeroValido(slFarm["Distância"]))  and clamp(floor(slFarm["Distância"] + 0.5), 5, 28)              or 14
    local alturaInit     = (type_(slFarm) == "table" and EhNumeroValido(slFarm["Altura"]))     and clamp(floor(slFarm["Altura"] + 0.5), 0, 15)                 or 6
    local velocidadeInit = (type_(slFarm) == "table" and EhNumeroValido(slFarm["Velocidade"])) and clamp(floor(slFarm["Velocidade"] * 10 + 0.5) / 10, 0, 10) or 3.2

    local curaAlienInit   = (type_(hub.SaveData.curaAlien) == "string" and ALIENS_CURA_VALIDOS[hub.SaveData.curaAlien]) and hub.SaveData.curaAlien or "aggregor"
    local curaIniciarInit = (type_(slFarm) == "table" and EhNumeroValido(slFarm["Cura Iniciar"])) and clamp(floor(slFarm["Cura Iniciar"] + 0.5), 5, 95) or 40
    local curaVoltarInit  = (type_(slFarm) == "table" and EhNumeroValido(slFarm["Cura Voltar"]))  and clamp(floor(slFarm["Cura Voltar"] + 0.5), 5, 100) or 95
    local curaAlturaInit  = (type_(slFarm) == "table" and EhNumeroValido(slFarm["Cura Altura"]))  and clamp(floor(slFarm["Cura Altura"] + 0.5), 10, 200) or 80

    local bossSelInit = {}
    for _, bNome in ipairs_(BOSSES_D23) do
        if type_(hub.SaveData.bossSelecionados[bNome]) == "boolean" then
            bossSelInit[bNome] = hub.SaveData.bossSelecionados[bNome]
        else
            bossSelInit[bNome] = true
        end
    end
    local bossAlienInit = (type_(hub.SaveData.bossAlien) == "string" and ALIENS_RAID_VALIDOS[hub.SaveData.bossAlien])
        and hub.SaveData.bossAlien
        or ""

    AstraEngine._AlienRaidPendente = (type_(hub.SaveData.raidAlien) == "string" and ALIENS_RAID_VALIDOS[hub.SaveData.raidAlien])
        and hub.SaveData.raidAlien
        or ""

    AstraEngine._AlienBossPendente = bossAlienInit
    AstraEngine._BossPendente = {
        ativo        = (type_(cfgBoss) == "table" and cfgBoss["Auto Boss"] == true),
        selecionados = bossSelInit,
        alien        = bossAlienInit
    }

    AstraEngine._OrbitaPendente = {
        raio       = raioInit,
        altura     = alturaInit,
        velocidade = velocidadeInit
    }
    AstraEngine._Pendente = {
        ativo      = (type_(cfgFarm) == "table" and cfgFarm["Auto Raid"] == true),
        teclas     = teclasIniciais,
        raio       = raioInit,
        altura     = alturaInit,
        velocidade = velocidadeInit,
        orbita     = { raio = raioInit, altura = alturaInit, velocidade = velocidadeInit }
    }
    AstraEngine._CuraPendente = {
        ativo = (type_(cfgFarm) == "table" and cfgFarm["Auto Cura"] == true),
        cfg   = {
            alien      = curaAlienInit,
            iniciarPct = curaIniciarInit,
            retomarPct = max(curaVoltarInit, curaIniciarInit),
            altura     = curaAlturaInit
        }
    }
    AstraEngine._VfxPendente = (type_(cfgConfigs) == "table" and cfgConfigs["VFX"] == true)
end

if not hub:Mount() then
    hub:CancelarInteracoesAtivas()
    hub.Vivo = false
    hub:LimparConexoes()
    hub._FecharInputs     = {}
    hub._CancelarArrastos = {}
    flushPendente()
    if Env.AstraUiFlushSave == flushPendente then
        Env.AstraUiFlushSave = nil
    end
    if Env.AstraUiAtiva == hub then
        Env.AstraUiAtiva = nil
    end
    if hub.GuiElements.ScreenGui then
        pcall_(function()
            hub.GuiElements.ScreenGui:Destroy()
        end)
    end
end

return Env.AstraEngine
