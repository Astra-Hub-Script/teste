-- - - - - - - - - - - - - - - - - - - - - - - - - - -
-- ✦ ASTRA ENGINE ✦ | OMNI X | v0.2
-- - - - - - - - - - - - - - - - - - - - - - - - - - -

-- - - - - - - - - - - - - - - - - - - - - - - - - - -
-- [00] VERIFICACAO DE JOGO (OMNI X)
-- - - - - - - - - - - - - - - - - - - - - - - - - - -
if game.PlaceId == 0 and not game:IsLoaded() then
    game.Loaded:Wait()
end

local ReplicatedStorage = game:GetService("ReplicatedStorage")
if game.PlaceId ~= 131073412590872
    and not ReplicatedStorage:FindFirstChild("AliensPowerRemotes")
    and not ReplicatedStorage:WaitForChild("AliensPowerRemotes", 3) then
    warn("[ASTRA ENGINE] Jogo não suportado. Motor exclusivo para Omni X.")
    return
end

-- - - - - - - - - - - - - - - - - - - - - - - - - - -
-- [01] CONEXAO COM A UI & SERVICOS
-- - - - - - - - - - - - - - - - - - - - - - - - - - -
local pcall_         = pcall
local type_          = type
local typeof_        = typeof
local pairs_         = pairs
local next_          = next
local checkcaller_   = checkcaller
local clock          = os.clock
local isDescendantOf = game.IsDescendantOf

local gsub           = string.gsub
local find           = string.find
local lower          = string.lower

local insert         = table.insert
local remove         = table.remove
local sort           = table.sort
local clear          = table.clear
local isfrozen_      = (type_(table.isfrozen) == "function") and table.isfrozen or nil

local sqrt           = math.sqrt
local cos            = math.cos
local sin            = math.sin
local atan2          = math.atan2
local clamp          = math.clamp
local TAU            = math.pi * 2

local spawn          = task.spawn
local wait_          = task.wait
local delay          = task.delay
local defer          = task.defer

local getHidden      = (type_(gethiddenproperty) == "function") and gethiddenproperty or nil
local setHidden      = (type_(sethiddenproperty) == "function") and sethiddenproperty or nil

local Env            = (type_(getgenv) == "function" and getgenv()) or _G
local AstraEngine    = Env.AstraEngine or Env._ret or _G._ret or {}
Env.AstraEngine      = AstraEngine

if type_(Env.AstraMotorStop) == "function" then
    pcall_(Env.AstraMotorStop)
end

local Players        = game:GetService("Players")
local Workspace      = game:GetService("Workspace")
local Lighting       = game:GetService("Lighting")
local RunService     = game:GetService("RunService")

local LP = Players.LocalPlayer
if not LP then
    Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
    LP = Players.LocalPlayer
end

-- - - - - - - - - - - - - - - - - - - - - - - - - - -
-- [02] AMBIENTE DO EXECUTOR & ANTI-AFK
-- - - - - - - - - - - - - - - - - - - - - - - - - - -
local weakMeta = { __mode = "k" }

Env.AstraOriginals = Env.AstraOriginals or {
    FlyMods = {}
}

Env.AstraRestauracao = Env.AstraRestauracao or {
    BotaoActiveSalvo = setmetatable({}, weakMeta)
}

Env.AstraVfxOriginais = Env.AstraVfxOriginais or {
    Lighting        = nil,
    Terrain         = nil,
    LightingEnabled = setmetatable({}, weakMeta),
    Atmosfera       = setmetatable({}, weakMeta),
    Particulas      = setmetatable({}, weakMeta),
    Enabled         = setmetatable({}, weakMeta),
    CastShadow      = setmetatable({}, weakMeta),
    Material        = setmetatable({}, weakMeta),
    Reflectance     = setmetatable({}, weakMeta),
    LocalTransp     = setmetatable({}, weakMeta),
    Transp          = setmetatable({}, weakMeta)
}

if not Env.AstraAntiAfkAtivo then
    Env.AstraAntiAfkAtivo = true
    local VirtualUser = game:GetService("VirtualUser")
    Env.AstraAntiAfkConn = LP.Idled:Connect(function()
        pcall_(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new(0, 0))
        end)
    end)
end

-- - - - - - - - - - - - - - - - - - - - - - - - - - -
-- [03] CONFIGURACAO, CACHE, ESTADO & UTILITARIOS
-- - - - - - - - - - - - - - - - - - - - - - - - - - -
local OrdemTeclas = { "Z", "X", "C", "V", "F" }

local Config = {
    AlcanceM1           = 35,
    AlcanceSkill        = 90,
    DuploDisparo        = true,
    AtrasoRajada        = 0.02,
    LimiteSocos         = 35,
    IntervaloLoop       = 0.14,
    AtrasoTecla         = 0.035,
    AtrasoJuryrigg      = 0.65,
    IntervaloScanUi     = 2.00,
    IntervaloFallbackWs = 1.50,
    JanelaBloqueioAuto  = 0.12,
    CooldownExcecao     = 0.60,
    AlienRaid           = "",
    AtrasoMorphRaid     = 0.80,
    BackoffMorphRaid    = 3.00
}

local OrbitaConfig = {
    Raio          = 14,
    RaioMin       = 5,
    RaioMax       = 28,
    Altura        = 6,
    AlturaMin     = 0,
    AlturaMax     = 15,
    Velocidade    = 3.2,
    VelocidadeMin = 0,
    VelocidadeMax = 10,
    Alcance       = math.huge,
    OlharAlvo     = true,
    FocarCamera   = true
}

local CuraAliens = {
    ["aggregor"]    = { Skill = "atmosphericabsorption" },
    ["waterhazard"] = { Skill = "atmosphericabsorption" },
    ["vilgax"]      = { Skill = "primordiallight" }
}

local CuraConfig = {
    Ativo             = false,
    Alien             = "aggregor",
    IniciarPct        = 40,
    RetomarPct        = 95,
    AlturaSegura      = 80,
    AtrasoMorph       = 0.65,
    AtrasoPosMorph    = 0.70,
    AtrasoRetry       = 0.50,
    AtrasoShift       = 0.65,
    TimeoutSkill      = 10.0,
    TimeoutVolta      = 10.0,
    DebounceMaxHealth = 0.15,
    JanelaTrocaDireta = 0.08
}

local CuraEstado = {
    EmCura            = false,
    Finalizando       = false,
    CuraTransformou   = false,
    MorphEmAndamento  = false,
    Morto             = false,
    CicloId           = 0,
    AlienAtual        = nil,
    AlienAnterior     = nil,
    PosSegura         = nil,
    UltimoMorphTick   = -999,
    UltimoMorphedTick = -999,
    UltimoUsoTick     = -999,
    UltimoShiftTick   = -999,
    UltimoMaxHpTick   = -999,
    UnMorphSeq        = 0,
    MorphSeq          = 0,
    ConnMorphed       = nil,
    ConnUnMorphed     = nil,
    ConnCharAdd       = nil,
    ConnCharRem       = nil,
    ConnDied          = nil,
    ConnHealth        = nil,
    ConnMaxHealth     = nil,
    ConnHold          = nil,
    LoopSession       = 0
}

local Cache = {
    AprFolder        = ReplicatedStorage:FindFirstChild("AliensPowerRemotes"),
    RemotesFolder    = ReplicatedStorage:FindFirstChild("Remotes"),
    PunchRemote      = nil,
    PunchIsFunc      = false,
    EnemysFolder     = nil,
    JuryriggModal    = nil,
    PlayerGui        = nil,
    Hud              = nil,
    Attacks          = nil,
    FlyTable         = nil,
    SlotsObservados  = setmetatable({}, weakMeta),
    BotaoActiveSalvo = Env.AstraRestauracao.BotaoActiveSalvo,
    BlurSalvos       = setmetatable({}, weakMeta),
    InimigosLista    = {},
    InimigosMapa     = {},
    ConnInimigoAdd   = nil,
    ConnInimigoRem   = nil,
    PoolAlvos        = {},
    AlvosVistos      = {}
}

local Estado = {
    Ativo                    = false,
    EmRespawn                = false,
    SessionId                = 0,
    Conexoes                 = {},
    ConexoesChar             = {},
    ConexoesHum              = {},
    ConexoesSlots            = {},
    ConexoesHud              = {},
    SocosAtivos              = 0,
    ComboAtual               = 1,
    FalhasMorphRaid          = 0,
    UltimoProjetoTick        = -999,
    UltimoScanUiTick         = -999,
    UltimoFallbackTick       = -999,
    UltimoFallbackOrbitaTick = -999,
    UltimoCliqueAutoTick     = -999,
    UltimoMorphRaidTick      = -999,
    UltimoCliqueExcecao      = {},
    Teclas                   = {
        M1 = true,
        Z  = true,
        X  = true,
        C  = true,
        V  = true,
        F  = true
    }
}

local OrbitaEstado = {
    Conn           = nil,
    CameraBindNome = "AstraOrbitCameraLock",
    Angulo         = 0,
    AlvoRoot       = nil,
    AlvoHum        = nil
}

local MapaAcentos = {
    ["á"] = "a", ["à"] = "a", ["â"] = "a", ["ã"] = "a",
    ["Á"] = "a", ["À"] = "a", ["Â"] = "a", ["Ã"] = "a",
    ["é"] = "e", ["ê"] = "e", ["É"] = "e", ["Ê"] = "e",
    ["í"] = "i", ["Í"] = "i",
    ["ó"] = "o", ["ô"] = "o", ["õ"] = "o",
    ["Ó"] = "o", ["Ô"] = "o", ["Õ"] = "o",
    ["ú"] = "u", ["Ú"] = "u",
    ["ç"] = "c", ["Ç"] = "c"
}

-- Utilitarios gerais
local function NormalizarTexto(txt)
    if type_(txt) ~= "string" or txt == "" then
        return ""
    end
    local s = gsub(txt, "<[^>]+>", "")
    for ac, sem in pairs_(MapaAcentos) do
        s = gsub(s, ac, sem)
    end
    s = lower(s)
    return gsub(s, "[%s_%-%c]+", "")
end

local function DesconectarLista(lista)
    for i = #lista, 1, -1 do
        pcall_(function() lista[i]:Disconnect() end)
        lista[i] = nil
    end
end

local function AplicarTabelaTeclas(teclas)
    if type_(teclas) ~= "table" then
        return
    end
    for k, v in pairs_(teclas) do
        if Estado.Teclas[k] ~= nil then
            Estado.Teclas[k] = (v == true)
        end
    end
end

local function AplicarParametrosOrbita(raio, altura, velocidade)
    if type_(raio) == "table" then
        velocidade = raio.velocidade
        altura     = raio.altura
        raio       = raio.raio
    end
    if type_(raio) == "number" then
        OrbitaConfig.Raio = clamp(raio, OrbitaConfig.RaioMin, OrbitaConfig.RaioMax)
    end
    if type_(altura) == "number" then
        OrbitaConfig.Altura = clamp(altura, OrbitaConfig.AlturaMin, OrbitaConfig.AlturaMax)
    end
    if type_(velocidade) == "number" then
        OrbitaConfig.Velocidade = clamp(velocidade, OrbitaConfig.VelocidadeMin, OrbitaConfig.VelocidadeMax)
    end
end

local function AplicarParametrosCura(cfg)
    if type_(cfg) ~= "table" then
        return
    end
    if type_(cfg.alien) == "string" then
        local alienNorm = NormalizarTexto(cfg.alien)
        if CuraAliens[alienNorm] then
            CuraConfig.Alien = alienNorm
        end
    end
    if type_(cfg.iniciarPct) == "number" then
        CuraConfig.IniciarPct = clamp(cfg.iniciarPct, 5, 95)
    end
    if type_(cfg.retomarPct) == "number" then
        CuraConfig.RetomarPct = clamp(cfg.retomarPct, 5, 100)
    end
    if CuraConfig.RetomarPct < CuraConfig.IniciarPct then
        CuraConfig.RetomarPct = CuraConfig.IniciarPct
    end
    if type_(cfg.altura) == "number" then
        CuraConfig.AlturaSegura = clamp(cfg.altura, 10, 200)
    end
end

local function OrdenarPoolPorDistancia(a, b)
    return a.Distance < b.Distance
end

local function ObterGuiEHud()
    if not Cache.PlayerGui or not Cache.PlayerGui.Parent then
        Cache.PlayerGui = LP:FindFirstChild("PlayerGui")
        Cache.Hud       = nil
        Cache.Attacks   = nil
    end
    if Cache.PlayerGui and (not Cache.Hud or not Cache.Hud.Parent) then
        Cache.Hud     = Cache.PlayerGui:FindFirstChild("HUD")
        Cache.Attacks = nil
    end
    if Cache.Hud and (not Cache.Attacks or not Cache.Attacks.Parent) then
        Cache.Attacks = Cache.Hud:FindFirstChild("Attacks")
    end
    return Cache.PlayerGui, Cache.Hud, Cache.Attacks
end

local function FocarCameraNoAlvo()
    if not OrbitaConfig.FocarCamera then
        return
    end
    local cam      = Workspace.CurrentCamera
    local alvoRoot = OrbitaEstado.AlvoRoot
    local alvoHum  = OrbitaEstado.AlvoHum
    if not cam or not alvoRoot or not alvoRoot.Parent or not alvoHum or not alvoHum.Parent or alvoHum.Health <= 0 then
        return
    end
    local camPos = cam.CFrame.Position
    local tPos   = alvoRoot.Position
    if (tPos - camPos).Magnitude > 0.05 then
        cam.CFrame = CFrame.lookAt(camPos, tPos)
    end
end

local function EstaNaRaid()
    return Workspace:GetAttribute("Raid_Place") == true
end

-- - - - - - - - - - - - - - - - - - - - - - - - - - -
-- [04] CENTRAL DE REGRAS, BLOQUEIOS & EXCECOES
-- - - - - - - - - - - - - - - - - - - - - - - - - - -

-- Bloqueio geral (remotes + botao da HUD)
local PalavrasChaveBloqueadas = {
    "flight",
    "fly",
    "voar",
    "voo",
    "glide",
    "hover",
    "teleport",
    "dash",
    "selfdestruct",
    "autodestruicao"
}

local FalsosPositivosBloqueio = {
    "stinkfly",
    "voodoo"
}

local SkillsBloqueadas = {
    -- Voo / Velocidade
    ["wings"]           = true,
    ["unboundspeed"]    = true,
    ["maximumvelocity"] = true,
    ["cosmicrun"]       = true,
    ["sonicboost"]      = true,
    ["speedon"]         = true,

    -- Veiculos / Montarias
    ["truckmode"]       = true,
    ["ride"]            = true,
    ["skateboard"]      = true,
    ["motorcycle"]      = true,
    ["bike"]            = true,
    ["car"]             = true,
    ["moto"]            = true,
    ["carro"]           = true,
    ["prancha"]         = true,

    -- Teleporte / Troca
    ["warpdive"]        = true,
    ["electrictp"]      = true,
    ["energyformtp"]    = true,
    ["refractionstep"]  = true,
    ["paradoxswap"]     = true,
    ["temporalswap"]    = true,
    ["swap"]            = true,

    -- Outros
    ["webswing"]        = true,
    ["instantgrowth"]   = true
}

-- Montarias & veiculos
local MontariasPalavras = {
    "mount",
    "montaria",
    "hoverboard",
    "rustbucket",
    "vehicle",
    "veiculo"
}

local MontariasExcecoes = {
    "dismount",
    "unmount"
}

local MontariasFalsosPositivos = {
    "paramount",
    "mountain"
}

-- Ignoradas apenas no Auto Raid (nao bloqueia uso manual)
local SkillsIgnoradasAutoRaid = {
    ["transform"]            = true,
    ["armature"]             = true,
    ["smartarmature"]        = true,
    ["armormode"]            = true,
    ["mododearmadura"]       = true,
    ["overdrivemode"]        = true,
    ["malwareoverdrivemode"] = true,
    ["cannonbarrage"]        = true,
    ["malwarecannonbarrage"] = true
}

local PadroesIgnoradosAutoRaid = {
    "atmosphericabsorption",
    "intrusiveentry",
    "moledrive",
    "speedshift",
    "quicktransform",
    "transformation",
    "primordiallight",
    "mastercontrol",
    "omnitrix",
    "untransform",
    "destransformar"
}

-- Janela de seguranca, modos internos & excecoes
local RemotesJanelaAuto = {
    "atmosphericabsorption"
}

local ModosInternosAlien = {
    "powershift",
    "osmosianswitchmode",
    "changeselection"
}

local ExcecoesTransformacaoAuto = {
    ["sphericaltransformation"] = { ValueName = "CannonboltValue", Cooldown = 0.60 },
    ["spiketransformation"]     = { ValueName = "CannonboltValue", Cooldown = 0.60 }
}

-- Validadores de bloqueio
local function EhSkillIgnoradaAutoRaid(rawName)
    local norm = NormalizarTexto(rawName)
    if norm == "" then
        return false
    end
    if SkillsIgnoradasAutoRaid[norm] == true then
        return true
    end
    for i = 1, #PadroesIgnoradosAutoRaid do
        if find(norm, PadroesIgnoradosAutoRaid[i], 1, true) ~= nil then
            return true
        end
    end
    return false
end

local function EhRemoteJanelaAuto(norm)
    for i = 1, #RemotesJanelaAuto do
        if find(norm, RemotesJanelaAuto[i], 1, true) ~= nil then
            return true
        end
    end
    return false
