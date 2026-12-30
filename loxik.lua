-- RAGE-скрипт для Roblox: Aimbot (включая Sticky target и FOV circle) + Auto Shoot (Triggerbot) + Watermark (neverlose + ник + FPS) + Spinbot (крутилка: модель крутится и смотрит вверх, камера управляется мышкой) + Speed + Auto Bhop (с разгоном) + Jump Power + Infinite Jump + Fly + Noclip + ESP + Skeleton ESP + Third Person + Fullbright / No Fog + Ambience (время суток, небо, туман, дождь и снег) + Low texture + Teleport + Click Teleport (по камере) + Hitmarker (крестик, вспышка и звуки Bubble/Neverlose/Skeet) + экран загрузки (лоадер) с кнопкой INJECT
-- Клиентский скрипт для Xeno и похожих экзекуторов.
-- Меню в стиле Neverlose: Delete | Aimbot: E | ESP: RightShift | Third Person: V | Click Teleport: T | Panic: F8
-- При запуске все функции выключены; лоадер ждёт нажатия INJECT и только потом запускает загрузку.
-- У каждой функции (переключателя) есть своя кнопка бинда прямо в строке; клавиши меняются и в разделе Keybinds.
-- Panic Key (по умолчанию F8) одной клавишей выключает все функции и скрывает меню/ESP/watermark; бинд меняется в Keybinds.
-- Хоткеи (включая Menu и Panic) не срабатывают, пока фокус в текстовом поле/чате.
-- Aimbot и ESP работают только по видимым противникам (проверка стен лучом), когда включён Visible only.

local CONFIG = {
    MenuKey        = Enum.KeyCode.Delete,
    EspToggleKey   = Enum.KeyCode.RightShift,
    AimbotKey      = Enum.KeyCode.E,
    ThirdPersonKey = Enum.KeyCode.V,
    ClickTeleportKey = Enum.KeyCode.T,
    PanicKey       = Enum.KeyCode.F8,

    -- При запуске/инжекте все функции выключены: пользователь включает нужное сам.
    AimbotEnabled     = false,
    SpinEnabled       = false,
    AutoBhopEnabled   = false,
    SpeedEnabled      = false,
    ESPEnabled        = false,
    ThirdPersonEnabled = false,
    FullbrightEnabled  = false,     -- Fullbright / No Fog: убирает тьму и туман (с восстановлением)
    LowTextureEnabled  = false,     -- упрощение материалов/текстур для FPS (клиентски, с восстановлением)
    FlyEnabled         = false,     -- Fly: полёт по WASD + Space/Ctrl относительно камеры
    FlySpeed           = 60,        -- скорость полёта (10-200 studs/сек)
    NoclipEnabled      = false,     -- Noclip: проход сквозь стены (CanCollide=false у частей персонажа)
    AmbienceEnabled    = false,     -- Ambience: смена освещения, неба, тумана, дождя и снега
    AmbienceTime       = "Day",     -- "Day" / "Sunset" / "Night"
    AmbienceWeather    = "Clear",   -- "Clear" / "Rain" / "Snow"
    AmbienceFog        = 35,        -- плотность тумана 0-100

    TargetMode   = "Head",      -- "Head" или "Body" (куда целится Aimbot)
    StickyTarget = false,       -- держать прицел на голове одной цели, пока она видима и жива
    AimFOV       = 180,         -- радиус Aimbot в пикселях от центра экрана
    AimSpeed     = 22,          -- скорость наведения (1-40)
    AutoShootEnabled = false,   -- Triggerbot: стрелять, когда прицел на враге (хитбокс/скин)
    TriggerDelayMs   = 100,     -- задержка триггера в мс (0-1000): больше = реже выстрелы, меньше = чаще
    SpinSpeed    = 360,         -- скорость крутилки в градусах в секунду (0-1440)
    SpinLookUp   = 35,          -- наклон головы модели вверх в градусах (0-80); камера остаётся свободной
    BhopGain     = 2,           -- прибавка к скорости за каждый прыжок (1-10)
    BhopMaxSpeed = 60,          -- максимальная скорость разгона (20-100)
    SpeedValue   = 40,          -- скорость функции Speed (16-200)
    JumpPowerEnabled   = false, -- высокий прыжок (Jump Power)
    JumpPowerValue     = 150,   -- сила прыжка (50-500)
    InfiniteJumpEnabled = false, -- бесконечный прыжок в воздухе

    HitmarkerEnabled   = false,  -- Hitmarker: крестик/вспышка при попадании
    HitmarkerCrosshair = "X",    -- "X" / "Cross" / "Diamond" / "Circle" / "None"
    HitmarkerFlash     = "Burst", -- "Burst" / "Soft" / "Ring" / "None"
    HitmarkerSound     = "Bubble", -- "None" / "Bubble" / "Neverlose" / "Skeet"

    ShowBox      = false,
    ShowNames    = false,
    ShowDistance = false,
    ShowHealth   = false,
    ShowTracer   = false,
    ShowSkeleton = false,       -- Skeleton ESP: кости/линии скелета через стены
    TeamCheck    = false,       -- не трогать и не показывать союзников по команде
    WallCheck    = false,       -- Aimbot только по видимым целям (не через стены)
    MaxDistance  = 0,           -- 0 = без ограничения дистанции
    ShowAimFov   = false,       -- показывать FOV circle аимбота (радиус = Aim FOV)
    RainbowColor = "Rainbow",   -- цвет rainbow-обводки окна и FOV-круга: Rainbow / Red / Orange / Gold / Green / Cyan / Blue / Purple / Pink
    ShowToasts   = true,        -- Toast-уведомления при включении/выключении модулей (включены по умолчанию)

    BoxColor     = Color3.fromRGB(255, 70, 100),
    TeamColor    = Color3.fromRGB(80, 220, 120),
    TracerColor  = Color3.fromRGB(255, 70, 100),
    TextColor    = Color3.fromRGB(255, 255, 255),
}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")

local localPlayer = Players.LocalPlayer
if not localPlayer then
    return
end

-- ===================== RUNTIME-ЗАЩИТА =====================
-- Скрипт не должен «умирать» из-за разовой ошибки в колбэке или плохого dt:
-- 1) все игровые колбэки выполняются через pcall (ошибка не рвёт соединение);
-- 2) NaN/Inf/отрицательный dt превращается в 0, иначе аккумуляторы ESP/аимбота
--    навсегда застревают в NaN и функции молча перестают работать;
-- 3) потерянные родители ScreenGui возвращаются на место, а привязки
--    BindToRenderStep (аимбот/спинбот) перепривязываются сторожевым таймером.

XenoRageRuntime = {
    errors = 0,
    lastError = nil,
    guis = {},
    aimbotFrameCount = 0,
    spinFrameCount = 0,
}

function XenoRageRuntime.recordError(source, err)
    XenoRageRuntime.errors = XenoRageRuntime.errors + 1
    XenoRageRuntime.lastError = tostring(source or "callback") .. ": " .. tostring(err)
end

function XenoRageRuntime.safe(fn)
    if type(fn) ~= "function" then
        return fn
    end
    return function(...)
        local ok, err = pcall(fn, ...)
        if not ok then
            XenoRageRuntime.recordError("callback", err)
        end
    end
end

function XenoRageRuntime.cleanDelta(dt)
    local n = tonumber(dt)
    if not n then
        return 0
    end
    -- NaN не равен самому себе; бесконечность ломает оператор % в аккумуляторах.
    if n ~= n or n == math.huge or n == -math.huge then
        return 0
    end
    if n < 0 then
        return 0
    end
    return n
end

function XenoRageRuntime.trackGui(gui, parent)
    if not gui then
        return
    end
    local list = XenoRageRuntime.guis
    for i = 1, #list do
        if list[i].gui == gui then
            list[i].parent = parent
            return
        end
    end
    list[#list + 1] = { gui = gui, parent = parent }
end

function XenoRageRuntime.fallbackGuiParent()
    local parent = nil
    pcall(function()
        if type(gethui) == "function" then
            parent = gethui()
        end
    end)
    if parent then
        return parent
    end
    pcall(function()
        parent = game:GetService("CoreGui")
    end)
    if parent then
        return parent
    end
    pcall(function()
        parent = localPlayer:FindFirstChild("PlayerGui")
    end)
    return parent
end

function XenoRageRuntime.repairGuis()
    local list = XenoRageRuntime.guis
    for i = 1, #list do
        local entry = list[i]
        local gui = entry.gui
        if gui and gui.Parent == nil then
            local parent = entry.parent
            if not parent or parent.Parent == nil then
                parent = XenoRageRuntime.fallbackGuiParent()
            end
            if parent then
                local ok = pcall(function()
                    gui.Parent = parent
                end)
                if ok then
                    entry.parent = parent
                end
            end
        end
    end
end

function XenoRageRuntime.getErrorCount()
    return XenoRageRuntime.errors
end

function XenoRageRuntime.getLastError()
    return XenoRageRuntime.lastError
end

local aimbotEnabled = CONFIG.AimbotEnabled
local spinEnabled = CONFIG.SpinEnabled
local autoBhopEnabled = CONFIG.AutoBhopEnabled
local speedEnabled = CONFIG.SpeedEnabled
local espEnabled = CONFIG.ESPEnabled
local thirdPersonEnabled = CONFIG.ThirdPersonEnabled
local targetMode = CONFIG.TargetMode
local stickyTargetEnabled = CONFIG.StickyTarget
local stickyTargetPlayer = nil
local aimFov = CONFIG.AimFOV
local aimSpeed = CONFIG.AimSpeed
local spinSpeed = CONFIG.SpinSpeed
local spinLookUp = CONFIG.SpinLookUp
local bhopGain = CONFIG.BhopGain
local bhopMaxSpeed = CONFIG.BhopMaxSpeed
local speedValue = CONFIG.SpeedValue

-- ===================== KEYBINDS =====================

local KEYBIND_TITLES = {
    menu = "Menu",
    aimbot = "Aimbot",
    esp = "ESP",
    thirdPerson = "Third Person",
    clickTeleport = "Click Teleport",
    showFov = "Show FOV",
    stickyTarget = "Sticky target",
    visibleOnly = "Visible only",
    teamCheck = "Team check",
    autoShoot = "Auto Shoot",
    spinbot = "Spinbot",
    autoBhop = "Auto Bhop",
    jumpPower = "Jump Power",
    infiniteJump = "Infinite Jump",
    speed = "Speed",
    box = "Box",
    names = "Names",
    distance = "Distance",
    health = "Health",
    tracer = "Tracer",
    lowTexture = "Low texture",
    fullbright = "Fullbright / No Fog",
    fly = "Fly",
    noclip = "Noclip",
    skeleton = "Skeleton ESP",
    ambience = "Ambience",
    hitmarker = "Hitmarker",
    panic = "Panic Key",
}

local function keyBinding(keyCode)
    return { kind = "key", code = keyCode }
end

local function mouseBinding(inputType)
    return { kind = "mouse", inputType = inputType }
end

local keybinds = {
    menu = keyBinding(CONFIG.MenuKey),
    aimbot = keyBinding(CONFIG.AimbotKey),
    esp = keyBinding(CONFIG.EspToggleKey),
    thirdPerson = keyBinding(CONFIG.ThirdPersonKey),
    clickTeleport = keyBinding(CONFIG.ClickTeleportKey),
    panic = keyBinding(CONFIG.PanicKey),
}

local keybindCapture = nil

local function enumEquals(a, b)
    if a == b then
        return true
    end
    return a ~= nil and b ~= nil and a.Name ~= nil and a.Name == b.Name
end

local function bindingsEqual(a, b)
    if not a or not b or a.kind ~= b.kind then
        return false
    end
    if a.kind == "mouse" then
        return enumEquals(a.inputType, b.inputType)
    end
    return enumEquals(a.code, b.code)
end

local function bindingMatches(binding, input)
    if not binding or not input then
        return false
    end
    if binding.kind == "mouse" then
        return enumEquals(input.UserInputType, binding.inputType)
    end
    return enumEquals(input.KeyCode, binding.code)
end

local function bindingFromInput(input)
    if not input then
        return nil
    end
    local uit = input.UserInputType
    if uit == Enum.UserInputType.MouseButton1
        or uit == Enum.UserInputType.MouseButton2
        or uit == Enum.UserInputType.MouseButton3 then
        return mouseBinding(uit)
    end
    if input.KeyCode ~= nil and input.KeyCode ~= Enum.KeyCode.Unknown then
        return keyBinding(input.KeyCode)
    end
    return nil
end

local KEY_ALIASES = {
    LeftShift = "Left Shift",
    RightShift = "Right Shift",
    LeftControl = "Left Ctrl",
    RightControl = "Right Ctrl",
    LeftAlt = "Left Alt",
    RightAlt = "Right Alt",
    Escape = "Esc",
    Return = "Enter",
}

local function bindingLabel(binding)
    if not binding then
        return "None"
    end
    if binding.kind == "mouse" then
        if enumEquals(binding.inputType, Enum.UserInputType.MouseButton1) then
            return "Mouse 1"
        elseif enumEquals(binding.inputType, Enum.UserInputType.MouseButton2) then
            return "Mouse 2"
        elseif enumEquals(binding.inputType, Enum.UserInputType.MouseButton3) then
            return "Mouse 3"
        end
        return "Mouse"
    end
    local name = binding.code and binding.code.Name or "Key"
    return KEY_ALIASES[name] or name
end

-- ===================== THIRD PERSON =====================

local originalCameraMode = localPlayer.CameraMode
local originalMinZoom = localPlayer.CameraMinZoomDistance
local originalMaxZoom = localPlayer.CameraMaxZoomDistance
local THIRD_PERSON_MIN_ZOOM = 8
local THIRD_PERSON_MAX_ZOOM = 20

local function applyThirdPerson()
    if not thirdPersonEnabled then
        return
    end
    pcall(function()
        if localPlayer.CameraMode ~= Enum.CameraMode.Classic then
            localPlayer.CameraMode = Enum.CameraMode.Classic
        end
        if localPlayer.CameraMaxZoomDistance < THIRD_PERSON_MAX_ZOOM then
            localPlayer.CameraMaxZoomDistance = THIRD_PERSON_MAX_ZOOM
        end
        if localPlayer.CameraMinZoomDistance < THIRD_PERSON_MIN_ZOOM then
            localPlayer.CameraMinZoomDistance = THIRD_PERSON_MIN_ZOOM
        end
    end)
end

local function restoreThirdPersonCamera()
    pcall(function()
        -- Сначала уменьшаем минимальный зум, иначе максимум нельзя вернуть меньше текущего минимума.
        localPlayer.CameraMinZoomDistance = originalMinZoom
        localPlayer.CameraMaxZoomDistance = originalMaxZoom
        localPlayer.CameraMode = originalCameraMode
    end)
end

if thirdPersonEnabled then
    applyThirdPerson()
end

localPlayer.CharacterAdded:Connect(XenoRageRuntime.safe(function()
    if thirdPersonEnabled then
        task.wait(0.1)
        applyThirdPerson()
    end
end))

-- ===================== GUI PARENT =====================

local function createScreenGui(name, displayOrder)
    local gui = Instance.new("ScreenGui")
    gui.Name = name
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = displayOrder
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

    local customParent
    pcall(function()
        if type(gethui) == "function" then
            customParent = gethui()
        end
    end)

    local placed = false
    if customParent then
        placed = pcall(function()
            gui.Parent = customParent
        end)
    end
    if not placed or not gui.Parent then
        placed = pcall(function()
            gui.Parent = game:GetService("CoreGui")
        end)
    end
    if not placed or not gui.Parent then
        gui.Parent = localPlayer:WaitForChild("PlayerGui")
    end
    XenoRageRuntime.trackGui(gui, gui.Parent)
    return gui
end

local screenGui = createScreenGui("XenoRage_ESP", 1000)
local menuGui = createScreenGui("XenoRage_Menu", 2000)
menuGui.Enabled = false

-- ===================== ESP =====================

local objects = {}

local function healthColor(pct)
    if pct > 0.5 then
        return Color3.fromRGB(80, 220, 120)
    elseif pct > 0.25 then
        return Color3.fromRGB(255, 200, 60)
    end
    return Color3.fromRGB(255, 80, 80)
end

local function createESP(player)
    local obj = {}

    local tracer = Instance.new("Frame")
    tracer.Name = "Tracer"
    tracer.AnchorPoint = Vector2.new(0.5, 0.5)
    tracer.BackgroundColor3 = CONFIG.TracerColor
    tracer.BackgroundTransparency = 0.25
    tracer.BorderSizePixel = 0
    tracer.Visible = false
    tracer.Parent = screenGui
    obj.tracer = tracer

    local healthBg = Instance.new("Frame")
    healthBg.Name = "HealthBg"
    healthBg.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    healthBg.BackgroundTransparency = 0.35
    healthBg.BorderSizePixel = 0
    healthBg.Visible = false
    healthBg.Parent = screenGui
    obj.healthBg = healthBg

    local healthFill = Instance.new("Frame")
    healthFill.Name = "HealthFill"
    healthFill.AnchorPoint = Vector2.new(0, 1)
    healthFill.BackgroundColor3 = Color3.fromRGB(80, 220, 120)
    healthFill.BorderSizePixel = 0
    healthFill.Visible = false
    healthFill.Parent = screenGui
    obj.healthFill = healthFill

    local box = Instance.new("Frame")
    box.Name = "Box"
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 0
    box.Visible = false
    box.Parent = screenGui
    obj.box = box
    local stroke = Instance.new("UIStroke")
    stroke.Color = CONFIG.BoxColor
    stroke.Thickness = 1.5
    stroke.Transparency = 0.1
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Parent = box
    obj.stroke = stroke

    local nameLabel = Instance.new("TextLabel")
    nameLabel.Name = "Name"
    nameLabel.AnchorPoint = Vector2.new(0.5, 1)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextSize = 14
    nameLabel.TextColor3 = CONFIG.TextColor
    nameLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    nameLabel.TextStrokeTransparency = 0.3
    nameLabel.Text = player.DisplayName
    nameLabel.Visible = false
    nameLabel.Parent = screenGui
    obj.nameLabel = nameLabel

    local distLabel = Instance.new("TextLabel")
    distLabel.Name = "Distance"
    distLabel.AnchorPoint = Vector2.new(0.5, 0)
    distLabel.BackgroundTransparency = 1
    distLabel.Font = Enum.Font.Gotham
    distLabel.TextSize = 13
    distLabel.TextColor3 = CONFIG.TextColor
    distLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    distLabel.TextStrokeTransparency = 0.3
    distLabel.Text = ""
    distLabel.Visible = false
    distLabel.Parent = screenGui
    obj.distLabel = distLabel

    -- Skeleton ESP: линии между частями тела (R6 + R15). Каждая линия — тонкий Frame,
    -- который поворачивается по направлению между экранными точками двух костей.
    local skeletonBones = {
        { "Head", "UpperTorso" },
        { "UpperTorso", "LowerTorso" },
        { "UpperTorso", "LeftUpperArm" },
        { "LeftUpperArm", "LeftLowerArm" },
        { "LeftLowerArm", "LeftHand" },
        { "UpperTorso", "RightUpperArm" },
        { "RightUpperArm", "RightLowerArm" },
        { "RightLowerArm", "RightHand" },
        { "LowerTorso", "LeftUpperLeg" },
        { "LeftUpperLeg", "LeftLowerLeg" },
        { "LeftLowerLeg", "LeftFoot" },
        { "LowerTorso", "RightUpperLeg" },
        { "RightUpperLeg", "RightLowerLeg" },
        { "RightLowerLeg", "RightFoot" },
        { "Head", "Torso" },
        { "Torso", "Left Arm" },
        { "Torso", "Right Arm" },
        { "Torso", "Left Leg" },
        { "Torso", "Right Leg" },
    }
    local skeletonFrames = {}
    for i = 1, #skeletonBones do
        local bone = skeletonBones[i]
        local line = Instance.new("Frame")
        line.Name = "SkeletonBone"
        line.AnchorPoint = Vector2.new(0.5, 0.5)
        line.BackgroundColor3 = CONFIG.BoxColor
        line.BackgroundTransparency = 0
        line.BorderSizePixel = 0
        line.Visible = false
        line.Parent = screenGui
        skeletonFrames[i] = { frame = line, a = bone[1], b = bone[2] }
    end
    obj.skeletonFrames = skeletonFrames

    local skeletonPartNames = {
        "Head", "UpperTorso", "LowerTorso", "Torso",
        "LeftUpperArm", "LeftLowerArm", "LeftHand",
        "RightUpperArm", "RightLowerArm", "RightHand",
        "LeftUpperLeg", "LeftLowerLeg", "LeftFoot",
        "RightUpperLeg", "RightLowerLeg", "RightFoot",
        "Left Arm", "Right Arm", "Left Leg", "Right Leg",
    }
    local skeletonPartsCache = nil

    obj.updateSkeleton = function(character, camera, color, shown)
        if not shown or not character or not camera or CONFIG.ShowSkeleton ~= true then
            for i = 1, #skeletonFrames do
                local frame = skeletonFrames[i].frame
                if frame.Visible then
                    frame.Visible = false
                end
            end
            return
        end

        local parts
        if skeletonPartsCache and skeletonPartsCache.character == character then
            parts = skeletonPartsCache.parts
        else
            parts = {}
            for i = 1, #skeletonPartNames do
                local partName = skeletonPartNames[i]
                local part = character:FindFirstChild(partName, true)
                if part then
                    parts[partName] = part
                end
            end
            skeletonPartsCache = { character = character, parts = parts }
        end

        for i = 1, #skeletonFrames do
            local item = skeletonFrames[i]
            local frame = item.frame
            local partA = parts[item.a]
            local partB = parts[item.b]
            local visible = false
            if partA and partB and partA.Parent and partB.Parent then
                local screenA = camera:WorldToViewportPoint(partA.Position)
                local screenB = camera:WorldToViewportPoint(partB.Position)
                if screenA.Z > 0 and screenB.Z > 0 then
                    local dx = screenB.X - screenA.X
                    local dy = screenB.Y - screenA.Y
                    local length = math.sqrt(dx * dx + dy * dy)
                    if length >= 1 then
                        frame.Position = UDim2.fromOffset((screenA.X + screenB.X) * 0.5, (screenA.Y + screenB.Y) * 0.5)
                        frame.Size = UDim2.fromOffset(length, 2)
                        frame.Rotation = math.deg(math.atan2(dy, dx))
                        frame.BackgroundColor3 = color
                        visible = true
                    end
                end
            end
            if frame.Visible ~= visible then
                frame.Visible = visible
            end
        end
    end

    return obj
end

local function setVisibleUnsafe(obj, visible)
    if not obj then
        return
    end
    local shown = visible == true
    local boxVisible = shown and CONFIG.ShowBox == true
    local nameVisible = shown and CONFIG.ShowNames == true
    local distVisible = shown and CONFIG.ShowDistance == true
    local healthVisible = shown and CONFIG.ShowHealth == true
    local tracerVisible = shown and CONFIG.ShowTracer == true
    local skeletonVisible = shown and CONFIG.ShowSkeleton == true
    if obj.box and obj.box.Visible ~= boxVisible then obj.box.Visible = boxVisible end
    if obj.nameLabel and obj.nameLabel.Visible ~= nameVisible then obj.nameLabel.Visible = nameVisible end
    if obj.distLabel and obj.distLabel.Visible ~= distVisible then obj.distLabel.Visible = distVisible end
    if obj.healthBg and obj.healthBg.Visible ~= healthVisible then obj.healthBg.Visible = healthVisible end
    if obj.healthFill and obj.healthFill.Visible ~= healthVisible then obj.healthFill.Visible = healthVisible end
    if obj.tracer and obj.tracer.Visible ~= tracerVisible then obj.tracer.Visible = tracerVisible end
    if not skeletonVisible and obj.skeletonFrames then
        for i = 1, #obj.skeletonFrames do
            local frame = obj.skeletonFrames[i].frame
            if frame and frame.Visible then
                frame.Visible = false
            end
        end
    end
end

-- Ошибка/уничтоженный объект ESP не должна ронять весь кадр: просто скрываем,
-- а repairESP в главном цикле пересоздаст повреждённые элементы.
local function setVisible(obj, visible)
    local ok = pcall(setVisibleUnsafe, obj, visible)
    return ok
end

local function isTeammate(player)
    return CONFIG.TeamCheck and localPlayer.Team ~= nil and player.Team == localPlayer.Team
end

local function updateESP(player, obj, camera, cameraPos, viewport, originX, originY)
    local cache = obj._cache
    if not cache then
        cache = { lastDistance = -1, lastPct = -1, lastName = nil, fillH = -1 }
        obj._cache = cache
    end

    local character = player.Character
    if not character or not character.Parent then
        cache.character = nil
        cache.humanoid = nil
        cache.rootPart = nil
        setVisible(obj, false)
        return
    end

    -- Кэшируем Humanoid и HumanoidRootPart: ищем их только при смене персонажа,
    -- а не каждый кадр для каждого игрока.
    local humanoid = cache.humanoid
    local rootPart = cache.rootPart
    if cache.character ~= character
        or not humanoid or humanoid.Parent ~= character
        or not rootPart or rootPart.Parent ~= character then
        humanoid = character:FindFirstChildOfClass("Humanoid")
        rootPart = character:FindFirstChild("HumanoidRootPart")
        cache.character = character
        cache.humanoid = humanoid
        cache.rootPart = rootPart
    end
    if not humanoid or not rootPart or humanoid.Health <= 0 then
        setVisible(obj, false)
        return
    end

    if isTeammate(player) then
        setVisible(obj, false)
        return
    end

    if not camera or not viewport then
        setVisible(obj, false)
        return
    end

    local rootPos = rootPart.Position
    local distance = (cameraPos - rootPos).Magnitude
    if CONFIG.MaxDistance > 0 and distance > CONFIG.MaxDistance then
        setVisible(obj, false)
        return
    end

    -- Сначала проверяем корень персонажа: если он за камерой, не тратим время на GetBoundingBox.
    local centerScreen = camera:WorldToViewportPoint(rootPos)
    if centerScreen.Z <= 0 then
        setVisible(obj, false)
        return
    end

    local ok, cf, size = pcall(character.GetBoundingBox, character)
    if not ok or not cf or not size then
        setVisible(obj, false)
        return
    end

    local halfHeight = size.Y * 0.5
    local cfPos = cf.Position
    local upVector = cf.UpVector
    local topWorld = cfPos + upVector * halfHeight
    local bottomWorld = cfPos - upVector * halfHeight
    local topScreen = camera:WorldToViewportPoint(topWorld)
    local bottomScreen = camera:WorldToViewportPoint(bottomWorld)

    if topScreen.Z <= 0 or bottomScreen.Z <= 0 then
        setVisible(obj, false)
        return
    end

    local yTop = math.min(topScreen.Y, bottomScreen.Y)
    local yBottom = math.max(topScreen.Y, bottomScreen.Y)
    local boxHeight = yBottom - yTop
    if boxHeight < 4 then
        setVisible(obj, false)
        return
    end

    local boxWidth = boxHeight * 0.55
    local centerX = centerScreen.X
    local x = centerX - boxWidth / 2
    if x + boxWidth < 0 or x > viewport.X or yBottom < 0 or yTop > viewport.Y then
        setVisible(obj, false)
        return
    end

    setVisible(obj, true)

    local color = CONFIG.BoxColor
    if localPlayer.Team ~= nil and player.Team == localPlayer.Team then
        color = CONFIG.TeamColor
    end
    if obj.updateSkeleton then
        obj.updateSkeleton(character, camera, color, CONFIG.ShowSkeleton == true)
    end

    local px = math.floor(x + 0.5)
    local py = math.floor(yTop + 0.5)
    local pw = math.max(1, math.floor(boxWidth + 0.5))
    local ph = math.max(1, math.floor(boxHeight + 0.5))
    local barX = px - 6

    -- Обновляем UI-свойства только при реальном изменении значений:
    -- лишние записи в GUI каждый тик тоже нагружают рендер Roblox.
    if cache.boxX ~= px or cache.boxY ~= py or cache.boxW ~= pw or cache.boxH ~= ph then
        cache.boxX = px
        cache.boxY = py
        cache.boxW = pw
        cache.boxH = ph
        obj.box.Position = UDim2.fromOffset(px, py)
        obj.box.Size = UDim2.fromOffset(pw, ph)
        obj.healthBg.Position = UDim2.fromOffset(barX, py)
        obj.healthBg.Size = UDim2.fromOffset(3, ph)
        obj.healthFill.Position = UDim2.fromOffset(barX, py + ph)
    end
    if cache.color ~= color then
        cache.color = color
        obj.stroke.Color = color
        obj.tracer.BackgroundColor3 = color
    end

    local maxHealth = math.max(humanoid.MaxHealth, 1)
    local pct = math.clamp(humanoid.Health / maxHealth, 0, 1)
    local fillH = math.max(0, math.floor(ph * pct))
    if cache.fillH ~= fillH then
        cache.fillH = fillH
        obj.healthFill.Size = UDim2.fromOffset(3, fillH)
    end
    if cache.lastPct ~= pct then
        cache.lastPct = pct
        obj.healthFill.BackgroundColor3 = healthColor(pct)
    end

    local centerXInt = math.floor(centerX)
    local nameY = py - 4
    if cache.nameX ~= centerXInt or cache.nameY ~= nameY then
        cache.nameX = centerXInt
        cache.nameY = nameY
        obj.nameLabel.Position = UDim2.fromOffset(centerXInt, nameY)
    end
    local displayName = player.DisplayName
    if cache.lastName ~= displayName then
        cache.lastName = displayName
        obj.nameLabel.Text = displayName
    end

    local distY = py + ph + 2
    if cache.distX ~= centerXInt or cache.distY ~= distY then
        cache.distX = centerXInt
        cache.distY = distY
        obj.distLabel.Position = UDim2.fromOffset(centerXInt, distY)
    end
    local distValue = math.floor(distance + 0.5)
    if cache.lastDistance ~= distValue then
        cache.lastDistance = distValue
        obj.distLabel.Text = string.format("%d studs", distValue)
    end

    local dx = centerX - originX
    local dy = yBottom - originY
    local length = math.sqrt(dx * dx + dy * dy)
    local tracerX = (originX + centerX) * 0.5
    local tracerY = (originY + yBottom) * 0.5
    if cache.tracerX ~= tracerX or cache.tracerY ~= tracerY then
        cache.tracerX = tracerX
        cache.tracerY = tracerY
        obj.tracer.Position = UDim2.fromOffset(tracerX, tracerY)
    end
    if cache.tracerLen ~= length then
        cache.tracerLen = length
        obj.tracer.Size = UDim2.fromOffset(math.max(1, length), 1)
    end
    local rotation = math.deg(math.atan2(dy, dx))
    if cache.tracerRot ~= rotation then
        cache.tracerRot = rotation
        obj.tracer.Rotation = rotation
    end
end

local function addPlayer(player)
    if player == localPlayer or objects[player] then
        return
    end
    objects[player] = createESP(player)
end

local function removePlayer(player)
    local obj = objects[player]
    if not obj then
        return
    end
    for _, element in pairs(obj) do
        if typeof(element) == "Instance" then
            pcall(function()
                element:Destroy()
            end)
        elseif element == obj.skeletonFrames and obj.skeletonFrames then
            for i = 1, #obj.skeletonFrames do
                local frame = obj.skeletonFrames[i].frame
                if frame then
                    pcall(function()
                        frame:Destroy()
                    end)
                end
            end
        end
    end
    objects[player] = nil
end

for _, player in ipairs(Players:GetPlayers()) do
    pcall(addPlayer, player)
end
Players.PlayerAdded:Connect(XenoRageRuntime.safe(addPlayer))
Players.PlayerRemoving:Connect(XenoRageRuntime.safe(removePlayer))

-- Самовосстановление ESP: если контейнер XenoRage_ESP потерял родителя или
-- был уничтожен, а также если у игрока пропали/уничтожились элементы, они
-- пересоздаются. Вызывается из главного RenderStepped и не даёт WH «ослепнуть».
function XenoRageRuntime.repairESP()
    local parent = XenoRageRuntime.fallbackGuiParent()
    local guiOk = screenGui ~= nil and screenGui.Parent ~= nil
    if not guiOk then
        if screenGui and parent then
            local attached = pcall(function()
                screenGui.Parent = parent
            end)
            if attached and screenGui.Parent ~= nil then
                guiOk = true
                XenoRageRuntime.trackGui(screenGui, parent)
            end
        end
    end
    if not guiOk then
        if not parent then
            return false
        end
        pcall(function()
            if screenGui then
                screenGui.Enabled = false
            end
        end)
        local ok, newGui = pcall(createScreenGui, "XenoRage_ESP", 1000)
        if not ok or not newGui then
            return false
        end
        screenGui = newGui
        XenoRageRuntime.trackGui(screenGui, screenGui.Parent)
        guiOk = screenGui.Parent ~= nil
    end
    pcall(function()
        screenGui.Enabled = true
    end)

    local function objectHealthy(obj)
        if not obj then
            return false
        end
        if not obj.box or obj.box.Parent ~= screenGui then return false end
        if not obj.nameLabel or obj.nameLabel.Parent ~= screenGui then return false end
        if not obj.distLabel or obj.distLabel.Parent ~= screenGui then return false end
        if not obj.healthBg or obj.healthBg.Parent ~= screenGui then return false end
        if not obj.healthFill or obj.healthFill.Parent ~= screenGui then return false end
        if not obj.tracer or obj.tracer.Parent ~= screenGui then return false end
        if not obj.stroke or obj.stroke.Parent ~= obj.box then return false end
        if type(obj.updateSkeleton) ~= "function" then return false end
        if not obj.skeletonFrames or #obj.skeletonFrames == 0 then return false end
        for i = 1, #obj.skeletonFrames do
            local frame = obj.skeletonFrames[i].frame
            if not frame or frame.Parent ~= screenGui then
                return false
            end
        end
        return true
    end

    local stale = {}
    for player, obj in pairs(objects) do
        if not player.Parent or not objectHealthy(obj) then
            stale[#stale + 1] = player
        end
    end
    for i = 1, #stale do
        pcall(removePlayer, stale[i])
    end
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= localPlayer and player.Parent ~= nil and not objects[player] then
            pcall(addPlayer, player)
        end
    end
    return guiOk
end

-- ===================== VISIBILITY + AIMBOT =====================
-- Оптимизация: поиск цели и проверка стен выполняются не каждый кадр, а 25 раз в секунду.
-- Сначала отбираются цели внутри FOV, затем луч проверяет только ближайших кандидатов.
-- Наведение камеры по уже найденной цели по-прежнему обновляется каждый кадр.

do
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true
pcall(function()
    rayParams.RespectCanCollide = true
end)

local rayIgnore = {}

local function isVisible(camera, character, position)
    if not CONFIG.WallCheck then
        return true
    end
    local origin = camera.CFrame.Position
    local direction = position - origin
    if direction.X * direction.X + direction.Y * direction.Y + direction.Z * direction.Z < 0.0001 then
        return true
    end
    local count = 0
    local localCharacter = localPlayer.Character
    if localCharacter then
        count = count + 1
        rayIgnore[count] = localCharacter
    end
    if character then
        count = count + 1
        rayIgnore[count] = character
    end
    if count < 1 then
        rayIgnore[1] = nil
    end
    if count < 2 then
        rayIgnore[2] = nil
    end
    rayParams.FilterDescendantsInstances = rayIgnore
    local okRay, result = pcall(Workspace.Raycast, Workspace, origin, direction, rayParams)
    if not okRay then
        -- Ошибка рейкаста не должна ломать весь кадр аимбота: считаем цель видимой до следующего скана.
        return true
    end
    return result == nil
end

local function getHeadAimPart(character)
    return character:FindFirstChild("Head")
        or character:FindFirstChild("HumanoidRootPart")
end

local function getAimPart(character)
    if targetMode == "Head" then
        return getHeadAimPart(character)
    end
    return character:FindFirstChild("UpperTorso")
        or character:FindFirstChild("Torso")
        or character:FindFirstChild("HumanoidRootPart")
        or character:FindFirstChild("Head")
end

-- Базовая проверка цели без луча видимости: игрок в игре, не союзник, персонаж жив,
-- в пределах MaxDistance.
local function getAimCandidate(player, camera, headOnly)
    if not player or player == localPlayer or player.Parent ~= Players or isTeammate(player) then
        return nil
    end
    local character = player.Character
    if not character or not character.Parent then
        return nil
    end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then
        return nil
    end
    local part = headOnly and getHeadAimPart(character) or getAimPart(character)
    if not part then
        return nil
    end
    local pos = part.Position
    if CONFIG.MaxDistance > 0 and (camera.CFrame.Position - pos).Magnitude > CONFIG.MaxDistance then
        return nil
    end
    return pos, part, character
end

-- Проверка уже выбранной цели (для Sticky target): с лучом видимости.
local function getValidAimPart(player, camera, headOnly)
    local pos, part, character = getAimCandidate(player, camera, headOnly)
    if not pos then
        return nil
    end
    if not isVisible(camera, character, pos) then
        return nil
    end
    return pos, part
end

local aimCandidates = {}
local aimCandidateCount = 0

local function clearAimCandidates()
    for i = 1, aimCandidateCount do
        local candidate = aimCandidates[i]
        if candidate then
            candidate.player = nil
            candidate.pos = nil
            candidate.part = nil
            candidate.character = nil
        end
    end
    aimCandidateCount = 0
end

-- Поиск цели по ближайшей к прицелу позиции в радиусе Aim FOV.
-- headOnly = true — принудительно только голова; false — по текущему Target mode.
local function findAimTarget(camera, headOnly)
    clearAimCandidates()

    local viewport = camera.ViewportSize
    local centerX = viewport.X * 0.5
    local centerY = viewport.Y * 0.5
    local fovSq = aimFov * aimFov
    local playersList = Players:GetPlayers()
    local count = 0

    for i = 1, #playersList do
        local player = playersList[i]
        local okCand, pos, part, character = pcall(getAimCandidate, player, camera, headOnly)
        if okCand and pos then
            local okScreen, screen = pcall(camera.WorldToViewportPoint, camera, pos)
            if okScreen and screen and screen.Z > 0 then
                local dx = screen.X - centerX
                local dy = screen.Y - centerY
                local dist2 = dx * dx + dy * dy
                if dist2 <= fovSq then
                    count = count + 1
                    local candidate = aimCandidates[count]
                    if not candidate then
                        candidate = {}
                        aimCandidates[count] = candidate
                    end
                    candidate.player = player
                    candidate.pos = pos
                    candidate.part = part
                    candidate.character = character
                    candidate.dist2 = dist2
                end
            end
        end
    end
    aimCandidateCount = count

    -- Сортировка вставками: кандидатов в FOV обычно мало, лишних таблиц не создаём.
    for i = 2, count do
        local item = aimCandidates[i]
        local j = i - 1
        while j >= 1 and aimCandidates[j].dist2 > item.dist2 do
            aimCandidates[j + 1] = aimCandidates[j]
            j = j - 1
        end
        aimCandidates[j + 1] = item
    end

    local wallCheck = CONFIG.WallCheck
    for i = 1, count do
        local candidate = aimCandidates[i]
        if not wallCheck or isVisible(camera, candidate.character, candidate.pos) then
            local bestPos = candidate.pos
            local bestPlayer = candidate.player
            local bestPart = candidate.part
            clearAimCandidates()
            return bestPos, bestPlayer, bestPart
        end
    end

    clearAimCandidates()
    return nil
end

-- Sticky target: уже захваченную цель держим, пока она жива, видима и в пределах
-- дистанции. FOV проверяется только при захвате, поэтому прицел не уходит с выбранной
-- части тела (голова или корпус — зависит от Target mode).
local function findStickyTarget(camera)
    if stickyTargetPlayer then
        local lockedPos, lockedPart = getValidAimPart(stickyTargetPlayer, camera, false)
        if lockedPos then
            return lockedPos, stickyTargetPlayer, lockedPart
        end
        stickyTargetPlayer = nil
    end

    local bestPos, bestPlayer, bestPart = findAimTarget(camera, false)
    if bestPlayer then
        stickyTargetPlayer = bestPlayer
        return bestPos, bestPlayer, bestPart
    end
    return nil, nil, nil
end

local AIM_SCAN_INTERVAL = 0.04
local aimScanAccum = AIM_SCAN_INTERVAL
local aimTargetPart = nil
local aimTargetPlayer = nil

local function resetAimTarget()
    aimTargetPart = nil
    aimTargetPlayer = nil
end

local function onAimbotFrameUnsafe(dt)
    if not aimbotEnabled then
        stickyTargetPlayer = nil
        resetAimTarget()
        aimScanAccum = AIM_SCAN_INTERVAL
        return
    end
    local camera = Workspace.CurrentCamera
    if not camera then
        resetAimTarget()
        return
    end
    dt = XenoRageRuntime.cleanDelta(dt)

    if aimTargetPart and aimTargetPart.Parent == nil then
        resetAimTarget()
        aimScanAccum = AIM_SCAN_INTERVAL
    end

    aimScanAccum = aimScanAccum + dt
    if aimScanAccum >= AIM_SCAN_INTERVAL then
        aimScanAccum = aimScanAccum % AIM_SCAN_INTERVAL
        local okScan, targetPos, targetPlayer, targetPart
        if stickyTargetEnabled then
            okScan, targetPos, targetPlayer, targetPart = pcall(findStickyTarget, camera)
        else
            stickyTargetPlayer = nil
            okScan, targetPos, targetPlayer, targetPart = pcall(findAimTarget, camera, false)
        end
        if okScan and targetPos then
            aimTargetPlayer = targetPlayer
            aimTargetPart = targetPart
        else
            if not okScan then
                stickyTargetPlayer = nil
            end
            resetAimTarget()
        end
    end

    if not aimTargetPart then
        return
    end

    -- Позицию части читаем каждый кадр, чтобы наведение оставалось плавным между сканами.
    local targetPos = aimTargetPart.Position
    local current = camera.CFrame
    if (targetPos - current.Position).Magnitude < 1e-4 then
        return
    end
    local desired = CFrame.new(current.Position, targetPos)
    if stickyTargetEnabled then
        -- Жёстко ставим прицел точно на выбранную часть тела каждый кадр: мышь и
        -- движение цели не могут увести прицел в сторону, пока цель валидна.
        camera.CFrame = desired
    else
        local alpha = 1 - math.exp(-aimSpeed * dt)
        camera.CFrame = current:Lerp(desired, math.clamp(alpha, 0, 1))
    end
end

-- Обёртка: любая ошибка внутри кадра аимбота не должна убивать весь скрипт,
-- а счётчик кадров позволяет сторожевику в главном цикле заметить потерю привязки.
local function onAimbotFrame(dt)
    XenoRageRuntime.aimbotFrameCount = XenoRageRuntime.aimbotFrameCount + 1
    local ok, err = pcall(onAimbotFrameUnsafe, dt)
    if not ok then
        XenoRageRuntime.recordError("aimbot", err)
    end
end

local aimFallbackConn = nil
local function bindAimbotFrame()
    local okBind = pcall(function()
        RunService:BindToRenderStep("XenoRageAimbot", Enum.RenderPriority.Camera.Value + 2, onAimbotFrame)
    end)
    if okBind and aimFallbackConn then
        pcall(function()
            aimFallbackConn:Disconnect()
        end)
        aimFallbackConn = nil
    end
    return okBind
end
XenoRageRuntime.bindAimbotFrame = bindAimbotFrame

local function ensureAimbotBinding()
    if bindAimbotFrame() then
        return true
    end
    if not aimFallbackConn then
        local ok, conn = pcall(function()
            return RunService.RenderStepped:Connect(function(dt)
                onAimbotFrame(dt)
            end)
        end)
        if ok then
            aimFallbackConn = conn
        end
    end
    return aimFallbackConn ~= nil
end
XenoRageRuntime.ensureAimbotBinding = ensureAimbotBinding
ensureAimbotBinding()
end

-- ===================== TRIGGERBOT (AUTO SHOOT) =====================
-- Стреляет, когда центр экрана (прицел) наведён на часть врага: хитбокс, тело, одежду или скин/аксессуар.
-- TriggerDelayMs задаёт задержку до первого выстрела и интервал между выстрелами:
-- больше мс = реже стрельба, меньше мс = чаще.

XenoRageTrigger = {}

do
local function initTriggerbot()
    local FALLBACK_SCAN_INTERVAL = 0.04
    local DEFAULT_PART_SIZE = Vector3.new(1, 1, 1)

    local state = {
        enabled = CONFIG.AutoShootEnabled and true or false,
        delayMs = math.clamp(math.floor((tonumber(CONFIG.TriggerDelayMs) or 100) + 0.5), 0, 1000),
        targetElapsed = 0,
        shotElapsed = 0,
        targetPlayer = nil,
        fallbackTarget = nil,
        fallbackAccum = FALLBACK_SCAN_INTERVAL,
    }

    local TRIGGER_RANGE = 1000

    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.FilterDescendantsInstances = {}
    rayParams.IgnoreWater = true
    local rayIgnore = {}
    -- RespectCanCollide остаётся false: так луч ловит и невидимые хитбоксы, и скин/аксессуары с CanCollide = false.

    local virtualInputManager = nil
    pcall(function()
        virtualInputManager = game:GetService("VirtualInputManager")
    end)

    local mouse = nil
    pcall(function()
        mouse = localPlayer:GetMouse()
    end)

    local function findEnemyFromPart(part)
        if not part then
            return nil
        end
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= localPlayer and not isTeammate(player) then
                local character = player.Character
                if character and character.Parent and part:IsDescendantOf(character) then
                    local humanoid = character:FindFirstChildOfClass("Humanoid")
                    if humanoid and humanoid.Health > 0 then
                        return player
                    end
                end
            end
        end
        return nil
    end

    local function getIgnoredInstances()
        rayIgnore[1] = localPlayer.Character
        rayIgnore[2] = nil
        return rayIgnore
    end

    -- Один луч через Workspace:Raycast. Возвращает part, hasHit, rayOk.
    local function castRay(origin, direction)
        rayParams.FilterDescendantsInstances = getIgnoredInstances()
        local ok, result = pcall(Workspace.Raycast, Workspace, origin, direction, rayParams)
        if not ok then
            return nil, false, false
        end
        if result and result.Instance then
            return result.Instance, true, true
        end
        return nil, false, true
    end

    -- Луч прицела идёт через центр экрана (ViewportPointToRay), с запасным вариантом по CFrame камеры.
    local function getAimRay()
        local camera = Workspace.CurrentCamera
        if not camera then
            return nil
        end
        local origin = camera.CFrame.Position
        local direction = camera.CFrame.LookVector
        local viewport = camera.ViewportSize
        if viewport and viewport.X > 0 and viewport.Y > 0 then
            local okRay, ray = pcall(function()
                return camera:ViewportPointToRay(viewport.X / 2, viewport.Y / 2)
            end)
            if okRay and ray ~= nil and ray.Origin ~= nil and ray.Direction ~= nil then
                origin = ray.Origin
                direction = ray.Direction
            end
        end
        return origin, direction, camera
    end

    -- Запасной поиск: если луч не встретил геометрию (например, хитбокс/скин с CanQuery = false),
    -- проверяем части врагов под прицелом на экране и перепроверяем стену лучом к найденной части.
    local function findEnemyByScreen(origin, camera)
        if not camera then
            return nil
        end
        local viewport = camera.ViewportSize
        if not viewport or viewport.X <= 0 or viewport.Y <= 0 then
            return nil
        end
        local centerX = viewport.X / 2
        local centerY = viewport.Y / 2
        local fovRad = math.rad(tonumber(camera.FieldOfView) or 70)
        local focal = (viewport.Y / 2) / math.tan(fovRad / 2)

        local candidates = {}
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= localPlayer and not isTeammate(player) then
                local character = player.Character
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                if character and character.Parent and humanoid and humanoid.Health > 0 then
                    local okDesc, descendants = pcall(character.GetDescendants, character)
                    if okDesc and descendants then
                        for i = 1, #descendants do
                            local part = descendants[i]
                            if part:IsA("BasePart") then
                                local partPos = part.Position
                                local dist3 = (partPos - origin).Magnitude
                                if dist3 > 0.05 and dist3 <= TRIGGER_RANGE then
                                    local okScreen, screen = pcall(camera.WorldToViewportPoint, camera, partPos)
                                    if okScreen and screen and screen.Z and screen.Z > 0 then
                                        local dx = screen.X - centerX
                                        local dy = screen.Y - centerY
                                        local dist2 = math.sqrt(dx * dx + dy * dy)
                                        local size = part.Size or DEFAULT_PART_SIZE
                                        local maxDim = math.max(size.X, size.Y, size.Z)
                                        local radiusPx = maxDim * 0.5 * focal / math.max(screen.Z, 0.1)
                                        local tolerance = math.clamp(radiusPx + 3, 7, 150)
                                        if dist2 <= tolerance then
                                            candidates[#candidates + 1] = {
                                                part = part,
                                                player = player,
                                                dist2 = dist2,
                                                dist3 = dist3,
                                            }
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end

        table.sort(candidates, function(a, b)
            if a.dist2 == b.dist2 then
                return a.dist3 < b.dist3
            end
            return a.dist2 < b.dist2
        end)

        for i = 1, #candidates do
            local candidate = candidates[i]
            local toPart = candidate.part.Position - origin
            local dist = toPart.Magnitude
            if dist > 0.1 then
                -- Проверяем только путь ДО центра части (минус небольшой зазор):
                -- так стена позади цели не мешает, если сама цель не участвует в Raycast (CanQuery = false).
                local checkDir = toPart / dist
                local blocker, hasHit = castRay(origin, checkDir * (dist - 0.05))
                if hasHit then
                    local blockerPlayer = findEnemyFromPart(blocker)
                    if blockerPlayer then
                        return blockerPlayer
                    end
                    -- Стена или посторонняя часть перед целью: эта точка закрыта, проверяем следующую.
                else
                    return candidate.player
                end
            end
        end
        return nil
    end

    local function getCrosshairTarget(dt)
        local origin, direction, camera = getAimRay()
        if not origin or not direction then
            state.fallbackTarget = nil
            return nil
        end
        local hitPart, hasHit = castRay(origin, direction * TRIGGER_RANGE)
        if hasHit then
            local enemy = findEnemyFromPart(hitPart)
            if enemy then
                state.fallbackTarget = nil
                state.fallbackAccum = FALLBACK_SCAN_INTERVAL
                return enemy
            end
            -- Луч попал в стену/посторонний объект. Это может быть стена ПОЗАДИ врага с
            -- невидимым для Raycast хитбоксом, поэтому проверяем экранный запасной вариант:
            -- он пустит выстрел только если луч до части врага не встречает препятствие.
        end
        -- Экранный запасной вариант тяжёлый (обход всех частей игроков), поэтому
        -- запускаем его не чаще ~25 раз в секунду, а между сканами держим прошлый результат.
        state.fallbackAccum = state.fallbackAccum + dt
        if state.fallbackAccum >= FALLBACK_SCAN_INTERVAL then
            state.fallbackAccum = state.fallbackAccum % FALLBACK_SCAN_INTERVAL
            state.fallbackTarget = findEnemyByScreen(origin, camera)
        end
        return state.fallbackTarget
    end

    local function clickWithVirtualInput()
        if not virtualInputManager then
            return false
        end
        local x = nil
        local y = nil
        if mouse then
            local okMouse, mx, my = pcall(function()
                return mouse.X, mouse.Y
            end)
            if okMouse and type(mx) == "number" and type(my) == "number" then
                x, y = mx, my
            end
        end
        if x == nil or y == nil then
            local camera = Workspace.CurrentCamera
            local viewport = camera and camera.ViewportSize
            if viewport then
                x, y = viewport.X / 2, viewport.Y / 2
            else
                x, y = 0, 0
            end
        end
        local function sendButton(isDown, pluginGui, extraArg)
            return pcall(function()
                virtualInputManager:SendMouseButtonEvent(x, y, 0, isDown, pluginGui, extraArg)
            end)
        end

        -- Некоторые экзекуторы работают только с одним из вариантов аргументов VIM.
        local profiles = {
            { game, 1 },
            { nil, 0 },
        }
        for i = 1, #profiles do
            local pluginGui = profiles[i][1]
            local extraArg = profiles[i][2]
            if sendButton(true, pluginGui, extraArg) then
                if sendButton(false, pluginGui, extraArg) then
                    return true
                end
                -- Если release не сработал, всё равно пробуем отпустить кнопку, чтобы она не залипла.
                pcall(function()
                    virtualInputManager:SendMouseButtonEvent(x, y, 0, false, pluginGui, extraArg)
                end)
            end
        end
        return false
    end

    local function activateToolFallback()
        local character = localPlayer.Character
        if not character then
            return false
        end
        local tool = character:FindFirstChildOfClass("Tool")
        if not tool then
            return false
        end
        return (pcall(function()
            tool:Activate()
        end))
    end

    local function fireClick()
        -- 1) VirtualInputManager: настоящее событие мыши внутри Roblox.
        --    Работает, даже если mouse1click в экзекуторе отсутствует или является пустой заглушкой.
        if clickWithVirtualInput() then
            return true
        end
        -- 2) Функции экзекутора (Xeno и большинство других).
        if type(mouse1click) == "function" then
            if pcall(mouse1click) then
                return true
            end
        end
        if type(mouse1press) == "function" and type(mouse1release) == "function" then
            if pcall(function()
                mouse1press()
                mouse1release()
            end) then
                return true
            end
        end
        -- 3) Запасной вариант: активация оружия в руках.
        return activateToolFallback()
    end

    local function resetTargetState()
        state.targetElapsed = 0
        state.shotElapsed = 0
        state.targetPlayer = nil
        state.fallbackTarget = nil
    end

    local function update(dt)
        if not state.enabled then
            return
        end
        dt = tonumber(dt) or 0
        if dt < 0 then
            dt = 0
        end

        local targetPlayer = getCrosshairTarget(dt)
        if not targetPlayer then
            resetTargetState()
            return
        end

        if state.targetPlayer ~= targetPlayer then
            state.targetPlayer = targetPlayer
            state.targetElapsed = 0
            state.shotElapsed = 0
        end

        state.targetElapsed = state.targetElapsed + dt
        state.shotElapsed = state.shotElapsed + dt

        local delaySeconds = state.delayMs / 1000
        local epsilon = 1e-6
        if state.targetElapsed + epsilon >= delaySeconds and state.shotElapsed + epsilon >= delaySeconds then
            if fireClick() then
                state.shotElapsed = 0
                if XenoRageHitmarker and XenoRageHitmarker.notifyShot then
                    XenoRageHitmarker.notifyShot(state.targetPlayer)
                end
            end
        end
    end

    XenoRageTrigger.isEnabled = function()
        return state.enabled
    end
    XenoRageTrigger.setEnabled = function(value)
        local enabled = value and true or false
        if state.enabled == enabled then
            return
        end
        state.enabled = enabled
        resetTargetState()
        state.fallbackAccum = FALLBACK_SCAN_INTERVAL
    end
    XenoRageTrigger.getDelayMs = function()
        return state.delayMs
    end
    XenoRageTrigger.setDelayMs = function(value)
        local n = tonumber(value)
        if n == nil then
            n = CONFIG.TriggerDelayMs
        end
        state.delayMs = math.clamp(math.floor(n + 0.5), 0, 1000)
    end
    XenoRageTrigger.update = update
end

initTriggerbot()
end

-- ===================== JUMP POWER + INFINITE JUMP =====================
-- Jump Power: высокий прыжок (JumpPower 50-500). При выключении возвращает исходные параметры персонажа.
-- Infinite Jump: повторяет прыжок в воздухе, только пока зажата клавиша Space (пробел);
-- само включение функции не прыгает и не поднимает персонажа в воздух.
-- Реализация в отдельном блоке, чтобы не увеличивать число локальных переменных основного чанка Luau.

XenoRageJump = {}

do
local function initJump()
    local state = {
        powerEnabled = CONFIG.JumpPowerEnabled and true or false,
        power = math.clamp(math.floor((tonumber(CONFIG.JumpPowerValue) or 150) + 0.5), 50, 500),
        infiniteEnabled = CONFIG.InfiniteJumpEnabled and true or false,
    }

    local INFINITE_JUMP_INTERVAL = 0.15
    local activeHumanoid = nil
    local baseJumpPower = nil
    local baseJumpHeight = nil
    local baseUseJumpPower = nil
    local powerApplied = false
    local infiniteCooldown = 0
    local jumpHeld = false

    local function isSpacePhysicallyDown()
        local ok, down = pcall(function()
            return UserInputService:IsKeyDown(Enum.KeyCode.Space)
        end)
        if ok and type(down) == "boolean" then
            return down
        end
        return nil
    end

    -- Infinite Jump реагирует только на пробел: нажатие запускает серию прыжков,
    -- отпускание — сразу останавливает.
    UserInputService.InputBegan:Connect(XenoRageRuntime.safe(function(input, gameProcessed)
        if input.UserInputType ~= Enum.UserInputType.Keyboard or input.KeyCode ~= Enum.KeyCode.Space then
            return
        end
        if gameProcessed or keybindCapture then
            return
        end
        jumpHeld = true
        infiniteCooldown = 0
    end))

    UserInputService.InputEnded:Connect(XenoRageRuntime.safe(function(input)
        if input.UserInputType ~= Enum.UserInputType.Keyboard or input.KeyCode ~= Enum.KeyCode.Space then
            return
        end
        jumpHeld = false
        infiniteCooldown = 0
    end))

    local function restorePower()
        if activeHumanoid and powerApplied then
            local humanoid = activeHumanoid
            local oldPower = baseJumpPower
            local oldHeight = baseJumpHeight
            local oldUse = baseUseJumpPower
            pcall(function()
                humanoid.UseJumpPower = oldUse
            end)
            pcall(function()
                humanoid.JumpPower = oldPower
            end)
            pcall(function()
                humanoid.JumpHeight = oldHeight
            end)
        end
        powerApplied = false
    end

    local function clearHumanoid()
        activeHumanoid = nil
        baseJumpPower = nil
        baseJumpHeight = nil
        baseUseJumpPower = nil
        powerApplied = false
        infiniteCooldown = 0
    end

    local function getAliveHumanoid()
        local character = localPlayer.Character
        if not character or not character.Parent then
            return nil
        end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health <= 0 then
            return nil
        end
        return humanoid
    end

    local function captureBase(humanoid)
        local power = tonumber(humanoid.JumpPower)
        local height = tonumber(humanoid.JumpHeight)
        local okUse, useJumpPower = pcall(function()
            return humanoid.UseJumpPower
        end)
        baseJumpPower = power or 50
        baseJumpHeight = height or 7.2
        if okUse and type(useJumpPower) == "boolean" then
            baseUseJumpPower = useJumpPower
        else
            baseUseJumpPower = true
        end
    end

    local function applyPower(humanoid)
        pcall(function()
            humanoid.UseJumpPower = true
        end)
        pcall(function()
            humanoid.JumpPower = state.power
        end)
        powerApplied = true
    end

    local function updateJump(dt)
        dt = tonumber(dt) or 0
        if dt < 0 then
            dt = 0
        end

        if not state.powerEnabled and not state.infiniteEnabled then
            if powerApplied or activeHumanoid then
                restorePower()
                clearHumanoid()
            end
            return
        end

        local humanoid = getAliveHumanoid()
        if humanoid ~= activeHumanoid then
            restorePower()
            clearHumanoid()
            if humanoid then
                activeHumanoid = humanoid
                captureBase(humanoid)
            end
        end
        if not activeHumanoid then
            return
        end

        if state.powerEnabled then
            applyPower(activeHumanoid)
        elseif powerApplied then
            restorePower()
        end

        -- Если окно потеряло фокус, InputEnded может не прийти: сверяемся с физическим состоянием клавиши.
        if state.infiniteEnabled and jumpHeld and isSpacePhysicallyDown() == false then
            jumpHeld = false
        end

        if state.infiniteEnabled and jumpHeld then
            infiniteCooldown = infiniteCooldown - dt
            if infiniteCooldown <= 0 then
                infiniteCooldown = INFINITE_JUMP_INTERVAL
                pcall(function()
                    activeHumanoid.Jump = true
                end)
                pcall(function()
                    activeHumanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                end)
            end
        else
            infiniteCooldown = 0
        end
    end

    XenoRageJump.isPowerEnabled = function()
        return state.powerEnabled
    end
    XenoRageJump.setPowerEnabled = function(value)
        state.powerEnabled = value and true or false
        updateJump(0)
    end
    XenoRageJump.getPower = function()
        return state.power
    end
    XenoRageJump.setPower = function(value)
        local n = tonumber(value)
        if n == nil then
            n = 150
        end
        state.power = math.clamp(math.floor(n + 0.5), 50, 500)
        if state.powerEnabled then
            updateJump(0)
        end
    end
    XenoRageJump.isInfiniteEnabled = function()
        return state.infiniteEnabled
    end
    XenoRageJump.setInfiniteEnabled = function(value)
        state.infiniteEnabled = value and true or false
        updateJump(0)
    end

    RunService.Stepped:Connect(XenoRageRuntime.safe(updateJump))
end

initJump()
end

-- ===================== SPEED + AUTO BHOP (С РАЗГОНОМ) =====================

local bhopHumanoid = nil
local bhopBaseSpeed = 0
local bhopCurrentSpeed = 0
local bhopApplied = false
local bhopArmed = true
local bhopWasAirborne = false
local lastSpeedTarget = nil
local bhopWalkConn = nil

local function disconnectWalkSignal()
    if bhopWalkConn then
        pcall(function()
            bhopWalkConn:Disconnect()
        end)
        bhopWalkConn = nil
    end
end

local function resetBhopTracking()
    disconnectWalkSignal()
    bhopHumanoid = nil
    bhopBaseSpeed = 0
    bhopCurrentSpeed = 0
    bhopApplied = false
    bhopArmed = true
    bhopWasAirborne = false
    lastSpeedTarget = nil
end

local function restoreBhopSpeed()
    local oldHumanoid = bhopHumanoid
    local oldBaseSpeed = bhopBaseSpeed
    local wasApplied = bhopApplied
    resetBhopTracking()
    if oldHumanoid and wasApplied then
        pcall(function()
            if oldHumanoid.Parent then
                oldHumanoid.WalkSpeed = oldBaseSpeed
            end
        end)
    end
end

local function getSpeedTarget()
    if speedEnabled then
        return math.max(speedValue, 1)
    end
    return bhopBaseSpeed
end

local function desiredWalkSpeed()
    if not bhopHumanoid then
        return nil
    end
    local target = getSpeedTarget()
    if autoBhopEnabled then
        return math.max(bhopCurrentSpeed, target)
    end
    return target
end

local function reapplyWalkSpeed()
    if not bhopHumanoid then
        return
    end
    if not autoBhopEnabled and not speedEnabled then
        return
    end
    local desired = desiredWalkSpeed()
    if desired and bhopHumanoid.WalkSpeed ~= desired then
        bhopHumanoid.WalkSpeed = desired
    end
end

local function syncBhopHumanoid()
    local character = localPlayer.Character
    if not character or not character.Parent then
        return nil, nil
    end
    -- Быстрый путь: пока персонаж тот же, не ищем Humanoid заново каждый кадр.
    local humanoid = bhopHumanoid
    if not humanoid or humanoid.Parent ~= character then
        humanoid = character:FindFirstChildOfClass("Humanoid")
    end
    if not humanoid or humanoid.Health <= 0 then
        return nil, nil
    end

    if humanoid ~= bhopHumanoid then
        local oldHumanoid = bhopHumanoid
        local oldBaseSpeed = bhopBaseSpeed
        local wasApplied = bhopApplied
        resetBhopTracking()
        if oldHumanoid and wasApplied then
            pcall(function()
                if oldHumanoid.Parent then
                    oldHumanoid.WalkSpeed = oldBaseSpeed
                end
            end)
        end

        bhopHumanoid = humanoid
        bhopBaseSpeed = humanoid.WalkSpeed
        bhopCurrentSpeed = humanoid.WalkSpeed
        bhopApplied = false
        bhopArmed = true
        bhopWasAirborne = false
        lastSpeedTarget = nil

        -- Если игра сбрасывает WalkSpeed каждый кадр, возвращаем нужную скорость сразу.
        pcall(function()
            bhopWalkConn = humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(XenoRageRuntime.safe(function()
                if humanoid == bhopHumanoid then
                    reapplyWalkSpeed()
                end
            end))
        end)
    end

    return character, humanoid
end

local function updateSpeedTarget(humanoid)
    local targetSpeed = getSpeedTarget()
    if targetSpeed ~= lastSpeedTarget then
        lastSpeedTarget = targetSpeed
        bhopCurrentSpeed = targetSpeed
        if humanoid.WalkSpeed ~= targetSpeed then
            humanoid.WalkSpeed = targetSpeed
        end
    end
    return targetSpeed
end

-- Speed применяется и в RenderStepped, чтобы его не сбрасывали другие скрипты.
local function enforceMovementSpeed()
    if not autoBhopEnabled and not speedEnabled then
        if bhopHumanoid ~= nil or bhopApplied then
            restoreBhopSpeed()
        end
        return
    end

    local _, humanoid = syncBhopHumanoid()
    if not humanoid then
        return
    end

    local targetSpeed = updateSpeedTarget(humanoid)

    if not autoBhopEnabled then
        bhopCurrentSpeed = targetSpeed
        bhopArmed = true
        bhopWasAirborne = false
        if humanoid.WalkSpeed ~= targetSpeed then
            humanoid.WalkSpeed = targetSpeed
        end
        bhopApplied = true
        return
    end

    if bhopCurrentSpeed < targetSpeed then
        bhopCurrentSpeed = targetSpeed
    end
    local desired = math.max(bhopCurrentSpeed, targetSpeed)
    if humanoid.WalkSpeed ~= desired then
        humanoid.WalkSpeed = desired
    end
    bhopApplied = true
end

RunService.RenderStepped:Connect(XenoRageRuntime.safe(enforceMovementSpeed))

local function movementStep()
    local bhopActive = autoBhopEnabled
    local speedActive = speedEnabled

    if not bhopActive and not speedActive then
        if bhopHumanoid ~= nil or bhopApplied then
            restoreBhopSpeed()
        end
        return
    end

    local character, humanoid = syncBhopHumanoid()
    if not humanoid then
        return
    end

    local targetSpeed = updateSpeedTarget(humanoid)

    -- Только Speed: держим выставленную скорость, без прыжков и разгона.
    if not bhopActive then
        bhopCurrentSpeed = targetSpeed
        bhopArmed = true
        bhopWasAirborne = false
        if humanoid.WalkSpeed ~= targetSpeed then
            humanoid.WalkSpeed = targetSpeed
        end
        bhopApplied = true
        return
    end

    -- Speed + Auto Bhop: Speed даёт базовую скорость, bhop разгоняет её дальше.
    if humanoid.WalkSpeed < targetSpeed then
        humanoid.WalkSpeed = targetSpeed
    end
    if bhopCurrentSpeed < targetSpeed then
        bhopCurrentSpeed = targetSpeed
    end
    bhopApplied = true

    local grounded = humanoid.FloorMaterial ~= Enum.Material.Air and humanoid.FloorMaterial ~= nil
    if not grounded then
        bhopWasAirborne = true
        return
    end

    if bhopWasAirborne then
        bhopWasAirborne = false
        bhopArmed = true
    end

    if not bhopArmed then
        return
    end

    bhopArmed = false

    local rootPart = character:FindFirstChild("HumanoidRootPart")
    local horizontalSpeed = 0
    if rootPart then
        local velocity = rootPart.AssemblyLinearVelocity or rootPart.Velocity
        if velocity then
            horizontalSpeed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
        end
    end
    local moving = horizontalSpeed > 0.75 or humanoid.MoveDirection.Magnitude > 0.1

    if moving then
        local limit = math.max(bhopMaxSpeed, targetSpeed, bhopBaseSpeed)
        bhopCurrentSpeed = math.min(limit, math.max(bhopCurrentSpeed, targetSpeed) + bhopGain)
        if bhopCurrentSpeed ~= humanoid.WalkSpeed then
            humanoid.WalkSpeed = bhopCurrentSpeed
        end
        bhopApplied = true
    end

    humanoid.Jump = true
end

RunService.Stepped:Connect(XenoRageRuntime.safe(movementStep))

-- ===================== SPINBOT (КРУТИЛКА) =====================
-- Модель крутится вокруг вертикальной оси и наклоняет голову вверх.
-- Камера не перехватывается: её можно свободно вращать мышкой.

local spinNeckMotor = nil
local spinNeckOriginalC0 = nil
local spinNeckAppliedAngle = nil
-- Кэш персонажа/гуманоида/корня/шеи: избавляет от повторного поиска дочерних объектов каждый кадр.
local spinCache = {
    character = nil,
    humanoid = nil,
    rootPart = nil,
    neck = nil,
}

local function getSpinRoot()
    local character = localPlayer.Character
    if not character then
        spinCache.character = nil
        spinCache.humanoid = nil
        spinCache.rootPart = nil
        spinCache.neck = nil
        return nil, nil
    end
    if spinCache.character == character then
        local humanoid = spinCache.humanoid
        local rootPart = spinCache.rootPart
        if humanoid and humanoid.Parent == character and rootPart and rootPart.Parent == character then
            if humanoid.Health > 0 then
                return rootPart, character
            end
            return nil, nil
        end
    end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    spinCache.character = character
    spinCache.humanoid = humanoid
    spinCache.rootPart = rootPart
    spinCache.neck = nil
    if not humanoid or not rootPart or humanoid.Health <= 0 then
        return nil, nil
    end
    return rootPart, character
end

local function restoreSpinNeck()
    if spinNeckMotor then
        pcall(function()
            if spinNeckMotor.Parent then
                spinNeckMotor.C0 = spinNeckOriginalC0
            end
        end)
    end
    spinNeckMotor = nil
    spinNeckOriginalC0 = nil
    spinNeckAppliedAngle = nil
    spinCache.neck = nil
end

local function applySpinNeck(rootPart, character)
    local targetAngle = 0
    if spinEnabled and spinLookUp > 0 then
        targetAngle = spinLookUp
    end

    if not character then
        restoreSpinNeck()
        return
    end

    local neck = spinCache.neck
    if not neck or neck.Parent == nil then
        neck = character:FindFirstChild("Neck", true)
        spinCache.neck = neck
    end
    if not neck or not neck:IsA("Motor6D") then
        restoreSpinNeck()
        return
    end

    if spinNeckMotor ~= neck then
        restoreSpinNeck()
        spinNeckMotor = neck
        spinNeckOriginalC0 = neck.C0
        spinNeckAppliedAngle = nil
        spinCache.neck = neck
    end

    if spinNeckAppliedAngle ~= targetAngle then
        if targetAngle > 0 then
            -- Положительный угол по локальной оси X наклоняет голову вверх.
            neck.C0 = spinNeckOriginalC0 * CFrame.Angles(math.rad(targetAngle), 0, 0)
        else
            neck.C0 = spinNeckOriginalC0
        end
        spinNeckAppliedAngle = targetAngle
    end
end

local function horizontalYawFromRotation(rotation)
    local right = rotation.RightVector
    if math.abs(right.X) < 0.000001 and math.abs(right.Z) < 0.000001 then
        return 0
    end
    return math.atan2(-right.Z, right.X)
end

-- При остановке крутилки разворачиваем модель туда же, куда смотрит камера.
local function alignSpinFacingWithCamera()
    local rootPart = getSpinRoot()
    local camera = Workspace.CurrentCamera
    if not rootPart or not camera then
        return
    end
    local rotation = camera.CFrame - camera.CFrame.Position
    if not rotation then
        return
    end
    local yaw = horizontalYawFromRotation(rotation)
    pcall(function()
        rootPart.CFrame = CFrame.new(rootPart.Position) * CFrame.Angles(0, yaw, 0)
    end)
end

local function setSpinSpeed(value)
    value = tonumber(value) or 0
    local wasSpinning = spinEnabled and spinSpeed > 0
    spinSpeed = value
    if wasSpinning and spinEnabled and spinSpeed <= 0 then
        alignSpinFacingWithCamera()
    end
end

local function onSpinFrameUnsafe(dt)
    dt = XenoRageRuntime.cleanDelta(dt)

    local rootPart, character = getSpinRoot()

    -- Наклон головы работает всегда, пока включён Spinbot (даже при Speed = 0).
    applySpinNeck(rootPart, character)

    if not spinEnabled or spinSpeed <= 0 then
        return
    end

    if not rootPart then
        return
    end

    -- Крутим только модель (HumanoidRootPart). Камеру не трогаем —
    -- стандартная камера Roblox продолжает принимать движение мыши.
    rootPart.CFrame = rootPart.CFrame * CFrame.Angles(0, math.rad(spinSpeed) * dt, 0)
end

local function onSpinFrame(dt)
    XenoRageRuntime.spinFrameCount = XenoRageRuntime.spinFrameCount + 1
    local ok, err = pcall(onSpinFrameUnsafe, dt)
    if not ok then
        XenoRageRuntime.recordError("spinbot", err)
    end
end

local spinFallbackConn = nil
local function bindSpinFrame()
    local okBind = pcall(function()
        RunService:BindToRenderStep("XenoRageSpinbot", Enum.RenderPriority.Camera.Value + 1, onSpinFrame)
    end)
    if okBind and spinFallbackConn then
        pcall(function()
            spinFallbackConn:Disconnect()
        end)
        spinFallbackConn = nil
    end
    return okBind
end
XenoRageRuntime.bindSpinFrame = bindSpinFrame

local function ensureSpinBinding()
    if bindSpinFrame() then
        return true
    end
    if not spinFallbackConn then
        local ok, conn = pcall(function()
            return RunService.RenderStepped:Connect(function(dt)
                onSpinFrame(dt)
            end)
        end)
        if ok then
            spinFallbackConn = conn
        end
    end
    return spinFallbackConn ~= nil
end
XenoRageRuntime.ensureSpinBinding = ensureSpinBinding
ensureSpinBinding()

-- ===================== МЕНЮ (Delete) =====================

local TweenService = game:GetService("TweenService")

local GUI = {
    bg          = Color3.fromRGB(7, 12, 20),
    sidebar     = Color3.fromRGB(10, 16, 26),
    topbar      = Color3.fromRGB(8, 13, 22),
    card        = Color3.fromRGB(13, 22, 35),
    cardBorder  = Color3.fromRGB(21, 41, 63),
    separator   = Color3.fromRGB(24, 52, 80),
    text        = Color3.fromRGB(238, 244, 251),
    muted       = Color3.fromRGB(132, 148, 171),
    dim         = Color3.fromRGB(76, 92, 114),
    accent      = Color3.fromRGB(38, 160, 235),
    accentBright = Color3.fromRGB(54, 180, 255),
    selected    = Color3.fromRGB(18, 58, 86),
    toggleOff   = Color3.fromRGB(16, 34, 52),
    toggleOn    = Color3.fromRGB(15, 74, 112),
    knobOff     = Color3.fromRGB(118, 139, 162),
    knobOn      = Color3.fromRGB(42, 170, 248),
    track       = Color3.fromRGB(18, 45, 69),
    field       = Color3.fromRGB(9, 18, 30),
    fieldBorder = Color3.fromRGB(25, 51, 78),
    rowHover    = Color3.fromRGB(15, 28, 44),
}

local function new(class, props, parent)
    local inst = Instance.new(class)
    for key, value in pairs(props) do
        inst[key] = value
    end
    if parent then
        inst.Parent = parent
    end
    return inst
end

local function round(inst, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = inst
    return corner
end

local function addStroke(inst, color, thickness, transparency)
    local stroke = Instance.new("UIStroke")
    stroke.Color = color
    stroke.Thickness = thickness or 1
    stroke.Transparency = transparency or 0
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Parent = inst
    return stroke
end

-- ===================== UI-ЗВУКИ =====================
-- Короткий тихий клик для чекбоксов и короткий boot-звук экрана загрузки.
-- Sound-объекты создаются заранее в SoundService: PlayLocalSound — основной путь,
-- :Play() — запасной (как у Hitmarker), чтобы звук не зависел от PlayerGui/gethui.
-- Реализация вынесена в do-блок, чтобы не увеличивать число локальных переменных.

XenoRageUI = {}

do
    local CLICK_SOUND_ID = "rbxassetid://139452805868562" -- Neverlose: короткий мягкий клик
    local BOOT_SOUND_ID  = "rbxassetid://17208204604"     -- Bubble: короткий звук запуска
    local CLICK_VOLUME   = 0.12
    local BOOT_VOLUME    = 0.28

    local soundService = nil
    pcall(function()
        soundService = game:GetService("SoundService")
    end)

    local function createSound(name, id, volume, speed)
        local sound = Instance.new("Sound")
        sound.Name = name
        sound.SoundId = id
        sound.Volume = volume
        sound.PlaybackSpeed = speed or 1
        sound.Looped = false
        local parented = pcall(function()
            sound.Parent = soundService or menuGui
        end)
        if not parented then
            pcall(function()
                sound.Parent = menuGui
            end)
        end
        return sound
    end

    local clickSound = createSound("UISoundClick", CLICK_SOUND_ID, CLICK_VOLUME, 1.45)
    local bootSound = createSound("BootSound", BOOT_SOUND_ID, BOOT_VOLUME, 1.0)
    local clickCount = 0
    local bootCount = 0

    local function playSound(sound)
        if not sound then
            return false
        end
        pcall(function()
            sound.TimePosition = 0
        end)
        local played = false
        if soundService and type(soundService.PlayLocalSound) == "function" then
            played = pcall(function()
                soundService:PlayLocalSound(sound)
            end)
        end
        if not played then
            played = pcall(function()
                sound:Play()
            end)
            if not played then
                played = pcall(function()
                    sound.Playing = true
                end)
            end
        end
        return played
    end

    function XenoRageUI.playClick()
        clickCount = clickCount + 1
        playSound(clickSound)
        return clickSound
    end

    function XenoRageUI.playBoot()
        bootCount = bootCount + 1
        playSound(bootSound)
        return bootSound
    end

    function XenoRageUI.getClickSound()
        return clickSound
    end

    function XenoRageUI.getBootSound()
        return bootSound
    end

    function XenoRageUI.getClickCount()
        return clickCount
    end

    function XenoRageUI.getBootCount()
        return bootCount
    end
end

-- ===================== ТЕМА: RAINBOW-ОБВОДКА =====================
-- Общий таймер и палитра для тонкой рамки окна и FOV-круга: обе обводки
-- получают один и тот же цвет в одном кадре, поэтому переливаются синхронно.
-- Цвет можно сменить (Rainbow или один из оттенков), он сохраняется в конфиге.

XenoRageTheme = {}

do
    local COLOR_OPTIONS = { "Rainbow", "Red", "Orange", "Gold", "Green", "Cyan", "Blue", "Purple", "Pink" }
    local STYLES = {
        Rainbow = { hue = 0.00, spread = 1.00, saturation = 0.82, value = 1.00 },
        Red     = { hue = 0.00, spread = 0.12, saturation = 0.86, value = 1.00 },
        Orange  = { hue = 0.075, spread = 0.10, saturation = 0.86, value = 1.00 },
        Gold    = { hue = 0.135, spread = 0.10, saturation = 0.80, value = 1.00 },
        Green   = { hue = 0.33, spread = 0.14, saturation = 0.80, value = 0.95 },
        Cyan    = { hue = 0.50, spread = 0.12, saturation = 0.82, value = 1.00 },
        Blue    = { hue = 0.62, spread = 0.12, saturation = 0.84, value = 1.00 },
        Purple  = { hue = 0.76, spread = 0.12, saturation = 0.78, value = 1.00 },
        Pink    = { hue = 0.90, spread = 0.12, saturation = 0.74, value = 1.00 },
    }
    local CYCLE_SECONDS = 5.0
    local SWAY_SPEED = 2.6

    local state = { color = "Rainbow", elapsed = 0, current = nil }
    local targets = {}
    local listeners = {}

    -- Собственный HSV→RGB: работает и в Roblox, и в тестовом эмуляторе без fromHSV.
    local function hsvToColor(h, s, v)
        h = h % 1
        if h < 0 then
            h = h + 1
        end
        local sector = math.floor(h * 6)
        local f = h * 6 - sector
        local p = v * (1 - s)
        local q = v * (1 - f * s)
        local t = v * (1 - (1 - f) * s)
        local r, g, b
        sector = sector % 6
        if sector == 0 then
            r, g, b = v, t, p
        elseif sector == 1 then
            r, g, b = q, v, p
        elseif sector == 2 then
            r, g, b = p, v, t
        elseif sector == 3 then
            r, g, b = p, q, v
        elseif sector == 4 then
            r, g, b = t, p, v
        else
            r, g, b = v, p, q
        end
        return Color3.fromRGB(
            math.floor(math.clamp(r, 0, 1) * 255 + 0.5),
            math.floor(math.clamp(g, 0, 1) * 255 + 0.5),
            math.floor(math.clamp(b, 0, 1) * 255 + 0.5)
        )
    end

    local function colorFor(name, elapsed)
        local style = STYLES[name] or STYLES.Rainbow
        local hue
        if style.spread >= 0.999 then
            hue = (elapsed / CYCLE_SECONDS + style.hue) % 1
        else
            local wave = math.sin(elapsed * SWAY_SPEED + style.hue * math.pi * 2)
            hue = (style.hue + wave * style.spread * 0.5) % 1
        end
        return hsvToColor(hue, style.saturation, style.value)
    end

    local function refresh(dt)
        state.elapsed = (state.elapsed + (tonumber(dt) or 0)) % 3600
        local color = colorFor(state.color, state.elapsed)
        state.current = color
        for i = 1, #targets do
            targets[i].Color = color
        end
        for i = 1, #listeners do
            pcall(listeners[i], color, state.color)
        end
        return color
    end

    function XenoRageTheme.update(dt)
        return refresh(dt)
    end

    function XenoRageTheme.registerStroke(stroke, thickness, transparency)
        if not stroke then
            return nil
        end
        if thickness then
            stroke.Thickness = thickness
        end
        if transparency then
            stroke.Transparency = transparency
        end
        targets[#targets + 1] = stroke
        stroke.Color = colorFor(state.color, state.elapsed)
        return stroke
    end

    function XenoRageTheme.addListener(fn)
        if type(fn) == "function" then
            listeners[#listeners + 1] = fn
            pcall(fn, colorFor(state.color, state.elapsed), state.color)
        end
        return fn
    end

    function XenoRageTheme.getColor()
        return state.color
    end

    function XenoRageTheme.getCurrentColor()
        return state.current or colorFor(state.color, state.elapsed)
    end

    function XenoRageTheme.isValidColor(name)
        return type(name) == "string" and STYLES[name] ~= nil
    end

    function XenoRageTheme.setColor(name)
        if not STYLES[name] then
            return false
        end
        state.color = name
        refresh(0)
        return true
    end

    function XenoRageTheme.cycleColor()
        local nextIndex = 1
        for i = 1, #COLOR_OPTIONS do
            if COLOR_OPTIONS[i] == state.color then
                nextIndex = (i % #COLOR_OPTIONS) + 1
                break
            end
        end
        local nextName = COLOR_OPTIONS[nextIndex]
        XenoRageTheme.setColor(nextName)
        return nextName
    end

    function XenoRageTheme.reset()
        XenoRageTheme.setColor("Rainbow")
    end

    XenoRageTheme.options = COLOR_OPTIONS
end

-- ===================== TOAST-УВЕДОМЛЕНИЯ МОДУЛЕЙ =====================
-- При включении/выключении модуля снизу экрана выезжает мини-плашка
-- "Aimbot: ON" / "Aimbot: OFF". Уведомления включены по умолчанию, переключаются
-- в Configs → Appearance → Toast notifications и сохраняются в конфиге.
-- Несколько быстрых переключений выстраиваются в аккуратную стопку (до 4 плашек).

XenoRageToasts = {}

do
    local toastGui = createScreenGui("XenoRage_Toasts", 2100)
    toastGui.Enabled = true

    local layer = new("Frame", {
        Name = "ToastLayer",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Active = false,
        ZIndex = 1,
    }, toastGui)

    local IN_TIME = 0.24
    local HOLD_TIME = 1.65
    local OUT_TIME = 0.28
    local BASE_Y = -30
    local SLOT_GAP = 40
    local MAX_VISIBLE = 4
    local BG_TRANSPARENCY = 0.08
    local STROKE_TRANSPARENCY = 0.22
    local PILL_HEIGHT = 32
    local ON_COLOR = Color3.fromRGB(92, 224, 154)
    local OFF_COLOR = Color3.fromRGB(255, 112, 122)
    local TEXT_COLOR = Color3.fromRGB(238, 244, 251)
    local PILL_BG = Color3.fromRGB(14, 20, 31)

    local MODULE_TITLES = {
        ["Aimbot"] = true,
        ["Auto Shoot"] = true,
        ["Spinbot"] = true,
        ["Auto Bhop"] = true,
        ["Jump Power"] = true,
        ["Infinite Jump"] = true,
        ["Speed"] = true,
        ["Fly"] = true,
        ["Noclip"] = true,
        ["Third Person"] = true,
        ["ESP"] = true,
        ["Box"] = true,
        ["Names"] = true,
        ["Distance"] = true,
        ["Health"] = true,
        ["Tracer"] = true,
        ["Skeleton"] = true,
        ["Fullbright / No Fog"] = true,
        ["Ambience"] = true,
        ["Low texture"] = true,
        ["Hitmarker"] = true,
    }

    local active = {}
    local history = {}
    local sequence = 0

    local function isEnabled()
        return CONFIG.ShowToasts ~= false
    end

    local function applyVisual(item)
        local frame = item.frame
        local alpha = math.clamp(item.alpha, 0, 1)
        frame.Position = UDim2.new(0.5, 0, 1, math.floor(item.y + 0.5))
        frame.BackgroundTransparency = 1 - alpha * (1 - BG_TRANSPARENCY)
        item.stroke.Transparency = 1 - alpha * (1 - STROKE_TRANSPARENCY)
        item.label.TextTransparency = 1 - alpha
        item.dot.BackgroundTransparency = 1 - alpha
    end

    local function removeItem(index)
        local item = active[index]
        if not item then
            return
        end
        table.remove(active, index)
        pcall(function()
            item.frame:Destroy()
        end)
    end

    local function createPill(title, enabled)
        local text = title .. ": " .. (enabled and "ON" or "OFF")
        local width = math.clamp(112 + #text * 7, 172, 330)
        local frame = new("Frame", {
            Name = "ToastPill",
            AnchorPoint = Vector2.new(0.5, 1),
            Position = UDim2.new(0.5, 0, 1, BASE_Y + SLOT_GAP),
            Size = UDim2.fromOffset(width, PILL_HEIGHT),
            BackgroundColor3 = PILL_BG,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Active = false,
            Visible = true,
            ZIndex = 2,
        }, layer)
        round(frame, 10)

        local accent = enabled and ON_COLOR or OFF_COLOR
        local stroke = addStroke(frame, accent, 1, 1)
        local dot = new("Frame", {
            Name = "Indicator",
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 13, 0.5, 0),
            Size = UDim2.fromOffset(8, 8),
            BackgroundColor3 = accent,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 3,
        }, frame)
        round(dot, 4)

        local label = new("TextLabel", {
            Name = "ToastText",
            Position = UDim2.fromOffset(28, 0),
            Size = UDim2.new(1, -40, 1, 0),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamBold,
            Text = text,
            TextSize = 12,
            TextColor3 = TEXT_COLOR,
            TextTransparency = 1,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 3,
        }, frame)

        return frame, stroke, dot, label, text, accent
    end

    local function push(title, enabled)
        if not isEnabled() or type(title) ~= "string" or title == "" then
            return nil
        end
        enabled = enabled and true or false
        while #active >= MAX_VISIBLE do
            removeItem(#active)
        end
        local frame, stroke, dot, label, text, accent = createPill(title, enabled)
        sequence = sequence + 1
        local item = {
            id = sequence,
            title = title,
            enabled = enabled,
            text = text,
            accent = accent,
            frame = frame,
            stroke = stroke,
            dot = dot,
            label = label,
            phase = "in",
            t = 0,
            y = BASE_Y + SLOT_GAP,
            startY = BASE_Y + SLOT_GAP,
            alpha = 0,
        }
        table.insert(active, 1, item)
        history[#history + 1] = { id = sequence, title = title, enabled = enabled, text = text }
        if #history > 32 then
            table.remove(history, 1)
        end
        applyVisual(item)
        return item
    end

    local function clear()
        while #active > 0 do
            removeItem(#active)
        end
    end

    local function setEnabled(value)
        CONFIG.ShowToasts = value and true or false
        if not CONFIG.ShowToasts then
            clear()
        end
        return CONFIG.ShowToasts
    end

    local function update(dt)
        dt = tonumber(dt) or 0
        if dt < 0 then
            dt = 0
        end
        -- Идём с конца, чтобы удаление «вышедшей» плашки не сбивало индексы.
        for i = #active, 1, -1 do
            local item = active[i]
            local targetY = BASE_Y - (i - 1) * SLOT_GAP
            if item.phase == "in" then
                item.t = item.t + dt
                local p = math.clamp(item.t / IN_TIME, 0, 1)
                local eased = 1 - (1 - p) * (1 - p) * (1 - p)
                item.y = item.startY + (targetY - item.startY) * eased
                item.alpha = p
                if p >= 1 then
                    item.phase = "hold"
                    item.t = 0
                    item.y = targetY
                end
            elseif item.phase == "hold" then
                item.t = item.t + dt
                local follow = math.min(1, dt * 12)
                item.y = item.y + (targetY - item.y) * follow
                item.alpha = 1
                if item.t >= HOLD_TIME then
                    item.phase = "out"
                    item.t = 0
                end
            else
                item.t = item.t + dt
                local p = math.clamp(item.t / OUT_TIME, 0, 1)
                local follow = math.min(1, dt * 12)
                item.y = item.y + (targetY - item.y) * follow
                item.alpha = 1 - p
                if p >= 1 then
                    removeItem(i)
                end
            end
            if active[i] == item then
                applyVisual(item)
            end
        end
    end

    local function moduleToast(title, enabled)
        if not MODULE_TITLES[title] then
            return nil
        end
        return push(title, enabled)
    end

    XenoRageToasts.isEnabled = isEnabled
    XenoRageToasts.setEnabled = setEnabled
    XenoRageToasts.push = push
    XenoRageToasts.moduleToast = moduleToast
    XenoRageToasts.update = update
    XenoRageToasts.clear = clear
    XenoRageToasts.getGui = function() return toastGui end
    XenoRageToasts.getLayer = function() return layer end
    XenoRageToasts.getActiveCount = function() return #active end
    XenoRageToasts.getActive = function()
        local out = {}
        for i = 1, #active do
            local item = active[i]
            out[#out + 1] = {
                id = item.id,
                title = item.title,
                enabled = item.enabled,
                text = item.text,
                phase = item.phase,
                frame = item.frame,
                label = item.label,
                stroke = item.stroke,
                dot = item.dot,
                y = item.y,
                alpha = item.alpha,
                accent = item.accent,
            }
        end
        return out
    end
    XenoRageToasts.getHistory = function() return history end
    XenoRageToasts.getLastText = function()
        if #history == 0 then
            return nil
        end
        return history[#history].text
    end
    XenoRageToasts.isModuleTitle = function(title) return MODULE_TITLES[title] == true end
    XenoRageToasts.maxVisible = MAX_VISIBLE
end

-- ===================== ЭКРАН ЗАГРУЗКИ (LOADER) =====================
-- Оверлей в стиле окна Neverlose: сайдбар, раздел Subscription, карточка Roblox
-- с прогресс-баром и плавным исчезновением. При запуске удаляет старые копии
-- XenoRage_Loader, чтобы прежний лоадер не перекрыл новый.
-- Реализация вынесена в do-блок, чтобы не увеличивать число локальных переменных.

XenoRageLoader = {}

do
    local LOAD_TIME = 2.2
    local FADE_TIME = 0.4
    local TOTAL_TIME = LOAD_TIME + FADE_TIME
    local BUILD_LABEL = "2.8"

    -- Убираем лоадеры от прошлых запусков скрипта в этой же сессии.
    local function cleanupContainer(container)
        if not container then
            return
        end
        local ok, children = pcall(function()
            return container:GetChildren()
        end)
        if not ok or not children then
            return
        end
        for _, child in ipairs(children) do
            if child.Name == "XenoRage_Loader" then
                pcall(function()
                    child.Enabled = false
                end)
                pcall(function()
                    child:Destroy()
                end)
            end
        end
    end

    local function cleanupStaleLoaders()
        pcall(function()
            if type(gethui) == "function" then
                cleanupContainer(gethui())
            end
        end)
        pcall(function()
            cleanupContainer(game:GetService("CoreGui"))
        end)
        pcall(function()
            cleanupContainer(localPlayer:FindFirstChild("PlayerGui"))
        end)
    end

    cleanupStaleLoaders()

    local state = {
        elapsed = 0,
        progress = 0,
        active = true,
        fading = false,
        finished = false,
        injected = false,
        status = "WAITING FOR INJECT",
    }

    -- Градиент создаём через pcall: в реальном Roblox он есть, в тестовом эмуляторе
    -- ColorSequence может отсутствовать — тогда просто остаётся базовый цвет.
    local function applyGradient(inst, colorA, colorB, rotation)
        local ok, gradient = pcall(function()
            local g = Instance.new("UIGradient")
            g.Color = ColorSequence.new(colorA, colorB)
            g.Rotation = rotation or 0
            g.Offset = Vector2.new(0, 0)
            g.Parent = inst
            return g
        end)
        if ok then
            return gradient
        end
        return nil
    end

    local loaderGui = createScreenGui("XenoRage_Loader", 6000)
    loaderGui.Enabled = true
    loaderGui.IgnoreGuiInset = true

    -- Затемнённый фон на весь экран.
    local root = new("CanvasGroup", {
        Name = "LoaderRoot",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(3, 6, 11),
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        GroupTransparency = 0,
        Active = true,
        Visible = true,
        ZIndex = 1,
    }, loaderGui)

    -- Окно в стиле Neverlose: тёмная панель, сайдбар слева, контент справа.
    local window = new("Frame", {
        Name = "Window",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(840, 520),
        BackgroundColor3 = Color3.fromRGB(10, 14, 22),
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Visible = true,
        ZIndex = 2,
    }, root)
    round(window, 8)
    addStroke(window, Color3.fromRGB(25, 38, 55), 1, 0.12)
    local windowScale = new("UIScale", {
        Name = "WindowScale",
        Scale = 0.96,
    }, window)

    -- ===== Сайдбар =====
    local sidebar = new("Frame", {
        Name = "Sidebar",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(0, 210, 1, 0),
        BackgroundColor3 = Color3.fromRGB(8, 12, 20),
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, window)

    new("Frame", {
        Name = "SidebarDivider",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 0, 0),
        Size = UDim2.new(0, 1, 1, 0),
        BackgroundColor3 = Color3.fromRGB(19, 30, 44),
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, sidebar)

    new("TextLabel", {
        Name = "LogoNL",
        Position = UDim2.fromOffset(22, 14),
        Size = UDim2.fromOffset(110, 42),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = "NL",
        TextSize = 32,
        TextColor3 = Color3.fromRGB(242, 246, 252),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 4,
    }, sidebar)

    new("TextLabel", {
        Name = "BuildTag",
        Position = UDim2.fromOffset(24, 56),
        Size = UDim2.fromOffset(140, 16),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        Text = "BUILD " .. BUILD_LABEL,
        TextSize = 10,
        TextColor3 = Color3.fromRGB(72, 90, 112),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 4,
    }, sidebar)

    local navLabels = { "Website", "Support", "Market" }
    for i = 1, #navLabels do
        new("TextLabel", {
            Name = "Nav_" .. navLabels[i],
            Position = UDim2.fromOffset(26, 98 + (i - 1) * 31),
            Size = UDim2.fromOffset(160, 22),
            BackgroundTransparency = 1,
            Font = Enum.Font.Gotham,
            Text = navLabels[i],
            TextSize = 14,
            TextColor3 = Color3.fromRGB(160, 170, 186),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            ZIndex = 4,
        }, sidebar)
    end

    local avatar = new("Frame", {
        Name = "UserAvatar",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 20, 1, -22),
        Size = UDim2.fromOffset(34, 34),
        BackgroundColor3 = Color3.fromRGB(213, 217, 223),
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, sidebar)
    round(avatar, 999)

    new("TextLabel", {
        Name = "UserName",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 64, 1, -27),
        Size = UDim2.fromOffset(130, 24),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        Text = "Edvin4s",
        TextSize = 13,
        TextColor3 = Color3.fromRGB(205, 212, 222),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 4,
    }, sidebar)

    -- Декоративные кнопки окна (как в референсе).
    new("TextLabel", {
        Name = "Minimize",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -58, 0, 13),
        Size = UDim2.fromOffset(22, 22),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = "-",
        TextSize = 16,
        TextColor3 = Color3.fromRGB(205, 212, 222),
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 6,
    }, window)

    new("TextLabel", {
        Name = "CloseButton",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -22, 0, 11),
        Size = UDim2.fromOffset(22, 24),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        Text = "×",
        TextSize = 18,
        TextColor3 = Color3.fromRGB(205, 212, 222),
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 6,
    }, window)

    -- ===== Контент =====
    local content = new("Frame", {
        Name = "Content",
        Position = UDim2.fromOffset(246, 34),
        Size = UDim2.fromOffset(552, 452),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, window)

    new("TextLabel", {
        Name = "Heading",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromOffset(360, 30),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = "Subscription",
        TextSize = 22,
        TextColor3 = Color3.fromRGB(242, 246, 252),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 4,
    }, content)

    new("TextLabel", {
        Name = "Subheading",
        Position = UDim2.fromOffset(0, 35),
        Size = UDim2.fromOffset(360, 20),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        Text = "Available subscriptions",
        TextSize = 13,
        TextColor3 = Color3.fromRGB(128, 142, 162),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 4,
    }, content)

    -- Активная карточка подписки: Roblox вместо CS.
    local planCard = new("Frame", {
        Name = "PlanCard",
        Position = UDim2.fromOffset(0, 82),
        Size = UDim2.fromOffset(552, 74),
        BackgroundColor3 = Color3.fromRGB(14, 22, 35),
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 4,
    }, content)
    round(planCard, 8)
    local planStroke = addStroke(planCard, Color3.fromRGB(27, 45, 67), 1, 0.1)

    new("TextLabel", {
        Name = "PlanTitle",
        Position = UDim2.fromOffset(16, 10),
        Size = UDim2.fromOffset(400, 22),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = "Roblox",
        TextSize = 15,
        TextColor3 = Color3.fromRGB(240, 245, 252),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 5,
    }, planCard)

    new("TextLabel", {
        Name = "PlanSubtitle",
        Position = UDim2.fromOffset(16, 36),
        Size = UDim2.fromOffset(400, 18),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        Text = "Expires in 16 days",
        TextSize = 12,
        TextColor3 = Color3.fromRGB(142, 155, 174),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 5,
    }, planCard)

    local robloxIcon = new("Frame", {
        Name = "RobloxIcon",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -18, 0.5, 0),
        Size = UDim2.fromOffset(36, 36),
        BackgroundColor3 = Color3.fromRGB(245, 131, 32),
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        ZIndex = 5,
    }, planCard)
    round(robloxIcon, 5)
    local iconScale = new("UIScale", {
        Name = "IconScale",
        Scale = 1,
    }, robloxIcon)

    local robloxMark = new("Frame", {
        Name = "RobloxMark",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(22, 22),
        BackgroundColor3 = Color3.fromRGB(245, 248, 252),
        BorderSizePixel = 0,
        Rotation = 12,
        ZIndex = 6,
    }, robloxIcon)
    round(robloxMark, 2)

    local robloxHole = new("Frame", {
        Name = "RobloxHole",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(10, 10),
        BackgroundColor3 = Color3.fromRGB(245, 131, 32),
        BorderSizePixel = 0,
        Rotation = 12,
        ZIndex = 7,
    }, robloxIcon)
    round(robloxHole, 1)

    local cardTrack = new("Frame", {
        Name = "CardProgressTrack",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 0, 1, 0),
        Size = UDim2.new(1, 0, 0, 2),
        BackgroundColor3 = Color3.fromRGB(18, 31, 47),
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        ZIndex = 6,
    }, planCard)

    local cardFill = new("Frame", {
        Name = "CardProgressFill",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(54, 180, 255),
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        ZIndex = 7,
    }, cardTrack)

    -- Заглушки следующих карточек (размытые блоки как в референсе).
    local function buildPlaceholder(name, top, iconColor)
        local card = new("Frame", {
            Name = name,
            Position = UDim2.fromOffset(0, top),
            Size = UDim2.fromOffset(552, 74),
            BackgroundColor3 = Color3.fromRGB(11, 18, 29),
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            ZIndex = 4,
        }, content)
        round(card, 8)
        addStroke(card, Color3.fromRGB(19, 32, 48), 1, 0.35)

        local titleBlur = new("Frame", {
            Name = "TitleBlur",
            Position = UDim2.fromOffset(16, 18),
            Size = UDim2.fromOffset(132, 20),
            BackgroundColor3 = Color3.fromRGB(54, 66, 84),
            BackgroundTransparency = 0.28,
            BorderSizePixel = 0,
            ZIndex = 5,
        }, card)
        round(titleBlur, 7)

        local subBlur = new("Frame", {
            Name = "SubBlur",
            Position = UDim2.fromOffset(16, 44),
            Size = UDim2.fromOffset(86, 12),
            BackgroundColor3 = Color3.fromRGB(40, 50, 66),
            BackgroundTransparency = 0.36,
            BorderSizePixel = 0,
            ZIndex = 5,
        }, card)
        round(subBlur, 6)

        local iconBlur = new("Frame", {
            Name = "IconBlur",
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -18, 0.5, 0),
            Size = UDim2.fromOffset(34, 34),
            BackgroundColor3 = iconColor,
            BackgroundTransparency = 0.42,
            BorderSizePixel = 0,
            ZIndex = 5,
        }, card)
        round(iconBlur, 6)

        return { title = titleBlur, sub = subBlur, icon = iconBlur }
    end

    local placeholders = {
        buildPlaceholder("Placeholder1", 166, Color3.fromRGB(164, 96, 38)),
        buildPlaceholder("Placeholder2", 250, Color3.fromRGB(112, 54, 48)),
    }

    -- Кнопка INJECT внизу лоадера: загрузка не начинается, пока её не нажмут.
    local injectButton = new("TextButton", {
        Name = "InjectButton",
        Position = UDim2.fromOffset(0, 384),
        Size = UDim2.fromOffset(552, 40),
        BackgroundColor3 = Color3.fromRGB(54, 180, 255),
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Font = Enum.Font.GothamBold,
        Text = "INJECT",
        TextSize = 15,
        TextColor3 = Color3.fromRGB(245, 250, 255),
        ZIndex = 7,
    }, content)
    round(injectButton, 6)
    local injectStroke = addStroke(injectButton, Color3.fromRGB(140, 220, 255), 1, 0.2)

    local loaderStatus = new("TextLabel", {
        Name = "LoaderStatus",
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, 0, 1, 0),
        Size = UDim2.fromOffset(360, 18),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        Text = "WAITING FOR INJECT  •  0%",
        TextSize = 11,
        TextColor3 = Color3.fromRGB(86, 104, 126),
        TextXAlignment = Enum.TextXAlignment.Right,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 5,
    }, content)

    local function statusFor(progress)
        if progress >= 1 then
            return "READY"
        elseif progress < 0.25 then
            return "INITIALIZING RUNTIME"
        elseif progress < 0.55 then
            return "LOADING MODULES"
        elseif progress < 0.82 then
            return "APPLYING SETTINGS"
        end
        return "FINALIZING"
    end

    local function applyVisual(elapsed, progress)
        local waiting = not state.injected
        local eased = waiting and 0 or (progress * progress * (3 - 2 * progress))
        local percent = math.floor(eased * 100 + 0.5)
        local stage = waiting and "WAITING FOR INJECT" or statusFor(eased)
        state.status = stage

        cardFill.Size = UDim2.new(eased, 0, 1, 0)
        loaderStatus.Text = string.format("%s  •  %d%%", stage, percent)

        local intro = math.clamp(elapsed / 0.3, 0, 1)
        windowScale.Scale = 0.965 + 0.035 * (1 - (1 - intro) ^ 3)
        iconScale.Scale = 1 + 0.035 * math.sin(elapsed * 5)
        planStroke.Transparency = 0.22 + 0.12 * math.sin(elapsed * 3)
        if waiting then
            local buttonPulse = 0.5 + 0.5 * math.sin(elapsed * 4)
            injectStroke.Transparency = 0.16 + 0.22 * buttonPulse
            injectButton.BackgroundColor3 = Color3.fromRGB(
                math.floor(48 + 16 * buttonPulse),
                math.floor(168 + 22 * buttonPulse),
                math.floor(244 + 11 * buttonPulse)
            )
        end

        for i = 1, #placeholders do
            local item = placeholders[i]
            local pulse = 0.5 + 0.5 * math.sin(elapsed * 2.4 + (i - 1) * 1.5)
            item.title.BackgroundTransparency = 0.26 + 0.12 * pulse
            item.sub.BackgroundTransparency = 0.34 + 0.12 * pulse
            item.icon.BackgroundTransparency = 0.40 + 0.10 * pulse
        end
    end

    local function finish()
        if state.finished then
            return
        end
        state.finished = true
        state.active = false
        state.fading = false
        state.progress = 1
        root.Visible = false
        root.GroupTransparency = 1
        loaderGui.Enabled = false
    end

    local function update(dt)
        if state.finished then
            return
        end
        dt = tonumber(dt) or 0
        if dt < 0 then
            dt = 0
        end
        state.elapsed = state.elapsed + dt

        -- До нажатия INJECT прогресс стоит на 0%: анимируется только ожидание.
        if not state.injected then
            state.progress = 0
            state.fading = false
            root.GroupTransparency = 0
            applyVisual(state.elapsed, 0)
            return
        end

        if state.elapsed >= TOTAL_TIME then
            finish()
            return
        end

        local progress = math.clamp(state.elapsed / LOAD_TIME, 0, 1)
        state.progress = progress
        if state.elapsed > LOAD_TIME then
            state.fading = true
            root.GroupTransparency = math.clamp((state.elapsed - LOAD_TIME) / FADE_TIME, 0, 1)
        else
            state.fading = false
            root.GroupTransparency = 0
        end
        applyVisual(state.elapsed, progress)
    end

    local function inject()
        if state.finished or state.injected then
            return false
        end
        state.injected = true
        state.elapsed = 0
        state.progress = 0
        state.fading = false
        state.status = "INITIALIZING RUNTIME"
        injectButton.Active = false
        injectButton.Visible = false
        injectButton.Text = "INJECTING..."
        applyVisual(0, 0)
        return true
    end

    local function skip()
        finish()
    end

    loaderGui.Enabled = true
    root.Visible = true
    root.GroupTransparency = 0
    applyVisual(0, 0)

    -- Короткий boot-звук в момент появления экрана загрузки.
    pcall(XenoRageUI.playBoot)

    injectButton.MouseEnter:Connect(XenoRageRuntime.safe(function()
        if not state.injected and not state.finished then
            injectButton.BackgroundColor3 = Color3.fromRGB(88, 196, 255)
        end
    end))
    injectButton.MouseLeave:Connect(XenoRageRuntime.safe(function()
        if not state.injected and not state.finished then
            injectButton.BackgroundColor3 = Color3.fromRGB(54, 180, 255)
        end
    end))
    injectButton.MouseButton1Click:Connect(XenoRageRuntime.safe(function()
        pcall(inject)
    end))

    XenoRageLoader.isActive = function()
        return state.active
    end
    XenoRageLoader.isFading = function()
        return state.fading
    end
    XenoRageLoader.isFinished = function()
        return state.finished
    end
    XenoRageLoader.getProgress = function()
        return state.progress
    end
    XenoRageLoader.getStatus = function()
        return state.status
    end
    XenoRageLoader.isInjected = function()
        return state.injected
    end
    XenoRageLoader.isWaiting = function()
        return not state.injected and not state.finished
    end
    XenoRageLoader.getInjectButton = function()
        return injectButton
    end
    XenoRageLoader.getGui = function()
        return loaderGui
    end
    XenoRageLoader.getDuration = function()
        return LOAD_TIME
    end
    XenoRageLoader.getFadeDuration = function()
        return FADE_TIME
    end
    XenoRageLoader.update = update
    XenoRageLoader.inject = inject
    XenoRageLoader.skip = skip
end

-- FOV circle аимбота: центр экрана, радиус в пикселях = Aim FOV (совпадает с логикой наведения).
local aimFovCircle = new("Frame", {
    Name = "AimbotFOVCircle",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    Size = UDim2.fromOffset(aimFov * 2, aimFov * 2),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Active = false,
    Visible = false,
    ZIndex = 0,
}, screenGui)
do
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = aimFovCircle
    -- Rainbow-обводка FOV-круга: цвет задаёт общий XenoRageTheme (синхронно с рамкой окна).
    XenoRageTheme.registerStroke(addStroke(aimFovCircle, GUI.accentBright, 1.5, 0.25), 1.5, 0.25)
end

-- ===================== WATERMARK =====================
-- Плашка в левом верхнем углу: имя хаба (neverlose), ник игрока и FPS.
-- Реализация в отдельном блоке, чтобы не увеличивать число локальных переменных основного чанка Luau.

XenoRageWatermark = {}

do
    local WATERMARK_FPS_WINDOW = 0.25

    local function playerNickname()
        local displayName = localPlayer.DisplayName
        if type(displayName) == "string" and displayName ~= "" then
            return displayName
        end
        local playerName = localPlayer.Name
        if type(playerName) == "string" and playerName ~= "" then
            return playerName
        end
        return "Player"
    end

    local watermark = new("Frame", {
        Name = "Watermark",
        Position = UDim2.fromOffset(12, 12),
        Size = UDim2.fromOffset(348, 30),
        BackgroundColor3 = GUI.bg,
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        Active = false,
        ClipsDescendants = true,
        ZIndex = 40,
    }, screenGui)
    round(watermark, 6)
    addStroke(watermark, GUI.cardBorder, 1, 0.1)

    new("Frame", {
        Name = "Accent",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromOffset(3, 30),
        BackgroundColor3 = GUI.accentBright,
        BorderSizePixel = 0,
        ZIndex = 41,
    }, watermark)

    local hubLabel = new("TextLabel", {
        Name = "Hub",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(13, 0),
        Size = UDim2.fromOffset(86, 30),
        Font = Enum.Font.GothamBlack,
        Text = "neverlose",
        TextSize = 14,
        TextColor3 = GUI.accentBright,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 42,
    }, watermark)

    new("Frame", {
        Name = "NickDivider",
        Position = UDim2.fromOffset(104, 9),
        Size = UDim2.fromOffset(1, 12),
        BackgroundColor3 = GUI.separator,
        BorderSizePixel = 0,
        ZIndex = 41,
    }, watermark)

    local nickLabel = new("TextLabel", {
        Name = "Nick",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(115, 0),
        Size = UDim2.fromOffset(150, 30),
        Font = Enum.Font.GothamBold,
        Text = playerNickname(),
        TextSize = 13,
        TextColor3 = GUI.text,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 42,
    }, watermark)

    new("Frame", {
        Name = "FpsDivider",
        Position = UDim2.fromOffset(270, 9),
        Size = UDim2.fromOffset(1, 12),
        BackgroundColor3 = GUI.separator,
        BorderSizePixel = 0,
        ZIndex = 41,
    }, watermark)

    local fpsLabel = new("TextLabel", {
        Name = "FPS",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(281, 0),
        Size = UDim2.fromOffset(57, 30),
        Font = Enum.Font.GothamBold,
        Text = "60 FPS",
        TextSize = 13,
        TextColor3 = GUI.text,
        TextXAlignment = Enum.TextXAlignment.Right,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 42,
    }, watermark)

    local lastNickname = nickLabel.Text
    local fpsElapsed = 0
    local fpsFrames = 0
    local lastFps = 60

    local function setFps(value)
        local fps = math.clamp(math.floor(value + 0.5), 0, 999)
        if fps ~= lastFps then
            lastFps = fps
            fpsLabel.Text = tostring(fps) .. " FPS"
        end
    end

    local function updateWatermark(dt)
        local nickname = playerNickname()
        if nickname ~= lastNickname then
            lastNickname = nickname
            nickLabel.Text = nickname
        end

        dt = tonumber(dt)
        if not dt or dt <= 0 then
            return
        end
        fpsElapsed = fpsElapsed + dt
        fpsFrames = fpsFrames + 1
        if fpsElapsed >= WATERMARK_FPS_WINDOW then
            setFps(fpsFrames / fpsElapsed)
            fpsElapsed = 0
            fpsFrames = 0
        end
    end

    XenoRageWatermark.update = updateWatermark
    XenoRageWatermark.getFps = function()
        return lastFps
    end
    XenoRageWatermark.getNickname = function()
        return lastNickname
    end
    XenoRageWatermark.setVisible = function(visible)
        local show = visible and true or false
        if watermark.Visible ~= show then
            watermark.Visible = show
        end
    end
    XenoRageWatermark.isVisible = function()
        return watermark.Visible ~= false
    end
end

local viewport = Vector2.new(1280, 720)
if Workspace.CurrentCamera then
    viewport = Workspace.CurrentCamera.ViewportSize
end

local WIN_W = math.min(860, math.max(540, math.floor(viewport.X - 48)))
local WIN_H = math.min(544, math.max(432, math.floor(viewport.Y - 48)))
local SIDEBAR_W = 190
local TOPBAR_H = 58
local CONTENT_W = WIN_W - SIDEBAR_W - 1
local CONTENT_H = WIN_H - TOPBAR_H - 1

local window = new("Frame", {
    Name = "NeverloseWindow",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(WIN_W, WIN_H),
    BackgroundColor3 = GUI.bg,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Active = true,
    Selectable = true,
}, menuGui)
-- Более плавные, скруглённые углы хаба и тонкая rainbow-рамка,
-- переливающаяся синхронно с FOV-кругом (общий XenoRageTheme).
round(window, 14)
XenoRageTheme.registerStroke(addStroke(window, GUI.cardBorder, 1.5, 0.05), 1.5, 0.05)

-- ===================== DIM OVERLAY И ФОКУС МЕНЮ =====================
-- При открытии меню (Delete) игра слегка затемняется полноэкранным оверлеем,
-- который лежит под меню и перехватывает клики, а фокус сразу переходит на окно хаба.

XenoRageMenu = {}

do
    local dimGui = createScreenGui("XenoRage_Dim", 1900)
    dimGui.Enabled = false

    local overlay = new("TextButton", {
        Name = "DimOverlay",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = 0.62,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "",
        Active = true,
        ZIndex = 1,
    }, dimGui)

    local open = false
    local guiService = nil
    pcall(function()
        guiService = game:GetService("GuiService")
    end)

    local function focusHub()
        local selected = false
        if guiService then
            pcall(function()
                window.Selectable = true
                guiService.SelectedObject = window
                selected = guiService.SelectedObject == window
            end)
        end
        pcall(function()
            if type(window.CaptureFocus) == "function" then
                window:CaptureFocus()
            end
        end)
        return selected
    end

    local function clearFocus()
        pcall(function()
            if guiService and guiService.SelectedObject == window then
                guiService.SelectedObject = nil
            end
        end)
    end

    -- Клик по затемнению не проваливается в игру и возвращает фокус на хаб.
    overlay.MouseButton1Click:Connect(XenoRageRuntime.safe(function()
        if open then
            focusHub()
        end
    end))

    function XenoRageMenu.isOpen()
        return open
    end

    function XenoRageMenu.setOpen(value)
        open = value and true or false
        menuGui.Enabled = open
        dimGui.Enabled = open
        overlay.Visible = open
        if open then
            focusHub()
        else
            clearFocus()
        end
        if XenoRageGlow then
            pcall(XenoRageGlow.setVisible, open)
        end
        return open
    end

    function XenoRageMenu.focus()
        if not open then
            return false
        end
        return focusHub()
    end

    function XenoRageMenu.isFocused()
        return open and guiService ~= nil and guiService.SelectedObject == window
    end

    function XenoRageMenu.getOverlay()
        return overlay
    end

    function XenoRageMenu.getGui()
        return dimGui
    end
end

-- ===================== AMBIENT GLOW-ФОН =====================
-- За окном меню медленно плавают три мягких цветных пятна (оранжевое, фиолетовое
-- и розово-фиолетовое). «Размытие» сделано стопкой полупрозрачных круглых слоёв:
-- суммарная плотность центра очень мала (~10%), поэтому фон почти незаметен и не мешает UI.
-- Показывается только при открытом меню, лежит между затемнением (1900) и меню (2000).

XenoRageGlow = {}

do
    local glowGui = createScreenGui("XenoRage_Glow", 1950)
    glowGui.Enabled = false

    local root = new("Frame", {
        Name = "AmbientGlow",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Active = false,
        ClipsDescendants = false,
        ZIndex = 1,
    }, glowGui)

    local LAYERS = 12
    local function makeBlob(name, color, sizePx, offsetX, offsetY)
        local blob = new("Frame", {
            Name = name,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, offsetX, 0.5, offsetY),
            Size = UDim2.fromOffset(sizePx, sizePx),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Active = false,
            ZIndex = 1,
        }, root)

        -- Внешние слои крупнее и прозрачнее, внутренние — меньше и плотнее.
        for i = 1, LAYERS do
            local t = (i - 1) / (LAYERS - 1)
            local scale = 0.26 + 0.74 * t
            local alpha = 0.0135 * (1 - t * 0.72)
            local layer = new("Frame", {
                Name = "Layer" .. i,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromScale(scale, scale),
                BackgroundColor3 = color,
                BackgroundTransparency = 1 - alpha,
                BorderSizePixel = 0,
                Active = false,
                ZIndex = 1,
            }, blob)
            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(1, 0)
            corner.Parent = layer
        end
        return blob
    end

    local specs = {
        {
            name = "GlowBlob_Orange",
            color = Color3.fromRGB(255, 138, 60),
            size = 320,
            x = -math.floor(WIN_W * 0.42),
            y = -math.floor(WIN_H * 0.34),
            ampX = 34,
            ampY = 22,
            speed = 0.26,
            phase = 0.4,
        },
        {
            name = "GlowBlob_Purple",
            color = Color3.fromRGB(145, 80, 255),
            size = 340,
            x = math.floor(WIN_W * 0.42),
            y = math.floor(WIN_H * 0.34),
            ampX = 38,
            ampY = 24,
            speed = 0.22,
            phase = 2.3,
        },
        {
            name = "GlowBlob_Magenta",
            color = Color3.fromRGB(224, 92, 205),
            size = 280,
            x = math.floor(WIN_W * 0.34),
            y = -math.floor(WIN_H * 0.38),
            ampX = 28,
            ampY = 18,
            speed = 0.19,
            phase = 4.1,
        },
    }

    local blobStates = {}
    for i = 1, #specs do
        local spec = specs[i]
        local blob = makeBlob(spec.name, spec.color, spec.size, spec.x, spec.y)
        blobStates[i] = { blob = blob, spec = spec }
    end

    local elapsed = 0
    local visible = false

    local function update(dt)
        if not visible then
            return
        end
        dt = tonumber(dt) or 0
        if dt < 0 then
            dt = 0
        end
        elapsed = (elapsed + dt) % 3600
        -- Пятна следуют за окном меню (если его перетащили) и плавают вокруг него.
        local wp = window.Position
        for i = 1, #blobStates do
            local entry = blobStates[i]
            local spec = entry.spec
            local px = spec.x + math.sin(elapsed * spec.speed + spec.phase) * spec.ampX
            local py = spec.y + math.cos(elapsed * spec.speed * 0.83 + spec.phase * 1.3) * spec.ampY
            entry.blob.Position = UDim2.new(wp.X.Scale, wp.X.Offset + px, wp.Y.Scale, wp.Y.Offset + py)
        end
    end

    local function setVisible(value)
        visible = value and true or false
        glowGui.Enabled = visible
        if visible then
            update(0)
        end
        return visible
    end

    XenoRageGlow.setVisible = setVisible
    XenoRageGlow.isVisible = function() return visible end
    XenoRageGlow.update = update
    XenoRageGlow.getGui = function() return glowGui end
    XenoRageGlow.getRoot = function() return root end
    XenoRageGlow.getBlobs = function() return blobStates end
    XenoRageGlow.layerCount = LAYERS
end

-- ===================== SIDEBAR =====================

local sidebar = new("Frame", {
    Name = "Sidebar",
    Position = UDim2.fromOffset(0, 0),
    Size = UDim2.fromOffset(SIDEBAR_W, WIN_H),
    BackgroundColor3 = GUI.sidebar,
    BorderSizePixel = 0,
    Active = true,
}, window)

local sidebarLine = new("Frame", {
    Name = "Divider",
    Position = UDim2.fromOffset(SIDEBAR_W, 0),
    Size = UDim2.fromOffset(1, WIN_H),
    BackgroundColor3 = GUI.separator,
    BorderSizePixel = 0,
    ZIndex = 5,
}, window)

local logo = new("TextLabel", {
    Name = "Logo",
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(18, 15),
    Size = UDim2.fromOffset(SIDEBAR_W - 36, 32),
    Font = Enum.Font.GothamBlack,
    Text = "NEVERLOSE",
    TextSize = 21,
    TextColor3 = GUI.text,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Center,
    ZIndex = 2,
}, sidebar)

local navEntries = {
    { section = "Aimbot" },
    { id = "ragebot", icon = "⌖", label = "Ragebot" },
    { id = "target",  icon = "◎", label = "Target" },
    { id = "spinbot", icon = "↻", label = "Spinbot" },
    { section = "Visuals" },
    { id = "players", icon = "●", label = "Players" },
    { id = "view",    icon = "◈", label = "View" },
    { id = "ambience", icon = "☀", label = "Ambience" },
    { id = "hitmarker", icon = "✚", label = "Hitmarker" },
    { section = "Miscellaneous" },
    { id = "main",    icon = "✦", label = "Main" },
    { id = "teleport", icon = "↗", label = "Teleport" },
    { id = "configs", icon = "⚙", label = "Configs" },
}

local topbarH = TOPBAR_H
local content = new("Frame", {
    Name = "Content",
    Position = UDim2.fromOffset(SIDEBAR_W + 1, TOPBAR_H),
    Size = UDim2.fromOffset(CONTENT_W, CONTENT_H),
    BackgroundTransparency = 1,
    ClipsDescendants = true,
    ZIndex = 1,
}, window)

local topbar = new("Frame", {
    Name = "Topbar",
    Position = UDim2.fromOffset(SIDEBAR_W + 1, 0),
    Size = UDim2.fromOffset(CONTENT_W, TOPBAR_H),
    BackgroundColor3 = GUI.topbar,
    BorderSizePixel = 0,
    Active = true,
    ZIndex = 2,
}, window)

local topbarLine = new("Frame", {
    Name = "Divider",
    Position = UDim2.fromOffset(SIDEBAR_W + 1, TOPBAR_H),
    Size = UDim2.fromOffset(CONTENT_W, 1),
    BackgroundColor3 = GUI.separator,
    BorderSizePixel = 0,
    ZIndex = 6,
}, window)

local toastSerial = 0
local toast = new("TextLabel", {
    Name = "Toast",
    BackgroundTransparency = 1,
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    Size = UDim2.fromOffset(340, 24),
    Font = Enum.Font.GothamBold,
    Text = "",
    TextSize = 12,
    TextColor3 = GUI.accentBright,
    TextTransparency = 1,
    TextXAlignment = Enum.TextXAlignment.Center,
    ZIndex = 8,
}, topbar)

local function showToast(message)
    toastSerial = toastSerial + 1
    local serial = toastSerial
    toast.Text = message
    toast.TextTransparency = 0
    task.delay(1.6, function()
        if toastSerial == serial then
            toast.TextTransparency = 1
        end
    end)
end

-- ===================== STATE HELPERS =====================

local refreshers = {}
local function addRefresher(fn)
    refreshers[#refreshers + 1] = fn
end

addRefresher(function()
    local diameter = math.floor(aimFov * 2 + 0.5)
    aimFovCircle.Size = UDim2.fromOffset(diameter, diameter)
    aimFovCircle.Visible = aimbotEnabled and CONFIG.ShowAimFov == true
end)

local function refreshAllUI()
    for i = 1, #refreshers do
        -- Ошибка в одном элементе интерфейса не должна прерывать обновление остальных.
        pcall(refreshers[i])
    end
end

local function beginKeybindCapture(actionId)
    if not KEYBIND_TITLES[actionId] then
        return
    end
    if keybindCapture == actionId then
        keybindCapture = nil
        showToast("Keybind cancelled")
    else
        keybindCapture = actionId
        showToast("Press any key or mouse button...")
    end
    refreshAllUI()
end

local function finishKeybindCapture(binding)
    local actionId = keybindCapture
    if not actionId or not binding then
        return
    end
    keybindCapture = nil
    local previous = keybinds[actionId]
    local swappedId = nil
    if not bindingsEqual(previous, binding) then
        local conflictingId = nil
        for otherId, otherBinding in pairs(keybinds) do
            if otherId ~= actionId and bindingsEqual(otherBinding, binding) then
                conflictingId = otherId
                break
            end
        end
        -- Нельзя оставить меню без клавиши: без него не открыть Keybinds и не вернуть бинд.
        if conflictingId == "menu" and previous == nil then
            refreshAllUI()
            showToast("Key is reserved for Menu")
            return
        end
        if conflictingId then
            keybinds[conflictingId] = previous
            swappedId = conflictingId
        end
        keybinds[actionId] = binding
    end
    refreshAllUI()
    local title = KEYBIND_TITLES[actionId] or actionId
    if swappedId then
        showToast(string.format("%s: %s (swapped with %s)",
            title, bindingLabel(binding), KEYBIND_TITLES[swappedId] or swappedId))
    else
        showToast(string.format("%s bound to %s", title, bindingLabel(binding)))
    end
end

-- ===================== CLICK TELEPORT (ПО КАМЕРЕ) =====================
-- Телепорт в точку, куда смотрит камера, по настраиваемой клавише/кнопке мыши
-- (Keybinds -> Click Teleport). Луч идёт из центра экрана, персонаж ставится над
-- найденной поверхностью вдоль нормали, скорость обнуляется.

XenoRageClickTeleport = {}

do
local function initClickTeleport()
    local TELEPORT_RANGE = 1000
    local TELEPORT_LIFT = 3.1

    local function getAimRay()
        local camera = Workspace.CurrentCamera
        if not camera then
            return nil
        end
        local origin = camera.CFrame.Position
        local direction = camera.CFrame.LookVector
        local viewport = camera.ViewportSize
        if viewport and viewport.X > 0 and viewport.Y > 0 then
            local okRay, ray = pcall(function()
                return camera:ViewportPointToRay(viewport.X / 2, viewport.Y / 2)
            end)
            if okRay and ray ~= nil and ray.Origin ~= nil and ray.Direction ~= nil then
                origin = ray.Origin
                direction = ray.Direction
            end
        end
        local magnitude = direction.Magnitude
        if magnitude > 1e-6 then
            direction = direction / magnitude
        end
        return origin, direction
    end

    local function teleportToLook()
        local character = localPlayer.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not character or not root or not humanoid or humanoid.Health <= 0 then
            showToast("You need to be alive")
            return false
        end

        local origin, direction = getAimRay()
        if not origin or not direction or direction.Magnitude <= 1e-6 then
            showToast("Camera unavailable")
            return false
        end

        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { character }
        params.IgnoreWater = true

        local ok, result = pcall(function()
            return Workspace:Raycast(origin, direction * TELEPORT_RANGE, params)
        end)
        if not ok then
            showToast("Teleport raycast failed")
            return false
        end
        if not result or not result.Position then
            showToast("No surface in sight")
            return false
        end

        local normal = result.Normal
        if not normal or normal.Magnitude < 1e-3 then
            normal = Vector3.new(0, 1, 0)
        else
            normal = normal.Unit
        end

        -- Смещение вдоль нормали поднимает HumanoidRootPart над полом и выносит его из стены.
        local destination = CFrame.new(result.Position + normal * TELEPORT_LIFT)
        local moved = pcall(function()
            root.CFrame = destination
        end)
        if not moved then
            local okPivot = pcall(function()
                character:PivotTo(destination)
            end)
            if not okPivot then
                showToast("Teleport failed")
                return false
            end
        end
        pcall(function()
            root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        end)
        pcall(function()
            root.Velocity = Vector3.new(0, 0, 0)
        end)
        showToast("Teleported to point")
        return true
    end

    XenoRageClickTeleport.teleportToLook = teleportToLook
end

initClickTeleport()
end

-- ===================== HITMARKER =====================
-- Крестик и вспышка при попадании + выбор звука (Bubble / Neverlose / Skeet).
-- Попадание определяется по выстрелу (ЛКМ или Triggerbot): луч из центра экрана
-- или враг под прицелом; дополнительно ловим падение HP врага сразу после выстрела.

XenoRageHitmarker = {}

do
    local CROSSHAIR_OPTIONS = { "X", "Cross", "Diamond", "Circle", "None" }
    local FLASH_OPTIONS = { "Burst", "Soft", "Ring", "None" }
    local SOUND_OPTIONS = { "None", "Bubble", "Neverlose", "Skeet" }
    local SOUND_IDS = {
        Bubble = "rbxassetid://17208204604",
        Neverlose = "rbxassetid://139452805868562",
        Skeet = "rbxassetid://83717596220569",
    }
    local HIT_DURATION = 0.35
    local HIT_COOLDOWN = 0.02
    local SHOT_RANGE = 1000
    local DAMAGE_CONFIRM_WINDOW = 1.5

    local function contains(list, value)
        for i = 1, #list do
            if list[i] == value then
                return true
            end
        end
        return false
    end

    local function optionOrDefault(list, value, fallback)
        if contains(list, value) then
            return value
        end
        return fallback
    end

    local state = {
        enabled = CONFIG.HitmarkerEnabled ~= false,
        crosshair = optionOrDefault(CROSSHAIR_OPTIONS, CONFIG.HitmarkerCrosshair, "X"),
        flash = optionOrDefault(FLASH_OPTIONS, CONFIG.HitmarkerFlash, "Burst"),
        sound = optionOrDefault(SOUND_OPTIONS, CONFIG.HitmarkerSound, "Bubble"),
        active = false,
        elapsed = 0,
        clock = 0,
        cooldownUntil = 0,
        awaitingDamageUntil = nil,
        lastHitPlayer = nil,
        hitCount = 0,
        lastPlayedSound = nil,
        firing = false,
        firingUntil = 0,
        shotClock = -10,
    }

    -- Отдельный ScreenGui поверх ESP, но под меню (у меню DisplayOrder = 2000).
    local hitGui = createScreenGui("XenoRage_Hitmarker", 1500)
    hitGui.Enabled = true
    local root = new("Frame", {
        Name = "Hitmarker",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(0, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 10,
    }, hitGui)

    local flashDisc = new("Frame", {
        Name = "Disc",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromOffset(26, 26),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.2,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 11,
    }, root)
    round(flashDisc, 999)

    local flashRing = new("Frame", {
        Name = "Ring",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromOffset(36, 36),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 11,
    }, root)
    round(flashRing, 999)
    local flashRingStroke = addStroke(flashRing, Color3.fromRGB(255, 255, 255), 3, 0)

    local crossRoot = new("Frame", {
        Name = "Crosshair",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromOffset(0, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 12,
    }, root)

    local lines = {}
    for i = 1, 4 do
        lines[i] = new("Frame", {
            Name = "Line" .. i,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset(0, 0),
            Size = UDim2.fromOffset(13, 3),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            Visible = false,
            ZIndex = 13,
        }, crossRoot)
        -- Тёмная обводка, чтобы белый крестик был виден и на светлом фоне.
        addStroke(lines[i], Color3.fromRGB(0, 0, 0), 1, 0.35)
    end

    local circleRing = new("Frame", {
        Name = "CircleRing",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromOffset(38, 38),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 13,
    }, crossRoot)
    round(circleRing, 999)
    local circleStroke = addStroke(circleRing, Color3.fromRGB(255, 255, 255), 3, 0)

    -- Звук держим в SoundService отдельными заранее созданными Sound-объектами:
    -- так звук не зависит от PlayerGui/gethui и не пропадает из-за смены SoundId
    -- в момент выстрела. PlayLocalSound — основной путь, :Play() — запасной.
    local soundService = nil
    pcall(function()
        soundService = game:GetService("SoundService")
    end)
    local soundPlayers = {}
    local soundList = {}
    for _, soundName in ipairs(SOUND_OPTIONS) do
        local id = SOUND_IDS[soundName]
        if id then
            local s = Instance.new("Sound")
            s.Name = "HitSound"
            s.Volume = 0.6
            s.PlaybackSpeed = 1
            s.Looped = false
            s.SoundId = id
            local parented = pcall(function()
                s.Parent = soundService or hitGui
            end)
            if not parented then
                s.Parent = hitGui
            end
            soundPlayers[soundName] = s
            soundList[#soundList + 1] = s
        end
    end
    pcall(function()
        task.spawn(function()
            local contentProvider = game:GetService("ContentProvider")
            if contentProvider and contentProvider.PreloadAsync then
                pcall(function()
                    contentProvider:PreloadAsync(soundList)
                end)
            end
        end)
    end)

    local function playHitSound()
        local soundName = state.sound
        local s = soundPlayers[soundName]
        if not s then
            return
        end
        state.lastPlayedSound = soundName
        pcall(function()
            s.Volume = 0.6
            s.PlaybackSpeed = 1
            s.TimePosition = 0
        end)
        local played = false
        if soundService and type(soundService.PlayLocalSound) == "function" then
            played = pcall(function()
                soundService:PlayLocalSound(s)
            end)
        end
        if not played then
            played = pcall(function()
                s:Play()
            end)
            if not played then
                pcall(function()
                    s.Playing = true
                end)
            end
        end
    end

    local function setLine(line, x, y, w, h, rotation, alpha)
        line.Position = UDim2.fromOffset(x, y)
        line.Size = UDim2.fromOffset(w, h)
        line.Rotation = rotation
        line.BackgroundTransparency = 1 - alpha
    end

    local function applyVisual(elapsed)
        local p = math.clamp(elapsed / HIT_DURATION, 0, 1)
        local fade = 1
        if p > 0.35 then
            fade = math.clamp(1 - (p - 0.35) / 0.65, 0, 1)
        end
        local pop = 1 - (1 - p) * (1 - p)
        local scale = 0.85 + 0.35 * pop
        local gap = 5 * scale
        local len = 13 * scale
        local thick = 3
        local style = state.crosshair

        local linesVisible = style == "X" or style == "Cross" or style == "Diamond"
        for i = 1, 4 do
            lines[i].Visible = linesVisible
        end
        circleRing.Visible = style == "Circle"

        if style == "X" then
            local d = gap + len * 0.3536
            setLine(lines[1], -d, -d, len, thick, 45, fade)
            setLine(lines[2], d, -d, len, thick, -45, fade)
            setLine(lines[3], -d, d, len, thick, -45, fade)
            setLine(lines[4], d, d, len, thick, 45, fade)
        elseif style == "Cross" then
            local off = gap + len * 0.5
            setLine(lines[1], 0, -off, thick, len, 0, fade)
            setLine(lines[2], off, 0, len, thick, 0, fade)
            setLine(lines[3], -off, 0, len, thick, 0, fade)
            setLine(lines[4], 0, off, thick, len, 0, fade)
        elseif style == "Diamond" then
            local dLen = 20 * scale
            local s = dLen * 0.3536
            setLine(lines[1], -s, -s, dLen, thick, -45, fade)
            setLine(lines[2], s, -s, dLen, thick, 45, fade)
            setLine(lines[3], -s, s, dLen, thick, 45, fade)
            setLine(lines[4], s, s, dLen, thick, -45, fade)
        end
        if style == "Circle" then
            local size = math.floor(38 * scale + 0.5)
            circleRing.Size = UDim2.fromOffset(size, size)
            circleStroke.Transparency = 1 - fade
        end

        local fp = math.clamp(elapsed / (HIT_DURATION * 0.9), 0, 1)
        local flashStyle = state.flash
        local showDisc = flashStyle == "Soft" or flashStyle == "Burst"
        local showRing = flashStyle == "Ring" or flashStyle == "Burst"
        flashDisc.Visible = showDisc
        flashRing.Visible = showRing
        if showDisc then
            local dSize = math.floor(26 + 30 * fp + 0.5)
            flashDisc.Size = UDim2.fromOffset(dSize, dSize)
            flashDisc.BackgroundTransparency = math.clamp(0.18 + 0.72 * fp, 0, 1)
        end
        if showRing then
            local rSize = math.floor(36 + 38 * fp + 0.5)
            flashRing.Size = UDim2.fromOffset(rSize, rSize)
            flashRingStroke.Transparency = math.clamp(0.05 + 0.9 * fp, 0, 1)
            flashRingStroke.Thickness = 3 - fp
        end
        root.Visible = state.active
    end

    local function trigger(player, withSound)
        if not state.enabled then
            return false
        end
        if state.clock < state.cooldownUntil then
            return false
        end
        state.cooldownUntil = state.clock + HIT_COOLDOWN
        state.shotClock = state.clock
        state.active = true
        state.elapsed = 0
        state.lastHitPlayer = player
        state.hitCount = state.hitCount + 1
        applyVisual(0)
        if withSound ~= false then
            playHitSound()
        end
        return true
    end

    local function getIgnoredInstances()
        local ignore = {}
        local character = localPlayer.Character
        if character then
            ignore[1] = character
        end
        return ignore
    end

    local function castRay(origin, direction)
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = getIgnoredInstances()
        params.IgnoreWater = true
        local ok, result = pcall(function()
            return Workspace:Raycast(origin, direction, params)
        end)
        if ok and result and result.Instance then
            return result.Instance
        end
        return nil
    end

    -- Hitmarker — это просто обратная связь о попадании, поэтому он реагирует на
    -- любого другого игрока (даже союзника по команде), а не только на «врага».
    local function enemyFromPart(part)
        if not part then
            return nil
        end
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= localPlayer then
                local character = player.Character
                if character and character.Parent and part:IsDescendantOf(character) then
                    local humanoid = character:FindFirstChildOfClass("Humanoid")
                    if humanoid and humanoid.Health > 0 then
                        return player
                    end
                end
            end
        end
        return nil
    end

    local function getAimRay()
        local camera = Workspace.CurrentCamera
        if not camera then
            return nil
        end
        local origin = camera.CFrame.Position
        local direction = camera.CFrame.LookVector
        local viewport = camera.ViewportSize
        if viewport and viewport.X > 0 and viewport.Y > 0 then
            local okRay, ray = pcall(function()
                return camera:ViewportPointToRay(viewport.X / 2, viewport.Y / 2)
            end)
            if okRay and ray ~= nil and ray.Origin ~= nil and ray.Direction ~= nil then
                origin = ray.Origin
                direction = ray.Direction
            end
        end
        return origin, direction, camera
    end

    local function getMouseRef()
        local ok, mouse = pcall(function()
            return localPlayer:GetMouse()
        end)
        if ok then
            return mouse
        end
        return nil
    end

    -- aimX/aimY — точка прицеливания на экране (курсор мыши), по умолчанию центр экрана.
    local function findEnemyByScreen(origin, camera, aimX, aimY)
        if not camera then
            return nil
        end
        local viewport = camera.ViewportSize
        if not viewport or viewport.X <= 0 or viewport.Y <= 0 then
            return nil
        end
        local centerX = aimX or (viewport.X / 2)
        local centerY = aimY or (viewport.Y / 2)
        local fovRad = math.rad(tonumber(camera.FieldOfView) or 70)
        local focal = (viewport.Y / 2) / math.tan(fovRad / 2)
        local bestPlayer = nil
        local bestDist = math.huge
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= localPlayer then
                local character = player.Character
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                if character and character.Parent and humanoid and humanoid.Health > 0 then
                    local okDesc, descendants = pcall(function()
                        return character:GetDescendants()
                    end)
                    if okDesc and descendants then
                        for i = 1, #descendants do
                            local part = descendants[i]
                            if part:IsA("BasePart") then
                                local partPos = part.Position
                                local dist3 = (partPos - origin).Magnitude
                                if dist3 > 0.05 and dist3 <= SHOT_RANGE then
                                    local okScreen, screen = pcall(function()
                                        return camera:WorldToViewportPoint(partPos)
                                    end)
                                    if okScreen and screen and screen.Z and screen.Z > 0 then
                                        local dx = screen.X - centerX
                                        local dy = screen.Y - centerY
                                        local dist2 = math.sqrt(dx * dx + dy * dy)
                                        local size = part.Size or Vector3.new(1, 1, 1)
                                        local maxDim = math.max(size.X, size.Y, size.Z)
                                        local radiusPx = maxDim * 0.5 * focal / math.max(screen.Z, 0.1)
                                        local tolerance = math.clamp(radiusPx + 6, 10, 150)
                                        if dist2 <= tolerance and dist2 < bestDist then
                                            local toPart = partPos - origin
                                            local dist = toPart.Magnitude
                                            local blocker = nil
                                            if dist > 0.1 then
                                                blocker = castRay(origin, (toPart / dist) * (dist - 0.05))
                                            end
                                            if not blocker or enemyFromPart(blocker) then
                                                bestDist = dist2
                                                bestPlayer = player
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
        return bestPlayer
    end

    local function findEnemyUnderCrosshair()
        -- 1. Луч из центра экрана (как у Triggerbot).
        local origin, direction, camera = getAimRay()
        if origin and direction then
            local hitPart = castRay(origin, direction * SHOT_RANGE)
            local enemy = enemyFromPart(hitPart)
            if enemy then
                return enemy
            end
            -- Если луч попал в стену/постороннюю деталь, НЕ выходим сразу:
            -- враг может быть с невидимым для Raycast хитбоксом (CanQuery = false),
            -- а луч тогда упирается в геометрию позади него. Проверяем экранный вариант.
        end

        -- 2. Цель под курсором мыши (актуально для стрельбы из третьего лица).
        local mouse = getMouseRef()
        if mouse then
            local okTarget, target = pcall(function()
                return mouse.Target
            end)
            if okTarget and target then
                local enemy = enemyFromPart(target)
                if enemy then
                    return enemy
                end
            end
        end

        -- 3. Экранный поиск: части игроков рядом с точкой прицеливания.
        if origin and camera then
            local aimX, aimY = nil, nil
            if mouse then
                local okPos, mx, my = pcall(function()
                    return mouse.X, mouse.Y
                end)
                if okPos and type(mx) == "number" and type(my) == "number" then
                    aimX, aimY = mx, my
                end
            end
            local enemy = findEnemyByScreen(origin, camera, aimX, aimY)
            if enemy then
                return enemy
            end
            -- Курсор может быть смещён от центра — дополнительно проверяем центр экрана.
            local viewport = camera.ViewportSize
            if aimX and aimY and viewport and (math.abs(aimX - viewport.X / 2) > 4 or math.abs(aimY - viewport.Y / 2) > 4) then
                enemy = findEnemyByScreen(origin, camera, nil, nil)
                if enemy then
                    return enemy
                end
            end
        end
        return nil
    end

    local trackedHealth = {}
    local function resetTrackedHealth()
        for player in pairs(trackedHealth) do
            trackedHealth[player] = nil
        end
    end

    local DAMAGE_SCAN_INTERVAL = 0.04
    local damageScanAccum = 0

    local function seedTrackedHealth()
        resetTrackedHealth()
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= localPlayer then
                local character = player.Character
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                if humanoid then
                    trackedHealth[player] = humanoid.Health
                end
            end
        end
    end

    -- Возвращает true, если у кого-то из игроков упало HP с прошлой проверки.
    -- Вызывается только внутри окна подтверждения попадания и не чаще 25 раз в секунду.
    local function scanDamage()
        local damaged = false
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= localPlayer then
                local character = player.Character
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                if humanoid then
                    local hp = humanoid.Health
                    local prev = trackedHealth[player]
                    if prev ~= nil and prev > 0 and hp < prev - 0.001 then
                        damaged = true
                    end
                    trackedHealth[player] = hp
                else
                    trackedHealth[player] = nil
                end
            end
        end
        return damaged
    end

    -- Выстрел засчитывается и без Triggerbot: по клику мыши, по Tool.Activated
    -- (оружия Roblox) и по падению HP цели, пока зажат ЛКМ / идёт окно подтверждения.
    local function processShot()
        if not state.enabled then
            return
        end
        if state.clock - state.shotClock < 0.025 then
            return
        end
        state.shotClock = state.clock
        state.awaitingDamageUntil = nil
        seedTrackedHealth()
        local target = findEnemyUnderCrosshair()
        if target then
            trigger(target)
        else
            damageScanAccum = DAMAGE_SCAN_INTERVAL
            state.awaitingDamageUntil = state.clock + DAMAGE_CONFIRM_WINDOW
        end
    end

    local hookedTools = {}
    local function hookTool(tool)
        if not tool or hookedTools[tool] then
            return
        end
        local okTool, isTool = pcall(function()
            return tool:IsA("Tool")
        end)
        if not okTool or not isTool then
            return
        end
        hookedTools[tool] = true
        local okConnect = pcall(function()
            tool.Activated:Connect(XenoRageRuntime.safe(function()
                processShot()
            end))
        end)
        if not okConnect then
            hookedTools[tool] = nil
        end
    end

    local function hookCharacterTools(character)
        if not character then
            return
        end
        local okChildren, children = pcall(function()
            return character:GetChildren()
        end)
        if okChildren and children then
            for i = 1, #children do
                if children[i].ClassName == "Tool" then
                    hookTool(children[i])
                end
            end
        end
        pcall(function()
            character.DescendantAdded:Connect(XenoRageRuntime.safe(function(child)
                if child and child.ClassName == "Tool" then
                    hookTool(child)
                end
            end))
        end)
    end
    pcall(hookCharacterTools, localPlayer.Character)
    pcall(function()
        localPlayer.CharacterAdded:Connect(XenoRageRuntime.safe(hookCharacterTools))
    end)

    local function isTextBoxFocused()
        local ok, focused = pcall(function()
            return UserInputService:GetFocusedTextBox()
        end)
        return ok and focused ~= nil
    end

    local function setEnabled(value)
        local enabled = value and true or false
        state.enabled = enabled
        if not enabled then
            state.active = false
            state.elapsed = 0
            state.awaitingDamageUntil = nil
            state.firing = false
            state.firingUntil = 0
            root.Visible = false
        end
        resetTrackedHealth()
    end

    local function setCrosshair(value)
        state.crosshair = optionOrDefault(CROSSHAIR_OPTIONS, value, state.crosshair)
        applyVisual(state.active and state.elapsed or 0)
    end

    local function setFlash(value)
        state.flash = optionOrDefault(FLASH_OPTIONS, value, state.flash)
        applyVisual(state.active and state.elapsed or 0)
    end

    local function setSound(value)
        state.sound = optionOrDefault(SOUND_OPTIONS, value, state.sound)
    end

    local function update(dt)
        dt = tonumber(dt) or 0
        if dt < 0 then
            dt = 0
        end
        state.clock = state.clock + dt

        if not state.enabled then
            if state.active then
                state.active = false
                root.Visible = false
            end
            state.awaitingDamageUntil = nil
            state.firing = false
            state.firingUntil = 0
            return
        end

        if state.firing then
            if menuGui.Enabled or keybindCapture or state.clock > state.firingUntil then
                state.firing = false
                state.firingUntil = 0
            end
        end
        if state.awaitingDamageUntil and state.clock > state.awaitingDamageUntil then
            state.awaitingDamageUntil = nil
        end

        if state.firing or state.awaitingDamageUntil then
            damageScanAccum = damageScanAccum + dt
            if damageScanAccum >= DAMAGE_SCAN_INTERVAL then
                damageScanAccum = damageScanAccum % DAMAGE_SCAN_INTERVAL
                if scanDamage() then
                    state.awaitingDamageUntil = nil
                    trigger(nil)
                end
            end
        end

        if state.active then
            state.elapsed = state.elapsed + dt
            if state.elapsed >= HIT_DURATION then
                state.active = false
                state.elapsed = 0
                root.Visible = false
            else
                applyVisual(state.elapsed)
            end
        end
    end

    UserInputService.InputBegan:Connect(XenoRageRuntime.safe(function(input, gameProcessed)
        if not state.enabled or keybindCapture or menuGui.Enabled then
            return
        end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
            return
        end
        if isTextBoxFocused() then
            return
        end
        -- Не отбрасываем клики с gameProcessed: часть игр помечает ЛКМ как
        -- обработанный ввод (ContextActionService/оружие), и тогда хитмаркер
        -- без Triggerbot вообще не срабатывал.
        state.firing = true
        state.firingUntil = state.clock + 15
        processShot()
    end))

    UserInputService.InputEnded:Connect(XenoRageRuntime.safe(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            state.firing = false
            state.firingUntil = 0
        end
    end))

    XenoRageHitmarker.crosshairOptions = CROSSHAIR_OPTIONS
    XenoRageHitmarker.flashOptions = FLASH_OPTIONS
    XenoRageHitmarker.soundOptions = SOUND_OPTIONS
    XenoRageHitmarker.soundIds = SOUND_IDS
    XenoRageHitmarker.isEnabled = function()
        return state.enabled
    end
    XenoRageHitmarker.setEnabled = setEnabled
    XenoRageHitmarker.toggle = function(value)
        if value == nil then
            value = not state.enabled
        end
        setEnabled(value)
    end
    XenoRageHitmarker.getCrosshair = function()
        return state.crosshair
    end
    XenoRageHitmarker.setCrosshair = setCrosshair
    XenoRageHitmarker.getFlash = function()
        return state.flash
    end
    XenoRageHitmarker.setFlash = setFlash
    XenoRageHitmarker.getSound = function()
        return state.sound
    end
    XenoRageHitmarker.setSound = setSound
    XenoRageHitmarker.getSoundId = function()
        return SOUND_IDS[state.sound] or ""
    end
    XenoRageHitmarker.getGui = function()
        return hitGui
    end
    XenoRageHitmarker.isActive = function()
        return state.active
    end
    XenoRageHitmarker.getHitCount = function()
        return state.hitCount
    end
    XenoRageHitmarker.getLastPlayedSound = function()
        return state.lastPlayedSound
    end
    XenoRageHitmarker.getDuration = function()
        return HIT_DURATION
    end
    XenoRageHitmarker.trigger = function(player)
        return trigger(player)
    end
    XenoRageHitmarker.notifyShot = function(player)
        if not state.enabled then
            return false
        end
        return trigger(player)
    end
    XenoRageHitmarker.update = update
end

-- ===================== LOW TEXTURE =====================
-- Реализация вынесена в отдельную функцию, чтобы не превысить лимит локальных переменных Luau (200).
-- Реализация вынесена в отдельную функцию, чтобы не превысить лимит локальных переменных Luau (200).

XenoRageLowTexture = {}

do
local function initLowTexture()
local lowTextureActive = CONFIG.LowTextureEnabled

local LOW_TEXTURE_DISABLE_ENABLED = {
    ParticleEmitter = true,
    Trail = true,
    Beam = true,
    Fire = true,
    Smoke = true,
    Sparkles = true,
    Explosion = true,
    Highlight = true,
    PointLight = true,
    SpotLight = true,
    SurfaceLight = true,
    BloomEffect = true,
    BlurEffect = true,
    ColorCorrectionEffect = true,
    DepthOfFieldEffect = true,
    SunRaysEffect = true,
    Clouds = true,
}

local LOW_TEXTURE_SKY_PROPS = {
    "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp",
    "SunTextureId", "MoonTextureId",
}

local LOW_TEXTURE_SURFACE_PROPS = {
    "ColorMap", "NormalMap", "MetalnessMap", "RoughnessMap",
}

local lowTextureEntries = {}
local lowTextureEntrySet = {}
local lowTextureScanGeneration = 0
local Lighting = game:GetService("Lighting")

local function lowTextureIsNonEmptyContent(value)
    if value == nil then
        return false
    end
    return value ~= "" and tostring(value) ~= ""
end

local function lowTextureAddProp(entry, inst, key, lowValue, needsChange)
    local okGet, current = pcall(function()
        return inst[key]
    end)
    if not okGet or current == nil then
        return
    end
    if needsChange then
        local okCheck, shouldChange = pcall(needsChange, current)
        if not okCheck or not shouldChange then
            return
        end
    elseif current == lowValue then
        return
    end
    local okSet = pcall(function()
        inst[key] = lowValue
    end)
    if okSet then
        entry.props[#entry.props + 1] = { key = key, value = current }
    end
end

local function lowTextureProcessInstance(inst)
    if not inst or lowTextureEntrySet[inst] then
        return
    end
    local okClass, className = pcall(function()
        return inst.ClassName
    end)
    if not okClass or not className then
        return
    end

    local entry = { inst = inst, props = {} }

    if className == "Terrain" then
        lowTextureAddProp(entry, inst, "Decoration", false, function(value)
            return value == true
        end)
        lowTextureAddProp(entry, inst, "WaterWaveSize", 0, function(value)
            return type(value) == "number" and value > 0
        end)
        lowTextureAddProp(entry, inst, "WaterWaveSpeed", 0, function(value)
            return type(value) == "number" and value > 0
        end)
        lowTextureAddProp(entry, inst, "WaterReflectance", 0, function(value)
            return type(value) == "number" and value > 0
        end)
    elseif className == "Decal" or className == "Texture" then
        lowTextureAddProp(entry, inst, "Transparency", 1, function(value)
            return type(value) == "number" and value < 1
        end)
    elseif inst:IsA("BasePart") then
        lowTextureAddProp(entry, inst, "Material", Enum.Material.SmoothPlastic, function(value)
            return value ~= Enum.Material.SmoothPlastic
        end)
        lowTextureAddProp(entry, inst, "Reflectance", 0, function(value)
            return type(value) == "number" and value > 0
        end)
        if className == "MeshPart" then
            lowTextureAddProp(entry, inst, "TextureID", "", lowTextureIsNonEmptyContent)
        end
    elseif className == "SurfaceAppearance" then
        for _, propName in ipairs(LOW_TEXTURE_SURFACE_PROPS) do
            lowTextureAddProp(entry, inst, propName, "", lowTextureIsNonEmptyContent)
        end
    elseif className == "Sky" then
        for _, propName in ipairs(LOW_TEXTURE_SKY_PROPS) do
            lowTextureAddProp(entry, inst, propName, "", lowTextureIsNonEmptyContent)
        end
        lowTextureAddProp(entry, inst, "CelestialBodiesShown", false, function(value)
            return value == true
        end)
    elseif className == "Atmosphere" then
        lowTextureAddProp(entry, inst, "Density", 0, function(value)
            return type(value) == "number" and value > 0
        end)
    end

    if LOW_TEXTURE_DISABLE_ENABLED[className] then
        lowTextureAddProp(entry, inst, "Enabled", false, function(value)
            return value == true
        end)
    end

    if className == "Lighting" then
        lowTextureAddProp(entry, inst, "GlobalShadows", false, function(value)
            return value == true
        end)
        lowTextureAddProp(entry, inst, "EnvironmentDiffuseScale", 0, function(value)
            return type(value) == "number" and value > 0
        end)
        lowTextureAddProp(entry, inst, "EnvironmentSpecularScale", 0, function(value)
            return type(value) == "number" and value > 0
        end)
    end

    if #entry.props > 0 then
        lowTextureEntrySet[inst] = entry
        lowTextureEntries[#lowTextureEntries + 1] = entry
    end
end

local function lowTextureProcessTree(rootInst)
    if not rootInst then
        return
    end
    lowTextureProcessInstance(rootInst)
    local ok, descendants = pcall(function()
        return rootInst:GetDescendants()
    end)
    if ok and descendants then
        for i = 1, #descendants do
            lowTextureProcessInstance(descendants[i])
        end
    end
end

local function lowTextureRestoreAll()
    for i = #lowTextureEntries, 1, -1 do
        local entry = lowTextureEntries[i]
        local inst = entry.inst
        for j = #entry.props, 1, -1 do
            local prop = entry.props[j]
            pcall(function()
                inst[prop.key] = prop.value
            end)
        end
        lowTextureEntrySet[inst] = nil
        lowTextureEntries[i] = nil
    end
    lowTextureEntries = {}
    lowTextureEntrySet = {}
end

local function lowTextureRunScan(scanId)
    local processed = 0
    local function applyList(list)
        for i = 1, #list do
            if not lowTextureActive or lowTextureScanGeneration ~= scanId then
                return false
            end
            lowTextureProcessInstance(list[i])
            processed = processed + 1
            if processed % 200 == 0 then
                task.wait()
                if not lowTextureActive or lowTextureScanGeneration ~= scanId then
                    return false
                end
            end
        end
        return true
    end

    local okWs, wsList = pcall(function()
        return Workspace:GetDescendants()
    end)
    if not okWs or not wsList then
        wsList = {}
    end
    if not applyList(wsList) then
        return
    end

    local okL, lightingList = pcall(function()
        return Lighting:GetDescendants()
    end)
    if not okL or not lightingList then
        lightingList = {}
    end
    if not applyList(lightingList) then
        return
    end
    lowTextureProcessInstance(Lighting)

    if lowTextureActive and lowTextureScanGeneration == scanId then
        refreshAllUI()
    end
end

local function lowTextureCount()
    return #lowTextureEntries
end

local function setLowTextureState(enabled)
    enabled = enabled and true or false
    if lowTextureActive == enabled then
        return
    end
    lowTextureActive = enabled
    lowTextureScanGeneration = lowTextureScanGeneration + 1
    if enabled then
        local scanId = lowTextureScanGeneration
        task.spawn(function()
            lowTextureRunScan(scanId)
        end)
    else
        lowTextureRestoreAll()
    end
end

local function toggleLowTexture(value)
    setLowTextureState(value)
    showToast(lowTextureActive and "Low texture ON" or "Low texture OFF")
end

local lowTextureUIRefreshQueued = false
local function lowTextureRequestUIRefresh()
    if lowTextureUIRefreshQueued then
        return
    end
    lowTextureUIRefreshQueued = true
    task.defer(function()
        lowTextureUIRefreshQueued = false
        refreshAllUI()
    end)
end

pcall(function()
    Workspace.DescendantAdded:Connect(XenoRageRuntime.safe(function(inst)
        if lowTextureActive then
            lowTextureProcessTree(inst)
            lowTextureRequestUIRefresh()
        end
    end))
    Lighting.DescendantAdded:Connect(XenoRageRuntime.safe(function(inst)
        if lowTextureActive then
            lowTextureProcessTree(inst)
            lowTextureRequestUIRefresh()
        end
    end))
end)

XenoRageLowTexture.isEnabled = function()
    return lowTextureActive
end
XenoRageLowTexture.set = setLowTextureState
XenoRageLowTexture.toggle = toggleLowTexture
XenoRageLowTexture.count = lowTextureCount
end

initLowTexture()
end

-- ===================== FULLBRIGHT / NO FOG =====================
-- Убирает тьму и туман через Lighting + Atmosphere; при выключении возвращает
-- исходные значения. Пока функция включена, значения поддерживаются каждый кадр
-- (если игра пытается вернуть ночь/туман, чит сразу возвращает яркость).

XenoRageFullbright = {}

do
local function initFullbright()
    local lighting = nil
    pcall(function()
        lighting = game:GetService("Lighting")
    end)

    local LIGHTING_PROPS = {
        { key = "Brightness", value = 2 },
        { key = "ClockTime", value = 14 },
        { key = "GlobalShadows", value = false },
        { key = "Ambient", value = Color3.fromRGB(190, 190, 190) },
        { key = "OutdoorAmbient", value = Color3.fromRGB(190, 190, 190) },
        { key = "FogStart", value = 0 },
        { key = "FogEnd", value = 1000000 },
        { key = "FogColor", value = Color3.fromRGB(255, 255, 255) },
    }
    local ATMOSPHERE_PROPS = {
        { key = "Density", value = 0 },
        { key = "Offset", value = 0 },
        { key = "Glare", value = 0 },
        { key = "Haze", value = 0 },
    }
    local REFRESH_INTERVAL = 0.25

    local state = {
        enabled = false,
        savedLighting = nil,
        savedAtmospheres = {},
        scanAccum = REFRESH_INTERVAL,
    }

    local function readProp(inst, key)
        local ok, value = pcall(function()
            return inst[key]
        end)
        if ok then
            return value
        end
        return nil
    end

    local function setProp(inst, key, value)
        pcall(function()
            inst[key] = value
        end)
    end

    local function collectAtmospheres()
        local list = {}
        if not lighting then
            return list
        end
        local ok, descendants = pcall(function()
            return lighting:GetDescendants()
        end)
        if ok and descendants then
            for i = 1, #descendants do
                local inst = descendants[i]
                if inst and inst.ClassName == "Atmosphere" then
                    list[#list + 1] = inst
                end
            end
        end
        return list
    end

    local function captureLighting()
        if state.savedLighting or not lighting then
            return
        end
        local saved = {}
        for i = 1, #LIGHTING_PROPS do
            local spec = LIGHTING_PROPS[i]
            local ok, value = pcall(function()
                return lighting[spec.key]
            end)
            if ok and value ~= nil then
                saved[spec.key] = value
            end
        end
        state.savedLighting = saved
    end

    local function enforceLighting()
        if not lighting then
            return
        end
        for i = 1, #LIGHTING_PROPS do
            local spec = LIGHTING_PROPS[i]
            local current = readProp(lighting, spec.key)
            if current ~= spec.value then
                setProp(lighting, spec.key, spec.value)
            end
        end
    end

    local function restoreLighting()
        if lighting and state.savedLighting then
            for key, value in pairs(state.savedLighting) do
                setProp(lighting, key, value)
            end
        end
        state.savedLighting = nil
    end

    local function applyAtmosphere(inst)
        if not inst then
            return
        end
        local saved = state.savedAtmospheres[inst]
        if not saved then
            saved = {}
            for i = 1, #ATMOSPHERE_PROPS do
                local spec = ATMOSPHERE_PROPS[i]
                local current = readProp(inst, spec.key)
                if current ~= nil then
                    saved[spec.key] = current
                end
            end
            state.savedAtmospheres[inst] = saved
        end
        for i = 1, #ATMOSPHERE_PROPS do
            local spec = ATMOSPHERE_PROPS[i]
            local current = readProp(inst, spec.key)
            if current ~= spec.value then
                setProp(inst, spec.key, spec.value)
            end
        end
    end

    local function enforceAtmospheres()
        local list = collectAtmospheres()
        for i = 1, #list do
            applyAtmosphere(list[i])
        end
    end

    local function restoreAtmospheres()
        for inst, saved in pairs(state.savedAtmospheres) do
            if inst and inst.Parent ~= nil then
                for key, value in pairs(saved) do
                    setProp(inst, key, value)
                end
            end
        end
        state.savedAtmospheres = {}
    end

    local function update(dt)
        if not state.enabled then
            return
        end
        -- Свет возвращаем сразу, если игра пытается переписать свойства.
        enforceLighting()
        dt = tonumber(dt) or 0
        if dt < 0 then
            dt = 0
        end
        state.scanAccum = state.scanAccum + dt
        if state.scanAccum >= REFRESH_INTERVAL then
            state.scanAccum = 0
            enforceAtmospheres()
        end
    end

    local function setEnabled(enabled)
        enabled = enabled and true or false
        if state.enabled == enabled then
            if enabled then
                enforceLighting()
                enforceAtmospheres()
            end
            return
        end
        state.enabled = enabled
        state.scanAccum = REFRESH_INTERVAL
        if enabled then
            if not lighting then
                pcall(function()
                    lighting = game:GetService("Lighting")
                end)
            end
            captureLighting()
            enforceLighting()
            enforceAtmospheres()
        else
            restoreLighting()
            restoreAtmospheres()
        end
    end

    local function toggle(value)
        setEnabled(value)
        showToast(state.enabled and "Fullbright ON" or "Fullbright OFF")
    end

    setEnabled(CONFIG.FullbrightEnabled == true)

    XenoRageFullbright.isEnabled = function()
        return state.enabled
    end
    XenoRageFullbright.set = setEnabled
    XenoRageFullbright.toggle = toggle
    XenoRageFullbright.update = update
end

initFullbright()
end

-- ===================== FLY + NOCLIP =====================
-- Fly: полёт по WASD относительно камеры, Space — вверх, LeftCtrl — вниз.
-- Noclip: отключает столкновения у частей персонажа (CanCollide=false) и возвращает их при выключении.
-- Реализация в отдельном блоке, чтобы не увеличивать число локальных переменных основного чанка Luau.

XenoRageFlight = {}

do
local function initFlight()
    local state = {
        flyEnabled = CONFIG.FlyEnabled == true,
        noclipEnabled = CONFIG.NoclipEnabled == true,
        speed = math.clamp(math.floor((tonumber(CONFIG.FlySpeed) or 60) + 0.5), 10, 200),
    }

    local flyHumanoid = nil
    local flySavedPlatformStand = false
    local noclipCharacter = nil
    local noclipTracked = {}
    local noclipOriginals = {}
    local noclipScanAccum = 0
    local NOCLIP_SCAN_INTERVAL = 0.25

    local function isKeyDown(keyCode)
        local ok, down = pcall(function()
            return UserInputService:IsKeyDown(keyCode)
        end)
        return ok and down == true
    end

    local function getCharacterParts()
        local character = localPlayer.Character
        if not character or not character.Parent then
            return nil, nil, nil
        end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local root = character:FindFirstChild("HumanoidRootPart")
        if not humanoid or not root or humanoid.Health <= 0 then
            return nil, nil, nil
        end
        return character, humanoid, root
    end

    local function restoreFlyHumanoid()
        if flyHumanoid then
            local humanoid = flyHumanoid
            local original = flySavedPlatformStand
            pcall(function()
                humanoid.PlatformStand = original
            end)
        end
        flyHumanoid = nil
        flySavedPlatformStand = false
    end

    local function applyFlyHumanoid(humanoid)
        if flyHumanoid == humanoid then
            pcall(function()
                humanoid.PlatformStand = true
            end)
            return
        end
        restoreFlyHumanoid()
        local original = false
        pcall(function()
            local value = humanoid.PlatformStand
            if type(value) == "boolean" then
                original = value
            end
        end)
        flyHumanoid = humanoid
        flySavedPlatformStand = original
        pcall(function()
            humanoid.PlatformStand = true
        end)
    end

    local function restoreNoclip()
        for part, original in pairs(noclipOriginals) do
            pcall(function()
                part.CanCollide = original
            end)
        end
        noclipTracked = {}
        noclipOriginals = {}
        noclipCharacter = nil
        noclipScanAccum = 0
    end

    local function scanNoclip(character)
        if not character then
            return
        end
        if noclipCharacter ~= character then
            restoreNoclip()
            noclipCharacter = character
        end
        local ok, descendants = pcall(function()
            return character:GetDescendants()
        end)
        if not ok or not descendants then
            return
        end
        for i = 1, #descendants do
            local inst = descendants[i]
            local okPart, isPart = pcall(function()
                return inst:IsA("BasePart")
            end)
            if okPart and isPart and not noclipTracked[inst] then
                noclipTracked[inst] = true
                local okProp, original = pcall(function()
                    return inst.CanCollide
                end)
                if okProp and type(original) == "boolean" then
                    noclipOriginals[inst] = original
                else
                    noclipOriginals[inst] = true
                end
                pcall(function()
                    inst.CanCollide = false
                end)
            end
        end
    end

    local function enforceNoclip()
        for part in pairs(noclipTracked) do
            pcall(function()
                if part.CanCollide ~= false then
                    part.CanCollide = false
                end
            end)
        end
    end

    local function update(dt)
        dt = tonumber(dt) or 0
        if dt < 0 then
            dt = 0
        end

        local character, humanoid, root = getCharacterParts()

        if state.flyEnabled and character then
            applyFlyHumanoid(humanoid)
            local camera = Workspace.CurrentCamera
            local cf = camera and camera.CFrame
            if cf then
                local look = cf.LookVector
                local forward = Vector3.new(look.X, 0, look.Z)
                if forward.Magnitude < 1e-4 then
                    forward = Vector3.new(0, 0, -1)
                else
                    forward = forward.Unit
                end
                local rightVec = cf.RightVector
                local right = Vector3.new(rightVec.X, 0, rightVec.Z)
                if right.Magnitude < 1e-4 then
                    right = Vector3.new(1, 0, 0)
                else
                    right = right.Unit
                end
                local move = Vector3.new(0, 0, 0)
                if isKeyDown(Enum.KeyCode.W) then
                    move = move + forward
                end
                if isKeyDown(Enum.KeyCode.S) then
                    move = move - forward
                end
                if isKeyDown(Enum.KeyCode.D) then
                    move = move + right
                end
                if isKeyDown(Enum.KeyCode.A) then
                    move = move - right
                end
                if isKeyDown(Enum.KeyCode.Space) then
                    move = move + Vector3.new(0, 1, 0)
                end
                if isKeyDown(Enum.KeyCode.LeftControl) then
                    move = move - Vector3.new(0, 1, 0)
                end
                if move.Magnitude > 0 then
                    local delta = move.Unit * (state.speed * dt)
                    root.CFrame = root.CFrame + delta
                end
            end
            pcall(function()
                root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
            end)
            pcall(function()
                root.Velocity = Vector3.new(0, 0, 0)
            end)
        else
            restoreFlyHumanoid()
        end

        if state.noclipEnabled and character then
            noclipScanAccum = noclipScanAccum + dt
            if noclipCharacter ~= character or noclipScanAccum >= NOCLIP_SCAN_INTERVAL then
                noclipScanAccum = 0
                scanNoclip(character)
            end
            enforceNoclip()
        elseif noclipCharacter ~= nil then
            restoreNoclip()
        end
    end

    local function setFlyEnabled(enabled)
        state.flyEnabled = enabled and true or false
        update(0)
    end

    local function setNoclipEnabled(enabled)
        state.noclipEnabled = enabled and true or false
        update(0)
    end

    local function setFlySpeed(value)
        local n = tonumber(value)
        if n == nil then
            n = 60
        end
        state.speed = math.clamp(math.floor(n + 0.5), 10, 200)
    end

    XenoRageFlight.isFlyEnabled = function()
        return state.flyEnabled
    end
    XenoRageFlight.setFlyEnabled = setFlyEnabled
    XenoRageFlight.isNoclipEnabled = function()
        return state.noclipEnabled
    end
    XenoRageFlight.setNoclipEnabled = setNoclipEnabled
    XenoRageFlight.getFlySpeed = function()
        return state.speed
    end
    XenoRageFlight.setFlySpeed = setFlySpeed
    XenoRageFlight.update = update
end

initFlight()
end

-- ===================== AMBIENCE =====================
-- Смена освещения, неба, тумана, дождя и снега. Снег просто падает с неба
-- (экранные снежинки сверху вниз, без накопления на земле), дождь — падающие капли.
-- Исходные Lighting/Sky/Atmosphere сохраняются и возвращаются при выключении/Panic.
-- Пока включён Fullbright, Ambience не трогает освещение/небо/атмосферу (Fullbright главнее),
-- но дождь/снег продолжают идти; после выключения Fullbright сцена Ambience возвращается.

XenoRageAmbience = {}

do
local function initAmbience()
    local lighting = nil
    pcall(function()
        lighting = game:GetService("Lighting")
    end)

    local TIME_OPTIONS = { "Day", "Sunset", "Night" }
    local WEATHER_OPTIONS = { "Clear", "Rain", "Snow" }
    local REFRESH_INTERVAL = 0.25
    local SKY_TEXTURES = {
        SkyboxBk = "rbxassetid://159454299",
        SkyboxDn = "rbxassetid://159454296",
        SkyboxFt = "rbxassetid://159454293",
        SkyboxLf = "rbxassetid://159454286",
        SkyboxRt = "rbxassetid://159454300",
        SkyboxUp = "rbxassetid://159454288",
        SunTextureId = "rbxassetid://619666510",
        MoonTextureId = "rbxassetid://619666898",
    }
    local SKY_PROP_NAMES = {
        "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp",
        "SunTextureId", "MoonTextureId", "SunAngularSize", "MoonAngularSize",
        "StarCount", "CelestialBodiesShown",
    }
    local LIGHTING_PROP_NAMES = {
        "Brightness", "ClockTime", "Ambient", "OutdoorAmbient",
        "ColorShift_Top", "ColorShift_Bottom", "FogStart", "FogEnd", "FogColor",
    }
    local ATMOSPHERE_PROP_NAMES = { "Density", "Offset", "Glare", "Haze" }

    local TIME_PRESETS = {
        Day = {
            brightness = 2.2, clockTime = 14,
            ambient = { 100, 110, 125 }, outdoor = { 140, 155, 175 },
            top = { 255, 244, 225 }, bottom = { 120, 130, 145 },
            fog = { 170, 195, 220 }, stars = 3000, sunSize = 21, moonSize = 11,
        },
        Sunset = {
            brightness = 1.6, clockTime = 18.2,
            ambient = { 120, 85, 70 }, outdoor = { 180, 110, 80 },
            top = { 255, 170, 110 }, bottom = { 80, 65, 85 },
            fog = { 230, 150, 110 }, stars = 1500, sunSize = 30, moonSize = 11,
        },
        Night = {
            brightness = 0.8, clockTime = 0,
            ambient = { 25, 30, 50 }, outdoor = { 35, 42, 68 },
            top = { 140, 160, 255 }, bottom = { 35, 40, 70 },
            fog = { 25, 35, 60 }, stars = 12000, sunSize = 21, moonSize = 14,
        },
    }
    local WEATHER_PRESETS = {
        Clear = {
            brightness = 1.0, ambient = 1.0, outdoor = 1.0,
            fog = { 1.0, 1.0, 1.0 },
            densityBase = 0.02, densityFog = 0.18, hazeFog = 1.2,
            stars = 1.0, celestial = true, precip = nil,
        },
        Rain = {
            brightness = 0.65, ambient = 0.70, outdoor = 0.70,
            fog = { 0.72, 0.78, 0.85 },
            densityBase = 0.15, densityFog = 0.35, hazeFog = 2.8,
            stars = 0.25, celestial = false, precip = "Rain",
        },
        Snow = {
            brightness = 0.9, ambient = 0.9, outdoor = 0.95,
            fog = { 0.95, 0.97, 1.0 },
            densityBase = 0.10, densityFog = 0.30, hazeFog = 2.5,
            stars = 0.6, celestial = true, precip = "Snow",
        },
    }
    local SNOW_COUNT = 64
    local RAIN_COUNT = 56

    local function validTime(value)
        return TIME_PRESETS[value] ~= nil
    end
    local function validWeather(value)
        return WEATHER_PRESETS[value] ~= nil
    end

    local state = {
        enabled = CONFIG.AmbienceEnabled == true,
        time = validTime(CONFIG.AmbienceTime) and CONFIG.AmbienceTime or "Day",
        weather = validWeather(CONFIG.AmbienceWeather) and CONFIG.AmbienceWeather or "Clear",
        fog = math.clamp(math.floor((tonumber(CONFIG.AmbienceFog) or 35) + 0.5), 0, 100),
        applied = false,
        pendingRestore = false,
        savedLighting = nil,
        savedSkies = {},
        createdAtmosphere = nil,
        savedAtmospheres = {},
        createdSky = nil,
        scanAccum = REFRESH_INTERVAL,
        precipGui = nil,
        snow = nil,
        rain = nil,
        activePrecip = nil,
        animTime = 0,
    }

    local function valuesEqual(a, b)
        if a == b then
            return true
        end
        if type(a) == "table" and type(b) == "table" and a.R ~= nil and b.R ~= nil then
            return math.abs(a.R - b.R) < 1e-4 and math.abs(a.G - b.G) < 1e-4 and math.abs(a.B - b.B) < 1e-4
        end
        return false
    end

    local function readProp(inst, key)
        local ok, value = pcall(function()
            return inst[key]
        end)
        if ok then
            return value
        end
        return nil
    end

    local function setProp(inst, key, value)
        pcall(function()
            inst[key] = value
        end)
    end

    local function clampByte(n)
        n = math.floor(n + 0.5)
        if n < 0 then
            return 0
        elseif n > 255 then
            return 255
        end
        return n
    end

    local function round2(n)
        return math.floor(n * 100 + 0.5) / 100
    end

    local function collectByClass(className)
        local list = {}
        if not lighting then
            return list
        end
        local ok, descendants = pcall(function()
            return lighting:GetDescendants()
        end)
        if ok and descendants then
            for i = 1, #descendants do
                local inst = descendants[i]
                if inst and inst.ClassName == className then
                    list[#list + 1] = inst
                end
            end
        end
        return list
    end

    local function computeScene()
        local time = TIME_PRESETS[state.time] or TIME_PRESETS.Day
        local weather = WEATHER_PRESETS[state.weather] or WEATHER_PRESETS.Clear
        local fog = state.fog
        local function scaledColor(rgb, mul)
            return Color3.fromRGB(
                clampByte(rgb[1] * mul),
                clampByte(rgb[2] * mul),
                clampByte(rgb[3] * mul)
            )
        end
        local fogEnd = math.floor(2000 / (0.02 + fog * 0.08) + 0.5)
        if fogEnd < 200 then
            fogEnd = 200
        elseif fogEnd > 100000 then
            fogEnd = 100000
        end
        return {
            Brightness = round2(time.brightness * weather.brightness),
            ClockTime = time.clockTime,
            Ambient = scaledColor(time.ambient, weather.ambient),
            OutdoorAmbient = scaledColor(time.outdoor, weather.outdoor),
            ColorShift_Top = scaledColor(time.top, weather.ambient),
            ColorShift_Bottom = scaledColor(time.bottom, weather.ambient),
            FogStart = 0,
            FogEnd = fogEnd,
            FogColor = Color3.fromRGB(
                clampByte(time.fog[1] * weather.fog[1]),
                clampByte(time.fog[2] * weather.fog[2]),
                clampByte(time.fog[3] * weather.fog[3])
            ),
            AtmosphereDensity = round2(weather.densityBase + (fog / 100) * weather.densityFog),
            AtmosphereOffset = 0.1,
            AtmosphereGlare = 0.05,
            AtmosphereHaze = round2((fog / 100) * weather.hazeFog),
            StarCount = math.floor(time.stars * weather.stars + 0.5),
            SunAngularSize = time.sunSize,
            MoonAngularSize = time.moonSize,
            CelestialBodiesShown = weather.celestial,
            SkyboxBk = SKY_TEXTURES.SkyboxBk,
            SkyboxDn = SKY_TEXTURES.SkyboxDn,
            SkyboxFt = SKY_TEXTURES.SkyboxFt,
            SkyboxLf = SKY_TEXTURES.SkyboxLf,
            SkyboxRt = SKY_TEXTURES.SkyboxRt,
            SkyboxUp = SKY_TEXTURES.SkyboxUp,
            SunTextureId = SKY_TEXTURES.SunTextureId,
            MoonTextureId = SKY_TEXTURES.MoonTextureId,
            Precip = weather.precip,
        }
    end

    local function captureLighting()
        if state.savedLighting or not lighting then
            return
        end
        local saved = {}
        for i = 1, #LIGHTING_PROP_NAMES do
            local key = LIGHTING_PROP_NAMES[i]
            local value = readProp(lighting, key)
            if value ~= nil then
                saved[key] = value
            end
        end
        state.savedLighting = saved
    end

    local function applyLighting(scene)
        if not lighting then
            return
        end
        captureLighting()
        local targets = {
            Brightness = scene.Brightness,
            ClockTime = scene.ClockTime,
            Ambient = scene.Ambient,
            OutdoorAmbient = scene.OutdoorAmbient,
            ColorShift_Top = scene.ColorShift_Top,
            ColorShift_Bottom = scene.ColorShift_Bottom,
            FogStart = scene.FogStart,
            FogEnd = scene.FogEnd,
            FogColor = scene.FogColor,
        }
        for key, value in pairs(targets) do
            local current = readProp(lighting, key)
            if not valuesEqual(current, value) then
                setProp(lighting, key, value)
            end
        end
    end

    local function restoreLighting()
        if lighting and state.savedLighting then
            for key, value in pairs(state.savedLighting) do
                setProp(lighting, key, value)
            end
        end
        state.savedLighting = nil
    end

    local function captureSky(sky)
        if state.savedSkies[sky] then
            return
        end
        local saved = {}
        for i = 1, #SKY_PROP_NAMES do
            local key = SKY_PROP_NAMES[i]
            local value = readProp(sky, key)
            if value ~= nil then
                saved[key] = value
            end
        end
        state.savedSkies[sky] = saved
    end

    local function applySky(sky, scene)
        if not sky then
            return
        end
        local targets = {
            SkyboxBk = scene.SkyboxBk,
            SkyboxDn = scene.SkyboxDn,
            SkyboxFt = scene.SkyboxFt,
            SkyboxLf = scene.SkyboxLf,
            SkyboxRt = scene.SkyboxRt,
            SkyboxUp = scene.SkyboxUp,
            SunTextureId = scene.SunTextureId,
            MoonTextureId = scene.MoonTextureId,
            SunAngularSize = scene.SunAngularSize,
            MoonAngularSize = scene.MoonAngularSize,
            StarCount = scene.StarCount,
            CelestialBodiesShown = scene.CelestialBodiesShown,
        }
        for key, value in pairs(targets) do
            local current = readProp(sky, key)
            if not valuesEqual(current, value) then
                setProp(sky, key, value)
            end
        end
    end

    local function ensureSkies(scene)
        local skies = collectByClass("Sky")
        if #skies == 0 and lighting then
            if not state.createdSky or state.createdSky.Parent == nil then
                local sky = Instance.new("Sky")
                sky.Name = "XenoRageAmbienceSky"
                for key, value in pairs(SKY_TEXTURES) do
                    sky[key] = value
                end
                sky.Parent = lighting
                state.createdSky = sky
            end
            skies = { state.createdSky }
        end
        for i = 1, #skies do
            local sky = skies[i]
            if sky ~= state.createdSky then
                captureSky(sky)
            end
            applySky(sky, scene)
        end
    end

    local function restoreSkies()
        for sky, saved in pairs(state.savedSkies) do
            if sky and sky.Parent ~= nil then
                for key, value in pairs(saved) do
                    setProp(sky, key, value)
                end
            end
        end
        state.savedSkies = {}
        if state.createdSky then
            pcall(function()
                state.createdSky:Destroy()
            end)
            state.createdSky = nil
        end
    end

    local function captureAtmosphere(atmo)
        if state.savedAtmospheres[atmo] then
            return
        end
        local saved = {}
        for i = 1, #ATMOSPHERE_PROP_NAMES do
            local key = ATMOSPHERE_PROP_NAMES[i]
            local value = readProp(atmo, key)
            if value ~= nil then
                saved[key] = value
            end
        end
        state.savedAtmospheres[atmo] = saved
    end

    local function applyAtmosphere(atmo, scene)
        if not atmo then
            return
        end
        local targets = {
            Density = scene.AtmosphereDensity,
            Offset = scene.AtmosphereOffset,
            Glare = scene.AtmosphereGlare,
            Haze = scene.AtmosphereHaze,
        }
        for key, value in pairs(targets) do
            local current = readProp(atmo, key)
            if not valuesEqual(current, value) then
                setProp(atmo, key, value)
            end
        end
    end

    local function ensureAtmospheres(scene)
        local list = collectByClass("Atmosphere")
        if #list == 0 and lighting then
            if not state.createdAtmosphere or state.createdAtmosphere.Parent == nil then
                local atmo = Instance.new("Atmosphere")
                atmo.Name = "XenoRageAmbienceAtmosphere"
                atmo.Density = 0.3
                atmo.Offset = 0.2
                atmo.Glare = 0.2
                atmo.Haze = 2
                atmo.Parent = lighting
                state.createdAtmosphere = atmo
            end
            list = { state.createdAtmosphere }
        end
        for i = 1, #list do
            local atmo = list[i]
            if atmo ~= state.createdAtmosphere then
                captureAtmosphere(atmo)
            end
            applyAtmosphere(atmo, scene)
        end
    end

    local function restoreAtmospheres()
        for atmo, saved in pairs(state.savedAtmospheres) do
            if atmo and atmo.Parent ~= nil then
                for key, value in pairs(saved) do
                    setProp(atmo, key, value)
                end
            end
        end
        state.savedAtmospheres = {}
        if state.createdAtmosphere then
            pcall(function()
                state.createdAtmosphere:Destroy()
            end)
            state.createdAtmosphere = nil
        end
    end

    local function ensurePrecipGui()
        if state.precipGui and state.precipGui.Parent then
            return state.precipGui
        end
        -- Если старый ScreenGui был удалён игрой, пересоздаём и частицы.
        if state.precipGui then
            state.snow = nil
            state.rain = nil
        end
        state.precipGui = createScreenGui("XenoRage_Ambience", 500)
        return state.precipGui
    end

    local function createSnowParticles()
        if state.snow then
            return
        end
        local gui = ensurePrecipGui()
        local list = {}
        for i = 1, SNOW_COUNT do
            local flake = Instance.new("Frame")
            flake.Name = "Snowflake"
            flake.AnchorPoint = Vector2.new(0.5, 0.5)
            flake.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            flake.BackgroundTransparency = 0.05 + math.random() * 0.25
            flake.BorderSizePixel = 0
            flake.Visible = false
            local size = 2 + math.floor(math.random() * 4)
            flake.Size = UDim2.fromOffset(size, size)
            flake.Parent = gui
            local entry = {
                frame = flake,
                baseX = math.random(),
                x = 0,
                -- Снежинки появляются в верхней части неба и падают вниз.
                y = -0.15 + math.random() * 1.05,
                speed = 0.07 + math.random() * 0.11,
                phase = math.random() * math.pi * 2,
                swaySpeed = 1.2 + math.random() * 1.8,
                swayAmp = 0.006 + math.random() * 0.012,
                drift = 0.006 + math.random() * 0.012,
            }
            entry.x = entry.baseX
            list[i] = entry
        end
        state.snow = list
    end

    local function createRainParticles()
        if state.rain then
            return
        end
        local gui = ensurePrecipGui()
        local list = {}
        for i = 1, RAIN_COUNT do
            local drop = Instance.new("Frame")
            drop.Name = "Raindrop"
            drop.AnchorPoint = Vector2.new(0.5, 0.5)
            drop.BackgroundColor3 = Color3.fromRGB(170, 205, 255)
            drop.BackgroundTransparency = 0.3 + math.random() * 0.25
            drop.BorderSizePixel = 0
            drop.Rotation = -12
            drop.Visible = false
            drop.Size = UDim2.fromOffset(1 + math.floor(math.random() * 2), 10 + math.floor(math.random() * 10))
            drop.Parent = gui
            list[i] = {
                frame = drop,
                x = math.random(),
                y = -0.1 + math.random() * 1.0,
                speed = 0.75 + math.random() * 0.6,
                wind = -0.05 - math.random() * 0.05,
            }
        end
        state.rain = list
    end

    local function hideParticles(list)
        if not list then
            return
        end
        for i = 1, #list do
            local frame = list[i].frame
            if frame.Visible then
                frame.Visible = false
            end
        end
    end

    local function updatePrecip(dt)
        local desired = nil
        if state.enabled then
            local weather = WEATHER_PRESETS[state.weather]
            desired = weather and weather.precip or nil
        end
        if desired ~= state.activePrecip or not state.precipGui or state.precipGui.Parent == nil then
            state.activePrecip = desired
            if not desired then
                if state.precipGui and state.precipGui.Parent then
                    state.precipGui.Enabled = false
                end
                hideParticles(state.snow)
                hideParticles(state.rain)
                return
            end
        end
        if not desired then
            return
        end
        dt = tonumber(dt) or 0
        if dt < 0 then
            dt = 0
        end
        local gui = ensurePrecipGui()
        gui.Enabled = true
        state.animTime = state.animTime + dt

        if desired == "Snow" then
            createSnowParticles()
            hideParticles(state.rain)
            for i = 1, #state.snow do
                local p = state.snow[i]
                p.y = p.y + p.speed * dt
                p.baseX = p.baseX + p.drift * dt
                if p.y > 1.05 then
                    p.y = -0.02 - math.random() * 0.14
                    p.baseX = math.random()
                    p.speed = 0.07 + math.random() * 0.11
                    p.phase = math.random() * math.pi * 2
                    p.swaySpeed = 1.2 + math.random() * 1.8
                    p.swayAmp = 0.006 + math.random() * 0.012
                end
                if p.baseX > 1.05 then
                    p.baseX = p.baseX - 1.1
                end
                p.x = p.baseX + math.sin(state.animTime * p.swaySpeed + p.phase) * p.swayAmp
                if p.x < -0.03 then
                    p.x = -0.03
                elseif p.x > 1.03 then
                    p.x = 1.03
                end
                p.frame.Position = UDim2.fromScale(p.x, p.y)
                p.frame.Rotation = math.sin(state.animTime * p.swaySpeed + p.phase) * 18
                if not p.frame.Visible then
                    p.frame.Visible = true
                end
            end
        elseif desired == "Rain" then
            createRainParticles()
            hideParticles(state.snow)
            for i = 1, #state.rain do
                local p = state.rain[i]
                p.y = p.y + p.speed * dt
                p.x = p.x + p.wind * dt
                if p.y > 1.06 then
                    p.y = -0.05 - math.random() * 0.15
                    p.x = math.random()
                    p.speed = 0.75 + math.random() * 0.6
                    p.wind = -0.05 - math.random() * 0.05
                end
                if p.x < -0.05 then
                    p.x = p.x + 1.1
                end
                p.frame.Position = UDim2.fromScale(p.x, p.y)
                if not p.frame.Visible then
                    p.frame.Visible = true
                end
            end
        end
    end

    local function restoreScene()
        restoreLighting()
        restoreSkies()
        restoreAtmospheres()
        state.applied = false
    end

    local function update(dt)
        dt = tonumber(dt) or 0
        if dt < 0 then
            dt = 0
        end

        updatePrecip(dt)

        if not state.enabled then
            if state.pendingRestore and not XenoRageFullbright.isEnabled() then
                restoreScene()
                state.pendingRestore = false
            end
            return
        end

        -- Fullbright сильнее Ambience: не перезаписываем его свет/туман/небо.
        if XenoRageFullbright.isEnabled() then
            state.scanAccum = REFRESH_INTERVAL
            return
        end

        state.pendingRestore = false
        state.scanAccum = state.scanAccum + dt
        local scene = computeScene()
        applyLighting(scene)
        if state.scanAccum >= REFRESH_INTERVAL or not state.applied then
            state.scanAccum = 0
            ensureSkies(scene)
            ensureAtmospheres(scene)
            state.applied = true
        end
    end

    local function setTime(value)
        if not validTime(value) then
            return
        end
        state.time = value
        state.scanAccum = REFRESH_INTERVAL
        if state.enabled then
            update(0)
        end
    end

    local function setWeather(value)
        if not validWeather(value) then
            return
        end
        state.weather = value
        state.scanAccum = REFRESH_INTERVAL
        if state.enabled then
            update(0)
        end
    end

    local function setFog(value)
        local n = tonumber(value)
        if n == nil then
            n = 35
        end
        state.fog = math.clamp(math.floor(n + 0.5), 0, 100)
        state.scanAccum = REFRESH_INTERVAL
        if state.enabled then
            update(0)
        end
    end

    local function setEnabled(enabled)
        enabled = enabled and true or false
        if state.enabled == enabled then
            if enabled then
                update(0)
            elseif state.pendingRestore and not XenoRageFullbright.isEnabled() then
                -- Fullbright уже выключен (например, при Panic): возвращаем сцену сразу.
                restoreScene()
                state.pendingRestore = false
            end
            return
        end
        state.enabled = enabled
        state.scanAccum = REFRESH_INTERVAL
        if enabled then
            state.pendingRestore = false
            update(0)
        else
            updatePrecip(0)
            if state.applied then
                if XenoRageFullbright.isEnabled() then
                    -- Fullbright сейчас владеет освещением/атмосферой: вернём исходное
                    -- состояние Ambience сразу после его выключения.
                    state.pendingRestore = true
                else
                    restoreScene()
                end
            end
        end
    end

    XenoRageAmbience.timeOptions = TIME_OPTIONS
    XenoRageAmbience.weatherOptions = WEATHER_OPTIONS
    XenoRageAmbience.isEnabled = function()
        return state.enabled
    end
    XenoRageAmbience.set = setEnabled
    XenoRageAmbience.toggle = function(value)
        setEnabled(value)
        showToast(state.enabled and "Ambience ON" or "Ambience OFF")
    end
    XenoRageAmbience.getTime = function()
        return state.time
    end
    XenoRageAmbience.setTime = setTime
    XenoRageAmbience.getWeather = function()
        return state.weather
    end
    XenoRageAmbience.setWeather = setWeather
    XenoRageAmbience.getFog = function()
        return state.fog
    end
    XenoRageAmbience.setFog = setFog
    XenoRageAmbience.getParticleKind = function()
        return state.activePrecip
    end
    XenoRageAmbience.getParticleCount = function()
        local list = nil
        if state.activePrecip == "Snow" then
            list = state.snow
        elseif state.activePrecip == "Rain" then
            list = state.rain
        end
        if list then
            return #list
        end
        return 0
    end
    XenoRageAmbience.update = update

    if state.enabled then
        update(0)
    end
end

initAmbience()
end

local function setThirdPersonState(enabled)
    thirdPersonEnabled = enabled
    if thirdPersonEnabled then
        applyThirdPerson()
    else
        restoreThirdPersonCamera()
    end
end

local function setSpinState(enabled)
    local wasEnabled = spinEnabled
    spinEnabled = enabled
    if not spinEnabled then
        restoreSpinNeck()
        if wasEnabled and spinSpeed > 0 then
            alignSpinFacingWithCamera()
        end
    end
end

local function setAimbotState(enabled)
    aimbotEnabled = enabled and true or false
    if not aimbotEnabled then
        stickyTargetPlayer = nil
    end
end

local function setStickyTargetState(enabled)
    stickyTargetEnabled = enabled and true or false
    stickyTargetPlayer = nil
end

local function setTargetMode(value)
    -- Target mode всегда переключается, даже если включён Sticky target:
    -- Sticky просто держит выбранную часть тела (голову или корпус).
    targetMode = value == "Body" and "Body" or "Head"
    stickyTargetPlayer = nil
end

local function captureState()
    local savedBindings = {}
    for actionId in pairs(KEYBIND_TITLES) do
        savedBindings[actionId] = keybinds[actionId]
    end
    return {
        aimbotEnabled = aimbotEnabled,
        spinEnabled = spinEnabled,
        autoBhopEnabled = autoBhopEnabled,
        speedEnabled = speedEnabled,
        espEnabled = espEnabled,
        thirdPersonEnabled = thirdPersonEnabled,
        lowTextureEnabled = XenoRageLowTexture.isEnabled(),
        fullbrightEnabled = XenoRageFullbright.isEnabled(),
        flyEnabled = XenoRageFlight.isFlyEnabled(),
        flySpeed = XenoRageFlight.getFlySpeed(),
        noclipEnabled = XenoRageFlight.isNoclipEnabled(),
        ambienceEnabled = XenoRageAmbience.isEnabled(),
        ambienceTime = XenoRageAmbience.getTime(),
        ambienceWeather = XenoRageAmbience.getWeather(),
        ambienceFog = XenoRageAmbience.getFog(),
        targetMode = targetMode,
        stickyTarget = stickyTargetEnabled,
        keybinds = savedBindings,
        aimFov = aimFov,
        aimSpeed = aimSpeed,
        autoShootEnabled = XenoRageTrigger.isEnabled(),
        triggerDelayMs = XenoRageTrigger.getDelayMs(),
        spinSpeed = spinSpeed,
        spinLookUp = spinLookUp,
        bhopGain = bhopGain,
        bhopMaxSpeed = bhopMaxSpeed,
        speedValue = speedValue,
        jumpPowerEnabled = XenoRageJump.isPowerEnabled(),
        jumpPowerValue = XenoRageJump.getPower(),
        infiniteJumpEnabled = XenoRageJump.isInfiniteEnabled(),
        hitmarkerEnabled = XenoRageHitmarker.isEnabled(),
        hitmarkerCrosshair = XenoRageHitmarker.getCrosshair(),
        hitmarkerFlash = XenoRageHitmarker.getFlash(),
        hitmarkerSound = XenoRageHitmarker.getSound(),
        WallCheck = CONFIG.WallCheck,
        TeamCheck = CONFIG.TeamCheck,
        MaxDistance = CONFIG.MaxDistance,
        ShowAimFov = CONFIG.ShowAimFov,
        ShowBox = CONFIG.ShowBox,
        ShowNames = CONFIG.ShowNames,
        ShowDistance = CONFIG.ShowDistance,
        ShowHealth = CONFIG.ShowHealth,
        ShowTracer = CONFIG.ShowTracer,
        ShowSkeleton = CONFIG.ShowSkeleton,
        ShowToasts = XenoRageToasts.isEnabled(),
        rainbowColor = XenoRageTheme.getColor(),
    }
end

local function applyState(state)
    if state.keybinds then
        for actionId in pairs(KEYBIND_TITLES) do
            keybinds[actionId] = state.keybinds[actionId]
        end
    end
    keybindCapture = nil
    setAimbotState(state.aimbotEnabled)
    setStickyTargetState(state.stickyTarget)
    if state.targetMode == "Head" or state.targetMode == "Body" then
        targetMode = state.targetMode
    end
    autoBhopEnabled = state.autoBhopEnabled
    speedEnabled = state.speedEnabled
    espEnabled = state.espEnabled
    aimFov = state.aimFov
    aimSpeed = state.aimSpeed
    if state.autoShootEnabled ~= nil then
        XenoRageTrigger.setEnabled(state.autoShootEnabled)
    end
    if state.triggerDelayMs ~= nil then
        XenoRageTrigger.setDelayMs(state.triggerDelayMs)
    end
    setSpinSpeed(state.spinSpeed)
    spinLookUp = state.spinLookUp
    bhopGain = state.bhopGain
    bhopMaxSpeed = state.bhopMaxSpeed
    speedValue = state.speedValue
    if state.jumpPowerValue ~= nil then
        XenoRageJump.setPower(state.jumpPowerValue)
    end
    if state.jumpPowerEnabled ~= nil then
        XenoRageJump.setPowerEnabled(state.jumpPowerEnabled)
    end
    if state.infiniteJumpEnabled ~= nil then
        XenoRageJump.setInfiniteEnabled(state.infiniteJumpEnabled)
    end
    if state.hitmarkerEnabled ~= nil then
        XenoRageHitmarker.setEnabled(state.hitmarkerEnabled)
    end
    if state.hitmarkerCrosshair ~= nil then
        XenoRageHitmarker.setCrosshair(state.hitmarkerCrosshair)
    end
    if state.hitmarkerFlash ~= nil then
        XenoRageHitmarker.setFlash(state.hitmarkerFlash)
    end
    if state.hitmarkerSound ~= nil then
        XenoRageHitmarker.setSound(state.hitmarkerSound)
    end
    CONFIG.WallCheck = state.WallCheck
    CONFIG.TeamCheck = state.TeamCheck
    CONFIG.MaxDistance = state.MaxDistance
    if state.ShowAimFov ~= nil then
        CONFIG.ShowAimFov = state.ShowAimFov
    end
    CONFIG.ShowBox = state.ShowBox
    CONFIG.ShowNames = state.ShowNames
    CONFIG.ShowDistance = state.ShowDistance
    CONFIG.ShowHealth = state.ShowHealth
    CONFIG.ShowTracer = state.ShowTracer
    if state.ShowSkeleton ~= nil then
        CONFIG.ShowSkeleton = state.ShowSkeleton
    end
    if state.ShowToasts ~= nil then
        XenoRageToasts.setEnabled(state.ShowToasts)
    end
    if state.rainbowColor ~= nil then
        XenoRageTheme.setColor(state.rainbowColor)
    end
    if state.flySpeed ~= nil then
        XenoRageFlight.setFlySpeed(state.flySpeed)
    end
    if state.flyEnabled ~= nil then
        XenoRageFlight.setFlyEnabled(state.flyEnabled)
    end
    if state.noclipEnabled ~= nil then
        XenoRageFlight.setNoclipEnabled(state.noclipEnabled)
    end
    if state.lowTextureEnabled ~= nil then
        XenoRageLowTexture.set(state.lowTextureEnabled)
    end
    if state.fullbrightEnabled ~= nil then
        XenoRageFullbright.set(state.fullbrightEnabled)
    end
    if state.ambienceTime ~= nil then
        XenoRageAmbience.setTime(state.ambienceTime)
    end
    if state.ambienceWeather ~= nil then
        XenoRageAmbience.setWeather(state.ambienceWeather)
    end
    if state.ambienceFog ~= nil then
        XenoRageAmbience.setFog(state.ambienceFog)
    end
    if state.ambienceEnabled ~= nil then
        XenoRageAmbience.set(state.ambienceEnabled)
    end
    setThirdPersonState(state.thirdPersonEnabled)
    setSpinState(state.spinEnabled)
    refreshAllUI()
end

local defaultsConfig = captureState()
local savedConfig = nil

local function saveCurrentConfig()
    savedConfig = captureState()
    showToast("Config saved")
end

local function loadCurrentConfig()
    if savedConfig then
        applyState(savedConfig)
        showToast("Config loaded")
    else
        showToast("Nothing saved yet")
    end
end

local function resetCurrentConfig()
    applyState(defaultsConfig)
    showToast("Config reset")
end

-- ===================== TOPBAR =====================

local saveBtn = new("TextButton", {
    Name = "Save",
    Position = UDim2.fromOffset(22, 14),
    Size = UDim2.fromOffset(98, 30),
    BackgroundColor3 = GUI.field,
    BorderSizePixel = 0,
    AutoButtonColor = false,
    Font = Enum.Font.GothamBold,
    Text = "▣  Save",
    TextSize = 13,
    TextColor3 = GUI.muted,
    ZIndex = 4,
}, topbar)
round(saveBtn, 6)
local saveStroke = addStroke(saveBtn, GUI.fieldBorder, 1)

saveBtn.MouseEnter:Connect(function()
    saveBtn.TextColor3 = GUI.text
    saveStroke.Color = GUI.accent
end)
saveBtn.MouseLeave:Connect(function()
    saveBtn.TextColor3 = GUI.muted
    saveStroke.Color = GUI.fieldBorder
end)
saveBtn.MouseButton1Click:Connect(XenoRageRuntime.safe(function()
    saveCurrentConfig()
end))

local dragArea = new("TextButton", {
    Name = "DragArea",
    Position = UDim2.fromOffset(130, 0),
    Size = UDim2.new(1, -230, 1, 0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    AutoButtonColor = false,
    Text = "",
    ZIndex = 2,
}, topbar)

local gearBtn = new("TextButton", {
    Name = "Settings",
    Position = UDim2.fromOffset(CONTENT_W - 78, 12),
    Size = UDim2.fromOffset(34, 34),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    AutoButtonColor = false,
    Font = Enum.Font.GothamBold,
    Text = "⚙",
    TextSize = 21,
    TextColor3 = GUI.accent,
    ZIndex = 4,
}, topbar)

local searchBtn = new("TextButton", {
    Name = "Search",
    Position = UDim2.fromOffset(CONTENT_W - 40, 12),
    Size = UDim2.fromOffset(34, 34),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    AutoButtonColor = false,
    Font = Enum.Font.GothamBold,
    Text = "⌕",
    TextSize = 24,
    TextColor3 = GUI.accent,
    ZIndex = 4,
}, topbar)

-- Кнопка-образец цвета rainbow-обводки в топбаре: клик переключает оттенок
-- (Rainbow → Red → Orange → ... → Pink) и сразу меняет рамку окна и FOV-круг.
do
    local rainbowSwatch = new("TextButton", {
        Name = "RainbowSwatch",
        Position = UDim2.fromOffset(CONTENT_W - 138, 15),
        Size = UDim2.fromOffset(28, 28),
        BackgroundColor3 = XenoRageTheme.getCurrentColor(),
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "",
        ZIndex = 4,
    }, topbar)
    round(rainbowSwatch, 14)
    addStroke(rainbowSwatch, Color3.fromRGB(205, 230, 250), 1, 0.25)
    XenoRageTheme.addListener(function(color)
        rainbowSwatch.BackgroundColor3 = color
    end)
    rainbowSwatch.MouseButton1Click:Connect(XenoRageRuntime.safe(function()
        local colorName = XenoRageTheme.cycleColor()
        refreshAllUI()
        showToast("Rainbow color: " .. colorName)
    end))
end

-- ===================== NAVIGATION =====================

local pageIds = { "ragebot", "target", "spinbot", "players", "view", "ambience", "hitmarker", "main", "teleport", "configs" }
local pageIndex = {}
local pages = {}
local navButtons = {}
local pageTweens = {}
local navTweens = {}
local currentPage = nil
local pagesInitialized = false
local selectPage

local PAGE_IN_TWEEN = TweenInfo.new(0.26, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
local PAGE_OUT_TWEEN = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
local NAV_TWEEN_INFO = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local NAV_INACTIVE_TEXT = Color3.fromRGB(224, 232, 243)

for index, id in ipairs(pageIds) do
    pageIndex[id] = index
    pages[id] = new("CanvasGroup", {
        Name = "Page_" .. id,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        GroupTransparency = 0,
        Visible = false,
        ZIndex = 1,
    }, content)
end

local function stopPageTween(page)
    local tween = pageTweens[page]
    pageTweens[page] = nil
    if tween then
        pcall(function()
            tween:Cancel()
        end)
    end
end

local function stopNavTween(id)
    local tweens = navTweens[id]
    navTweens[id] = nil
    if tweens then
        for _, tween in ipairs(tweens) do
            pcall(function()
                tween:Cancel()
            end)
        end
    end
end

local function updateNavButton(id, active, instant)
    local data = navButtons[id]
    if not data then
        return
    end
    stopNavTween(id)
    data.label.Font = active and Enum.Font.GothamBold or Enum.Font.Gotham

    local buttonGoal = {
        BackgroundColor3 = active and GUI.selected or GUI.sidebar,
        BackgroundTransparency = active and 0 or 1,
    }
    local iconGoal = {
        TextColor3 = active and GUI.accentBright or GUI.accent,
    }
    local labelGoal = {
        TextColor3 = active and GUI.text or NAV_INACTIVE_TEXT,
    }

    if instant then
        data.button.BackgroundColor3 = buttonGoal.BackgroundColor3
        data.button.BackgroundTransparency = buttonGoal.BackgroundTransparency
        data.icon.TextColor3 = iconGoal.TextColor3
        data.label.TextColor3 = labelGoal.TextColor3
        return
    end

    local tweens = {
        TweenService:Create(data.button, NAV_TWEEN_INFO, buttonGoal),
        TweenService:Create(data.icon, NAV_TWEEN_INFO, iconGoal),
        TweenService:Create(data.label, NAV_TWEEN_INFO, labelGoal),
    }
    navTweens[id] = tweens
    for _, tween in ipairs(tweens) do
        tween:Play()
    end
end

local function showPageImmediately(id)
    for pageId, page in pairs(pages) do
        stopPageTween(page)
        page.Visible = (pageId == id)
        page.GroupTransparency = 0
        page.Position = UDim2.fromOffset(0, 0)
    end
end

selectPage = function(id)
    if not pages[id] or currentPage == id then
        return
    end

    if keybindCapture then
        keybindCapture = nil
        refreshAllUI()
        showToast("Keybind cancelled")
    end

    local previousId = currentPage
    local oldPage = previousId and pages[previousId] or nil
    local newPage = pages[id]
    currentPage = id

    for pageId in pairs(navButtons) do
        updateNavButton(pageId, pageId == id, not pagesInitialized)
    end

    if not pagesInitialized then
        pagesInitialized = true
        showPageImmediately(id)
        return
    end

    local direction = 1
    if previousId and pageIndex[id] < pageIndex[previousId] then
        direction = -1
    end

    -- Прячем страницы, которые остались от быстрых переключений.
    for _, page in pairs(pages) do
        if page ~= oldPage and page ~= newPage then
            stopPageTween(page)
            page.Visible = false
        end
    end

    if oldPage then
        stopPageTween(oldPage)
        oldPage.Visible = true
        local outTween = TweenService:Create(oldPage, PAGE_OUT_TWEEN, {
            GroupTransparency = 1,
            Position = UDim2.fromOffset(-direction * 18, 0),
        })
        pageTweens[oldPage] = outTween
        outTween.Completed:Connect(XenoRageRuntime.safe(function()
            if pageTweens[oldPage] == outTween then
                pageTweens[oldPage] = nil
                if currentPage ~= previousId then
                    oldPage.Visible = false
                end
            end
        end))
        outTween:Play()
    end

    stopPageTween(newPage)
    newPage.Visible = true
    newPage.GroupTransparency = 1
    newPage.Position = UDim2.fromOffset(direction * 26, 0)

    local inTween = TweenService:Create(newPage, PAGE_IN_TWEEN, {
        GroupTransparency = 0,
        Position = UDim2.fromOffset(0, 0),
    })
    pageTweens[newPage] = inTween
    inTween.Completed:Connect(XenoRageRuntime.safe(function()
        if pageTweens[newPage] == inTween then
            pageTweens[newPage] = nil
            if currentPage == id then
                newPage.GroupTransparency = 0
                newPage.Position = UDim2.fromOffset(0, 0)
            end
        end
    end))
    inTween:Play()
end

local navY = 60
for _, entry in ipairs(navEntries) do
    if entry.section then
        new("TextLabel", {
            Name = "Section_" .. entry.section,
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(20, navY + 4),
            Size = UDim2.fromOffset(SIDEBAR_W - 36, 20),
            Font = Enum.Font.GothamBold,
            Text = entry.section,
            TextSize = 12,
            TextColor3 = GUI.dim,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            ZIndex = 2,
        }, sidebar)
        navY = navY + 26
    else
        local button = new("TextButton", {
            Name = "Nav_" .. entry.id,
            Position = UDim2.fromOffset(9, navY),
            Size = UDim2.fromOffset(SIDEBAR_W - 18, 34),
            BackgroundColor3 = GUI.sidebar,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 2,
        }, sidebar)
        round(button, 5)

        local icon = new("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(14, 0),
            Size = UDim2.fromOffset(24, 34),
            Font = Enum.Font.GothamBold,
            Text = entry.icon,
            TextSize = 17,
            TextColor3 = GUI.accent,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextYAlignment = Enum.TextYAlignment.Center,
        }, button)

        local label = new("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(43, 0),
            Size = UDim2.new(1, -50, 1, 0),
            Font = Enum.Font.Gotham,
            Text = entry.label,
            TextSize = 14,
            TextColor3 = Color3.fromRGB(224, 232, 243),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
        }, button)

        navButtons[entry.id] = { button = button, icon = icon, label = label }

        button.MouseEnter:Connect(function()
            if currentPage ~= entry.id then
                stopNavTween(entry.id)
                button.BackgroundColor3 = GUI.rowHover
                button.BackgroundTransparency = 0
                icon.TextColor3 = GUI.accent
                label.TextColor3 = NAV_INACTIVE_TEXT
                label.Font = Enum.Font.Gotham
            end
        end)
        button.MouseLeave:Connect(function()
            if currentPage ~= entry.id then
                stopNavTween(entry.id)
                button.BackgroundColor3 = GUI.sidebar
                button.BackgroundTransparency = 1
                icon.TextColor3 = GUI.accent
                label.TextColor3 = NAV_INACTIVE_TEXT
                label.Font = Enum.Font.Gotham
            end
        end)
        button.MouseButton1Click:Connect(XenoRageRuntime.safe(function()
            selectPage(entry.id)
        end))

        navY = navY + 34
    end
end

gearBtn.MouseButton1Click:Connect(XenoRageRuntime.safe(function()
    selectPage("configs")
end))
searchBtn.MouseButton1Click:Connect(XenoRageRuntime.safe(function()
    showToast("Use the sidebar to navigate")
end))

-- ===================== COMPONENTS =====================

local PAGE_PAD = 16
local PAGE_TOP = 14
local COL_GAP = 14
local COL_W = math.floor((CONTENT_W - PAGE_PAD * 2 - COL_GAP) / 2)
local COL2_X = PAGE_PAD + COL_W + COL_GAP
local CARD_ROWS_TOP = 44
local ROW_H = 36
local CARD_BOTTOM = 10

local function cardHeight(rowCount)
    return CARD_ROWS_TOP + rowCount * ROW_H + CARD_BOTTOM
end

local function makeCard(parent, x, y, width, rowCount, title)
    local card = new("Frame", {
        Name = "Card_" .. title,
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(width, cardHeight(rowCount)),
        BackgroundColor3 = GUI.card,
        BorderSizePixel = 0,
        ZIndex = 1,
    }, parent)
    round(card, 4)
    addStroke(card, GUI.cardBorder, 1)

    new("TextLabel", {
        Name = "Title",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(16, 8),
        Size = UDim2.new(1, -32, 0, 22),
        Font = Enum.Font.GothamBold,
        Text = title,
        TextSize = 15,
        TextColor3 = GUI.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 2,
    }, card)

    new("Frame", {
        Name = "HeaderLine",
        Position = UDim2.fromOffset(16, 36),
        Size = UDim2.new(1, -32, 0, 1),
        BackgroundColor3 = GUI.separator,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, card)

    return card
end

local function addRow(card, rowIndex, title)
    local row = new("Frame", {
        Name = "Row_" .. title,
        Position = UDim2.fromOffset(12, CARD_ROWS_TOP + rowIndex * ROW_H),
        Size = UDim2.new(1, -24, 0, ROW_H - 2),
        BackgroundColor3 = GUI.rowHover,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, card)
    round(row, 4)

    local label = new("TextLabel", {
        Name = "Label",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(6, 0),
        Size = UDim2.new(1, -12, 1, 0),
        Font = Enum.Font.Gotham,
        Text = title,
        TextSize = 14,
        TextColor3 = GUI.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 3,
    }, row)

    return row, label
end

local function addRowOverlay(row, callback)
    local overlay = new("TextButton", {
        Name = "Click",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "",
        ZIndex = 5,
    }, row)
    overlay.MouseEnter:Connect(function()
        row.BackgroundTransparency = 0
    end)
    overlay.MouseLeave:Connect(function()
        row.BackgroundTransparency = 1
    end)
    overlay.MouseButton1Click:Connect(XenoRageRuntime.safe(callback))
    return overlay
end

local function toggleRow(card, rowIndex, title, getter, setter, actionId)
    local row, label = addRow(card, rowIndex, title)
    local keybindW = 0
    if actionId then
        local rowW = COL_W - 24
        keybindW = math.clamp(math.floor(rowW * 0.24), 44, 66)
        label.Size = UDim2.new(1, -(54 + keybindW), 1, 0)
    else
        label.Size = UDim2.new(1, -46, 1, 0)
    end

    local track = new("Frame", {
        Name = "Toggle",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -2, 0.5, 0),
        Size = UDim2.fromOffset(34, 18),
        BackgroundColor3 = GUI.toggleOff,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, row)
    round(track, 9)

    local knob = new("Frame", {
        Name = "Knob",
        Position = UDim2.fromOffset(3, 3),
        Size = UDim2.fromOffset(12, 12),
        BackgroundColor3 = GUI.knobOff,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, track)
    round(knob, 6)

    local function refresh()
        local on = getter() and true or false
        track.BackgroundColor3 = on and GUI.toggleOn or GUI.toggleOff
        knob.BackgroundColor3 = on and GUI.knobOn or GUI.knobOff
        knob.Position = on and UDim2.fromOffset(19, 3) or UDim2.fromOffset(3, 3)
    end

    addRefresher(refresh)
    refresh()

    if actionId then
        local chip = new("TextButton", {
            Name = "Keybind",
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -42, 0.5, 0),
            Size = UDim2.fromOffset(keybindW, 22),
            BackgroundColor3 = GUI.field,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Font = Enum.Font.GothamBold,
            Text = "",
            TextSize = 10,
            TextColor3 = GUI.muted,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 6,
        }, row)
        round(chip, 4)
        local chipStroke = addStroke(chip, GUI.fieldBorder, 1)
        local hovering = false
        local function refreshChip()
            local binding = keybinds[actionId]
            if keybindCapture == actionId then
                chip.Text = "Press..."
                chip.BackgroundColor3 = GUI.selected
                chip.TextColor3 = GUI.text
                chipStroke.Color = GUI.accent
            else
                chip.Text = bindingLabel(binding)
                chip.BackgroundColor3 = GUI.field
                chip.TextColor3 = binding and GUI.accentBright or GUI.muted
                chipStroke.Color = hovering and GUI.accent or GUI.fieldBorder
            end
        end
        addRefresher(refreshChip)
        refreshChip()

        chip.MouseEnter:Connect(function()
            hovering = true
            refreshChip()
        end)
        chip.MouseLeave:Connect(function()
            hovering = false
            refreshChip()
        end)
        chip.MouseButton1Click:Connect(XenoRageRuntime.safe(function()
            beginKeybindCapture(actionId)
        end))
    end

    addRowOverlay(row, function()
        local value = not getter()
        setter(value)
        -- Тихий UI-клик только при переключении чекбокса (не для выбора/слайдеров).
        XenoRageUI.playClick()
        -- Мини-плашка снизу для модулей (настройки вроде Show FOV/Team check пропускаются).
        XenoRageToasts.moduleToast(title, value)
        refreshAllUI()
    end)
end

local function choiceRow(card, rowIndex, title, getter, options, setter)
    local row, label = addRow(card, rowIndex, title)
    local fieldW = 126
    label.Size = UDim2.new(1, -fieldW - 10, 1, 0)

    local field = new("Frame", {
        Name = "Select",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -2, 0.5, 0),
        Size = UDim2.fromOffset(fieldW, 27),
        BackgroundColor3 = GUI.field,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, row)
    round(field, 4)
    addStroke(field, GUI.fieldBorder, 1)

    local valueLabel = new("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(10, 0),
        Size = UDim2.new(1, -32, 1, 0),
        Font = Enum.Font.GothamBold,
        Text = "",
        TextSize = 13,
        TextColor3 = GUI.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 4,
    }, field)

    local arrow = new("TextLabel", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -9, 0.5, 0),
        Size = UDim2.fromOffset(16, 20),
        Font = Enum.Font.GothamBold,
        Text = "▾",
        TextSize = 13,
        TextColor3 = GUI.muted,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 4,
    }, field)

    local function refresh()
        valueLabel.Text = tostring(getter())
    end

    addRefresher(refresh)
    refresh()

    addRowOverlay(row, function()
        local current = getter()
        local nextIndex = 1
        for i = 1, #options do
            if options[i] == current then
                nextIndex = (i % #options) + 1
                break
            end
        end
        setter(options[nextIndex])
        refreshAllUI()
    end)
end

local function sliderRow(card, rowIndex, title, minValue, maxValue, getter, setter)
    local row, label = addRow(card, rowIndex, title)
    local rowW = COL_W - 24
    local valueW = 46
    local sliderW = math.clamp(rowW - 136, 36, 96)
    local fieldX = rowW - valueW - 2
    local sliderX = fieldX - 8 - sliderW
    label.Size = UDim2.new(0, math.max(20, sliderX - 8), 1, 0)

    local track = new("Frame", {
        Name = "Slider",
        Position = UDim2.fromOffset(sliderX, 0),
        Size = UDim2.fromOffset(sliderW, ROW_H - 2),
        BackgroundTransparency = 1,
        Active = true,
        ZIndex = 3,
    }, row)

    local rail = new("Frame", {
        Name = "Rail",
        BackgroundColor3 = GUI.track,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 0, 0.5, -2),
        Size = UDim2.new(1, 0, 0, 4),
        ZIndex = 3,
    }, track)
    round(rail, 2)

    local fill = new("Frame", {
        Name = "Fill",
        BackgroundColor3 = GUI.accent,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 0, 0.5, -2),
        Size = UDim2.new(0, 0, 0, 4),
        ZIndex = 4,
    }, track)
    round(fill, 2)

    local knob = new("Frame", {
        Name = "Knob",
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = GUI.accentBright,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(11, 11),
        Position = UDim2.new(0, 0, 0.5, 0),
        ZIndex = 5,
    }, track)
    round(knob, 6)

    local valueBox = new("Frame", {
        Name = "Value",
        Position = UDim2.fromOffset(fieldX, 4),
        Size = UDim2.fromOffset(valueW, ROW_H - 10),
        BackgroundColor3 = GUI.field,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, row)
    round(valueBox, 4)
    addStroke(valueBox, GUI.fieldBorder, 1)

    local valueLabel = new("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromScale(1, 1),
        Font = Enum.Font.GothamBold,
        Text = "",
        TextSize = 12,
        TextColor3 = GUI.text,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 4,
    }, valueBox)

    local function refresh()
        local value = math.clamp(getter(), minValue, maxValue)
        local pct = (value - minValue) / math.max(maxValue - minValue, 1)
        fill.Size = UDim2.new(pct, 0, 0, 4)
        knob.Position = UDim2.new(pct, 0, 0.5, 0)
        valueLabel.Text = tostring(math.floor(value + 0.5))
    end

    addRefresher(refresh)
    refresh()

    local sliding = false
    local function updateFromInput(input)
        local rel = (input.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1)
        local value = minValue + math.clamp(rel, 0, 1) * (maxValue - minValue)
        setter(math.floor(math.clamp(value, minValue, maxValue) + 0.5))
        refreshAllUI()
    end

    track.InputBegan:Connect(XenoRageRuntime.safe(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            sliding = true
            updateFromInput(input)
            input.Changed:Connect(XenoRageRuntime.safe(function()
                if input.UserInputState == Enum.UserInputState.End then
                    sliding = false
                end
            end))
        end
    end))

    UserInputService.InputChanged:Connect(XenoRageRuntime.safe(function(input)
        if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            updateFromInput(input)
        end
    end))
end

local function infoRow(card, rowIndex, title, valueGetter, valueColor)
    local row, label = addRow(card, rowIndex, title)
    label.Size = UDim2.new(1, -144, 1, 0)

    local valueLabel = new("TextLabel", {
        Name = "Value",
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -4, 0.5, 0),
        Size = UDim2.fromOffset(132, ROW_H - 4),
        Font = Enum.Font.GothamBold,
        Text = "",
        TextSize = 13,
        TextColor3 = valueColor or GUI.accentBright,
        TextXAlignment = Enum.TextXAlignment.Right,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 3,
    }, row)

    local function refresh()
        local value = valueGetter
        if type(valueGetter) == "function" then
            value = valueGetter()
        end
        valueLabel.Text = tostring(value)
    end

    addRefresher(refresh)
    refresh()
end

local function actionRow(card, rowIndex, title, buttonText, callback)
    local row, label = addRow(card, rowIndex, title)
    label.Size = UDim2.new(1, -110, 1, 0)

    local button = new("TextButton", {
        Name = "Action",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -2, 0.5, 0),
        Size = UDim2.fromOffset(96, 27),
        BackgroundColor3 = GUI.field,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Font = Enum.Font.GothamBold,
        Text = buttonText,
        TextSize = 12,
        TextColor3 = GUI.accentBright,
        ZIndex = 4,
    }, row)
    round(button, 4)
    local stroke = addStroke(button, GUI.fieldBorder, 1)

    button.MouseEnter:Connect(function()
        button.BackgroundColor3 = GUI.selected
        stroke.Color = GUI.accent
    end)
    button.MouseLeave:Connect(function()
        button.BackgroundColor3 = GUI.field
        stroke.Color = GUI.fieldBorder
    end)
    button.MouseButton1Click:Connect(XenoRageRuntime.safe(function()
        callback()
        refreshAllUI()
    end))
end

local function keybindRow(card, rowIndex, actionId)
    local title = KEYBIND_TITLES[actionId] or actionId
    local row, label = addRow(card, rowIndex, title)
    local fieldW = 126
    label.Size = UDim2.new(1, -fieldW - 10, 1, 0)

    local button = new("TextButton", {
        Name = "Keybind",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -2, 0.5, 0),
        Size = UDim2.fromOffset(fieldW, 27),
        BackgroundColor3 = GUI.field,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Font = Enum.Font.GothamBold,
        Text = "",
        TextSize = 12,
        TextColor3 = GUI.accentBright,
        ZIndex = 4,
    }, row)
    round(button, 4)
    local stroke = addStroke(button, GUI.fieldBorder, 1)

    local hovering = false
    local function refresh()
        if keybindCapture == actionId then
            button.Text = "Press key..."
            button.BackgroundColor3 = GUI.selected
            button.TextColor3 = GUI.text
            stroke.Color = GUI.accent
        else
            button.Text = bindingLabel(keybinds[actionId])
            button.BackgroundColor3 = hovering and GUI.selected or GUI.field
            button.TextColor3 = GUI.accentBright
            stroke.Color = hovering and GUI.accent or GUI.fieldBorder
        end
    end

    addRefresher(refresh)
    refresh()

    button.MouseEnter:Connect(function()
        hovering = true
        refresh()
    end)
    button.MouseLeave:Connect(function()
        hovering = false
        refresh()
    end)
    button.MouseButton1Click:Connect(XenoRageRuntime.safe(function()
        beginKeybindCapture(actionId)
    end))
end

-- ===================== PAGES =====================

-- Ragebot
do
    local page = pages.ragebot

    local aimCard = makeCard(page, PAGE_PAD, PAGE_TOP, COL_W, 4, "Aimbot")
    toggleRow(aimCard, 0, "Aimbot",
        function() return aimbotEnabled end,
        function(value) setAimbotState(value) end, "aimbot")
    sliderRow(aimCard, 1, "Aim FOV", 20, 400,
        function() return aimFov end,
        function(value) aimFov = value end)
    sliderRow(aimCard, 2, "Aim speed", 1, 40,
        function() return aimSpeed end,
        function(value) aimSpeed = value end)
    toggleRow(aimCard, 3, "Show FOV",
        function() return CONFIG.ShowAimFov end,
        function(value) CONFIG.ShowAimFov = value end, "showFov")

    local targetCard = makeCard(page, COL2_X, PAGE_TOP, COL_W, 5, "Targeting")
    choiceRow(targetCard, 0, "Target",
        function() return targetMode end,
        { "Head", "Body" },
        function(value) setTargetMode(value) end)
    toggleRow(targetCard, 1, "Sticky target",
        function() return stickyTargetEnabled end,
        function(value) setStickyTargetState(value) end, "stickyTarget")
    toggleRow(targetCard, 2, "Visible only",
        function() return CONFIG.WallCheck end,
        function(value) CONFIG.WallCheck = value end, "visibleOnly")
    toggleRow(targetCard, 3, "Team check",
        function() return CONFIG.TeamCheck end,
        function(value) CONFIG.TeamCheck = value end, "teamCheck")
    sliderRow(targetCard, 4, "Max distance", 0, 500,
        function() return CONFIG.MaxDistance end,
        function(value) CONFIG.MaxDistance = value end)

    local triggerCard = makeCard(page, PAGE_PAD, PAGE_TOP + cardHeight(4) + 8, COL_W, 2, "Triggerbot")
    toggleRow(triggerCard, 0, "Auto Shoot",
        function() return XenoRageTrigger.isEnabled() end,
        function(value) XenoRageTrigger.setEnabled(value) end, "autoShoot")
    sliderRow(triggerCard, 1, "Trigger ms", 0, 1000,
        function() return XenoRageTrigger.getDelayMs() end,
        function(value) XenoRageTrigger.setDelayMs(value) end)

    local spinCard = makeCard(page, PAGE_PAD, PAGE_TOP + cardHeight(4) + 8 + cardHeight(2) + 8, COL_W, 2, "Spinbot")
    toggleRow(spinCard, 0, "Spinbot",
        function() return spinEnabled end,
        function(value) setSpinState(value) end, "spinbot")
    sliderRow(spinCard, 1, "Spin speed", 0, 1440,
        function() return spinSpeed end,
        function(value) setSpinSpeed(value) end)

    local moveCard = makeCard(page, COL2_X, PAGE_TOP + cardHeight(5) + COL_GAP, COL_W, 4, "Movement")
    toggleRow(moveCard, 0, "Auto Bhop",
        function() return autoBhopEnabled end,
        function(value) autoBhopEnabled = value end, "autoBhop")
    toggleRow(moveCard, 1, "Jump Power",
        function() return XenoRageJump.isPowerEnabled() end,
        function(value) XenoRageJump.setPowerEnabled(value) end, "jumpPower")
    sliderRow(moveCard, 2, "Jump power", 50, 500,
        function() return XenoRageJump.getPower() end,
        function(value) XenoRageJump.setPower(value) end)
    toggleRow(moveCard, 3, "Infinite Jump",
        function() return XenoRageJump.isInfiniteEnabled() end,
        function(value) XenoRageJump.setInfiniteEnabled(value) end, "infiniteJump")
end

-- Target
do
    local page = pages.target

    local targetCard = makeCard(page, PAGE_PAD, PAGE_TOP, COL_W, 5, "Targeting")
    choiceRow(targetCard, 0, "Target",
        function() return targetMode end,
        { "Head", "Body" },
        function(value) setTargetMode(value) end)
    toggleRow(targetCard, 1, "Sticky target",
        function() return stickyTargetEnabled end,
        function(value) setStickyTargetState(value) end, "stickyTarget")
    toggleRow(targetCard, 2, "Visible only",
        function() return CONFIG.WallCheck end,
        function(value) CONFIG.WallCheck = value end, "visibleOnly")
    toggleRow(targetCard, 3, "Team check",
        function() return CONFIG.TeamCheck end,
        function(value) CONFIG.TeamCheck = value end, "teamCheck")
    sliderRow(targetCard, 4, "Max distance", 0, 500,
        function() return CONFIG.MaxDistance end,
        function(value) CONFIG.MaxDistance = value end)

    local aimCard = makeCard(page, COL2_X, PAGE_TOP, COL_W, 4, "Aimbot")
    toggleRow(aimCard, 0, "Aimbot",
        function() return aimbotEnabled end,
        function(value) setAimbotState(value) end, "aimbot")
    sliderRow(aimCard, 1, "Aim FOV", 20, 400,
        function() return aimFov end,
        function(value) aimFov = value end)
    sliderRow(aimCard, 2, "Aim speed", 1, 40,
        function() return aimSpeed end,
        function(value) aimSpeed = value end)
    toggleRow(aimCard, 3, "Show FOV",
        function() return CONFIG.ShowAimFov end,
        function(value) CONFIG.ShowAimFov = value end, "showFov")
end

-- Spinbot
do
    local page = pages.spinbot

    local spinCard = makeCard(page, PAGE_PAD, PAGE_TOP, COL_W, 3, "Spinbot")
    toggleRow(spinCard, 0, "Spinbot",
        function() return spinEnabled end,
        function(value) setSpinState(value) end, "spinbot")
    sliderRow(spinCard, 1, "Spin speed", 0, 1440,
        function() return spinSpeed end,
        function(value) setSpinSpeed(value) end)
    sliderRow(spinCard, 2, "Look up", 0, 80,
        function() return spinLookUp end,
        function(value) spinLookUp = value end)

    local speedCard = makeCard(page, PAGE_PAD, PAGE_TOP + cardHeight(3) + COL_GAP, COL_W, 2, "Speed")
    toggleRow(speedCard, 0, "Speed",
        function() return speedEnabled end,
        function(value) speedEnabled = value end, "speed")
    sliderRow(speedCard, 1, "Speed value", 16, 200,
        function() return speedValue end,
        function(value) speedValue = value end)

    local flightCard = makeCard(page, PAGE_PAD, PAGE_TOP + cardHeight(3) + COL_GAP + cardHeight(2) + COL_GAP, COL_W, 2, "Flight")
    toggleRow(flightCard, 0, "Fly",
        function() return XenoRageFlight.isFlyEnabled() end,
        function(value) XenoRageFlight.setFlyEnabled(value) end, "fly")
    toggleRow(flightCard, 1, "Noclip",
        function() return XenoRageFlight.isNoclipEnabled() end,
        function(value) XenoRageFlight.setNoclipEnabled(value) end, "noclip")

    local moveCard = makeCard(page, COL2_X, PAGE_TOP, COL_W, 8, "Movement")
    toggleRow(moveCard, 0, "Auto Bhop",
        function() return autoBhopEnabled end,
        function(value) autoBhopEnabled = value end, "autoBhop")
    sliderRow(moveCard, 1, "Bhop gain", 1, 10,
        function() return bhopGain end,
        function(value) bhopGain = value end)
    sliderRow(moveCard, 2, "Max speed", 20, 100,
        function() return bhopMaxSpeed end,
        function(value) bhopMaxSpeed = value end)
    toggleRow(moveCard, 3, "Jump Power",
        function() return XenoRageJump.isPowerEnabled() end,
        function(value) XenoRageJump.setPowerEnabled(value) end, "jumpPower")
    sliderRow(moveCard, 4, "Jump power", 50, 500,
        function() return XenoRageJump.getPower() end,
        function(value) XenoRageJump.setPower(value) end)
    toggleRow(moveCard, 5, "Infinite Jump",
        function() return XenoRageJump.isInfiniteEnabled() end,
        function(value) XenoRageJump.setInfiniteEnabled(value) end, "infiniteJump")
    toggleRow(moveCard, 6, "Third Person",
        function() return thirdPersonEnabled end,
        function(value) setThirdPersonState(value) end, "thirdPerson")
    sliderRow(moveCard, 7, "Fly speed", 10, 200,
        function() return XenoRageFlight.getFlySpeed() end,
        function(value) XenoRageFlight.setFlySpeed(value) end)
end

-- Players (ESP)
do
    local page = pages.players

    local playerCard = makeCard(page, PAGE_PAD, PAGE_TOP, COL_W, 3, "Players")
    toggleRow(playerCard, 0, "ESP",
        function() return espEnabled end,
        function(value) espEnabled = value end, "esp")
    toggleRow(playerCard, 1, "Team check",
        function() return CONFIG.TeamCheck end,
        function(value) CONFIG.TeamCheck = value end, "teamCheck")
    sliderRow(playerCard, 2, "Max distance", 0, 500,
        function() return CONFIG.MaxDistance end,
        function(value) CONFIG.MaxDistance = value end)

    local elementCard = makeCard(page, COL2_X, PAGE_TOP, COL_W, 6, "Elements")
    toggleRow(elementCard, 0, "Box",
        function() return CONFIG.ShowBox end,
        function(value) CONFIG.ShowBox = value end, "box")
    toggleRow(elementCard, 1, "Names",
        function() return CONFIG.ShowNames end,
        function(value) CONFIG.ShowNames = value end, "names")
    toggleRow(elementCard, 2, "Distance",
        function() return CONFIG.ShowDistance end,
        function(value) CONFIG.ShowDistance = value end, "distance")
    toggleRow(elementCard, 3, "Health",
        function() return CONFIG.ShowHealth end,
        function(value) CONFIG.ShowHealth = value end, "health")
    toggleRow(elementCard, 4, "Tracer",
        function() return CONFIG.ShowTracer end,
        function(value) CONFIG.ShowTracer = value end, "tracer")
    toggleRow(elementCard, 5, "Skeleton",
        function() return CONFIG.ShowSkeleton end,
        function(value) CONFIG.ShowSkeleton = value end, "skeleton")
end

-- View
do
    local page = pages.view

    local cameraCard = makeCard(page, PAGE_PAD, PAGE_TOP, COL_W, 1, "Camera")
    toggleRow(cameraCard, 0, "Third Person",
        function() return thirdPersonEnabled end,
        function(value) setThirdPersonState(value) end, "thirdPerson")

    local worldCard = makeCard(page, PAGE_PAD, PAGE_TOP + cardHeight(1) + COL_GAP, COL_W, 2, "World")
    toggleRow(worldCard, 0, "Fullbright / No Fog",
        function() return XenoRageFullbright.isEnabled() end,
        function(value) XenoRageFullbright.toggle(value) end, "fullbright")
    toggleRow(worldCard, 1, "Ambience",
        function() return XenoRageAmbience.isEnabled() end,
        function(value) XenoRageAmbience.toggle(value) end, "ambience")

    local controlsCard = makeCard(page, COL2_X, PAGE_TOP, COL_W, 6, "Controls")
    keybindRow(controlsCard, 0, "menu")
    keybindRow(controlsCard, 1, "aimbot")
    keybindRow(controlsCard, 2, "esp")
    keybindRow(controlsCard, 3, "thirdPerson")
    keybindRow(controlsCard, 4, "clickTeleport")
    keybindRow(controlsCard, 5, "panic")

    local statusCard = makeCard(page, PAGE_PAD, PAGE_TOP + cardHeight(1) + COL_GAP + cardHeight(2) + COL_GAP, COL_W, 4, "Status")
    infoRow(statusCard, 0, "Aimbot",
        function() return aimbotEnabled and "Enabled" or "Disabled" end)
    infoRow(statusCard, 1, "Spinbot",
        function() return spinEnabled and "Enabled" or "Disabled" end)
    infoRow(statusCard, 2, "ESP",
        function() return espEnabled and "Enabled" or "Disabled" end)
    infoRow(statusCard, 3, "Speed",
        function() return speedEnabled and "Enabled" or "Disabled" end)

    local performanceCard = makeCard(page, COL2_X, PAGE_TOP + cardHeight(6) + COL_GAP, COL_W, 2, "Performance")
    toggleRow(performanceCard, 0, "Low texture",
        function() return XenoRageLowTexture.isEnabled() end,
        function(value) XenoRageLowTexture.toggle(value) end, "lowTexture")
    infoRow(performanceCard, 1, "Optimized",
        function()
            local count = XenoRageLowTexture.count()
            return count > 0 and (tostring(count) .. " objects") or "None"
        end, GUI.text)
end

-- Ambience
do
    local page = pages.ambience

    local ambienceCard = makeCard(page, PAGE_PAD, PAGE_TOP, COL_W, 4, "Ambience")
    toggleRow(ambienceCard, 0, "Ambience",
        function() return XenoRageAmbience.isEnabled() end,
        function(value) XenoRageAmbience.toggle(value) end, "ambience")
    choiceRow(ambienceCard, 1, "Time",
        function() return XenoRageAmbience.getTime() end,
        XenoRageAmbience.timeOptions,
        function(value) XenoRageAmbience.setTime(value) end)
    choiceRow(ambienceCard, 2, "Weather",
        function() return XenoRageAmbience.getWeather() end,
        XenoRageAmbience.weatherOptions,
        function(value) XenoRageAmbience.setWeather(value) end)
    sliderRow(ambienceCard, 3, "Fog", 0, 100,
        function() return XenoRageAmbience.getFog() end,
        function(value) XenoRageAmbience.setFog(value) end)

    local sceneCard = makeCard(page, COL2_X, PAGE_TOP, COL_W, 4, "Scene")
    infoRow(sceneCard, 0, "Time",
        function() return XenoRageAmbience.getTime() end, GUI.text)
    infoRow(sceneCard, 1, "Weather",
        function() return XenoRageAmbience.getWeather() end, GUI.text)
    infoRow(sceneCard, 2, "Fog",
        function() return tostring(XenoRageAmbience.getFog()) .. "%" end, GUI.text)
    infoRow(sceneCard, 3, "Particles",
        function()
            local count = XenoRageAmbience.getParticleCount()
            local kind = XenoRageAmbience.getParticleKind()
            if count > 0 and kind then
                return kind .. " " .. tostring(count)
            end
            return "None"
        end, GUI.text)
end

-- Hitmarker
do
    local page = pages.hitmarker

    local hitCard = makeCard(page, PAGE_PAD, PAGE_TOP, COL_W, 4, "Hitmarker")
    toggleRow(hitCard, 0, "Hitmarker",
        function() return XenoRageHitmarker.isEnabled() end,
        function(value) XenoRageHitmarker.setEnabled(value) end, "hitmarker")
    choiceRow(hitCard, 1, "Crosshair",
        function() return XenoRageHitmarker.getCrosshair() end,
        XenoRageHitmarker.crosshairOptions,
        function(value) XenoRageHitmarker.setCrosshair(value) end)
    choiceRow(hitCard, 2, "Flash",
        function() return XenoRageHitmarker.getFlash() end,
        XenoRageHitmarker.flashOptions,
        function(value) XenoRageHitmarker.setFlash(value) end)
    choiceRow(hitCard, 3, "Sound",
        function() return XenoRageHitmarker.getSound() end,
        XenoRageHitmarker.soundOptions,
        function(value) XenoRageHitmarker.setSound(value) end)

    local previewCard = makeCard(page, COL2_X, PAGE_TOP, COL_W, 4, "Preview")
    actionRow(previewCard, 0, "Test hit", "Play", function()
        if not XenoRageHitmarker.isEnabled() then
            showToast("Hitmarker is disabled")
        elseif XenoRageHitmarker.trigger() then
            showToast("Hitmarker preview")
        end
    end)
    infoRow(previewCard, 1, "Crosshair", function() return XenoRageHitmarker.getCrosshair() end, GUI.text)
    infoRow(previewCard, 2, "Flash", function() return XenoRageHitmarker.getFlash() end, GUI.text)
    infoRow(previewCard, 3, "Sound", function() return XenoRageHitmarker.getSound() end, GUI.text)
end

-- Main
do
    local page = pages.main

    local togglesCard = makeCard(page, PAGE_PAD, PAGE_TOP, COL_W, 10, "Main")
    toggleRow(togglesCard, 0, "Aimbot",
        function() return aimbotEnabled end,
        function(value) setAimbotState(value) end, "aimbot")
    toggleRow(togglesCard, 1, "Spinbot",
        function() return spinEnabled end,
        function(value) setSpinState(value) end, "spinbot")
    toggleRow(togglesCard, 2, "Auto Bhop",
        function() return autoBhopEnabled end,
        function(value) autoBhopEnabled = value end, "autoBhop")
    toggleRow(togglesCard, 3, "ESP",
        function() return espEnabled end,
        function(value) espEnabled = value end, "esp")
    toggleRow(togglesCard, 4, "Third Person",
        function() return thirdPersonEnabled end,
        function(value) setThirdPersonState(value) end, "thirdPerson")
    toggleRow(togglesCard, 5, "Speed",
        function() return speedEnabled end,
        function(value) speedEnabled = value end, "speed")
    toggleRow(togglesCard, 6, "Low texture",
        function() return XenoRageLowTexture.isEnabled() end,
        function(value) XenoRageLowTexture.toggle(value) end, "lowTexture")
    toggleRow(togglesCard, 7, "Auto Shoot",
        function() return XenoRageTrigger.isEnabled() end,
        function(value) XenoRageTrigger.setEnabled(value) end, "autoShoot")
    toggleRow(togglesCard, 8, "Jump Power",
        function() return XenoRageJump.isPowerEnabled() end,
        function(value) XenoRageJump.setPowerEnabled(value) end, "jumpPower")
    toggleRow(togglesCard, 9, "Infinite Jump",
        function() return XenoRageJump.isInfiniteEnabled() end,
        function(value) XenoRageJump.setInfiniteEnabled(value) end, "infiniteJump")

    local keysCard = makeCard(page, COL2_X, PAGE_TOP, COL_W, 6, "Keybinds")
    keybindRow(keysCard, 0, "menu")
    keybindRow(keysCard, 1, "aimbot")
    keybindRow(keysCard, 2, "esp")
    keybindRow(keysCard, 3, "thirdPerson")
    keybindRow(keysCard, 4, "clickTeleport")
    keybindRow(keysCard, 5, "panic")
end

-- Teleport
do
    local page = pages.teleport

    local cardW = CONTENT_W - PAGE_PAD * 2
    local cardH = math.max(280, CONTENT_H - PAGE_TOP - 14)
    local teleportCard = makeCard(page, PAGE_PAD, PAGE_TOP, cardW, 0, "Teleport")
    teleportCard.Size = UDim2.fromOffset(cardW, cardH)

    local teleportTarget = nil
    local teleportRows = {}

    local selectedLabel = new("TextLabel", {
        Name = "TeleportSelected",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(16, 46),
        Size = UDim2.new(1, -128, 0, 28),
        Font = Enum.Font.GothamBold,
        Text = "Selected: None",
        TextSize = 13,
        TextColor3 = GUI.accentBright,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 3,
    }, teleportCard)

    local refreshBtn = new("TextButton", {
        Name = "RefreshPlayers",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -16, 0, 47),
        Size = UDim2.fromOffset(92, 26),
        BackgroundColor3 = GUI.field,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "Refresh",
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = GUI.text,
        ZIndex = 4,
    }, teleportCard)
    round(refreshBtn, 4)
    addStroke(refreshBtn, GUI.fieldBorder, 1)

    local listY = 82
    local listH = math.max(70, cardH - listY - 50)
    local listFrame = new("ScrollingFrame", {
        Name = "TeleportList",
        Position = UDim2.fromOffset(16, listY),
        Size = UDim2.new(1, -32, 0, listH),
        BackgroundColor3 = GUI.field,
        BorderSizePixel = 0,
        CanvasSize = UDim2.fromOffset(0, 0),
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = GUI.accent,
        ScrollBarImageTransparency = 0.15,
        ClipsDescendants = true,
        Active = true,
        ZIndex = 2,
    }, teleportCard)
    round(listFrame, 4)
    addStroke(listFrame, GUI.fieldBorder, 1)

    local emptyLabel = new("TextLabel", {
        Name = "TeleportEmpty",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, -8, 1, 0),
        Font = Enum.Font.Gotham,
        Text = "No other players on the server",
        TextSize = 13,
        TextColor3 = GUI.muted,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        Visible = false,
        ZIndex = 3,
    }, listFrame)

    local hintLabel = new("TextLabel", {
        Name = "TeleportHint",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(16, cardH - 46),
        Size = UDim2.new(1, -196, 0, 32),
        Font = Enum.Font.Gotham,
        Text = "",
        TextSize = 12,
        TextColor3 = GUI.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 3,
    }, teleportCard)

    local teleportBtn = new("TextButton", {
        Name = "TeleportButton",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -16, 0, cardH - 48),
        Size = UDim2.fromOffset(156, 32),
        BackgroundColor3 = GUI.accent,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "Teleport",
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextColor3 = Color3.fromRGB(245, 250, 255),
        ZIndex = 4,
    }, teleportCard)
    round(teleportBtn, 5)
    addStroke(teleportBtn, GUI.accentBright, 1, 0.35)

    local ROW_HEIGHT = 34
    local ROW_STEP = 38
    local ROW_X = 6
    local ROW_PAD = 6
    local HOVER_COLOR = Color3.fromRGB(17, 36, 55)

    local function displayNameOf(player)
        return player.DisplayName or player.Name
    end

    local function updateTeleportSelectionVisuals()
        if teleportTarget then
            selectedLabel.Text = "Selected: " .. displayNameOf(teleportTarget) .. " (@" .. teleportTarget.Name .. ")"
        else
            selectedLabel.Text = "Selected: None"
        end
        for player, data in pairs(teleportRows) do
            local active = (player == teleportTarget)
            data.button.BackgroundColor3 = active and GUI.selected or GUI.rowHover
            data.stroke.Color = active and GUI.accentBright or GUI.cardBorder
            data.stroke.Thickness = active and 1.5 or 1
            data.userLabel.TextColor3 = active and GUI.accentBright or GUI.muted
        end
    end

    local function selectTeleportTarget(player)
        teleportTarget = player
        updateTeleportSelectionVisuals()
    end

    local function teleportToPlayer(target)
        if not target then
            showToast("Select a player first")
            return false
        end
        if target == localPlayer then
            showToast("You are already here")
            return false
        end
        if target.Parent ~= Players then
            showToast("Player left the server")
            return false
        end

        local myCharacter = localPlayer.Character
        local myRoot = myCharacter and myCharacter:FindFirstChild("HumanoidRootPart")
        local myHumanoid = myCharacter and myCharacter:FindFirstChildOfClass("Humanoid")
        if not myCharacter or not myRoot or not myHumanoid or myHumanoid.Health <= 0 then
            showToast("You need to be alive")
            return false
        end

        local targetCharacter = target.Character
        local targetRoot = targetCharacter and targetCharacter:FindFirstChild("HumanoidRootPart")
        local targetHumanoid = targetCharacter and targetCharacter:FindFirstChildOfClass("Humanoid")
        if not targetCharacter or not targetRoot or (targetHumanoid and targetHumanoid.Health <= 0) then
            showToast("Player is not available")
            return false
        end

        local destination = CFrame.new(targetRoot.Position + Vector3.new(0, 0, 4))
        local moved = pcall(function()
            myRoot.CFrame = destination
        end)
        if not moved then
            pcall(function()
                myCharacter:PivotTo(destination)
            end)
        end
        pcall(function()
            myRoot.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        end)
        pcall(function()
            myRoot.Velocity = Vector3.new(0, 0, 0)
        end)
        showToast("Teleported to " .. displayNameOf(target))
        return true
    end

    local function sortedTeleportPlayers()
        local list = {}
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= localPlayer then
                list[#list + 1] = player
            end
        end
        table.sort(list, function(a, b)
            local aName = string.lower(displayNameOf(a))
            local bName = string.lower(displayNameOf(b))
            if aName == bName then
                return string.lower(a.Name) < string.lower(b.Name)
            end
            return aName < bName
        end)
        return list
    end

    local function rebuildTeleportList()
        for _, data in pairs(teleportRows) do
            data.button:Destroy()
        end
        teleportRows = {}

        local players = sortedTeleportPlayers()
        if teleportTarget then
            local stillThere = false
            for _, player in ipairs(players) do
                if player == teleportTarget then
                    stillThere = true
                    break
                end
            end
            if not stillThere then
                teleportTarget = nil
            end
        end

        for index, player in ipairs(players) do
            local row = new("TextButton", {
                Name = "PlayerRow_" .. player.Name,
                Position = UDim2.fromOffset(ROW_X, ROW_PAD + (index - 1) * ROW_STEP),
                Size = UDim2.new(1, -(ROW_X * 2 + 8), 0, ROW_HEIGHT),
                BackgroundColor3 = GUI.rowHover,
                BorderSizePixel = 0,
                AutoButtonColor = false,
                Text = "",
                ZIndex = 3,
            }, listFrame)
            round(row, 4)
            local stroke = addStroke(row, GUI.cardBorder, 1)

            local nameLabel = new("TextLabel", {
                Name = "Name",
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(12, 0),
                Size = UDim2.new(0.55, -16, 1, 0),
                Font = Enum.Font.GothamBold,
                Text = displayNameOf(player),
                TextSize = 13,
                TextColor3 = GUI.text,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 4,
            }, row)

            local userLabel = new("TextLabel", {
                Name = "User",
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -12, 0, 0),
                Size = UDim2.new(0.45, -20, 1, 0),
                Font = Enum.Font.Gotham,
                Text = "@" .. player.Name,
                TextSize = 12,
                TextColor3 = GUI.muted,
                TextXAlignment = Enum.TextXAlignment.Right,
                TextYAlignment = Enum.TextYAlignment.Center,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 4,
            }, row)

            teleportRows[player] = { button = row, stroke = stroke, nameLabel = nameLabel, userLabel = userLabel }

            row.MouseEnter:Connect(function()
                if teleportTarget ~= player then
                    row.BackgroundColor3 = HOVER_COLOR
                end
            end)
            row.MouseLeave:Connect(function()
                if teleportTarget ~= player then
                    row.BackgroundColor3 = GUI.rowHover
                end
            end)
            row.MouseButton1Click:Connect(XenoRageRuntime.safe(function()
                selectTeleportTarget(player)
            end))
        end

        emptyLabel.Visible = (#players == 0)
        hintLabel.Text = "Click Teleport: " .. bindingLabel(keybinds.clickTeleport) .. "  |  "
            .. (#players == 1 and "1 player on server" or (#players .. " players on server"))
        listFrame.CanvasSize = UDim2.new(0, 0, 0, ROW_PAD * 2 + #players * ROW_STEP)
        updateTeleportSelectionVisuals()
    end

    refreshBtn.MouseEnter:Connect(function()
        refreshBtn.BackgroundColor3 = GUI.rowHover
    end)
    refreshBtn.MouseLeave:Connect(function()
        refreshBtn.BackgroundColor3 = GUI.field
    end)
    refreshBtn.MouseButton1Click:Connect(XenoRageRuntime.safe(function()
        rebuildTeleportList()
        showToast("Player list refreshed")
    end))

    teleportBtn.MouseEnter:Connect(function()
        teleportBtn.BackgroundColor3 = GUI.accentBright
    end)
    teleportBtn.MouseLeave:Connect(function()
        teleportBtn.BackgroundColor3 = GUI.accent
    end)
    teleportBtn.MouseButton1Click:Connect(XenoRageRuntime.safe(function()
        teleportToPlayer(teleportTarget)
    end))

    rebuildTeleportList()

    addRefresher(function()
        local count = #sortedTeleportPlayers()
        hintLabel.Text = "Click Teleport: " .. bindingLabel(keybinds.clickTeleport) .. "  |  "
            .. (count == 1 and "1 player on server" or (count .. " players on server"))
    end)

    Players.PlayerAdded:Connect(XenoRageRuntime.safe(function()
        task.delay(0, rebuildTeleportList)
    end))
    Players.PlayerRemoving:Connect(XenoRageRuntime.safe(function(player)
        if player == teleportTarget then
            teleportTarget = nil
        end
        task.delay(0, rebuildTeleportList)
    end))
end

-- Configs
do
    local page = pages.configs

    local configCard = makeCard(page, PAGE_PAD, PAGE_TOP, COL_W, 3, "Configuration")
    actionRow(configCard, 0, "Save current", "Save", function()
        saveCurrentConfig()
    end)
    actionRow(configCard, 1, "Load saved", "Load", function()
        loadCurrentConfig()
    end)
    actionRow(configCard, 2, "Default settings", "Reset", function()
        resetCurrentConfig()
    end)

    local keybindsCard = makeCard(page, PAGE_PAD, PAGE_TOP + cardHeight(3) + COL_GAP, COL_W, 6, "Keybinds")
    keybindRow(keybindsCard, 0, "menu")
    keybindRow(keybindsCard, 1, "aimbot")
    keybindRow(keybindsCard, 2, "esp")
    keybindRow(keybindsCard, 3, "thirdPerson")
    keybindRow(keybindsCard, 4, "clickTeleport")
    keybindRow(keybindsCard, 5, "panic")

    local infoCard = makeCard(page, COL2_X, PAGE_TOP, COL_W, 5, "Info")
    infoRow(infoCard, 0, "Saved config",
        function() return savedConfig and "Available" or "Empty" end)
    infoRow(infoCard, 1, "Storage", "Session", GUI.muted)
    infoRow(infoCard, 2, "Menu key", function() return bindingLabel(keybinds.menu) end, GUI.text)
    infoRow(infoCard, 3, "Panic key", function() return bindingLabel(keybinds.panic) end, GUI.text)
    infoRow(infoCard, 4, "Build", "RAGE 2.8", GUI.accentBright)

    local appearanceCard = makeCard(page, COL2_X, PAGE_TOP + cardHeight(5) + COL_GAP, COL_W, 2, "Appearance")
    choiceRow(appearanceCard, 0, "Rainbow color",
        function() return XenoRageTheme.getColor() end,
        XenoRageTheme.options,
        function(value) XenoRageTheme.setColor(value) end)
    toggleRow(appearanceCard, 1, "Toast notifications",
        function() return XenoRageToasts.isEnabled() end,
        function(value) XenoRageToasts.setEnabled(value) end)
end

-- ===================== DRAGGING & HOTKEYS =====================

local dragging = false
local dragStart = nil
local startPos = nil

dragArea.InputBegan:Connect(XenoRageRuntime.safe(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = window.Position
        input.Changed:Connect(XenoRageRuntime.safe(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end))
    end
end))

UserInputService.InputChanged:Connect(XenoRageRuntime.safe(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement and dragStart and startPos then
        local delta = input.Position - dragStart
        window.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end))

XenoRageHotkeys = { actions = {} }
XenoRagePanic = {}

do
    local actions = XenoRageHotkeys.actions

    -- Panic Key: одной клавишей выключает все активные функции и убирает оверлеи.
    -- Настройки (цвета, FOV, бинды, выбранные элементы ESP) не сбрасываются.
    local function panicDisableAll()
        setAimbotState(false)
        XenoRageTrigger.setEnabled(false)
        setSpinState(false)
        autoBhopEnabled = false
        speedEnabled = false
        restoreBhopSpeed()
        XenoRageJump.setPowerEnabled(false)
        XenoRageJump.setInfiniteEnabled(false)
        setThirdPersonState(false)
        espEnabled = false
        for _, obj in pairs(objects) do
            setVisible(obj, false)
        end
        XenoRageFlight.setFlyEnabled(false)
        XenoRageFlight.setNoclipEnabled(false)
        CONFIG.ShowSkeleton = false
        XenoRageLowTexture.set(false)
        XenoRageFullbright.set(false)
        XenoRageAmbience.set(false)
        XenoRageHitmarker.setEnabled(false)
        XenoRageLoader.skip()
        XenoRageWatermark.setVisible(false)
        XenoRageToasts.clear()
        stickyTargetPlayer = nil
        keybindCapture = nil
        XenoRageMenu.setOpen(false)
        dragging = false
        refreshAllUI()
    end
    XenoRagePanic.trigger = panicDisableAll

    actions.panic = function()
        panicDisableAll()
    end

    actions.menu = function()
        local open = not XenoRageMenu.isOpen()
        XenoRageMenu.setOpen(open)
        if not open then
            dragging = false
        else
            XenoRageWatermark.setVisible(true)
            refreshAllUI()
        end
    end

    actions.clickTeleport = function()
        XenoRageClickTeleport.teleportToLook()
    end

    actions.aimbot = function()
        setAimbotState(not aimbotEnabled)
        XenoRageToasts.moduleToast("Aimbot", aimbotEnabled)
        refreshAllUI()
    end

    actions.showFov = function()
        CONFIG.ShowAimFov = not CONFIG.ShowAimFov
        refreshAllUI()
    end

    actions.stickyTarget = function()
        setStickyTargetState(not stickyTargetEnabled)
        refreshAllUI()
    end

    actions.visibleOnly = function()
        CONFIG.WallCheck = not CONFIG.WallCheck
        refreshAllUI()
    end

    actions.teamCheck = function()
        CONFIG.TeamCheck = not CONFIG.TeamCheck
        refreshAllUI()
    end

    actions.autoShoot = function()
        XenoRageTrigger.setEnabled(not XenoRageTrigger.isEnabled())
        XenoRageToasts.moduleToast("Auto Shoot", XenoRageTrigger.isEnabled())
        refreshAllUI()
    end

    actions.spinbot = function()
        setSpinState(not spinEnabled)
        XenoRageToasts.moduleToast("Spinbot", spinEnabled)
        refreshAllUI()
    end

    actions.autoBhop = function()
        autoBhopEnabled = not autoBhopEnabled
        XenoRageToasts.moduleToast("Auto Bhop", autoBhopEnabled)
        refreshAllUI()
    end

    actions.jumpPower = function()
        XenoRageJump.setPowerEnabled(not XenoRageJump.isPowerEnabled())
        XenoRageToasts.moduleToast("Jump Power", XenoRageJump.isPowerEnabled())
        refreshAllUI()
    end

    actions.infiniteJump = function()
        XenoRageJump.setInfiniteEnabled(not XenoRageJump.isInfiniteEnabled())
        XenoRageToasts.moduleToast("Infinite Jump", XenoRageJump.isInfiniteEnabled())
        refreshAllUI()
    end

    actions.speed = function()
        speedEnabled = not speedEnabled
        XenoRageToasts.moduleToast("Speed", speedEnabled)
        refreshAllUI()
    end

    actions.thirdPerson = function()
        setThirdPersonState(not thirdPersonEnabled)
        XenoRageToasts.moduleToast("Third Person", thirdPersonEnabled)
        refreshAllUI()
    end

    actions.esp = function()
        espEnabled = not espEnabled
        if not espEnabled then
            for _, obj in pairs(objects) do
                setVisible(obj, false)
            end
        end
        XenoRageToasts.moduleToast("ESP", espEnabled)
        refreshAllUI()
    end

    actions.box = function()
        CONFIG.ShowBox = not CONFIG.ShowBox
        XenoRageToasts.moduleToast("Box", CONFIG.ShowBox)
        refreshAllUI()
    end

    actions.names = function()
        CONFIG.ShowNames = not CONFIG.ShowNames
        XenoRageToasts.moduleToast("Names", CONFIG.ShowNames)
        refreshAllUI()
    end

    actions.distance = function()
        CONFIG.ShowDistance = not CONFIG.ShowDistance
        XenoRageToasts.moduleToast("Distance", CONFIG.ShowDistance)
        refreshAllUI()
    end

    actions.health = function()
        CONFIG.ShowHealth = not CONFIG.ShowHealth
        XenoRageToasts.moduleToast("Health", CONFIG.ShowHealth)
        refreshAllUI()
    end

    actions.tracer = function()
        CONFIG.ShowTracer = not CONFIG.ShowTracer
        XenoRageToasts.moduleToast("Tracer", CONFIG.ShowTracer)
        refreshAllUI()
    end

    actions.skeleton = function()
        CONFIG.ShowSkeleton = not CONFIG.ShowSkeleton
        XenoRageToasts.moduleToast("Skeleton", CONFIG.ShowSkeleton)
        refreshAllUI()
    end

    actions.fly = function()
        XenoRageFlight.setFlyEnabled(not XenoRageFlight.isFlyEnabled())
        XenoRageToasts.moduleToast("Fly", XenoRageFlight.isFlyEnabled())
        refreshAllUI()
    end

    actions.noclip = function()
        XenoRageFlight.setNoclipEnabled(not XenoRageFlight.isNoclipEnabled())
        XenoRageToasts.moduleToast("Noclip", XenoRageFlight.isNoclipEnabled())
        refreshAllUI()
    end

    actions.ambience = function()
        XenoRageAmbience.toggle(not XenoRageAmbience.isEnabled())
        XenoRageToasts.moduleToast("Ambience", XenoRageAmbience.isEnabled())
        refreshAllUI()
    end

    actions.lowTexture = function()
        XenoRageLowTexture.toggle(not XenoRageLowTexture.isEnabled())
        XenoRageToasts.moduleToast("Low texture", XenoRageLowTexture.isEnabled())
        refreshAllUI()
    end

    actions.fullbright = function()
        XenoRageFullbright.toggle(not XenoRageFullbright.isEnabled())
        XenoRageToasts.moduleToast("Fullbright / No Fog", XenoRageFullbright.isEnabled())
        refreshAllUI()
    end

    actions.hitmarker = function()
        XenoRageHitmarker.setEnabled(not XenoRageHitmarker.isEnabled())
        XenoRageToasts.moduleToast("Hitmarker", XenoRageHitmarker.isEnabled())
        refreshAllUI()
    end
end

UserInputService.InputBegan:Connect(XenoRageRuntime.safe(function(input, gameProcessed)
    if keybindCapture then
        if not gameProcessed then
            local binding = bindingFromInput(input)
            if binding then
                local okFinish, errFinish = pcall(finishKeybindCapture, binding)
                if not okFinish then
                    XenoRageRuntime.recordError("keybind", errFinish)
                end
            end
        end
        return
    end

    -- Пока игрок печатает в чате/поле ввода, хоткеи (включая Menu и Panic)
    -- не должны срабатывать: иначе Delete/End/буквы случайно переключают функции.
    local okFocused, focusedBox = pcall(function()
        return UserInputService:GetFocusedTextBox()
    end)
    if okFocused and focusedBox ~= nil then
        return
    end

    for actionId, action in pairs(XenoRageHotkeys.actions) do
        local binding = keybinds[actionId]
        if binding and bindingMatches(binding, input) then
            if actionId == "menu" or actionId == "panic" then
                if binding.kind == "key" or not gameProcessed then
                    if actionId ~= "panic" then
                        XenoRageWatermark.setVisible(true)
                    end
                    local okAction, errAction = pcall(action)
                    if not okAction then
                        XenoRageRuntime.recordError("hotkey:" .. tostring(actionId), errAction)
                    end
                    return
                end
            elseif not gameProcessed then
                XenoRageWatermark.setVisible(true)
                local okAction, errAction = pcall(action)
                if not okAction then
                    XenoRageRuntime.recordError("hotkey:" .. tostring(actionId), errAction)
                end
                return
            end
        end
    end
end))

selectPage("ragebot")
refreshAllUI()

-- ===================== ОБНОВЛЕНИЕ =====================

do
    local ESP_UPDATE_INTERVAL = 1 / 30
    local espAccum = ESP_UPDATE_INTERVAL
    local espWasActive = false
    local repairAccum = 0
    local aimStall = 0
    local spinStall = 0
    local lastAimFrames = XenoRageRuntime.aimbotFrameCount
    local lastSpinFrames = XenoRageRuntime.spinFrameCount

    local function hideAllESP()
        for _, obj in pairs(objects) do
            setVisible(obj, false)
        end
    end

    local function updateAllESP()
        local camera = Workspace.CurrentCamera
        if not camera then
            hideAllESP()
            return
        end
        local viewport = camera.ViewportSize
        local cameraPos = camera.CFrame.Position
        local originX = viewport.X * 0.5
        local originY = viewport.Y
        for player, obj in pairs(objects) do
            if not player.Parent then
                setVisible(obj, false)
            else
                -- Ошибка на одном персонаже не должна останавливать ESP остальных.
                local okESP = pcall(updateESP, player, obj, camera, cameraPos, viewport, originX, originY)
                if not okESP then
                    setVisible(obj, false)
                end
            end
        end
    end

    local function runGuard(name, fn, ...)
        if type(fn) ~= "function" then
            return
        end
        local ok, err = pcall(fn, ...)
        if not ok then
            XenoRageRuntime.recordError(name, err)
        end
    end

    local function onMainRenderStep(dt)
        dt = XenoRageRuntime.cleanDelta(dt)

        -- 1) Возвращаем потерянные ScreenGui на место (иногда их сносит игра/экзекутор).
        pcall(XenoRageRuntime.repairGuis)
        repairAccum = repairAccum + dt
        if screenGui == nil or screenGui.Parent == nil or repairAccum >= 1 then
            repairAccum = 0
            runGuard("esp-repair", XenoRageRuntime.repairESP)
        end

        -- 2) Сторож привязок аимбота и спинбота: если колбэк перестал вызываться
        -- (UnbindFromRenderStep, сбой экзекутора), перепривязываем его на место.
        local aimFrames = XenoRageRuntime.aimbotFrameCount
        if aimFrames == lastAimFrames then
            aimStall = aimStall + dt
        else
            lastAimFrames = aimFrames
            aimStall = 0
        end
        if aimStall >= 1.5 then
            aimStall = 0
            if XenoRageRuntime.ensureAimbotBinding then
                runGuard("aimbot-rebind", XenoRageRuntime.ensureAimbotBinding)
            end
        end

        local spinFrames = XenoRageRuntime.spinFrameCount
        if spinFrames == lastSpinFrames then
            spinStall = spinStall + dt
        else
            lastSpinFrames = spinFrames
            spinStall = 0
        end
        if spinStall >= 1.5 then
            spinStall = 0
            if XenoRageRuntime.ensureSpinBinding then
                runGuard("spinbot-rebind", XenoRageRuntime.ensureSpinBinding)
            end
        end

        -- 3) ESP не зависит от того, приатачен ли ScreenGui в данный момент:
        -- даже при потере родителя объекты продолжают обновляться, а repairESP
        -- возвращает/пересоздаёт контейнер.
        local okEspFrame, espErr = pcall(function()
            if not espEnabled then
                if espWasActive then
                    hideAllESP()
                    espWasActive = false
                end
                espAccum = ESP_UPDATE_INTERVAL
            else
                espWasActive = true
                espAccum = espAccum + dt
                if espAccum >= ESP_UPDATE_INTERVAL then
                    espAccum = espAccum % ESP_UPDATE_INTERVAL
                    updateAllESP()
                end
            end
        end)
        if not okEspFrame then
            XenoRageRuntime.recordError("esp", espErr)
            pcall(hideAllESP)
        end

        -- 4) Каждая подсистема изолирована: ошибка в одной не обрывает остальные и
        -- не оставляет чит в состоянии «меню открывается, а функции молчат».
        runGuard("theme", XenoRageTheme.update, dt)
        runGuard("glow", XenoRageGlow.update, dt)
        runGuard("toasts", XenoRageToasts.update, dt)
        runGuard("watermark", XenoRageWatermark.update, dt)
        runGuard("trigger", XenoRageTrigger.update, dt)
        runGuard("hitmarker", XenoRageHitmarker.update, dt)
        runGuard("flight", XenoRageFlight.update, dt)
        runGuard("fullbright", XenoRageFullbright.update, dt)
        runGuard("ambience", XenoRageAmbience.update, dt)
        runGuard("loader", XenoRageLoader.update, dt)
    end

    -- Внешний safe: даже непредвиденная ошибка кадра не отключит RenderStepped
    -- и не остановит остальные подсистемы навсегда.
    RunService.RenderStepped:Connect(XenoRageRuntime.safe(onMainRenderStep))
end
-- RAGE-скрипт для Roblox: Aimbot (включая Sticky target и FOV circle) + Auto Shoot (Triggerbot) + Watermark (neverlose + ник + FPS) + Spinbot (крутилка: модель крутится и смотрит вверх, камера управляется мышкой) + Speed + Auto Bhop (с разгоном) + Jump Power + Infinite Jump + Fly + Noclip + ESP + Skeleton ESP + Third Person + Fullbright / No Fog + Ambience (время суток, небо, туман, дождь и снег) + Low texture + Teleport + Click Teleport (по камере) + Hitmarker (крестик, вспышка и звуки Bubble/Neverlose/Skeet) + экран загрузки (лоадер) с кнопкой INJECT
-- Клиентский скрипт для Xeno и похожих экзекуторов.
-- Меню в стиле Neverlose: Delete | Aimbot: E | ESP: RightShift | Third Person: V | Click Teleport: T | Panic: F8
-- При запуске все функции выключены; лоадер ждёт нажатия INJECT и только потом запускает загрузку.
-- У каждой функции (переключателя) есть своя кнопка бинда прямо в строке; клавиши меняются и в разделе Keybinds.
-- Panic Key (по умолчанию F8) одной клавишей выключает все функции и скрывает меню/ESP/watermark; бинд меняется в Keybinds.
-- Хоткеи (включая Menu и Panic) не срабатывают, пока фокус в текстовом поле/чате.
-- Aimbot и ESP работают только по видимым противникам (проверка стен лучом), когда включён Visible only.

local CONFIG = {
    MenuKey        = Enum.KeyCode.Delete,
    EspToggleKey   = Enum.KeyCode.RightShift,
    AimbotKey      = Enum.KeyCode.E,
    ThirdPersonKey = Enum.KeyCode.V,
    ClickTeleportKey = Enum.KeyCode.T,
    PanicKey       = Enum.KeyCode.F8,

    AimbotEnabled     = false,
    SpinEnabled       = false,
    AutoBhopEnabled   = false,
    SpeedEnabled      = false,
    ESPEnabled        = false,
    ThirdPersonEnabled = false,
    FullbrightEnabled  = false,
    LowTextureEnabled  = false,
    FlyEnabled         = false,
    FlySpeed           = 60,
    NoclipEnabled      = false,
    AmbienceEnabled    = false,
    AmbienceTime       = "Day",
    AmbienceWeather    = "Clear",
    AmbienceFog        = 35,

    TargetMode   = "Head",
    StickyTarget = false,
    AimFOV       = 180,
    AimSpeed     = 22,
    AutoShootEnabled = false,
    TriggerDelayMs   = 100,
    SpinSpeed    = 360,
    SpinLookUp   = 35,
    BhopGain     = 2,
    BhopMaxSpeed = 60,
    SpeedValue   = 40,
    JumpPowerEnabled   = false,
    JumpPowerValue     = 150,
    InfiniteJumpEnabled = false,

    HitmarkerEnabled   = false,
    HitmarkerCrosshair = "X",
    HitmarkerFlash     = "Burst",
    HitmarkerSound     = "Bubble",

    ShowBox      = false,
    ShowNames    = false,
    ShowDistance = false,
    ShowHealth   = false,
    ShowTracer   = false,
    ShowSkeleton = false,
    TeamCheck    = false,
    WallCheck    = false,
    MaxDistance  = 0,
    ShowAimFov   = false,
    RainbowColor = "Rainbow",
    ShowToasts   = true,

    BoxColor     = Color3.fromRGB(255, 70, 100),
    TeamColor    = Color3.fromRGB(80, 220, 120),
    TracerColor  = Color3.fromRGB(255, 70, 100),
    TextColor    = Color3.fromRGB(255, 255, 255),
}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")

local localPlayer = Players.LocalPlayer
if not localPlayer then
    return
end

-- ===================== RUNTIME-ЗАЩИТА =====================

XenoRageRuntime = {
    errors = 0,
    lastError = nil,
    guis = {},
    aimbotFrameCount = 0,
    spinFrameCount = 0,
}

function XenoRageRuntime.recordError(source, err)
    XenoRageRuntime.errors = XenoRageRuntime.errors + 1
    XenoRageRuntime.lastError = tostring(source or "callback") .. ": " .. tostring(err)
end

function XenoRageRuntime.safe(fn)
    if type(fn) ~= "function" then
        return fn
    end
    return function(...)
        local ok, err = pcall(fn, ...)
        if not ok then
            XenoRageRuntime.recordError("callback", err)
        end
    end
end

function XenoRageRuntime.cleanDelta(dt)
    local n = tonumber(dt)
    if not n then
        return 0
    end
    if n ~= n or n == math.huge or n == -math.huge then
        return 0
    end
    if n < 0 then
        return 0
    end
    return n
end

function XenoRageRuntime.trackGui(gui, parent)
    if not gui then
        return
    end
    local list = XenoRageRuntime.guis
    for i = 1, #list do
        if list[i].gui == gui then
            list[i].parent = parent
            return
        end
    end
    list[#list + 1] = { gui = gui, parent = parent }
end

function XenoRageRuntime.fallbackGuiParent()
    local parent = nil
    pcall(function()
        if type(gethui) == "function" then
            parent = gethui()
        end
    end)
    if parent then
        return parent
    end
    pcall(function()
        parent = game:GetService("CoreGui")
    end)
    if parent then
        return parent
    end
    pcall(function()
        parent = localPlayer:FindFirstChild("PlayerGui")
    end)
    return parent
end

function XenoRageRuntime.repairGuis()
    local list = XenoRageRuntime.guis
    for i = 1, #list do
        local entry = list[i]
        local gui = entry.gui
        if gui and gui.Parent == nil then
            local parent = entry.parent
            if not parent or parent.Parent == nil then
                parent = XenoRageRuntime.fallbackGuiParent()
            end
            if parent then
                local ok = pcall(function()
                    gui.Parent = parent
                end)
                if ok then
                    entry.parent = parent
                end
            end
        end
    end
end

function XenoRageRuntime.getErrorCount()
    return XenoRageRuntime.errors
end

function XenoRageRuntime.getLastError()
    return XenoRageRuntime.lastError
end

local aimbotEnabled = CONFIG.AimbotEnabled
local spinEnabled = CONFIG.SpinEnabled
local autoBhopEnabled = CONFIG.AutoBhopEnabled
local speedEnabled = CONFIG.SpeedEnabled
local espEnabled = CONFIG.ESPEnabled
local thirdPersonEnabled = CONFIG.ThirdPersonEnabled
local targetMode = CONFIG.TargetMode
local stickyTargetEnabled = CONFIG.StickyTarget
local stickyTargetPlayer = nil
local aimFov = CONFIG.AimFOV
local aimSpeed = CONFIG.AimSpeed
local spinSpeed = CONFIG.SpinSpeed
local spinLookUp = CONFIG.SpinLookUp
local bhopGain = CONFIG.BhopGain
local bhopMaxSpeed = CONFIG.BhopMaxSpeed
local speedValue = CONFIG.SpeedValue

-- ===================== KEYBINDS =====================

local KEYBIND_TITLES = {
    menu = "Menu",
    aimbot = "Aimbot",
    esp = "ESP",
    thirdPerson = "Third Person",
    clickTeleport = "Click Teleport",
    showFov = "Show FOV",
    stickyTarget = "Sticky target",
    visibleOnly = "Visible only",
    teamCheck = "Team check",
    autoShoot = "Auto Shoot",
    spinbot = "Spinbot",
    autoBhop = "Auto Bhop",
    jumpPower = "Jump Power",
    infiniteJump = "Infinite Jump",
    speed = "Speed",
    box = "Box",
    names = "Names",
    distance = "Distance",
    health = "Health",
    tracer = "Tracer",
    lowTexture = "Low texture",
    fullbright = "Fullbright / No Fog",
    fly = "Fly",
    noclip = "Noclip",
    skeleton = "Skeleton ESP",
    ambience = "Ambience",
    hitmarker = "Hitmarker",
    panic = "Panic Key",
}

local function keyBinding(keyCode)
    return { kind = "key", code = keyCode }
end

local function mouseBinding(inputType)
    return { kind = "mouse", inputType = inputType }
end

local keybinds = {
    menu = keyBinding(CONFIG.MenuKey),
    aimbot = keyBinding(CONFIG.AimbotKey),
    esp = keyBinding(CONFIG.EspToggleKey),
    thirdPerson = keyBinding(CONFIG.ThirdPersonKey),
    clickTeleport = keyBinding(CONFIG.ClickTeleportKey),
    panic = keyBinding(CONFIG.PanicKey),
}

local keybindCapture = nil

local function enumEquals(a, b)
    if a == b then
        return true
    end
    return a ~= nil and b ~= nil and a.Name ~= nil and a.Name == b.Name
end

local function bindingsEqual(a, b)
    if not a or not b or a.kind ~= b.kind then
        return false
    end
    if a.kind == "mouse" then
        return enumEquals(a.inputType, b.inputType)
    end
    return enumEquals(a.code, b.code)
end

local function bindingMatches(binding, input)
    if not binding or not input then
        return false
    end
    if binding.kind == "mouse" then
        return enumEquals(input.UserInputType, binding.inputType)
    end
    return enumEquals(input.KeyCode, binding.code)
end

local function bindingFromInput(input)
    if not input then
        return nil
    end
    local uit = input.UserInputType
    if uit == Enum.UserInputType.MouseButton1
        or uit == Enum.UserInputType.MouseButton2
        or uit == Enum.UserInputType.MouseButton3 then
        return mouseBinding(uit)
    end
    if input.KeyCode ~= nil and input.KeyCode ~= Enum.KeyCode.Unknown then
        return keyBinding(input.KeyCode)
    end
    return nil
end

local KEY_ALIASES = {
    LeftShift = "Left Shift",
    RightShift = "Right Shift",
    LeftControl = "Left Ctrl",
    RightControl = "Right Ctrl",
    LeftAlt = "Left Alt",
    RightAlt = "Right Alt",
    Escape = "Esc",
    Return = "Enter",
}

local function bindingLabel(binding)
    if not binding then
        return "None"
    end
    if binding.kind == "mouse" then
        if enumEquals(binding.inputType, Enum.UserInputType.MouseButton1) then
            return "Mouse 1"
        elseif enumEquals(binding.inputType, Enum.UserInputType.MouseButton2) then
            return "Mouse 2"
        elseif enumEquals(binding.inputType, Enum.UserInputType.MouseButton3) then
            return "Mouse 3"
        end
        return "Mouse"
    end
    local name = binding.code and binding.code.Name or "Key"
    return KEY_ALIASES[name] or name
end

-- ===================== THIRD PERSON =====================

local originalCameraMode = localPlayer.CameraMode
local originalMinZoom = localPlayer.CameraMinZoomDistance
local originalMaxZoom = localPlayer.CameraMaxZoomDistance
local THIRD_PERSON_MIN_ZOOM = 8
local THIRD_PERSON_MAX_ZOOM = 20

local function applyThirdPerson()
    if not thirdPersonEnabled then
        return
    end
    pcall(function()
        if localPlayer.CameraMode ~= Enum.CameraMode.Classic then
            localPlayer.CameraMode = Enum.CameraMode.Classic
        end
        if localPlayer.CameraMaxZoomDistance < THIRD_PERSON_MAX_ZOOM then
            localPlayer.CameraMaxZoomDistance = THIRD_PERSON_MAX_ZOOM
        end
        if localPlayer.CameraMinZoomDistance < THIRD_PERSON_MIN_ZOOM then
            localPlayer.CameraMinZoomDistance = THIRD_PERSON_MIN_ZOOM
        end
    end)
end

local function restoreThirdPersonCamera()
    pcall(function()
        localPlayer.CameraMinZoomDistance = originalMinZoom
        localPlayer.CameraMaxZoomDistance = originalMaxZoom
        localPlayer.CameraMode = originalCameraMode
    end)
end

if thirdPersonEnabled then
    applyThirdPerson()
end

localPlayer.CharacterAdded:Connect(XenoRageRuntime.safe(function()
    if thirdPersonEnabled then
        task.wait(0.1)
        applyThirdPerson()
    end
end))

-- ===================== GUI PARENT =====================

local function createScreenGui(name, displayOrder)
    local gui = Instance.new("ScreenGui")
    gui.Name = name
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = displayOrder
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

    local customParent
    pcall(function()
        if type(gethui) == "function" then
            customParent = gethui()
        end
    end)

    local placed = false
    if customParent then
        placed = pcall(function()
            gui.Parent = customParent
        end)
    end
    if not placed or not gui.Parent then
        placed = pcall(function()
            gui.Parent = game:GetService("CoreGui")
        end)
    end
    if not placed or not gui.Parent then
        gui.Parent = localPlayer:WaitForChild("PlayerGui")
    end
    XenoRageRuntime.trackGui(gui, gui.Parent)
    return gui
end

local screenGui = createScreenGui("XenoRage_ESP", 1000)
local menuGui = createScreenGui("XenoRage_Menu", 2000)
menuGui.Enabled = false

-- ===================== ESP =====================

local objects = {}

local function healthColor(pct)
    if pct > 0.5 then
        return Color3.fromRGB(80, 220, 120)
    elseif pct > 0.25 then
        return Color3.fromRGB(255, 200, 60)
    end
    return Color3.fromRGB(255, 80, 80)
end

local function createESP(player)
    local obj = {}

    local tracer = Instance.new("Frame")
    tracer.Name = "Tracer"
    tracer.AnchorPoint = Vector2.new(0.5, 0.5)
    tracer.BackgroundColor3 = CONFIG.TracerColor
    tracer.BackgroundTransparency = 0.25
    tracer.BorderSizePixel = 0
    tracer.Visible = false
    tracer.Parent = screenGui
    obj.tracer = tracer

    local healthBg = Instance.new("Frame")
    healthBg.Name = "HealthBg"
    healthBg.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    healthBg.BackgroundTransparency = 0.35
    healthBg.BorderSizePixel = 0
    healthBg.Visible = false
    healthBg.Parent = screenGui
    obj.healthBg = healthBg

    local healthFill = Instance.new("Frame")
    healthFill.Name = "HealthFill"
    healthFill.AnchorPoint = Vector2.new(0, 1)
    healthFill.BackgroundColor3 = Color3.fromRGB(80, 220, 120)
    healthFill.BorderSizePixel = 0
    healthFill.Visible = false
    healthFill.Parent = screenGui
    obj.healthFill = healthFill

    local box = Instance.new("Frame")
    box.Name = "Box"
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 0
    box.Visible = false
    box.Parent = screenGui
    obj.box = box
    local stroke = Instance.new("UIStroke")
    stroke.Color = CONFIG.BoxColor
    stroke.Thickness = 1.5
    stroke.Transparency = 0.1
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Parent = box
    obj.stroke = stroke

    local nameLabel = Instance.new("TextLabel")
    nameLabel.Name = "Name"
    nameLabel.AnchorPoint = Vector2.new(0.5, 1)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextSize = 14
    nameLabel.TextColor3 = CONFIG.TextColor
    nameLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    nameLabel.TextStrokeTransparency = 0.3
    nameLabel.Text = player.DisplayName
    nameLabel.Visible = false
    nameLabel.Parent = screenGui
    obj.nameLabel = nameLabel

    local distLabel = Instance.new("TextLabel")
    distLabel.Name = "Distance"
    distLabel.AnchorPoint = Vector2.new(0.5, 0)
    distLabel.BackgroundTransparency = 1
    distLabel.Font = Enum.Font.Gotham
    distLabel.TextSize = 13
    distLabel.TextColor3 = CONFIG.TextColor
    distLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    distLabel.TextStrokeTransparency = 0.3
    distLabel.Text = ""
    distLabel.Visible = false
    distLabel.Parent = screenGui
    obj.distLabel = distLabel

    local skeletonBones = {
        { "Head", "UpperTorso" },
        { "UpperTorso", "LowerTorso" },
        { "UpperTorso", "LeftUpperArm" },
        { "LeftUpperArm", "LeftLowerArm" },
        { "LeftLowerArm", "LeftHand" },
        { "UpperTorso", "RightUpperArm" },
        { "RightUpperArm", "RightLowerArm" },
        { "RightLowerArm", "RightHand" },
        { "LowerTorso", "LeftUpperLeg" },
        { "LeftUpperLeg", "LeftLowerLeg" },
        { "LeftLowerLeg", "LeftFoot" },
        { "LowerTorso", "RightUpperLeg" },
        { "RightUpperLeg", "RightLowerLeg" },
        { "RightLowerLeg", "RightFoot" },
        { "Head", "Torso" },
        { "Torso", "Left Arm" },
        { "Torso", "Right Arm" },
        { "Torso", "Left Leg" },
        { "Torso", "Right Leg" },
    }
    local skeletonFrames = {}
    for i = 1, #skeletonBones do
        local bone = skeletonBones[i]
        local line = Instance.new("Frame")
        line.Name = "SkeletonBone"
        line.AnchorPoint = Vector2.new(0.5, 0.5)
        line.BackgroundColor3 = CONFIG.BoxColor
        line.BackgroundTransparency = 0
        line.BorderSizePixel = 0
        line.Visible = false
        line.Parent = screenGui
        skeletonFrames[i] = { frame = line, a = bone[1], b = bone[2] }
    end
    obj.skeletonFrames = skeletonFrames

    local skeletonPartNames = {
        "Head", "UpperTorso", "LowerTorso", "Torso",
        "LeftUpperArm", "LeftLowerArm", "LeftHand",
        "RightUpperArm", "RightLowerArm", "RightHand",
        "LeftUpperLeg", "LeftLowerLeg", "LeftFoot",
        "RightUpperLeg", "RightLowerLeg", "RightFoot",
        "Left Arm", "Right Arm", "Left Leg", "Right Leg",
    }
    local skeletonPartsCache = nil

    obj.updateSkeleton = function(character, camera, color, shown)
        if not shown or not character or not camera or CONFIG.ShowSkeleton ~= true then
            for i = 1, #skeletonFrames do
                local frame = skeletonFrames[i].frame
                if frame.Visible then
                    frame.Visible = false
                end
            end
            return
        end

        local parts
        if skeletonPartsCache and skeletonPartsCache.character == character then
            parts = skeletonPartsCache.parts
        else
            parts = {}
            for i = 1, #skeletonPartNames do
                local partName = skeletonPartNames[i]
                local part = character:FindFirstChild(partName, true)
                if part then
                    parts[partName] = part
                end
            end
            skeletonPartsCache = { character = character, parts = parts }
        end

        for i = 1, #skeletonFrames do
            local item = skeletonFrames[i]
            local frame = item.frame
            local partA = parts[item.a]
            local partB = parts[item.b]
            local visible = false
            if partA and partB and partA.Parent and partB.Parent then
                local screenA = camera:WorldToViewportPoint(partA.Position)
                local screenB = camera:WorldToViewportPoint(partB.Position)
                if screenA.Z > 0 and screenB.Z > 0 then
                    local dx = screenB.X - screenA.X
                    local dy = screenB.Y - screenA.Y
                    local length = math.sqrt(dx * dx + dy * dy)
                    if length >= 1 then
                        frame.Position = UDim2.fromOffset((screenA.X + screenB.X) * 0.5, (screenA.Y + screenB.Y) * 0.5)
                        frame.Size = UDim2.fromOffset(length, 2)
                        frame.Rotation = math.deg(math.atan2(dy, dx))
                        frame.BackgroundColor3 = color
                        visible = true
                    end
                end
            end
            if frame.Visible ~= visible then
                frame.Visible = visible
            end
        end
    end

    return obj
end

local function setVisibleUnsafe(obj, visible)
    if not obj then
        return
    end
    local shown = visible == true
    local boxVisible = shown and CONFIG.ShowBox == true
    local nameVisible = shown and CONFIG.ShowNames == true
    local distVisible = shown and CONFIG.ShowDistance == true
    local healthVisible = shown and CONFIG.ShowHealth == true
    local tracerVisible = shown and CONFIG.ShowTracer == true
    local skeletonVisible = shown and CONFIG.ShowSkeleton == true
    if obj.box and obj.box.Visible ~= boxVisible then obj.box.Visible = boxVisible end
    if obj.nameLabel and obj.nameLabel.Visible ~= nameVisible then obj.nameLabel.Visible = nameVisible end
    if obj.distLabel and obj.distLabel.Visible ~= distVisible then obj.distLabel.Visible = distVisible end
    if obj.healthBg and obj.healthBg.Visible ~= healthVisible then obj.healthBg.Visible = healthVisible end
    if obj.healthFill and obj.healthFill.Visible ~= healthVisible then obj.healthFill.Visible = healthVisible end
    if obj.tracer and obj.tracer.Visible ~= tracerVisible then obj.tracer.Visible = tracerVisible end
    if not skeletonVisible and obj.skeletonFrames then
        for i = 1, #obj.skeletonFrames do
            local frame = obj.skeletonFrames[i].frame
            if frame and frame.Visible then
                frame.Visible = false
            end
        end
    end
end

local function setVisible(obj, visible)
    local ok = pcall(setVisibleUnsafe, obj, visible)
    return ok
end

local function isTeammate(player)
    return CONFIG.TeamCheck and localPlayer.Team ~= nil and player.Team == localPlayer.Team
end

local function updateESP(player, obj, camera, cameraPos, viewport, originX, originY)
    local cache = obj._cache
    if not cache then
        cache = { lastDistance = -1, lastPct = -1, lastName = nil, fillH = -1 }
        obj._cache = cache
    end

    local character = player.Character
    if not character or not character.Parent then
        cache.character = nil
        cache.humanoid = nil
        cache.rootPart = nil
        setVisible(obj, false)
        return
    end

    local humanoid = cache.humanoid
    local rootPart = cache.rootPart
    if cache.character ~= character
        or not humanoid or humanoid.Parent ~= character
        or not rootPart or rootPart.Parent ~= character then
        humanoid = character:FindFirstChildOfClass("Humanoid")
        rootPart = character:FindFirstChild("HumanoidRootPart")
        cache.character = character
        cache.humanoid = humanoid
        cache.rootPart = rootPart
        cache.bboxCF = nil
        cache.bboxSize = nil
        cache.bboxPos = nil
    end
    if not humanoid or not rootPart or humanoid.Health <= 0 then
        setVisible(obj, false)
        return
    end

    if isTeammate(player) then
        setVisible(obj, false)
        return
    end

    if not camera or not viewport then
        setVisible(obj, false)
        return
    end

    local rootPos = rootPart.Position
    local distance = (cameraPos - rootPos).Magnitude
    if CONFIG.MaxDistance > 0 and distance > CONFIG.MaxDistance then
        setVisible(obj, false)
        return
    end

    local centerScreen = camera:WorldToViewportPoint(rootPos)
    if centerScreen.Z <= 0 then
        setVisible(obj, false)
        return
    end

    -- Кэш GetBoundingBox: пересчёт только при сдвиге > 0.5 стада.
    local cf = cache.bboxCF
    local size = cache.bboxSize
    local bboxPos = cache.bboxPos
    local needBbox = false
    if not cf or not size or not bboxPos then
        needBbox = true
    else
        local dx = rootPos.X - bboxPos.X
        local dy = rootPos.Y - bboxPos.Y
        local dz = rootPos.Z - bboxPos.Z
        if dx * dx + dy * dy + dz * dz > 0.25 then
            needBbox = true
        end
    end
    if needBbox then
        local ok, newCF, newSize = pcall(character.GetBoundingBox, character)
        if ok and newCF and newSize then
            cf = newCF
            size = newSize
            cache.bboxCF = cf
            cache.bboxSize = size
            if not bboxPos then
                bboxPos = rootPos
                cache.bboxPos = bboxPos
            else
                cache.bboxPos = rootPos
            end
        elseif not cf or not size then
            setVisible(obj, false)
            return
        end
    end

    local halfHeight = size.Y * 0.5
    local cfPos = cf.Position
    local upVector = cf.UpVector
    local topWorld = cfPos + upVector * halfHeight
    local bottomWorld = cfPos - upVector * halfHeight
    local topScreen = camera:WorldToViewportPoint(topWorld)
    local bottomScreen = camera:WorldToViewportPoint(bottomWorld)

    if topScreen.Z <= 0 or bottomScreen.Z <= 0 then
        setVisible(obj, false)
        return
    end

    local yTop = math.min(topScreen.Y, bottomScreen.Y)
    local yBottom = math.max(topScreen.Y, bottomScreen.Y)
    local boxHeight = yBottom - yTop
    if boxHeight < 4 then
        setVisible(obj, false)
        return
    end

    local boxWidth = boxHeight * 0.55
    local centerX = centerScreen.X
    local x = centerX - boxWidth / 2
    if x + boxWidth < 0 or x > viewport.X or yBottom < 0 or yTop > viewport.Y then
        setVisible(obj, false)
        return
    end

    setVisible(obj, true)

    local color = CONFIG.BoxColor
    if localPlayer.Team ~= nil and player.Team == localPlayer.Team then
        color = CONFIG.TeamColor
    end
    if obj.updateSkeleton then
        obj.updateSkeleton(character, camera, color, CONFIG.ShowSkeleton == true)
    end

    local px = math.floor(x + 0.5)
    local py = math.floor(yTop + 0.5)
    local pw = math.max(1, math.floor(boxWidth + 0.5))
    local ph = math.max(1, math.floor(boxHeight + 0.5))
    local barX = px - 6

    if cache.boxX ~= px or cache.boxY ~= py or cache.boxW ~= pw or cache.boxH ~= ph then
        cache.boxX = px
        cache.boxY = py
        cache.boxW = pw
        cache.boxH = ph
        obj.box.Position = UDim2.fromOffset(px, py)
        obj.box.Size = UDim2.fromOffset(pw, ph)
        obj.healthBg.Position = UDim2.fromOffset(barX, py)
        obj.healthBg.Size = UDim2.fromOffset(3, ph)
        obj.healthFill.Position = UDim2.fromOffset(barX, py + ph)
    end
    if cache.color ~= color then
        cache.color = color
        obj.stroke.Color = color
        obj.tracer.BackgroundColor3 = color
    end

    local maxHealth = math.max(humanoid.MaxHealth, 1)
    local pct = math.clamp(humanoid.Health / maxHealth, 0, 1)
    local fillH = math.max(0, math.floor(ph * pct))
    if cache.fillH ~= fillH then
        cache.fillH = fillH
        obj.healthFill.Size = UDim2.fromOffset(3, fillH)
    end
    if cache.lastPct ~= pct then
        cache.lastPct = pct
        obj.healthFill.BackgroundColor3 = healthColor(pct)
    end

    local centerXInt = math.floor(centerX)
    local nameY = py - 4
    if cache.nameX ~= centerXInt or cache.nameY ~= nameY then
        cache.nameX = centerXInt
        cache.nameY = nameY
        obj.nameLabel.Position = UDim2.fromOffset(centerXInt, nameY)
    end
    local displayName = player.DisplayName
    if cache.lastName ~= displayName then
        cache.lastName = displayName
        obj.nameLabel.Text = displayName
    end

    local distY = py + ph + 2
    if cache.distX ~= centerXInt or cache.distY ~= distY then
        cache.distX = centerXInt
        cache.distY = distY
        obj.distLabel.Position = UDim2.fromOffset(centerXInt, distY)
    end
    local distValue = math.floor(distance + 0.5)
    if cache.lastDistance ~= distValue then
        cache.lastDistance = distValue
        obj.distLabel.Text = string.format("%d studs", distValue)
    end

    local dx = centerX - originX
    local dy = yBottom - originY
    local length = math.sqrt(dx * dx + dy * dy)
    local tracerX = (originX + centerX) * 0.5
    local tracerY = (originY + yBottom) * 0.5
    if cache.tracerX ~= tracerX or cache.tracerY ~= tracerY then
        cache.tracerX = tracerX
        cache.tracerY = tracerY
        obj.tracer.Position = UDim2.fromOffset(tracerX, tracerY)
    end
    if cache.tracerLen ~= length then
        cache.tracerLen = length
        obj.tracer.Size = UDim2.fromOffset(math.max(1, length), 1)
    end
    local rotation = math.deg(math.atan2(dy, dx))
    if cache.tracerRot ~= rotation then
        cache.tracerRot = rotation
        obj.tracer.Rotation = rotation
    end
end

local function addPlayer(player)
    if player == localPlayer or objects[player] then
        return
    end
    objects[player] = createESP(player)
end

local function removePlayer(player)
    local obj = objects[player]
    if not obj then
        return
    end
    if obj.skeletonFrames then
        for i = 1, #obj.skeletonFrames do
            local frame = obj.skeletonFrames[i].frame
            if frame then
                pcall(function()
                    frame:Destroy()
                end)
            end
        end
    end
    local toDestroy = {
        obj.tracer, obj.healthBg, obj.healthFill, obj.box,
        obj.stroke, obj.nameLabel, obj.distLabel,
    }
    for i = 1, #toDestroy do
        local element = toDestroy[i]
        if element and typeof(element) == "Instance" then
            pcall(function()
                element:Destroy()
            end)
        end
    end
    objects[player] = nil
end

for _, player in ipairs(Players:GetPlayers()) do
    pcall(addPlayer, player)
end
Players.PlayerAdded:Connect(XenoRageRuntime.safe(addPlayer))
Players.PlayerRemoving:Connect(XenoRageRuntime.safe(removePlayer))

function XenoRageRuntime.repairESP()
    local parent = XenoRageRuntime.fallbackGuiParent()
    local guiOk = screenGui ~= nil and screenGui.Parent ~= nil
    if not guiOk then
        if screenGui and parent then
            local attached = pcall(function()
                screenGui.Parent = parent
            end)
            if attached and screenGui.Parent ~= nil then
                guiOk = true
                XenoRageRuntime.trackGui(screenGui, parent)
            end
        end
    end
    if not guiOk then
        if not parent then
            return false
        end
        pcall(function()
            if screenGui then
                screenGui.Enabled = false
            end
        end)
        local ok, newGui = pcall(createScreenGui, "XenoRage_ESP", 1000)
        if not ok or not newGui then
            return false
        end
        screenGui = newGui
        XenoRageRuntime.trackGui(screenGui, screenGui.Parent)
        guiOk = screenGui.Parent ~= nil
    end
    pcall(function()
        screenGui.Enabled = true
    end)

    local function objectHealthy(obj)
        if not obj then
            return false
        end
        if not obj.box or obj.box.Parent ~= screenGui then return false end
        if not obj.nameLabel or obj.nameLabel.Parent ~= screenGui then return false end
        if not obj.distLabel or obj.distLabel.Parent ~= screenGui then return false end
        if not obj.healthBg or obj.healthBg.Parent ~= screenGui then return false end
        if not obj.healthFill or obj.healthFill.Parent ~= screenGui then return false end
        if not obj.tracer or obj.tracer.Parent ~= screenGui then return false end
        if not obj.stroke or obj.stroke.Parent ~= obj.box then return false end
        if type(obj.updateSkeleton) ~= "function" then return false end
        if not obj.skeletonFrames or #obj.skeletonFrames == 0 then return false end
        for i = 1, #obj.skeletonFrames do
            local frame = obj.skeletonFrames[i].frame
            if not frame or frame.Parent ~= screenGui then
                return false
            end
        end
        return true
    end

    local stale = {}
    for player, obj in pairs(objects) do
        if not player.Parent or not objectHealthy(obj) then
            stale[#stale + 1] = player
        end
    end
    for i = 1, #stale do
        pcall(removePlayer, stale[i])
    end
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= localPlayer and player.Parent ~= nil and not objects[player] then
            pcall(addPlayer, player)
        end
    end
    return guiOk
end

-- ===================== VISIBILITY + AIMBOT =====================

do
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true
pcall(function()
    rayParams.RespectCanCollide = true
end)

local rayIgnore = {}

local function isVisible(camera, character, position)
    if not CONFIG.WallCheck then
        return true
    end
    local origin = camera.CFrame.Position
    local direction = position - origin
    if direction.X * direction.X + direction.Y * direction.Y + direction.Z * direction.Z < 0.0001 then
        return true
    end
    local count = 0
    local localCharacter = localPlayer.Character
    if localCharacter then
        count = count + 1
        rayIgnore[count] = localCharacter
    end
    if character then
        count = count + 1
        rayIgnore[count] = character
    end
    if count < 1 then
        rayIgnore[1] = nil
    end
    if count < 2 then
        rayIgnore[2] = nil
    end
    rayParams.FilterDescendantsInstances = rayIgnore
    local okRay, result = pcall(Workspace.Raycast, Workspace, origin, direction, rayParams)
    if not okRay then
        return true
    end
    return result == nil
end

local function getHeadAimPart(character)
    return character:FindFirstChild("Head")
        or character:FindFirstChild("HumanoidRootPart")
end

local function getAimPart(character)
    if targetMode == "Head" then
        return getHeadAimPart(character)
    end
    return character:FindFirstChild("UpperTorso")
        or character:FindFirstChild("Torso")
        or character:FindFirstChild("HumanoidRootPart")
        or character:FindFirstChild("Head")
end

local function getAimCandidate(player, camera, headOnly)
    if not player or player == localPlayer or player.Parent ~= Players or isTeammate(player) then
        return nil
    end
    local character = player.Character
    if not character or not character.Parent then
        return nil
    end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then
        return nil
    end
    local part = headOnly and getHeadAimPart(character) or getAimPart(character)
    if not part then
        return nil
    end
    local pos = part.Position
    if CONFIG.MaxDistance > 0 and (camera.CFrame.Position - pos).Magnitude > CONFIG.MaxDistance then
        return nil
    end
    return pos, part, character
end

local function getValidAimPart(player, camera, headOnly)
    local pos, part, character = getAimCandidate(player, camera, headOnly)
    if not pos then
        return nil
    end
    if not isVisible(camera, character, pos) then
        return nil
    end
    return pos, part
end

local aimCandidates = {}
local aimCandidateCount = 0

local function clearAimCandidates()
    for i = 1, aimCandidateCount do
        local candidate = aimCandidates[i]
        if candidate then
            candidate.player = nil
            candidate.pos = nil
            candidate.part = nil
            candidate.character = nil
        end
    end
    aimCandidateCount = 0
end

local function findAimTarget(camera, headOnly)
    clearAimCandidates()

    local viewport = camera.ViewportSize
    local centerX = viewport.X * 0.5
    local centerY = viewport.Y * 0.5
    local fovSq = aimFov * aimFov
    local playersList = Players:GetPlayers()
    local count = 0

    for i = 1, #playersList do
        local player = playersList[i]
        local okCand, pos, part, character = pcall(getAimCandidate, player, camera, headOnly)
        if okCand and pos then
            local okScreen, screen = pcall(camera.WorldToViewportPoint, camera, pos)
            if okScreen and screen and screen.Z > 0 then
                local dx = screen.X - centerX
                local dy = screen.Y - centerY
                local dist2 = dx * dx + dy * dy
                if dist2 <= fovSq then
                    count = count + 1
                    local candidate = aimCandidates[count]
                    if not candidate then
                        candidate = {}
                        aimCandidates[count] = candidate
                    end
                    candidate.player = player
                    candidate.pos = pos
                    candidate.part = part
                    candidate.character = character
                    candidate.dist2 = dist2
                end
            end
        end
    end
    aimCandidateCount = count

    for i = 2, count do
        local item = aimCandidates[i]
        local j = i - 1
        while j >= 1 and aimCandidates[j].dist2 > item.dist2 do
            aimCandidates[j + 1] = aimCandidates[j]
            j = j - 1
        end
        aimCandidates[j + 1] = item
    end

    local wallCheck = CONFIG.WallCheck
    for i = 1, count do
        local candidate = aimCandidates[i]
        if not wallCheck or isVisible(camera, candidate.character, candidate.pos) then
            local bestPos = candidate.pos
            local bestPlayer = candidate.player
            local bestPart = candidate.part
            clearAimCandidates()
            return bestPos, bestPlayer, bestPart
        end
    end

    clearAimCandidates()
    return nil
end

local function findStickyTarget(camera)
    if stickyTargetPlayer then
        local lockedPos, lockedPart = getValidAimPart(stickyTargetPlayer, camera, false)
        if lockedPos then
            return lockedPos, stickyTargetPlayer, lockedPart
        end
        stickyTargetPlayer = nil
    end

    local bestPos, bestPlayer, bestPart = findAimTarget(camera, false)
    if bestPlayer then
        stickyTargetPlayer = bestPlayer
        return bestPos, bestPlayer, bestPart
    end
    return nil, nil, nil
end

local AIM_SCAN_INTERVAL = 0.04
local aimScanAccum = AIM_SCAN_INTERVAL
local aimTargetPart = nil
local aimTargetPlayer = nil

local function resetAimTarget()
    aimTargetPart = nil
    aimTargetPlayer = nil
end

local function onAimbotFrameUnsafe(dt)
    if not aimbotEnabled then
        stickyTargetPlayer = nil
        resetAimTarget()
        aimScanAccum = AIM_SCAN_INTERVAL
        return
    end
    local camera = Workspace.CurrentCamera
    if not camera then
        resetAimTarget()
        return
    end
    dt = XenoRageRuntime.cleanDelta(dt)

    if aimTargetPart and aimTargetPart.Parent == nil then
        resetAimTarget()
        aimScanAccum = AIM_SCAN_INTERVAL
    end

    aimScanAccum = aimScanAccum + dt
    if aimScanAccum >= AIM_SCAN_INTERVAL then
        aimScanAccum = aimScanAccum % AIM_SCAN_INTERVAL
        local okScan, targetPos, targetPlayer, targetPart
        if stickyTargetEnabled then
            okScan, targetPos, targetPlayer, targetPart = pcall(findStickyTarget, camera)
        else
            stickyTargetPlayer = nil
            okScan, targetPos, targetPlayer, targetPart = pcall(findAimTarget, camera, false)
        end
        if okScan and targetPos then
            aimTargetPlayer = targetPlayer
            aimTargetPart = targetPart
        else
            if not okScan then
                stickyTargetPlayer = nil
            end
            resetAimTarget()
        end
    end

    if not aimTargetPart then
        return
    end

    local targetPos = aimTargetPart.Position
    local current = camera.CFrame
    if (targetPos - current.Position).Magnitude < 1e-4 then
        return
    end
    local desired = CFrame.new(current.Position, targetPos)
    if stickyTargetEnabled then
        camera.CFrame = desired
    else
        local alpha = 1 - math.exp(-aimSpeed * dt)
        camera.CFrame = current:Lerp(desired, math.clamp(alpha, 0, 1))
    end
end

local function onAimbotFrame(dt)
    XenoRageRuntime.aimbotFrameCount = XenoRageRuntime.aimbotFrameCount + 1
    local ok, err = pcall(onAimbotFrameUnsafe, dt)
    if not ok then
        XenoRageRuntime.recordError("aimbot", err)
    end
end

local aimFallbackConn = nil
local function bindAimbotFrame()
    local okBind = pcall(function()
        RunService:BindToRenderStep("XenoRageAimbot", Enum.RenderPriority.Camera.Value + 2, onAimbotFrame)
    end)
    if okBind and aimFallbackConn then
        pcall(function()
            aimFallbackConn:Disconnect()
        end)
        aimFallbackConn = nil
    end
    return okBind
end
XenoRageRuntime.bindAimbotFrame = bindAimbotFrame

local function ensureAimbotBinding()
    if bindAimbotFrame() then
        return true
    end
    if not aimFallbackConn then
        local ok, conn = pcall(function()
            return RunService.RenderStepped:Connect(function(dt)
                onAimbotFrame(dt)
            end)
        end)
        if ok then
            aimFallbackConn = conn
        end
    end
    return aimFallbackConn ~= nil
end
XenoRageRuntime.ensureAimbotBinding = ensureAimbotBinding
ensureAimbotBinding()
end

-- ===================== TRIGGERBOT (AUTO SHOOT) =====================

XenoRageTrigger = {}

do
local function initTriggerbot()
    local FALLBACK_SCAN_INTERVAL = 0.04
    local DEFAULT_PART_SIZE = Vector3.new(1, 1, 1)

    local state = {
        enabled = CONFIG.AutoShootEnabled and true or false,
        delayMs = math.clamp(math.floor((tonumber(CONFIG.TriggerDelayMs) or 100) + 0.5), 0, 1000),
        targetElapsed = 0,
        shotElapsed = 0,
        targetPlayer = nil,
        fallbackTarget = nil,
        fallbackAccum = FALLBACK_SCAN_INTERVAL,
    }

    local TRIGGER_RANGE = 1000

    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.FilterDescendantsInstances = {}
    rayParams.IgnoreWater = true
    local rayIgnore = {}

    local virtualInputManager = nil
    pcall(function()
        virtualInputManager = game:GetService("VirtualInputManager")
    end)

    local mouse = nil
    pcall(function()
        mouse = localPlayer:GetMouse()
    end)

    -- Кэш part -> player: ускоряет поиск владельца части, не перебирая всех игроков.
    local partPlayerCache = setmetatable({}, { __mode = "k" })

    local function findEnemyFromPart(part)
        if not part then
            return nil
        end
        local cached = partPlayerCache[part]
        if cached ~= nil then
            if cached == false then
                return nil
            end
            return cached
        end
        local model = part:FindFirstAncestorOfClass("Model")
        local player = nil
        if model then
            player = Players:GetPlayerFromCharacter(model)
        end
        if player and player ~= localPlayer and not isTeammate(player) then
            local character = player.Character
            if character then
                local humanoid = character:FindFirstChildOfClass("Humanoid")
                if humanoid and humanoid.Health > 0 then
                    partPlayerCache[part] = player
                    return player
                end
            end
        end
        partPlayerCache[part] = false
        return nil
    end

    local function getIgnoredInstances()
        rayIgnore[1] = localPlayer.Character
        rayIgnore[2] = nil
        return rayIgnore
    end

    local function castRay(origin, direction)
        rayParams.FilterDescendantsInstances = getIgnoredInstances()
        local ok, result = pcall(Workspace.Raycast, Workspace, origin, direction, rayParams)
        if not ok then
            return nil, false, false
        end
        if result and result.Instance then
            return result.Instance, true, true
        end
        return nil, false, true
    end

    local function getAimRay()
        local camera = Workspace.CurrentCamera
        if not camera then
            return nil
        end
        local origin = camera.CFrame.Position
        local direction = camera.CFrame.LookVector
        local viewport = camera.ViewportSize
        if viewport and viewport.X > 0 and viewport.Y > 0 then
            local okRay, ray = pcall(function()
                return camera:ViewportPointToRay(viewport.X / 2, viewport.Y / 2)
            end)
            if okRay and ray ~= nil and ray.Origin ~= nil and ray.Direction ~= nil then
                origin = ray.Origin
                direction = ray.Direction
            end
        end
        return origin, direction, camera
    end

    -- Кэш частей персонажа: пересобирается при смене Character.
    local partsCache = setmetatable({}, { __mode = "k" })

    local function getCharacterParts(player)
        local character = player.Character
        if not character or not character.Parent then
            return nil
        end
        local entry = partsCache[player]
        if entry and entry.character == character then
            return entry.parts, character
        end
        local parts = {}
        local okDesc, descendants = pcall(character.GetDescendants, character)
        if okDesc and descendants then
            for i = 1, #descendants do
                local part = descendants[i]
                if part:IsA("BasePart") then
                    parts[#parts + 1] = part
                end
            end
        end
        partsCache[player] = { character = character, parts = parts }
        return parts, character
    end

    -- Линейный поиск ближайшего кандидата: кандидатов в прицеле мало, сортировка не нужна.
    local function findEnemyByScreen(origin, camera)
        if not camera then
            return nil
        end
        local viewport = camera.ViewportSize
        if not viewport or viewport.X <= 0 or viewport.Y <= 0 then
            return nil
        end
        local centerX = viewport.X / 2
        local centerY = viewport.Y / 2
        local fovRad = math.rad(tonumber(camera.FieldOfView) or 70)
        local focal = (viewport.Y / 2) / math.tan(fovRad / 2)

        local bestPart, bestPlayer, bestDist2, bestDist3 = nil, nil, math.huge, math.huge
        local bestTolerance = 0

        local playersList = Players:GetPlayers()
        for i = 1, #playersList do
            local player = playersList[i]
            if player ~= localPlayer and not isTeammate(player) then
                local character = player.Character
                if character and character.Parent then
                    local parts = getCharacterParts(player)
                    if parts then
                        for j = 1, #parts do
                            local part = parts[j]
                            if part.Parent then
                                local partPos = part.Position
                                local dist3 = (partPos - origin).Magnitude
                                if dist3 > 0.05 and dist3 <= TRIGGER_RANGE then
                                    local okScreen, screen = pcall(camera.WorldToViewportPoint, camera, partPos)
                                    if okScreen and screen and screen.Z and screen.Z > 0 then
                                        local dx = screen.X - centerX
                                        local dy = screen.Y - centerY
                                        local dist2 = math.sqrt(dx * dx + dy * dy)
                                        local size = part.Size or DEFAULT_PART_SIZE
                                        local maxDim = math.max(size.X, size.Y, size.Z)
                                        local radiusPx = maxDim * 0.5 * focal / math.max(screen.Z, 0.1)
                                        local tolerance = math.clamp(radiusPx + 3, 7, 150)
                                        if dist2 <= tolerance then
                                            if dist2 < bestDist2 or (dist2 == bestDist2 and dist3 < bestDist3) then
                                                bestPart = part
                                                bestPlayer = player
                                                bestDist2 = dist2
                                                bestDist3 = dist3
                                                bestTolerance = tolerance
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end

        if not bestPart then
            return nil
        end

        local toPart = bestPart.Position - origin
        local dist = toPart.Magnitude
        if dist > 0.1 then
            local checkDir = toPart / dist
            local blocker, hasHit = castRay(origin, checkDir * (dist - 0.05))
            if hasHit then
                local blockerPlayer = findEnemyFromPart(blocker)
                if blockerPlayer then
                    return blockerPlayer
                end
                -- Ближайший кандидат закрыт стеной: ищем следующий, но уже без полной сортировки —
                -- просто пробегаем кандидатов, которые были в пределах допуска.
                -- (Упрощение: проверяем ещё несколько ближайших частей.)
                local playersList2 = Players:GetPlayers()
                for i = 1, #playersList2 do
                    local player = playersList2[i]
                    if player ~= localPlayer and not isTeammate(player) then
                        local character = player.Character
                        if character and character.Parent then
                            local parts = getCharacterParts(player)
                            if parts then
                                for j = 1, #parts do
                                    local part = parts[j]
                                    if part.Parent and part ~= bestPart then
                                        local partPos = part.Position
                                        local dist3b = (partPos - origin).Magnitude
                                        if dist3b > 0.05 and dist3b <= TRIGGER_RANGE then
                                            local okScreen, screen = pcall(camera.WorldToViewportPoint, camera, partPos)
                                            if okScreen and screen and screen.Z and screen.Z > 0 then
                                                local dx = screen.X - centerX
                                                local dy = screen.Y - centerY
                                                local dist2b = math.sqrt(dx * dx + dy * dy)
                                                local size = part.Size or DEFAULT_PART_SIZE
                                                local maxDim = math.max(size.X, size.Y, size.Z)
                                                local radiusPx = maxDim * 0.5 * focal / math.max(screen.Z, 0.1)
                                                local tolerance = math.clamp(radiusPx + 3, 7, 150)
                                                if dist2b <= tolerance then
                                                    local toPartB = partPos - origin
                                                    local distB = toPartB.Magnitude
                                                    if distB > 0.1 then
                                                        local checkDirB = toPartB / distB
                                                        local blockerB, hasHitB = castRay(origin, checkDirB * (distB - 0.05))
                                                        if not hasHitB then
                                                            return player
                                                        end
                                                    end
                                                end
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            else
                return bestPlayer
            end
        end
        return nil
    end

    local function getCrosshairTarget(dt)
        local origin, direction, camera = getAimRay()
        if not origin or not direction then
            state.fallbackTarget = nil
            return nil
        end
        local hitPart, hasHit = castRay(origin, direction * TRIGGER_RANGE)
        if hasHit then
            local enemy = findEnemyFromPart(hitPart)
            if enemy then
                state.fallbackTarget = nil
                state.fallbackAccum = FALLBACK_SCAN_INTERVAL
                return enemy
            end
        end
        state.fallbackAccum = state.fallbackAccum + dt
        if state.fallbackAccum >= FALLBACK_SCAN_INTERVAL then
            state.fallbackAccum = state.fallbackAccum % FALLBACK_SCAN_INTERVAL
            state.fallbackTarget = findEnemyByScreen(origin, camera)
        end
        return state.fallbackTarget
    end

    local function clickWithVirtualInput()
        if not virtualInputManager then
            return false
        end
        local x = nil
        local y = nil
        if mouse then
            local okMouse, mx, my = pcall(function()
                return mouse.X, mouse.Y
            end)
            if okMouse and type(mx) == "number" and type(my) == "number" then
                x, y = mx, my
            end
        end
        if x == nil or y == nil then
            local camera = Workspace.CurrentCamera
            local viewport = camera and camera.ViewportSize
            if viewport then
                x, y = viewport.X / 2, viewport.Y / 2
            else
                x, y = 0, 0
            end
        end
        local function sendButton(isDown, pluginGui, extraArg)
            return pcall(function()
                virtualInputManager:SendMouseButtonEvent(x, y, 0, isDown, pluginGui, extraArg)
            end)
        end

        local profiles = {
            { game, 1 },
            { nil, 0 },
        }
        for i = 1, #profiles do
            local pluginGui = profiles[i][1]
            local extraArg = profiles[i][2]
            if sendButton(true, pluginGui, extraArg) then
                if sendButton(false, pluginGui, extraArg) then
                    return true
                end
                pcall(function()
                    virtualInputManager:SendMouseButtonEvent(x, y, 0, false, pluginGui, extraArg)
                end)
            end
        end
        return false
    end

    local function activateToolFallback()
        local character = localPlayer.Character
        if not character then
            return false
        end
        local tool = character:FindFirstChildOfClass("Tool")
        if not tool then
            return false
        end
        return (pcall(function()
            tool:Activate()
        end))
    end

    local function fireClick()
        if clickWithVirtualInput() then
            return true
        end
        if type(mouse1click) == "function" then
            if pcall(mouse1click) then
                return true
            end
        end
        if type(mouse1press) == "function" and type(mouse1release) == "function" then
            if pcall(function()
                mouse1press()
                mouse1release()
            end) then
                return true
            end
        end
        return activateToolFallback()
    end

    local function resetTargetState()
        state.targetElapsed = 0
        state.shotElapsed = 0
        state.targetPlayer = nil
        state.fallbackTarget = nil
    end

    local function update(dt)
        if not state.enabled then
            return
        end
        dt = tonumber(dt) or 0
        if dt < 0 then
            dt = 0
        end

        local targetPlayer = getCrosshairTarget(dt)
        if not targetPlayer then
            resetTargetState()
            return
        end

        if state.targetPlayer ~= targetPlayer then
            state.targetPlayer = targetPlayer
            state.targetElapsed = 0
            state.shotElapsed = 0
        end

        state.targetElapsed = state.targetElapsed + dt
        state.shotElapsed = state.shotElapsed + dt

        local delaySeconds = state.delayMs / 1000
        local epsilon = 1e-6
        if state.targetElapsed + epsilon >= delaySeconds and state.shotElapsed + epsilon >= delaySeconds then
            if fireClick() then
                state.shotElapsed = 0
                if XenoRageHitmarker and XenoRageHitmarker.notifyShot then
                    XenoRageHitmarker.notifyShot(state.targetPlayer)
                end
            end
        end
    end

    XenoRageTrigger.isEnabled = function()
        return state.enabled
    end
    XenoRageTrigger.setEnabled = function(value)
        local enabled = value and true or false
        if state.enabled == enabled then
            return
        end
        state.enabled = enabled
        resetTargetState()
        state.fallbackAccum = FALLBACK_SCAN_INTERVAL
    end
    XenoRageTrigger.getDelayMs = function()
        return state.delayMs
    end
    XenoRageTrigger.setDelayMs = function(value)
        local n = tonumber(value)
        if n == nil then
            n = CONFIG.TriggerDelayMs
        end
        state.delayMs = math.clamp(math.floor(n + 0.5), 0, 1000)
    end
    XenoRageTrigger.update = update
end

initTriggerbot()
end

-- ===================== JUMP POWER + INFINITE JUMP =====================

XenoRageJump = {}

do
local function initJump()
    local state = {
        powerEnabled = CONFIG.JumpPowerEnabled and true or false,
        power = math.clamp(math.floor((tonumber(CONFIG.JumpPowerValue) or 150) + 0.5), 50, 500),
        infiniteEnabled = CONFIG.InfiniteJumpEnabled and true or false,
    }

    local INFINITE_JUMP_INTERVAL = 0.15
    local activeHumanoid = nil
    local baseJumpPower = nil
    local baseJumpHeight = nil
    local baseUseJumpPower = nil
    local powerApplied = false
    local infiniteCooldown = 0
    local jumpHeld = false

    local function isSpacePhysicallyDown()
        local ok, down = pcall(function()
            return UserInputService:IsKeyDown(Enum.KeyCode.Space)
        end)
        if ok and type(down) == "boolean" then
            return down
        end
        return nil
    end

    UserInputService.InputBegan:Connect(XenoRageRuntime.safe(function(input, gameProcessed)
        if input.UserInputType ~= Enum.UserInputType.Keyboard or input.KeyCode ~= Enum.KeyCode.Space then
            return
        end
        if gameProcessed or keybindCapture then
            return
        end
        jumpHeld = true
        infiniteCooldown = 0
    end))

    UserInputService.InputEnded:Connect(XenoRageRuntime.safe(function(input)
        if input.UserInputType ~= Enum.UserInputType.Keyboard or input.KeyCode ~= Enum.KeyCode.Space then
            return
        end
        jumpHeld = false
        infiniteCooldown = 0
    end))

    local function restorePower()
        if activeHumanoid and powerApplied then
            local humanoid = activeHumanoid
            local oldPower = baseJumpPower
            local oldHeight = baseJumpHeight
            local oldUse = baseUseJumpPower
            pcall(function()
                humanoid.UseJumpPower = oldUse
            end)
            pcall(function()
                humanoid.JumpPower = oldPower
            end)
            pcall(function()
                humanoid.JumpHeight = oldHeight
            end)
        end
        powerApplied = false
    end

    local function clearHumanoid()
        activeHumanoid = nil
        baseJumpPower = nil
        baseJumpHeight = nil
        baseUseJumpPower = nil
        powerApplied = false
        infiniteCooldown = 0
    end

    local function getAliveHumanoid()
        local character = localPlayer.Character
        if not character or not character.Parent then
            return nil
        end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health <= 0 then
            return nil
        end
        return humanoid
    end

    local function captureBase(humanoid)
        local power = tonumber(humanoid.JumpPower)
        local height = tonumber(humanoid.JumpHeight)
        local okUse, useJumpPower = pcall(function()
            return humanoid.UseJumpPower
        end)
        baseJumpPower = power or 50
        baseJumpHeight = height or 7.2
        if okUse and type(useJumpPower) == "boolean" then
            baseUseJumpPower = useJumpPower
        else
            baseUseJumpPower = true
        end
    end

    local function applyPower(humanoid)
        pcall(function()
            humanoid.UseJumpPower = true
        end)
        pcall(function()
            humanoid.JumpPower = state.power
        end)
        powerApplied = true
    end

    local function updateJump(dt)
        dt = tonumber(dt) or 0
        if dt < 0 then
            dt = 0
        end

        if not state.powerEnabled and not state.infiniteEnabled then
            if powerApplied or activeHumanoid then
                restorePower()
                clearHumanoid()
            end
            return
        end

        local humanoid = getAliveHumanoid()
        if humanoid ~= activeHumanoid then
            restorePower()
            clearHumanoid()
            if humanoid then
                activeHumanoid = humanoid
                captureBase(humanoid)
            end
        end
        if not activeHumanoid then
            return
        end

        if state.powerEnabled then
            applyPower(activeHumanoid)
        elseif powerApplied then
            restorePower()
        end

        if state.infiniteEnabled and jumpHeld and isSpacePhysicallyDown() == false then
            jumpHeld = false
        end

        if state.infiniteEnabled and jumpHeld then
            infiniteCooldown = infiniteCooldown - dt
            if infiniteCooldown <= 0 then
                infiniteCooldown = INFINITE_JUMP_INTERVAL
                pcall(function()
                    activeHumanoid.Jump = true
                end)
                pcall(function()
                    activeHumanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                end)
            end
        else
            infiniteCooldown = 0
        end
    end

    XenoRageJump.isPowerEnabled = function()
        return state.powerEnabled
    end
    XenoRageJump.setPowerEnabled = function(value)
        state.powerEnabled = value and true or false
        updateJump(0)
    end
    XenoRageJump.getPower = function()
        return state.power
    end
    XenoRageJump.setPower = function(value)
        local n = tonumber(value)
        if n == nil then
            n = 150
        end
        state.power = math.clamp(math.floor(n + 0.5), 50, 500)
        if state.powerEnabled then
            updateJump(0)
        end
    end
    XenoRageJump.isInfiniteEnabled = function()
        return state.infiniteEnabled
    end
    XenoRageJump.setInfiniteEnabled = function(value)
        state.infiniteEnabled = value and true or false
        updateJump(0)
    end

    RunService.Stepped:Connect(XenoRageRuntime.safe(updateJump))
end

initJump()
end

-- ===================== SPEED + AUTO BHOP =====================

local bhopHumanoid = nil
local bhopBaseSpeed = 0
local bhopCurrentSpeed = 0
local bhopApplied = false
local bhopArmed = true
local bhopWasAirborne = false
local lastSpeedTarget = nil
local bhopWalkConn = nil

local function disconnectWalkSignal()
    if bhopWalkConn then
        pcall(function()
            bhopWalkConn:Disconnect()
        end)
        bhopWalkConn = nil
    end
end

local function resetBhopTracking()
    disconnectWalkSignal()
    bhopHumanoid = nil
    bhopBaseSpeed = 0
    bhopCurrentSpeed = 0
    bhopApplied = false
    bhopArmed = true
    bhopWasAirborne = false
    lastSpeedTarget = nil
end

local function restoreBhopSpeed()
    local oldHumanoid = bhopHumanoid
    local oldBaseSpeed = bhopBaseSpeed
    local wasApplied = bhopApplied
    resetBhopTracking()
    if oldHumanoid and wasApplied then
        pcall(function()
            if oldHumanoid.Parent then
                oldHumanoid.WalkSpeed = oldBaseSpeed
            end
        end)
    end
end

local function getSpeedTarget()
    if speedEnabled then
        return math.max(speedValue, 1)
    end
    return bhopBaseSpeed
end

local function desiredWalkSpeed()
    if not bhopHumanoid then
        return nil
    end
    local target = getSpeedTarget()
    if autoBhopEnabled then
        return math.max(bhopCurrentSpeed, target)
    end
    return target
end

local function reapplyWalkSpeed()
    if not bhopHumanoid then
        return
    end
    if not autoBhopEnabled and not speedEnabled then
        return
    end
    local desired = desiredWalkSpeed()
    if desired and bhopHumanoid.WalkSpeed ~= desired then
        bhopHumanoid.WalkSpeed = desired
    end
end

local function syncBhopHumanoid()
    local character = localPlayer.Character
    if not character or not character.Parent then
        return nil, nil
    end
    local humanoid = bhopHumanoid
    if not humanoid or humanoid.Parent ~= character then
        humanoid = character:FindFirstChildOfClass("Humanoid")
    end
    if not humanoid or humanoid.Health <= 0 then
        return nil, nil
    end

    if humanoid ~= bhopHumanoid then
        local oldHumanoid = bhopHumanoid
        local oldBaseSpeed = bhopBaseSpeed
        local wasApplied = bhopApplied
        resetBhopTracking()
        if oldHumanoid and wasApplied then
            pcall(function()
                if oldHumanoid.Parent then
                    oldHumanoid.WalkSpeed = oldBaseSpeed
                end
            end)
        end

        bhopHumanoid = humanoid
        bhopBaseSpeed = humanoid.WalkSpeed
        bhopCurrentSpeed = humanoid.WalkSpeed
        bhopApplied = false
        bhopArmed = true
        bhopWasAirborne = false
        lastSpeedTarget = nil

        pcall(function()
            bhopWalkConn = humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(XenoRageRuntime.safe(function()
                if humanoid == bhopHumanoid then
                    reapplyWalkSpeed()
                end
            end))
        end)
    end

    return character, humanoid
end

local function updateSpeedTarget(humanoid)
    local targetSpeed = getSpeedTarget()
    if targetSpeed ~= lastSpeedTarget then
        lastSpeedTarget = targetSpeed
        bhopCurrentSpeed = targetSpeed
        if humanoid.WalkSpeed ~= targetSpeed then
            humanoid.WalkSpeed = targetSpeed
        end
    end
    return targetSpeed
end

local function enforceMovementSpeed()
    if not autoBhopEnabled and not speedEnabled then
        if bhopHumanoid ~= nil or bhopApplied then
            restoreBhopSpeed()
        end
        return
    end

    local _, humanoid = syncBhopHumanoid()
    if not humanoid then
        return
    end

    local targetSpeed = updateSpeedTarget(humanoid)

    if not autoBhopEnabled then
        bhopCurrentSpeed = targetSpeed
        bhopArmed = true
        bhopWasAirborne = false
        if humanoid.WalkSpeed ~= targetSpeed then
            humanoid.WalkSpeed = targetSpeed
        end
        bhopApplied = true
        return
    end

    if bhopCurrentSpeed < targetSpeed then
        bhopCurrentSpeed = targetSpeed
    end
    local desired = math.max(bhopCurrentSpeed, targetSpeed)
    if humanoid.WalkSpeed ~= desired then
        humanoid.WalkSpeed = desired
    end
    bhopApplied = true
end

RunService.RenderStepped:Connect(XenoRageRuntime.safe(enforceMovementSpeed))

local function movementStep()
    local bhopActive = autoBhopEnabled
    local speedActive = speedEnabled

    if not bhopActive and not speedActive then
        if bhopHumanoid ~= nil or bhopApplied then
            restoreBhopSpeed()
        end
        return
    end

    local character, humanoid = syncBhopHumanoid()
    if not humanoid then
        return
    end

    local targetSpeed = updateSpeedTarget(humanoid)

    if not bhopActive then
        bhopCurrentSpeed = targetSpeed
        bhopArmed = true
        bhopWasAirborne = false
        if humanoid.WalkSpeed ~= targetSpeed then
            humanoid.WalkSpeed = targetSpeed
        end
        bhopApplied = true
        return
    end

    if humanoid.WalkSpeed < targetSpeed then
        humanoid.WalkSpeed = targetSpeed
    end
    if bhopCurrentSpeed < targetSpeed then
        bhopCurrentSpeed = targetSpeed
    end
    bhopApplied = true

    local grounded = humanoid.FloorMaterial ~= Enum.Material.Air and humanoid.FloorMaterial ~= nil
    if not grounded then
        bhopWasAirborne = true
        return
    end

    if bhopWasAirborne then
        bhopWasAirborne = false
        bhopArmed = true
    end

    if not bhopArmed then
        return
    end

    bhopArmed = false

    local rootPart = character:FindFirstChild("HumanoidRootPart")
    local horizontalSpeed = 0
    if rootPart then
        local velocity = rootPart.AssemblyLinearVelocity or rootPart.Velocity
        if velocity then
            horizontalSpeed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
        end
    end
    local moving = horizontalSpeed > 0.75 or humanoid.MoveDirection.Magnitude > 0.1

    if moving then
        local limit = math.max(bhopMaxSpeed, targetSpeed, bhopBaseSpeed)
        bhopCurrentSpeed = math.min(limit, math.max(bhopCurrentSpeed, targetSpeed) + bhopGain)
        if bhopCurrentSpeed ~= humanoid.WalkSpeed then
            humanoid.WalkSpeed = bhopCurrentSpeed
        end
        bhopApplied = true
    end

    humanoid.Jump = true
end

RunService.Stepped:Connect(XenoRageRuntime.safe(movementStep))

-- ===================== SPINBOT =====================

local spinNeckMotor = nil
local spinNeckOriginalC0 = nil
local spinNeckAppliedAngle = nil
local spinCache = {
    character = nil,
    humanoid = nil,
    rootPart = nil,
    neck = nil,
}

local function getSpinRoot()
    local character = localPlayer.Character
    if not character then
        spinCache.character = nil
        spinCache.humanoid = nil
        spinCache.rootPart = nil
        spinCache.neck = nil
        return nil, nil
    end
    if spinCache.character == character then
        local humanoid = spinCache.humanoid
        local rootPart = spinCache.rootPart
        if humanoid and humanoid.Parent == character and rootPart and rootPart.Parent == character then
            if humanoid.Health > 0 then
                return rootPart, character
            end
            return nil, nil
        end
    end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    spinCache.character = character
    spinCache.humanoid = humanoid
    spinCache.rootPart = rootPart
    spinCache.neck = nil
    if not humanoid or not rootPart or humanoid.Health <= 0 then
        return nil, nil
    end
    return rootPart, character
end

local function restoreSpinNeck()
    if spinNeckMotor then
        pcall(function()
            if spinNeckMotor.Parent then
                spinNeckMotor.C0 = spinNeckOriginalC0
            end
        end)
    end
    spinNeckMotor = nil
    spinNeckOriginalC0 = nil
    spinNeckAppliedAngle = nil
    spinCache.neck = nil
end

local function applySpinNeck(rootPart, character)
    local targetAngle = 0
    if spinEnabled and spinLookUp > 0 then
        targetAngle = spinLookUp
    end

    if not character then
        restoreSpinNeck()
        return
    end

    local neck = spinCache.neck
    if not neck or neck.Parent == nil then
        neck = character:FindFirstChild("Neck", true)
        spinCache.neck = neck
    end
    if not neck or not neck:IsA("Motor6D") then
        restoreSpinNeck()
        return
    end

    if spinNeckMotor ~= neck then
        restoreSpinNeck()
        spinNeckMotor = neck
        spinNeckOriginalC0 = neck.C0
        spinNeckAppliedAngle = nil
        spinCache.neck = neck
    end

    if spinNeckAppliedAngle ~= targetAngle then
        if targetAngle > 0 then
            neck.C0 = spinNeckOriginalC0 * CFrame.Angles(math.rad(targetAngle), 0, 0)
        else
            neck.C0 = spinNeckOriginalC0
        end
        spinNeckAppliedAngle = targetAngle
    end
end

local function horizontalYawFromRotation(rotation)
    local right = rotation.RightVector
    if math.abs(right.X) < 0.000001 and math.abs(right.Z) < 0.000001 then
        return 0
    end
    return math.atan2(-right.Z, right.X)
end

local function alignSpinFacingWithCamera()
    local rootPart = getSpinRoot()
    local camera = Workspace.CurrentCamera
    if not rootPart or not camera then
        return
    end
    local rotation = camera.CFrame - camera.CFrame.Position
    if not rotation then
        return
    end
    local yaw = horizontalYawFromRotation(rotation)
    pcall(function()
        rootPart.CFrame = CFrame.new(rootPart.Position) * CFrame.Angles(0, yaw, 0)
    end)
end

local function setSpinSpeed(value)
    value = tonumber(value) or 0
    local wasSpinning = spinEnabled and spinSpeed > 0
    spinSpeed = value
    if wasSpinning and spinEnabled and spinSpeed <= 0 then
        alignSpinFacingWithCamera()
    end
end

local function onSpinFrameUnsafe(dt)
    dt = XenoRageRuntime.cleanDelta(dt)

    local rootPart, character = getSpinRoot()

    applySpinNeck(rootPart, character)

    if not spinEnabled or spinSpeed <= 0 then
        return
    end

    if not rootPart then
        return
    end

    rootPart.CFrame = rootPart.CFrame * CFrame.Angles(0, math.rad(spinSpeed) * dt, 0)
end

local function onSpinFrame(dt)
    XenoRageRuntime.spinFrameCount = XenoRageRuntime.spinFrameCount + 1
    local ok, err = pcall(onSpinFrameUnsafe, dt)
    if not ok then
        XenoRageRuntime.recordError("spinbot", err)
    end
end

local spinFallbackConn = nil
local function bindSpinFrame()
    local okBind = pcall(function()
        RunService:BindToRenderStep("XenoRageSpinbot", Enum.RenderPriority.Camera.Value + 1, onSpinFrame)
    end)
    if okBind and spinFallbackConn then
        pcall(function()
            spinFallbackConn:Disconnect()
        end)
        spinFallbackConn = nil
    end
    return okBind
end
XenoRageRuntime.bindSpinFrame = bindSpinFrame

local function ensureSpinBinding()
    if bindSpinFrame() then
        return true
    end
    if not spinFallbackConn then
        local ok, conn = pcall(function()
            return RunService.RenderStepped:Connect(function(dt)
                onSpinFrame(dt)
            end)
        end)
        if ok then
            spinFallbackConn = conn
        end
    end
    return spinFallbackConn ~= nil
end
XenoRageRuntime.ensureSpinBinding = ensureSpinBinding
ensureSpinBinding()

-- ===================== МЕНЮ =====================

local TweenService = game:GetService("TweenService")

local GUI = {
    bg          = Color3.fromRGB(7, 12, 20),
    sidebar     = Color3.fromRGB(10, 16, 26),
    topbar      = Color3.fromRGB(8, 13, 22),
    card        = Color3.fromRGB(13, 22, 35),
    cardBorder  = Color3.fromRGB(21, 41, 63),
    separator   = Color3.fromRGB(24, 52, 80),
    text        = Color3.fromRGB(238, 244, 251),
    muted       = Color3.fromRGB(132, 148, 171),
    dim         = Color3.fromRGB(76, 92, 114),
    accent      = Color3.fromRGB(38, 160, 235),
    accentBright = Color3.fromRGB(54, 180, 255),
    selected    = Color3.fromRGB(18, 58, 86),
    toggleOff   = Color3.fromRGB(16, 34, 52),
    toggleOn    = Color3.fromRGB(15, 74, 112),
    knobOff     = Color3.fromRGB(118, 139, 162),
    knobOn      = Color3.fromRGB(42, 170, 248),
    track       = Color3.fromRGB(18, 45, 69),
    field       = Color3.fromRGB(9, 18, 30),
    fieldBorder = Color3.fromRGB(25, 51, 78),
    rowHover    = Color3.fromRGB(15, 28, 44),
}

local function new(class, props, parent)
    local inst = Instance.new(class)
    for key, value in pairs(props) do
        inst[key] = value
    end
    if parent then
        inst.Parent = parent
    end
    return inst
end

local function round(inst, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = inst
    return corner
end

local function addStroke(inst, color, thickness, transparency)
    local stroke = Instance.new("UIStroke")
    stroke.Color = color
    stroke.Thickness = thickness or 1
    stroke.Transparency = transparency or 0
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Parent = inst
    return stroke
end

-- ===================== UI-ЗВУКИ =====================

XenoRageUI = {}

do
    local CLICK_SOUND_ID = "rbxassetid://139452805868562"
    local BOOT_SOUND_ID  = "rbxassetid://17208204604"
    local CLICK_VOLUME   = 0.12
    local BOOT_VOLUME    = 0.28

    local soundService = nil
    pcall(function()
        soundService = game:GetService("SoundService")
    end)

    local function createSound(name, id, volume, speed)
        local sound = Instance.new("Sound")
        sound.Name = name
        sound.SoundId = id
        sound.Volume = volume
        sound.PlaybackSpeed = speed or 1
        sound.Looped = false
        local parented = pcall(function()
            sound.Parent = soundService or menuGui
        end)
        if not parented then
            pcall(function()
                sound.Parent = menuGui
            end)
        end
        return sound
    end

    local clickSound = createSound("UISoundClick", CLICK_SOUND_ID, CLICK_VOLUME, 1.45)
    local bootSound = createSound("BootSound", BOOT_SOUND_ID, BOOT_VOLUME, 1.0)
    local clickCount = 0
    local bootCount = 0

    local function playSound(sound)
        if not sound then
            return false
        end
        pcall(function()
            sound.TimePosition = 0
        end)
        local played = false
        if soundService and type(soundService.PlayLocalSound) == "function" then
            played = pcall(function()
                soundService:PlayLocalSound(sound)
            end)
        end
        if not played then
            played = pcall(function()
                sound:Play()
            end)
            if not played then
                played = pcall(function()
                    sound.Playing = true
                end)
            end
        end
        return played
    end

    function XenoRageUI.playClick()
        clickCount = clickCount + 1
        playSound(clickSound)
        return clickSound
    end

    function XenoRageUI.playBoot()
        bootCount = bootCount + 1
        playSound(bootSound)
        return bootSound
    end

    function XenoRageUI.getClickSound()
        return clickSound
    end

    function XenoRageUI.getBootSound()
        return bootSound
    end

    function XenoRageUI.getClickCount()
        return clickCount
    end

    function XenoRageUI.getBootCount()
        return bootCount
    end
end

-- ===================== ТЕМА: RAINBOW-ОБВОДКА =====================

XenoRageTheme = {}

do
    local COLOR_OPTIONS = { "Rainbow", "Red", "Orange", "Gold", "Green", "Cyan", "Blue", "Purple", "Pink" }
    local STYLES = {
        Rainbow = { hue = 0.00, spread = 1.00, saturation = 0.82, value = 1.00 },
        Red     = { hue = 0.00, spread = 0.12, saturation = 0.86, value = 1.00 },
        Orange  = { hue = 0.075, spread = 0.10, saturation = 0.86, value = 1.00 },
        Gold    = { hue = 0.135, spread = 0.10, saturation = 0.80, value = 1.00 },
        Green   = { hue = 0.33, spread = 0.14, saturation = 0.80, value = 0.95 },
        Cyan    = { hue = 0.50, spread = 0.12, saturation = 0.82, value = 1.00 },
        Blue    = { hue = 0.62, spread = 0.12, saturation = 0.84, value = 1.00 },
        Purple  = { hue = 0.76, spread = 0.12, saturation = 0.78, value = 1.00 },
        Pink    = { hue = 0.90, spread = 0.12, saturation = 0.74, value = 1.00 },
    }
    local CYCLE_SECONDS = 5.0
    local SWAY_SPEED = 2.6

    local state = { color = "Rainbow", elapsed = 0, current = nil }
    local targets = {}
    local listeners = {}

    local function hsvToColor(h, s, v)
        h = h % 1
        if h < 0 then
            h = h + 1
        end
        local sector = math.floor(h * 6)
        local f = h * 6 - sector
        local p = v * (1 - s)
        local q = v * (1 - f * s)
        local t = v * (1 - (1 - f) * s)
        local r, g, b
        sector = sector % 6
        if sector == 0 then
            r, g, b = v, t, p
        elseif sector == 1 then
            r, g, b = q, v, p
        elseif sector == 2 then
            r, g, b = p, v, t
        elseif sector == 3 then
            r, g, b = p, q, v
        elseif sector == 4 then
            r, g, b = t, p, v
        else
            r, g, b = v, p, q
        end
        return Color3.fromRGB(
            math.floor(math.clamp(r, 0, 1) * 255 + 0.5),
            math.floor(math.clamp(g, 0, 1) * 255 + 0.5),
            math.floor(math.clamp(b, 0, 1) * 255 + 0.5)
        )
    end

    local function colorFor(name, elapsed)
        local style = STYLES[name] or STYLES.Rainbow
        local hue
        if style.spread >= 0.999 then
            hue = (elapsed / CYCLE_SECONDS + style.hue) % 1
        else
            local wave = math.sin(elapsed * SWAY_SPEED + style.hue * math.pi * 2)
            hue = (style.hue + wave * style.spread * 0.5) % 1
        end
        return hsvToColor(hue, style.saturation, style.value)
    end

    local function refresh(dt)
        state.elapsed = (state.elapsed + (tonumber(dt) or 0)) % 3600
        local color = colorFor(state.color, state.elapsed)
        state.current = color
        for i = 1, #targets do
            targets[i].Color = color
        end
        for i = 1, #listeners do
            pcall(listeners[i], color, state.color)
        end
        return color
    end

    function XenoRageTheme.update(dt)
        return refresh(dt)
    end

    function XenoRageTheme.registerStroke(stroke, thickness, transparency)
        if not stroke then
            return nil
        end
        if thickness then
            stroke.Thickness = thickness
        end
        if transparency then
            stroke.Transparency = transparency
        end
        targets[#targets + 1] = stroke
        stroke.Color = colorFor(state.color, state.elapsed)
        return stroke
    end

    function XenoRageTheme.addListener(fn)
        if type(fn) == "function" then
            listeners[#listeners + 1] = fn
            pcall(fn, colorFor(state.color, state.elapsed), state.color)
        end
        return fn
    end

    function XenoRageTheme.getColor()
        return state.color
    end

    function XenoRageTheme.getCurrentColor()
        return state.current or colorFor(state.color, state.elapsed)
    end

    function XenoRageTheme.isValidColor(name)
        return type(name) == "string" and STYLES[name] ~= nil
    end

    function XenoRageTheme.setColor(name)
        if not STYLES[name] then
            return false
        end
        state.color = name
        refresh(0)
        return true
    end

    function XenoRageTheme.cycleColor()
        local nextIndex = 1
        for i = 1, #COLOR_OPTIONS do
            if COLOR_OPTIONS[i] == state.color then
                nextIndex = (i % #COLOR_OPTIONS) + 1
                break
            end
        end
        local nextName = COLOR_OPTIONS[nextIndex]
        XenoRageTheme.setColor(nextName)
        return nextName
    end

    function XenoRageTheme.reset()
        XenoRageTheme.setColor("Rainbow")
    end

    XenoRageTheme.options = COLOR_OPTIONS
end

-- ===================== TOAST-УВЕДОМЛЕНИЯ =====================

XenoRageToasts = {}

do
    local toastGui = createScreenGui("XenoRage_Toasts", 2100)
    toastGui.Enabled = true

    local layer = new("Frame", {
        Name = "ToastLayer",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Active = false,
        ZIndex = 1,
    }, toastGui)

    local IN_TIME = 0.24
    local HOLD_TIME = 1.65
    local OUT_TIME = 0.28
    local BASE_Y = -30
    local SLOT_GAP = 40
    local MAX_VISIBLE = 4
    local BG_TRANSPARENCY = 0.08
    local STROKE_TRANSPARENCY = 0.22
    local PILL_HEIGHT = 32
    local ON_COLOR = Color3.fromRGB(92, 224, 154)
    local OFF_COLOR = Color3.fromRGB(255, 112, 122)
    local TEXT_COLOR = Color3.fromRGB(238, 244, 251)
    local PILL_BG = Color3.fromRGB(14, 20, 31)

    local MODULE_TITLES = {
        ["Aimbot"] = true,
        ["Auto Shoot"] = true,
        ["Spinbot"] = true,
        ["Auto Bhop"] = true,
        ["Jump Power"] = true,
        ["Infinite Jump"] = true,
        ["Speed"] = true,
        ["Fly"] = true,
        ["Noclip"] = true,
        ["Third Person"] = true,
        ["ESP"] = true,
        ["Box"] = true,
        ["Names"] = true,
        ["Distance"] = true,
        ["Health"] = true,
        ["Tracer"] = true,
        ["Skeleton"] = true,
        ["Fullbright / No Fog"] = true,
        ["Ambience"] = true,
        ["Low texture"] = true,
        ["Hitmarker"] = true,
    }

    local active = {}
    local history = {}
    local sequence = 0

    local function isEnabled()
        return CONFIG.ShowToasts ~= false
    end

    local function applyVisual(item)
        local frame = item.frame
        local alpha = math.clamp(item.alpha, 0, 1)
        frame.Position = UDim2.new(0.5, 0, 1, math.floor(item.y + 0.5))
        frame.BackgroundTransparency = 1 - alpha * (1 - BG_TRANSPARENCY)
        item.stroke.Transparency = 1 - alpha * (1 - STROKE_TRANSPARENCY)
        item.label.TextTransparency = 1 - alpha
        item.dot.BackgroundTransparency = 1 - alpha
    end

    local function removeItem(index)
        local item = active[index]
        if not item then
            return
        end
        table.remove(active, index)
        pcall(function()
            item.frame:Destroy()
        end)
    end

    local function createPill(title, enabled)
        local text = title .. ": " .. (enabled and "ON" or "OFF")
        local width = math.clamp(112 + #text * 7, 172, 330)
        local frame = new("Frame", {
            Name = "ToastPill",
            AnchorPoint = Vector2.new(0.5, 1),
            Position = UDim2.new(0.5, 0, 1, BASE_Y + SLOT_GAP),
            Size = UDim2.fromOffset(width, PILL_HEIGHT),
            BackgroundColor3 = PILL_BG,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Active = false,
            Visible = true,
            ZIndex = 2,
        }, layer)
        round(frame, 10)

        local accent = enabled and ON_COLOR or OFF_COLOR
        local stroke = addStroke(frame, accent, 1, 1)
        local dot = new("Frame", {
            Name = "Indicator",
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 13, 0.5, 0),
            Size = UDim2.fromOffset(8, 8),
            BackgroundColor3 = accent,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 3,
        }, frame)
        round(dot, 4)

        local label = new("TextLabel", {
            Name = "ToastText",
            Position = UDim2.fromOffset(28, 0),
            Size = UDim2.new(1, -40, 1, 0),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamBold,
            Text = text,
            TextSize = 12,
            TextColor3 = TEXT_COLOR,
            TextTransparency = 1,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 3,
        }, frame)

        return frame, stroke, dot, label, text, accent
    end

    local function push(title, enabled)
        if not isEnabled() or type(title) ~= "string" or title == "" then
            return nil
        end
        enabled = enabled and true or false
        while #active >= MAX_VISIBLE do
            removeItem(#active)
        end
        local frame, stroke, dot, label, text, accent = createPill(title, enabled)
        sequence = sequence + 1
        local item = {
            id = sequence,
            title = title,
            enabled = enabled,
            text = text,
            accent = accent,
            frame = frame,
            stroke = stroke,
            dot = dot,
            label = label,
            phase = "in",
            t = 0,
            y = BASE_Y + SLOT_GAP,
            startY = BASE_Y + SLOT_GAP,
            alpha = 0,
        }
        table.insert(active, 1, item)
        history[#history + 1] = { id = sequence, title = title, enabled = enabled, text = text }
        if #history > 32 then
            table.remove(history, 1)
        end
        applyVisual(item)
        return item
    end

    local function clear()
        while #active > 0 do
            removeItem(#active)
        end
    end

    local function setEnabled(value)
        CONFIG.ShowToasts = value and true or false
        if not CONFIG.ShowToasts then
            clear()
        end
        return CONFIG.ShowToasts
    end

    local function update(dt)
        if #active == 0 then
            return
        end
        dt = tonumber(dt) or 0
        if dt < 0 then
            dt = 0
        end
        for i = #active, 1, -1 do
            local item = active[i]
            local targetY = BASE_Y - (i - 1) * SLOT_GAP
            if item.phase == "in" then
                item.t = item.t + dt
                local p = math.clamp(item.t / IN_TIME, 0, 1)
                local eased = 1 - (1 - p) * (1 - p) * (1 - p)
                item.y = item.startY + (targetY - item.startY) * eased
                item.alpha = p
                if p >= 1 then
                    item.phase = "hold"
                    item.t = 0
                    item.y = targetY
                end
            elseif item.phase == "hold" then
                item.t = item.t + dt
                local follow = math.min(1, dt * 12)
                item.y = item.y + (targetY - item.y) * follow
                item.alpha = 1
                if item.t >= HOLD_TIME then
                    item.phase = "out"
                    item.t = 0
                end
            else
                item.t = item.t + dt
                local p = math.clamp(item.t / OUT_TIME, 0, 1)
                local follow = math.min(1, dt * 12)
                item.y = item.y + (targetY - item.y) * follow
                item.alpha = 1 - p
                if p >= 1 then
                    removeItem(i)
                end
            end
            if active[i] == item then
                applyVisual(item)
            end
        end
    end

    local function moduleToast(title, enabled)
        if not MODULE_TITLES[title] then
            return nil
        end
        return push(title, enabled)
    end

    XenoRageToasts.isEnabled = isEnabled
    XenoRageToasts.setEnabled = setEnabled
    XenoRageToasts.push = push
    XenoRageToasts.moduleToast = moduleToast
    XenoRageToasts.update = update
    XenoRageToasts.clear = clear
    XenoRageToasts.getGui = function() return toastGui end
    XenoRageToasts.getLayer = function() return layer end
    XenoRageToasts.getActiveCount = function() return #active end
    XenoRageToasts.getActive = function()
        local out = {}
        for i = 1, #active do
            local item = active[i]
            out[#out + 1] = {
                id = item.id,
                title = item.title,
                enabled = item.enabled,
                text = item.text,
                phase = item.phase,
                frame = item.frame,
                label = item.label,
                stroke = item.stroke,
                dot = item.dot,
                y = item.y,
                alpha = item.alpha,
                accent = item.accent,
            }
        end
        return out
    end
    XenoRageToasts.getHistory = function() return history end
    XenoRageToasts.getLastText = function()
        if #history == 0 then
            return nil
        end
        return history[#history].text
    end
    XenoRageToasts.isModuleTitle = function(title) return MODULE_TITLES[title] == true end
    XenoRageToasts.maxVisible = MAX_VISIBLE
end

-- ===================== ХИТМАРКЕР =====================

XenoRageHitmarker = {}

do
    local CROSS_STYLE = CONFIG.HitmarkerCrosshair or "X"
    local FLASH_STYLE = CONFIG.HitmarkerFlash or "Burst"
    local SOUND_STYLE = CONFIG.HitmarkerSound or "Bubble"

    local SOUND_IDS = {
        Bubble   = "rbxassetid://17208204604",
        Neverlose = "rbxassetid://139452805868562",
        Skeet    = "rbxassetid://131961136",
    }

    local hitGui = createScreenGui("XenoRage_Hitmarker", 2200)
    hitGui.Enabled = true

    local layer = new("Frame", {
        Name = "HitmarkerLayer",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Active = false,
        ZIndex = 1,
    }, hitGui)

    local center = new("Frame", {
        Name = "HitmarkerCenter",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = UDim2.fromOffset(44, 44),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 2,
    }, layer)

    -- Крестик: 4 линии под 45°, как в FPS.
    local crossLines = {}
    local crossSpecs = {
        { 5, 5, 45 },
        { 39, 5, -45 },
        { 5, 39, -45 },
        { 39, 39, 45 },
    }
    for i = 1, #crossSpecs do
        local spec = crossSpecs[i]
        local line = new("Frame", {
            Name = "CrossLine",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset(spec[1], spec[2]),
            Size = UDim2.fromOffset(12, 2),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            Rotation = spec[3],
            Visible = (CROSS_STYLE == "X" or CROSS_STYLE == "Cross"),
            ZIndex = 3,
        }, center)
        crossLines[i] = line
    end

    -- Diamond / Circle: одна фигура по центру.
    local shapeFrame = new("Frame", {
        Name = "HitmarkerShape",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = UDim2.fromOffset(28, 28),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Visible = (CROSS_STYLE == "Diamond" or CROSS_STYLE == "Circle"),
        ZIndex = 3,
    }, center)
    local shapeStroke = addStroke(shapeFrame, Color3.fromRGB(255, 255, 255), 2, 0)
    if CROSS_STYLE == "Circle" then
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(1, 0)
        corner.Parent = shapeFrame
    else
        shapeFrame.Rotation = 45
    end

    -- Вспышка: полупрозрачный круг, расходящийся и гаснущий.
    local flashFrame = new("Frame", {
        Name = "HitFlash",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = UDim2.fromOffset(20, 20),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.6,
        BorderSizePixel = 0,
        Visible = (FLASH_STYLE == "Burst" or FLASH_STYLE == "Soft" or FLASH_STYLE == "Ring"),
        ZIndex = 2,
    }, layer)
    local flashCorner = Instance.new("UICorner")
    flashCorner.CornerRadius = UDim.new(1, 0)
    flashCorner.Parent = flashFrame

    local flashRing = nil
    if FLASH_STYLE == "Ring" then
        flashRing = new("Frame", {
            Name = "HitFlashRing",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            Size = UDim2.fromOffset(20, 20),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Visible = false,
            ZIndex = 2,
        }, layer)
        local ringCorner = Instance.new("UICorner")
        ringCorner.CornerRadius = UDim.new(1, 0)
        ringCorner.Parent = flashRing
        addStroke(flashRing, Color3.fromRGB(255, 255, 255), 2, 0)
    end

    local soundService = nil
    pcall(function()
        soundService = game:GetService("SoundService")
    end)

    local hitSound = nil
    if SOUND_STYLE ~= "None" and SOUND_IDS[SOUND_STYLE] then
        hitSound = Instance.new("Sound")
        hitSound.Name = "HitmarkerSound"
        hitSound.SoundId = SOUND_IDS[SOUND_STYLE]
        hitSound.Volume = 0.35
        hitSound.PlaybackSpeed = 1.1
        hitSound.Looped = false
        pcall(function()
            hitSound.Parent = soundService or hitGui
        end)
        if not hitSound.Parent then
            pcall(function()
                hitSound.Parent = hitGui
            end)
        end
    end

    local active = false
    local elapsed = 0
    local DURATION = 0.22
    local flashDuration = 0.14

    local function playHitSound()
        if not hitSound then
            return
        end
        pcall(function()
            hitSound.TimePosition = 0
        end)
        local played = false
        if soundService and type(soundService.PlayLocalSound) == "function" then
            played = pcall(function()
                soundService:PlayLocalSound(hitSound)
            end)
        end
        if not played then
            pcall(function()
                hitSound:Play()
            end)
        end
    end

    local function startHitmarker()
        if not CONFIG.HitmarkerEnabled then
            return
        end
        active = true
        elapsed = 0
        center.Visible = true
        if flashFrame and (FLASH_STYLE == "Burst" or FLASH_STYLE == "Soft" or FLASH_STYLE == "Ring") then
            flashFrame.Visible = true
        end
        playHitSound()
        -- Начальные параметры анимации.
        for i = 1, #crossLines do
            crossLines[i].BackgroundTransparency = 0
        end
        if shapeStroke then
            shapeStroke.Transparency = 0
        end
    end

    local function notifyShot(player)
        if not CONFIG.HitmarkerEnabled then
            return
        end
        startHitmarker()
    end

    local function update(dt)
        if not active then
            return
        end
        dt = tonumber(dt) or 0
        if dt < 0 then
            dt = 0
        end
        elapsed = elapsed + dt
        local p = math.clamp(elapsed / DURATION, 0, 1)

        -- Крестик/фигура: масштаб от 1 до 1.25 и гаснут.
        local scale = 1 + 0.25 * p
        local size = math.floor(44 * scale)
        center.Size = UDim2.fromOffset(size, size)
        local alpha = 1 - p
        for i = 1, #crossLines do
            crossLines[i].BackgroundTransparency = 1 - alpha
        end
        if shapeStroke then
            shapeStroke.Transparency = 1 - alpha
        end

        if flashFrame and flashFrame.Visible then
            local fp = math.clamp(elapsed / flashDuration, 0, 1)
            local fsize = math.floor(20 + 40 * fp)
            flashFrame.Size = UDim2.fromOffset(fsize, fsize)
            if FLASH_STYLE == "Soft" then
                flashFrame.BackgroundTransparency = 0.6 + 0.35 * fp
            else
                flashFrame.BackgroundTransparency = math.clamp(0.5 + 0.5 * fp, 0, 1)
            end
            if flashRing then
                flashRing.Visible = true
                flashRing.Size = UDim2.fromOffset(fsize, fsize)
                local ringStroke = flashRing:FindFirstChildOfClass("UIStroke")
                if ringStroke then
                    ringStroke.Transparency = fp
                end
            end
        end

        if elapsed >= DURATION then
            active = false
            center.Visible = false
            if flashFrame then
                flashFrame.Visible = false
            end
            if flashRing then
                flashRing.Visible = false
            end
        end
    end

    XenoRageHitmarker.notifyShot = notifyShot
    XenoRageHitmarker.update = update
    XenoRageHitmarker.isActive = function()
        return active
    end
end

-- ===================== ЭКРАН ЗАГРУЗКИ (LOADER) =====================

XenoRageLoader = {}

do
    local LOAD_TIME = 2.2
    local FADE_TIME = 0.4
    local TOTAL_TIME = LOAD_TIME + FADE_TIME
    local BUILD_LABEL = "2.8"

    local function cleanupContainer(container)
        if not container then
            return
        end
        local ok, children = pcall(function()
            return container:GetChildren()
        end)
        if not ok or not children then
            return
        end
        for _, child in ipairs(children) do
            if child.Name == "XenoRage_Loader" then
                pcall(function()
                    child.Enabled = false
                end)
                pcall(function()
                    child:Destroy()
                end)
            end
        end
    end

    local function cleanupStaleLoaders()
        pcall(function()
            if type(gethui) == "function" then
                cleanupContainer(gethui())
            end
        end)
        pcall(function()
            cleanupContainer(game:GetService("CoreGui"))
        end)
        pcall(function()
            cleanupContainer(localPlayer:FindFirstChild("PlayerGui"))
        end)
    end

    cleanupStaleLoaders()

    local state = {
        elapsed = 0,
        progress = 0,
        active = true,
        fading = false,
        finished = false,
        injected = false,
        status = "WAITING FOR INJECT",
    }

    local function applyGradient(inst, colorA, colorB, rotation)
        local ok, gradient = pcall(function()
            local g = Instance.new("UIGradient")
            g.Color = ColorSequence.new(colorA, colorB)
            g.Rotation = rotation or 0
            g.Offset = Vector2.new(0, 0)
            g.Parent = inst
            return g
        end)
        if ok then
            return gradient
        end
        return nil
    end

    local loaderGui = createScreenGui("XenoRage_Loader", 6000)
    loaderGui.Enabled = true
    loaderGui.IgnoreGuiInset = true

    local root = new("CanvasGroup", {
        Name = "LoaderRoot",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(3, 6, 11),
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        GroupTransparency = 0,
        Active = true,
        Visible = true,
        ZIndex = 1,
    }, loaderGui)

    local window = new("Frame", {
        Name = "Window",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(840, 520),
        BackgroundColor3 = Color3.fromRGB(10, 14, 22),
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Visible = true,
        ZIndex = 2,
    }, root)
    round(window, 8)
    addStroke(window, Color3.fromRGB(25, 38, 55), 1, 0.12)
    local windowScale = new("UIScale", {
        Name = "WindowScale",
        Scale = 0.96,
    }, window)

    local sidebar = new("Frame", {
        Name = "Sidebar",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(0, 210, 1, 0),
        BackgroundColor3 = Color3.fromRGB(8, 12, 20),
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, window)

    new("Frame", {
        Name = "SidebarDivider",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 0, 0),
        Size = UDim2.new(0, 1, 1, 0),
        BackgroundColor3 = Color3.fromRGB(19, 30, 44),
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, sidebar)

    new("TextLabel", {
        Name = "LogoNL",
        Position = UDim2.fromOffset(22, 14),
        Size = UDim2.fromOffset(110, 42),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = "NL",
        TextSize = 32,
        TextColor3 = Color3.fromRGB(242, 246, 252),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 4,
    }, sidebar)

    new("TextLabel", {
        Name = "BuildTag",
        Position = UDim2.fromOffset(24, 56),
        Size = UDim2.fromOffset(140, 16),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        Text = "BUILD " .. BUILD_LABEL,
        TextSize = 10,
        TextColor3 = Color3.fromRGB(72, 90, 112),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 4,
    }, sidebar)

    local navLabels = { "Website", "Support", "Market" }
    for i = 1, #navLabels do
        new("TextLabel", {
            Name = "Nav_" .. navLabels[i],
            Position = UDim2.fromOffset(26, 98 + (i - 1) * 31),
            Size = UDim2.fromOffset(160, 22),
            BackgroundTransparency = 1,
            Font = Enum.Font.Gotham,
            Text = navLabels[i],
            TextSize = 14,
            TextColor3 = Color3.fromRGB(160, 170, 186),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            ZIndex = 4,
        }, sidebar)
    end

    local avatar = new("Frame", {
        Name = "UserAvatar",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 20, 1, -22),
        Size = UDim2.fromOffset(34, 34),
        BackgroundColor3 = Color3.fromRGB(213, 217, 223),
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, sidebar)
    round(avatar, 999)

    new("TextLabel", {
        Name = "UserName",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 64, 1, -27),
        Size = UDim2.fromOffset(130, 24),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        Text = "Edvin4s",
        TextSize = 13,
        TextColor3 = Color3.fromRGB(205, 212, 222),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 4,
    }, sidebar)

    new("TextLabel", {
        Name = "Minimize",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -58, 0, 13),
        Size = UDim2.fromOffset(22, 22),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = "-",
        TextSize = 16,
        TextColor3 = Color3.fromRGB(205, 212, 222),
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 6,
    }, window)

    new("TextLabel", {
        Name = "CloseButton",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -22, 0, 11),
        Size = UDim2.fromOffset(22, 24),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        Text = "×",
        TextSize = 18,
        TextColor3 = Color3.fromRGB(205, 212, 222),
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 6,
    }, window)

    local content = new("Frame", {
        Name = "Content",
        Position = UDim2.fromOffset(246, 34),
        Size = UDim2.fromOffset(552, 452),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, window)

    new("TextLabel", {
        Name = "Heading",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromOffset(360, 30),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = "Subscription",
        TextSize = 22,
        TextColor3 = Color3.fromRGB(242, 246, 252),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 4,
    }, content)

    new("TextLabel", {
        Name = "Subheading",
        Position = UDim2.fromOffset(0, 35),
        Size = UDim2.fromOffset(360, 20),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        Text = "Available subscriptions",
        TextSize = 13,
        TextColor3 = Color3.fromRGB(128, 142, 162),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 4,
    }, content)

    local planCard = new("Frame", {
        Name = "PlanCard",
        Position = UDim2.fromOffset(0, 82),
        Size = UDim2.fromOffset(552, 74),
        BackgroundColor3 = Color3.fromRGB(14, 22, 35),
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 4,
    }, content)
    round(planCard, 8)
    local planStroke = addStroke(planCard, Color3.fromRGB(27, 45, 67), 1, 0.1)

    new("TextLabel", {
        Name = "PlanTitle",
        Position = UDim2.fromOffset(16, 10),
        Size = UDim2.fromOffset(400, 22),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = "Roblox",
        TextSize = 15,
        TextColor3 = Color3.fromRGB(240, 245, 252),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 5,
    }, planCard)

    new("TextLabel", {
        Name = "PlanSubtitle",
        Position = UDim2.fromOffset(16, 36),
        Size = UDim2.fromOffset(400, 18),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        Text = "Expires in 16 days",
        TextSize = 12,
        TextColor3 = Color3.fromRGB(142, 155, 174),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 5,
    }, planCard)

    local robloxIcon = new("Frame", {
        Name = "RobloxIcon",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -18, 0.5, 0),
        Size = UDim2.fromOffset(36, 36),
        BackgroundColor3 = Color3.fromRGB(245, 131, 32),
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        ZIndex = 5,
    }, planCard)
    round(robloxIcon, 5)
    local iconScale = new("UIScale", {
        Name = "IconScale",
        Scale = 1,
    }, robloxIcon)

    local robloxMark = new("Frame", {
        Name = "RobloxMark",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(22, 22),
        BackgroundColor3 = Color3.fromRGB(245, 248, 252),
        BorderSizePixel = 0,
        Rotation = 12,
        ZIndex = 6,
    }, robloxIcon)
    round(robloxMark, 2)

    local robloxHole = new("Frame", {
        Name = "RobloxHole",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(10, 10),
        BackgroundColor3 = Color3.fromRGB(245, 131, 32),
        BorderSizePixel = 0,
        Rotation = 12,
        ZIndex = 7,
    }, robloxIcon)
    round(robloxHole, 1)

    local cardTrack = new("Frame", {
        Name = "CardProgressTrack",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 0, 1, 0),
        Size = UDim2.new(1, 0, 0, 2),
        BackgroundColor3 = Color3.fromRGB(18, 31, 47),
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        ZIndex = 6,
    }, planCard)

    local cardFill = new("Frame", {
        Name = "CardProgressFill",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(54, 180, 255),
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        ZIndex = 7,
    }, cardTrack)

    local function buildPlaceholder(name, top, iconColor)
        local card = new("Frame", {
            Name = name,
            Position = UDim2.fromOffset(0, top),
            Size = UDim2.fromOffset(552, 74),
            BackgroundColor3 = Color3.fromRGB(11, 18, 29),
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            ZIndex = 4,
        }, content)
        round(card, 8)
        addStroke(card, Color3.fromRGB(19, 32, 48), 1, 0.35)

        local titleBlur = new("Frame", {
            Name = "TitleBlur",
            Position = UDim2.fromOffset(16, 18),
            Size = UDim2.fromOffset(132, 20),
            BackgroundColor3 = Color3.fromRGB(54, 66, 84),
            BackgroundTransparency = 0.28,
            BorderSizePixel = 0,
            ZIndex = 5,
        }, card)
        round(titleBlur, 7)

        local subBlur = new("Frame", {
            Name = "SubBlur",
            Position = UDim2.fromOffset(16, 44),
            Size = UDim2.fromOffset(86, 12),
            BackgroundColor3 = Color3.fromRGB(40, 50, 66),
            BackgroundTransparency = 0.36,
            BorderSizePixel = 0,
            ZIndex = 5,
        }, card)
        round(subBlur, 6)

        local iconBlur = new("Frame", {
            Name = "IconBlur",
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -18, 0.5, 0),
            Size = UDim2.fromOffset(34, 34),
            BackgroundColor3 = iconColor,
            BackgroundTransparency = 0.42,
            BorderSizePixel = 0,
            ZIndex = 5,
        }, card)
        round(iconBlur, 6)

        return { title = titleBlur, sub = subBlur, icon = iconBlur }
    end

    local placeholders = {
        buildPlaceholder("Placeholder1", 166, Color3.fromRGB(164, 96, 38)),
        buildPlaceholder("Placeholder2", 250, Color3.fromRGB(112, 54, 48)),
    }

    local injectButton = new("TextButton", {
        Name = "InjectButton",
        Position = UDim2.fromOffset(0, 384),
        Size = UDim2.fromOffset(552, 40),
        BackgroundColor3 = Color3.fromRGB(54, 180, 255),
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Font = Enum.Font.GothamBold,
        Text = "INJECT",
        TextSize = 15,
        TextColor3 = Color3.fromRGB(245, 250, 255),
        ZIndex = 7,
    }, content)
    round(injectButton, 6)
    local injectStroke = addStroke(injectButton, Color3.fromRGB(140, 220, 255), 1, 0.2)

    local loaderStatus = new("TextLabel", {
        Name = "LoaderStatus",
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, 0, 1, 0),
        Size = UDim2.fromOffset(360, 18),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        Text = "WAITING FOR INJECT  •  0%",
        TextSize = 11,
        TextColor3 = Color3.fromRGB(86, 104, 126),
        TextXAlignment = Enum.TextXAlignment.Right,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 5,
    }, content)

    local function statusFor(progress)
        if progress >= 1 then
            return "READY"
        elseif progress < 0.25 then
            return "INITIALIZING RUNTIME"
        elseif progress < 0.55 then
            return "LOADING MODULES"
        elseif progress < 0.82 then
            return "APPLYING SETTINGS"
        end
        return "FINALIZING"
    end

    local function applyVisual(elapsed, progress)
        local waiting = not state.injected
        local eased = waiting and 0 or (progress * progress * (3 - 2 * progress))
        local percent = math.floor(eased * 100 + 0.5)
        local stage = waiting and "WAITING FOR INJECT" or statusFor(eased)
        state.status = stage

        cardFill.Size = UDim2.new(eased, 0, 1, 0)
        loaderStatus.Text = string.format("%s  •  %d%%", stage, percent)

        local intro = math.clamp(elapsed / 0.3, 0, 1)
        windowScale.Scale = 0.965 + 0.035 * (1 - (1 - intro) ^ 3)
        iconScale.Scale = 1 + 0.035 * math.sin(elapsed * 5)
        planStroke.Transparency = 0.22 + 0.12 * math.sin(elapsed * 3)
        if waiting then
            local buttonPulse = 0.5 + 0.5 * math.sin(elapsed * 4)
            injectStroke.Transparency = 0.16 + 0.22 * buttonPulse
            injectButton.BackgroundColor3 = Color3.fromRGB(
                math.floor(48 + 16 * buttonPulse),
                math.floor(168 + 22 * buttonPulse),
                math.floor(244 + 11 * buttonPulse)
            )
        end

        for i = 1, #placeholders do
            local item = placeholders[i]
            local pulse = 0.5 + 0.5 * math.sin(elapsed * 2.4 + (i - 1) * 1.5)
            item.title.BackgroundTransparency = 0.26 + 0.12 * pulse
            item.sub.BackgroundTransparency = 0.34 + 0.12 * pulse
            item.icon.BackgroundTransparency = 0.40 + 0.10 * pulse
        end
    end

    local function finish()
        if state.finished then
            return
        end
        state.finished = true
        state.active = false
        state.fading = false
        state.progress = 1
        root.Visible = false
        root.GroupTransparency = 1
        loaderGui.Enabled = false
    end

    local function update(dt)
        if state.finished then
            return
        end
        dt = tonumber(dt) or 0
        if dt < 0 then
            dt = 0
        end
        state.elapsed = state.elapsed + dt

        if not state.injected then
            state.progress = 0
            state.fading = false
            root.GroupTransparency = 0
            applyVisual(state.elapsed, 0)
            return
        end

        if state.elapsed >= TOTAL_TIME then
            finish()
            return
        end

        local progress = math.clamp(state.elapsed / LOAD_TIME, 0, 1)
        state.progress = progress
        if state.elapsed > LOAD_TIME then
            state.fading = true
            root.GroupTransparency = math.clamp((state.elapsed - LOAD_TIME) / FADE_TIME, 0, 1)
        else
            state.fading = false
            root.GroupTransparency = 0
        end
        applyVisual(state.elapsed, progress)
    end

    local function inject()
        if state.finished or state.injected then
            return false
        end
        state.injected = true
        state.elapsed = 0
        state.progress = 0
        state.fading = false
        state.status = "INITIALIZING RUNTIME"
        injectButton.Active = false
        injectButton.Visible = false
        injectButton.Text = "INJECTING..."
        applyVisual(0, 0)
        return true
    end

    local function skip()
        finish()
    end

    loaderGui.Enabled = true
    root.Visible = true
    root.GroupTransparency = 0
    applyVisual(0, 0)

    pcall(XenoRageUI.playBoot)

    injectButton.MouseEnter:Connect(XenoRageRuntime.safe(function()
        if not state.injected and not state.finished then
            injectButton.BackgroundColor3 = Color3.fromRGB(88, 196, 255)
        end
    end))
    injectButton.MouseLeave:Connect(XenoRageRuntime.safe(function()
        if not state.injected and not state.finished then
            injectButton.BackgroundColor3 = Color3.fromRGB(54, 180, 255)
        end
    end))
    injectButton.MouseButton1Click:Connect(XenoRageRuntime.safe(function()
        pcall(inject)
    end))

    XenoRageLoader.isActive = function()
        return state.active
    end
    XenoRageLoader.isFading = function()
        return state.fading
    end
    XenoRageLoader.isFinished = function()
        return state.finished
    end
    XenoRageLoader.getProgress = function()
        return state.progress
    end
    XenoRageLoader.getStatus = function()
        return state.status
    end
    XenoRageLoader.isInjected = function()
        return state.injected
    end
    XenoRageLoader.isWaiting = function()
        return not state.injected and not state.finished
    end
    XenoRageLoader.getInjectButton = function()
        return injectButton
    end
    XenoRageLoader.getGui = function()
        return loaderGui
    end
    XenoRageLoader.getDuration = function()
        return LOAD_TIME
    end
    XenoRageLoader.getFadeDuration = function()
        return FADE_TIME
    end
    XenoRageLoader.update = update
    XenoRageLoader.inject = inject
    XenoRageLoader.skip = skip
end

-- ===================== FOV CIRCLE АИМБОТА =====================

local aimFovCircle = new("Frame", {
    Name = "AimbotFOVCircle",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    Size = UDim2.fromOffset(aimFov * 2, aimFov * 2),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Visible = CONFIG.ShowAimFov == true and aimbotEnabled == true,
    ZIndex = 5,
}, screenGui)
round(aimFovCircle, 999)

local aimFovStroke = addStroke(aimFovCircle, CONFIG.BoxColor, 1.5, 0.25)
XenoRageTheme.registerStroke(aimFovStroke, 1.5, 0.25)

local aimFovDot = new("Frame", {
    Name = "CenterDot",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    Size = UDim2.fromOffset(3, 3),
    BackgroundColor3 = CONFIG.BoxColor,
    BackgroundTransparency = 0.2,
    BorderSizePixel = 0,
    ZIndex = 6,
}, aimFovCircle)
round(aimFovDot, 999)

local fovCircleLastSize = -1
local fovCircleLastVisible = nil

RunService.RenderStepped:Connect(XenoRageRuntime.safe(function()
    local shouldShow = (CONFIG.ShowAimFov == true) and (aimbotEnabled == true)
    if fovCircleLastVisible ~= shouldShow then
        fovCircleLastVisible = shouldShow
        aimFovCircle.Visible = shouldShow
    end
    if not shouldShow then
        return
    end
    local diameter = math.max(2, aimFov * 2)
    if fovCircleLastSize ~= diameter then
        fovCircleLastSize = diameter
        aimFovCircle.Size = UDim2.fromOffset(diameter, diameter)
    end
end))

-- ===================== ГЛАВНЫЙ ЦИКЛ =====================

RunService.RenderStepped:Connect(XenoRageRuntime.safe(function(dt)
    XenoRageTheme.update(dt)
    XenoRageToasts.update(dt)
    XenoRageHitmarker.update(dt)
    XenoRageLoader.update(dt)
    XenoRageRuntime.repairESP()
    XenoRageRuntime.repairGuis()
end))

RunService.Stepped:Connect(XenoRageRuntime.safe(function(dt)
    XenoRageTrigger.update(dt)
end))

local espCamera = Workspace.CurrentCamera
local espFrameAccum = 0

local function updateAllESP(dt)
    if not espEnabled then
        for _, obj in pairs(objects) do
            setVisible(obj, false)
            if obj.skeletonFrames then
                for i = 1, #obj.skeletonFrames do
                    local frame = obj.skeletonFrames[i].frame
                    if frame and frame.Visible then
                        frame.Visible = false
                    end
                end
            end
        end
        return
    end
    local camera = Workspace.CurrentCamera
    if not camera then
        return
    end
    espCamera = camera
    local viewport = camera.ViewportSize
    local cameraPos = camera.CFrame.Position
    local originX = viewport.X * 0.5
    local originY = viewport.Y
    for player, obj in pairs(objects) do
        updateESP(player, obj, camera, cameraPos, viewport, originX, originY)
    end
end

RunService.RenderStepped:Connect(XenoRageRuntime.safe(function(dt)
    dt = XenoRageRuntime.cleanDelta(dt)
    espFrameAccum = espFrameAccum + dt
    -- ESP обновляется 30 раз в секунду: визуально неотличимо, но экономит FPS.
    if espFrameAccum >= 0.033 then
        espFrameAccum = espFrameAccum % 0.033
        updateAllESP(dt)
    end
end))