end

local function EhModoInternoAlien(norm)
    for i = 1, #ModosInternosAlien do
        if find(norm, ModosInternosAlien[i], 1, true) ~= nil then
            return true
        end
    end
    return false
end

local function EhMontariaOuVeiculo(norm)
    if norm == "" then
        return false
    end
    for i = 1, #MontariasExcecoes do
        if find(norm, MontariasExcecoes[i], 1, true) ~= nil then
            return false
        end
    end
    local alvo = norm
    for i = 1, #MontariasFalsosPositivos do
        if find(alvo, MontariasFalsosPositivos[i], 1, true) ~= nil then
            alvo = gsub(alvo, MontariasFalsosPositivos[i], "")
        end
    end
    for i = 1, #MontariasPalavras do
        if find(alvo, MontariasPalavras[i], 1, true) ~= nil then
            return true
        end
    end
    return false
end

local function ContemPalavraBloqueada(norm)
    local alvo = norm
    for i = 1, #FalsosPositivosBloqueio do
        if find(alvo, FalsosPositivosBloqueio[i], 1, true) ~= nil then
            alvo = gsub(alvo, FalsosPositivosBloqueio[i], "")
        end
    end
    if alvo == "" then
        return false
    end
    for i = 1, #PalavrasChaveBloqueadas do
        if find(alvo, PalavrasChaveBloqueadas[i], 1, true) ~= nil then
            return true
        end
    end
    return false
end

local function NomeExatoEhBloqueado(rawName)
    if not Estado.Ativo then
        return false
    end
    local norm = NormalizarTexto(rawName)
    if norm == "" or EhModoInternoAlien(norm) then
        return false
    end
    return SkillsBloqueadas[norm] == true
        or EhMontariaOuVeiculo(norm)
        or ContemPalavraBloqueada(norm)
end

local function PertenceAPasta(inst, pasta)
    if not inst or not pasta then
        return false
    end
    return inst.Parent == pasta or isDescendantOf(inst, pasta)
end

-- Hook de remotes (__namecall)
local function DeveBloquearRemoteSeguro(self, arg1)
    if not Estado.Ativo or Estado.EmRespawn or CuraEstado.EmCura or typeof_(self) ~= "Instance" then
        return false
    end

    local apr = Cache.AprFolder
    if apr and apr.Parent and PertenceAPasta(self, apr) then
        local nome   = self.Name
        local norm   = NormalizarTexto(nome)
        local ehMont = EhMontariaOuVeiculo(norm)
        if ehMont and arg1 == false then
            return false
        end
        if EhRemoteJanelaAuto(norm) then
            return (clock() - Estado.UltimoCliqueAutoTick) < Config.JanelaBloqueioAuto
        end
        return NomeExatoEhBloqueado(nome)
    end

    local rem = Cache.RemotesFolder
    if rem and rem.Parent and PertenceAPasta(self, rem) then
        local ehMont = EhMontariaOuVeiculo(NormalizarTexto(self.Name))
        if ehMont then
            return arg1 ~= false
        end
        return false
    end

    return false
end

local function ConfigurarHookRemotes()
    if not hookmetamethod or not newcclosure or not getnamecallmethod then
        return
    end

    Env.AstraRemoteHookCallback = nil
    if Env.AstraRemoteHookAtivo then
        return
    end

    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
        local method = getnamecallmethod()
        if (method == "FireServer" or method == "InvokeServer")
            and (not checkcaller_ or not checkcaller_()) then
            local cb = Env.AstraRemoteHookCallback
            if cb then
                local arg1 = ...
                local ok, blq = pcall_(cb, self, arg1)
                if ok and blq then
                    return nil
                end
                if setnamecallmethod then
                    setnamecallmethod(method)
                end
            end
        end
        return oldNamecall(self, ...)
    end))

    Env.AstraRemoteHookAtivo = true
end

-- - - - - - - - - - - - - - - - - - - - - - - - - - -
-- [05] PROTECOES & RESTAURACAO
-- - - - - - - - - - - - - - - - - - - - - - - - - - -
local FuncoesVidaExatas = {
    ["off"]       = true,
    ["end"]       = true,
    ["ended"]     = true,
    ["onend"]     = true,
    ["endfly"]    = true,
    ["endmode"]   = true,
    ["new"]       = true,
    ["isenabled"] = true
}

local function EhFuncaoCicloDeVida(nome)
    if type_(nome) ~= "string" then
        return true
    end
    local low = lower(nome)
    return FuncoesVidaExatas[low] == true
        or find(low, "stop",       1, true) ~= nil
        or find(low, "disable",    1, true) ~= nil
        or find(low, "init",       1, true) ~= nil
        or find(low, "setup",      1, true) ~= nil
        or find(low, "load",       1, true) ~= nil
        or find(low, "reset",      1, true) ~= nil
        or find(low, "clean",      1, true) ~= nil
        or find(low, "destroy",    1, true) ~= nil
        or find(low, "remove",     1, true) ~= nil
        or find(low, "clear",      1, true) ~= nil
        or find(low, "char",       1, true) ~= nil
        or find(low, "spawn",      1, true) ~= nil
        or find(low, "died",       1, true) ~= nil
        or find(low, "cancel",     1, true) ~= nil
        or find(low, "unbind",     1, true) ~= nil
        or find(low, "disconnect", 1, true) ~= nil
        or find(low, "turnoff",    1, true) ~= nil
end

local function PrepararCacheModulos()
    pcall_(function()
        local modules = ReplicatedStorage:FindFirstChild("Modules")
        if not modules then
            return
        end

        if not Cache.FlyTable then
            local flyMod = modules:FindFirstChild("FlyModule")
            if flyMod then
                local ok, tab = pcall_(require, flyMod)
                if ok and type_(tab) == "table" then
                    Cache.FlyTable = tab
                end
            end
        end
    end)
end

local function EnvolverModulo(modTable, origTable)
    if not modTable or (isfrozen_ and isfrozen_(modTable)) then
        return
    end
    for k, fn in pairs_(modTable) do
        if type_(fn) == "function" and not EhFuncaoCicloDeVida(k) then
            if not origTable[k] then
                origTable[k] = fn
            end
            local originalFn = origTable[k]
            modTable[k] = function(...)
                if Estado.Ativo and not Estado.EmRespawn then
                    return nil
                end
                return originalFn(...)
            end
        end
    end
end

local function ObterNomeSkillSlot(slot)
    local attackName = slot:FindFirstChild("AttackName")
    return (attackName and attackName:IsA("TextLabel")) and attackName.Text or ""
end

local function SlotEstaEmCooldown(slot)
    if not slot then
        return true
    end

    local tempo = slot:FindFirstChild("Tempo", true)
    if tempo and tempo:IsA("TextLabel") then
        if tempo.Visible then
            return true
        end
        local txtTempo = tempo.Text
        if txtTempo ~= "" and gsub(txtTempo, "%s+", "") ~= "" then
            return true
        end
    end

    local arco = slot:FindFirstChild("Arco", true)
    if arco and arco:IsA("GuiObject") and arco.Visible then
        return true
    end

    local useTexto = slot:FindFirstChild("UseTexto", true)
    if useTexto and useTexto:IsA("TextLabel") then
        local txt = gsub(lower(useTexto.Text), "%s+", "")
        if txt ~= "" and txt ~= "use" then
            return true
        end
    end

    return false
end

local function DefinirEstadoBotao(alvo, bloquear)
    if not alvo or not alvo:IsA("GuiButton") then
        return
    end

    if bloquear then
        if Cache.BotaoActiveSalvo[alvo] == nil then
            Cache.BotaoActiveSalvo[alvo] = alvo.Active
        end
        alvo.Active = false
    else
        local origActive = Cache.BotaoActiveSalvo[alvo]
        if origActive ~= nil then
            Cache.BotaoActiveSalvo[alvo] = nil
            alvo.Active = origActive
        end
    end
end

local function AtualizarTravaBotaoSlot(slot, forcarLiberar)
    local bloquear = (not forcarLiberar)
        and Estado.Ativo
        and (not Estado.EmRespawn)
        and NomeExatoEhBloqueado(ObterNomeSkillSlot(slot))
    DefinirEstadoBotao(slot:FindFirstChild("Use"), bloquear)
end

local function ObservarSlotIndividual(slot)
    if not slot then
        return
    end
    AtualizarTravaBotaoSlot(slot, false)

    local attackName = slot:FindFirstChild("AttackName")
    if attackName and attackName:IsA("TextLabel") and not Cache.SlotsObservados[attackName] then
        Cache.SlotsObservados[attackName] = true
        insert(Estado.ConexoesSlots, attackName:GetPropertyChangedSignal("Text"):Connect(function()
            AtualizarTravaBotaoSlot(slot, false)
        end))
    end

    if not attackName or not slot:FindFirstChild("Use") then
        insert(Estado.ConexoesSlots, slot.ChildAdded:Connect(function(child)
            if not Estado.Ativo then
                return
            end
            if child.Name == "AttackName" and child:IsA("TextLabel") and not Cache.SlotsObservados[child] then
                Cache.SlotsObservados[child] = true
                AtualizarTravaBotaoSlot(slot, false)
                insert(Estado.ConexoesSlots, child:GetPropertyChangedSignal("Text"):Connect(function()
                    AtualizarTravaBotaoSlot(slot, false)
                end))
            elseif child.Name == "Use" then
                AtualizarTravaBotaoSlot(slot, false)
            end
        end))
    end
end

local function VigiarSlotsAtaque()
    DesconectarLista(Estado.ConexoesSlots)
    clear(Cache.SlotsObservados)

    local _, _, attacks = ObterGuiEHud()
    if not attacks then
        return
    end

    for i = 1, #OrdemTeclas do
        local slot = attacks:FindFirstChild(OrdemTeclas[i])
        if slot then
            ObservarSlotIndividual(slot)
        end
    end

    insert(Estado.ConexoesSlots, attacks.ChildAdded:Connect(function(child)
        if not Estado.Ativo then
            return
        end
        for i = 1, #OrdemTeclas do
            if child.Name == OrdemTeclas[i] then
                ObservarSlotIndividual(child)
                break
            end
        end
    end))
end

local function RestaurarSlotsAtaque()
    local _, _, attacks = ObterGuiEHud()
    if attacks then
        for i = 1, #OrdemTeclas do
            local slot = attacks:FindFirstChild(OrdemTeclas[i])
            if slot then
                AtualizarTravaBotaoSlot(slot, true)
            end
        end
    end

    for alvo, origActive in pairs_(Cache.BotaoActiveSalvo) do
        Cache.BotaoActiveSalvo[alvo] = nil
        if alvo and alvo.Parent then
            pcall_(function() alvo.Active = origActive end)
        end
    end
end

local function AtivarProtecoes(mySession)
    PrepararCacheModulos()
    if not Estado.Ativo or Estado.SessionId ~= mySession or Estado.EmRespawn then
        return
    end

    pcall_(EnvolverModulo, Cache.FlyTable, Env.AstraOriginals.FlyMods)

    local char = LP.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum and hum.Sit then
            hum.Sit = false
        end
    end
end

local function RestaurarModulos()
    if next_(Env.AstraOriginals.FlyMods) == nil then
        return
    end

    pcall_(function()
        PrepararCacheModulos()
        if Cache.FlyTable and not (isfrozen_ and isfrozen_(Cache.FlyTable)) then
            for k, v in pairs_(Env.AstraOriginals.FlyMods) do
                Cache.FlyTable[k] = v
            end
        end
    end)

    clear(Env.AstraOriginals.FlyMods)
end

-- - - - - - - - - - - - - - - - - - - - - - - - - - -
-- [06] DIABRETE (JURYRIGG)
-- - - - - - - - - - - - - - - - - - - - - - - - - - -
local function EhSkillProjetoJuryrigg(raw)
    if type_(raw) ~= "string" or raw == "" then
        return false
    end
    local low = lower(raw)
    return find(low, "projeto", 1, true) ~= nil
        or find(low, "project", 1, true) ~= nil
end

local function TemSkillProjetoNosSlots(attacks)
    if not attacks then
        return false
    end
    for i = 1, #OrdemTeclas do
        local slot = attacks:FindFirstChild(OrdemTeclas[i])
        if slot and EhSkillProjetoJuryrigg(ObterNomeSkillSlot(slot)) then
            return true
        end
    end
    return false
end

local function ObterRemoteJuryrigg()
    if not Cache.AprFolder or not Cache.AprFolder.Parent then
        Cache.AprFolder = ReplicatedStorage:FindFirstChild("AliensPowerRemotes")
    end
    local jr = Cache.AprFolder and Cache.AprFolder:FindFirstChild("juryrigg")
    return jr and jr:FindFirstChild("Juryrigg_Projeto")
end

local function LimparBlurContainer(container)
    if not container then
        return
    end
    local filhos = container:GetChildren()
    for i = 1, #filhos do
        local obj = filhos[i]
        if obj:IsA("BlurEffect") then
            if not Cache.BlurSalvos[obj] and (obj.Enabled or obj.Size > 0) then
                Cache.BlurSalvos[obj] = {
                    Size    = obj.Size,
                    Enabled = obj.Enabled
                }
            end
            obj.Enabled = false
            obj.Size    = 0
        end
    end
end

local function LimparBlurJuryrigg()
    LimparBlurContainer(Lighting)
    LimparBlurContainer(Workspace.CurrentCamera)
end

local function RestaurarBlurJuryrigg()
    for obj, dados in pairs_(Cache.BlurSalvos) do
        Cache.BlurSalvos[obj] = nil
        if obj and obj.Parent then
            pcall_(function()
                obj.Size = dados.Size
                if Env.AstraVfxAtivo ~= true then
                    obj.Enabled = dados.Enabled
                end
            end)
        end
    end
end

local function DispararSinalFechar(btn)
    if not firesignal then
        return
    end
    if getconnections then
        local okC, cClick = pcall_(getconnections, btn.MouseButton1Click)
        if okC and type_(cClick) == "table" and #cClick > 0 then
            pcall_(firesignal, btn.MouseButton1Click)
            return
        end
        local okA, cAct = pcall_(getconnections, btn.Activated)
        if okA and type_(cAct) == "table" and #cAct > 0 then
            pcall_(firesignal, btn.Activated)
            return
        end
    end
    pcall_(firesignal, btn.MouseButton1Click)
end

local function AcionarFecharModal(modal)
    if not modal or not firesignal then
        return
    end
    local desc = modal:GetDescendants()
    for i = 1, #desc do
        local obj = desc[i]
        if obj:IsA("GuiButton") and obj.Visible then
            local n   = lower(obj.Name)
            local txt = obj:IsA("TextButton") and gsub(lower(obj.Text), "^%s*(.-)%s*$", "%1") or ""
            if find(n, "close",  1, true)
                or find(n, "cancel", 1, true)
                or find(n, "exit",   1, true)
                or n == "x"
                or txt == "x"
                or txt == "×" then
                DispararSinalFechar(obj)
                break
            end
        end
    end
end

local function FecharSeletorJuryrigg(pg, hud, forcarScan)
    local fechou   = false
    local attacks  = hud and hud:FindFirstChild("Attacks")
    local alienUi  = hud and hud:FindFirstChild("Alien_UI")
    local juryrigg = alienUi and alienUi:FindFirstChild("Juryrigg")

    if juryrigg and juryrigg:IsA("GuiObject") and juryrigg.Visible then
        AcionarFecharModal(juryrigg)
        juryrigg.Visible = false
        fechou = true
    end

    if Cache.JuryriggModal and Cache.JuryriggModal.Parent
        and Cache.JuryriggModal ~= hud
        and Cache.JuryriggModal ~= attacks
        and Cache.JuryriggModal ~= alienUi then
        if Cache.JuryriggModal:IsA("GuiObject") and Cache.JuryriggModal.Visible then
            AcionarFecharModal(Cache.JuryriggModal)
            Cache.JuryriggModal.Visible = false
            fechou = true
        end
    elseif pg
        and (forcarScan or TemSkillProjetoNosSlots(attacks))
        and (clock() - Estado.UltimoScanUiTick) >= Config.IntervaloScanUi then
        Estado.UltimoScanUiTick = clock()
        local telas = pg:GetChildren()
        local achou = false

        for t = 1, #telas do
            if achou then
                break
            end
            local tela = telas[t]
            if tela.Name ~= "AstraHubUI" then
                local desc = tela:GetDescendants()
                for i = 1, #desc do
                    local obj = desc[i]
                    if obj:IsA("TextLabel") and obj.Visible then
                        local norm = NormalizarTexto(obj.Text)
                        if norm == "selectaproject" or norm == "selecioneumprojeto" then
                            local cur = obj.Parent
                            while cur and cur ~= pg and cur ~= hud and cur ~= attacks and cur ~= alienUi do
                                local pai = cur.Parent
                                if cur:IsA("GuiObject") and pai and (
                                    pai == hud
                                    or pai == alienUi
                                    or pai:IsA("ScreenGui")
                                    or pai:IsA("Folder")
                                ) then
                                    Cache.JuryriggModal = cur
                                    AcionarFecharModal(cur)
                                    cur.Visible = false
                                    fechou = true
                                    break
                                end
                                cur = pai
                            end
                            achou = true
                            break
                        end
                    end
                end
            end
        end
    end

    if fechou then
        LimparBlurJuryrigg()
    end
    return fechou
end

local function InvocarMinigunJuryrigg(hud)
    local jrRemote = ObterRemoteJuryrigg()
    if not jrRemote then
        return false
    end

    local agora = clock()
    if (agora - Estado.UltimoProjetoTick) < Config.AtrasoJuryrigg then
        return true
    end
    Estado.UltimoProjetoTick = agora

    local pg = ObterGuiEHud()
    FecharSeletorJuryrigg(pg, hud, true)

    spawn(function()
        pcall_(function()
            if jrRemote.Parent then
                jrRemote:InvokeServer("Minigun")
            end
        end)
    end)
    return true
end

local function RestaurarJuryrigg()
    local pg, hud = ObterGuiEHud()
    FecharSeletorJuryrigg(pg, hud, false)
    Cache.JuryriggModal = nil
    RestaurarBlurJuryrigg()
end

-- - - - - - - - - - - - - - - - - - - - - - - - - - -
-- [07] CACHE DE INIMIGOS, ALVOS, SOCO M1 & SKILLS
-- - - - - - - - - - - - - - - - - - - - - - - - - - -

-- Forward declarations (funcoes de Auto Cura / Morph definidas em [09])
local EmTransicaoMorph
local MesmoAlien
local TransformarAlienCura
local HudTemSkillCura

local AlvosIgnorados = {
    ["statue"] = true,
    ["dummy"]  = true
}

local function EhAlvoIgnorado(inst)
    return inst ~= nil and AlvosIgnorados[lower(inst.Name)] == true
end

local function ObterRemoteSoco()
    if Cache.PunchRemote and Cache.PunchRemote.Parent then
        return Cache.PunchRemote, Cache.PunchIsFunc
    end
    if not Cache.RemotesFolder or not Cache.RemotesFolder.Parent then
        Cache.RemotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
    end
    local char  = Cache.RemotesFolder and Cache.RemotesFolder:FindFirstChild("Character")
    local pvp   = char and char:FindFirstChild("PVP")
    local punch = pvp and pvp:FindFirstChild("Punch")
    Cache.PunchRemote = punch
    Cache.PunchIsFunc = punch ~= nil and punch:IsA("RemoteFunction")
    return punch, Cache.PunchIsFunc
end

local function ResolverInstanciaInimigo(model, enemysFolder)
    if not enemysFolder then
        return model
    end
    local current = model
    while current and current.Parent do
        if current.Parent == enemysFolder then
            return current
        end
        current = current.Parent
    end
    return model
end

local function EncontrarRootModelo(model)
    return model:FindFirstChild("HumanoidRootPart")
        or model:FindFirstChild("Torso")
        or model:FindFirstChild("UpperTorso")
        or model:FindFirstChildWhichIsA("BasePart")
end

local function LimparCacheInimigos()
    if Cache.ConnInimigoAdd then
        pcall_(function() Cache.ConnInimigoAdd:Disconnect() end)
        Cache.ConnInimigoAdd = nil
    end
    if Cache.ConnInimigoRem then
        pcall_(function() Cache.ConnInimigoRem:Disconnect() end)
        Cache.ConnInimigoRem = nil
    end
    Cache.EnemysFolder = nil
    clear(Cache.InimigosLista)
    clear(Cache.InimigosMapa)
end

local function RegistrarHumanoidInimigo(hum)
    if not hum or not hum:IsA("Humanoid") or Cache.InimigosMapa[hum] then
        return
    end
    local model = hum.Parent
    if not model then
        return
    end

    local inst = ResolverInstanciaInimigo(model, Cache.EnemysFolder)
    if EhAlvoIgnorado(inst) then
        return
    end

    local entry = {
        Humanoid = hum,
        Model    = model,
        Instance = inst,
        Root     = EncontrarRootModelo(model)
    }

    Cache.InimigosMapa[hum] = entry
    Cache.InimigosLista[#Cache.InimigosLista + 1] = entry
end

local function RemoverHumanoidInimigo(desc)
    if not desc or not desc:IsA("Humanoid") then
        return
    end
    local entry = Cache.InimigosMapa[desc]
    if not entry then
        return
    end
    Cache.InimigosMapa[desc] = nil
    for i = #Cache.InimigosLista, 1, -1 do
        if Cache.InimigosLista[i] == entry then
            remove(Cache.InimigosLista, i)
            break
        end
    end
end

local function GarantirCacheInimigos()
    if Cache.EnemysFolder and Cache.EnemysFolder.Parent then
        return true
    end

    LimparCacheInimigos()
    local folder = Workspace:FindFirstChild("Enemys")
    if not folder then
        return false
    end

    Cache.EnemysFolder = folder
    local desc = folder:GetDescendants()
    for i = 1, #desc do
        if desc[i]:IsA("Humanoid") then
            RegistrarHumanoidInimigo(desc[i])
        end
    end

    Cache.ConnInimigoAdd = folder.DescendantAdded:Connect(function(obj)
        if obj:IsA("Humanoid") then
            RegistrarHumanoidInimigo(obj)
        end
    end)
    Cache.ConnInimigoRem = folder.DescendantRemoving:Connect(RemoverHumanoidInimigo)
    return true
end

local function BuscarAlvoOrbita(char, myPos)
    local melhorRoot = nil
    local melhorHum  = nil
    local menorSq    = OrbitaConfig.Alcance * OrbitaConfig.Alcance
    local px, py, pz = myPos.X, myPos.Y, myPos.Z

    if GarantirCacheInimigos() then
        for i = #Cache.InimigosLista, 1, -1 do
            local entry = Cache.InimigosLista[i]
            local hum   = entry.Humanoid

            if not hum or not hum.Parent or not hum:IsDescendantOf(Cache.EnemysFolder) then
                if hum then
                    Cache.InimigosMapa[hum] = nil
                end
                remove(Cache.InimigosLista, i)
            else
                local model = hum.Parent
                if entry.Model ~= model then
                    entry.Model    = model
                    entry.Instance = ResolverInstanciaInimigo(model, Cache.EnemysFolder)
                    entry.Root     = EncontrarRootModelo(model)
                elseif not entry.Root or not entry.Root.Parent then
                    entry.Root = EncontrarRootModelo(model)
                end

                local root = entry.Root
                if hum.Health > 0 and root and root.Parent and model ~= char and not Players:GetPlayerFromCharacter(model) and not EhAlvoIgnorado(entry.Instance) then
                    local rPos   = root.Position
                    local dx     = px - rPos.X
                    local dy     = py - rPos.Y
                    local dz     = pz - rPos.Z
                    local distSq = (dx * dx) + (dy * dy) + (dz * dz)
                    if distSq < menorSq then
                        menorSq    = distSq
                        melhorRoot = root
                        melhorHum  = hum
                    end
                end
            end
        end
    else
        local agora = clock()
        if (agora - Estado.UltimoFallbackOrbitaTick) < Config.IntervaloFallbackWs then
            return nil, nil
        end
        Estado.UltimoFallbackOrbitaTick = agora

        local desc = Workspace:GetDescendants()
        for i = 1, #desc do
            local obj = desc[i]
            if obj:IsA("Humanoid") and obj.Health > 0 then
                local model = obj.Parent
                if model and model ~= char and not Players:GetPlayerFromCharacter(model) and not EhAlvoIgnorado(model) then
                    local root = EncontrarRootModelo(model)
                    if root and root.Parent then
                        local rPos   = root.Position
                        local dx     = px - rPos.X
                        local dy     = py - rPos.Y
                        local dz     = pz - rPos.Z
                        local distSq = (dx * dx) + (dy * dy) + (dz * dz)
                        if distSq < menorSq then
                            menorSq    = distSq
                            melhorRoot = root
                            melhorHum  = obj
                        end
                    end
                end
            end
        end
    end

    return melhorRoot, melhorHum
end

local function RegistrarAlvoPool(total, targetInst, hum, root, char, px, py, pz, maxRangeSq)
    if not (hum and hum.Health > 0 and root and root.Parent) then
        return total
    end
    local model = hum.Parent
    if not model or model == char then
        return total
    end

    local rPos   = root.Position
    local dx     = px - rPos.X
    local dy     = py - rPos.Y
    local dz     = pz - rPos.Z
    local distSq = (dx * dx) + (dy * dy) + (dz * dz)

    if distSq <= maxRangeSq and not Cache.AlvosVistos[targetInst] and not EhAlvoIgnorado(targetInst) and not Players:GetPlayerFromCharacter(model) then
        Cache.AlvosVistos[targetInst] = true
        total = total + 1
        local dist = sqrt(distSq)

        local slot = Cache.PoolAlvos[total]
        if slot then
            slot.Instance = targetInst
            slot.Humanoid = hum
            slot.Distance = dist
        else
            Cache.PoolAlvos[total] = {
                Instance = targetInst,
                Humanoid = hum,
                Distance = dist
            }
        end
    end
    return total
end

local function ColetarAlvos(maxRange)
    local char   = LP.Character
    local myRoot = char and char:FindFirstChild("HumanoidRootPart")
    if not myRoot then
        clear(Cache.PoolAlvos)
        return 0
    end

    clear(Cache.AlvosVistos)

    local total      = 0
    local myPos      = myRoot.Position
    local px, py, pz = myPos.X, myPos.Y, myPos.Z
    local maxRangeSq = maxRange * maxRange

    if GarantirCacheInimigos() then
        for i = #Cache.InimigosLista, 1, -1 do
            local entry = Cache.InimigosLista[i]
            local hum   = entry.Humanoid

            if not hum or not hum.Parent or not hum:IsDescendantOf(Cache.EnemysFolder) then
                if hum then
                    Cache.InimigosMapa[hum] = nil
                end
                remove(Cache.InimigosLista, i)
            else
                local model = hum.Parent
                if entry.Model ~= model then
                    entry.Model    = model
                    entry.Instance = ResolverInstanciaInimigo(model, Cache.EnemysFolder)
                    entry.Root     = EncontrarRootModelo(model)
                elseif not entry.Root or not entry.Root.Parent then
                    entry.Root = EncontrarRootModelo(model)
                end

                total = RegistrarAlvoPool(total, entry.Instance, hum, entry.Root, char, px, py, pz, maxRangeSq)
            end
        end
    else
        local agora = clock()
        if (agora - Estado.UltimoFallbackTick) < Config.IntervaloFallbackWs then
            clear(Cache.PoolAlvos)
            return 0
        end
        Estado.UltimoFallbackTick = agora

        local desc = Workspace:GetDescendants()
        for i = 1, #desc do
            local obj = desc[i]
            if obj:IsA("Humanoid") and obj.Health > 0 then
                local model = obj.Parent
                if model and model ~= char and not Players:GetPlayerFromCharacter(model) then
                    local root = EncontrarRootModelo(model)
                    total = RegistrarAlvoPool(total, model, obj, root, char, px, py, pz, maxRangeSq)
                end
            end
        end
    end

    for i = #Cache.PoolAlvos, total + 1, -1 do
        Cache.PoolAlvos[i] = nil
    end
    if total > 1 then
        sort(Cache.PoolAlvos, OrdenarPoolPorDistancia)
    end
    return total
end

local function DispararSocoSeguro(remote, isFunc, mySession, combo, alvoInst)
    if not Estado.Ativo
        or Estado.EmRespawn
        or CuraEstado.EmCura
        or CuraEstado.Finalizando
        or EmTransicaoMorph()
        or Estado.SocosAtivos >= Config.LimiteSocos then
        return
    end
    if not remote.Parent or not alvoInst or not alvoInst.Parent then
        return
    end

    Estado.SocosAtivos = Estado.SocosAtivos + 1
    spawn(function()
        pcall_(function()
            if not remote.Parent or not alvoInst.Parent then
                return
            end
            if isFunc then
                remote:InvokeServer(combo, alvoInst)
            else
                remote:FireServer(combo, alvoInst)
            end
        end)
        if Estado.SessionId == mySession and Estado.SocosAtivos > 0 then
            Estado.SocosAtivos = Estado.SocosAtivos - 1
        end
    end)
end

local function DispararRajadaSoco(remote, isFunc, mySession, combo, alvoInst, alvoHum)
    DispararSocoSeguro(remote, isFunc, mySession, combo, alvoInst)
    if Config.DuploDisparo then
        delay(Config.AtrasoRajada, function()
            if Estado.Ativo
                and not Estado.EmRespawn
                and not CuraEstado.EmCura
                and not CuraEstado.Finalizando
                and not EmTransicaoMorph()
                and Estado.SessionId == mySession
                and alvoHum
                and alvoHum.Parent
                and alvoHum.Health > 0 then
                DispararSocoSeguro(remote, isFunc, mySession, combo, alvoInst)
            end
        end)
    end
end

local function DispararCliqueUnico(btn, ehCura)
    if not btn or not firesignal then
        return
    end
    if not ehCura then
        Estado.UltimoCliqueAutoTick = clock()
    end
    pcall_(firesignal, btn.MouseButton1Down)
    pcall_(firesignal, btn.Activated)
    pcall_(firesignal, btn.MouseButton1Click)
    pcall_(firesignal, btn.MouseButton1Up)
end

local function TentarVotarPlayAgain()
    local pg   = ObterGuiEHud()
    local hud2 = pg and pg:FindFirstChild("HUD2")
    local fim  = hud2 and hud2:FindFirstChild("Fim_Missao")
    if not fim or (fim:IsA("GuiObject") and not fim.Visible) then
        return false
    end

    local tela = fim:FindFirstChild("Tela")
    if tela and tela:IsA("GuiObject") and not tela.Visible then
        return false
    end

    local painel = tela and tela:FindFirstChild("Painel")
    local opcoes = painel and painel:FindFirstChild("Opcoes")
    local jogar  = opcoes and opcoes:FindFirstChild("Jogar")
    if not (jogar and jogar:IsA("GuiButton") and jogar.Visible and jogar.Active) then
        return false
    end

    local sel = jogar:FindFirstChild("Selecionado")
    if sel and sel:IsA("GuiObject") and sel.Visible then
        return false
    end

    DispararCliqueUnico(jogar, true)
    return true
end

local UltimoColetarTick = -999

local function TentarColetarRecompensas()
    if (clock() - UltimoColetarTick) < 0.50 then
        return false
    end

    local pg   = ObterGuiEHud()
    local hud2 = pg and pg:FindFirstChild("HUD2")
    local rec  = hud2 and hud2:FindFirstChild("Recompensas_UI")
    if not rec or (rec:IsA("GuiObject") and not rec.Visible) then
        return false
    end

    local tela = rec:FindFirstChild("Tela")
    if tela and tela:IsA("GuiObject") and not tela.Visible then
        return false
    end

    local painel  = tela and tela:FindFirstChild("Painel")
    local rodape  = painel and painel:FindFirstChild("Rodape")
    local coletar = rodape and rodape:FindFirstChild("Coletar")
    if not (coletar and coletar:IsA("GuiButton") and coletar.Visible and coletar.Active) then
        return false
    end

    UltimoColetarTick = clock()
    DispararCliqueUnico(coletar, true)
    return true
end

local function SlotTemSkillIgnoradaOuBloqueada(slot)
    local desc = slot:GetDescendants()
    for i = 1, #desc do
        local obj = desc[i]
        if (obj:IsA("TextLabel") or obj:IsA("TextButton")) and obj.Text ~= "" then
            if NomeExatoEhBloqueado(obj.Text) or EhSkillIgnoradaAutoRaid(obj.Text) then
                return true
            end
        elseif obj:IsA("StringValue") and obj.Value ~= "" then
            if NomeExatoEhBloqueado(obj.Value) or EhSkillIgnoradaAutoRaid(obj.Value) then
                return true
            end
        end
    end
    return false
end

local function AcionarSlotTecla(hud, attacks, tecla)
    if CuraEstado.EmCura or CuraEstado.Finalizando or EmTransicaoMorph() then
        return false
    end
    if not hud or not attacks or attacks.Parent ~= hud then
        return false
    end

    local slot = attacks:FindFirstChild(tecla)
    if not (slot and slot.Parent == attacks and slot:IsA("GuiObject") and slot.Visible) then
        return false
    end

    local nomeSkill = ObterNomeSkillSlot(slot)
    local norm      = NormalizarTexto(nomeSkill)
    if norm == "" or norm == "none" or norm == "empty" then
        return false
    end

    local excecaoTransf = ExcecoesTransformacaoAuto[norm]
    if excecaoTransf then
        local char    = LP.Character
        local flagVal = char and char:FindFirstChild(excecaoTransf.ValueName)
        if flagVal and flagVal:IsA("BoolValue") and flagVal.Value == true then
            return false
        end
        local ultimo = Estado.UltimoCliqueExcecao[excecaoTransf.ValueName] or -999
        local cd     = excecaoTransf.Cooldown or Config.CooldownExcecao
        if (clock() - ultimo) < cd then
            return false
        end
    elseif SlotTemSkillIgnoradaOuBloqueada(slot) then
        return false
    end

    if EhSkillProjetoJuryrigg(nomeSkill) then
        return InvocarMinigunJuryrigg(hud)
    end

    local useBtn = slot:FindFirstChild("Use")
    if useBtn
        and useBtn.Parent == slot
        and useBtn:IsA("GuiButton")
        and useBtn.Visible
        and useBtn.Active
        and useBtn.AbsoluteSize.X > 0
        and useBtn.AbsoluteSize.Y > 0 then
        if excecaoTransf then
            Estado.UltimoCliqueExcecao[excecaoTransf.ValueName] = clock()
        end
        FocarCameraNoAlvo()
        DispararCliqueUnico(useBtn, false)
        return true
    end
    return false
end

-- - - - - - - - - - - - - - - - - - - - - - - - - - -
-- [08] ORBITA, CONTROLE & LOOP PRINCIPAL DO AUTO RAID
-- - - - - - - - - - - - - - - - - - - - - - - - - - -
local function PararOrbita()
    OrbitaEstado.AlvoRoot = nil
    OrbitaEstado.AlvoHum  = nil
    if OrbitaEstado.Conn then
        pcall_(function() OrbitaEstado.Conn:Disconnect() end)
        OrbitaEstado.Conn = nil
    end
    pcall_(function()
        RunService:UnbindFromRenderStep(OrbitaEstado.CameraBindNome)
    end)
end

local function IniciarOrbita(mySession)
    PararOrbita()

    OrbitaEstado.Conn = RunService.Heartbeat:Connect(function(dt)
        if not Estado.Ativo or Estado.SessionId ~= mySession then
            PararOrbita()
            return
        end
        if Estado.EmRespawn or CuraEstado.EmCura then
            return
        end

        local char   = LP.Character
        local myRoot = char and char:FindFirstChild("HumanoidRootPart")
        local myHum  = char and char:FindFirstChildOfClass("Humanoid")
        if not myRoot or not myHum or myHum.Health <= 0 then
            return
        end

        local alvoRoot   = OrbitaEstado.AlvoRoot
        local alvoHum    = OrbitaEstado.AlvoHum
        local alcanceSq  = OrbitaConfig.Alcance * OrbitaConfig.Alcance
        local alvoValido = false

        if alvoRoot and alvoRoot.Parent and alvoHum and alvoHum.Parent and alvoHum.Health > 0 then
            local d = alvoRoot.Position - myRoot.Position
            if ((d.X * d.X) + (d.Y * d.Y) + (d.Z * d.Z)) <= alcanceSq then
                alvoValido = true
            end
        end

        if not alvoValido then
            alvoRoot, alvoHum     = BuscarAlvoOrbita(char, myRoot.Position)
            OrbitaEstado.AlvoRoot = alvoRoot
            OrbitaEstado.AlvoHum  = alvoHum
            if alvoRoot then
                local off = myRoot.Position - alvoRoot.Position
                OrbitaEstado.Angulo = atan2(off.Z, off.X)
            end
        end

        if not alvoRoot then
            return
        end

        OrbitaEstado.Angulo = (OrbitaEstado.Angulo + (OrbitaConfig.Velocidade * dt)) % TAU

        local tPos    = alvoRoot.Position
        local novaPos = Vector3.new(
            tPos.X + cos(OrbitaEstado.Angulo) * OrbitaConfig.Raio,
            tPos.Y + OrbitaConfig.Altura,
            tPos.Z + sin(OrbitaEstado.Angulo) * OrbitaConfig.Raio
        )

        myRoot.AssemblyLinearVelocity = Vector3.zero
        if OrbitaConfig.OlharAlvo then
            myRoot.CFrame = CFrame.lookAt(novaPos, Vector3.new(tPos.X, tPos.Y, tPos.Z))
        else
            myRoot.CFrame = CFrame.new(novaPos) * (myRoot.CFrame - myRoot.CFrame.Position)
        end
    end)

    pcall_(function()
        RunService:BindToRenderStep(OrbitaEstado.CameraBindNome, Enum.RenderPriority.Camera.Value + 1, function()
            if not Estado.Ativo or Estado.SessionId ~= mySession then
                PararOrbita()
                return
            end
            if Estado.EmRespawn or CuraEstado.EmCura then
                return
            end
            FocarCameraNoAlvo()
        end)
    end)
end

local function VigiarTrocaHud(mySession)
    DesconectarLista(Estado.ConexoesHud)
    local pg = ObterGuiEHud()
    if not pg or not Estado.Ativo or Estado.SessionId ~= mySession then
        return
    end

    local hudConn = nil
    local function observarHud(hud)
        if hudConn then
            pcall_(function() hudConn:Disconnect() end)
            for i = #Estado.ConexoesHud, 1, -1 do
                if Estado.ConexoesHud[i] == hudConn then
                    remove(Estado.ConexoesHud, i)
                    break
                end
            end
            hudConn = nil
        end
        if not hud then
            return
        end
        hudConn = hud.ChildAdded:Connect(function(child)
            if Estado.Ativo and Estado.SessionId == mySession and child.Name == "Attacks" then
                Cache.Attacks = child
                VigiarSlotsAtaque()
            end
        end)
        insert(Estado.ConexoesHud, hudConn)
    end

    local hudAtual = pg:FindFirstChild("HUD")
    if hudAtual then
        observarHud(hudAtual)
    end

    insert(Estado.ConexoesHud, pg.ChildAdded:Connect(function(child)
        if Estado.Ativo and Estado.SessionId == mySession and child.Name == "HUD" then
            Cache.Hud     = child
            Cache.Attacks = child:FindFirstChild("Attacks")
            observarHud(child)
            VigiarSlotsAtaque()
        end
    end))
end

local function VigiarPersonagem(char, mySession, ativarSeRespawn)
    DesconectarLista(Estado.ConexoesChar)
    DesconectarLista(Estado.ConexoesHum)
    if not char or not Estado.Ativo or Estado.SessionId ~= mySession then
        return
    end

    local humAtual = nil
    local function conectarHumanoid(hum)
        if not hum or hum == humAtual then
            return
        end
        humAtual = hum
        DesconectarLista(Estado.ConexoesHum)

        insert(Estado.ConexoesHum, hum.Seated:Connect(function(isSeated)
            if isSeated and Estado.Ativo and not Estado.EmRespawn and Estado.SessionId == mySession then
                hum.Sit = false
            end
        end))

        insert(Estado.ConexoesHum, hum.Died:Connect(function()
            if Estado.SessionId ~= mySession then
                return
            end
            Estado.EmRespawn      = true
            OrbitaEstado.AlvoRoot = nil
            OrbitaEstado.AlvoHum  = nil
            clear(Estado.UltimoCliqueExcecao)
            RestaurarModulos()
        end))
    end

    insert(Estado.ConexoesChar, char.DescendantAdded:Connect(function(desc)
        if not Estado.Ativo or Estado.EmRespawn or Estado.SessionId ~= mySession then
            return
        end
        if desc:IsA("Humanoid") and desc.Parent == char then
            conectarHumanoid(desc)
        end
    end))

    local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 5)
    if not hum or not Estado.Ativo or Estado.SessionId ~= mySession or LP.Character ~= char then
        return
    end

    conectarHumanoid(hum)

    if ativarSeRespawn and Estado.EmRespawn and hum.Health > 0 then
        Estado.EmRespawn = false
        AtivarProtecoes(mySession)
        if Estado.Ativo and Estado.SessionId == mySession then
            VigiarSlotsAtaque()
        end
    end
end

local function RestaurarJogo()
    Estado.Ativo     = false
    Estado.EmRespawn = false

    PararOrbita()
    RestaurarModulos()
    pcall_(RestaurarJuryrigg)
    pcall_(RestaurarSlotsAtaque)
end

local DesligarMotor

local function LigarMotor()
    if Estado.Ativo then
        return
    end
    if not EstaNaRaid() then
        warn("[ASTRA ENGINE] Auto Raid bloqueado fora da raid.")
        return
    end

    Estado.Ativo                = true
    Estado.SocosAtivos          = 0
    Estado.FalhasMorphRaid      = 0
    Env.AstraRemoteHookCallback = DeveBloquearRemoteSeguro
    Estado.SessionId            = Estado.SessionId + 1
    Cache.AprFolder             = ReplicatedStorage:FindFirstChild("AliensPowerRemotes")
    Cache.RemotesFolder         = ReplicatedStorage:FindFirstChild("Remotes")
    clear(Estado.UltimoCliqueExcecao)
    ObterGuiEHud()
    GarantirCacheInimigos()

    local charAtual  = LP.Character
    local humAtual   = charAtual and charAtual:FindFirstChildOfClass("Humanoid")
    Estado.EmRespawn = (not humAtual) or (humAtual.Health <= 0)

    local mySession = Estado.SessionId
    DesconectarLista(Estado.Conexoes)
    DesconectarLista(Estado.ConexoesChar)
    DesconectarLista(Estado.ConexoesHum)
    DesconectarLista(Estado.ConexoesSlots)
    DesconectarLista(Estado.ConexoesHud)
    clear(Cache.SlotsObservados)

    IniciarOrbita(mySession)

    spawn(function()
        if not Estado.Ativo or Estado.SessionId ~= mySession then
            return
        end
        if not Estado.EmRespawn then
            AtivarProtecoes(mySession)
        end
        if Estado.Ativo and Estado.SessionId == mySession then
            VigiarSlotsAtaque()
            VigiarTrocaHud(mySession)
        end
    end)

    if charAtual then
        spawn(function()
            VigiarPersonagem(charAtual, mySession, true)
        end)
    end

    insert(Estado.Conexoes, LP.CharacterRemoving:Connect(function()
        if Estado.SessionId ~= mySession then
            return
        end
        Estado.EmRespawn      = true
        OrbitaEstado.AlvoRoot = nil
        OrbitaEstado.AlvoHum  = nil
        clear(Estado.UltimoCliqueExcecao)
        RestaurarModulos()
    end))

    insert(Estado.Conexoes, LP.CharacterAdded:Connect(function(novoChar)
        if Estado.SessionId ~= mySession then
            return
        end
        Estado.EmRespawn       = true
        Estado.FalhasMorphRaid = 0
        OrbitaEstado.AlvoRoot  = nil
        OrbitaEstado.AlvoHum   = nil
        Cache.JuryriggModal    = nil
        clear(Estado.UltimoCliqueExcecao)
        RestaurarModulos()

        spawn(function()
            VigiarPersonagem(novoChar, mySession, false)
        end)

        novoChar:WaitForChild("HumanoidRootPart", 8)
        wait_(1.2)
        if not Estado.Ativo or Estado.SessionId ~= mySession or LP.Character ~= novoChar then
            return
        end

        local humNovo = novoChar:FindFirstChildOfClass("Humanoid")
        if humNovo and humNovo.Health > 0 then
            Estado.EmRespawn = false
            AtivarProtecoes(mySession)
            if Estado.Ativo and Estado.SessionId == mySession then
                VigiarSlotsAtaque()
                VigiarTrocaHud(mySession)
            end
        end
    end))

    insert(Estado.Conexoes, Workspace:GetAttributeChangedSignal("Raid_Place"):Connect(function()
        if Estado.SessionId == mySession and not EstaNaRaid() then
            warn("[ASTRA ENGINE] Saiu da raid — Auto Raid desligado.")
            DesligarMotor()
        end
    end))

    spawn(function()
        while Estado.Ativo and Estado.SessionId == mySession do
            if not Cache.AprFolder or not Cache.AprFolder.Parent then
                Cache.AprFolder = ReplicatedStorage:FindFirstChild("AliensPowerRemotes")
            end
            if not Cache.RemotesFolder or not Cache.RemotesFolder.Parent then
                Cache.RemotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
            end

            if EstaNaRaid() then
                if not TentarColetarRecompensas() then
                    TentarVotarPlayAgain()
                end
            end

            if not Estado.EmRespawn
                and not CuraEstado.EmCura
                and not CuraEstado.Finalizando
                and not EmTransicaoMorph() then
                local atrasoRaid = (Estado.FalhasMorphRaid >= 2)
                    and Config.BackoffMorphRaid
                    or Config.AtrasoMorphRaid

                if Config.AlienRaid ~= ""
                    and not MesmoAlien(CuraEstado.AlienAtual, Config.AlienRaid)
                    and not (CuraEstado.AlienAtual == nil and HudTemSkillCura(Config.AlienRaid))
                    and (clock() - Estado.UltimoMorphRaidTick) >= atrasoRaid then
                    Estado.UltimoMorphRaidTick = clock()
                    if Estado.FalhasMorphRaid < 2 then
                        Estado.FalhasMorphRaid = Estado.FalhasMorphRaid + 1
                    end
                    spawn(TransformarAlienCura, Config.AlienRaid)
                else
                    local pg, hud, attacks = ObterGuiEHud()
                    if hud and FecharSeletorJuryrigg(pg, hud, false) then
                        InvocarMinigunJuryrigg(hud)
                    end

                    local totalAlvos = ColetarAlvos(Config.AlcanceSkill)
                    if totalAlvos > 0 then
                        if Estado.Teclas.M1 then
                            local remote, isFunc = ObterRemoteSoco()
                            if remote then
                                local comboAtual  = Estado.ComboAtual
                                Estado.ComboAtual = (comboAtual % 4) + 1

                                for i = 1, totalAlvos do
                                    if not Estado.Ativo
                                        or Estado.EmRespawn
                                        or CuraEstado.EmCura
                                        or CuraEstado.Finalizando
                                        or EmTransicaoMorph()
                                        or Estado.SessionId ~= mySession then
                                        break
                                    end
                                    local alvo = Cache.PoolAlvos[i]
                                    if alvo
                                        and alvo.Distance <= Config.AlcanceM1
                                        and alvo.Humanoid
                                        and alvo.Humanoid.Health > 0 then
                                        DispararRajadaSoco(remote, isFunc, mySession, comboAtual, alvo.Instance, alvo.Humanoid)
                                    end
                                end
                            end
                        end

                        if hud and attacks then
                            for i = 1, #OrdemTeclas do
                                if not Estado.Ativo
                                    or Estado.EmRespawn
                                    or CuraEstado.EmCura
                                    or CuraEstado.Finalizando
                                    or EmTransicaoMorph()
                                    or Estado.SessionId ~= mySession then
                                    break
                                end
                                local tecla = OrdemTeclas[i]
                                if Estado.Teclas[tecla] and AcionarSlotTecla(hud, attacks, tecla) then
                                    wait_(Config.AtrasoTecla)
                                end
                            end
                        end
                    end
                end
            end

            wait_(Config.IntervaloLoop)
        end
    end)
end

DesligarMotor = function()
    DesconectarLista(Estado.Conexoes)
    DesconectarLista(Estado.ConexoesChar)
    DesconectarLista(Estado.ConexoesHum)
    DesconectarLista(Estado.ConexoesSlots)
    DesconectarLista(Estado.ConexoesHud)

    LimparCacheInimigos()
    clear(Cache.SlotsObservados)
    clear(Cache.AlvosVistos)
    clear(Cache.PoolAlvos)

    RestaurarJogo()
    Env.AstraRemoteHookCallback = nil
    Cache.Attacks               = nil
    Estado.SocosAtivos          = 0
    Estado.FalhasMorphRaid      = 0
    Estado.UltimoCliqueAutoTick = -999
    Estado.SessionId            = Estado.SessionId + 1
    clear(Estado.UltimoCliqueExcecao)
end

-- - - - - - - - - - - - - - - - - - - - - - - - - - -
-- [09] AUTO CURA (ORIENTADO A EVENTOS)
-- - - - - - - - - - - - - - - - - - - - - - - - - - -

-- Remotes & helpers compartilhados de morph
local function ObterRemotesMorph()
    if not Cache.RemotesFolder or not Cache.RemotesFolder.Parent then
        Cache.RemotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
    end
    local rem      = Cache.RemotesFolder
    local char     = rem and rem:FindFirstChild("Character")
    local morph    = char and char:FindFirstChild("Morph")
    local clsUtils = rem and rem:FindFirstChild("ClassUtils")
    local omi      = clsUtils and clsUtils:FindFirstChild("Ominitrix")
    return morph and morph:FindFirstChild("AlienMorph"),
        morph and morph:FindFirstChild("AlienUnMorph"),
        omi and omi:FindFirstChild("Morphed"),
        omi and omi:FindFirstChild("UnMorphed")
end

EmTransicaoMorph = function()
    return CuraEstado.MorphEmAndamento
        or (clock() - CuraEstado.UltimoMorphedTick) < CuraConfig.AtrasoPosMorph
        or (clock() - CuraEstado.UltimoMorphTick) < CuraConfig.AtrasoPosMorph
end

MesmoAlien = function(a, b)
    if type_(a) ~= "string" or type_(b) ~= "string" then
        return false
    end
    local na = NormalizarTexto(a)
    local nb = NormalizarTexto(b)
    return na ~= "" and na == nb
end

HudTemSkillCura = function(alienNome)
    local info = type_(alienNome) == "string" and CuraAliens[NormalizarTexto(alienNome)]
    if not info then
        return false
    end
    local _, _, attacks = ObterGuiEHud()
    if not attacks then
        return false
    end
    local filhos = attacks:GetChildren()
    for i = 1, #filhos do
        local slot = filhos[i]
        if slot:IsA("GuiObject") and slot.Visible then
            local norm = NormalizarTexto(ObterNomeSkillSlot(slot))
            if norm ~= "" and find(norm, info.Skill, 1, true) ~= nil then
                return true
            end
        end
    end
    return false
end

local function JaEstaNoAlienCura()
    return MesmoAlien(CuraEstado.AlienAtual, CuraConfig.Alien)
        or (not CuraEstado.AlienAtual and HudTemSkillCura(CuraConfig.Alien))
end

TransformarAlienCura = function(nomeAlien)
    local alienMorph = ObterRemotesMorph()
    if not alienMorph or type_(nomeAlien) ~= "string" or nomeAlien == "" then
        return false
    end
    CuraEstado.UltimoMorphTick = clock()
    return pcall_(function()
        alienMorph:InvokeServer(nomeAlien, 0.3)
    end)
end

local function DestransformarAlienCura()
    local _, alienUnMorph = ObterRemotesMorph()
    if not alienUnMorph then
        return false
    end
    CuraEstado.UltimoMorphTick = clock()
    return pcall_(function()
        alienUnMorph:InvokeServer()
    end)
end

-- Controle de estado & posicao segura
local function DesconectarTrackerHumanoid()
    if CuraEstado.ConnDied then
        pcall_(function() CuraEstado.ConnDied:Disconnect() end)
        CuraEstado.ConnDied = nil
    end
    if CuraEstado.ConnHealth then
        pcall_(function() CuraEstado.ConnHealth:Disconnect() end)
        CuraEstado.ConnHealth = nil
    end
    if CuraEstado.ConnMaxHealth then
        pcall_(function() CuraEstado.ConnMaxHealth:Disconnect() end)
        CuraEstado.ConnMaxHealth = nil
    end
end

local function PararHoldCura()
    if CuraEstado.ConnHold then
        pcall_(function() CuraEstado.ConnHold:Disconnect() end)
        CuraEstado.ConnHold = nil
    end
end

local function ResetarCicloCura(limparTimers)
    CuraEstado.CicloId          = CuraEstado.CicloId + 1
    CuraEstado.EmCura           = false
    CuraEstado.Finalizando      = false
    CuraEstado.CuraTransformou  = false
    CuraEstado.MorphEmAndamento = false
    if limparTimers then
        CuraEstado.UltimoMorphTick   = -999
        CuraEstado.UltimoMorphedTick = -999
    end
    CuraEstado.UltimoShiftTick  = -999
    CuraEstado.PosSegura        = nil
    CuraEstado.AlienAnterior    = nil
    PararHoldCura()
end

local function IniciarHoldCura()
    PararHoldCura()
    CuraEstado.ConnHold = RunService.Heartbeat:Connect(function()
        if not CuraEstado.EmCura or not CuraEstado.PosSegura then
            PararHoldCura()
            return
        end
        local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if r then
            r.AssemblyLinearVelocity = Vector3.zero
            r.CFrame = CFrame.new(CuraEstado.PosSegura) * (r.CFrame - r.CFrame.Position)
        end
    end)
end

local function SolicitarMorphCura(nomeAlien)
    if CuraEstado.MorphEmAndamento
        or (clock() - CuraEstado.UltimoMorphTick) < CuraConfig.AtrasoMorph then
        return false
    end
    local meuCiclo = CuraEstado.CicloId
    CuraEstado.MorphEmAndamento = true
    local ok = TransformarAlienCura(nomeAlien)
    if CuraEstado.CicloId == meuCiclo then
        CuraEstado.MorphEmAndamento = false
    end
    return ok
end

-- Acionamento da skill de cura & Power Shift
local function AcionarSkillCura(skillAlvo)
    local _, hud, attacks = ObterGuiEHud()
    if not hud or not attacks then
        return "ausente"
    end

    local filhos = attacks:GetChildren()
    for i = 1, #filhos do
        local slot = filhos[i]
        if slot:IsA("GuiObject") and slot.Visible then
            local norm = NormalizarTexto(ObterNomeSkillSlot(slot))
            if norm ~= "" and find(norm, skillAlvo, 1, true) ~= nil then
                if SlotEstaEmCooldown(slot) then
                    return "cooldown"
                end
                if (clock() - CuraEstado.UltimoUsoTick) < CuraConfig.AtrasoRetry then
                    return "aguardando"
                end
                local useBtn = slot:FindFirstChild("Use")
                if useBtn and useBtn:IsA("GuiButton") and useBtn.Visible and useBtn.Active then
                    DispararCliqueUnico(useBtn, true)
                    return "usou"
                end
                return "aguardando"
            end
        end
    end
    return "ausente"
end

local function AcionarPowerShift()
    local _, hud, attacks = ObterGuiEHud()
    if not hud then
        return false
    end

    if attacks then
        local filhos = attacks:GetChildren()
        for i = 1, #filhos do
            local slot = filhos[i]
            if slot:IsA("GuiObject") and slot.Visible then
                local normNome = NormalizarTexto(slot.Name)
                local normAtk  = NormalizarTexto(ObterNomeSkillSlot(slot))
                if find(normNome, "powershift", 1, true) ~= nil or find(normAtk, "powershift", 1, true) ~= nil then
                    if SlotEstaEmCooldown(slot) then
                        return false
                    end
                    local useBtn = slot:FindFirstChild("Use") or (slot:IsA("GuiButton") and slot)
                    if useBtn and useBtn:IsA("GuiButton") and useBtn.Visible and useBtn.Active then
                        DispararCliqueUnico(useBtn, true)
                        return true
                    end
                end
            end
        end
    end

    local desc = hud:GetDescendants()
    for i = 1, #desc do
        local obj = desc[i]
        if obj:IsA("GuiButton") and obj.Visible and obj.Active then
            local normNome = NormalizarTexto(obj.Name)
            local normTxt  = obj:IsA("TextButton") and NormalizarTexto(obj.Text) or ""
            if find(normNome, "powershift", 1, true) ~= nil or find(normTxt, "powershift", 1, true) ~= nil then
                DispararCliqueUnico(obj, true)
                return true
            end
            local label = obj:FindFirstChildWhichIsA("TextLabel", true)
            if label and find(NormalizarTexto(label.Text), "powershift", 1, true) ~= nil then
                DispararCliqueUnico(obj, true)
                return true
            end
        end
    end

    return false
end

local function SkillCuraEmExecucao(char)
    return char ~= nil and char:FindFirstChild("Flame_Sword") ~= nil
end

-- Verificacao & finalizacao do ciclo de cura
local function PrecisaVoltarAlien(anterior, transformou)
    if anterior and anterior ~= "" then
        if CuraEstado.AlienAtual and CuraEstado.AlienAtual ~= "" then
            return not MesmoAlien(CuraEstado.AlienAtual, anterior)
        end
        return transformou
    end
    return transformou or (CuraEstado.AlienAtual ~= nil and CuraEstado.AlienAtual ~= "")
end

local function FinalizarCicloCura()
    if CuraEstado.Finalizando then
        return
    end
    CuraEstado.Finalizando = true

    local meuCiclo    = CuraEstado.CicloId
    local anterior    = (Config.AlienRaid ~= "") and Config.AlienRaid or CuraEstado.AlienAnterior
    local transformou = CuraEstado.CuraTransformou

    if not CuraEstado.Morto then
        local char = LP.Character
        local hum  = char and char:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health > 0 then
            local limiteSkill = clock() + CuraConfig.TimeoutSkill
            while CuraEstado.CicloId == meuCiclo
                and not CuraEstado.Morto
                and LP.Character == char
                and hum.Parent
                and hum.Health > 0
                and SkillCuraEmExecucao(char)
                and clock() < limiteSkill do
                wait_(0.10)
            end

            local voltou      = false
            local limiteVolta = clock() + CuraConfig.TimeoutVolta
            if anterior and anterior ~= "" then
                while CuraEstado.CicloId == meuCiclo
                    and not CuraEstado.Morto
                    and LP.Character == char
                    and hum.Parent
                    and hum.Health > 0
                    and PrecisaVoltarAlien(anterior, transformou)
                    and clock() < limiteVolta do
                    TransformarAlienCura(anterior)
                    if CuraEstado.CicloId ~= meuCiclo then
                        return
                    end
                    wait_(CuraConfig.AtrasoMorph)
                end
                voltou = not PrecisaVoltarAlien(anterior, transformou)
            elseif transformou or CuraEstado.AlienAtual ~= nil or HudTemSkillCura(CuraConfig.Alien) then
                while CuraEstado.CicloId == meuCiclo
                    and not CuraEstado.Morto
                    and LP.Character == char
                    and hum.Parent
                    and hum.Health > 0
                    and PrecisaVoltarAlien(nil, transformou)
                    and clock() < limiteVolta do
                    DestransformarAlienCura()
                    if CuraEstado.CicloId ~= meuCiclo then
                        return
                    end
                    wait_(CuraConfig.AtrasoMorph)
                end
                voltou = not PrecisaVoltarAlien(nil, transformou)
            else
                voltou = true
            end

            -- Se nao confirmou pelo evento e nao ha mais skill de cura na HUD, limpa o estado preso
            if not voltou and not HudTemSkillCura(CuraConfig.Alien) and (not anterior or anterior == "") then
                CuraEstado.AlienAtual = nil
            end
        end
    end

    if CuraEstado.CicloId == meuCiclo then
        ResetarCicloCura(false)
    end
end

-- Monitoramento de vida & eventos de morph
local function AvaliarVidaCura(hum)
    if not CuraConfig.Ativo or CuraEstado.Morto or not hum or not hum.Parent then
        return
    end
    if hum.Health <= 0 or hum.MaxHealth <= 0 then
        return
    end
    if (clock() - CuraEstado.UltimoMaxHpTick) < CuraConfig.DebounceMaxHealth then
        return
    end

    local char   = LP.Character
    local myRoot = char and char:FindFirstChild("HumanoidRootPart")
    if not myRoot then
        return
    end

    local pct = (hum.Health / hum.MaxHealth) * 100
    if not CuraEstado.EmCura then
        if pct <= CuraConfig.IniciarPct then
            CuraEstado.CicloId          = CuraEstado.CicloId + 1
            CuraEstado.EmCura           = true
            CuraEstado.CuraTransformou  = false
            CuraEstado.MorphEmAndamento = false
            CuraEstado.UltimoMorphTick  = -999
            CuraEstado.UltimoUsoTick    = -999
            CuraEstado.UltimoShiftTick  = -999
            CuraEstado.AlienAnterior    = CuraEstado.AlienAtual
            CuraEstado.PosSegura        = myRoot.Position + Vector3.new(0, CuraConfig.AlturaSegura, 0)
            IniciarHoldCura()

            if not JaEstaNoAlienCura() then
                CuraEstado.CuraTransformou = true
                spawn(SolicitarMorphCura, CuraConfig.Alien)
            end
        end
    elseif not CuraEstado.Finalizando and pct >= CuraConfig.RetomarPct then
        spawn(FinalizarCicloCura)
    end
end

local function ConectarHumanoidCura(char)
    DesconectarTrackerHumanoid()
    if not char then
        return
    end

    local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 5)
    if not hum or LP.Character ~= char then
        return
    end

    CuraEstado.Morto = (hum.Health <= 0)

    CuraEstado.ConnDied = hum.Died:Connect(function()
        CuraEstado.Morto      = true
        CuraEstado.AlienAtual = nil
        if CuraEstado.EmCura then
            ResetarCicloCura(true)
        end
    end)

    CuraEstado.ConnMaxHealth = hum:GetPropertyChangedSignal("MaxHealth"):Connect(function()
        CuraEstado.UltimoMaxHpTick = clock()
    end)

    CuraEstado.ConnHealth = hum.HealthChanged:Connect(function()
        AvaliarVidaCura(hum)
    end)
end

local function PararTrackerAlien()
    CuraEstado.UnMorphSeq = CuraEstado.UnMorphSeq + 1
    if CuraEstado.ConnMorphed then
        pcall_(function() CuraEstado.ConnMorphed:Disconnect() end)
        CuraEstado.ConnMorphed = nil
    end
    if CuraEstado.ConnUnMorphed then
        pcall_(function() CuraEstado.ConnUnMorphed:Disconnect() end)
        CuraEstado.ConnUnMorphed = nil
    end
    if CuraEstado.ConnCharAdd then
        pcall_(function() CuraEstado.ConnCharAdd:Disconnect() end)
        CuraEstado.ConnCharAdd = nil
    end
    if CuraEstado.ConnCharRem then
        pcall_(function() CuraEstado.ConnCharRem:Disconnect() end)
        CuraEstado.ConnCharRem = nil
    end
    DesconectarTrackerHumanoid()
end

local function IniciarTrackerAlien()
    PararTrackerAlien()
    local _, _, morphed, unMorphed = ObterRemotesMorph()
    if morphed then
        CuraEstado.ConnMorphed = morphed.OnClientEvent:Connect(function(nomeAlien)
            if type_(nomeAlien) == "string" and nomeAlien ~= "" then
                CuraEstado.MorphSeq          = CuraEstado.MorphSeq + 1
                CuraEstado.AlienAtual        = nomeAlien
                CuraEstado.UltimoMorphedTick = clock()
                if Config.AlienRaid ~= "" and MesmoAlien(nomeAlien, Config.AlienRaid) then
                    Estado.FalhasMorphRaid = 0
                end
            end
        end)
    end
    if unMorphed then
        CuraEstado.ConnUnMorphed = unMorphed.OnClientEvent:Connect(function()
            CuraEstado.UnMorphSeq        = CuraEstado.UnMorphSeq + 1
            CuraEstado.UltimoMorphedTick = clock()
            local meuUnMorph             = CuraEstado.UnMorphSeq
            local seqMorphAntes          = CuraEstado.MorphSeq
            delay(CuraConfig.JanelaTrocaDireta, function()
                if CuraEstado.UnMorphSeq == meuUnMorph and CuraEstado.MorphSeq == seqMorphAntes then
                    CuraEstado.AlienAtual = nil
                end
            end)
        end)
    end
    if LP.Character then
        spawn(ConectarHumanoidCura, LP.Character)
    end
    CuraEstado.ConnCharAdd = LP.CharacterAdded:Connect(function(novoChar)
        CuraEstado.Morto      = false
        CuraEstado.AlienAtual = nil
        spawn(ConectarHumanoidCura, novoChar)
    end)
    CuraEstado.ConnCharRem = LP.CharacterRemoving:Connect(function()
        CuraEstado.Morto      = true
        CuraEstado.AlienAtual = nil
        DesconectarTrackerHumanoid()
        if CuraEstado.EmCura then
            ResetarCicloCura(true)
        end
    end)
end

-- Liga / desliga do Auto Cura
local function LigarAutoCura()
    if CuraConfig.Ativo then
        return
    end
    CuraConfig.Ativo       = true
    CuraEstado.LoopSession = CuraEstado.LoopSession + 1
    local minhaSess        = CuraEstado.LoopSession

    if not CuraEstado.ConnMorphed and not CuraEstado.ConnUnMorphed then
        IniciarTrackerAlien()
    elseif LP.Character and not CuraEstado.ConnHealth then
        spawn(ConectarHumanoidCura, LP.Character)
    end

    spawn(function()
        while CuraConfig.Ativo and CuraEstado.LoopSession == minhaSess do
            if not CuraEstado.Morto then
                local char  = LP.Character
                local myHum = char and char:FindFirstChildOfClass("Humanoid")

                if myHum and myHum.Health > 0 and myHum.MaxHealth > 0 then
                    if not CuraEstado.EmCura then
                        AvaliarVidaCura(myHum)
                    elseif not CuraEstado.Finalizando then
                        local pct = (myHum.Health / myHum.MaxHealth) * 100
                        if pct >= CuraConfig.RetomarPct then
                            FinalizarCicloCura()
                        elseif not JaEstaNoAlienCura() then
                            CuraEstado.CuraTransformou = true
                            SolicitarMorphCura(CuraConfig.Alien)
                        elseif not EmTransicaoMorph() and not SkillCuraEmExecucao(char) then
                            local info = CuraAliens[CuraConfig.Alien]
                            if info then
                                local status = AcionarSkillCura(info.Skill)
                                if status == "usou" then
                                    CuraEstado.UltimoUsoTick = clock()
                                elseif status == "ausente" and (clock() - CuraEstado.UltimoShiftTick) >= CuraConfig.AtrasoShift then
                                    if AcionarPowerShift() then
                                        CuraEstado.UltimoShiftTick = clock()
                                    end
                                end
                            end
                        end
                    end
                end
            end
            wait_(0.18)
        end
    end)
end

local function DesligarAutoCura()
    CuraConfig.Ativo       = false
    CuraEstado.LoopSession = CuraEstado.LoopSession + 1
    if CuraEstado.EmCura then
        spawn(FinalizarCicloCura)
    else
        PararHoldCura()
    end
end

-- - - - - - - - - - - - - - - - - - - - - - - - - - -
-- [10] MOTOR VFX | v0.1
-- - - - - - - - - - - - - - - - - - - - - - - - - - -
local VfxCfg = {
    LoteVarredura = 300,
    LotePower     = 150,
    LoteRestore   = 400,
    FogLonge      = 100000,
    Smooth        = Enum.Material.SmoothPlastic,
    TranspInvs    = NumberSequence.new(1),
    SizeZero      = NumberSequence.new(0),
    LifetimeZero  = NumberRange.new(0, 0)
}

local VfxClasses = {
    Enabled = {
        Trail        = true,
        Beam         = true,
        Smoke        = true,
        Fire         = true,
        Sparkles     = true,
        Highlight    = true,
        PointLight   = true,
        SpotLight    = true,
        SurfaceLight = true,
        Clouds       = true
    },
    Lighting = {
        SunRaysEffect         = true,
        BloomEffect           = true,
        BlurEffect            = true,
        DepthOfFieldEffect    = true,
        ColorCorrectionEffect = true
    },
    BasePart = {
        Part               = true,
        MeshPart           = true,
        UnionOperation     = true,
        IntersectOperation = true,
        NegateOperation    = true,
        WedgePart          = true,
        CornerWedgePart    = true,
        TrussPart          = true,
        Seat               = true,
        VehicleSeat        = true,
        SpawnLocation      = true
    },
    GuiMundo = {
        BillboardGui = true,
        SurfaceGui   = true
    },
    Textura = {
        Decal   = true,
        Texture = true
    }
}

local VfxNaoDescer = {
    -- GUI
    Frame             = true,
    TextLabel         = true,
    TextButton        = true,
    ImageLabel        = true,
    ImageButton       = true,
    ScrollingFrame    = true,
    CanvasGroup       = true,
    SurfaceGui        = true,
    BillboardGui      = true,
    ScreenGui         = true,

    -- Scripts, audio & animacao
    Script            = true,
    LocalScript       = true,
    ModuleScript      = true,
    Sound             = true,
    Animator          = true,
    Animation         = true,

    -- Juntas & constraints
    Weld              = true,
    WeldConstraint    = true,
    Motor6D           = true,
    RigidConstraint   = true,

    -- Texturas, efeitos & luzes
    Decal             = true,
    Texture           = true,
    SurfaceAppearance = true,
    ParticleEmitter   = true,
    Trail             = true,
    Beam              = true,
    Smoke             = true,
    Fire              = true,
    Sparkles          = true,
    Highlight         = true,
    PointLight        = true,
    SpotLight         = true,
    SurfaceLight      = true,
    Clouds            = true,
    Explosion         = true,
    ProximityPrompt   = true,

    -- Fisica
    BodyVelocity      = true,
    BodyGyro          = true,
    AlignPosition     = true,
    AlignOrientation  = true,

    -- Values
    StringValue       = true,
    IntValue          = true,
    NumberValue       = true,
    BoolValue         = true,
    ObjectValue       = true,
    CFrameValue       = true,
    Vector3Value      = true,
    Color3Value       = true,

    -- Modificadores de UI
    UIGradient        = true,
    UICorner          = true,
    UIListLayout      = true,
    UIGridLayout      = true,
    UIPadding         = true,
    UIStroke          = true
}

local VfxEstado = {
    Ativo         = false,
    SessionId     = 0,
    World         = nil,
    PowerAnims    = nil,
    ConnWs        = nil,
    ConnWsAdd     = nil,
    ConnWsRem     = nil,
    ConnWorldAdd  = nil,
    ConnWorldRem  = nil,
    ConnPa        = nil,
    ConnLtAdd     = nil,
    ConnLtRem     = nil,
    ConnCamAdd    = nil,
    ConnCamRem    = nil,
    ConnCamProp   = nil,
    ConnsAmbiente = {},
    ConnsLtItem   = {},
    ConnsCamItem  = {},
    ConnsClouds   = {}
}

local VfxOriginais = Env.AstraVfxOriginais

local function ObterTerrain()
    return Workspace.Terrain or Workspace:FindFirstChildOfClass("Terrain")
end

local function LerDecoracaoTerrain(terrain)
    local ok, val = pcall_(function() return terrain.Decoration end)
    if ok and type_(val) == "boolean" then
        return val
    end
    if getHidden then
        local okH, valH = pcall_(getHidden, terrain, "Decoration")
        if okH and type_(valH) == "boolean" then
            return valH
        end
    end
    return nil
end

local function DefinirDecoracaoTerrain(terrain, val)
    if type_(val) ~= "boolean" then
        return
    end
    local ok = pcall_(function() terrain.Decoration = val end)
    if not ok and setHidden then
        pcall_(setHidden, terrain, "Decoration", val)
    end
end

local function DesconectarVfxItem(mapa, obj)
    local lista = mapa[obj]
    if lista then
        for i = 1, #lista do
            lista[i]:Disconnect()
        end
        mapa[obj] = nil
    end
end

local function DesconectarVfxMapa(mapa)
    for _, lista in pairs_(mapa) do
        for i = 1, #lista do
            lista[i]:Disconnect()
        end
    end
    clear(mapa)
end

local function DesconectarPowerAnims()
    if VfxEstado.ConnPa then
        VfxEstado.ConnPa:Disconnect()
        VfxEstado.ConnPa = nil
    end
    VfxEstado.PowerAnims = nil
end

local function DesconectarWorld()
    DesconectarPowerAnims()
    if VfxEstado.ConnWorldAdd then
        VfxEstado.ConnWorldAdd:Disconnect()
        VfxEstado.ConnWorldAdd = nil
    end
    if VfxEstado.ConnWorldRem then
        VfxEstado.ConnWorldRem:Disconnect()
        VfxEstado.ConnWorldRem = nil
    end
    VfxEstado.World = nil
end

local function DesconectarLighting()
    DesconectarVfxMapa(VfxEstado.ConnsLtItem)
    if VfxEstado.ConnLtAdd then
        VfxEstado.ConnLtAdd:Disconnect()
        VfxEstado.ConnLtAdd = nil
    end
    if VfxEstado.ConnLtRem then
        VfxEstado.ConnLtRem:Disconnect()
        VfxEstado.ConnLtRem = nil
    end
end

local function DesconectarCamera()
    DesconectarVfxMapa(VfxEstado.ConnsCamItem)
    if VfxEstado.ConnCamAdd then
        VfxEstado.ConnCamAdd:Disconnect()
        VfxEstado.ConnCamAdd = nil
    end
    if VfxEstado.ConnCamRem then
        VfxEstado.ConnCamRem:Disconnect()
        VfxEstado.ConnCamRem = nil
    end
end

local function DesconectarVfxListeners()
    DesconectarLista(VfxEstado.ConnsAmbiente)
    DesconectarWorld()
    DesconectarLighting()
    DesconectarCamera()
    DesconectarVfxMapa(VfxEstado.ConnsClouds)
    if VfxEstado.ConnWs then
        VfxEstado.ConnWs:Disconnect()
        VfxEstado.ConnWs = nil
    end
    if VfxEstado.ConnWsAdd then
        VfxEstado.ConnWsAdd:Disconnect()
        VfxEstado.ConnWsAdd = nil
    end
    if VfxEstado.ConnWsRem then
        VfxEstado.ConnWsRem:Disconnect()
        VfxEstado.ConnWsRem = nil
    end
    if VfxEstado.ConnCamProp then
        VfxEstado.ConnCamProp:Disconnect()
        VfxEstado.ConnCamProp = nil
    end
end

local function AgendarVfxDefer(obj, minhaSess, fn)
    defer(function()
        if VfxEstado.Ativo and VfxEstado.SessionId == minhaSess and obj.Parent then
            fn()
        end
    end)
end

local function DesligarEnabledSeAtivo(obj, tabela)
    if obj.Enabled then
        if tabela[obj] == nil then
            tabela[obj] = true
        end
        obj.Enabled = false
    end
end

local function DesligarParticula(obj, checarAntes)
    if checarAntes and not obj.Enabled and obj.Rate == 0 and obj.Lifetime.Max == 0 then
        return
    end
    if not VfxOriginais.Particulas[obj] then
        VfxOriginais.Particulas[obj] = {
            Enabled      = obj.Enabled,
            Rate         = obj.Rate,
            Lifetime     = obj.Lifetime,
            Transparency = obj.Transparency,
            Size         = obj.Size
        }
    end
    obj.Enabled      = false
    obj.Rate         = 0
    obj.Lifetime     = VfxCfg.LifetimeZero
    obj.Transparency = VfxCfg.TranspInvs
    obj.Size         = VfxCfg.SizeZero
    obj:Clear()
end

local function AplicarAmbiente()
    if not VfxOriginais.Lighting then
        local ok, dados = pcall_(function()
            return {
                GlobalShadows            = Lighting.GlobalShadows,
                ShadowSoftness           = Lighting.ShadowSoftness,
                EnvironmentDiffuseScale  = Lighting.EnvironmentDiffuseScale,
                EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
                FogEnd                   = Lighting.FogEnd
            }
        end)
        if ok then
            VfxOriginais.Lighting = dados
        end
    end
    pcall_(function()
        Lighting.GlobalShadows            = false
        Lighting.ShadowSoftness           = 0
        Lighting.EnvironmentDiffuseScale  = 0
        Lighting.EnvironmentSpecularScale = 0
        if Lighting.FogEnd < VfxCfg.FogLonge then
            Lighting.FogEnd = VfxCfg.FogLonge
        end
    end)

    local terrain = ObterTerrain()
    if terrain then
        if not VfxOriginais.Terrain then
            local okTr, dadosTr = pcall_(function()
                return {
                    WaterWaveSize    = terrain.WaterWaveSize,
                    WaterWaveSpeed   = terrain.WaterWaveSpeed,
                    WaterReflectance = terrain.WaterReflectance,
                    Decoration       = LerDecoracaoTerrain(terrain)
                }
            end)
            if okTr then
                VfxOriginais.Terrain = dadosTr
            end
        end
        pcall_(function()
            terrain.WaterWaveSize    = 0
            terrain.WaterWaveSpeed   = 0
            terrain.WaterReflectance = 0
        end)
        DefinirDecoracaoTerrain(terrain, false)
    end
end

local function LimparLightingItem(obj)
    if not obj or not obj.Parent then
        return
    end
    local cls = obj.ClassName
    if VfxClasses.Lighting[cls] then
        DesligarEnabledSeAtivo(obj, VfxOriginais.LightingEnabled)
    elseif cls == "Atmosphere" then
        if obj.Density ~= 0 or obj.Haze ~= 0 or obj.Glare ~= 0 then
            local dados = VfxOriginais.Atmosfera[obj]
            if not dados then
                dados = {}
                VfxOriginais.Atmosfera[obj] = dados
            end
            if obj.Density ~= 0 then
                if dados.Density == nil then
                    dados.Density = obj.Density
                end
                obj.Density = 0
            end
            if obj.Haze ~= 0 then
                if dados.Haze == nil then
                    dados.Haze = obj.Haze
                end
                obj.Haze = 0
            end
            if obj.Glare ~= 0 then
                if dados.Glare == nil then
                    dados.Glare = obj.Glare
                end
                obj.Glare = 0
            end
        end
    end
end

local function VigiarELimparLightingItem(obj, mapa, minhaSess)
    if not obj or not obj.Parent then
        return
    end
    local cls = obj.ClassName
    if not VfxClasses.Lighting[cls] and cls ~= "Atmosphere" then
        return
    end

    LimparLightingItem(obj)
    if mapa[obj] then
        return
    end

    if VfxClasses.Lighting[cls] then
        mapa[obj] = {
            obj:GetPropertyChangedSignal("Enabled"):Connect(function()
                if VfxEstado.Ativo and VfxEstado.SessionId == minhaSess and obj.Parent and obj.Enabled then
                    LimparLightingItem(obj)
                end
            end)
        }
    else
        local function aoMudar()
            if VfxEstado.Ativo and VfxEstado.SessionId == minhaSess and obj.Parent then
                LimparLightingItem(obj)
            end
        end
        mapa[obj] = {
            obj:GetPropertyChangedSignal("Density"):Connect(aoMudar),
            obj:GetPropertyChangedSignal("Haze"):Connect(aoMudar),
            obj:GetPropertyChangedSignal("Glare"):Connect(aoMudar)
        }
    end
end

local function VigiarClouds(obj, minhaSess)
    DesligarEnabledSeAtivo(obj, VfxOriginais.Enabled)
    if VfxEstado.ConnsClouds[obj] then
        return
    end

    VfxEstado.ConnsClouds[obj] = {
        obj:GetPropertyChangedSignal("Enabled"):Connect(function()
            if VfxEstado.Ativo and VfxEstado.SessionId == minhaSess and obj.Parent and obj.Enabled then
                DesligarEnabledSeAtivo(obj, VfxOriginais.Enabled)
            end
        end),
        obj.AncestryChanged:Connect(function()
            if not obj:IsDescendantOf(Workspace) then
                DesconectarVfxItem(VfxEstado.ConnsClouds, obj)
            end
        end)
    }
end

local function RestaurarAmbiente()
    if VfxOriginais.Lighting then
        local origLt = VfxOriginais.Lighting
        pcall_(function()
            Lighting.GlobalShadows            = origLt.GlobalShadows
            Lighting.ShadowSoftness           = origLt.ShadowSoftness
            Lighting.EnvironmentDiffuseScale  = origLt.EnvironmentDiffuseScale
            Lighting.EnvironmentSpecularScale = origLt.EnvironmentSpecularScale
            Lighting.FogEnd                   = origLt.FogEnd
        end)
        VfxOriginais.Lighting = nil
    end

    local terrain = ObterTerrain()
    if terrain and VfxOriginais.Terrain then
        local origTr = VfxOriginais.Terrain
        pcall_(function()
            terrain.WaterWaveSize    = origTr.WaterWaveSize
            terrain.WaterWaveSpeed   = origTr.WaterWaveSpeed
            terrain.WaterReflectance = origTr.WaterReflectance
        end)
        if origTr.Decoration ~= nil then
            DefinirDecoracaoTerrain(terrain, origTr.Decoration)
        end
        VfxOriginais.Terrain = nil
    end

    for obj in pairs_(VfxOriginais.LightingEnabled) do
        if obj and obj.Parent then
            pcall_(function() obj.Enabled = true end)
        end
    end
    clear(VfxOriginais.LightingEnabled)

    for obj, dados in pairs_(VfxOriginais.Atmosfera) do
        if obj and obj.Parent then
            pcall_(function()
                if dados.Density ~= nil then
                    obj.Density = dados.Density
                end
                if dados.Haze ~= nil then
                    obj.Haze = dados.Haze
                end
                if dados.Glare ~= nil then
                    obj.Glare = dados.Glare
                end
            end)
        end
    end
    clear(VfxOriginais.Atmosfera)
end

local function LimparBasePartMapa(obj)
    if obj.Transparency >= 1 then
        return
    end
    if obj.CastShadow then
        if not VfxOriginais.CastShadow[obj] then
            VfxOriginais.CastShadow[obj] = true
        end
        obj.CastShadow = false
    end
    if obj.Material ~= VfxCfg.Smooth then
        if VfxOriginais.Material[obj] == nil then
            VfxOriginais.Material[obj] = obj.Material
        end
        obj.Material = VfxCfg.Smooth
    end
    if obj.Reflectance > 0 then
        if VfxOriginais.Reflectance[obj] == nil then
            VfxOriginais.Reflectance[obj] = obj.Reflectance
        end
        obj.Reflectance = 0
    end
end

local function LimparBasePartPowerAnims(obj)
    if obj.CastShadow then
        if not VfxOriginais.CastShadow[obj] then
            VfxOriginais.CastShadow[obj] = true
        end
        obj.CastShadow = false
    end
    if obj.LocalTransparencyModifier < 1 then
        if VfxOriginais.LocalTransp[obj] == nil then
            VfxOriginais.LocalTransp[obj] = obj.LocalTransparencyModifier
        end
        obj.LocalTransparencyModifier = 1
    end
end

local function LimparTextura(obj)
    if obj.Transparency < 1 then
        if VfxOriginais.Transp[obj] == nil then
            VfxOriginais.Transp[obj] = obj.Transparency
        end
        obj.Transparency = 1
    end
end

local function LimparFxComum(obj, cls, minhaSess, agendarDefer, incluirGuiMundo)
    if cls == "ParticleEmitter" then
        DesligarParticula(obj, false)
        if agendarDefer then
            AgendarVfxDefer(obj, minhaSess, function() DesligarParticula(obj, true) end)
        end
        return true
    end
    if VfxClasses.Enabled[cls] or (incluirGuiMundo and VfxClasses.GuiMundo[cls]) then
        DesligarEnabledSeAtivo(obj, VfxOriginais.Enabled)
        if agendarDefer then
            AgendarVfxDefer(obj, minhaSess, function() DesligarEnabledSeAtivo(obj, VfxOriginais.Enabled) end)
        end
        return true
    end
    if cls == "Explosion" then
        if obj.Visible then
            obj.Visible = false
        end
        if agendarDefer then
            AgendarVfxDefer(obj, minhaSess, function()
                if obj.Visible then
                    obj.Visible = false
                end
            end)
        end
        return true
    end
    return false
end

local function LimparItemPowerAnims(obj, minhaSess, agendarDefer)
    if not obj or not obj.Parent then
        return
    end
    local cls = obj.ClassName
    if LimparFxComum(obj, cls, minhaSess, agendarDefer, true) then
        return
    end
    if VfxClasses.BasePart[cls] then
        LimparBasePartPowerAnims(obj)
        if agendarDefer then
            AgendarVfxDefer(obj, minhaSess, function() LimparBasePartPowerAnims(obj) end)
        end
        return
    end
    if VfxClasses.Textura[cls] then
        LimparTextura(obj)
        if agendarDefer then
            AgendarVfxDefer(obj, minhaSess, function() LimparTextura(obj) end)
        end
    end
end

local function LimparObjetoWorkspace(obj, minhaSess, agendarDefer)
    if not obj or not obj.Parent then
        return
    end
    local cls = obj.ClassName
    if cls == "Clouds" then
        VigiarClouds(obj, minhaSess)
        return
    end
    if LimparFxComum(obj, cls, minhaSess, agendarDefer, false) then
        return
    end
    if VfxClasses.BasePart[cls] then
        LimparBasePartMapa(obj)
        if agendarDefer then
            AgendarVfxDefer(obj, minhaSess, function() LimparBasePartMapa(obj) end)
        end
    end
end

local function ConectarPropsTerrain(terrain, minhaSess)
    insert(VfxEstado.ConnsAmbiente, terrain:GetPropertyChangedSignal("WaterWaveSize"):Connect(function()
        if VfxEstado.Ativo and VfxEstado.SessionId == minhaSess and terrain.WaterWaveSize ~= 0 then
            terrain.WaterWaveSize = 0
        end
    end))

    insert(VfxEstado.ConnsAmbiente, terrain:GetPropertyChangedSignal("WaterWaveSpeed"):Connect(function()
        if VfxEstado.Ativo and VfxEstado.SessionId == minhaSess and terrain.WaterWaveSpeed ~= 0 then
            terrain.WaterWaveSpeed = 0
        end
    end))

    insert(VfxEstado.ConnsAmbiente, terrain:GetPropertyChangedSignal("WaterReflectance"):Connect(function()
        if VfxEstado.Ativo and VfxEstado.SessionId == minhaSess and terrain.WaterReflectance ~= 0 then
            terrain.WaterReflectance = 0
        end
    end))

    local okDecSig, sigDec = pcall_(function()
        return terrain:GetPropertyChangedSignal("Decoration")
    end)
    if okDecSig and sigDec then
        insert(VfxEstado.ConnsAmbiente, sigDec:Connect(function()
            if VfxEstado.Ativo and VfxEstado.SessionId == minhaSess and LerDecoracaoTerrain(terrain) == true then
                DefinirDecoracaoTerrain(terrain, false)
            end
        end))
    end
end

local function ConectarPropAmbiente(minhaSess)
    DesconectarLista(VfxEstado.ConnsAmbiente)

    insert(VfxEstado.ConnsAmbiente, Lighting:GetPropertyChangedSignal("GlobalShadows"):Connect(function()
        if VfxEstado.Ativo and VfxEstado.SessionId == minhaSess and Lighting.GlobalShadows then
            Lighting.GlobalShadows = false
        end
    end))

    insert(VfxEstado.ConnsAmbiente, Lighting:GetPropertyChangedSignal("ShadowSoftness"):Connect(function()
        if VfxEstado.Ativo and VfxEstado.SessionId == minhaSess and Lighting.ShadowSoftness ~= 0 then
            Lighting.ShadowSoftness = 0
        end
    end))

    insert(VfxEstado.ConnsAmbiente, Lighting:GetPropertyChangedSignal("EnvironmentDiffuseScale"):Connect(function()
        if VfxEstado.Ativo and VfxEstado.SessionId == minhaSess and Lighting.EnvironmentDiffuseScale ~= 0 then
            Lighting.EnvironmentDiffuseScale = 0
        end
    end))

    insert(VfxEstado.ConnsAmbiente, Lighting:GetPropertyChangedSignal("EnvironmentSpecularScale"):Connect(function()
        if VfxEstado.Ativo and VfxEstado.SessionId == minhaSess and Lighting.EnvironmentSpecularScale ~= 0 then
            Lighting.EnvironmentSpecularScale = 0
        end
    end))

    insert(VfxEstado.ConnsAmbiente, Lighting:GetPropertyChangedSignal("FogEnd"):Connect(function()
        if VfxEstado.Ativo and VfxEstado.SessionId == minhaSess and Lighting.FogEnd < VfxCfg.FogLonge then
            Lighting.FogEnd = VfxCfg.FogLonge
        end
    end))

    local terrain = ObterTerrain()
    if terrain then
        ConectarPropsTerrain(terrain, minhaSess)
    else
        local terrainConectado = false
        local function tentarLigarTerrain()
            if terrainConectado or not VfxEstado.Ativo or VfxEstado.SessionId ~= minhaSess then
                return
            end
            local tr = ObterTerrain()
            if tr then
                terrainConectado = true
                AplicarAmbiente()
                ConectarPropsTerrain(tr, minhaSess)
            end
        end

        insert(VfxEstado.ConnsAmbiente, Workspace:GetPropertyChangedSignal("Terrain"):Connect(tentarLigarTerrain))
        insert(VfxEstado.ConnsAmbiente, Workspace.ChildAdded:Connect(function(child)
            if child:IsA("Terrain") then
                tentarLigarTerrain()
            end
        end))
    end
end

local function ConectarLighting(minhaSess)
    DesconectarLighting()

    local itensLt = Lighting:GetChildren()
    for i = 1, #itensLt do
        VigiarELimparLightingItem(itensLt[i], VfxEstado.ConnsLtItem, minhaSess)
    end

    VfxEstado.ConnLtAdd = Lighting.ChildAdded:Connect(function(obj)
        if VfxEstado.Ativo and VfxEstado.SessionId == minhaSess then
            VigiarELimparLightingItem(obj, VfxEstado.ConnsLtItem, minhaSess)
        end
    end)

    VfxEstado.ConnLtRem = Lighting.ChildRemoved:Connect(function(obj)
        DesconectarVfxItem(VfxEstado.ConnsLtItem, obj)
    end)
end

local function ConectarPowerAnims(pa, minhaSess)
    DesconectarPowerAnims()
    VfxEstado.PowerAnims = pa

    VfxEstado.ConnPa = pa.DescendantAdded:Connect(function(obj)
        if VfxEstado.Ativo and VfxEstado.SessionId == minhaSess then
            LimparItemPowerAnims(obj, minhaSess, true)
        end
    end)

    spawn(function()
        local desc = pa:GetDescendants()
        for i = 1, #desc do
            if not VfxEstado.Ativo or VfxEstado.SessionId ~= minhaSess then
                return
            end
            LimparItemPowerAnims(desc[i], minhaSess, false)
            if i % VfxCfg.LotePower == 0 then
                wait_()
            end
        end
    end)
end

local function ConectarWorld(world, minhaSess)
    DesconectarWorld()
    VfxEstado.World = world

    local pa = world:FindFirstChild("PowerAnimations")
    if pa then
        ConectarPowerAnims(pa, minhaSess)
    end

    VfxEstado.ConnWorldAdd = world.ChildAdded:Connect(function(child)
        if VfxEstado.Ativo and VfxEstado.SessionId == minhaSess and child.Name == "PowerAnimations" then
            ConectarPowerAnims(child, minhaSess)
        end
    end)

    VfxEstado.ConnWorldRem = world.ChildRemoved:Connect(function(child)
        if child == VfxEstado.PowerAnims then
            DesconectarPowerAnims()
        end
    end)
end

local function ConectarCamera(minhaSess)
    DesconectarCamera()
    local cam = Workspace.CurrentCamera
    if not cam then
        return
    end

    local filhos = cam:GetChildren()
    for i = 1, #filhos do
        VigiarELimparLightingItem(filhos[i], VfxEstado.ConnsCamItem, minhaSess)
    end

    VfxEstado.ConnCamAdd = cam.ChildAdded:Connect(function(obj)
        if VfxEstado.Ativo and VfxEstado.SessionId == minhaSess then
            VigiarELimparLightingItem(obj, VfxEstado.ConnsCamItem, minhaSess)
        end
    end)

    VfxEstado.ConnCamRem = cam.ChildRemoved:Connect(function(obj)
        DesconectarVfxItem(VfxEstado.ConnsCamItem, obj)
    end)
end

local function AplicarWorkspaceEmLotes(minhaSess)
    spawn(function()
        local fila       = {}
        local head, tail = 1, 0
        local iniciais   = Workspace:GetChildren()

        for i = 1, #iniciais do
            tail       = tail + 1
            fila[tail] = iniciais[i]
        end

        local processados = 0
        while head <= tail do
            if not VfxEstado.Ativo or VfxEstado.SessionId ~= minhaSess then
                return
            end

            local obj  = fila[head]
            fila[head] = nil
            head       = head + 1

            if obj and obj.Parent then
                local cls = obj.ClassName
                if obj ~= VfxEstado.PowerAnims and cls ~= "Camera" then
                    LimparObjetoWorkspace(obj, minhaSess, false)

                    if not VfxNaoDescer[cls] then
                        local filhos = obj:GetChildren()
                        for j = 1, #filhos do
                            tail       = tail + 1
                            fila[tail] = filhos[j]
                        end
                    end
                end
            end

            processados = processados + 1
            if processados % VfxCfg.LoteVarredura == 0 then
                wait_()
            end
        end
    end)
end

local function RestaurarLista(tab, aplicarFn, minhaSess, estadoCont)
    local chaves = {}
    local total  = 0

    for obj in pairs_(tab) do
        total         = total + 1
        chaves[total] = obj
    end

    for i = 1, total do
        if VfxEstado.Ativo or VfxEstado.SessionId ~= minhaSess then
            return false
        end

        local obj = chaves[i]
        local val = tab[obj]
        if val ~= nil then
            tab[obj] = nil
            if obj and obj.Parent then
                pcall_(aplicarFn, obj, val)
            end
        end

        estadoCont.n = estadoCont.n + 1
        if estadoCont.n % VfxCfg.LoteRestore == 0 then
            wait_()
        end
    end

    return true
end

local function TemOriginaisVfx()
    return VfxOriginais.Lighting ~= nil
        or VfxOriginais.Terrain ~= nil
        or next_(VfxOriginais.LightingEnabled) ~= nil
        or next_(VfxOriginais.Atmosfera) ~= nil
        or next_(VfxOriginais.Particulas) ~= nil
        or next_(VfxOriginais.Enabled) ~= nil
        or next_(VfxOriginais.LocalTransp) ~= nil
        or next_(VfxOriginais.Transp) ~= nil
        or next_(VfxOriginais.CastShadow) ~= nil
        or next_(VfxOriginais.Reflectance) ~= nil
        or next_(VfxOriginais.Material) ~= nil
end

local function AtivarVFX()
    if VfxEstado.Ativo then
        return
    end

    VfxEstado.Ativo     = true
    Env.AstraVfxAtivo   = true
    VfxEstado.SessionId = VfxEstado.SessionId + 1
    local minhaSess     = VfxEstado.SessionId

    DesconectarVfxListeners()
    AplicarAmbiente()
    ConectarPropAmbiente(minhaSess)
    ConectarLighting(minhaSess)

    ConectarCamera(minhaSess)
    VfxEstado.ConnCamProp = Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
        if VfxEstado.Ativo and VfxEstado.SessionId == minhaSess then
            ConectarCamera(minhaSess)
        end
    end)

    local world = Workspace:FindFirstChild("World")
    if world then
        ConectarWorld(world, minhaSess)
    end

    VfxEstado.ConnWsAdd = Workspace.ChildAdded:Connect(function(child)
        if VfxEstado.Ativo and VfxEstado.SessionId == minhaSess and child.Name == "World" and child ~= VfxEstado.World then
            ConectarWorld(child, minhaSess)
        end
    end)

    VfxEstado.ConnWsRem = Workspace.ChildRemoved:Connect(function(child)
        if child == VfxEstado.World then
            DesconectarWorld()
        end
    end)

    VfxEstado.ConnWs = Workspace.DescendantAdded:Connect(function(obj)
        if not VfxEstado.Ativo or VfxEstado.SessionId ~= minhaSess then
            return
        end

        local cls = obj.ClassName
        local ehFxWs = (cls == "ParticleEmitter"
            or VfxClasses.Enabled[cls]
            or VfxClasses.BasePart[cls]
            or cls == "Explosion")
        if not ehFxWs and not VfxClasses.GuiMundo[cls] and not VfxClasses.Textura[cls] then
            return
        end

        local pa = VfxEstado.PowerAnims
        if VfxEstado.ConnPa and pa and pa.Parent and obj:IsDescendantOf(pa) then
            return
        end

        local worldRef = VfxEstado.World or Workspace:FindFirstChild("World")
        local paAlt    = worldRef and worldRef:FindFirstChild("PowerAnimations")
        if paAlt and obj:IsDescendantOf(paAlt) then
            if not VfxEstado.ConnPa then
                ConectarPowerAnims(paAlt, minhaSess)
            end
            LimparItemPowerAnims(obj, minhaSess, true)
            return
        end

        if ehFxWs then
            LimparObjetoWorkspace(obj, minhaSess, true)
        end
    end)

    AplicarWorkspaceEmLotes(minhaSess)
    print("[ASTRA VFX v0.1] Ativado!")
end

local function DesativarVFX()
    if not VfxEstado.Ativo and not Env.AstraVfxAtivo and not TemOriginaisVfx() then
        return
    end

    VfxEstado.Ativo     = false
    Env.AstraVfxAtivo   = false
    VfxEstado.SessionId = VfxEstado.SessionId + 1
    local minhaSess     = VfxEstado.SessionId

    DesconectarVfxListeners()
    RestaurarAmbiente()

    spawn(function()
        local estadoCont = { n = 0 }

        if not RestaurarLista(VfxOriginais.Particulas, function(obj, dados)
            obj.Lifetime     = dados.Lifetime
            obj.Transparency = dados.Transparency
            obj.Size         = dados.Size
            obj.Rate         = dados.Rate
            obj.Enabled      = dados.Enabled
        end, minhaSess, estadoCont) then
            return
        end

        if not RestaurarLista(VfxOriginais.Enabled, function(obj)
            obj.Enabled = true
        end, minhaSess, estadoCont) then
            return
        end

        if not RestaurarLista(VfxOriginais.LocalTransp, function(obj, val)
            obj.LocalTransparencyModifier = val
        end, minhaSess, estadoCont) then
            return
        end

        if not RestaurarLista(VfxOriginais.Transp, function(obj, val)
            obj.Transparency = val
        end, minhaSess, estadoCont) then
            return
        end

        if not RestaurarLista(VfxOriginais.CastShadow, function(obj)
            obj.CastShadow = true
        end, minhaSess, estadoCont) then
            return
        end

        if not RestaurarLista(VfxOriginais.Reflectance, function(obj, val)
            obj.Reflectance = val
        end, minhaSess, estadoCont) then
            return
        end

        if not RestaurarLista(VfxOriginais.Material, function(obj, val)
            obj.Material = val
        end, minhaSess, estadoCont) then
            return
        end
    end)

    print("[ASTRA VFX v0.1] Desativado e restaurado!")
end

-- - - - - - - - - - - - - - - - - - - - - - - - - - -
-- [10.5] AUTO BOSS (DIMENSAO 23 - RECICLADO DO MOTOR)
-- - - - - - - - - - - - - - - - - - - - - - - - - - -
local BossConfig = {
    Velocidade   = 2000,
    VelMin       = 500,
    VelMax       = 15000,
    TempoEspera  = 2.5,
    RaioOrbita   = 14,
    AlturaOrbita = 6,
    VelOrbita    = 3.2
}

local BossEstado = {
    Ativo          = false,
    Morto          = false,
    HumAtual       = nil,
    SessionId      = 0,
    Selecionados   = {},
    Lista          = {},
    IndicePatrulha = 1,
    ChegouTick     = nil,
    UltimoAlvo     = nil,
    Angulo         = 0,
    Conexoes       = {},
    ColisoesSalvas = {}
}

local BossesFallbackD23 = {
    { Name = "Bivalvan",     Func = "Bivalvan",     Pos = Vector3.new(1477.45105, -111.908997, 246.356995) },
    { Name = "Galapagus",    Func = "Galapagus",    Pos = Vector3.new(24908.0176, 757.093994, 291.089996) },
    { Name = "P'Andor",      Func = "Pandor",       Pos = Vector3.new(2087.09009, 690.880981, 40351.9492) },
    { Name = "Andreas",      Func = "Andreas",      Pos = Vector3.new(-25076.6816, 449.634003, -24876.0391) },
    { Name = "Ra'ad",        Func = "Raad",         Pos = Vector3.new(-1452.30005, 783.049988, 38028.5977) },
    { Name = "Black Knight", Func = "Black_Knight", Pos = Vector3.new(-100510.234, 856.505981, -5306.0752) },
    { Name = "Vulkanus",     Func = "Vulkanus",     Pos = Vector3.new(32354.3809, 1963.90796, 25657.0449) }
}

local EstadosFisicaBloqueados = {
    Enum.HumanoidStateType.Swimming,
    Enum.HumanoidStateType.FallingDown,
    Enum.HumanoidStateType.Ragdoll
}

local function EstaNaD23()
    return not EstaNaRaid() and Workspace:GetAttribute("Dimension_ID") == "D23"
end

local function CarregarWorldBosses()
    local lista = {}
    local mods  = ReplicatedStorage:FindFirstChild("Modules")
    local mf    = mods and mods:FindFirstChild("MissionFunction")
    local wb    = mf and mf:FindFirstChild("World_Bosses")
    if wb then
        local ok, data = pcall_(require, wb)
        if ok and type_(data) == "table" and type_(data.Boss) == "table" then
            for _, info in pairs_(data.Boss) do
                if type_(info) == "table" and typeof_(info.NPC_Spawn_CF) == "CFrame" then
                    insert(lista, {
                        Name = tostring(info.Name or info.NPC_Function or "Boss"),
                        Func = tostring(info.NPC_Function or info.Name or ""),
                        Pos  = info.NPC_Spawn_CF.Position
                    })
                end
            end
        end
    end
    return (#lista > 0) and lista or BossesFallbackD23
end

BossEstado.Lista = CarregarWorldBosses()
for i = 1, #BossEstado.Lista do
    BossEstado.Selecionados[NormalizarTexto(BossEstado.Lista[i].Name)] = true
end

local function BossPersonagemVivo(char, myRoot, myHum)
    if BossEstado.Morto then return false end
    if not char or not char.Parent or not myRoot or not myRoot.Parent or not myHum or not myHum.Parent then
        return false
    end
    if myHum.Health <= 0 or myHum:GetState() == Enum.HumanoidStateType.Dead then
        return false
    end
    return true
end

local function RestaurarColisoesBoss()
    for part, orig in pairs_(BossEstado.ColisoesSalvas) do
        if part and part.Parent then
            pcall_(function() part.CanCollide = orig end)
        end
    end
    clear(BossEstado.ColisoesSalvas)
end

local function AplicarNoclipBoss(char)
    local desc = char:GetDescendants()
    for i = 1, #desc do
        local obj = desc[i]
        if obj:IsA("BasePart") then
            if BossEstado.ColisoesSalvas[obj] == nil then
                BossEstado.ColisoesSalvas[obj] = obj.CanCollide
            end
            obj.CanCollide = false
        end
    end
end

local function AplicarTravaFisicaBoss(myRoot, myHum, ativo)
    if ativo and (not myHum or myHum.Health <= 0 or myHum:GetState() == Enum.HumanoidStateType.Dead) then
        return
    end
    if myRoot then
        myRoot.AssemblyLinearVelocity  = Vector3.zero
        myRoot.AssemblyAngularVelocity = Vector3.zero
    end
    if myHum then
        myHum.PlatformStand = ativo
        for i = 1, #EstadosFisicaBloqueados do
            pcall_(function() myHum:SetStateEnabled(EstadosFisicaBloqueados[i], not ativo) end)
        end
        pcall_(function()
            myHum:ChangeState(ativo and Enum.HumanoidStateType.Physics or Enum.HumanoidStateType.GettingUp)
        end)
    end
end

local function MoverSuaveBoss(myRoot, destino, dt)
    local dtSeguro = math.min(dt, 0.05)
    local posAtual = myRoot.Position
    local diff     = destino - posAtual
    local dist     = diff.Magnitude
    if dist <= 4 then
        myRoot.CFrame = CFrame.new(destino) * (myRoot.CFrame - myRoot.CFrame.Position)
        return true
    end
    local velAtual = (dist < 400)
        and math.max(120, BossConfig.Velocidade * (dist / 400))
        or BossConfig.Velocidade
    local passo = math.min(dist, velAtual * dtSeguro)
    myRoot.CFrame = CFrame.lookAt(posAtual + (diff.Unit * passo), destino)
    return false
end

local function BuscarBossSelecionadoVivo()
    local enemys = Workspace:FindFirstChild("Enemys")
    if not enemys then return nil, nil, nil, nil end
    local char   = LP.Character
    local filhos = enemys:GetChildren()

    for i = 1, #filhos do
        local pasta = filhos[i]
        if not EhAlvoIgnorado(pasta) then
            local norm = NormalizarTexto(pasta.Name)
            for j = 1, #BossEstado.Lista do
                local b  = BossEstado.Lista[j]
                local nb = NormalizarTexto(b.Name)
                local nf = NormalizarTexto(b.Func)
                if BossEstado.Selecionados[nb] and (norm == nb or (nf ~= "" and norm == nf)) then
                    local hum = pasta:FindFirstChildWhichIsA("Humanoid", true)
                    if hum and hum.Health > 0 and hum.Parent ~= char then
                        local root = EncontrarRootModelo(hum.Parent)
                        if root then
                            return pasta, hum, root, b.Name
                        end
                    end
                end
            end
        end
    end
    return nil, nil, nil, nil
end

local function ObterPatrulhaBoss()
    local lista = {}
    for i = 1, #BossEstado.Lista do
        local b = BossEstado.Lista[i]
        if BossEstado.Selecionados[NormalizarTexto(b.Name)] then
            insert(lista, b)
        end
    end
    return lista
end

local function DesligarAutoBoss()
    BossEstado.Ativo      = false
    BossEstado.Morto      = false
    BossEstado.HumAtual   = nil
    BossEstado.ChegouTick = nil
    BossEstado.UltimoAlvo = nil
    BossEstado.SessionId  = BossEstado.SessionId + 1
    DesconectarLista(BossEstado.Conexoes)

    local char = LP.Character
    AplicarTravaFisicaBoss(
        char and char:FindFirstChild("HumanoidRootPart"),
        char and char:FindFirstChildOfClass("Humanoid"),
        false
    )
    RestaurarColisoesBoss()
    OrbitaEstado.AlvoRoot = nil
    OrbitaEstado.AlvoHum  = nil
end

local function LigarAutoBoss()
    if BossEstado.Ativo then return end
    if not EstaNaD23() then
        warn("[ASTRA ENGINE] Auto Boss disponivel apenas na Dimensao 23.")
        return
    end

    BossEstado.Ativo      = true
    BossEstado.ChegouTick = nil
    BossEstado.SessionId  = BossEstado.SessionId + 1
    local mySession       = BossEstado.SessionId
    DesconectarLista(BossEstado.Conexoes)

    local function conectarHum(hum)
        if not hum or hum == BossEstado.HumAtual then return end
        BossEstado.HumAtual = hum
        BossEstado.Morto    = (hum.Health <= 0 or hum:GetState() == Enum.HumanoidStateType.Dead)
        insert(BossEstado.Conexoes, hum.Died:Connect(function()
            if BossEstado.SessionId == mySession then
                BossEstado.Morto      = true
                BossEstado.ChegouTick = nil
            end
        end))
    end

    if LP.Character then
        conectarHum(LP.Character:FindFirstChildOfClass("Humanoid"))
    end

    insert(BossEstado.Conexoes, LP.CharacterAdded:Connect(function(newChar)
        if BossEstado.SessionId ~= mySession then return end
        BossEstado.Morto      = false
        BossEstado.ChegouTick = nil
        local newHum = newChar:WaitForChild("Humanoid", 5)
        if BossEstado.Ativo and BossEstado.SessionId == mySession then
            conectarHum(newHum)
        end
    end))

    insert(BossEstado.Conexoes, Workspace:GetAttributeChangedSignal("Dimension_ID"):Connect(function()
        if BossEstado.SessionId == mySession and not EstaNaD23() then
            DesligarAutoBoss()
        end
    end))

    insert(BossEstado.Conexoes, RunService.Stepped:Connect(function()
        if BossEstado.Ativo and BossEstado.SessionId == mySession and not BossEstado.Morto and LP.Character then
            AplicarNoclipBoss(LP.Character)
        end
    end))

    local ultimoAtk = -999
    insert(BossEstado.Conexoes, RunService.Heartbeat:Connect(function(dt)
        if not BossEstado.Ativo or BossEstado.SessionId ~= mySession then return end
        if not EstaNaD23() then
            DesligarAutoBoss()
            return
        end
        if CuraEstado.EmCura or CuraEstado.Finalizando or EmTransicaoMorph() then return end

        local char   = LP.Character
        local myRoot = char and char:FindFirstChild("HumanoidRootPart")
        local myHum  = char and char:FindFirstChildOfClass("Humanoid")
        if myHum and myHum ~= BossEstado.HumAtual then
            conectarHum(myHum)
        end
        if not BossPersonagemVivo(char, myRoot, myHum) then return end

        AplicarTravaFisicaBoss(myRoot, myHum, true)

        local bossInst, bossHum, bossRoot, bossNome = BuscarBossSelecionadoVivo()
        if bossInst and bossHum and bossRoot then
            BossEstado.ChegouTick = nil
            local alvoPos = bossRoot.Position
            BossEstado.UltimoAlvo = { Name = bossNome, Pos = alvoPos }
            OrbitaEstado.AlvoRoot = bossRoot
            OrbitaEstado.AlvoHum  = bossHum

            local dist = (myRoot.Position - alvoPos).Magnitude
            if dist > (BossConfig.RaioOrbita + 8) then
                MoverSuaveBoss(myRoot, alvoPos + Vector3.new(0, BossConfig.AlturaOrbita, 0), dt)
            else
                BossEstado.Angulo = (BossEstado.Angulo + (BossConfig.VelOrbita * math.min(dt, 0.05))) % TAU
                local orbPos = Vector3.new(
                    alvoPos.X + cos(BossEstado.Angulo) * BossConfig.RaioOrbita,
                    alvoPos.Y + BossConfig.AlturaOrbita,
                    alvoPos.Z + sin(BossEstado.Angulo) * BossConfig.RaioOrbita
                )
                myRoot.CFrame = CFrame.lookAt(orbPos, alvoPos)

                local agora = clock()
                if (agora - ultimoAtk) >= Config.IntervaloLoop then
                    ultimoAtk = agora
                    if Estado.Teclas.M1 and dist <= Config.AlcanceM1 then
                        local remote, isFunc = ObterRemoteSoco()
                        if remote then
                            local comboAtual  = Estado.ComboAtual
                            Estado.ComboAtual = (comboAtual % 4) + 1
                            spawn(function()
                                if not BossEstado.Ativo or not BossPersonagemVivo(char, myRoot, myHum) then return end
                                pcall_(function()
                                    if isFunc then
                                        remote:InvokeServer(comboAtual, bossInst)
                                    else
                                        remote:FireServer(comboAtual, bossInst)
                                    end
                                end)
                            end)
                        end
                    end

                    local pg, hud, attacks = ObterGuiEHud()
                    if hud and FecharSeletorJuryrigg(pg, hud, false) then
                        InvocarMinigunJuryrigg(hud)
                    end
                    if hud and attacks and dist <= Config.AlcanceSkill then
                        for i = 1, #OrdemTeclas do
                            local tecla = OrdemTeclas[i]
                            if Estado.Teclas[tecla] then
                                AcionarSlotTecla(hud, attacks, tecla)
                            end
                        end
                    end
                end
            end
            return
        end

        OrbitaEstado.AlvoRoot = nil
        OrbitaEstado.AlvoHum  = nil

        -- Retorno pos-morte ao ultimo boss atacado
        if BossEstado.UltimoAlvo and BossEstado.Selecionados[NormalizarTexto(BossEstado.UltimoAlvo.Name)] then
            local dest = BossEstado.UltimoAlvo.Pos + Vector3.new(0, 12, 0)
            if (myRoot.Position - dest).Magnitude > 25 then
                BossEstado.ChegouTick = nil
                MoverSuaveBoss(myRoot, dest, dt)
            else
                if not BossEstado.ChegouTick then BossEstado.ChegouTick = clock() end
                myRoot.CFrame = CFrame.new(dest) * (myRoot.CFrame - myRoot.CFrame.Position)
                if (clock() - BossEstado.ChegouTick) >= BossConfig.TempoEspera then
                    BossEstado.ChegouTick = nil
                    BossEstado.UltimoAlvo = nil
                end
            end
            return
        end

        -- Patrulha dos spawns selecionados
        local patrulha = ObterPatrulhaBoss()
        if #patrulha == 0 then return end
        if BossEstado.IndicePatrulha > #patrulha then
            BossEstado.IndicePatrulha = 1
        end
        local alvoSpawn = patrulha[BossEstado.IndicePatrulha]
        local dest      = alvoSpawn.Pos + Vector3.new(0, 12, 0)
        if (myRoot.Position - dest).Magnitude > 25 then
            BossEstado.ChegouTick = nil
            MoverSuaveBoss(myRoot, dest, dt)
        else
            if not BossEstado.ChegouTick then BossEstado.ChegouTick = clock() end
            myRoot.CFrame = CFrame.new(dest) * (myRoot.CFrame - myRoot.CFrame.Position)
            if (clock() - BossEstado.ChegouTick) >= BossConfig.TempoEspera then
                BossEstado.ChegouTick     = nil
                BossEstado.IndicePatrulha = (BossEstado.IndicePatrulha % #patrulha) + 1
            end
        end
    end))
end

-- - - - - - - - - - - - - - - - - - - - - - - - - - -
-- [11] API PUBLICA & INICIALIZACAO
-- - - - - - - - - - - - - - - - - - - - - - - - - - -

-- Controles de teclas & orbita
function AstraEngine.AtualizarTecla(tecla, estado, teclas)
    AplicarTabelaTeclas(teclas)
    if type_(tecla) == "string" and Estado.Teclas[tecla] ~= nil then
        Estado.Teclas[tecla] = (estado == true)
    end
end

function AstraEngine.AtualizarOrbita(orbita)
    AplicarParametrosOrbita(orbita)
end

function AstraEngine.ConfigurarOrbita(raio, altura, velocidade)
    AplicarParametrosOrbita(raio, altura, velocidade)
end

function AstraEngine.DefinirDistanciaOrbita(valor)
    AplicarParametrosOrbita(valor, nil, nil)
end

function AstraEngine.DefinirAlturaOrbita(valor)
    AplicarParametrosOrbita(nil, valor, nil)
end

function AstraEngine.DefinirVelocidadeOrbita(valor)
    AplicarParametrosOrbita(nil, nil, valor)
end

-- Controles do Auto Raid, Auto Cura, Auto Boss & VFX
function AstraEngine.DefinirAlienRaid(nomeAlien)
    if type_(nomeAlien) == "string" and nomeAlien ~= "" then
        Config.AlienRaid       = nomeAlien
        Estado.FalhasMorphRaid = 0
        if Estado.Ativo
            and not Estado.EmRespawn
            and not CuraEstado.EmCura
            and not CuraEstado.Finalizando
            and not MesmoAlien(CuraEstado.AlienAtual, nomeAlien) then
            Estado.UltimoMorphRaidTick = clock()
            spawn(TransformarAlienCura, nomeAlien)
        end
    else
        Config.AlienRaid       = ""
        Estado.FalhasMorphRaid = 0
        if not CuraEstado.EmCura
            and not CuraEstado.Finalizando
            and CuraEstado.AlienAtual
            and CuraEstado.AlienAtual ~= "" then
            spawn(DestransformarAlienCura)
        end
    end
end

function AstraEngine.AutoRaid(ativo, teclas, raioOuOrbita, altura, velocidade)
    AplicarTabelaTeclas(teclas)
    AplicarParametrosOrbita(raioOuOrbita, altura, velocidade)
    if ativo then
        LigarMotor()
    else
        DesligarMotor()
    end
end

function AstraEngine.AtualizarCura(cfg)
    AplicarParametrosCura(cfg)
end

function AstraEngine.AutoCura(ativo, cfg)
    AplicarParametrosCura(cfg)
    if ativo then
        LigarAutoCura()
    else
        DesligarAutoCura()
    end
end

function AstraEngine.AutoBoss(ativo, selecionados, velocidade)
    if type_(selecionados) == "table" then
        for nome, val in pairs_(selecionados) do
            BossEstado.Selecionados[NormalizarTexto(nome)] = (val == true)
        end
    end
    if type_(velocidade) == "number" then
        BossConfig.Velocidade = clamp(velocidade, BossConfig.VelMin, BossConfig.VelMax)
    end
    if ativo then
        LigarAutoBoss()
    else
        DesligarAutoBoss()
    end
end

function AstraEngine.DefinirBossSelecionado(nome, ativo)
    if type_(nome) == "string" then
        BossEstado.Selecionados[NormalizarTexto(nome)] = (ativo == true)
    end
end

function AstraEngine.DefinirVelocidadeBoss(valor)
    if type_(valor) == "number" then
        BossConfig.Velocidade = clamp(valor, BossConfig.VelMin, BossConfig.VelMax)
    end
end

function AstraEngine.ListarBosses()
    local nomes = {}
    for i = 1, #BossEstado.Lista do
        insert(nomes, BossEstado.Lista[i].Name)
    end
    return nomes
end

function AstraEngine.VFX(ativo)
    if ativo then
        AtivarVFX()
    else
        DesativarVFX()
    end
end

-- Parada global (usada ao recarregar o script)
Env.AstraMotorStop = function()
    DesligarMotor()
    DesligarAutoBoss()
    CuraConfig.Ativo       = false
    CuraEstado.LoopSession = CuraEstado.LoopSession + 1
    ResetarCicloCura(true)
    PararTrackerAlien()
    VfxEstado.Ativo        = false
    VfxEstado.SessionId    = VfxEstado.SessionId + 1
    DesconectarVfxListeners()
end

-- Inicializacao
pcall_(ConfigurarHookRemotes)
pcall_(IniciarTrackerAlien)
spawn(function()
    PrepararCacheModulos()
    ObterRemoteSoco()
    ObterGuiEHud()
end)

if AstraEngine._AlienRaidPendente ~= nil then
    AstraEngine.DefinirAlienRaid(AstraEngine._AlienRaidPendente)
end

if AstraEngine._OrbitaPendente then
    AplicarParametrosOrbita(AstraEngine._OrbitaPendente)
end

if AstraEngine._Pendente then
    local pend = AstraEngine._Pendente
    AstraEngine.AutoRaid(pend.ativo, pend.teclas, pend.orbita or pend.raio, pend.altura, pend.velocidade)
end

if AstraEngine._CuraPendente then
    local cp = AstraEngine._CuraPendente
    AstraEngine.AutoCura(cp.ativo, cp.cfg)
end

if AstraEngine._VfxPendente ~= nil then
    if AstraEngine._VfxPendente then
        AtivarVFX()
    else
        DesativarVFX()
    end
elseif Env.AstraVfxAtivo then
    AtivarVFX()
end

print("[ASTRA ENGINE] Motor Omni X v0.2 + Órbita + Auto Cura + Auto Boss D23 + VFX v0.1 carregado com sucesso!")
