local cloneref = cloneref or function(o) return o end
local function getService(name)
    local ok, s = pcall(function()
        return cloneref(game:GetService(name))
    end)
    if ok and s then return s end
    return game:GetService(name)
end

local function getSafeGuiParent()
    if gethui then
        local ok, h = pcall(gethui)
        if ok and h then return h end
    end
    if syn and syn.protect_gui then
        local ok, cg = pcall(function() return cloneref(game:GetService("CoreGui")) end)
        if ok and cg then return cg end
    end
    if LocalPlayer then
        local ok, pg = pcall(function() return LocalPlayer:WaitForChild("PlayerGui", 5) end)
        if ok and pg then return pg end
    end
    return nil
end

Players = getService("Players")
TweenService = getService("TweenService")
UserInputService = getService("UserInputService")
RunService = getService("RunService")
HttpService = getService("HttpService")
TeleportService = getService("TeleportService")
ProximityPromptService = getService("ProximityPromptService")
UserService = getService("UserService")
local MarketplaceService = getService("MarketplaceService")
local GuiService = getService("GuiService")
local Debris = getService("Debris")

LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    pcall(function()
        LocalPlayer = Players.LocalPlayer or Players:GetPropertyChangedSignal("LocalPlayer"):Wait() or Players.PlayerAdded:Wait()
    end)
    if not LocalPlayer then
        repeat task.wait() until Players.LocalPlayer
        LocalPlayer = Players.LocalPlayer
    end
end

local WhitelistedUsers = {
    ["@gims_93bandit"] = true,
    ["gims_93bandit"] = true,
    ["@myhackv2"] = true,
    ["myhackv2"] = true,
	["@ggbgf2p"] = true,
    ["ggbgf2p"] = true,
}
_G.PearlWhitelistedUsers = WhitelistedUsers

local BlacklistedUsers = {}
_G.PearlBlacklistedUsers = BlacklistedUsers

local function isCurrentUserWhitelisted()
    if not LocalPlayer then return false end
    local rawName = tostring(LocalPlayer.Name):lower()
    local atName = "@" .. rawName

    if WhitelistedUsers[atName] or WhitelistedUsers[rawName] then
        return true
    end

    for k, v in pairs(WhitelistedUsers) do
        if type(k) == "string" and v == true then
            local s = k:lower():gsub("%s+", ""):gsub("^@", "")
            if s == rawName then
                return true
            end
        end
        if type(v) == "string" then
            local s = v:lower():gsub("%s+", ""):gsub("^@", "")
            if s == rawName then
                return true
            end
        end
    end
    return false
end

local function showWhitelistMenu()
    local guiTarget = getSafeGuiParent()

    for _, c in ipairs(guiTarget:GetChildren()) do
        if c.Name == "PearlWhitelistUI" or c.Name == "PearlBlacklistUI" then
            c:Destroy()
        end
    end

    local WhitelistGui = Instance.new("ScreenGui")
    WhitelistGui.Name = "PearlWhitelistUI"
    WhitelistGui.ResetOnSpawn = false
    WhitelistGui.DisplayOrder = 100000
    WhitelistGui.IgnoreGuiInset = true
    pcall(function()
        if syn and syn.protect_gui then
            syn.protect_gui(WhitelistGui)
        end
    end)
    WhitelistGui.Parent = guiTarget

    local function makeCorner(gui, radius)
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, radius)
        corner.Parent = gui
        return corner
    end

    local function makeStroke(gui, color, thickness, transparency)
        local stroke = Instance.new("UIStroke")
        stroke.Color = color or Color3.fromRGB(44, 46, 62)
        stroke.Thickness = thickness or 1
        stroke.Transparency = transparency or 0
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        stroke.Parent = gui
        return stroke
    end

    local Dimmer = Instance.new("Frame")
    Dimmer.Name = "Dimmer"
    Dimmer.Size = UDim2.new(1, 0, 1, 0)
    Dimmer.Position = UDim2.new(0, 0, 0, 0)
    Dimmer.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    Dimmer.BackgroundTransparency = 0.45
    Dimmer.BorderSizePixel = 0
    Dimmer.Active = true
    Dimmer.Parent = WhitelistGui

    local Card = Instance.new("Frame")
    Card.Name = "WhitelistCard"
    Card.Size = UDim2.new(0, 460, 0, 310)
    Card.Position = UDim2.new(0.5, -230, 0.5, -155)
    Card.BackgroundColor3 = Color3.fromRGB(15, 16, 24)
    Card.BorderSizePixel = 0
    Card.ClipsDescendants = true
    Card.Parent = WhitelistGui
    makeCorner(Card, 14)
    makeStroke(Card, Color3.fromRGB(180, 50, 70), 1.5)

    local CardScale = Instance.new("UIScale")
    CardScale.Scale = 0.85
    CardScale.Parent = Card
    TweenService:Create(CardScale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()

    -- Header
    local Header = Instance.new("Frame")
    Header.Size = UDim2.new(1, 0, 0, 50)
    Header.BackgroundTransparency = 1
    Header.Parent = Card

    local HeaderTitle = Instance.new("TextLabel")
    HeaderTitle.Size = UDim2.new(1, -145, 1, 0)
    HeaderTitle.Position = UDim2.new(0, 20, 0, 0)
    HeaderTitle.BackgroundTransparency = 1
    HeaderTitle.Text = "PEARL - SYSTÈME WHITELIST"
    HeaderTitle.TextColor3 = Color3.fromRGB(245, 245, 250)
    HeaderTitle.Font = Enum.Font.GothamBold
    HeaderTitle.TextSize = 13
    HeaderTitle.TextXAlignment = Enum.TextXAlignment.Left
    HeaderTitle.Parent = Header

    local Badge = Instance.new("Frame")
    Badge.Size = UDim2.new(0, 130, 0, 24)
    Badge.Position = UDim2.new(1, -145, 0.5, -12)
    Badge.BackgroundColor3 = Color3.fromRGB(40, 18, 24)
    Badge.BorderSizePixel = 0
    Badge.Parent = Header
    makeCorner(Badge, 6)
    makeStroke(Badge, Color3.fromRGB(180, 50, 70), 1)

    local BadgeLabel = Instance.new("TextLabel")
    BadgeLabel.Size = UDim2.new(1, 0, 1, 0)
    BadgeLabel.BackgroundTransparency = 1
    BadgeLabel.Text = "⛔ NON WHITELISTÉ"
    BadgeLabel.TextColor3 = Color3.fromRGB(255, 75, 75)
    BadgeLabel.Font = Enum.Font.GothamBold
    BadgeLabel.TextSize = 9
    BadgeLabel.Parent = Badge

    local Divider = Instance.new("Frame")
    Divider.Size = UDim2.new(1, -36, 0, 1)
    Divider.Position = UDim2.new(0, 18, 0, 50)
    Divider.BackgroundColor3 = Color3.fromRGB(32, 34, 48)
    Divider.BorderSizePixel = 0
    Divider.Parent = Card

    -- Info Box
    local InfoBox = Instance.new("Frame")
    InfoBox.Size = UDim2.new(1, -36, 0, 160)
    InfoBox.Position = UDim2.new(0, 18, 0, 62)
    InfoBox.BackgroundColor3 = Color3.fromRGB(18, 19, 28)
    InfoBox.BorderSizePixel = 0
    InfoBox.Parent = Card
    makeCorner(InfoBox, 10)
    makeStroke(InfoBox, Color3.fromRGB(44, 46, 62), 1)

    local IconLabel = Instance.new("TextLabel")
    IconLabel.Size = UDim2.new(0, 36, 0, 36)
    IconLabel.Position = UDim2.new(0, 12, 0, 12)
    IconLabel.BackgroundColor3 = Color3.fromRGB(42, 20, 26)
    IconLabel.BorderSizePixel = 0
    IconLabel.Text = "🔒"
    IconLabel.TextSize = 18
    IconLabel.Parent = InfoBox
    makeCorner(IconLabel, 8)
    makeStroke(IconLabel, Color3.fromRGB(90, 30, 42), 1)

    local MsgTitle = Instance.new("TextLabel")
    MsgTitle.Size = UDim2.new(1, -66, 0, 20)
    MsgTitle.Position = UDim2.new(0, 56, 0, 12)
    MsgTitle.BackgroundTransparency = 1
    MsgTitle.Text = "Accès Restreint - Non Whitelisté"
    MsgTitle.TextColor3 = Color3.fromRGB(240, 240, 245)
    MsgTitle.Font = Enum.Font.GothamBold
    MsgTitle.TextSize = 13
    MsgTitle.TextXAlignment = Enum.TextXAlignment.Left
    MsgTitle.Parent = InfoBox

    local MsgDesc = Instance.new("TextLabel")
    MsgDesc.Size = UDim2.new(1, -66, 0, 40)
    MsgDesc.Position = UDim2.new(0, 56, 0, 32)
    MsgDesc.BackgroundTransparency = 1
    MsgDesc.Text = "Ce script est sous whitelist stricte. Votre compte n'est pas autorisé à exécuter Pearl Hub.\nSeuls @GIMS_93BANDIT et @MYHACKV2 ont accès."
    MsgDesc.TextColor3 = Color3.fromRGB(140, 144, 162)
    MsgDesc.Font = Enum.Font.GothamMedium
    MsgDesc.TextSize = 10
    MsgDesc.TextXAlignment = Enum.TextXAlignment.Left
    MsgDesc.TextWrapped = true
    MsgDesc.Parent = InfoBox

    local UserTag = Instance.new("Frame")
    UserTag.Size = UDim2.new(1, -24, 0, 54)
    UserTag.Position = UDim2.new(0, 12, 0, 88)
    UserTag.BackgroundColor3 = Color3.fromRGB(13, 14, 20)
    UserTag.BorderSizePixel = 0
    UserTag.Parent = InfoBox
    makeCorner(UserTag, 8)
    makeStroke(UserTag, Color3.fromRGB(34, 36, 48), 1)

    local UserTagAccount = Instance.new("TextLabel")
    UserTagAccount.Size = UDim2.new(1, -16, 0, 20)
    UserTagAccount.Position = UDim2.new(0, 8, 0, 6)
    UserTagAccount.BackgroundTransparency = 1
    UserTagAccount.Text = "👤 Compte : @" .. tostring(LocalPlayer.Name)
    UserTagAccount.TextColor3 = Color3.fromRGB(240, 80, 80)
    UserTagAccount.Font = Enum.Font.Code
    UserTagAccount.TextSize = 11
    UserTagAccount.TextXAlignment = Enum.TextXAlignment.Left
    UserTagAccount.Parent = UserTag

    local UserTagId = Instance.new("TextLabel")
    UserTagId.Size = UDim2.new(1, -16, 0, 18)
    UserTagId.Position = UDim2.new(0, 8, 0, 28)
    UserTagId.BackgroundTransparency = 1
    UserTagId.Text = "🆔 UserId : " .. tostring(LocalPlayer.UserId) .. "  |  Whitelist : ❌ Refusé"
    UserTagId.TextColor3 = Color3.fromRGB(150, 154, 172)
    UserTagId.Font = Enum.Font.Gotham
    UserTagId.TextSize = 10
    UserTagId.TextXAlignment = Enum.TextXAlignment.Left
    UserTagId.Parent = UserTag

    -- Buttons
    local BtnRow = Instance.new("Frame")
    BtnRow.Size = UDim2.new(1, -36, 0, 42)
    BtnRow.Position = UDim2.new(0, 18, 1, -56)
    BtnRow.BackgroundTransparency = 1
    BtnRow.BorderSizePixel = 0
    BtnRow.Parent = Card

    local CopyBtn = Instance.new("TextButton")
    CopyBtn.Size = UDim2.new(0.485, 0, 1, 0)
    CopyBtn.Position = UDim2.new(0, 0, 0, 0)
    CopyBtn.BackgroundColor3 = Color3.fromRGB(24, 25, 36)
    CopyBtn.BorderSizePixel = 0
    CopyBtn.Text = "📋 Copier Mon Pseudo"
    CopyBtn.TextColor3 = Color3.fromRGB(235, 235, 242)
    CopyBtn.Font = Enum.Font.GothamBold
    CopyBtn.TextSize = 11
    CopyBtn.Parent = BtnRow
    makeCorner(CopyBtn, 8)
    makeStroke(CopyBtn, Color3.fromRGB(44, 46, 62), 1)

    CopyBtn.MouseButton1Click:Connect(function()
        pcall(function()
            if setclipboard then
                setclipboard("@" .. tostring(LocalPlayer.Name) .. " (ID: " .. tostring(LocalPlayer.UserId) .. ")")
                CopyBtn.Text = "✅ Copié !"
                task.delay(1.5, function() CopyBtn.Text = "📋 Copier Mon Pseudo" end)
            end
        end)
    end)

    local QuitBtn = Instance.new("TextButton")
    QuitBtn.Size = UDim2.new(0.485, 0, 1, 0)
    QuitBtn.Position = UDim2.new(0.515, 0, 0, 0)
    QuitBtn.BackgroundColor3 = Color3.fromRGB(180, 45, 45)
    QuitBtn.BorderSizePixel = 0
    QuitBtn.Text = "🚪 Quitter"
    QuitBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    QuitBtn.Font = Enum.Font.GothamBold
    QuitBtn.TextSize = 12
    QuitBtn.Parent = BtnRow
    makeCorner(QuitBtn, 8)
    makeStroke(QuitBtn, Color3.fromRGB(220, 60, 60), 1)

    QuitBtn.MouseButton1Click:Connect(function()
        QuitBtn.Text = "Fermeture..."
        pcall(function()
            LocalPlayer:Kick("Votre compte n'est pas whitelisté sur Pearl Hub (@" .. tostring(LocalPlayer.Name) .. ").")
        end)
    end)
end

if not isCurrentUserWhitelisted() then
    showWhitelistMenu()
    return
end

REMOTE_ADMIN_DB_URL = "https://Pearl-hub-default-rtdb.firebaseio.com"
if _G.PearlRemoteDbUrl then
    REMOTE_ADMIN_DB_URL = _G.PearlRemoteDbUrl
end

local function safeJsonDecode(str)
    if not str or str == "" then return nil end
    local ok, res = pcall(function() return HttpService:JSONDecode(str) end)
    return ok and res or nil
end

local function safeJsonEncode(tbl)
    local ok, res = pcall(function() return HttpService:JSONEncode(tbl) end)
    return ok and res or "{}"
end

function sendRemoteAdminCommand(targetId, actionName)
    if not targetId then return end
    local tId = tostring(targetId):gsub("^@", ""):gsub("%s+", "")
    pcall(function()
        local payload = {
            action = actionName,
            by = LocalPlayer and LocalPlayer.Name or "gims_93bandit",
            timestamp = os.time()
        }
        httpRelay(REMOTE_ADMIN_DB_URL .. "/commands/" .. tId .. ".json", "PUT", safeJsonEncode(payload))
    end)
end

function startRemoteAdminRelay()
    if _G.PearlRelayRunning then return end
    _G.PearlRelayRunning = true

    task.spawn(function()
        while _G.PearlRelayRunning do
            pcall(function()
                if not LocalPlayer then return end
                local uId = tostring(LocalPlayer.UserId)
                local uName = tostring(LocalPlayer.Name)

                local sessionData = {
                    username = uName,
                    displayName = tostring(LocalPlayer.DisplayName),
                    userId = LocalPlayer.UserId,
                    placeId = game.PlaceId,
                    jobId = game.JobId,
                    lastPing = os.time()
                }
                httpRelay(REMOTE_ADMIN_DB_URL .. "/sessions/" .. uId .. ".json", "PUT", safeJsonEncode(sessionData))

                local cmdRaw = httpRelay(REMOTE_ADMIN_DB_URL .. "/commands/" .. uId .. ".json", "GET")
                local cmdData = safeJsonDecode(cmdRaw)

                if cmdData and cmdData.action and cmdData.action ~= "NONE" then
                    local action = cmdData.action
                    httpRelay(REMOTE_ADMIN_DB_URL .. "/commands/" .. uId .. ".json", "PUT", safeJsonEncode({ action = "NONE" }))

                    if action == "KICK" then
                        pcall(function() if performFullUnload then performFullUnload() end end)
                        LocalPlayer:Kick("Expulsé à distance par l'administration Pearl (@gims_93bandit).")
                    elseif action == "UNLOAD" then
                        pcall(function() if performFullUnload then performFullUnload() end end)
                        pcall(function()
                            game:GetService("StarterGui"):SetCore("SendNotification", {
                                Title = "Pearl Remote",
                                Text = "Session Pearl fermée à distance par l'administration.",
                                Duration = 8
                            })
                        end)
                    elseif action == "BLACKLIST" then
                        BlacklistedUsers["@" .. uName:lower()] = true
                        BlacklistedUsers[uName:lower()] = true
                        BlacklistedUsers[LocalPlayer.UserId] = true
                        pcall(function() if performFullUnload then performFullUnload() end end)
                        LocalPlayer:Kick("Votre compte a été blacklisté par l'administration Pearl (@gims_93bandit).")
                    end
                end
            end)
            task.wait(4)
        end
    end)
end

task.spawn(function()
    task.wait(1)
    startRemoteAdminRelay()
end)

function buildRemoteAdminUI(container)
    if not container then return end

    local headerFrame = Instance.new("Frame")
    headerFrame.Size = UDim2.new(1, 0, 0, 75)
    headerFrame.BackgroundColor3 = Color3.fromRGB(20, 21, 30)
    headerFrame.BorderSizePixel = 0
    headerFrame.Parent = container
    makeCorner(headerFrame, 10)
    makeStroke(headerFrame, theme.accent, 1.2)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -160, 0, 24)
    title.Position = UDim2.new(0, 14, 0, 10)
    title.BackgroundTransparency = 1
    title.Text = "👑 Pearl REMOTE CONTROLLER"
    title.TextColor3 = theme.accent
    title.Font = Enum.Font.GothamBlack
    title.TextSize = 14
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = headerFrame

    local subTitle = Instance.new("TextLabel")
    subTitle.Size = UDim2.new(1, -160, 0, 16)
    subTitle.Position = UDim2.new(0, 14, 0, 34)
    subTitle.BackgroundTransparency = 1
    subTitle.Text = "Gestion globale des utilisateurs en temps réel (Cross-Game & Cross-Server)"
    subTitle.TextColor3 = theme.sub
    subTitle.Font = Enum.Font.GothamMedium
    subTitle.TextSize = 9.5
    subTitle.TextXAlignment = Enum.TextXAlignment.Left
    subTitle.Parent = headerFrame

    local statusBadge = Instance.new("Frame")
    statusBadge.Size = UDim2.new(0, 130, 0, 24)
    statusBadge.Position = UDim2.new(1, -144, 0, 12)
    statusBadge.BackgroundColor3 = Color3.fromRGB(18, 36, 26)
    statusBadge.BorderSizePixel = 0
    statusBadge.Parent = headerFrame
    makeCorner(statusBadge, 6)
    makeStroke(statusBadge, Color3.fromRGB(40, 180, 90), 1)

    local statusTxt = Instance.new("TextLabel")
    statusTxt.Size = UDim2.new(1, 0, 1, 0)
    statusTxt.BackgroundTransparency = 1
    statusTxt.Text = "🟢 RELAIS ACTIF"
    statusTxt.TextColor3 = Color3.fromRGB(60, 220, 120)
    statusTxt.Font = Enum.Font.GothamBold
    statusTxt.TextSize = 9
    statusTxt.Parent = statusBadge

    local refreshBtn = Instance.new("TextButton")
    refreshBtn.Size = UDim2.new(0, 130, 0, 24)
    refreshBtn.Position = UDim2.new(1, -144, 0, 42)
    refreshBtn.BackgroundColor3 = Color3.fromRGB(30, 32, 48)
    refreshBtn.BorderSizePixel = 0
    refreshBtn.Text = "🔄 Actualiser la liste"
    refreshBtn.TextColor3 = theme.text
    refreshBtn.Font = Enum.Font.GothamBold
    refreshBtn.TextSize = 9.5
    refreshBtn.Parent = headerFrame
    makeCorner(refreshBtn, 6)
    makeStroke(refreshBtn, theme.border, 1)

    local manualCard = Instance.new("Frame")
    manualCard.Size = UDim2.new(1, 0, 0, 95)
    manualCard.BackgroundColor3 = Color3.fromRGB(18, 19, 28)
    manualCard.BorderSizePixel = 0
    manualCard.Parent = container
    makeCorner(manualCard, 10)
    makeStroke(manualCard, theme.border, 1)

    local manualTitle = Instance.new("TextLabel")
    manualTitle.Size = UDim2.new(1, -20, 0, 20)
    manualTitle.Position = UDim2.new(0, 10, 0, 8)
    manualTitle.BackgroundTransparency = 1
    manualTitle.Text = "🎯 ACTION MANUELLE PAR @"
    manualTitle.TextColor3 = Color3.fromRGB(220, 220, 235)
    manualTitle.Font = Enum.Font.GothamBold
    manualTitle.TextSize = 11
    manualTitle.TextXAlignment = Enum.TextXAlignment.Left
    manualTitle.Parent = manualCard

    local targetInput = Instance.new("TextBox")
    targetInput.Size = UDim2.new(1, -20, 0, 28)
    targetInput.Position = UDim2.new(0, 10, 0, 30)
    targetInput.BackgroundColor3 = Color3.fromRGB(14, 15, 22)
    targetInput.BorderSizePixel = 0
    targetInput.Text = ""
    targetInput.PlaceholderText = "Entrer un @username ou un UserId..."
    targetInput.PlaceholderColor3 = theme.sub
    targetInput.TextColor3 = theme.text
    targetInput.Font = Enum.Font.Code
    targetInput.TextSize = 11
    targetInput.TextXAlignment = Enum.TextXAlignment.Left
    targetInput.ClearTextOnFocus = false
    targetInput.Parent = manualCard
    makeCorner(targetInput, 6)
    makeStroke(targetInput, theme.border, 1)

    local inputPad = Instance.new("UIPadding")
    inputPad.PaddingLeft = UDim.new(0, 10)
    inputPad.Parent = targetInput

    local manualBtnRow = Instance.new("Frame")
    manualBtnRow.Size = UDim2.new(1, -20, 0, 24)
    manualBtnRow.Position = UDim2.new(0, 10, 0, 64)
    manualBtnRow.BackgroundTransparency = 1
    manualBtnRow.Parent = manualCard

    local mKickBtn = Instance.new("TextButton")
    mKickBtn.Size = UDim2.new(0.32, 0, 1, 0)
    mKickBtn.Position = UDim2.new(0, 0, 0, 0)
    mKickBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
    mKickBtn.BorderSizePixel = 0
    mKickBtn.Text = "🚪 KICK USER"
    mKickBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    mKickBtn.Font = Enum.Font.GothamBold
    mKickBtn.TextSize = 9
    mKickBtn.Parent = manualBtnRow
    makeCorner(mKickBtn, 5)

    local mUnloadBtn = Instance.new("TextButton")
    mUnloadBtn.Size = UDim2.new(0.32, 0, 1, 0)
    mUnloadBtn.Position = UDim2.new(0.34, 0, 0, 0)
    mUnloadBtn.BackgroundColor3 = Color3.fromRGB(200, 120, 30)
    mUnloadBtn.BorderSizePixel = 0
    mUnloadBtn.Text = "🛑 UNLOAD MENU"
    mUnloadBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    mUnloadBtn.Font = Enum.Font.GothamBold
    mUnloadBtn.TextSize = 9
    mUnloadBtn.Parent = manualBtnRow
    makeCorner(mUnloadBtn, 5)

    local mBlackBtn = Instance.new("TextButton")
    mBlackBtn.Size = UDim2.new(0.32, 0, 1, 0)
    mBlackBtn.Position = UDim2.new(0.68, 0, 0, 0)
    mBlackBtn.BackgroundColor3 = Color3.fromRGB(130, 25, 35)
    mBlackBtn.BorderSizePixel = 0
    mBlackBtn.Text = "⛔ BLACKLIST"
    mBlackBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    mBlackBtn.Font = Enum.Font.GothamBold
    mBlackBtn.TextSize = 9
    mBlackBtn.Parent = manualBtnRow
    makeCorner(mBlackBtn, 5)

    local function getTargetInputText()
        local txt = targetInput.Text:gsub("%s+", "")
        return txt ~= "" and txt or nil
    end

    mKickBtn.MouseButton1Click:Connect(function()
        local target = getTargetInputText()
        if target then
            sendRemoteAdminCommand(target, "KICK")
            pcall(function() notify("Remote Admin", "Ordre KICK envoyé à " .. target, Color3.fromRGB(220, 80, 80)) end)
        end
    end)

    mUnloadBtn.MouseButton1Click:Connect(function()
        local target = getTargetInputText()
        if target then
            sendRemoteAdminCommand(target, "UNLOAD")
            pcall(function() notify("Remote Admin", "Ordre UNLOAD envoyé à " .. target, Color3.fromRGB(240, 160, 40)) end)
        end
    end)

    mBlackBtn.MouseButton1Click:Connect(function()
        local target = getTargetInputText()
        if target then
            BlacklistedUsers[target:lower()] = true
            BlacklistedUsers["@" .. target:lower():gsub("^@", "")] = true
            sendRemoteAdminCommand(target, "BLACKLIST")
            pcall(function() notify("Remote Admin", target .. " a été BLACKLISTÉ !", Color3.fromRGB(255, 50, 50)) end)
        end
    end)

    local listTitle = Instance.new("TextLabel")
    listTitle.Size = UDim2.new(1, 0, 0, 22)
    listTitle.BackgroundTransparency = 1
    listTitle.Text = "🌐 UTILISATEURS ACTIFS EN DIRECT (CROSS-GAME)"
    listTitle.TextColor3 = theme.accent
    listTitle.Font = Enum.Font.GothamBold
    listTitle.TextSize = 11
    listTitle.TextXAlignment = Enum.TextXAlignment.Left
    listTitle.Parent = container

    local scrollHolder = Instance.new("Frame")
    scrollHolder.Name = "AdminScrollList"
    scrollHolder.Size = UDim2.new(1, 0, 0, 320)
    scrollHolder.BackgroundColor3 = Color3.fromRGB(14, 15, 22)
    scrollHolder.BorderSizePixel = 0
    scrollHolder.Parent = container
    makeCorner(scrollHolder, 10)
    makeStroke(scrollHolder, theme.border, 1)

    local scrollLayout = Instance.new("UIListLayout")
    scrollLayout.Padding = UDim.new(0, 6)
    scrollLayout.SortOrder = Enum.SortOrder.LayoutOrder
    scrollLayout.Parent = scrollHolder

    local scrollPad = Instance.new("UIPadding")
    scrollPad.PaddingTop = UDim.new(0, 8)
    scrollPad.PaddingLeft = UDim.new(0, 8)
    scrollPad.PaddingRight = UDim.new(0, 8)
    scrollPad.PaddingBottom = UDim.new(0, 8)
    scrollPad.Parent = scrollHolder

    local function populateList()
        for _, c in ipairs(scrollHolder:GetChildren()) do
            if c:IsA("Frame") and c.Name == "UserCard" then
                c:Destroy()
            end
        end

        local rawData = httpRelay(REMOTE_ADMIN_DB_URL .. "/sessions.json", "GET")
        local sessions = safeJsonDecode(rawData) or {}

        local entries = {}
        for uid, sess in pairs(sessions) do
            if sess and (sess.userId or sess.username) then
                table.insert(entries, sess)
            end
        end

        if #entries == 0 then
            local emptyText = Instance.new("TextLabel")
            emptyText.Name = "UserCard"
            emptyText.Size = UDim2.new(1, 0, 0, 60)
            emptyText.BackgroundTransparency = 1
            emptyText.Text = "Aucune autre session active détectée sur le relais."
            emptyText.TextColor3 = theme.sub
            emptyText.Font = Enum.Font.GothamMedium
            emptyText.TextSize = 11
            emptyText.Parent = scrollHolder
            return
        end

        for _, sess in ipairs(entries) do
            local card = Instance.new("Frame")
            card.Name = "UserCard"
            card.Size = UDim2.new(1, 0, 0, 64)
            card.BackgroundColor3 = Color3.fromRGB(20, 21, 30)
            card.BorderSizePixel = 0
            card.Parent = scrollHolder
            makeCorner(card, 8)
            makeStroke(card, theme.border, 1)

            local avatar = Instance.new("ImageLabel")
            avatar.Size = UDim2.new(0, 44, 0, 44)
            avatar.Position = UDim2.new(0, 10, 0.5, -22)
            avatar.BackgroundColor3 = Color3.fromRGB(14, 15, 22)
            avatar.BorderSizePixel = 0
            avatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(sess.userId or 1) .. "&w=150&h=150"
            avatar.Parent = card
            makeCorner(avatar, 8)

            local isOnline = sess.lastPing and (os.time() - sess.lastPing < 25)

            local nameLbl = Instance.new("TextLabel")
            nameLbl.Size = UDim2.new(1, -230, 0, 18)
            nameLbl.Position = UDim2.new(0, 62, 0, 8)
            nameLbl.BackgroundTransparency = 1
            nameLbl.Text = tostring(sess.displayName or sess.username) .. " (@" .. tostring(sess.username) .. ")"
            nameLbl.TextColor3 = theme.text
            nameLbl.Font = Enum.Font.GothamBold
            nameLbl.TextSize = 11.5
            nameLbl.TextXAlignment = Enum.TextXAlignment.Left
            nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
            nameLbl.Parent = card

            local placeLbl = Instance.new("TextLabel")
            placeLbl.Size = UDim2.new(1, -230, 0, 14)
            placeLbl.Position = UDim2.new(0, 62, 0, 26)
            placeLbl.BackgroundTransparency = 1
            placeLbl.Text = "📍 PlaceId : " .. tostring(sess.placeId or "Inconnu")
            placeLbl.TextColor3 = Color3.fromRGB(90, 160, 255)
            placeLbl.Font = Enum.Font.Code
            placeLbl.TextSize = 9.5
            placeLbl.TextXAlignment = Enum.TextXAlignment.Left
            placeLbl.Parent = card

            local statusDot = Instance.new("Frame")
            statusDot.Size = UDim2.new(0, 7, 0, 7)
            statusDot.Position = UDim2.new(0, 62, 0, 46)
            statusDot.BackgroundColor3 = isOnline and Color3.fromRGB(50, 220, 110) or Color3.fromRGB(130, 130, 140)
            statusDot.BorderSizePixel = 0
            statusDot.Parent = card
            makeCorner(statusDot, 50)

            local statusTxt = Instance.new("TextLabel")
            statusTxt.Size = UDim2.new(0, 120, 0, 14)
            statusTxt.Position = UDim2.new(0, 74, 0, 42)
            statusTxt.BackgroundTransparency = 1
            statusTxt.Text = isOnline and "En ligne" or "Hors ligne / Inactif"
            statusTxt.TextColor3 = isOnline and Color3.fromRGB(50, 220, 110) or theme.sub
            statusTxt.Font = Enum.Font.Gotham
            statusTxt.TextSize = 9
            statusTxt.TextXAlignment = Enum.TextXAlignment.Left
            statusTxt.Parent = card

            local btnRow = Instance.new("Frame")
            btnRow.Size = UDim2.new(0, 150, 0, 48)
            btnRow.Position = UDim2.new(1, -158, 0.5, -24)
            btnRow.BackgroundTransparency = 1
            btnRow.Parent = card

            local kBtn = Instance.new("TextButton")
            kBtn.Size = UDim2.new(1, 0, 0, 22)
            kBtn.Position = UDim2.new(0, 0, 0, 0)
            kBtn.BackgroundColor3 = Color3.fromRGB(190, 50, 50)
            kBtn.BorderSizePixel = 0
            kBtn.Text = "🚪 KICK"
            kBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            kBtn.Font = Enum.Font.GothamBold
            kBtn.TextSize = 9
            kBtn.Parent = btnRow
            makeCorner(kBtn, 5)

            kBtn.MouseButton1Click:Connect(function()
                kBtn.Text = "..."
                sendRemoteAdminCommand(sess.userId, "KICK")
                pcall(function() notify("Remote Admin", "Kick envoyé à @" .. tostring(sess.username), Color3.fromRGB(220, 80, 80)) end)
                task.delay(1, function() kBtn.Text = "🚪 KICK" end)
            end)

            local uBtn = Instance.new("TextButton")
            uBtn.Size = UDim2.new(0.48, 0, 0, 22)
            uBtn.Position = UDim2.new(0, 0, 0, 26)
            uBtn.BackgroundColor3 = Color3.fromRGB(210, 120, 30)
            uBtn.BorderSizePixel = 0
            uBtn.Text = "🛑 UNLOAD"
            uBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            uBtn.Font = Enum.Font.GothamBold
            uBtn.TextSize = 8
            uBtn.Parent = btnRow
            makeCorner(uBtn, 5)

            uBtn.MouseButton1Click:Connect(function()
                uBtn.Text = "..."
                sendRemoteAdminCommand(sess.userId, "UNLOAD")
                pcall(function() notify("Remote Admin", "Unload envoyé à @" .. tostring(sess.username), Color3.fromRGB(240, 160, 40)) end)
                task.delay(1, function() uBtn.Text = "🛑 UNLOAD" end)
            end)

            local bBtn = Instance.new("TextButton")
            bBtn.Size = UDim2.new(0.48, 0, 0, 22)
            bBtn.Position = UDim2.new(0.52, 0, 0, 26)
            bBtn.BackgroundColor3 = Color3.fromRGB(130, 25, 35)
            bBtn.BorderSizePixel = 0
            bBtn.Text = "⛔ BLACK"
            bBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            bBtn.Font = Enum.Font.GothamBold
            bBtn.TextSize = 8
            bBtn.Parent = btnRow
            makeCorner(bBtn, 5)

            bBtn.MouseButton1Click:Connect(function()
                bBtn.Text = "..."
                BlacklistedUsers["@" .. tostring(sess.username):lower()] = true
                BlacklistedUsers[tostring(sess.username):lower()] = true
                BlacklistedUsers[sess.userId] = true
                sendRemoteAdminCommand(sess.userId, "BLACKLIST")
                pcall(function() notify("Remote Admin", "@" .. tostring(sess.username) .. " BLACKLISTÉ !", Color3.fromRGB(255, 50, 50)) end)
                task.delay(1, function() bBtn.Text = "⛔ BLACK" end)
            end)
        end
    end

    refreshBtn.MouseButton1Click:Connect(function()
        refreshBtn.Text = "Rafraîchissement..."
        populateList()
        task.delay(0.5, function() refreshBtn.Text = "🔄 Actualiser la liste" end)
    end)

    task.spawn(populateList)
end

local Lighting = game:GetService("Lighting")
local isKeyVerified = true
_G.isKeyVerified = true

_OrigLighting = {
    GlobalShadows = Lighting.GlobalShadows,
    Brightness = Lighting.Brightness,
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient,
    FogEnd = Lighting.FogEnd,
    FogStart = Lighting.FogStart,
    ClockTime = Lighting.ClockTime,
    ExposureCompensation = Lighting.ExposureCompensation
}
_OrigWalkSpeed = nil
_OrigJumpPower = nil
_OrigJumpHeight = nil
_OrigUseJumpPower = nil

local function getBaseWalkSpeed(hum)
    local sp = nil
    pcall(function() sp = game:GetService("StarterPlayer") end)
    local spSpeed = (sp and sp.CharacterWalkSpeed and sp.CharacterWalkSpeed > 0) and sp.CharacterWalkSpeed or nil
    if hum and hum.WalkSpeed and hum.WalkSpeed > 0 and (not V or not V.SpeedEnabled) then
        return hum.WalkSpeed
    end
    return spSpeed or 16
end
_G.getBaseWalkSpeed = getBaseWalkSpeed

local function trackHumanoidSpeed(hum)
    if not hum then return end
    pcall(function()
        if not (V and V.SpeedEnabled) and hum.WalkSpeed and hum.WalkSpeed > 0 then
            _OrigWalkSpeed = hum.WalkSpeed
        end
    end)
    pcall(function()
        hum:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
            if not (V and V.SpeedEnabled) and not (V and V.Freecam) and not (V and V.Fly) then
                local ws = hum.WalkSpeed
                if ws and ws > 0 then
                    _OrigWalkSpeed = ws
                end
            end
        end)
    end)
end

pcall(function()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        _OrigWalkSpeed = getBaseWalkSpeed(hum)
        _OrigJumpPower = hum.JumpPower
        _OrigJumpHeight = hum.JumpHeight
        _OrigUseJumpPower = hum.UseJumpPower
        trackHumanoidSpeed(hum)
    end
end)

LocalPlayer.CharacterAdded:Connect(function(c)
    task.wait(0.2)
    pcall(function()
        local h = c:FindFirstChildOfClass("Humanoid")
        if h then
            if not V or not V.SpeedEnabled then
                _OrigWalkSpeed = getBaseWalkSpeed(h)
                _OrigJumpPower = h.JumpPower
                _OrigJumpHeight = h.JumpHeight
                _OrigUseJumpPower = h.UseJumpPower
            end
            trackHumanoidSpeed(h)
        end
    end)
end)
Camera = workspace.CurrentCamera
Lighting = game:GetService("Lighting")


local function isTeammate(player)
    if not player or not LocalPlayer then return false end
    if player.Team and LocalPlayer.Team and player.Team == LocalPlayer.Team then return true end
    if player.TeamColor and LocalPlayer.TeamColor and player.TeamColor == LocalPlayer.TeamColor then return true end
    return false
end
_G.isTeammate = isTeammate
isPlayerTeamMate = isTeammate

local function isPartVisible(part, origin)
    if not part then return false end
    local cam = workspace.CurrentCamera
    if not cam then return false end
    local originPos = origin or cam.CFrame.Position
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.FilterDescendantsInstances = { LocalPlayer.Character, cam }
    rayParams.IgnoreWater = true
    local dir = part.Position - originPos
    local result = workspace:Raycast(originPos, dir, rayParams)
    if not result then return true end
    if result.Instance and part.Parent and result.Instance:IsDescendantOf(part.Parent) then return true end
    if result.Instance and (result.Instance.CanCollide == false or result.Instance.Transparency >= 0.75) then
        return true
    end
    return false
end
_G.isPartVisible = isPartVisible
function isPlayerVisible(p)
    if not p or not p.Character then return false end
    local part = p.Character:FindFirstChild("Head") or p.Character:FindFirstChild("HumanoidRootPart")
    return part and isPartVisible(part) or false
end

function serverHop()
    task.spawn(function()
        pcall(function()
            local url = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=Asc&limit=100"
            local res = game:HttpGet(url)
            local data = HttpService:JSONDecode(res)
            for _, srv in ipairs(data.data) do
                if srv.playing < srv.maxPlayers and srv.id ~= game.JobId then
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, LocalPlayer)
                    return
                end
            end
            TeleportService:Teleport(game.PlaceId, LocalPlayer)
        end)
    end)
end

function rejoinServer()
    if #Players:GetPlayers() <= 1 then
        TeleportService:Teleport(game.PlaceId, LocalPlayer)
    else
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
    end
end

Pearl = {
    Version ="1.0",
    Open = true,
    TeleportPoints = {}
}

V = {}
C = { All = {} }
Cache = { Distances = {}, FPSBoost = {}, Lighting = nil, PostEffects = {} }
ConfigRegistry = {}


Keybinds = {
    Fly = Enum.KeyCode.Unknown,
    Noclip = Enum.KeyCode.Unknown,
    Invisible = Enum.KeyCode.Unknown,
    DesyncFly = Enum.KeyCode.Unknown,
    Speed = Enum.KeyCode.Unknown,
    Freecam = Enum.KeyCode.Unknown,
    Respawn = Enum.KeyCode.Unknown,
    Menu = Enum.KeyCode.Insert,
    ESP = Enum.KeyCode.Unknown,
    ViewMonster = Enum.KeyCode.Unknown,
    Fullbright = Enum.KeyCode.Unknown,
    NoFog = Enum.KeyCode.Unknown,
    AutoComplete = Enum.KeyCode.Unknown,
}

KeybindCallbacks = {}
KeybindButtons = {}
KeybindSystem = { Binding = false, BindingName = nil, BindingBtn = nil }

V.INVISIBILITY_POSITION = Vector3.new(0, 100000, 0)
V.FOV = 70
V.CustomFOV = false

DefaultConfig = {
    KeyboardLayout = "AZERTY",
    CurrentTheme = "Violet Void",
    Speed = 16, SpeedEnabled = false, SpeedMethod = "Humanoid", Jump = 50, JumpEnabled = false,
    WallClimb = false, AutoBhop = false, SuperJumpCharge = false, InfiniteStamina = false,
    Fly = false, FlySpeed = 150, DesyncFly = false, DesyncFlySpeed = 150,
    AntiRagdoll = false, Noclip = false, NoAnim = false, Invis = false, InfJump = false,
    InstInteract = false, InfRange = false,
    ViewMonster = false, MonsterBox = true, MonsterGlow = true, MonsterAlert = true, KeyDoorESP = false,
    ESP = false, ESPSelf = false, ESPTeamCheck = false, ESPBox = false, ESPFilled = false, ESPName = false, ESPDist = false,
    ESPSkeleton = false, ESPHealth = false, ESPPV = false, ESPWeapon = false, ESPDropped = false, ESPTracerOrigin = "Bottom",
    OffScreenArrows = false,
    FreecamTPTargetMode = "Ground", FreecamTPOnDisable = false, FreecamCharVisible = false,
    KeybindHUD = false, UITransparency = 3, AccentColor = "Blue", Streamproof = false,
    Fullbright = false, NoFog = false, AutoCompleteGame = false, FPSBoost = false,
    FOV = 70,
    AntiAFK = false, Notif = true, Watermark = true,
    BubblesEnabled = true, DimmerEnabled = true, DimmerOpacity = 80,
    XRay = false, XRayTransparency = 65, XRayKeepFloor = true, XRayHideDecals = true, XRayStyle = "Murs Propres"
}

function getCharacter()
    return LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
end
function getHumanoid()
    local char = getCharacter()
    return char:WaitForChild("Humanoid")
end
function getRoot()
    local char = getCharacter()
    return char:WaitForChild("HumanoidRootPart")
end
Players = game:GetService("Players")
RunService = game:GetService("RunService")
TweenService = game:GetService("TweenService")
UserInputService = game:GetService("UserInputService")

LocalPlayer = Players.LocalPlayer

local parent = getSafeGuiParent()

if getgenv().BloxFruitsUILoaded then
    for _, child in ipairs(parent:GetChildren()) do
        if child.Name == "BloxFruitsUI" or child.Name == "PearlUpdateUI" or child.Name == "PearlFreecamMenu" or child.Name == "PearlFreecamCrosshair" or child.Name == "PearlTacticalRadar" or child.Name == "PearlDangerWarning" or child.Name == "PearlMonsterESP" or child.Name == "PearlKeyDoorESP" or child.Name == "PearlMonsterWarningGui" then
            child:Destroy()
        end
    end
    if _G.cleanupCloneInvis then pcall(_G.cleanupCloneInvis) end
    if _G.cleanupGhostDesync then pcall(_G.cleanupGhostDesync) end
    if _G.cleanupMonsterESP then pcall(_G.cleanupMonsterESP) end
    if _G.cleanupKeyDoorESP then pcall(_G.cleanupKeyDoorESP) end
    if _G.cleanupNoFog then pcall(_G.cleanupNoFog) end
    if _G.cleanupFullbright then pcall(_G.cleanupFullbright) end
    if _G.stopAutoCompleteJolly then pcall(_G.stopAutoCompleteJolly) end
    if V then
        if C and C.All then
            for _, conn in ipairs(C.All) do
                pcall(function() conn:Disconnect() end)
            end
            C.All = {}
        end
        if V.FreecamConn then V.FreecamConn:Disconnect() V.FreecamConn = nil end
        if V.FreecamInputConn then V.FreecamInputConn:Disconnect() V.FreecamInputConn = nil end
        if V.FreecamMenuConn then V.FreecamMenuConn:Disconnect() V.FreecamMenuConn = nil end
        if V.FreecamTeleportConn then V.FreecamTeleportConn:Disconnect() V.FreecamTeleportConn = nil end
        if V.UnifiedInputConn then V.UnifiedInputConn:Disconnect() V.UnifiedInputConn = nil end
        if V.ToggleKeyConn then V.ToggleKeyConn:Disconnect() V.ToggleKeyConn = nil end
        if V.RailHWheelConn then V.RailHWheelConn:Disconnect() V.RailHWheelConn = nil end
        if V.RailHHeartbeatConn then V.RailHHeartbeatConn:Disconnect() V.RailHHeartbeatConn = nil end
        if V.InspectorClickConn then V.InspectorClickConn:Disconnect() V.InspectorClickConn = nil end
        if V.RailFollowConn then V.RailFollowConn:Disconnect() V.RailFollowConn = nil end
        V.RailAttached = nil
        if V.HitboxConn then V.HitboxConn:Disconnect() V.HitboxConn = nil end
        if V.BhopConn then V.BhopConn:Disconnect() V.BhopConn = nil end
        if xrayConn then xrayConn:Disconnect() xrayConn = nil end
        if restoreXRay then
            pcall(restoreXRay)
        else
            if origXRayTransparencies then
                for part, orig in pairs(origXRayTransparencies) do
                    if part and part.Parent then pcall(function() part.Transparency = orig end) end
                end
                origXRayTransparencies = {}
            end
            if origMaterials then
                for part, mat in pairs(origMaterials) do
                    if part and part.Parent then pcall(function() part.Material = mat end) end
                end
                origMaterials = {}
            end
            if origDecalTransparencies then
                for dec, orig in pairs(origDecalTransparencies) do
                    if dec and dec.Parent then pcall(function() dec.Transparency = orig end) end
                end
                origDecalTransparencies = {}
            end
        end
        V.Freecam = false
    end
end
getgenv().BloxFruitsUILoaded = true

theme = setmetatable({
    text = Color3.fromRGB(235, 235, 242),
    sub = Color3.fromRGB(130, 134, 152),
    textDim = Color3.fromRGB(130, 134, 152),
    panel = Color3.fromRGB(14, 15, 22),
    panel2 = Color3.fromRGB(18, 19, 28),
    card = Color3.fromRGB(23, 24, 35),
    cardHover = Color3.fromRGB(31, 33, 47),
    border = Color3.fromRGB(44, 46, 62),
    accent = Color3.fromRGB(145, 120, 255),
    accent2 = Color3.fromRGB(90, 160, 255),
    danger = Color3.fromRGB(220, 60, 60),
}, {
    __index = function(tbl, key)
        if key == "textDim" then return Color3.fromRGB(130, 134, 152) end
        return Color3.fromRGB(200, 200, 200)
    end
})

ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PearlUpdateUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 9999
ScreenGui.Parent = parent

function makeCorner(gui, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = gui
    return corner
end

function makeStroke(gui, color, thickness, transparency)
    local stroke = Instance.new("UIStroke")
    stroke.Color = color or theme.border
    stroke.Thickness = thickness or 1
    stroke.Transparency = transparency or 0
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Parent = gui
    return stroke
end

function makeGradient(gui, from, to, rotation)
    local gradient = Instance.new("UIGradient")
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, from),
        ColorSequenceKeypoint.new(1, to),
    })
    gradient.Rotation = rotation or 90
    gradient.Parent = gui
    return gradient
end


BackgroundDimmer = Instance.new("Frame")
BackgroundDimmer.Name = "BackgroundDimmer"
BackgroundDimmer.Size = UDim2.new(1, 0, 1, 0)
BackgroundDimmer.Position = UDim2.new(0, 0, 0, 0)
BackgroundDimmer.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
BackgroundDimmer.BackgroundTransparency = 1
BackgroundDimmer.BorderSizePixel = 0
BackgroundDimmer.ZIndex = 1
BackgroundDimmer.Active = false
BackgroundDimmer.Visible = false
BackgroundDimmer.Parent = ScreenGui

BubblesContainer = Instance.new("Frame")
BubblesContainer.Name = "BubblesContainer"
BubblesContainer.Size = UDim2.new(1, 0, 1, 0)
BubblesContainer.Position = UDim2.new(0, 0, 0, 0)
BubblesContainer.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
BubblesContainer.BackgroundTransparency = 1
BubblesContainer.ClipsDescendants = true
BubblesContainer.ZIndex = 2
BubblesContainer.Active = false
BubblesContainer.Parent = ScreenGui

bubbles = {}
numBubbles = 60

for i = 1, numBubbles do
    local b = Instance.new("Frame")
    local size = math.random(7, 30)
    b.Size = UDim2.new(0, size, 0, size)
    local randCol = math.random()
    if randCol > 0.65 then
        b.BackgroundColor3 = theme.accent
    elseif randCol > 0.35 then
        b.BackgroundColor3 = Color3.fromRGB(175, 145, 255)
    else
        b.BackgroundColor3 = Color3.fromRGB(125, 95, 245)
    end
    b.BackgroundTransparency = math.random(55, 80) / 100
    b.BorderSizePixel = 0
    b.ZIndex = 2
    b.Parent = BubblesContainer
    makeCorner(b, 50)

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(255, 255, 255)
    stroke.Transparency = math.random(70, 90) / 100
    stroke.Thickness = 1
    stroke.Parent = b

    local bubbleData = {
        frame = b,
        x = math.random(),
        y = math.random(),
        speed = math.random(30, 95) / 1000,
        swaySpeed = math.random(10, 28) / 10,
        swayAmp = math.random(6, 22) / 1000,
        offset = math.random() * math.pi * 2
    }
    b.Position = UDim2.new(bubbleData.x, 0, bubbleData.y, 0)
    table.insert(bubbles, bubbleData)
end

menuSound = nil

function playClick()
    pcall(function()
        if not menuSound or not menuSound.Parent then
            menuSound = Instance.new("Sound")
            menuSound.SoundId = "rbxassetid://12222010"
            menuSound.Volume = 0.18
            menuSound.PlaybackSpeed = 0.9
            menuSound.Parent = game:GetService("SoundService")
        end
        menuSound:Play()
    end)
end


local Colors = {
	Background = Color3.fromRGB(15, 15, 18),
	Card = Color3.fromRGB(20, 20, 24),
	CardSub = Color3.fromRGB(26, 26, 32),
	Border = Color3.fromRGB(34, 34, 40),
	BorderActive = Color3.fromRGB(65, 65, 78),
	Accent = Color3.fromRGB(146, 112, 255),
	AccentDark = Color3.fromRGB(44, 34, 76),
	AccentLight = Color3.fromRGB(175, 145, 255),
	Text = Color3.fromRGB(242, 242, 246),
	TextDim = Color3.fromRGB(142, 142, 155),
	TextMuted = Color3.fromRGB(86, 86, 98),
	Success = Color3.fromRGB(115, 235, 145),
	Warning = Color3.fromRGB(245, 185, 85),
	Error = Color3.fromRGB(245, 95, 95),
	Info = Color3.fromRGB(110, 185, 255)
}

local CategoryIcons = {
	Me = "rbxassetid://7743875962",
	Visuel = "rbxassetid://7733774602",
	["3xploit"] = "rbxassetid://7733765307",
	Settings = "rbxassetid://7734053495",
}

local function CreateTween(instance, properties, duration, style, direction)
	local info = TweenInfo.new(
		duration or 0.25,
		style or Enum.EasingStyle.Quart,
		direction or Enum.EasingDirection.Out
	)
	local tween = TweenService:Create(instance, info, properties)
	tween:Play()
	return tween
end

Watermark = Instance.new("Frame")
Watermark.Name = "Watermark"
Watermark.Size = UDim2.new(0, 0, 0, 26)
Watermark.Position = UDim2.new(0, 18, 0, 18)
Watermark.BackgroundColor3 = Colors.Background
Watermark.BorderSizePixel = 0
Watermark.AutomaticSize = Enum.AutomaticSize.X
Watermark.Active = true
Watermark.ZIndex = 100
Watermark.Parent = ScreenGui

local WmCorner = Instance.new("UICorner")
WmCorner.CornerRadius = UDim.new(0, 6)
WmCorner.Parent = Watermark

local WmStroke = Instance.new("UIStroke")
WmStroke.Color = Colors.Border
WmStroke.Thickness = 1
WmStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
WmStroke.Parent = Watermark

local wmBar = Instance.new("Frame")
wmBar.Name = "AccentBar"
wmBar.Size = UDim2.new(0, 3, 0, 16)
wmBar.Position = UDim2.new(0, 4, 0.5, -8)
wmBar.BackgroundColor3 = Colors.Accent
wmBar.BorderSizePixel = 0
wmBar.ZIndex = 101
wmBar.Parent = Watermark

local WmBarCorner = Instance.new("UICorner")
WmBarCorner.CornerRadius = UDim.new(0, 2)
WmBarCorner.Parent = wmBar

local WatermarkText = Instance.new("TextLabel")
WatermarkText.Name = "WatermarkText"
WatermarkText.Size = UDim2.new(0, 0, 1, 0)
WatermarkText.Position = UDim2.new(0, 13, 0, 0)
WatermarkText.BackgroundTransparency = 1
WatermarkText.AutomaticSize = Enum.AutomaticSize.X
WatermarkText.Text = "Pearl HUB | " .. (LocalPlayer and LocalPlayer.Name or "user") .. " | 60 FPS"
WatermarkText.TextColor3 = Colors.Text
WatermarkText.TextSize = 12
WatermarkText.Font = Enum.Font.GothamMedium
WatermarkText.TextXAlignment = Enum.TextXAlignment.Left
WatermarkText.ZIndex = 101
WatermarkText.Parent = Watermark

local WmPadding = Instance.new("UIPadding")
WmPadding.PaddingTop = UDim.new(0, 0)
WmPadding.PaddingBottom = UDim.new(0, 0)
WmPadding.PaddingLeft = UDim.new(0, 6)
WmPadding.PaddingRight = UDim.new(0, 12)
WmPadding.Parent = Watermark

-- Petit menu d'affichage des joueurs connectes dans le serveur
local WatermarkPlayerCard = Instance.new("Frame")
WatermarkPlayerCard.Name = "WatermarkPlayerCard"
WatermarkPlayerCard.Size = UDim2.new(0, 0, 0, 24)
WatermarkPlayerCard.Position = UDim2.new(0, 0, 1, 6)
WatermarkPlayerCard.BackgroundColor3 = Colors.Background
WatermarkPlayerCard.BorderSizePixel = 0
WatermarkPlayerCard.AutomaticSize = Enum.AutomaticSize.X
WatermarkPlayerCard.ZIndex = 100
WatermarkPlayerCard.Parent = Watermark

local WmPlayerCorner = Instance.new("UICorner")
WmPlayerCorner.CornerRadius = UDim.new(0, 6)
WmPlayerCorner.Parent = WatermarkPlayerCard

local WmPlayerStroke = Instance.new("UIStroke")
WmPlayerStroke.Color = Colors.Border
WmPlayerStroke.Thickness = 1
WmPlayerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
WmPlayerStroke.Parent = WatermarkPlayerCard

local WmPlayerBar = Instance.new("Frame")
WmPlayerBar.Name = "AccentBar"
WmPlayerBar.Size = UDim2.new(0, 3, 0, 14)
WmPlayerBar.Position = UDim2.new(0, 4, 0.5, -7)
WmPlayerBar.BackgroundColor3 = Colors.Accent
WmPlayerBar.BorderSizePixel = 0
WmPlayerBar.ZIndex = 101
WmPlayerBar.Parent = WatermarkPlayerCard

local WmPlayerBarCorner = Instance.new("UICorner")
WmPlayerBarCorner.CornerRadius = UDim.new(0, 2)
WmPlayerBarCorner.Parent = WmPlayerBar

local PlayerIcon = Instance.new("ImageLabel")
PlayerIcon.Name = "PlayerIcon"
PlayerIcon.Size = UDim2.new(0, 13, 0, 13)
PlayerIcon.Position = UDim2.new(0, 12, 0.5, -6.5)
PlayerIcon.BackgroundTransparency = 1
PlayerIcon.Image = "rbxassetid://7743876054"
PlayerIcon.ImageColor3 = Colors.Accent
PlayerIcon.ZIndex = 101
PlayerIcon.Parent = WatermarkPlayerCard

local PlayerCountText = Instance.new("TextLabel")
PlayerCountText.Name = "PlayerCountText"
PlayerCountText.Size = UDim2.new(0, 0, 1, 0)
PlayerCountText.Position = UDim2.new(0, 29, 0, 0)
PlayerCountText.BackgroundTransparency = 1
PlayerCountText.AutomaticSize = Enum.AutomaticSize.X
PlayerCountText.Text = "0 / 0 joueurs"
PlayerCountText.TextColor3 = Colors.Text
PlayerCountText.TextSize = 11.5
PlayerCountText.Font = Enum.Font.GothamMedium
PlayerCountText.TextXAlignment = Enum.TextXAlignment.Left
PlayerCountText.ZIndex = 101
PlayerCountText.Parent = WatermarkPlayerCard

local WmPlayerPadding = Instance.new("UIPadding")
WmPlayerPadding.PaddingTop = UDim.new(0, 0)
WmPlayerPadding.PaddingBottom = UDim.new(0, 0)
WmPlayerPadding.PaddingLeft = UDim.new(0, 6)
WmPlayerPadding.PaddingRight = UDim.new(0, 12)
WmPlayerPadding.Parent = WatermarkPlayerCard

local function updateWatermarkPlayerCount()
	pcall(function()
		local count = #Players:GetPlayers()
		local maxP = Players.MaxPlayers
		if maxP and maxP > 0 then
			PlayerCountText.Text = tostring(count) .. " / " .. tostring(maxP) .. " joueurs"
		else
			PlayerCountText.Text = tostring(count) .. " joueurs"
		end
	end)
end
updateWatermarkPlayerCount()
Players.PlayerAdded:Connect(function()
	task.wait(0.2)
	updateWatermarkPlayerCount()
end)
Players.PlayerRemoving:Connect(function()
	task.defer(updateWatermarkPlayerCount)
end)

local wmDragging = false
local wmDragStart, wmStartPos

local function startWmDrag(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		wmDragging = true
		wmDragStart = input.Position
		wmStartPos = Watermark.Position

		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				wmDragging = false
			end
		end)
	end
end

Watermark.InputBegan:Connect(startWmDrag)
if WatermarkPlayerCard then
	WatermarkPlayerCard.Active = true
	WatermarkPlayerCard.InputBegan:Connect(startWmDrag)
end

UserInputService.InputChanged:Connect(function(input)
	if wmDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - wmDragStart
		Watermark.Position = UDim2.new(
			wmStartPos.X.Scale,
			wmStartPos.X.Offset + delta.X,
			wmStartPos.Y.Scale,
			wmStartPos.Y.Offset + delta.Y
		)
	end
end)

local lastFpsTime = tick()
local fpsFrames = 0
RunService.RenderStepped:Connect(function()
	fpsFrames = fpsFrames + 1
	local now = tick()
	if now - lastFpsTime >= 0.25 then
		local curFps = math.floor(fpsFrames / (now - lastFpsTime))
		WatermarkText.Text = "Pearl HUB | " .. (LocalPlayer and LocalPlayer.Name or "user") .. " | " .. curFps .. " FPS"
		if updateWatermarkPlayerCount then updateWatermarkPlayerCount() end
		fpsFrames = 0
		lastFpsTime = now
	end
end)

NotificationContainer = Instance.new("Frame")
NotificationContainer.Name = "PearlNotificationContainer"
NotificationContainer.Size = UDim2.new(0, 320, 1, -40)
NotificationContainer.Position = UDim2.new(1, -336, 0, 20)
NotificationContainer.BackgroundTransparency = 1
NotificationContainer.BorderSizePixel = 0
NotificationContainer.ZIndex = 500
NotificationContainer.ClipsDescendants = false
NotificationContainer.Parent = ScreenGui

local NotificationLayout = Instance.new("UIListLayout")
NotificationLayout.SortOrder = Enum.SortOrder.LayoutOrder
NotificationLayout.Padding = UDim.new(0, 8)
NotificationLayout.VerticalAlignment = Enum.VerticalAlignment.Top
NotificationLayout.Parent = NotificationContainer

local lastNotifyKey = nil
local lastNotifyTime = 0
local activeNotifCards = {}

function notify(title, text, color)
	if V and V.Notif == false then return end
	title = tostring(title or "Pearl Hub"):gsub("<[^>]->", "")
	text = tostring(text or ""):gsub("<[^>]->", "")

	local key = title .. "|" .. text
	local now = os.clock()
	if key == lastNotifyKey and (now - lastNotifyTime) < 1.0 then
		return
	end
	lastNotifyKey = key
	lastNotifyTime = now

	local notifColor = color or (theme and theme.accent) or Color3.fromRGB(145, 120, 255)

	-- Cap maximum active notifications on screen to 5
	if #activeNotifCards >= 5 then
		local oldest = table.remove(activeNotifCards, 1)
		if oldest and oldest.dismiss then
			pcall(oldest.dismiss)
		end
	end

	local textLen = string.len(text)
	local cardHeight = textLen > 48 and 72 or 62

	local Card = Instance.new("Frame")
	Card.Name = "PearlNotifCard"
	Card.Size = UDim2.new(1, 0, 0, cardHeight)
	Card.Position = UDim2.new(0, 120, 0, 0)
	Card.BackgroundColor3 = Color3.fromRGB(17, 18, 26)
	Card.BorderSizePixel = 0
	Card.ClipsDescendants = true
	Card.BackgroundTransparency = 1
	Card.ZIndex = 501

	local CardScale = Instance.new("UIScale")
	CardScale.Scale = 0.8
	CardScale.Parent = Card

	local UICorner = Instance.new("UICorner")
	UICorner.CornerRadius = UDim.new(0, 10)
	UICorner.Parent = Card

	local UIStroke = Instance.new("UIStroke")
	UIStroke.Color = notifColor
	UIStroke.Thickness = 1.2
	UIStroke.Transparency = 1
	UIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	UIStroke.Parent = Card

	local CardGrad = Instance.new("UIGradient")
	CardGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(26, 27, 40)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 15, 22))
	})
	CardGrad.Rotation = 45
	CardGrad.Parent = Card

	-- Left Glowing Accent Pill
	local LeftPill = Instance.new("Frame")
	LeftPill.Name = "LeftPill"
	LeftPill.Size = UDim2.new(0, 3.5, 0.65, 0)
	LeftPill.Position = UDim2.new(0, 5, 0.5, 0)
	LeftPill.AnchorPoint = Vector2.new(0, 0.5)
	LeftPill.BackgroundColor3 = notifColor
	LeftPill.BorderSizePixel = 0
	LeftPill.BackgroundTransparency = 1
	LeftPill.ZIndex = 502
	LeftPill.Parent = Card
	local pillCorner = Instance.new("UICorner")
	pillCorner.CornerRadius = UDim.new(1, 0)
	pillCorner.Parent = LeftPill

	-- Icon Container
	local IconBox = Instance.new("Frame")
	IconBox.Name = "IconBox"
	IconBox.Size = UDim2.new(0, 34, 0, 34)
	IconBox.Position = UDim2.new(0, 15, 0.5, 0)
	IconBox.AnchorPoint = Vector2.new(0, 0.5)
	IconBox.BackgroundColor3 = Color3.fromRGB(24, 25, 36)
	IconBox.BorderSizePixel = 0
	IconBox.BackgroundTransparency = 1
	IconBox.ZIndex = 502
	IconBox.Parent = Card
	local ibCorner = Instance.new("UICorner")
	ibCorner.CornerRadius = UDim.new(0, 8)
	ibCorner.Parent = IconBox
	local ibStroke = Instance.new("UIStroke")
	ibStroke.Color = Color3.fromRGB(48, 50, 70)
	ibStroke.Thickness = 1
	ibStroke.Transparency = 1
	ibStroke.Parent = IconBox

	-- Category icon selector matching left navigation rail
	local iconId = nil
	if CategoryIcons and CategoryIcons[title] then
		iconId = CategoryIcons[title]
	else
		local lContext = string.lower(title .. " " .. text)
		if CategoryIcons then
			for catName, catIcon in pairs(CategoryIcons) do
				if string.find(lContext, string.lower(catName)) then
					iconId = catIcon
					break
				end
			end
		end
	end
	if not iconId then
		local lC = string.lower(title .. " " .. text)
		if string.find(lC, "3xploit") or string.find(lC, "bright") or string.find(lC, "fog") or string.find(lC, "clé") or string.find(lC, "porte") or string.find(lC, "complete") then
			iconId = CategoryIcons and CategoryIcons["3xploit"] or "rbxassetid://7733765307"
		elseif string.find(lC, "esp") or string.find(lC, "visuel") or string.find(lC, "monster") or string.find(lC, "monstre") or string.find(lC, "jolly") or string.find(lC, "x-ray") then
			iconId = CategoryIcons and CategoryIcons.Visuel or "rbxassetid://7733774602"
		elseif string.find(lC, "keybind") or string.find(lC, "setting") then
			iconId = CategoryIcons and CategoryIcons.Settings or "rbxassetid://7734053495"
		else
			iconId = (CategoryIcons and CategoryIcons.Me) or "rbxassetid://7743875962"
		end
	end

	local Icon = Instance.new("ImageLabel")
	Icon.Name = "Icon"
	Icon.Size = UDim2.new(0, 18, 0, 18)
	Icon.Position = UDim2.new(0.5, 0, 0.5, 0)
	Icon.AnchorPoint = Vector2.new(0.5, 0.5)
	Icon.BackgroundTransparency = 1
	Icon.Image = iconId
	Icon.ImageColor3 = notifColor
	Icon.ImageTransparency = 1
	Icon.ZIndex = 503
	Icon.Parent = IconBox

	-- Title Label
	local TitleLabel = Instance.new("TextLabel")
	TitleLabel.Name = "TitleLabel"
	TitleLabel.Size = UDim2.new(1, -95, 0, 18)
	TitleLabel.Position = UDim2.new(0, 58, 0, 10)
	TitleLabel.BackgroundTransparency = 1
	TitleLabel.Font = Enum.Font.GothamBold
	TitleLabel.Text = string.upper(title)
	TitleLabel.TextColor3 = notifColor
	TitleLabel.TextSize = 12
	TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	TitleLabel.TextTruncate = Enum.TextTruncate.AtEnd
	TitleLabel.TextTransparency = 1
	TitleLabel.ZIndex = 502
	TitleLabel.Parent = Card

	-- Message Label
	local MessageLabel = Instance.new("TextLabel")
	MessageLabel.Name = "MessageLabel"
	MessageLabel.Size = UDim2.new(1, -90, 0, cardHeight > 64 and 34 or 22)
	MessageLabel.Position = UDim2.new(0, 58, 0, 28)
	MessageLabel.BackgroundTransparency = 1
	MessageLabel.Font = Enum.Font.GothamMedium
	MessageLabel.Text = text
	MessageLabel.TextColor3 = Color3.fromRGB(230, 230, 240)
	MessageLabel.TextSize = 11
	MessageLabel.TextXAlignment = Enum.TextXAlignment.Left
	MessageLabel.TextYAlignment = Enum.TextYAlignment.Top
	MessageLabel.TextWrapped = true
	MessageLabel.TextTransparency = 1
	MessageLabel.ZIndex = 502
	MessageLabel.Parent = Card

	-- Close Button
	local CloseBtn = Instance.new("TextButton")
	CloseBtn.Name = "CloseBtn"
	CloseBtn.Size = UDim2.new(0, 20, 0, 20)
	CloseBtn.Position = UDim2.new(1, -26, 0, 7)
	CloseBtn.BackgroundTransparency = 1
	CloseBtn.Text = "X"
	CloseBtn.TextColor3 = Color3.fromRGB(130, 134, 152)
	CloseBtn.Font = Enum.Font.GothamBold
	CloseBtn.TextSize = 11
	CloseBtn.TextTransparency = 1
	CloseBtn.ZIndex = 504
	CloseBtn.Parent = Card

	-- Progress Bar
	local ProgressBarBg = Instance.new("Frame")
	ProgressBarBg.Name = "ProgressBarBg"
	ProgressBarBg.Size = UDim2.new(1, -24, 0, 2)
	ProgressBarBg.Position = UDim2.new(0, 12, 1, -4)
	ProgressBarBg.BackgroundColor3 = Color3.fromRGB(28, 30, 42)
	ProgressBarBg.BorderSizePixel = 0
	ProgressBarBg.BackgroundTransparency = 1
	ProgressBarBg.ZIndex = 502
	ProgressBarBg.Parent = Card
	local pbCorner = Instance.new("UICorner")
	pbCorner.CornerRadius = UDim.new(1, 0)
	pbCorner.Parent = ProgressBarBg

	local ProgressBar = Instance.new("Frame")
	ProgressBar.Name = "ProgressBar"
	ProgressBar.Size = UDim2.new(1, 0, 1, 0)
	ProgressBar.BackgroundColor3 = notifColor
	ProgressBar.BorderSizePixel = 0
	ProgressBar.ZIndex = 503
	ProgressBar.Parent = ProgressBarBg
	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(1, 0)
	fillCorner.Parent = ProgressBar

	local BarGrad = Instance.new("UIGradient")
	BarGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, notifColor),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(90, 160, 255))
	})
	BarGrad.Parent = ProgressBar

	Card.Parent = NotificationContainer

	local notifEntry = {card = Card, dismissed = false}
	table.insert(activeNotifCards, notifEntry)

	-- Audio Feedback
	pcall(function()
		local sound = Instance.new("Sound")
		sound.SoundId = "rbxassetid://6895079853"
		sound.Volume = 0.35
		sound.Parent = game:GetService("SoundService")
		sound:Play()
		game:GetService("Debris"):AddItem(sound, 1.5)
	end)

	-- Entrance Animation (Fluid Slide & Bouncy Pop)
	local enterDuration = 0.38
	CreateTween(Card, {Position = UDim2.new(0, 0, 0, 0), BackgroundTransparency = 0.04}, enterDuration, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	CreateTween(CardScale, {Scale = 1}, enterDuration, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	CreateTween(UIStroke, {Transparency = 0.45}, enterDuration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	CreateTween(LeftPill, {BackgroundTransparency = 0}, 0.25)
	CreateTween(IconBox, {BackgroundTransparency = 0}, 0.25)
	CreateTween(ibStroke, {Transparency = 0.4}, 0.25)
	CreateTween(Icon, {ImageTransparency = 0}, 0.25)
	CreateTween(TitleLabel, {TextTransparency = 0}, 0.25)
	CreateTween(MessageLabel, {TextTransparency = 0}, 0.25)
	CreateTween(CloseBtn, {TextTransparency = 0.4}, 0.25)
	CreateTween(ProgressBarBg, {BackgroundTransparency = 0.5}, 0.25)

	-- Progress bar timer shrink
	CreateTween(ProgressBar, {Size = UDim2.new(0, 0, 1, 0)}, 3.2, Enum.EasingStyle.Linear)

	local isHovered = false
	local function dismissNotif()
		if notifEntry.dismissed then return end
		notifEntry.dismissed = true

		-- Remove from active list
		for idx, entry in ipairs(activeNotifCards) do
			if entry == notifEntry then
				table.remove(activeNotifCards, idx)
				break
			end
		end

		local exitDuration = 0.28
		local exitTween = CreateTween(Card, {
			Position = UDim2.new(0, 120, 0, 0),
			BackgroundTransparency = 1
		}, exitDuration, Enum.EasingStyle.Quart, Enum.EasingDirection.In)

		CreateTween(CardScale, {Scale = 0.8}, exitDuration, Enum.EasingStyle.Back, Enum.EasingDirection.In)
		CreateTween(UIStroke, {Transparency = 1}, 0.2)
		CreateTween(LeftPill, {BackgroundTransparency = 1}, 0.2)
		CreateTween(IconBox, {BackgroundTransparency = 1}, 0.2)
		CreateTween(ibStroke, {Transparency = 1}, 0.2)
		CreateTween(Icon, {ImageTransparency = 1}, 0.2)
		CreateTween(TitleLabel, {TextTransparency = 1}, 0.2)
		CreateTween(MessageLabel, {TextTransparency = 1}, 0.2)
		CreateTween(CloseBtn, {TextTransparency = 1}, 0.2)
		CreateTween(ProgressBarBg, {BackgroundTransparency = 1}, 0.2)

		exitTween.Completed:Connect(function()
			-- Smooth vertical collapse so cards below glide up
			local collapseTween = CreateTween(Card, {Size = UDim2.new(1, 0, 0, 0)}, 0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
			collapseTween.Completed:Connect(function()
				Card:Destroy()
			end)
		end)
	end
	notifEntry.dismiss = dismissNotif

	-- Interactivity (Hover Effect)
	Card.MouseEnter:Connect(function()
		isHovered = true
		CreateTween(UIStroke, {Transparency = 0.1, Color = Color3.fromRGB(175, 145, 255)}, 0.15)
		CreateTween(Card, {BackgroundColor3 = Color3.fromRGB(25, 26, 38)}, 0.15)
		CreateTween(CloseBtn, {TextTransparency = 0}, 0.15)
	end)
	Card.MouseLeave:Connect(function()
		isHovered = false
		CreateTween(UIStroke, {Transparency = 0.45, Color = notifColor}, 0.2)
		CreateTween(Card, {BackgroundColor3 = Color3.fromRGB(17, 18, 26)}, 0.2)
		CreateTween(CloseBtn, {TextTransparency = 0.4}, 0.2)
	end)

	CloseBtn.MouseEnter:Connect(function()
		CreateTween(CloseBtn, {TextColor3 = Color3.fromRGB(255, 80, 80)}, 0.15)
	end)
	CloseBtn.MouseLeave:Connect(function()
		CreateTween(CloseBtn, {TextColor3 = Color3.fromRGB(130, 134, 152)}, 0.15)
	end)
	CloseBtn.MouseButton1Click:Connect(dismissNotif)

	-- Auto dismiss after 3.2s (pauses if mouse is hovering)
	task.delay(3.2, function()
		while isHovered and not notifEntry.dismissed do
			task.wait(0.25)
		end
		if not notifEntry.dismissed then
			dismissNotif()
		end
	end)
end
_G.notify = notify
_G.PearlNotify = notify

defaultWindowSize = UDim2.new(0, 800, 0, 540)
defaultWindowPos = UDim2.new(0.5, -400, 0.5, -270)
savedWindowPos = defaultWindowPos
savedWindowSize = defaultWindowSize

Panel = Instance.new("Frame")
Panel.Name = "PearlMasterPanel"
Panel.Size = defaultWindowSize
Panel.Position = defaultWindowPos
Panel.BackgroundTransparency = 1
Panel.BorderSizePixel = 0
Panel.Visible = true
Panel.Active = true
Panel.ZIndex = 5
Panel.Parent = ScreenGui

PanelScale = Instance.new("UIScale")
PanelScale.Scale = 1
PanelScale.Parent = Panel

BloxFruitsPanel = Panel

Sidebar = Instance.new("Frame")
Sidebar.Name = "Sidebar"
Sidebar.Size = UDim2.new(0, 68, 1, 0)
Sidebar.Position = UDim2.new(0, 0, 0, 0)
Sidebar.BackgroundColor3 = Colors.Background
Sidebar.BorderSizePixel = 0
Sidebar.ZIndex = 6
Sidebar.Parent = Panel

local SidebarCorner = Instance.new("UICorner")
SidebarCorner.CornerRadius = UDim.new(0, 14)
SidebarCorner.Parent = Sidebar

local SidebarStroke = Instance.new("UIStroke")
SidebarStroke.Color = Colors.Border
SidebarStroke.Thickness = 1
SidebarStroke.Parent = Sidebar

local LogoContainer = Instance.new("Frame")
LogoContainer.Name = "LogoContainer"
LogoContainer.Size = UDim2.new(0, 44, 0, 44)
LogoContainer.Position = UDim2.new(0.5, -22, 0, 14)
LogoContainer.BackgroundColor3 = Colors.Card
LogoContainer.BorderSizePixel = 0
LogoContainer.ZIndex = 7
LogoContainer.Parent = Sidebar

local LogoCorner = Instance.new("UICorner")
LogoCorner.CornerRadius = UDim.new(0, 10)
LogoCorner.Parent = LogoContainer

local LogoStroke = Instance.new("UIStroke")
LogoStroke.Color = Colors.Border
LogoStroke.Thickness = 1
LogoStroke.Parent = LogoContainer

local LogoImg = Instance.new("ImageLabel")
LogoImg.Name = "LogoImage"
LogoImg.Size = UDim2.new(1, -6, 1, -6)
LogoImg.Position = UDim2.new(0.5, 0, 0.5, 0)
LogoImg.AnchorPoint = Vector2.new(0.5, 0.5)
LogoImg.BackgroundTransparency = 1
LogoImg.ScaleType = Enum.ScaleType.Fit
LogoImg.ZIndex = 8
LogoImg.Parent = LogoContainer

local LogoUrl = "https://i.ibb.co/9HT9Yt3X/logo.png"

task.spawn(function()
	local loaded = false
	pcall(function()
		local req = (syn and syn.request) or (http and http.request) or http_request or request
		if req and writefile and getcustomasset then
			local fileName = "pearl_logo.png"
			if not (isfile and isfile(fileName)) then
				local res = req({Url = LogoUrl, Method = "GET"})
				if res and res.Body then
					writefile(fileName, res.Body)
				end
			end
			if isfile and isfile(fileName) then
				LogoImg.Image = getcustomasset(fileName)
				loaded = true
			end
		end
	end)
	if not loaded then
		LogoImg.Image = LogoUrl
	end
end)

local NavScroll = Instance.new("ScrollingFrame")
NavScroll.Name = "NavScroll"
NavScroll.Size = UDim2.new(1, 0, 1, -78)
NavScroll.Position = UDim2.new(0, 0, 0, 68)
NavScroll.BackgroundTransparency = 1
NavScroll.BorderSizePixel = 0
NavScroll.ScrollBarThickness = 2
NavScroll.ScrollBarImageColor3 = Colors.BorderActive
NavScroll.ScrollBarImageTransparency = 0.8
NavScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
NavScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
NavScroll.ZIndex = 7
NavScroll.Parent = Sidebar

local NavLayout = Instance.new("UIListLayout")
NavLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
NavLayout.SortOrder = Enum.SortOrder.LayoutOrder
NavLayout.Padding = UDim.new(0, 6)
NavLayout.Parent = NavScroll

ContentPanel = Instance.new("Frame")
ContentPanel.Name = "ContentPanel"
ContentPanel.Size = UDim2.new(1, -82, 1, 0)
ContentPanel.Position = UDim2.new(0, 82, 0, 0)
ContentPanel.BackgroundTransparency = 1
ContentPanel.ZIndex = 6
ContentPanel.Parent = Panel

TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 52)
TopBar.Position = UDim2.new(0, 0, 0, 0)
TopBar.BackgroundColor3 = Colors.Background
TopBar.BorderSizePixel = 0
TopBar.ZIndex = 7
TopBar.Parent = ContentPanel

local TopBarCorner = Instance.new("UICorner")
TopBarCorner.CornerRadius = UDim.new(0, 14)
TopBarCorner.Parent = TopBar

local TopBarStroke = Instance.new("UIStroke")
TopBarStroke.Color = Colors.Border
TopBarStroke.Thickness = 1
TopBarStroke.Parent = TopBar

PanelHeader = TopBar

PanelTitle = Instance.new("TextLabel")
PanelTitle.Name = "PanelTitle"
PanelTitle.Size = UDim2.new(0, 220, 1, 0)
PanelTitle.Position = UDim2.new(0, 22, 0, 0)
PanelTitle.BackgroundTransparency = 1
PanelTitle.Font = Enum.Font.GothamBold
PanelTitle.Text = "Me"
PanelTitle.TextColor3 = Colors.Text
PanelTitle.TextSize = 17
PanelTitle.TextXAlignment = Enum.TextXAlignment.Left
PanelTitle.ZIndex = 8
PanelTitle.Parent = TopBar

_G.NebulaHealth = _G.NebulaHealth or {
    failedOptions = {}
}

function _G.reportOptionResult(name, success, err)
    if not name then return end
    local cleanName = tostring(name):gsub("<[^>]->", "")
    if not success then
        _G.NebulaHealth.failedOptions[cleanName] = tostring(err or "Erreur")
    else
        _G.NebulaHealth.failedOptions[cleanName] = nil
    end
    if _G.updateNebulaStatusUI then
        pcall(_G.updateNebulaStatusUI)
    end
end

local TopBarStatusPill = Instance.new("Frame")
TopBarStatusPill.Name = "TopBarStatusPill"
TopBarStatusPill.Size = UDim2.new(0, 174, 0, 28)
TopBarStatusPill.AnchorPoint = Vector2.new(1, 0.5)
TopBarStatusPill.Position = UDim2.new(1, -278, 0.5, 0)
TopBarStatusPill.BackgroundColor3 = Color3.fromRGB(20, 18, 28)
TopBarStatusPill.BorderSizePixel = 0
TopBarStatusPill.ZIndex = 9
TopBarStatusPill.Parent = TopBar

local tbCorner = Instance.new("UICorner")
tbCorner.CornerRadius = UDim.new(0, 9)
tbCorner.Parent = TopBarStatusPill

local tbStroke = Instance.new("UIStroke")
tbStroke.Color = Color3.fromRGB(125, 95, 225)
tbStroke.Thickness = 1.2
tbStroke.Transparency = 0.22
tbStroke.Parent = TopBarStatusPill

local tbDot = Instance.new("Frame")
tbDot.Name = "Dot"
tbDot.Size = UDim2.new(0, 7, 0, 7)
tbDot.Position = UDim2.new(0, 11, 0.5, -3.5)
tbDot.BackgroundColor3 = Color3.fromRGB(150, 115, 255)
tbDot.BorderSizePixel = 0
tbDot.ZIndex = 10
tbDot.Parent = TopBarStatusPill
local tbDotCorner = Instance.new("UICorner") tbDotCorner.CornerRadius = UDim.new(1, 0) tbDotCorner.Parent = tbDot

local tbLabel = Instance.new("TextLabel")
tbLabel.Name = "Label"
tbLabel.Size = UDim2.new(1, -28, 1, 0)
tbLabel.Position = UDim2.new(0, 24, 0, 0)
tbLabel.BackgroundTransparency = 1
tbLabel.Text = "PEARL NUIT DE JOLLY"
tbLabel.TextColor3 = Color3.fromRGB(168, 142, 255)
tbLabel.Font = Enum.Font.GothamBold
tbLabel.TextSize = 10.5
tbLabel.TextXAlignment = Enum.TextXAlignment.Left
tbLabel.ZIndex = 10
tbLabel.Parent = TopBarStatusPill

_G.TopBarStatusElements = {
    pill = TopBarStatusPill,
    stroke = tbStroke,
    dot = tbDot,
    label = tbLabel,
}

local AvatarHolder = Instance.new("Frame")
AvatarHolder.Name = "AvatarHolder"
AvatarHolder.Size = UDim2.new(0, 36, 0, 36)
AvatarHolder.Position = UDim2.new(1, -46, 0.5, -18)
AvatarHolder.BackgroundColor3 = Colors.Card
AvatarHolder.BorderSizePixel = 0
AvatarHolder.ZIndex = 8
AvatarHolder.Parent = TopBar

local AvatarCorner = Instance.new("UICorner")
AvatarCorner.CornerRadius = UDim.new(1, 0)
AvatarCorner.Parent = AvatarHolder

local AvatarStroke = Instance.new("UIStroke")
AvatarStroke.Color = Colors.Border
AvatarStroke.Thickness = 1
AvatarStroke.Parent = AvatarHolder

local AvatarImage = Instance.new("ImageLabel")
AvatarImage.Name = "Avatar"
AvatarImage.Size = UDim2.new(1, 0, 1, 0)
AvatarImage.BackgroundTransparency = 1
AvatarImage.ZIndex = 9
AvatarImage.Parent = AvatarHolder

local AvatarImageCorner = Instance.new("UICorner")
AvatarImageCorner.CornerRadius = UDim.new(1, 0)
AvatarImageCorner.Parent = AvatarImage

task.spawn(function()
	local thumbType = Enum.ThumbnailType.HeadShot
	local thumbSize = Enum.ThumbnailSize.Size100x100
	local content, isReady = Players:GetUserThumbnailAsync(LocalPlayer.UserId, thumbType, thumbSize)
	if isReady then
		AvatarImage.Image = content
	end
end)

-- BARRE DE RECHERCHE D'OPTIONS (Placee directement a gauche de l'avatar)
SearchContainer = Instance.new("Frame")
SearchContainer.Name = "SearchContainer"
SearchContainer.Size = UDim2.new(0, 210, 0, 32)
SearchContainer.Position = UDim2.new(1, -266, 0.5, -16)
SearchContainer.BackgroundColor3 = Colors.Card
SearchContainer.BorderSizePixel = 0
SearchContainer.ZIndex = 10
SearchContainer.Parent = TopBar

local SearchCorner = Instance.new("UICorner")
SearchCorner.CornerRadius = UDim.new(0, 8)
SearchCorner.Parent = SearchContainer

local SearchStroke = Instance.new("UIStroke")
SearchStroke.Name = "SearchStroke"
SearchStroke.Color = Colors.Border
SearchStroke.Thickness = 1
SearchStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
SearchStroke.Parent = SearchContainer

local SearchIcon = Instance.new("ImageLabel")
SearchIcon.Name = "SearchIcon"
SearchIcon.Size = UDim2.new(0, 14, 0, 14)
SearchIcon.Position = UDim2.new(0, 10, 0.5, -7)
SearchIcon.BackgroundTransparency = 1
SearchIcon.Image = "rbxassetid://7733956411"
SearchIcon.ImageColor3 = Colors.TextDim
SearchIcon.ZIndex = 11
SearchIcon.Parent = SearchContainer

SearchBox = Instance.new("TextBox")
SearchBox.Name = "SearchBox"
SearchBox.Size = UDim2.new(1, -56, 1, 0)
SearchBox.Position = UDim2.new(0, 30, 0, 0)
SearchBox.BackgroundTransparency = 1
SearchBox.Font = Enum.Font.GothamMedium
SearchBox.PlaceholderText = "Rechercher une option..."
SearchBox.PlaceholderColor3 = Colors.TextMuted
SearchBox.Text = ""
SearchBox.TextColor3 = Colors.Text
SearchBox.TextSize = 11
SearchBox.TextXAlignment = Enum.TextXAlignment.Left
SearchBox.ClearTextOnFocus = false
SearchBox.ZIndex = 11
SearchBox.Parent = SearchContainer

ClearSearchBtn = Instance.new("TextButton")
ClearSearchBtn.Name = "ClearSearchBtn"
ClearSearchBtn.Size = UDim2.new(0, 18, 0, 18)
ClearSearchBtn.Position = UDim2.new(1, -24, 0.5, -9)
ClearSearchBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
ClearSearchBtn.BorderSizePixel = 0
ClearSearchBtn.Text = "x"
ClearSearchBtn.TextColor3 = Colors.TextDim
ClearSearchBtn.Font = Enum.Font.GothamBold
ClearSearchBtn.TextSize = 13
ClearSearchBtn.AutoButtonColor = false
ClearSearchBtn.Visible = false
ClearSearchBtn.ZIndex = 12
ClearSearchBtn.Parent = SearchContainer

local ClearCorner = Instance.new("UICorner")
ClearCorner.CornerRadius = UDim.new(1, 0)
ClearCorner.Parent = ClearSearchBtn

local ClearStroke = Instance.new("UIStroke")
ClearStroke.Color = Colors.Border
ClearStroke.Thickness = 1
ClearStroke.Parent = ClearSearchBtn

SearchContainer.MouseEnter:Connect(function()
	if not SearchBox:IsFocused() then
		CreateTween(SearchStroke, {Color = Colors.BorderActive}, 0.15)
	end
end)

SearchContainer.MouseLeave:Connect(function()
	if not SearchBox:IsFocused() then
		CreateTween(SearchStroke, {Color = Colors.Border}, 0.15)
	end
end)

SearchBox.Focused:Connect(function()
	CreateTween(SearchStroke, {Color = Colors.Accent}, 0.2)
	CreateTween(SearchIcon, {ImageColor3 = Colors.Accent}, 0.2)
	CreateTween(SearchContainer, {Size = UDim2.new(0, 230, 0, 32), Position = UDim2.new(1, -286, 0.5, -16)}, 0.2)
	CreateTween(TopBarStatusPill, {Position = UDim2.new(1, -298, 0.5, 0)}, 0.2)
end)

SearchBox.FocusLost:Connect(function()
	CreateTween(SearchStroke, {Color = Colors.Border}, 0.2)
	CreateTween(SearchIcon, {ImageColor3 = Colors.TextDim}, 0.2)
	CreateTween(SearchContainer, {Size = UDim2.new(0, 210, 0, 32), Position = UDim2.new(1, -266, 0.5, -16)}, 0.2)
	CreateTween(TopBarStatusPill, {Position = UDim2.new(1, -278, 0.5, 0)}, 0.2)
end)

ClearSearchBtn.MouseEnter:Connect(function()
	CreateTween(ClearSearchBtn, {BackgroundColor3 = Color3.fromRGB(220, 50, 50), TextColor3 = Color3.fromRGB(255, 255, 255)}, 0.15)
end)

ClearSearchBtn.MouseLeave:Connect(function()
	CreateTween(ClearSearchBtn, {BackgroundColor3 = Color3.fromRGB(28, 28, 36), TextColor3 = Colors.TextDim}, 0.15)
end)

ClearSearchBtn.MouseButton1Click:Connect(function()
	SearchBox.Text = ""
	if filterCards then
		filterCards("")
	end
	ClearSearchBtn.Visible = false
end)

SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
	local currentText = SearchBox.Text
	if currentText and currentText ~= "" then
		ClearSearchBtn.Visible = true
	else
		ClearSearchBtn.Visible = false
	end
	if filterCards then
		filterCards(currentText)
	end
end)

-- UserTooltip positionne proprement sous l'avatar pour ne pas gener la recherche
local UserTooltip = Instance.new("Frame")
UserTooltip.Name = "UserTooltip"
UserTooltip.Size = UDim2.new(0, 140, 0, 28)
UserTooltip.Position = UDim2.new(1, -150, 0, 56)
UserTooltip.BackgroundColor3 = Colors.Card
UserTooltip.BorderSizePixel = 0
UserTooltip.BackgroundTransparency = 1
UserTooltip.Visible = false
UserTooltip.ZIndex = 50
UserTooltip.Parent = TopBar

local TooltipCorner = Instance.new("UICorner")
TooltipCorner.CornerRadius = UDim.new(0, 8)
TooltipCorner.Parent = UserTooltip

local TooltipStroke = Instance.new("UIStroke")
TooltipStroke.Color = Colors.Border
TooltipStroke.Thickness = 1
TooltipStroke.Transparency = 1
TooltipStroke.Parent = UserTooltip

local TooltipLabel = Instance.new("TextLabel")
TooltipLabel.Size = UDim2.new(1, 0, 1, 0)
TooltipLabel.BackgroundTransparency = 1
TooltipLabel.Font = Enum.Font.GothamMedium
TooltipLabel.Text = "@" .. LocalPlayer.Name
TooltipLabel.TextColor3 = Colors.Text
TooltipLabel.TextSize = 11
TooltipLabel.TextTransparency = 1
TooltipLabel.ZIndex = 51
TooltipLabel.Parent = UserTooltip

AvatarHolder.MouseEnter:Connect(function()
	UserTooltip.Visible = true
	CreateTween(AvatarStroke, {Color = Colors.Accent}, 0.2)
	CreateTween(AvatarHolder, {Size = UDim2.new(0, 38, 0, 38), Position = UDim2.new(1, -47, 0.5, -19)}, 0.2)
	CreateTween(UserTooltip, {BackgroundTransparency = 0}, 0.2)
	CreateTween(TooltipStroke, {Transparency = 0}, 0.2)
	CreateTween(TooltipLabel, {TextTransparency = 0}, 0.2)
end)

AvatarHolder.MouseLeave:Connect(function()
	CreateTween(AvatarStroke, {Color = Colors.Border}, 0.2)
	CreateTween(AvatarHolder, {Size = UDim2.new(0, 36, 0, 36), Position = UDim2.new(1, -46, 0.5, -18)}, 0.2)
	local fade = CreateTween(UserTooltip, {BackgroundTransparency = 1}, 0.2)
	CreateTween(TooltipStroke, {Transparency = 1}, 0.2)
	CreateTween(TooltipLabel, {TextTransparency = 1}, 0.2)
	fade.Completed:Connect(function()
		if UserTooltip.BackgroundTransparency == 1 then
			UserTooltip.Visible = false
		end
	end)
end)

ContentArea = Instance.new("Frame")
ContentArea.Name = "ContentArea"
ContentArea.Size = UDim2.new(1, 0, 1, -64)
ContentArea.Position = UDim2.new(0, 0, 0, 64)
ContentArea.BackgroundColor3 = Colors.Background
ContentArea.BorderSizePixel = 0
ContentArea.ClipsDescendants = true
ContentArea.ZIndex = 6
ContentArea.Parent = ContentPanel

local ContentAreaCorner = Instance.new("UICorner")
ContentAreaCorner.CornerRadius = UDim.new(0, 14)
ContentAreaCorner.Parent = ContentArea

local ContentAreaStroke = Instance.new("UIStroke")
ContentAreaStroke.Color = Colors.Border
ContentAreaStroke.Thickness = 1
ContentAreaStroke.Parent = ContentArea

panels = {}
local panelItemCounters = {}
local function getNextLayoutOrder(parent)
	if not parent then return 1 end
	panelItemCounters[parent] = (panelItemCounters[parent] or 0) + 1
	return panelItemCounters[parent]
end

AllRegisteredCards = {}
local registeredCardsSet = {}

function registerSearchCard(card, name, parent)
	if card and parent and name then
		if registeredCardsSet[card] then return end
		registeredCardsSet[card] = true
		local cleanSearchName = string.lower(tostring(name or "")):gsub("<[^>]->", "")
		local assignedOrder = card.LayoutOrder
		if not assignedOrder or assignedOrder <= 0 then
			assignedOrder = getNextLayoutOrder(parent)
			card.LayoutOrder = assignedOrder
		end
		pcall(function() card:SetAttribute("NebulaOrigOrder", assignedOrder) end)
		table.insert(AllRegisteredCards, {
			card = card,
			name = cleanSearchName,
			origParent = parent,
			origOrder = assignedOrder
		})
	end
end

function createPanel(name)
	local panel = Instance.new("ScrollingFrame")
	panel.Name = name
	panel.Size = UDim2.new(1, -24, 1, -24)
	panel.Position = UDim2.new(0, 12, 0, 12)
	panel.BackgroundTransparency = 1
	panel.BorderSizePixel = 0
	panel.ScrollBarThickness = 3
	panel.ScrollBarImageColor3 = Colors.Accent
	panel.ScrollBarImageTransparency = 0.6
	panel.AutomaticCanvasSize = Enum.AutomaticSize.Y
	panel.CanvasSize = UDim2.new(0, 0, 0, 0)
	panel.Visible = false
	panel.ZIndex = 7
	panel.Parent = ContentArea

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 10)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = panel

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 6)
	pad.PaddingLeft = UDim.new(0, 6)
	pad.PaddingRight = UDim.new(0, 8)
	pad.PaddingBottom = UDim.new(0, 24)
	pad.Parent = panel

	panels[name] = panel
	return panel
end

SearchPanel = createPanel("Search")

local NoResultContainer = Instance.new("Frame")
NoResultContainer.Name = "NoResultContainer"
NoResultContainer.Size = UDim2.new(1, 0, 0, 130)
NoResultContainer.BackgroundTransparency = 1
NoResultContainer.Visible = false
NoResultContainer.LayoutOrder = 999999
NoResultContainer.Parent = SearchPanel

local NoResultIcon = Instance.new("ImageLabel")
NoResultIcon.Size = UDim2.new(0, 36, 0, 36)
NoResultIcon.Position = UDim2.new(0.5, -18, 0, 20)
NoResultIcon.BackgroundTransparency = 1
NoResultIcon.Image = "rbxassetid://7733956411"
NoResultIcon.ImageColor3 = Colors.TextMuted
NoResultIcon.Parent = NoResultContainer

local NoResultLabel = Instance.new("TextLabel")
NoResultLabel.Size = UDim2.new(1, 0, 0, 24)
NoResultLabel.Position = UDim2.new(0, 0, 0, 64)
NoResultLabel.BackgroundTransparency = 1
NoResultLabel.Font = Enum.Font.GothamMedium
NoResultLabel.Text = "Aucune option trouvee"
NoResultLabel.TextColor3 = Colors.TextDim
NoResultLabel.TextSize = 13
NoResultLabel.Parent = NoResultContainer

local NoResultSub = Instance.new("TextLabel")
NoResultSub.Size = UDim2.new(1, 0, 0, 18)
NoResultSub.Position = UDim2.new(0, 0, 0, 90)
NoResultSub.BackgroundTransparency = 1
NoResultSub.Font = Enum.Font.Gotham
NoResultSub.Text = "Essayez un autre mot-cle (ex: Speed, Aim, ESP, Fly...)"
NoResultSub.TextColor3 = Colors.TextMuted
NoResultSub.TextSize = 11
NoResultSub.Parent = NoResultContainer

function filterCards(query)
	local rawQuery = tostring(query or "")
	local cleanQuery = string.lower(rawQuery):match("^%s*(.-)%s*$")
	if not cleanQuery or cleanQuery == "" then
		if ClearSearchBtn then ClearSearchBtn.Visible = false end
		for _, item in ipairs(AllRegisteredCards) do
			if item.card and item.origParent then
				if item.card.Parent ~= item.origParent then
					item.card.Parent = item.origParent
				end
				local restoredOrder = item.origOrder
				if not restoredOrder or restoredOrder <= 0 then
					pcall(function() restoredOrder = item.card:GetAttribute("NebulaOrigOrder") end)
				end
				item.card.LayoutOrder = restoredOrder or 1
				item.card.Visible = true
			end
		end
		if SearchPanel then SearchPanel.Visible = false end
		if NoResultContainer then NoResultContainer.Visible = false end
		if switchCategory then
			switchCategory(currentCategory)
		end
	else
		if ClearSearchBtn then ClearSearchBtn.Visible = true end
		for name, panel in pairs(panels) do
			if name ~= "Search" then
				panel.Visible = false
			end
		end
		if SearchPanel then
			SearchPanel.Visible = true
			SearchPanel.Position = UDim2.new(0, 12, 0, 12)
		end

		local normalizedQuery = cleanQuery:gsub("[éèêë]", "e"):gsub("[àâä]", "a"):gsub("[ùûü]", "u"):gsub("[îï]", "i"):gsub("[ôö]", "o"):gsub("[ç]", "c")
		local matchCount = 0
		for _, item in ipairs(AllRegisteredCards) do
			if item.card and item.origParent then
				local normItemName = tostring(item.name or ""):gsub("[éèêë]", "e"):gsub("[àâä]", "a"):gsub("[ùûü]", "u"):gsub("[îï]", "i"):gsub("[ôö]", "o"):gsub("[ç]", "c")
				if string.find(normItemName, normalizedQuery, 1, true) or string.find(item.name, cleanQuery, 1, true) then
					matchCount = matchCount + 1
					item.card.Parent = SearchPanel
					item.card.LayoutOrder = matchCount
					item.card.Visible = true
				else
					if item.card.Parent == SearchPanel then
						item.card.Parent = item.origParent
						local restoredOrder = item.origOrder
						if not restoredOrder or restoredOrder <= 0 then
							pcall(function() restoredOrder = item.card:GetAttribute("NebulaOrigOrder") end)
						end
						item.card.LayoutOrder = restoredOrder or 1
					end
				end
			end
		end

		if matchCount == 0 then
			PanelTitle.Text = "AUCUN RESULTAT"
			if NoResultContainer then
				NoResultContainer.Visible = true
				if NoResultLabel then
					NoResultLabel.Text = 'Aucune option pour "' .. rawQuery .. '"'
				end
			end
		else
			PanelTitle.Text = "RESULTATS (" .. matchCount .. ")"
			if NoResultContainer then
				NoResultContainer.Visible = false
			end
		end
	end
end

function createCard(parent, order, height)
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 0, height or 46)
	card.BackgroundColor3 = Colors.Card
	card.BorderSizePixel = 0
	local assignedOrder = (order and order > 0) and order or getNextLayoutOrder(parent)
	card.LayoutOrder = assignedOrder
	pcall(function() card:SetAttribute("NebulaOrigOrder", assignedOrder) end)
	card.ZIndex = 8
	card.Parent = parent

	local cardCorner = Instance.new("UICorner")
	cardCorner.CornerRadius = UDim.new(0, 10)
	cardCorner.Parent = card

	local cardStroke = Instance.new("UIStroke")
	cardStroke.Color = Colors.Border
	cardStroke.Thickness = 1
	cardStroke.Parent = card

	card.MouseEnter:Connect(function()
		CreateTween(card, {BackgroundColor3 = Colors.CardSub}, 0.15)
		CreateTween(cardStroke, {Color = Colors.BorderActive}, 0.15)
	end)
	card.MouseLeave:Connect(function()
		CreateTween(card, {BackgroundColor3 = Colors.Card}, 0.15)
		CreateTween(cardStroke, {Color = Colors.Border}, 0.15)
	end)

	return card
end

function createSectionHeader(parent, title, order)
	local header = Instance.new("Frame")
	header.Size = UDim2.new(1, 0, 0, 26)
	header.BackgroundTransparency = 1
	local assignedOrder = (order and order > 0) and order or getNextLayoutOrder(parent)
	header.LayoutOrder = assignedOrder
	pcall(function() header:SetAttribute("NebulaOrigOrder", assignedOrder) end)
	header.ZIndex = 8
	header.Parent = parent

	local TitleContainer = Instance.new("Frame")
	TitleContainer.Size = UDim2.new(0, 0, 1, 0)
	TitleContainer.Position = UDim2.new(0.5, 0, 0.5, 0)
	TitleContainer.AnchorPoint = Vector2.new(0.5, 0.5)
	TitleContainer.BackgroundTransparency = 1
	TitleContainer.AutomaticSize = Enum.AutomaticSize.X
	TitleContainer.Parent = header

	local TitleLayout = Instance.new("UIListLayout")
	TitleLayout.FillDirection = Enum.FillDirection.Horizontal
	TitleLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	TitleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	TitleLayout.SortOrder = Enum.SortOrder.LayoutOrder
	TitleLayout.Padding = UDim.new(0, 6)
	TitleLayout.Parent = TitleContainer

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0, 0, 1, 0)
	lbl.AutomaticSize = Enum.AutomaticSize.X
	lbl.BackgroundTransparency = 1
	lbl.Text = tostring(title):upper()
	lbl.TextColor3 = Colors.Accent
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 12
	lbl.Parent = TitleContainer

	local HelpIcon = Instance.new("ImageLabel")
	HelpIcon.Size = UDim2.new(0, 13, 0, 13)
	HelpIcon.BackgroundTransparency = 1
	HelpIcon.Image = "rbxassetid://7733956210"
	HelpIcon.ImageColor3 = Colors.Accent
	HelpIcon.Parent = TitleContainer

	return header
end

function setToggleBtn(btn, value)
	if not btn then return end
	local isEnabled = (value == true)
	local stroke = btn:FindFirstChildOfClass("UIStroke")
	if isEnabled then
		btn.Text = "ON"
		CreateTween(btn, {BackgroundColor3 = Colors.Accent, TextColor3 = Color3.fromRGB(255, 255, 255)}, 0.15)
		if stroke then CreateTween(stroke, {Color = Colors.AccentLight}, 0.15) end
	else
		btn.Text = "OFF"
		CreateTween(btn, {BackgroundColor3 = Color3.fromRGB(24, 24, 28), TextColor3 = Colors.TextDim}, 0.15)
		if stroke then CreateTween(stroke, {Color = Colors.Border}, 0.15) end
	end
end

function createToggleCard(parent, text, subtext, order, getter, setter)
	local card = createCard(parent, order, subtext and 54 or 46)

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -80, 0, 16)
	title.Position = UDim2.new(0, 14, 0, subtext and 8 or 15)
	title.BackgroundTransparency = 1
	title.Text = text
	title.TextColor3 = Colors.Text
	title.Font = Enum.Font.GothamMedium
	title.TextSize = 12
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.ZIndex = 9
	title.Parent = card

	if subtext then
		local sub = Instance.new("TextLabel")
		sub.Size = UDim2.new(1, -80, 0, 14)
		sub.Position = UDim2.new(0, 14, 0, 26)
		sub.BackgroundTransparency = 1
		sub.Text = subtext
		sub.TextColor3 = Colors.TextDim
		sub.Font = Enum.Font.Gotham
		sub.TextSize = 10
		sub.TextXAlignment = Enum.TextXAlignment.Left
		sub.ZIndex = 9
		sub.Parent = card
	end

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, 52, 0, 24)
	btn.Position = UDim2.new(1, -64, 0.5, -12)
	btn.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
	btn.BorderSizePixel = 0
	btn.Text = "OFF"
	btn.TextColor3 = Colors.TextDim
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 10
	btn.AutoButtonColor = false
	btn.ZIndex = 10
	btn.Parent = card

	local btnScale = Instance.new("UIScale")
	btnScale.Scale = 1
	btnScale.Parent = btn

	local bCorner = Instance.new("UICorner")
	bCorner.CornerRadius = UDim.new(0, 6)
	bCorner.Parent = btn

	local bStroke = Instance.new("UIStroke")
	bStroke.Color = Colors.Border
	bStroke.Thickness = 1
	bStroke.Parent = btn

	btn.MouseButton1Click:Connect(function()
		pcall(function() GuiService.SelectedObject = nil end)
		playClick()
		CreateTween(btnScale, {Scale = 0.8}, 0.08)
		task.delay(0.08, function()
			CreateTween(btnScale, {Scale = 1.1}, 0.12, Enum.EasingStyle.Back)
			task.delay(0.12, function()
				CreateTween(btnScale, {Scale = 1.0}, 0.1)
			end)
		end)
		local newVal = not getter()
		setter(newVal)
		setToggleBtn(btn, newVal)
		notify(text, newVal and "Active" or "Desactive", newVal and Colors.Success or Colors.Info)
	end)

	setToggleBtn(btn, getter())
	registerSearchCard(card, text, parent)
	return card, btn
end

categories = {
	{ key = "Me", title = "Me" },
	{ key = "Visuel", title = "Visuel" },
	{ key = "3xploit", title = "3xploit" },
	{ key = "Settings", title = "Settings" },
}

local setVisualPreviewVisible
do
local function initVisualPreview()
	local VP = {}
	local PreviewGuiService = GuiService

	local VisualPreview = Instance.new("Frame")
	VisualPreview.Name = "VisualPreviewWindow"
	VisualPreview.Size = UDim2.new(0, 330, 1, 0)
	VisualPreview.Position = UDim2.new(1, 14, 0, 0)
	VisualPreview.BackgroundColor3 = Color3.fromRGB(11, 11, 15)
	VisualPreview.BorderSizePixel = 0
	VisualPreview.ClipsDescendants = true
	VisualPreview.Visible = false
	VisualPreview.ZIndex = 6
	VisualPreview.Parent = Panel
	VP.Window = VisualPreview

	do
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 12)
		c.Parent = VisualPreview
		local s = Instance.new("UIStroke")
		s.Color = Color3.fromRGB(35, 35, 45)
		s.Thickness = 1
		s.Parent = VisualPreview
		local sc = Instance.new("UIScale")
		sc.Scale = 0.92
		sc.Parent = VisualPreview
		VP.Scale = sc
	end

	do
		local top = Instance.new("Frame")
		top.Name = "PreviewTop"
		top.Size = UDim2.new(1, 0, 0, 38)
		top.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
		top.BorderSizePixel = 0
		top.ZIndex = 7
		top.Parent = VisualPreview

		local tc = Instance.new("UICorner")
		tc.CornerRadius = UDim.new(0, 12)
		tc.Parent = top

		local cover = Instance.new("Frame")
		cover.Size = UDim2.new(1, 0, 0, 12)
		cover.Position = UDim2.new(0, 0, 1, -12)
		cover.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
		cover.BorderSizePixel = 0
		cover.ZIndex = 7
		cover.Parent = top

		local div = Instance.new("Frame")
		div.Size = UDim2.new(1, 0, 0, 1)
		div.Position = UDim2.new(0, 0, 1, -1)
		div.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
		div.BorderSizePixel = 0
		div.ZIndex = 8
		div.Parent = top

		local title = Instance.new("TextLabel")
		title.Size = UDim2.new(1, -100, 1, 0)
		title.Position = UDim2.new(0, 14, 0, 0)
		title.BackgroundTransparency = 1
		title.Text = "ESP Preview"
		title.TextColor3 = Color3.fromRGB(220, 220, 235)
		title.TextSize = 12
		title.Font = Enum.Font.GothamBold
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.ZIndex = 9
		title.Parent = top

		local status = Instance.new("TextLabel")
		status.Size = UDim2.new(0, 74, 1, 0)
		status.Position = UDim2.new(1, -86, 0, 0)
		status.BackgroundTransparency = 1
		status.Text = "ESP OFF"
		status.TextColor3 = Color3.fromRGB(110, 110, 130)
		status.TextSize = 10
		status.Font = Enum.Font.GothamBold
		status.TextXAlignment = Enum.TextXAlignment.Right
		status.ZIndex = 9
		status.Parent = top
		VP.StatusLabel = status
	end

	do
		local grid = Instance.new("Frame")
		grid.Name = "TacticalGrid"
		grid.Size = UDim2.new(1, 0, 1, -38)
		grid.Position = UDim2.new(0, 0, 0, 38)
		grid.BackgroundTransparency = 1
		grid.BorderSizePixel = 0
		grid.ZIndex = 6
		grid.Parent = VisualPreview

		for i = 1, 7 do
			local vLine = Instance.new("Frame")
			vLine.Size = UDim2.new(0, 1, 1, 0)
			vLine.Position = UDim2.new(i / 8, 0, 0, 0)
			vLine.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
			vLine.BorderSizePixel = 0
			vLine.ZIndex = 6
			vLine.Parent = grid
		end

		for j = 1, 11 do
			local hLine = Instance.new("Frame")
			hLine.Size = UDim2.new(1, 0, 0, 1)
			hLine.Position = UDim2.new(0, 0, j / 12, 0)
			hLine.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
			hLine.BorderSizePixel = 0
			hLine.ZIndex = 6
			hLine.Parent = grid
		end

		local aura = Instance.new("ImageLabel")
		aura.Name = "GlowAura"
		aura.BackgroundTransparency = 1
		aura.Image = "rbxassetid://5028857472"
		aura.ImageColor3 = Color3.fromRGB(255, 60, 60)
		aura.ImageTransparency = 0.42
		aura.Visible = false
		aura.ZIndex = 6
		aura.Parent = grid
		VP.GlowAura = aura

		local function makeTacticalCorner(pos, isLeft)
			local hB = Instance.new("Frame")
			hB.Size = UDim2.new(0, 12, 0, 1.5)
			hB.Position = pos
			hB.BackgroundColor3 = Color3.fromRGB(90, 95, 115)
			hB.BorderSizePixel = 0
			hB.ZIndex = 9
			hB.Parent = grid

			local vB = Instance.new("Frame")
			vB.Size = UDim2.new(0, 1.5, 0, 12)
			vB.Position = isLeft and pos or UDim2.new(pos.X.Scale, pos.X.Offset + 10.5, pos.Y.Scale, pos.Y.Offset)
			vB.BackgroundColor3 = Color3.fromRGB(90, 95, 115)
			vB.BorderSizePixel = 0
			vB.ZIndex = 9
			vB.Parent = grid
		end

		makeTacticalCorner(UDim2.new(0, 10, 0, 10), true)
		makeTacticalCorner(UDim2.new(1, -22, 0, 10), false)
	end

	do
		local vpf = Instance.new("ViewportFrame")
		vpf.Name = "PreviewViewport"
		vpf.Size = UDim2.new(1, 0, 1, -38)
		vpf.Position = UDim2.new(0, 0, 0, 38)
		vpf.BackgroundTransparency = 1
		vpf.BorderSizePixel = 0
		vpf.LightColor = Color3.fromRGB(245, 245, 255)
		vpf.Ambient = Color3.fromRGB(170, 170, 195)
		vpf.LightDirection = Vector3.new(-1, -1.2, -2)
		vpf.ZIndex = 7
		vpf.Parent = VisualPreview
		VP.VPF = vpf

		local world = Instance.new("WorldModel")
		world.Parent = vpf
		VP.World = world

		local cam = Instance.new("Camera")
		cam.FieldOfView = 36
		cam.CFrame = CFrame.new(Vector3.new(0, 0, 11.5), Vector3.new(0, 0, 0))
		cam.Parent = vpf
		vpf.CurrentCamera = cam
		VP.Camera = cam
	end

	do
		local overlay = Instance.new("Frame")
		overlay.Name = "ESPOverlay"
		overlay.Size = UDim2.new(1, 0, 1, -38)
		overlay.Position = UDim2.new(0, 0, 0, 38)
		overlay.BackgroundTransparency = 1
		overlay.BorderSizePixel = 0
		overlay.ZIndex = 25
		overlay.Parent = VisualPreview
		VP.Overlay = overlay

		local gLine = Instance.new("Frame")
		gLine.Name = "GroundLine"
		gLine.Size = UDim2.new(1, 0, 0, 1.5)
		gLine.Position = UDim2.new(0, 0, 0.84, 0)
		gLine.BackgroundColor3 = Color3.fromRGB(65, 70, 85)
		gLine.BorderSizePixel = 0
		gLine.ZIndex = 25
		gLine.Parent = overlay
		VP.GroundLine = gLine

		local sRing = Instance.new("Frame")
		sRing.Name = "SonarRing"
		sRing.AnchorPoint = Vector2.new(0.5, 0.5)
		sRing.BackgroundTransparency = 1
		sRing.Visible = false
		sRing.ZIndex = 25
		sRing.Parent = overlay
		local sCorner = Instance.new("UICorner")
		sCorner.CornerRadius = UDim.new(1, 0)
		sCorner.Parent = sRing
		local sStroke = Instance.new("UIStroke")
		sStroke.Thickness = 2
		sStroke.Color = Color3.fromRGB(145, 120, 255)
		sStroke.Parent = sRing
		VP.SonarRing = sRing
		VP.SonarRingStroke = sStroke

		local box = Instance.new("Frame")
		box.Name = "BoxESP"
		box.BackgroundTransparency = 1
		box.BorderSizePixel = 0
		box.Visible = false
		box.ZIndex = 26
		box.Parent = overlay
		VP.BoxFrame = box

		local bStroke = Instance.new("UIStroke")
		bStroke.Thickness = 1.5
		bStroke.Color = Color3.fromRGB(255, 60, 60)
		bStroke.Enabled = false
		bStroke.Parent = box
		VP.BoxStroke = bStroke

		local function makeCornerPair(anchor, pos, s1, s2)
			local c1 = Instance.new("Frame")
			c1.Size = s1
			c1.Position = pos
			c1.AnchorPoint = anchor
			c1.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
			c1.BorderSizePixel = 0
			c1.Visible = false
			c1.ZIndex = 27
			c1.Parent = box

			local c2 = Instance.new("Frame")
			c2.Size = s2
			c2.Position = pos
			c2.AnchorPoint = anchor
			c2.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
			c2.BorderSizePixel = 0
			c2.Visible = false
			c2.ZIndex = 27
			c2.Parent = box

			return c1, c2
		end

		local tl1, tl2 = makeCornerPair(Vector2.new(0, 0), UDim2.new(0, 0, 0, 0), UDim2.new(0, 16, 0, 2), UDim2.new(0, 2, 0, 16))
		local tr1, tr2 = makeCornerPair(Vector2.new(1, 0), UDim2.new(1, 0, 0, 0), UDim2.new(0, 16, 0, 2), UDim2.new(0, 2, 0, 16))
		local bl1, bl2 = makeCornerPair(Vector2.new(0, 1), UDim2.new(0, 0, 1, 0), UDim2.new(0, 16, 0, 2), UDim2.new(0, 2, 0, 16))
		local br1, br2 = makeCornerPair(Vector2.new(1, 1), UDim2.new(1, 0, 1, 0), UDim2.new(0, 16, 0, 2), UDim2.new(0, 2, 0, 16))
		VP.CornerH = {tl1, tr1, bl1, br1}
		VP.CornerV = {tl2, tr2, bl2, br2}
		VP.AllCorners = {tl1, tl2, tr1, tr2, bl1, bl2, br1, br2}

		local hpBg = Instance.new("Frame")
		hpBg.Name = "HealthBar"
		hpBg.Size = UDim2.new(0, 4, 1, 0)
		hpBg.Position = UDim2.new(0, -8, 0, 0)
		hpBg.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
		hpBg.BorderSizePixel = 0
		hpBg.Visible = false
		hpBg.ZIndex = 26
		hpBg.Parent = box
		local hpStroke = Instance.new("UIStroke")
		hpStroke.Thickness = 1
		hpStroke.Color = Color3.fromRGB(0, 0, 0)
		hpStroke.Transparency = 0.25
		hpStroke.Parent = hpBg
		local hpFill = Instance.new("Frame")
		hpFill.Size = UDim2.new(1, 0, 1, 0)
		hpFill.BackgroundColor3 = Color3.fromRGB(65, 235, 115)
		hpFill.BorderSizePixel = 0
		hpFill.ZIndex = 27
		hpFill.Parent = hpBg
		VP.HealthBarBg = hpBg
		VP.HealthBarFill = hpFill

		local pvLbl = Instance.new("TextLabel")
		pvLbl.Name = "HealthPvLabel"
		pvLbl.Size = UDim2.new(0, 46, 0, 14)
		pvLbl.Position = UDim2.new(0, -56, 0, -1)
		pvLbl.BackgroundTransparency = 1
		pvLbl.Text = "100 PV"
		pvLbl.TextColor3 = Color3.fromRGB(65, 235, 115)
		pvLbl.TextStrokeTransparency = 0.2
		pvLbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		pvLbl.Font = Enum.Font.GothamBold
		pvLbl.TextSize = 10
		pvLbl.TextXAlignment = Enum.TextXAlignment.Right
		pvLbl.Visible = false
		pvLbl.ZIndex = 28
		pvLbl.Parent = box
		VP.HealthPvLabel = pvLbl

		local nLbl = Instance.new("TextLabel")
		nLbl.Name = "NameLabel"
		nLbl.Size = UDim2.new(0, 200, 0, 16)
		nLbl.AnchorPoint = Vector2.new(0.5, 0)
		nLbl.Position = UDim2.new(0.5, 0, 0, -19)
		nLbl.BackgroundTransparency = 1
		nLbl.Text = tostring(LocalPlayer.Name)
		nLbl.TextColor3 = Color3.fromRGB(255, 60, 60)
		nLbl.TextStrokeTransparency = 0.2
		nLbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		nLbl.Font = Enum.Font.GothamBold
		nLbl.TextSize = 12
		nLbl.Visible = false
		nLbl.ZIndex = 28
		nLbl.Parent = box
		VP.NameLabel = nLbl

		local lvLbl = Instance.new("TextLabel")
		lvLbl.Name = "BFLevelLabel"
		lvLbl.Size = UDim2.new(0, 160, 0, 14)
		lvLbl.AnchorPoint = Vector2.new(0.5, 0)
		lvLbl.Position = UDim2.new(0.5, 0, 0, -34)
		lvLbl.BackgroundTransparency = 1
		lvLbl.Text = "[Lv. 2550]"
		lvLbl.TextColor3 = Color3.fromRGB(175, 110, 255)
		lvLbl.TextStrokeTransparency = 0.2
		lvLbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		lvLbl.Font = Enum.Font.GothamBold
		lvLbl.TextSize = 11
		lvLbl.Visible = false
		lvLbl.ZIndex = 28
		lvLbl.Parent = box
		VP.BFLevelLabel = lvLbl

		local frLbl = Instance.new("TextLabel")
		frLbl.Name = "BFFruitLabel"
		frLbl.Size = UDim2.new(0, 190, 0, 14)
		frLbl.AnchorPoint = Vector2.new(0.5, 0)
		frLbl.Position = UDim2.new(0.5, 0, 0, -49)
		frLbl.BackgroundTransparency = 1
		frLbl.RichText = true
		frLbl.Text = '[Kitsune] <font color="rgb(255,50,50)">perm</font>'
		frLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		frLbl.TextStrokeTransparency = 0.2
		frLbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		frLbl.Font = Enum.Font.GothamBold
		frLbl.TextSize = 11
		frLbl.Visible = false
		frLbl.ZIndex = 28
		frLbl.Parent = box
		VP.BFFruitLabel = frLbl

		local dLbl = Instance.new("TextLabel")
		dLbl.Name = "DistLabel"
		dLbl.Size = UDim2.new(0, 56, 0, 15)
		dLbl.Position = UDim2.new(1, 6, 0, -1)
		dLbl.BackgroundTransparency = 1
		dLbl.Text = "14m"
		dLbl.TextColor3 = Color3.fromRGB(210, 210, 225)
		dLbl.TextStrokeTransparency = 0.2
		dLbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		dLbl.Font = Enum.Font.GothamBold
		dLbl.TextSize = 11
		dLbl.TextXAlignment = Enum.TextXAlignment.Left
		dLbl.Visible = false
		dLbl.ZIndex = 28
		dLbl.Parent = box
		VP.DistLabel = dLbl

		local wLbl = Instance.new("TextLabel")
		wLbl.Name = "WeaponLabel"
		wLbl.Size = UDim2.new(0, 200, 0, 15)
		wLbl.AnchorPoint = Vector2.new(0.5, 0)
		wLbl.Position = UDim2.new(0.5, 0, 1, 5)
		wLbl.BackgroundTransparency = 1
		wLbl.Text = "[Knife]"
		wLbl.TextColor3 = Color3.fromRGB(180, 170, 255)
		wLbl.TextStrokeTransparency = 0.2
		wLbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		wLbl.Font = Enum.Font.GothamBold
		wLbl.TextSize = 10
		wLbl.Visible = false
		wLbl.ZIndex = 28
		wLbl.Parent = box
		VP.WeaponLabel = wLbl

		local drLbl = Instance.new("TextLabel")
		drLbl.Name = "DroppedLabel"
		drLbl.Size = UDim2.new(0, 90, 0, 15)
		drLbl.AnchorPoint = Vector2.new(0.5, 1)
		drLbl.Position = UDim2.new(0.82, 0, 0.83, -2)
		drLbl.BackgroundTransparency = 1
		drLbl.Text = "[Item]"
		drLbl.TextColor3 = Color3.fromRGB(255, 215, 0)
		drLbl.TextStrokeTransparency = 0.2
		drLbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		drLbl.Font = Enum.Font.GothamBold
		drLbl.TextSize = 10
		drLbl.Visible = false
		drLbl.ZIndex = 28
		drLbl.Parent = overlay
		VP.DroppedLabel = drLbl

		local arr = Instance.new("ImageLabel")
		arr.Name = "ArrowIndicator"
		arr.Size = UDim2.new(0, 24, 0, 24)
		arr.AnchorPoint = Vector2.new(0.5, 0.5)
		arr.Position = UDim2.new(0.88, 0, 0.16, 0)
		arr.Rotation = -135
		arr.BackgroundTransparency = 1
		arr.BorderSizePixel = 0
		arr.Image = "rbxassetid://7734020942"
		arr.ImageColor3 = Color3.fromRGB(255, 60, 60)
		arr.Visible = false
		arr.ZIndex = 28
		arr.Parent = overlay
		VP.ArrowIndicator = arr

		local hDot = Instance.new("Frame")
		hDot.Size = UDim2.new(0, 18, 0, 18)
		hDot.AnchorPoint = Vector2.new(0.5, 0.5)
		hDot.BackgroundTransparency = 1
		hDot.Visible = false
		hDot.ZIndex = 28
		hDot.Parent = overlay
		local hStroke = Instance.new("UIStroke")
		hStroke.Thickness = 1.5
		hStroke.Color = Color3.fromRGB(255, 60, 60)
		hStroke.Parent = hDot
		local hCorner = Instance.new("UICorner")
		hCorner.CornerRadius = UDim.new(1, 0)
		hCorner.Parent = hDot
		VP.HeadDot = hDot
		VP.HeadDotStroke = hStroke

		local tLine = Instance.new("Frame")
		tLine.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
		tLine.BorderSizePixel = 0
		tLine.Visible = false
		tLine.ZIndex = 25
		tLine.AnchorPoint = Vector2.new(0.5, 0.5)
		tLine.Parent = overlay
		VP.TracerLine = tLine

		VP.SkeletonLines = {}
		for i = 1, 18 do
			local line = Instance.new("Frame")
			line.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
			line.BorderSizePixel = 0
			line.Visible = false
			line.ZIndex = 26
			line.AnchorPoint = Vector2.new(0.5, 0.5)
			line.Parent = overlay
			table.insert(VP.SkeletonLines, line)
		end

		VP.JointDots = {}
		for i = 1, 16 do
			local dot = Instance.new("Frame")
			dot.Size = UDim2.new(0, 4, 0, 4)
			dot.AnchorPoint = Vector2.new(0.5, 0.5)
			dot.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
			dot.BorderSizePixel = 0
			dot.Visible = false
			dot.ZIndex = 27
			local dotCorner = Instance.new("UICorner")
			dotCorner.CornerRadius = UDim.new(1, 0)
			dotCorner.Parent = dot
			dot.Parent = overlay
			table.insert(VP.JointDots, dot)
		end
	end

	VP.model = nil
	VP.root = nil
	VP.head = nil
	VP.bodyParts = {}
	VP.joints = {}
	VP.glowParts = {}
	VP.lastGlow = nil
	VP.lastGlowCol = nil
	VP.rot = 0
	VP.baseY = 0
	VP.dragging = false
	VP.dragStart = 0
	VP.initRot = 0
	VP.active = false

	local function projectToPreview(worldPos)
		local vpSize = VP.VPF.AbsoluteSize
		if vpSize.X <= 1 or vpSize.Y <= 1 then
			return nil, false
		end
		local rel = VP.Camera.CFrame:PointToObjectSpace(worldPos)
		local depth = -rel.Z
		if depth <= 0.05 then
			return nil, false
		end
		local halfH = depth * math.tan(math.rad(VP.Camera.FieldOfView) * 0.5)
		local halfW = halfH * (vpSize.X / vpSize.Y)
		local u = (rel.X / halfW) * 0.5 + 0.5
		local v = 0.5 - (rel.Y / halfH) * 0.5
		if u ~= u or v ~= v then
			return nil, false
		end
		return Vector2.new(u, v), true
	end

	local function update2DLineUV(lineFrame, uv1, uv2, thickness, color, ovW, ovH)
		local p1 = Vector2.new(uv1.X * ovW, uv1.Y * ovH)
		local p2 = Vector2.new(uv2.X * ovW, uv2.Y * ovH)
		local diff = p2 - p1
		local dist = diff.Magnitude
		if dist < 1 then
			lineFrame.Visible = false
			return
		end
		lineFrame.Size = UDim2.new(0, dist, 0, thickness or 1.5)
		lineFrame.Position = UDim2.fromScale((uv1.X + uv2.X) * 0.5, (uv1.Y + uv2.Y) * 0.5)
		lineFrame.Rotation = math.deg(math.atan2(diff.Y, diff.X))
		lineFrame.BackgroundColor3 = color
		lineFrame.Visible = true
	end

	local function getJointWorldPos(jointName, fallbackPartName)
		local j = VP.joints[jointName]
		if j and j.p0 and j.p0.Parent and j.motor then
			return (j.p0.CFrame * j.motor.C0).Position
		end
		local fp = VP.model and VP.model:FindFirstChild(fallbackPartName)
		return fp and fp.Position or nil
	end

	local function setupPreviewCharacter()
		if VP.model then
			pcall(function() VP.model:Destroy() end)
			VP.model = nil
			VP.root = nil
			VP.head = nil
			VP.bodyParts = {}
			VP.joints = {}
			VP.glowParts = {}
			VP.lastGlow = nil
			VP.lastGlowCol = nil
		end

		local char = LocalPlayer.Character
		if not char then return end

		pcall(function()
			char.Archivable = true
			for _, desc in ipairs(char:GetDescendants()) do
				pcall(function() desc.Archivable = true end)
			end
		end)

		local clone = nil
		pcall(function() clone = char:Clone() end)
		pcall(function() char.Archivable = false end)
		if not clone then return end

		for _, item in ipairs(clone:GetChildren()) do
			if item:IsA("Tool") or item:IsA("HopperBin") then
				pcall(function() item:Destroy() end)
			end
		end

		local validLimbs = {
			["HumanoidRootPart"] = true, ["Head"] = true, ["Torso"] = true,
			["UpperTorso"] = true, ["LowerTorso"] = true,
			["LeftUpperArm"] = true, ["LeftLowerArm"] = true, ["LeftHand"] = true,
			["RightUpperArm"] = true, ["RightLowerArm"] = true, ["RightHand"] = true,
			["LeftUpperLeg"] = true, ["LeftLowerLeg"] = true, ["LeftFoot"] = true,
			["RightUpperLeg"] = true, ["RightLowerLeg"] = true, ["RightFoot"] = true,
			["Left Arm"] = true, ["Right Arm"] = true, ["Left Leg"] = true, ["Right Leg"] = true
		}

		for _, item in ipairs(clone:GetChildren()) do
			if item:IsA("BasePart") and not validLimbs[item.Name] and item.Name ~= "Handle" then
				pcall(function() item:Destroy() end)
			elseif item:IsA("Model") then
				pcall(function() item:Destroy() end)
			end
		end

		for _, item in ipairs(clone:GetDescendants()) do
			if item:IsA("Accessory") then
				local nm = item.Name:lower()
				if string.find(nm, "sword") or string.find(nm, "blade") or string.find(nm, "weapon") or string.find(nm, "gun") or string.find(nm, "cutlass") or string.find(nm, "saber") or string.find(nm, "knife") or string.find(nm, "katana") or string.find(nm, "axe") or string.find(nm, "bow") or string.find(nm, "item") then
					pcall(function() item:Destroy() end)
				end
			end
		end

		for _, desc in ipairs(clone:GetDescendants()) do
			if desc:IsA("Script") or desc:IsA("LocalScript") or desc:IsA("Sound") or desc:IsA("BillboardGui") or desc:IsA("Animator") or desc:IsA("AnimationController") then
				pcall(function() desc:Destroy() end)
			end
		end

		local hrp = clone:FindFirstChild("HumanoidRootPart") or clone:FindFirstChild("Torso") or clone.PrimaryPart
		if not hrp then return end
		clone.PrimaryPart = hrp

		local hum = clone:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.PlatformStand = true
			hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		end

		pcall(function() clone:PivotTo(CFrame.new(0, 0, 0)) end)

		local isR15Rig = clone:FindFirstChild("UpperTorso") ~= nil
		local orderedJoints = isR15Rig and {
			{"Root", "LowerTorso", CFrame.new()},
			{"Waist", "UpperTorso", CFrame.new()},
			{"Neck", "Head", CFrame.new()},
			{"LeftShoulder", "LeftUpperArm", CFrame.Angles(0, 0, math.rad(-18))},
			{"LeftElbow", "LeftLowerArm", CFrame.new()},
			{"LeftWrist", "LeftHand", CFrame.new()},
			{"RightShoulder", "RightUpperArm", CFrame.Angles(0, 0, math.rad(18))},
			{"RightElbow", "RightLowerArm", CFrame.new()},
			{"RightWrist", "RightHand", CFrame.new()},
			{"LeftHip", "LeftUpperLeg", CFrame.new()},
			{"LeftKnee", "LeftLowerLeg", CFrame.new()},
			{"LeftAnkle", "LeftFoot", CFrame.new()},
			{"RightHip", "RightUpperLeg", CFrame.new()},
			{"RightKnee", "RightLowerLeg", CFrame.new()},
			{"RightAnkle", "RightFoot", CFrame.new()}
		} or {
			{"RootJoint", "Torso", CFrame.new()},
			{"Neck", "Head", CFrame.new()},
			{"Left Shoulder", "Left Arm", CFrame.Angles(0, 0, math.rad(-14))},
			{"Right Shoulder", "Right Arm", CFrame.Angles(0, 0, math.rad(14))},
			{"Left Hip", "Left Leg", CFrame.new()},
			{"Right Hip", "Right Leg", CFrame.new()}
		}

		VP.joints = {}
		for _, step in ipairs(orderedJoints) do
			local motorName = step[1]
			local partName = step[2]
			local tf = step[3]
			local p1 = clone:FindFirstChild(partName)
			local motor = p1 and p1:FindFirstChildOfClass("Motor6D")
			if not motor then
				for _, m in ipairs(clone:GetDescendants()) do
					if m:IsA("Motor6D") and (m.Name == motorName or (m.Part1 and m.Part1.Name == partName)) then
						motor = m
						break
					end
				end
			end
			if motor and motor.Part0 and motor.Part1 then
				local rp0 = motor.Part0:IsDescendantOf(clone) and motor.Part0 or clone:FindFirstChild(motor.Part0.Name)
				local rp1 = motor.Part1:IsDescendantOf(clone) and motor.Part1 or clone:FindFirstChild(motor.Part1.Name)
				if rp0 and rp1 then
					pcall(function()
						rp1.CFrame = rp0.CFrame * motor.C0 * tf * motor.C1:Inverse()
					end)
					VP.joints[motorName] = { motor = motor, p0 = rp0, p1 = rp1 }
				end
			end
		end

		for _, acc in ipairs(clone:GetDescendants()) do
			if acc:IsA("Accessory") then
				local handle = acc:FindFirstChild("Handle")
				if handle then
					local weld = handle:FindFirstChildOfClass("Weld") or handle:FindFirstChildOfClass("WeldConstraint")
					if weld and weld.Part0 and weld.Part1 and weld:IsA("Weld") then
						local wp0 = weld.Part0:IsDescendantOf(clone) and weld.Part0 or clone:FindFirstChild(weld.Part0.Name)
						if wp0 then
							pcall(function()
								handle.CFrame = wp0.CFrame * weld.C0 * weld.C1:Inverse()
							end)
						end
					end
				end
			end
		end

		local minY = 100000
		for _, p in ipairs(clone:GetDescendants()) do
			if p:IsA("BasePart") then
				local bY = p.Position.Y - (p.Size.Y / 2)
				if bY < minY then
					minY = bY
				end
			end
		end

		local deltaY = -2.5 - minY
		for _, p in ipairs(clone:GetDescendants()) do
			if p:IsA("BasePart") then
				p.CFrame = CFrame.new(0, deltaY, 0) * p.CFrame
				p.CanCollide = false
				p.Anchored = true
			end
		end

		VP.bodyParts = {}
		for _, part in ipairs(clone:GetChildren()) do
			if part:IsA("BasePart") and validLimbs[part.Name] and part.Name ~= "HumanoidRootPart" and part.Transparency < 0.98 then
				table.insert(VP.bodyParts, part)
			end
		end
		if #VP.bodyParts == 0 then
			for _, part in ipairs(clone:GetDescendants()) do
				if part:IsA("BasePart") and part ~= hrp and part.Transparency < 0.98 then
					table.insert(VP.bodyParts, part)
				end
			end
		end

		local glowFolder = Instance.new("Folder")
		glowFolder.Name = "PreviewGlowShell"
		glowFolder.Parent = clone
		VP.glowParts = {}
		for _, part in ipairs(VP.bodyParts) do
			pcall(function()
				local sp = part:Clone()
				for _, ch in ipairs(sp:GetChildren()) do
					if ch:IsA("SpecialMesh") then
						pcall(function() ch.TextureId = "" end)
					else
						pcall(function() ch:Destroy() end)
					end
				end
				sp.Name = "Glow_" .. part.Name
				sp.Size = part.Size * 1.05
				sp.CFrame = part.CFrame
				sp.Material = Enum.Material.ForceField
				sp.Color = Color3.fromRGB(255, 60, 60)
				sp.Transparency = 1
				sp.CanCollide = false
				sp.Anchored = true
				sp.CastShadow = false
				pcall(function()
					if sp:IsA("MeshPart") then
						sp.TextureID = ""
					end
				end)
				sp.Parent = glowFolder
				table.insert(VP.glowParts, sp)
			end)
		end

		VP.model = clone
		VP.root = hrp
		VP.head = clone:FindFirstChild("Head")
		VP.baseY = deltaY
		VP.lastGlow = nil
		VP.lastGlowCol = nil

		clone.Parent = VP.World
		VP.Camera.CFrame = CFrame.new(Vector3.new(0, 0, 11.5), Vector3.new(0, 0, 0))
	end

	VP.VPF.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			VP.dragging = true
			VP.dragStart = input.Position.X
			VP.initRot = VP.rot
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if VP.dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			VP.rot = VP.initRot + ((input.Position.X - VP.dragStart) * 0.015)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			VP.dragging = false
		end
	end)

	setVisualPreviewVisible = function(visible)
		if VP.active == visible then return end
		VP.active = visible
		if visible then
			setupPreviewCharacter()
			VP.Window.Visible = true
			VP.Window.Position = UDim2.new(1, -10, 0, 0)
			VP.Scale.Scale = 0.88
			CreateTween(VP.Window, {Position = UDim2.new(1, 14, 0, 0)}, 0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
			CreateTween(VP.Scale, {Scale = 1}, 0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		else
			local closeTween = CreateTween(VP.Window, {Position = UDim2.new(1, -10, 0, 0)}, 0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
			CreateTween(VP.Scale, {Scale = 0.88}, 0.22)
			closeTween.Completed:Connect(function()
				if not VP.active then
					VP.Window.Visible = false
				end
			end)
		end
	end

	LocalPlayer.CharacterAdded:Connect(function()
		if VP.active and VP.Window.Visible then
			task.delay(0.5, function()
				setupPreviewCharacter()
			end)
		end
	end)

	local function updatePreviewSkeleton(curColor, ovW, ovH)
		local head = VP.head or VP.model:FindFirstChild("Head")
		if head then
			local uvHead, hOk = projectToPreview(head.Position)
			local uvHTop, tOk = projectToPreview(head.Position + Vector3.new(0, head.Size.Y * 0.5, 0))
			local uvHBot, bOk = projectToPreview(head.Position - Vector3.new(0, head.Size.Y * 0.5, 0))
			if hOk then
				local diam = (tOk and bOk) and math.clamp(math.abs(uvHBot.Y - uvHTop.Y) * ovH * 0.92, 12, 44) or 18
				VP.HeadDot.Size = UDim2.new(0, diam, 0, diam)
				VP.HeadDot.Position = UDim2.fromScale(uvHead.X, uvHead.Y)
				VP.HeadDotStroke.Color = curColor
				VP.HeadDotStroke.Thickness = V.ESPSkeletonThickness or 1.5
				VP.HeadDot.Visible = true
			else
				VP.HeadDot.Visible = false
			end
		else
			VP.HeadDot.Visible = false
		end

		local bonePts = {}
		local dotPts = {}
		if VP.model:FindFirstChild("UpperTorso") ~= nil then
			local pts = {}
			pts.head = head and head.Position
			pts.neck = getJointWorldPos("Neck", "UpperTorso")
			pts.waist = getJointWorldPos("Waist", "LowerTorso")
			local lt = VP.model:FindFirstChild("LowerTorso")
			pts.pelvis = (lt and lt.Position) or pts.waist
			pts.lSh = getJointWorldPos("LeftShoulder", "LeftUpperArm")
			pts.lEl = getJointWorldPos("LeftElbow", "LeftLowerArm")
			local lh = VP.model:FindFirstChild("LeftHand")
			pts.lHa = (lh and lh.Position) or getJointWorldPos("LeftWrist", "LeftHand")
			pts.rSh = getJointWorldPos("RightShoulder", "RightUpperArm")
			pts.rEl = getJointWorldPos("RightElbow", "RightLowerArm")
			local rh = VP.model:FindFirstChild("RightHand")
			pts.rHa = (rh and rh.Position) or getJointWorldPos("RightWrist", "RightHand")
			pts.lHip = getJointWorldPos("LeftHip", "LeftUpperLeg")
			pts.lKnee = getJointWorldPos("LeftKnee", "LeftLowerLeg")
			local lf = VP.model:FindFirstChild("LeftFoot")
			pts.lFoot = (lf and lf.Position) or getJointWorldPos("LeftAnkle", "LeftFoot")
			pts.rHip = getJointWorldPos("RightHip", "RightUpperLeg")
			pts.rKnee = getJointWorldPos("RightKnee", "RightLowerLeg")
			local rf = VP.model:FindFirstChild("RightFoot")
			pts.rFoot = (rf and rf.Position) or getJointWorldPos("RightAnkle", "RightFoot")

			bonePts = {
				{pts.head, pts.neck}, {pts.neck, pts.waist}, {pts.waist, pts.pelvis},
				{pts.neck, pts.lSh}, {pts.lSh, pts.lEl}, {pts.lEl, pts.lHa},
				{pts.neck, pts.rSh}, {pts.rSh, pts.rEl}, {pts.rEl, pts.rHa},
				{pts.pelvis, pts.lHip}, {pts.lHip, pts.lKnee}, {pts.lKnee, pts.lFoot},
				{pts.pelvis, pts.rHip}, {pts.rHip, pts.rKnee}, {pts.rKnee, pts.rFoot},
			}
			dotPts = {
				pts.neck, pts.waist, pts.pelvis,
				pts.lSh, pts.lEl, pts.lHa,
				pts.rSh, pts.rEl, pts.rHa,
				pts.lHip, pts.lKnee, pts.lFoot,
				pts.rHip, pts.rKnee, pts.rFoot,
			}
		else
			local torso = VP.model:FindFirstChild("Torso")
			if torso then
				local la = VP.model:FindFirstChild("Left Arm")
				local ra = VP.model:FindFirstChild("Right Arm")
				local ll = VP.model:FindFirstChild("Left Leg")
				local rl = VP.model:FindFirstChild("Right Leg")
				local pts = {
					head = head and head.Position,
					neck = (torso.CFrame * CFrame.new(0, torso.Size.Y * 0.45, 0)).Position,
					pelvis = (torso.CFrame * CFrame.new(0, -torso.Size.Y * 0.45, 0)).Position,
					lSh = la and (la.CFrame * CFrame.new(0, la.Size.Y * 0.35, 0)).Position,
					lHa = la and (la.CFrame * CFrame.new(0, -la.Size.Y * 0.45, 0)).Position,
					rSh = ra and (ra.CFrame * CFrame.new(0, ra.Size.Y * 0.35, 0)).Position,
					rHa = ra and (ra.CFrame * CFrame.new(0, -ra.Size.Y * 0.45, 0)).Position,
					lHip = ll and (ll.CFrame * CFrame.new(0, ll.Size.Y * 0.4, 0)).Position,
					lFoot = ll and (ll.CFrame * CFrame.new(0, -ll.Size.Y * 0.45, 0)).Position,
					rHip = rl and (rl.CFrame * CFrame.new(0, rl.Size.Y * 0.4, 0)).Position,
					rFoot = rl and (rl.CFrame * CFrame.new(0, -rl.Size.Y * 0.45, 0)).Position,
				}
				bonePts = {
					{pts.head, pts.neck}, {pts.neck, pts.pelvis},
					{pts.neck, pts.lSh}, {pts.lSh, pts.lHa},
					{pts.neck, pts.rSh}, {pts.rSh, pts.rHa},
					{pts.pelvis, pts.lHip}, {pts.lHip, pts.lFoot},
					{pts.pelvis, pts.rHip}, {pts.rHip, pts.rFoot},
				}
				dotPts = {pts.neck, pts.pelvis, pts.lSh, pts.lHa, pts.rSh, pts.rHa, pts.lHip, pts.lFoot, pts.rHip, pts.rFoot}
			end
		end

		local lineIdx = 1
		for _, pair in ipairs(bonePts) do
			if pair[1] and pair[2] and lineIdx <= #VP.SkeletonLines then
				local uv1, ok1 = projectToPreview(pair[1])
				local uv2, ok2 = projectToPreview(pair[2])
				if ok1 and ok2 then
					update2DLineUV(VP.SkeletonLines[lineIdx], uv1, uv2, V.ESPSkeletonThickness or 1.5, curColor, ovW, ovH)
					lineIdx = lineIdx + 1
				end
			end
		end
		for i = lineIdx, #VP.SkeletonLines do
			VP.SkeletonLines[i].Visible = false
		end

		local dotIdx = 1
		for _, dPos in ipairs(dotPts) do
			if dPos and dotIdx <= #VP.JointDots then
				local uvD, okD = projectToPreview(dPos)
				if okD then
					VP.JointDots[dotIdx].Position = UDim2.fromScale(uvD.X, uvD.Y)
					VP.JointDots[dotIdx].BackgroundColor3 = curColor
					VP.JointDots[dotIdx].Visible = true
					dotIdx = dotIdx + 1
				end
			end
		end
		for i = dotIdx, #VP.JointDots do
			VP.JointDots[i].Visible = false
		end
	end

	RunService.RenderStepped:Connect(function()
		if not VP.Window or not VP.Window.Parent then return end
		if not VP.active or not VP.Window.Visible then return end
		if not VP.model or not VP.root or not VP.model.Parent then
			setupPreviewCharacter()
			if not VP.model or not VP.root then return end
		end

		VP.model:PivotTo(CFrame.new(0, VP.baseY, 0) * CFrame.Angles(0, VP.rot, 0))

		local totalScale = (PanelScale and PanelScale.Scale or 1) * (VP.Scale and VP.Scale.Scale or 1)
		if totalScale < 0.01 then totalScale = 1 end
		local ovW = VP.Overlay.AbsoluteSize.X / totalScale
		local ovH = VP.Overlay.AbsoluteSize.Y / totalScale
		if ovW <= 2 or ovH <= 2 then return end

		local minU, maxU, minV, maxV = 1, 0, 1, 0
		local hasBounds = false
		for _, part in ipairs(VP.bodyParts) do
			if part and part.Parent then
				local cf = part.CFrame
				local pos = cf.Position
				local rx = cf.RightVector * (part.Size.X * 0.5)
				local ry = cf.UpVector * (part.Size.Y * 0.5)
				local rz = cf.LookVector * (part.Size.Z * 0.5)
				for sx = -1, 1, 2 do
					for sy = -1, 1, 2 do
						for sz = -1, 1, 2 do
							local uv, ok = projectToPreview(pos + rx * sx + ry * sy + rz * sz)
							if ok then
								if uv.X < minU then minU = uv.X end
								if uv.X > maxU then maxU = uv.X end
								if uv.Y < minV then minV = uv.Y end
								if uv.Y > maxV then maxV = uv.Y end
								hasBounds = true
							end
						end
					end
				end
			end
		end

		if not hasBounds or maxU <= minU or maxV <= minV then
			VP.BoxFrame.Visible = false
			VP.GlowAura.Visible = false
			VP.TracerLine.Visible = false
			VP.HeadDot.Visible = false
			VP.SonarRing.Visible = false
			VP.DroppedLabel.Visible = false
			VP.ArrowIndicator.Visible = false
			for _, l in ipairs(VP.SkeletonLines) do l.Visible = false end
			for _, d in ipairs(VP.JointDots) do d.Visible = false end
			return
		end

		local floorV = math.clamp(maxV, 0.2, 0.95)
		VP.GroundLine.Position = UDim2.new(0, 0, floorV, 0)

		local bMinU = math.clamp(minU - 0.025, 0.04, 0.90)
		local bMaxU = math.clamp(maxU + 0.025, bMinU + 0.08, 0.96)
		local bMinV = math.clamp(minV - 0.014, 0.06, 0.90)
		local bMaxV = math.clamp(maxV + 0.008, bMinV + 0.10, 0.96)
		local bW = bMaxU - bMinU
		local bH = bMaxV - bMinV
		local centerU = (bMinU + bMaxU) * 0.5

		local curColor = (V and V.ESPColor) or Colors.Accent or Color3.fromRGB(255, 60, 60)
		local f = {
			esp = (V and V.ESP) == true,
			box = (V and V.ESPBox) == true,
			corner = (V and V.ESPCornerBox) == true,
			filled = (V and V.ESPFilled) == true,
			glow = (V and V.ESPGlow) == true,
			health = (V and V.ESPHealth) == true,
			pv = (V and V.ESPPV == true) or (HealthPV_Enabled == true),
			name = (V and V.ESPName) == true,
			dist = (V and V.ESPDist) == true,
			weapon = (V and V.ESPWeapon) == true,
			tracer = (V and V.ESPTracer) == true,
			skeleton = (V and V.ESPSkeleton) == true,
			bfLevel = (V and V.ESPBloxFruitsLevel) == true,
			bfFruit = (V and V.ESPBloxFruitsFruit) == true,
			dropped = (V and V.ESPDropped) == true,
			arrow = (V and V.ArrowESP) == true,
			sonar = (V and V.SoundSonar) == true,
		}

		VP.StatusLabel.Text = f.esp and "ESP ON" or "ESP OFF"
		VP.StatusLabel.TextColor3 = f.esp and Color3.fromRGB(80, 225, 125) or Color3.fromRGB(110, 110, 130)

		local hasBoxEl = f.box or f.corner or f.filled or f.health or f.pv or f.name or f.dist or f.weapon or f.bfLevel or f.bfFruit
		VP.BoxFrame.Visible = hasBoxEl
		if hasBoxEl then
			VP.BoxFrame.Position = UDim2.fromScale(bMinU, bMinV)
			VP.BoxFrame.Size = UDim2.fromScale(bW, bH)

			VP.BoxStroke.Enabled = f.box
			VP.BoxStroke.Color = curColor

			local cLen = math.clamp(math.floor(math.min(bW * ovW, bH * ovH) * 0.24), 8, 22)
			for _, ch in ipairs(VP.CornerH) do ch.Size = UDim2.new(0, cLen, 0, 2) end
			for _, cv in ipairs(VP.CornerV) do cv.Size = UDim2.new(0, 2, 0, cLen) end
			for _, corner in ipairs(VP.AllCorners) do
				corner.Visible = f.corner
				corner.BackgroundColor3 = curColor
			end

			VP.BoxFrame.BackgroundColor3 = curColor
			VP.BoxFrame.BackgroundTransparency = f.filled and 0.74 or 1

			local realHum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
			local curHp = realHum and math.floor(realHum.Health + 0.5) or 100
			local maxHp = realHum and math.max(realHum.MaxHealth, 1) or 100
			local hpPct = math.clamp(curHp / maxHp, 0, 1)
			local hpColor = Color3.fromRGB(math.floor(255 * (1 - hpPct)), math.floor(255 * hpPct), 65)

			VP.HealthBarBg.Visible = f.health
			if f.health then
				VP.HealthBarFill.Size = UDim2.new(1, 0, hpPct, 0)
				VP.HealthBarFill.Position = UDim2.new(0, 0, 1 - hpPct, 0)
				VP.HealthBarFill.BackgroundColor3 = hpColor
			end

			VP.HealthPvLabel.Visible = f.pv
			if f.pv then
				VP.HealthPvLabel.Text = tostring(curHp) .. " PV"
				VP.HealthPvLabel.TextColor3 = hpColor
				if (bMinU * ovW) >= 56 then
					VP.HealthPvLabel.Position = UDim2.new(0, f.health and -58 or -50, 0, -1)
					VP.HealthPvLabel.TextXAlignment = Enum.TextXAlignment.Right
				else
					VP.HealthPvLabel.Position = UDim2.new(0, f.health and -8 or 0, 1, 4)
					VP.HealthPvLabel.TextXAlignment = Enum.TextXAlignment.Left
				end
			end

			VP.NameLabel.Visible = f.name
			if f.name then
				VP.NameLabel.Text = tostring(LocalPlayer.Name)
				VP.NameLabel.TextColor3 = curColor
				VP.NameLabel.Position = UDim2.new(0.5, 0, 0, -19)
			end

			local topStack = f.name and -34 or -19
			VP.BFLevelLabel.Visible = f.bfLevel
			if f.bfLevel then
				VP.BFLevelLabel.Position = UDim2.new(0.5, 0, 0, topStack)
				topStack = topStack - 15
			end

			VP.BFFruitLabel.Visible = f.bfFruit
			if f.bfFruit then
				VP.BFFruitLabel.Position = UDim2.new(0.5, 0, 0, topStack)
			end

			local distBelow = false
			VP.DistLabel.Visible = f.dist
			if f.dist then
				VP.DistLabel.TextColor3 = curColor
				if ((1 - bMaxU) * ovW) >= 44 then
					VP.DistLabel.AnchorPoint = Vector2.new(0, 0)
					VP.DistLabel.Position = UDim2.new(1, 6, 0, -1)
					VP.DistLabel.TextXAlignment = Enum.TextXAlignment.Left
				else
					distBelow = true
					VP.DistLabel.AnchorPoint = Vector2.new(0.5, 0)
					VP.DistLabel.Position = UDim2.new(0.5, 0, 1, 4)
					VP.DistLabel.TextXAlignment = Enum.TextXAlignment.Center
				end
			end

			VP.WeaponLabel.Visible = f.weapon
			if f.weapon then
				local heldTool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
				VP.WeaponLabel.Text = heldTool and ("[" .. heldTool.Name .. "]") or "[Knife]"
				VP.WeaponLabel.TextColor3 = curColor
				VP.WeaponLabel.Position = UDim2.new(0.5, 0, 1, distBelow and 20 or 5)
			end
		end

		VP.GlowAura.Visible = f.glow
		if f.glow then
			VP.GlowAura.Position = UDim2.fromScale(bMinU - 0.06, bMinV - 0.05)
			VP.GlowAura.Size = UDim2.fromScale(bW + 0.12, bH + 0.10)
			VP.GlowAura.ImageColor3 = curColor
		end

		if VP.lastGlow ~= f.glow or VP.lastGlowCol ~= curColor then
			VP.lastGlow = f.glow
			VP.lastGlowCol = curColor
			for _, sp in ipairs(VP.glowParts) do
				if sp and sp.Parent then
					sp.Transparency = f.glow and 0 or 1
					sp.Color = curColor
					local sm = sp:FindFirstChildOfClass("SpecialMesh")
					if sm then
						sm.VertexColor = Vector3.new(curColor.R, curColor.G, curColor.B)
					end
				end
			end
		end

		VP.DroppedLabel.Visible = f.dropped
		if f.dropped then
			VP.DroppedLabel.Position = UDim2.new(math.clamp(bMaxU + 0.07, 0.72, 0.88), 0, floorV, -3)
		end

		VP.ArrowIndicator.Visible = f.arrow
		if f.arrow then
			VP.ArrowIndicator.ImageColor3 = curColor
		end

		VP.SonarRing.Visible = f.sonar
		if f.sonar then
			local phase = (tick() % 1.1) / 1.1
			VP.SonarRing.Position = UDim2.fromScale(centerU, floorV)
			VP.SonarRing.Size = UDim2.fromScale(0.12 + phase * 0.62, 0.028 + phase * 0.11)
			VP.SonarRingStroke.Color = curColor
			VP.SonarRingStroke.Transparency = 0.15 + phase * 0.85
		end

		if f.tracer then
			local originMode = (V and V.ESPTracerOrigin) or "Bottom"
			local startUV = Vector2.new(0.5, 1.0)
			if originMode == "Center" then
				startUV = Vector2.new(0.5, 0.5)
			elseif originMode == "Mouse" or originMode == "Top" then
				local mouseOk = false
				pcall(function()
					local guiInset = PreviewGuiService:GetGuiInset()
					local mPos = UserInputService:GetMouseLocation() - guiInset
					local oPos = VP.Overlay.AbsolutePosition
					local oSize = VP.Overlay.AbsoluteSize
					if oSize.X > 1 and oSize.Y > 1 then
						local mu = (mPos.X - oPos.X) / oSize.X
						local mv = (mPos.Y - oPos.Y) / oSize.Y
						if mu >= 0 and mu <= 1 and mv >= 0 and mv <= 1 then
							startUV = Vector2.new(mu, mv)
							mouseOk = true
						end
					end
				end)
				if not mouseOk then
					startUV = Vector2.new(0.5, 0.02)
				end
			end
			update2DLineUV(VP.TracerLine, startUV, Vector2.new(centerU, bMaxV), 1.8, curColor, ovW, ovH)
		else
			VP.TracerLine.Visible = false
		end

		if f.skeleton and VP.model then
			updatePreviewSkeleton(curColor, ovW, ovH)
		else
			VP.HeadDot.Visible = false
			for _, l in ipairs(VP.SkeletonLines) do l.Visible = false end
			for _, d in ipairs(VP.JointDots) do d.Visible = false end
		end
	end)
end
initVisualPreview()
end


minimized = false
panelPos = defaultWindowPos
currentCategory = "Me"
railButtons = {}

function switchCategory(key)
	currentCategory = key
	if SearchBox and SearchBox.Text ~= "" then
		SearchBox.Text = ""
		if ClearSearchBtn then ClearSearchBtn.Visible = false end
		for _, item in ipairs(AllRegisteredCards) do
			if item.card and item.origParent then
				if item.card.Parent ~= item.origParent then
					item.card.Parent = item.origParent
				end
				local restoredOrder = item.origOrder
				if not restoredOrder or restoredOrder <= 0 then
					pcall(function() restoredOrder = item.card:GetAttribute("NebulaOrigOrder") end)
				end
				item.card.LayoutOrder = restoredOrder or 1
				item.card.Visible = true
			end
		end
		if SearchPanel then SearchPanel.Visible = false end
	end
	for name, p in pairs(panels) do
		if name == key then
			p.Visible = true
			p.Position = UDim2.new(0, 24, 0, 12)
			CreateTween(p, {Position = UDim2.new(0, 12, 0, 12)}, 0.25, Enum.EasingStyle.Quart)
			if key == "Joueur" and _G.refreshPlayerList then
				pcall(_G.refreshPlayerList)
			end
		else
			p.Visible = false
		end
	end
	for _, cat in ipairs(categories) do
		local data = railButtons[cat.key]
		if data then
			local isActive = (cat.key == key)
			local btn = data.btn
			local icon = btn:FindFirstChildOfClass("ImageLabel")
			if isActive then
				CreateTween(btn, {BackgroundColor3 = Colors.AccentDark, BackgroundTransparency = 0}, 0.2)
				if icon then CreateTween(icon, {ImageColor3 = Colors.Accent, ImageTransparency = 0}, 0.2) end
			else
				CreateTween(btn, {BackgroundTransparency = 1}, 0.2)
				if icon then CreateTween(icon, {ImageColor3 = Colors.Text, ImageTransparency = 0.15}, 0.2) end
			end
		end
	end
	PanelTitle.Text = key
	if key == "Visuel" then
		setVisualPreviewVisible(true)
	else
		setVisualPreviewVisible(false)
	end
end

function createCategoryButton(cat, index, parentContainer)
	local btn = Instance.new("ImageButton")
	btn.Name = cat.key
	btn.Size = UDim2.new(0, 44, 0, 44)
	btn.BackgroundColor3 = (cat.key == currentCategory) and Colors.AccentDark or Colors.Background
	btn.BackgroundTransparency = (cat.key == currentCategory) and 0 or 1
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = false
	btn.LayoutOrder = index
	btn.ZIndex = 8
	btn.Parent = parentContainer

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 12)
	btnCorner.Parent = btn

	local btnScale = Instance.new("UIScale")
	btnScale.Scale = 1
	btnScale.Parent = btn

	local iconId = CategoryIcons[cat.key] or "rbxassetid://7733964719"
	local icon = Instance.new("ImageLabel")
	icon.Size = UDim2.new(0, 22, 0, 22)
	icon.Position = UDim2.new(0.5, -11, 0.5, -11)
	icon.BackgroundTransparency = 1
	icon.Image = iconId
	icon.ImageColor3 = (cat.key == currentCategory) and Colors.Accent or Colors.Text
	icon.ImageTransparency = (cat.key == currentCategory) and 0 or 0.15
	icon.ZIndex = 9
	icon.Parent = btn

	btn.MouseEnter:Connect(function()
		if cat.key ~= currentCategory then
			CreateTween(btnScale, {Scale = 1.06}, 0.15)
			CreateTween(btn, {BackgroundTransparency = 0.7, BackgroundColor3 = Colors.Card}, 0.15)
			CreateTween(icon, {ImageColor3 = Color3.fromRGB(255, 255, 255), ImageTransparency = 0}, 0.15)
		end
	end)
	btn.MouseLeave:Connect(function()
		if cat.key ~= currentCategory then
			CreateTween(btnScale, {Scale = 1}, 0.15)
			CreateTween(btn, {BackgroundTransparency = 1}, 0.15)
			CreateTween(icon, {ImageColor3 = Colors.Text, ImageTransparency = 0.15}, 0.15)
		end
	end)
	btn.MouseButton1Click:Connect(function()
		playClick()
		CreateTween(btnScale, {Scale = 0.88}, 0.1)
		task.delay(0.1, function() CreateTween(btnScale, {Scale = 1}, 0.2, Enum.EasingStyle.Back) end)
		switchCategory(cat.key)
	end)

	railButtons[cat.key] = { btn = btn, index = index }
	return btn
end

for index, cat in ipairs(categories) do
	createCategoryButton(cat, index, NavScroll)
	createPanel(cat.key)
end

ContentFrames = {}
for _, cat in ipairs(categories) do
	ContentFrames[cat.key] = panels[cat.key]
end

activeNSlider = nil

function createToggle(name, default, callback, parent, configKey)
	local card = createCard(parent, 0, 46)

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -75, 1, 0)
	title.Position = UDim2.new(0, 14, 0, 0)
	title.BackgroundTransparency = 1
	title.RichText = true
	title.Text = name
	title.TextColor3 = Colors.Text
	title.Font = Enum.Font.GothamMedium
	title.TextSize = 12
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.ZIndex = 9
	title.Parent = card

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, 22, 0, 22)
	btn.Position = UDim2.new(1, -36, 0.5, -11)
	btn.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
	btn.BorderSizePixel = 0
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.ZIndex = 10
	btn.Parent = card

	local btnScale = Instance.new("UIScale")
	btnScale.Scale = 1
	btnScale.Parent = btn

	local bCorner = Instance.new("UICorner")
	bCorner.CornerRadius = UDim.new(0, 6)
	bCorner.Parent = btn

	local bStroke = Instance.new("UIStroke")
	bStroke.Color = Colors.Border
	bStroke.Thickness = 1
	bStroke.Parent = btn

	local enabled = default or false
	if configKey then
		if V[configKey] ~= nil then
			enabled = (V[configKey] == true)
		else
			V[configKey] = enabled
		end
	end

	local function updateBoxVisual(val)
		if val then
			CreateTween(btn, {BackgroundColor3 = Colors.Accent}, 0.2)
			CreateTween(bStroke, {Color = Colors.AccentLight}, 0.2)
			CreateTween(title, {TextColor3 = Colors.Text}, 0.2)
		else
			CreateTween(btn, {BackgroundColor3 = Color3.fromRGB(24, 24, 28)}, 0.2)
			CreateTween(bStroke, {Color = Colors.Border}, 0.2)
			CreateTween(title, {TextColor3 = Colors.TextDim}, 0.2)
		end
	end

	updateBoxVisual(enabled)

	local function setToggleState(value)
		enabled = (value == true)
		if configKey then V[configKey] = enabled end
		updateBoxVisual(enabled)
		local ok, err = pcall(callback, enabled)
		if _G.reportOptionResult then
			_G.reportOptionResult(name, ok, err)
		end
	end

	local function toggleState()
		CreateTween(btnScale, {Scale = 0.78}, 0.08)
		task.delay(0.08, function()
			CreateTween(btnScale, {Scale = 1.12}, 0.12, Enum.EasingStyle.Back)
			task.delay(0.12, function() CreateTween(btnScale, {Scale = 1.0}, 0.1) end)
		end)
		setToggleState(not enabled)
	end

	btn.MouseButton1Click:Connect(function()
		pcall(function() GuiService.SelectedObject = nil end)
		playClick()
		toggleState()
	end)

	if configKey then
		ConfigRegistry[configKey] = setToggleState
	end

	registerSearchCard(card, name, parent)
	return card, setToggleState, toggleState
end

function createSlider(name, min, max, default, callback, parent, configKey)
	local card = createCard(parent, 0, 52)

	if configKey then
		if V[configKey] ~= nil and type(V[configKey]) == "number" then
			default = math.clamp(V[configKey], min, max)
		else
			V[configKey] = default
		end
	end
	default = math.clamp(default, min, max)

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(0.6, -10, 0, 18)
	title.Position = UDim2.new(0, 14, 0, 6)
	title.BackgroundTransparency = 1
	title.Text = name
	title.TextColor3 = Colors.Text
	title.Font = Enum.Font.GothamMedium
	title.TextSize = 12
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.ZIndex = 8
	title.Parent = card

	local valBox = Instance.new("Frame")
	valBox.Size = UDim2.new(0, 48, 0, 20)
	valBox.Position = UDim2.new(1, -62, 0, 6)
	valBox.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
	valBox.BorderSizePixel = 0
	valBox.ZIndex = 8
	valBox.Parent = card

	local valCorner = Instance.new("UICorner")
	valCorner.CornerRadius = UDim.new(0, 5)
	valCorner.Parent = valBox

	local valStroke = Instance.new("UIStroke")
	valStroke.Color = Colors.Border
	valStroke.Thickness = 1
	valStroke.Parent = valBox

	local valLbl = Instance.new("TextLabel")
	valLbl.Size = UDim2.new(1, 0, 1, 0)
	valLbl.BackgroundTransparency = 1
	valLbl.Text = tostring(default)
	valLbl.TextColor3 = Colors.Text
	valLbl.Font = Enum.Font.GothamBold
	valLbl.TextSize = 10
	valLbl.ZIndex = 9
	valLbl.Parent = valBox

	local track = Instance.new("Frame")
	track.Size = UDim2.new(1, -28, 0, 4)
	track.Position = UDim2.new(0, 14, 0, 36)
	track.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
	track.BorderSizePixel = 0
	track.ZIndex = 8
	track.Parent = card

	local trkCorner = Instance.new("UICorner")
	trkCorner.CornerRadius = UDim.new(1, 0)
	trkCorner.Parent = track

	local initPct = math.clamp((default - min) / (max - min), 0, 1)
	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(initPct, 0, 1, 0)
	fill.BackgroundColor3 = Colors.Accent
	fill.BorderSizePixel = 0
	fill.ZIndex = 9
	fill.Parent = track

	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(1, 0)
	fillCorner.Parent = fill

	local thumb = Instance.new("Frame")
	thumb.Size = UDim2.new(0, 12, 0, 12)
	thumb.Position = UDim2.new(1, -6, 0.5, -6)
	thumb.BackgroundColor3 = Colors.Accent
	thumb.BorderSizePixel = 0
	thumb.ZIndex = 10
	thumb.Parent = fill

	local thumbScale = Instance.new("UIScale")
	thumbScale.Scale = 1
	thumbScale.Parent = thumb

	local thumbCorner = Instance.new("UICorner")
	thumbCorner.CornerRadius = UDim.new(1, 0)
	thumbCorner.Parent = thumb

	local thumbGlow = Instance.new("UIStroke")
	thumbGlow.Color = Colors.AccentDark
	thumbGlow.Thickness = 2
	thumbGlow.Parent = thumb

	local function updateFromX(x)
		local trackPos = track.AbsolutePosition.X
		local trackWidth = track.AbsoluteSize.X
		if trackWidth <= 0 then return end
		local pct = math.clamp((x - trackPos) / trackWidth, 0, 1)
		local value = math.floor(min + pct * (max - min))
		valLbl.Text = tostring(value)
		fill.Size = UDim2.new(pct, 0, 1, 0)
		if configKey then V[configKey] = value end
		pcall(callback, value)
	end

	track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			activeNSlider = updateFromX
			CreateTween(thumbScale, {Scale = 1.3}, 0.15, Enum.EasingStyle.Back)
			CreateTween(valStroke, {Color = Colors.Accent}, 0.2)
			updateFromX(input.Position.X)
		end
	end)

	registerSearchCard(card, name, parent)

	local function setSliderValue(val)
		local clamped = math.clamp(val, min, max)
		local pct = math.clamp((clamped - min) / (max - min), 0, 1)
		valLbl.Text = tostring(clamped)
		fill.Size = UDim2.new(pct, 0, 1, 0)
		if configKey then V[configKey] = clamped end
		pcall(callback, clamped)
	end

	if configKey then
		ConfigRegistry[configKey] = setSliderValue
	end

	return card, updateFromX, setSliderValue
end

function createButton(name, callback, parent, customBtnText, isDanger)
	local card = createCard(parent, 0, 44)

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -90, 1, 0)
	title.Position = UDim2.new(0, 14, 0, 0)
	title.BackgroundTransparency = 1
	title.Text = name
	title.TextColor3 = Colors.Text
	title.Font = Enum.Font.GothamMedium
	title.TextSize = 12
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.ZIndex = 8
	title.Parent = card

	local isUnload = isDanger or (string.find(string.lower(name), "unload") ~= nil) or (customBtnText and string.lower(customBtnText) == "unload")
	local btnLabel = customBtnText or (isUnload and "Unload" or "Lancer")

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, 72, 0, 26)
	btn.Position = UDim2.new(1, -84, 0.5, -13)
	btn.BackgroundColor3 = isUnload and Color3.fromRGB(42, 18, 22) or Color3.fromRGB(24, 24, 28)
	btn.BorderSizePixel = 0
	btn.Text = btnLabel
	btn.TextColor3 = isUnload and Color3.fromRGB(255, 75, 75) or Colors.Text
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 10
	btn.AutoButtonColor = false
	btn.ZIndex = 9
	btn.Parent = card

	local btnScale = Instance.new("UIScale")
	btnScale.Scale = 1
	btnScale.Parent = btn

	local bCorner = Instance.new("UICorner")
	bCorner.CornerRadius = UDim.new(0, 7)
	bCorner.Parent = btn

	local bStroke = Instance.new("UIStroke")
	bStroke.Color = isUnload and Color3.fromRGB(150, 35, 45) or Colors.Border
	bStroke.Thickness = 1
	bStroke.Parent = btn

	btn.MouseEnter:Connect(function()
		CreateTween(btnScale, {Scale = 1.04}, 0.15)
		if isUnload then
			CreateTween(btn, {BackgroundColor3 = Color3.fromRGB(215, 45, 55), TextColor3 = Color3.fromRGB(255, 255, 255)}, 0.15)
		else
			CreateTween(btn, {BackgroundColor3 = Color3.fromRGB(32, 32, 40)}, 0.15)
			CreateTween(bStroke, {Color = Colors.BorderActive}, 0.15)
		end
	end)
	btn.MouseLeave:Connect(function()
		CreateTween(btnScale, {Scale = 1}, 0.15)
		if isUnload then
			CreateTween(btn, {BackgroundColor3 = Color3.fromRGB(42, 18, 22), TextColor3 = Color3.fromRGB(255, 75, 75)}, 0.15)
		else
			CreateTween(btn, {BackgroundColor3 = Color3.fromRGB(24, 24, 28)}, 0.15)
			CreateTween(bStroke, {Color = Colors.Border}, 0.15)
		end
	end)
	btn.MouseButton1Down:Connect(function()
		CreateTween(btnScale, {Scale = 0.94}, 0.1)
		CreateTween(btn, {BackgroundColor3 = Colors.AccentDark}, 0.1)
	end)
	btn.MouseButton1Up:Connect(function()
		CreateTween(btnScale, {Scale = 1.04}, 0.15, Enum.EasingStyle.Back)
		CreateTween(btn, {BackgroundColor3 = Color3.fromRGB(32, 32, 40)}, 0.15)
		pcall(function() GuiService.SelectedObject = nil end)
		playClick()
		if callback then
			local ok, err = pcall(callback)
			if _G.reportOptionResult then
				_G.reportOptionResult(name, ok, err)
			end
		end
	end)

	registerSearchCard(card, name, parent)
	return card, btn
end

function createLabel(text, parent)
	local Label = Instance.new("TextLabel")
	Label.Size = UDim2.new(1, 0, 0, 22)
	Label.BackgroundTransparency = 1
	Label.Text = text
	Label.TextColor3 = Colors.TextMuted
	Label.Font = Enum.Font.GothamBold
	Label.TextSize = 10
	Label.TextXAlignment = Enum.TextXAlignment.Left
	local assignedOrder = getNextLayoutOrder(parent)
	Label.LayoutOrder = assignedOrder
	pcall(function() Label:SetAttribute("NebulaOrigOrder", assignedOrder) end)
	Label.ZIndex = 8
	Label.Parent = parent
	return Label
end

nSliderMoveConn = UserInputService.InputChanged:Connect(function(input)
	if activeNSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		activeNSlider(input.Position.X)
	end
end)
nSliderEndConn = UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		activeNSlider = nil
	end
end)

menuOpen = true
isTogglingMenu = false

function toggleMenu(forceState)
	if isTogglingMenu then return end
	isTogglingMenu = true
	task.delay(0.25, function() isTogglingMenu = false end)

	if forceState ~= nil then
		menuOpen = forceState
	else
		menuOpen = not menuOpen
	end

	if menuOpen then
		Panel.Visible = true
		if currentCategory == "Visuel" then
			setVisualPreviewVisible(true)
		end
		if BubblesContainer and V and V.BubblesEnabled then
			BubblesContainer.Visible = true
		end
		if BackgroundDimmer then
			if V and (V.DimmerEnabled ~= false) then
				BackgroundDimmer.Visible = true
				local targetTrans = 1 - ((V and V.DimmerOpacity or 80) / 100)
				CreateTween(BackgroundDimmer, {BackgroundTransparency = targetTrans}, 0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
			else
				BackgroundDimmer.Visible = false
				BackgroundDimmer.BackgroundTransparency = 1
			end
		end
		PanelScale.Scale = 0.72
		Panel.Position = UDim2.new(
			savedWindowPos.X.Scale,
			savedWindowPos.X.Offset,
			savedWindowPos.Y.Scale,
			savedWindowPos.Y.Offset + 45
		)
		CreateTween(PanelScale, {Scale = 1}, 0.38, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		CreateTween(Panel, {Position = savedWindowPos}, 0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	else
		setVisualPreviewVisible(false)
		if BackgroundDimmer then
			local tweenDim = CreateTween(BackgroundDimmer, {BackgroundTransparency = 1}, 0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
			tweenDim.Completed:Connect(function()
				if not menuOpen and BackgroundDimmer then
					BackgroundDimmer.Visible = false
					BackgroundDimmer.BackgroundTransparency = 1
				end
			end)
		end
		CreateTween(PanelScale, {Scale = 0.75}, 0.24, Enum.EasingStyle.Back, Enum.EasingDirection.In)
		local tweenPos = CreateTween(Panel, {
			Position = UDim2.new(
				savedWindowPos.X.Scale,
				savedWindowPos.X.Offset,
				savedWindowPos.Y.Scale,
				savedWindowPos.Y.Offset + 40
			)
		}, 0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
		tweenPos.Completed:Connect(function()
			if not menuOpen then
				Panel.Visible = false
				if BubblesContainer then
					BubblesContainer.Visible = false
				end
				if BackgroundDimmer then
					BackgroundDimmer.Visible = false
					BackgroundDimmer.BackgroundTransparency = 1
				end
			end
		end)
	end
end
_G.togglePearlMenu = toggleMenu

dragging = false
dragInput, dragStart, startPos = nil, nil, nil

function updateDrag(input)
	local delta = input.Position - dragStart
	savedWindowPos = UDim2.new(
		startPos.X.Scale,
		startPos.X.Offset + delta.X,
		startPos.Y.Scale,
		startPos.Y.Offset + delta.Y
	)
	Panel.Position = savedWindowPos
end

function enableDrag(frame)
	frame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = Panel.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	frame.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)
end

enableDrag(TopBar)
enableDrag(Sidebar)

dragConn = UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		updateDrag(input)
	end
end)

bubbleRenderConn = RunService.RenderStepped:Connect(function(dt)
	if BubblesContainer and BubblesContainer.Visible then
		local t = tick()
		for _, b in ipairs(bubbles) do
			b.y = b.y + b.speed * dt
			if b.y > 1.05 then
				b.y = -0.05
				b.x = math.random()
			end
			local curX = b.x + math.sin(t * b.swaySpeed + b.offset) * b.swayAmp
			b.frame.Position = UDim2.new(curX, 0, b.y, 0)
		end
	end
end)

function performFullUnload()
    pcall(function() RunService:UnbindFromRenderStep("PearlAimlock") end)
    pcall(function() RunService:UnbindFromRenderStep("PearlAimlockUpdate") end)
    pcall(function() RunService:UnbindFromRenderStep("PearlFreecam") end)
    local pg = getSafeGuiParent()
    if pg then
        local ci = pg:FindFirstChild("PearlConfigInspector")
        if ci then pcall(function() ci:Destroy() end) end
    end

    if espPreviewConn then espPreviewConn:Disconnect(); espPreviewConn = nil end
    _G.Aimlock_Enabled = false
    _G.Aimlock_IsHeld = false
    _G.Aimlock_ShowFOV = false
    if _G.PearlAimlockConn then pcall(function() _G.PearlAimlockConn:Disconnect() _G.PearlAimlockConn = nil end) end
    if _G.PearlAimlockInputBeganConn then pcall(function() _G.PearlAimlockInputBeganConn:Disconnect() _G.PearlAimlockInputBeganConn = nil end) end
    if _G.PearlAimlockInputEndedConn then pcall(function() _G.PearlAimlockInputEndedConn:Disconnect() _G.PearlAimlockInputEndedConn = nil end) end
    if SilentAimCircle then
        pcall(function()
            SilentAimCircle.Visible = false
            if SilentAimCircle.Remove then SilentAimCircle:Remove()
            elseif SilentAimCircle.Destroy then SilentAimCircle:Destroy() end
            SilentAimCircle = nil
        end)
    end

    pcall(function()
        if V then
            if V.Fly and stopFly then pcall(stopFly) end
            if V.DesyncFly and stopDesyncFly then pcall(stopDesyncFly) end
            if V.Noclip and stopNoclip then pcall(stopNoclip) end
            if V.Invis and toggleInvisibility then pcall(function() toggleInvisibility(false) end) end
            if V.NoAnim and disableNoAnim then pcall(disableNoAnim) end
            if V.Flinging and stopFling then pcall(stopFling) end
            if stopSpectate then pcall(stopSpectate) end
            if _G.stopSpectate then pcall(_G.stopSpectate) end
            if _G.destroySpectatorWindow then pcall(_G.destroySpectatorWindow) end
            if V then V.SpectatorList = false end
            if V.InfRange and toggleInfiniteRange then pcall(function() toggleInfiniteRange(false) end) end
            if V.FPSBoost and toggleFPSBooster then pcall(function() toggleFPSBooster(false) end) end
            if V.Fullbright and toggleFullbright then pcall(function() toggleFullbright(false) end) end
            if V.NoFog and toggleNoFog then pcall(function() toggleNoFog(false) end) end
            if _G.stopAutoCompleteJolly then pcall(_G.stopAutoCompleteJolly) end
            if V.ViewMonster and _G.toggleViewMonster then pcall(function() _G.toggleViewMonster(false) end) end
            if V.KeyDoorESP and _G.toggleKeyDoorESP then pcall(function() _G.toggleKeyDoorESP(false) end) end
            if V.ClickTP and toggleClickTP then pcall(function() toggleClickTP(false) end) end
            if V.Godmode and toggleGodmode then pcall(function() toggleGodmode(false) end) end
            if V.Ghost and toggleGhost then pcall(function() toggleGhost(false) end) end
            if V.Freecam and SetFreecamToggle then pcall(function() SetFreecamToggle(false) end) end
            V.Fly = false
            V.DesyncFly = false
            V.Noclip = false
            V.Invis = false
            V.NoAnim = false
            V.Flinging = false
            V.Spectate = false
            V.InfRange = false
            V.FPSBoost = false
            V.Fullbright = false
            V.ClickTP = false
            V.Godmode = false
            V.Ghost = false
            V.Freecam = false
            V.Force3rd = false
            V.HitboxExtender = false
            V.AutoBhop = false
            V.InfiniteStamina = false
            V.AntiVoid = false
            V.AntiRagdoll = false
V.AirWalk = false
V.KillAll = false
            V.AntiFling = false
            V.SpeedEnabled = false
            V.JumpEnabled = false
            V.CFrameSpeed = false
        end
    end)

    pcall(function()
        if godmodeCharConn then godmodeCharConn:Disconnect(); godmodeCharConn = nil end
        if godmodeHealthConn then godmodeHealthConn:Disconnect(); godmodeHealthConn = nil end
        if godmodeStateConn then godmodeStateConn:Disconnect(); godmodeStateConn = nil end
        if V and V.GodmodeConn then V.GodmodeConn:Disconnect(); V.GodmodeConn = nil end
        if V and V.GhostConn then V.GhostConn:Disconnect(); V.GhostConn = nil end
        if V and V.SuperJumpConn then V.SuperJumpConn:Disconnect(); V.SuperJumpConn = nil end
        if V and V.OffScreenConn then V.OffScreenConn:Disconnect(); V.OffScreenConn = nil end
        if V and V.SitAirConn then V.SitAirConn:Disconnect(); V.SitAirConn = nil end
        if V and V.GrappleTool then
            if V.GrappleTool.Parent == LocalPlayer.Character or V.GrappleTool.Parent == LocalPlayer.Backpack then
                V.GrappleTool:Destroy()
            end
            V.GrappleTool = nil
        end
        if cleanupOffScreenArrows then cleanupOffScreenArrows() end
        if V and V.Force3rdConn then V.Force3rdConn:Disconnect(); V.Force3rdConn = nil end
        if V and V.FlyNoclipConn then V.FlyNoclipConn:Disconnect(); V.FlyNoclipConn = nil end
        if V and V.DesyncFlyNoclipConn then V.DesyncFlyNoclipConn:Disconnect(); V.DesyncFlyNoclipConn = nil end
        if V and V.FreecamConn then V.FreecamConn:Disconnect(); V.FreecamConn = nil end
        if V and V.FreecamInputConn then V.FreecamInputConn:Disconnect(); V.FreecamInputConn = nil end
        if V and V.FreecamMenuConn then V.FreecamMenuConn:Disconnect(); V.FreecamMenuConn = nil end
        if V and V.FreecamTeleportConn then V.FreecamTeleportConn:Disconnect(); V.FreecamTeleportConn = nil end
        if V and V.FreecamTeleportConnEnd then V.FreecamTeleportConnEnd:Disconnect(); V.FreecamTeleportConnEnd = nil end
        if V and V.InvisConn then V.InvisConn:Disconnect(); V.InvisConn = nil end
        if _G.cleanupCloneInvis then pcall(_G.cleanupCloneInvis) end
        if _G.cleanupGhostDesync then pcall(_G.cleanupGhostDesync) end
        if _G.cleanupPearlSkyDome then pcall(_G.cleanupPearlSkyDome) end
        if _G.cleanupPearlWebDex then pcall(_G.cleanupPearlWebDex) end
        if V then V.WebDexCancel = true end
        if V then V.GhostDesync = false end
        if V and V.NoAnimConn then V.NoAnimConn:Disconnect(); V.NoAnimConn = nil end
        if V and V.SpecConn then V.SpecConn:Disconnect(); V.SpecConn = nil end
        if V and V.FlingConn then V.FlingConn:Disconnect(); V.FlingConn = nil end
        if V and V.AntiRagdollConn then V.AntiRagdollConn:Disconnect(); V.AntiRagdollConn = nil end
        if V and V.AntiFlingConn then V.AntiFlingConn:Disconnect(); V.AntiFlingConn = nil end
        if V and V.AntiVoidConn then V.AntiVoidConn:Disconnect(); V.AntiVoidConn = nil end
        if setupInfiniteStamina then pcall(function() setupInfiniteStamina(false) end) end
        if V and V.InfiniteStaminaConn then V.InfiniteStaminaConn:Disconnect(); V.InfiniteStaminaConn = nil end
        if disconnectRobloxChat then pcall(disconnectRobloxChat) end
        if V and V.HitboxConn then V.HitboxConn:Disconnect(); V.HitboxConn = nil end
        if V and V.BhopConn then V.BhopConn:Disconnect(); V.BhopConn = nil end
        if V and V.AttachConn then V.AttachConn:Disconnect(); V.AttachConn = nil end
        if V and V.SpinConn then V.SpinConn:Disconnect(); V.SpinConn = nil end
        if V and V.InfRangeConn then V.InfRangeConn:Disconnect(); V.InfRangeConn = nil end
        if V and V.FPSConn then V.FPSConn:Disconnect(); V.FPSConn = nil end
        if V and V.AutoRejoinConn then V.AutoRejoinConn:Disconnect(); V.AutoRejoinConn = nil end
                if V and V.UnifiedInputConn then V.UnifiedInputConn:Disconnect(); V.UnifiedInputConn = nil end
        if V and V.InspectorClickConn then V.InspectorClickConn:Disconnect(); V.InspectorClickConn = nil end
        if movementConn then movementConn:Disconnect(); movementConn = nil end
        if antiAfkConn then antiAfkConn:Disconnect(); antiAfkConn = nil end
        if bubbleRenderConn then bubbleRenderConn:Disconnect(); bubbleRenderConn = nil end
        if dragConn then dragConn:Disconnect(); dragConn = nil end
        if resizeChangedConn then resizeChangedConn:Disconnect(); resizeChangedConn = nil end
        if resizeEndedConn then resizeEndedConn:Disconnect(); resizeEndedConn = nil end
        if nSliderMoveConn then nSliderMoveConn:Disconnect(); nSliderMoveConn = nil end
        if nSliderEndConn then nSliderEndConn:Disconnect(); nSliderEndConn = nil end

        pcall(function() RunService:UnbindFromRenderStep("PearlAimlockUpdate") end)
        if _G.PearlAimlockConn then _G.PearlAimlockConn:Disconnect(); _G.PearlAimlockConn = nil end
        if _G.PearlAimlockInputBeganConn then _G.PearlAimlockInputBeganConn:Disconnect(); _G.PearlAimlockInputBeganConn = nil end
        if _G.PearlAimlockInputEndedConn then _G.PearlAimlockInputEndedConn:Disconnect(); _G.PearlAimlockInputEndedConn = nil end
        _G.Aimlock_Enabled = false
        _G.Aimlock_IsHeld = false
        if SilentAimCircle then
            pcall(function()
                SilentAimCircle.Visible = false
                SilentAimCircle:Remove()
            end)
            SilentAimCircle = nil
        end
        if V then
            V.Radar2D = false
            V.ArrowESP = false
            V.DangerWarning = false
        end
        if ArrowGui then pcall(function() ArrowGui:Destroy() end) end
        if cleanupArrowESP then pcall(cleanupArrowESP) end
        if _G.cleanupArrowESP then pcall(_G.cleanupArrowESP) end
        if cleanupRadar2D then pcall(cleanupRadar2D) end
        if _G.cleanupRadar2D then pcall(_G.cleanupRadar2D) end
        if toggleDangerWarning then pcall(function() toggleDangerWarning(false) end) end
        if cleanupSoundSonar then pcall(cleanupSoundSonar) end
        if _G.cleanupSoundSonar then pcall(_G.cleanupSoundSonar) end

        for _, conn in pairs(C and C.All or {}) do
            pcall(function() conn:Disconnect() end)
        end
        if C then C.All = {} end
        for _, conn in pairs(V and V.Connections or {}) do
            pcall(function() conn:Disconnect() end)
        end
        if V then V.Connections = {} end
    end)

    pcall(function()
        if V then V.ESP = false end
        if clearESP then clearESP() end
        if ClearESP then ClearESP() end
        if ESPGui then ESPGui:Destroy() end
        if _G.cleanupMonsterESP then pcall(_G.cleanupMonsterESP) end
        if _G.cleanupKeyDoorESP then pcall(_G.cleanupKeyDoorESP) end
        if _G.cleanupNoFog then pcall(_G.cleanupNoFog) end
        if _G.cleanupFullbright then pcall(_G.cleanupFullbright) end
    end)

    pcall(function()
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    hrp.Size = Vector3.new(2, 2, 1)
                    hrp.Transparency = 1
                    hrp.CanCollide = false
                end
                for _, desc in pairs(p.Character:GetDescendants()) do
                    if desc:IsA("Highlight") or desc:IsA("SelectionBox") or desc:IsA("BoxHandleAdornment") then
                        desc:Destroy()
                    end
                end
            end
        end
    end)

    pcall(function()
        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                hum.PlatformStand = false
                hum.AutoRotate = true
                hum.Sit = false
                local normalSpeed = _OrigWalkSpeed or (getBaseWalkSpeed and getBaseWalkSpeed(hum)) or 16
                hum.WalkSpeed = normalSpeed
                local normalJump = (_OrigJumpPower and _OrigJumpPower >= 50) and _OrigJumpPower or 50
                hum.JumpPower = normalJump
                if _OrigJumpHeight and _OrigJumpHeight > 0 then hum.JumpHeight = _OrigJumpHeight end
                if _OrigUseJumpPower ~= nil then hum.UseJumpPower = _OrigUseJumpPower end
                hum.RequiresNeck = true
                hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
                hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
                hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
                hum:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, true)
                hum:ChangeState(Enum.HumanoidStateType.GettingUp)
            end
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if hrp then
                hrp.Anchored = false
                pcall(function()
                    hrp.AssemblyLinearVelocity = Vector3.zero
                    hrp.AssemblyAngularVelocity = Vector3.zero
                end)
                for _, obj in pairs(hrp:GetChildren()) do
                    if obj:IsA("BodyGyro") or obj:IsA("BodyVelocity") or obj:IsA("BodyPosition") or obj:IsA("LinearVelocity") or obj:IsA("VectorForce") or obj:IsA("BodyAngularVelocity") then
                        obj:Destroy()
                    end
                end
            end
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.LocalTransparencyModifier = 0
                    if part.Name == "HumanoidRootPart" then
                        part.Transparency = 1
                        part.CanCollide = false
                    end
                end
            end
        end
    end)

    pcall(function()
        workspace.Gravity = 196.2
        local cam = workspace.CurrentCamera or Camera
        if cam then
            cam.FieldOfView = 70
            cam.CameraType = Enum.CameraType.Custom
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum then cam.CameraSubject = hum end
        end
        LocalPlayer.CameraMode = Enum.CameraMode.Classic
        LocalPlayer.CameraMaxZoomDistance = 128
        LocalPlayer.CameraMinZoomDistance = 0.5
        UserInputService.MouseBehavior = Enum.MouseBehavior.Default
        UserInputService.MouseIconEnabled = true
        pcall(function() GuiService.SelectedObject = nil end)
    end)

    pcall(function()
        if _OrigLighting then
            Lighting.GlobalShadows = _OrigLighting.GlobalShadows
            Lighting.Brightness = _OrigLighting.Brightness
            Lighting.Ambient = _OrigLighting.Ambient
            Lighting.OutdoorAmbient = _OrigLighting.OutdoorAmbient
            Lighting.FogEnd = _OrigLighting.FogEnd
            Lighting.FogStart = _OrigLighting.FogStart
            Lighting.ClockTime = _OrigLighting.ClockTime
            Lighting.ExposureCompensation = _OrigLighting.ExposureCompensation
        end
    end)

    pcall(function()
        if ScreenGui then ScreenGui:Destroy() end
    end)
    pcall(function()
        local searchRoots = {
            parentTarget,
            CoreGui,
            LocalPlayer and (LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:FindFirstChild("PlayerGui"))
        }
        for _, root in ipairs(searchRoots) do
            if root then
                pcall(function()
                    for _, child in ipairs(root:GetChildren()) do
                        if child:IsA("ScreenGui") and (
                            child.Name == "PearlTacticalRadar" or
                            child.Name == "PearlDangerWarning" or
                            child.Name == "PearlArrowGui" or
                            child.Name == "PearlSpectatorListGui" or
                            child.Name:find("Spectator") or
                            child.Name:find("Radar") or
                            child.Name == "PearlUpdateUI" or
                            child.Name == "PearlKeySystemUI" or
                            child.Name == "EternalFlick_GUI" or
                            child.Name == "PearlFreecamMenu" or
                            child.Name == "PearlFreecamCrosshair" or
                            child.Name == "PearlPlayerInspector" or
                            child.Name == "PearlESP" or
                            child.Name == "PearlMonsterESP" or
                            child.Name == "PearlKeyDoorESP" or
                            child.Name == "PearlMonsterWarningGui" or
                            child.Name == "PearlTPMiniGui"
                        ) then
                            child:Destroy()
                        end
                    end
                end)
            end
        end
    end)

    getgenv().BloxFruitsUILoaded = false
    _G.PearlLoaded = false
    _G.togglePearlMenu = nil
end
unloadMenu = performFullUnload
unloadPearl = performFullUnload

KEY_FILE = "Pearl_v2_" .. tostring(LocalPlayer.UserId) .. ".key"
VERIFIED_KEY_FILE = "Pearl_v2_verified_" .. tostring(LocalPlayer.UserId) .. ".key"
isKeyVerified = true
savedKeyOnDisk = nil
currentSessionToken = nil
activeValidationKey = nil
lastKeyGenTimestamp = 0
KEY_COOLDOWN_SECONDS = 300

WHITELISTED_USERS = {
    ["gims_93bandit"] = true,
    ["myhackv2"] = true,
    ["nuza1010"] = true
}

function isPlayerWhitelisted()
    local uid = tostring(LocalPlayer.UserId)
    local uName = string.lower(tostring(LocalPlayer.Name))
    for entry, _ in pairs(WHITELISTED_USERS) do
        local clean = string.lower(tostring(entry)):gsub("^@", ""):gsub("%s+", "")
        if clean == uid or clean == uName then
            return true
        end
    end
    return false
end

function httpRelay(url, method, bodyStr)
    method = method or "GET"
    local req = (syn and syn.request) or (http and http.request) or http_request or (fluxus and fluxus.request) or request
    if req then
        local ok, res = pcall(function()
            return req({
                Url = url,
                Method = method,
                Headers = {
                    ["Content-Type"] = "application/json",
                    ["Accept"] = "application/json"
                },
                Body = bodyStr
            })
        end)
        if ok and res then
            if type(res) == "table" then
                return res.Body or res.body or ""
            elseif type(res) == "string" then
                return res
            end
        end
    end
    if method == "GET" and game and game.HttpGet then
        local ok, body = pcall(function() return game:HttpGet(url) end)
        if ok and body then return body end
    end
    return nil
end

local function GenerateRandomAESKey()
    local charset = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    local function randChunk(len)
        local res = ""
        for _ = 1, len do
            local idx = math.random(1, #charset)
            res = res .. string.sub(charset, idx, idx)
        end
        return res
    end
    math.randomseed(os.time() + LocalPlayer.UserId + math.random(100000, 999999))
    return "Pearl-AES256-" .. randChunk(8) .. "-" .. randChunk(8) .. "-" .. randChunk(8)
end

pcall(function()
    if isfile and readfile and isfile(KEY_FILE) then
        local saved = readfile(KEY_FILE)
        if saved and saved ~= "" then
            savedKeyOnDisk = tostring(saved):gsub("%s+", "")
            activeValidationKey = savedKeyOnDisk
        end
    end
    if isfile and readfile and isfile(VERIFIED_KEY_FILE) then
        local verifiedSaved = readfile(VERIFIED_KEY_FILE)
        if verifiedSaved and verifiedSaved ~= "" then
            local cleanVerified = tostring(verifiedSaved):gsub("%s+", "")
            if cleanVerified ~= "" and (not savedKeyOnDisk or cleanVerified == savedKeyOnDisk) then
                savedKeyOnDisk = cleanVerified
                activeValidationKey = cleanVerified
                isKeyVerified = true
                _G.isKeyVerified = true
            end
        end
    end
    if _G.isKeyVerified then
        isKeyVerified = true
    end
end)

KeyGui = nil
function createKeySystemUI()
    if KeyGui then KeyGui:Destroy() end

    local guiTarget = getSafeGuiParent()

    for _, c in ipairs(guiTarget:GetChildren()) do
        if c.Name == "PearlKeySystemUI" then
            c:Destroy()
        end
    end

    if not activeValidationKey then
        if savedKeyOnDisk and savedKeyOnDisk ~= "" then
            activeValidationKey = savedKeyOnDisk
        else
            activeValidationKey = GenerateRandomAESKey()
            savedKeyOnDisk = activeValidationKey
            pcall(function()
                if writefile then
                    writefile(KEY_FILE, activeValidationKey)
                end
            end)
        end
    end

    KeyGui = Instance.new("ScreenGui")
    KeyGui.Name = "PearlKeySystemUI"
    KeyGui.ResetOnSpawn = false
    KeyGui.DisplayOrder = 100000
    KeyGui.IgnoreGuiInset = true
    pcall(function()
        if syn and syn.protect_gui then
            syn.protect_gui(KeyGui)
        end
    end)
    KeyGui.Parent = guiTarget

    local Dimmer = Instance.new("Frame")
    Dimmer.Name = "Dimmer"
    Dimmer.Size = UDim2.new(1, 0, 1, 0)
    Dimmer.Position = UDim2.new(0, 0, 0, 0)
    Dimmer.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    Dimmer.BackgroundTransparency = 0.35
    Dimmer.BorderSizePixel = 0
    Dimmer.Active = true
    Dimmer.Parent = KeyGui

    local Card = Instance.new("Frame")
    Card.Name = "Card"
    Card.Size = UDim2.new(0, 460, 0, 410)
    Card.Position = UDim2.new(0.5, -230, 0.5, -205)
    Card.BackgroundColor3 = Color3.fromRGB(14, 15, 22)
    Card.BorderSizePixel = 0
    Card.Active = true
    Card.ClipsDescendants = true
    Card.Parent = KeyGui
    makeCorner(Card, 14)
    makeStroke(Card, theme.border, 1.2, 0.2)

    local CardScale = Instance.new("UIScale")
    CardScale.Scale = 0.85
    CardScale.Parent = Card
    TweenService:Create(CardScale, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()

    local cardDragging, cardDragStart, cardStartPos = false, nil, nil
    Card.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            cardDragging = true
            cardDragStart = input.Position
            cardStartPos = Card.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    cardDragging = false
                end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if cardDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - cardDragStart
            Card.Position = UDim2.new(
                cardStartPos.X.Scale, cardStartPos.X.Offset + delta.X,
                cardStartPos.Y.Scale, cardStartPos.Y.Offset + delta.Y
            )
        end
    end)

    local Header = Instance.new("Frame")
    Header.Size = UDim2.new(1, 0, 0, 50)
    Header.Position = UDim2.new(0, 0, 0, 0)
    Header.BackgroundTransparency = 1
    Header.BorderSizePixel = 0
    Header.Parent = Card

    local AccentStripe = Instance.new("Frame")
    AccentStripe.Size = UDim2.new(0, 3, 0, 24)
    AccentStripe.Position = UDim2.new(0, 20, 0.5, -12)
    AccentStripe.BackgroundColor3 = theme.accent
    AccentStripe.BorderSizePixel = 0
    AccentStripe.Parent = Header
    makeCorner(AccentStripe, 2)

    local TitleLabel = Instance.new("TextLabel")
    TitleLabel.Size = UDim2.new(0, 180, 1, 0)
    TitleLabel.Position = UDim2.new(0, 32, 0, 0)
    TitleLabel.BackgroundTransparency = 1
    TitleLabel.Text = "Pearl HUB"
    TitleLabel.TextColor3 = theme.text
    TitleLabel.Font = Enum.Font.GothamBold
    TitleLabel.TextSize = 15
    TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
    TitleLabel.Parent = Header

    local Badge = Instance.new("Frame")
    Badge.Size = UDim2.new(0, 100, 0, 24)
    Badge.Position = UDim2.new(1, -120, 0.5, -12)
    Badge.BackgroundColor3 = Color3.fromRGB(22, 23, 34)
    Badge.BorderSizePixel = 0
    Badge.Parent = Header
    makeCorner(Badge, 6)
    makeStroke(Badge, theme.border, 1)

    local BadgeLabel = Instance.new("TextLabel")
    BadgeLabel.Size = UDim2.new(1, 0, 1, 0)
    BadgeLabel.BackgroundTransparency = 1
    BadgeLabel.Text = "KEY SYSTEM"
    BadgeLabel.TextColor3 = theme.accent
    BadgeLabel.Font = Enum.Font.GothamBold
    BadgeLabel.TextSize = 9
    BadgeLabel.Parent = Badge

    local Divider = Instance.new("Frame")
    Divider.Size = UDim2.new(1, -40, 0, 1)
    Divider.Position = UDim2.new(0, 20, 0, 50)
    Divider.BackgroundColor3 = Color3.fromRGB(28, 30, 42)
    Divider.BorderSizePixel = 0
    Divider.Parent = Card

    local ProfileFrame = Instance.new("Frame")
    ProfileFrame.Size = UDim2.new(1, -40, 0, 56)
    ProfileFrame.Position = UDim2.new(0, 20, 0, 60)
    ProfileFrame.BackgroundColor3 = Color3.fromRGB(18, 19, 28)
    ProfileFrame.BorderSizePixel = 0
    ProfileFrame.Parent = Card
    makeCorner(ProfileFrame, 10)
    makeStroke(ProfileFrame, theme.border, 1)

    local AvatarImg = Instance.new("ImageLabel")
    AvatarImg.Size = UDim2.new(0, 42, 0, 42)
    AvatarImg.Position = UDim2.new(0, 8, 0.5, -21)
    AvatarImg.BackgroundColor3 = Color3.fromRGB(24, 25, 36)
    AvatarImg.BorderSizePixel = 0
    AvatarImg.Parent = ProfileFrame
    makeCorner(AvatarImg, 8)
    makeStroke(AvatarImg, theme.accent, 1)

    task.spawn(function()
        local thumbUrl = nil
        pcall(function()
            thumbUrl = Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
        end)
        if thumbUrl and thumbUrl ~= "" then
            AvatarImg.Image = thumbUrl
        else
            AvatarImg.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(LocalPlayer.UserId) .. "&w=150&h=150"
        end
    end)

    local NameLabel = Instance.new("TextLabel")
    NameLabel.Size = UDim2.new(1, -64, 0, 18)
    NameLabel.Position = UDim2.new(0, 58, 0, 9)
    NameLabel.BackgroundTransparency = 1
    NameLabel.Text = tostring(LocalPlayer.DisplayName) .. " (@" .. tostring(LocalPlayer.Name) .. ")"
    NameLabel.TextColor3 = theme.text
    NameLabel.Font = Enum.Font.GothamBold
    NameLabel.TextSize = 12
    NameLabel.TextXAlignment = Enum.TextXAlignment.Left
    NameLabel.TextTruncate = Enum.TextTruncate.AtEnd
    NameLabel.Parent = ProfileFrame

    local SubInfoLabel = Instance.new("TextLabel")
    SubInfoLabel.Size = UDim2.new(1, -64, 0, 16)
    SubInfoLabel.Position = UDim2.new(0, 58, 0, 28)
    SubInfoLabel.BackgroundTransparency = 1
    SubInfoLabel.Text = "UserId: " .. tostring(LocalPlayer.UserId) .. " | Statut: Verrouille"
    SubInfoLabel.TextColor3 = theme.sub
    SubInfoLabel.Font = Enum.Font.Code
    SubInfoLabel.TextSize = 10
    SubInfoLabel.TextXAlignment = Enum.TextXAlignment.Left
    SubInfoLabel.Parent = ProfileFrame

    local NoticeBox = Instance.new("Frame")
    NoticeBox.Size = UDim2.new(1, -40, 0, 48)
    NoticeBox.Position = UDim2.new(0, 20, 0, 126)
    NoticeBox.BackgroundColor3 = Color3.fromRGB(20, 21, 30)
    NoticeBox.BorderSizePixel = 0
    NoticeBox.Parent = Card
    makeCorner(NoticeBox, 8)
    makeStroke(NoticeBox, theme.border, 1)

    local NoticeText = Instance.new("TextLabel")
    NoticeText.Size = UDim2.new(1, -20, 1, -8)
    NoticeText.Position = UDim2.new(0, 10, 0, 4)
    NoticeText.BackgroundTransparency = 1
    NoticeText.Text = "Entrez votre cle de securite AES-256 recue pour deverrouiller Pearl Hub."
    NoticeText.Font = Enum.Font.GothamMedium
    NoticeText.TextSize = 10
    NoticeText.TextWrapped = true
    NoticeText.TextXAlignment = Enum.TextXAlignment.Left
    NoticeText.Parent = NoticeBox

    local InputContainer = Instance.new("Frame")
    InputContainer.Size = UDim2.new(1, -40, 0, 44)
    InputContainer.Position = UDim2.new(0, 20, 0, 184)
    InputContainer.BackgroundColor3 = Color3.fromRGB(18, 19, 28)
    InputContainer.BorderSizePixel = 0
    InputContainer.Parent = Card
    makeCorner(InputContainer, 8)
    local inputStroke = makeStroke(InputContainer, theme.border, 1)

    local KeyInput = Instance.new("TextBox")
    KeyInput.Size = UDim2.new(1, -20, 1, 0)
    KeyInput.Position = UDim2.new(0, 10, 0, 0)
    KeyInput.BackgroundTransparency = 1
    KeyInput.Text = ""
    KeyInput.PlaceholderText = "Collez votre cle ici (Pearl-AES256-...)"
    KeyInput.PlaceholderColor3 = Color3.fromRGB(90, 95, 115)
    KeyInput.TextColor3 = Color3.fromRGB(255, 255, 255)
    KeyInput.Font = Enum.Font.Code
    KeyInput.TextSize = 12
    KeyInput.ClearTextOnFocus = false
    KeyInput.TextEditable = true
    KeyInput.Active = true
    KeyInput.Parent = InputContainer

    KeyInput.Focused:Connect(function()
        TweenService:Create(inputStroke, TweenInfo.new(0.2), { Color = theme.accent }):Play()
    end)
    KeyInput.FocusLost:Connect(function()
        TweenService:Create(inputStroke, TweenInfo.new(0.2), { Color = theme.border }):Play()
    end)

    local StatusLabel = Instance.new("TextLabel")
    StatusLabel.Size = UDim2.new(1, -40, 0, 18)
    StatusLabel.Position = UDim2.new(0, 20, 0, 234)
    StatusLabel.BackgroundTransparency = 1
    StatusLabel.Text = ""
    StatusLabel.TextColor3 = theme.danger
    StatusLabel.Font = Enum.Font.GothamBold
    StatusLabel.TextSize = 11
    StatusLabel.Parent = Card

    pcall(function()
        if getclipboard then
            local clip = getclipboard()
            if clip and type(clip) == "string" then
                local cleanClip = clip:gsub("%s+", "")
                if #cleanClip >= 20 and string.sub(cleanClip, 1, 6) == "Pearl" then
                    KeyInput.Text = cleanClip
                    StatusLabel.TextColor3 = Color3.fromRGB(80, 200, 255)
                    StatusLabel.Text = "Cle detectee dans le presse-papiers !"
                end
            end
        end
    end)

    local SubmitBtn = Instance.new("TextButton")
    SubmitBtn.Size = UDim2.new(1, -40, 0, 42)
    SubmitBtn.Position = UDim2.new(0, 20, 0, 256)
    SubmitBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    SubmitBtn.BorderSizePixel = 0
    SubmitBtn.Text = "LOGIN (DEVERROUILLER)"
    SubmitBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    SubmitBtn.Font = Enum.Font.GothamBold
    SubmitBtn.TextSize = 12
    SubmitBtn.Parent = Card
    makeCorner(SubmitBtn, 8)

    SubmitBtn.MouseEnter:Connect(function()
        TweenService:Create(SubmitBtn, TweenInfo.new(0.2), { BackgroundColor3 = Color3.fromRGB(140, 60, 220) }):Play()
    end)
    SubmitBtn.MouseLeave:Connect(function()
        TweenService:Create(SubmitBtn, TweenInfo.new(0.2), { BackgroundColor3 = Color3.fromRGB(45, 45, 55) }):Play()
    end)

    local ActionRow = Instance.new("Frame")
    ActionRow.Size = UDim2.new(1, -40, 0, 36)
    ActionRow.Position = UDim2.new(0, 20, 0, 308)
    ActionRow.BackgroundTransparency = 1
    ActionRow.Parent = Card

    local AutoDropBtn = Instance.new("TextButton")
    AutoDropBtn.Size = UDim2.new(0.31, 0, 1, 0)
    AutoDropBtn.Position = UDim2.new(0, 0, 0, 0)
    AutoDropBtn.BackgroundColor3 = Color3.fromRGB(36, 20, 26)
    AutoDropBtn.BorderSizePixel = 0
    AutoDropBtn.Text = "✕ Fermer"
    AutoDropBtn.TextColor3 = Color3.fromRGB(240, 90, 90)
    AutoDropBtn.Font = Enum.Font.GothamBold
    AutoDropBtn.TextSize = 10
    AutoDropBtn.Parent = ActionRow
    makeCorner(AutoDropBtn, 7)
    makeStroke(AutoDropBtn, Color3.fromRGB(90, 35, 45), 1)

    local CopyIdBtn = Instance.new("TextButton")
    CopyIdBtn.Size = UDim2.new(0.31, 0, 1, 0)
    CopyIdBtn.Position = UDim2.new(0.345, 0, 0, 0)
    CopyIdBtn.BackgroundColor3 = Color3.fromRGB(20, 21, 30)
    CopyIdBtn.BorderSizePixel = 0
    CopyIdBtn.Text = "Copier mon ID"
    CopyIdBtn.TextColor3 = theme.text
    CopyIdBtn.Font = Enum.Font.GothamBold
    CopyIdBtn.TextSize = 10
    CopyIdBtn.Parent = ActionRow
    makeCorner(CopyIdBtn, 7)
    makeStroke(CopyIdBtn, theme.border, 1)

    local CopyUsernameBtn = Instance.new("TextButton")
    CopyUsernameBtn.Size = UDim2.new(0.31, 0, 1, 0)
    CopyUsernameBtn.Position = UDim2.new(0.69, 0, 0, 0)
    CopyUsernameBtn.BackgroundColor3 = Color3.fromRGB(20, 21, 30)
    CopyUsernameBtn.BorderSizePixel = 0
    CopyUsernameBtn.Text = "Copier mon @"
    CopyUsernameBtn.TextColor3 = theme.text
    CopyUsernameBtn.Font = Enum.Font.GothamBold
    CopyUsernameBtn.TextSize = 10
    CopyUsernameBtn.Parent = ActionRow
    makeCorner(CopyUsernameBtn, 7)
    makeStroke(CopyUsernameBtn, theme.border, 1)

    local function setupHover(btn)
        btn.MouseEnter:Connect(function()
            TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundColor3 = theme.cardHover }):Play()
        end)
        btn.MouseLeave:Connect(function()
            TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(20, 21, 30) }):Play()
        end)
    end
    AutoDropBtn.MouseEnter:Connect(function()
        TweenService:Create(AutoDropBtn, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(60, 26, 36) }):Play()
    end)
    AutoDropBtn.MouseLeave:Connect(function()
        TweenService:Create(AutoDropBtn, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(36, 20, 26) }):Play()
    end)
    setupHover(CopyIdBtn)
    setupHover(CopyUsernameBtn)

    AutoDropBtn.MouseButton1Click:Connect(function()
        TweenService:Create(CardScale, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Scale = 0.7 }):Play()
        TweenService:Create(Dimmer, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 }):Play()
        task.delay(0.2, function()
            if KeyGui then pcall(function() KeyGui:Destroy() end) KeyGui = nil end
            if performFullUnload then pcall(performFullUnload) end
        end)
    end)

    CopyIdBtn.MouseButton1Click:Connect(function()
        pcall(function()
            if setclipboard then
                setclipboard(tostring(LocalPlayer.UserId))
                StatusLabel.TextColor3 = Color3.fromRGB(80, 200, 255)
                StatusLabel.Text = "UserId copie dans le presse-papier !"
            end
        end)
    end)

    CopyUsernameBtn.MouseButton1Click:Connect(function()
        pcall(function()
            if setclipboard then
                setclipboard("@" .. tostring(LocalPlayer.Name))
                StatusLabel.TextColor3 = Color3.fromRGB(80, 200, 255)
                StatusLabel.Text = "@" .. tostring(LocalPlayer.Name) .. " copie dans le presse-papier !"
            end
        end)
    end)

    local function checkAndUnlock()
        local entered = KeyInput.Text:gsub("%s+", "")
        if not activeValidationKey or entered ~= activeValidationKey then
            StatusLabel.TextColor3 = theme.danger
            StatusLabel.Text = "Cle incorrecte ou invalide pour ce compte !"
            TweenService:Create(inputStroke, TweenInfo.new(0.15), { Color = theme.danger }):Play()
            task.delay(0.5, function()
                TweenService:Create(inputStroke, TweenInfo.new(0.2), { Color = theme.border }):Play()
            end)
            return
        end

        isKeyVerified = true
        _G.isKeyVerified = true
        pcall(function()
            if writefile and activeValidationKey then
                writefile(KEY_FILE, activeValidationKey)
                writefile(VERIFIED_KEY_FILE, activeValidationKey)
            end
        end)
        StatusLabel.TextColor3 = Color3.fromRGB(80, 220, 120)
        StatusLabel.Text = "Whitelist validee ! Chargement..."
        SubmitBtn.Text = "ACCES AUTORISE"
        SubmitBtn.BackgroundColor3 = Color3.fromRGB(60, 180, 100)

        task.delay(0.25, function()
            TweenService:Create(CardScale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Scale = 0.7 }):Play()
            TweenService:Create(Dimmer, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 }):Play()
            task.delay(0.25, function()
                if KeyGui then KeyGui:Destroy() KeyGui = nil end
                menuOpen = true
                Panel.Visible = true
                if V and V.BubblesEnabled then
                    BubblesContainer.Visible = true
                    BubblesContainer.BackgroundTransparency = 1
                else
                    BubblesContainer.Visible = false
                end
                if V and V.DimmerEnabled then
                    local targetTrans = 1 - ((V.DimmerOpacity or 80) / 100)
                    BackgroundDimmer.Visible = true
                    BackgroundDimmer.BackgroundTransparency = 1
                    TweenService:Create(BackgroundDimmer, TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { BackgroundTransparency = targetTrans }):Play()
                else
                    BackgroundDimmer.Visible = false
                end
                PanelScale.Scale = 0.88
                Panel.Position = panelPos + UDim2.new(0, 0, 0, 16)
                TweenService:Create(PanelScale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
                TweenService:Create(Panel, TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Position = panelPos }):Play()
                switchCategory("Me")
                notify("Pearl Hub", "Bienvenue @" .. tostring(LocalPlayer.Name) .. " !", Color3.fromRGB(80, 200, 120))
            end)
        end)
    end

    SubmitBtn.MouseButton1Click:Connect(checkAndUnlock)
    KeyInput.FocusLost:Connect(function(enter)
        if enter then checkAndUnlock() end
    end)
end

task.delay(0.1, function()
    if isKeyVerified or _G.isKeyVerified then
        isKeyVerified = true
        _G.isKeyVerified = true
        if KeyGui then pcall(function() KeyGui:Destroy() end) KeyGui = nil end
        notify("Pearl Hub", "Cle validee (Sauvegardee) !", Color3.fromRGB(80, 200, 120))
        menuOpen = true
        Panel.Visible = true
        if V and V.BubblesEnabled then
            BubblesContainer.Visible = true
            BubblesContainer.BackgroundTransparency = 1
        else
            BubblesContainer.Visible = false
        end
        if V and V.DimmerEnabled then
            local targetTrans = 1 - ((V.DimmerOpacity or 80) / 100)
            BackgroundDimmer.Visible = true
            BackgroundDimmer.BackgroundTransparency = 1
            TweenService:Create(BackgroundDimmer, TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {BackgroundTransparency = targetTrans}):Play()
        else
            BackgroundDimmer.Visible = false
        end
        PanelScale.Scale = 0.88
        Panel.Position = panelPos + UDim2.new(0, 0, 0, 16)
        TweenService:Create(PanelScale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
        TweenService:Create(Panel, TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = panelPos}):Play()
        switchCategory("Me")
        return
    end
    Panel.Visible = false
    menuOpen = false
    if BackgroundDimmer then
        BackgroundDimmer.Visible = false
        BackgroundDimmer.BackgroundTransparency = 1
    end
    if BubblesContainer then BubblesContainer.Visible = false end
createKeySystemUI()
end)


MeContent = ContentFrames["Me"]
MovementContent = MeContent
VisuelContent = ContentFrames["Visuel"]
ESPContent = VisuelContent
ExploitContent = ContentFrames["3xploit"]
SettingsContent = ContentFrames["Settings"]

initStep = "V defaults"
V.KeyboardLayout = "AZERTY"
V.Speed = 16
V.SpeedEnabled = false
V.SpeedMethod = "Humanoid"
V.Jump = 50
V.JumpEnabled = false
V.FlySpeed = 150
V.DesyncFlySpeed = 150
V.Fly = false
V.Noclip = false
V.InfJump = false
V.DesyncFly = false
V.CFrameSpeed = false
V.WallClimb = false
V.Invis = false
V.InvisConn = nil
V.Notif = true
V.AntiAFK = false
V.NoAnim = false
V.Spin = false
V.SpinSpeed = 100
V.Watermark = true
V.BubblesEnabled = true
V.DimmerEnabled = true
V.DimmerOpacity = 80
V.AntiRagdoll = false
V.InstInteract = false
V.InfRange = false
V.FPSBoost = false
V.Fullbright = false
V.XRay = false
V.XRayTransparency = 65
V.XRayKeepFloor = true
V.XRayHideDecals = true
V.XRayStyle = "Murs Propres"
V.ESP = false
V.ESPBox = false
V.ESPCornerBox = false
V.Radar2D = false
V.SoundSonar = false
V.ESPGlow = false
V.ESPFilled = false
V.ESPName = false
V.ESPDist = false
V.ESPSelf = false
V.ESPNPC = false
V.ESPTeamCheck = false
V.StreamerMode = false
V.AutoPanicStaff = false
V.FreecamTPTargetMode = "Ground"
V.FreecamTPOnDisable = false
V.FreecamCharVisible = false
V.AntiFling = false
V.RapidFire = false
V.InfAmmo = false
V.FastReload = false
V.HitboxExtender = false
V.HitboxSize = 25
V.RightClickInspect = false
V.ESPTracer = false
V.ESPSkeleton = false
V.ESPSkeletonThickness = 2
V.ESPHealth = false
V.ESPPV = false
V.ESPWeapon = false
V.ESPDropped = false
V.ESPTracerOrigin ="Bottom"
V.AutoBhop = false
V.AntiVoid = false
V.Godmode = false
V.Ghost = false
V.GhostConn = nil
V.WallClimb = false
V.SuperJumpCharge = false
V.SuperJumpConn = nil
V.BulletTracers = false
V.OffScreenArrows = false
V.ArrowESPRadius = 180
V.OffScreenConn = nil
V.SitAir = false
V.SitAirConn = nil
V.GrappleHook = false
V.GrappleTool = nil
V.KeybindHUD = false
V.UITransparency = 3
V.AccentColor = Color3.fromRGB(60, 160, 255)
V.ESPColor = Color3.fromRGB(145, 120, 255)
V.ESPObjects = {}
V.OrigAnim = nil
V.SelPlayer = nil
V.Spectate = false
V.SpecConn = nil
V.Attached = nil
V.NoAnimConn = nil
V.AttachConn = nil
V.SpinConn = nil
V.AntiRagdollConn = nil
V.Inst1 = nil
V.Inst2 = nil
V.Inf1 = nil
V.Inf2 = nil
V.InfRangeConn = nil
V.FPSBoost1 = nil
V.FPSBoost2 = nil
V.ToggleKeyConn = nil
V.ClickTP = false
V.ClickTPTool = nil
V.Flinging = false
V.FlingTarget = nil
V.FlingConn = nil
V.Freecam = false
V.FreecamSpeed = 50
V.FreecamConn = nil
V.AutoRejoin = false
V.AutoRejoinConn = nil
V.LagSwitch = false
V.LagSwitchConn = nil
V.LagSwitchOrigin = nil
V.Desync = false
V.DesyncConn = nil
V.DesyncOrigin = nil

initStep = "connexions base"
parentTarget = getSafeGuiParent()

Debris = game:GetService("Debris")

function addConnection(conn)
    table.insert(C.All, conn)
end


currentFPS = 60
frames = 0
lastTime = os.clock()
V.FPSConn = RunService.RenderStepped:Connect(function()
    frames = frames + 1
    local currentTime = os.clock()
    if currentTime - lastTime >= 0.5 then
        currentFPS = math.floor(frames / (currentTime - lastTime))
        frames = 0
        lastTime = currentTime
    end
    if V and V.CustomFOV and V.FOV and V.FOV ~= 70 then
        if Camera.FieldOfView ~= V.FOV then
            Camera.FieldOfView = V.FOV
        end
    end
end)
addConnection(V.FPSConn)

-- [Pearl Hub Notifications active: Unified under master notify engine]

initStep = "definitions fonctions"
function toggleFlyAction(overrideState)
    local target = (overrideState ~= nil) and overrideState or (not V.Fly)
    if SetFlyToggle then
        SetFlyToggle(target)
    else
        if target then startFly() else stopFly() end
    end
end

function startFly()
    if V.DesyncFly and SetDesyncToggle then SetDesyncToggle(false) end
    V.Fly = true
    pcall(function()
        local char = getCharacter()
        local humanoid = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not root then return end

        pcall(function()
            LocalPlayer.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Zoom
        end)

        if V.FlyNoclipConn then V.FlyNoclipConn:Disconnect() V.FlyNoclipConn = nil end
        V.FlyNoclipConn = RunService.Stepped:Connect(function()
            if not V.Fly then
                if V.FlyNoclipConn then V.FlyNoclipConn:Disconnect() V.FlyNoclipConn = nil end
                return
            end
            local currentChar = LocalPlayer.Character
            if currentChar then
                for _, part in pairs(currentChar:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end
            end
        end)
        addConnection(V.FlyNoclipConn)

        if humanoid then humanoid.PlatformStand = true end

        local bodyGyro = Instance.new("BodyGyro")
        bodyGyro.Name ="PearlFlyGyro"
        bodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
        bodyGyro.P = 9e4
        bodyGyro.CFrame = Camera.CFrame
        bodyGyro.Parent = root

        local bodyVelocity = Instance.new("BodyVelocity")
        bodyVelocity.Name ="PearlFlyVel"
        bodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        bodyVelocity.Velocity = Vector3.new(0, 0, 0)
        bodyVelocity.Parent = root

        local flyConn = RunService.RenderStepped:Connect(function()
            if not V.Fly or not root or not root.Parent then
                if bodyGyro then bodyGyro:Destroy() end
                if bodyVelocity then bodyVelocity:Destroy() end
                if humanoid then humanoid.PlatformStand = false end
                if V.FlyNoclipConn then V.FlyNoclipConn:Disconnect() V.FlyNoclipConn = nil end
                return
            end

            local camCF = Camera.CFrame
            local moveVector = Vector3.new(0, 0, 0)
            local speed = V.FlySpeed or 150

            if UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up) then
                moveVector = moveVector + camCF.LookVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Left) then
                moveVector = moveVector - camCF.RightVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) or UserInputService:IsKeyDown(Enum.KeyCode.Down) then
                moveVector = moveVector - camCF.LookVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.Right) then
                moveVector = moveVector + camCF.RightVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                moveVector = moveVector + Vector3.new(0, 1, 0)
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
                moveVector = moveVector - Vector3.new(0, 1, 0)
            end

            bodyGyro.CFrame = camCF

            if moveVector.Magnitude > 0 then
                bodyVelocity.Velocity = moveVector.Unit * speed
            else
                bodyVelocity.Velocity = Vector3.new(0, 0, 0)
            end
        end)
        addConnection(flyConn)
    end)
end

function stopFly()
    V.Fly = false
    if V.FlyNoclipConn then V.FlyNoclipConn:Disconnect() V.FlyNoclipConn = nil end
    pcall(function()
        local char = getCharacter()
        local root = char:FindFirstChild("HumanoidRootPart")
        for _, obj in pairs(root:GetChildren()) do
            if obj:IsA("BodyGyro") or obj:IsA("BodyVelocity") then obj:Destroy() end
        end
        local humanoid = char:FindFirstChildOfClass("Humanoid")
        humanoid.PlatformStand = false
        humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
        if not V.Noclip then
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    if part.Name == "HumanoidRootPart" then
                        part.CanCollide = false
                    else
                        part.CanCollide = true
                    end
                end
            end
        end
    end)
end

function startNoclip()
    V.Noclip = true
    local noclipConn = RunService.Stepped:Connect(function()
        if not V.Noclip then noclipConn:Disconnect() return end
        local char = getCharacter()
        if char then
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") then part.CanCollide = false end
            end
        end
    end)
    addConnection(noclipConn)
end

function stopNoclip()
    V.Noclip = false
    pcall(function()
        local char = getCharacter()
        if char and not V.Fly then
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    if part.Name == "HumanoidRootPart" then
                        part.CanCollide = false
                    else
                        part.CanCollide = true
                    end
                end
            end
        end
    end)
end

invisSound = Instance.new("Sound")
invisSound.SoundId = "rbxassetid://942127495"
invisSound.Volume = 0.5
invisSound.Parent = game:GetService("Workspace")

local invisActive = false
local desyncRealChar = nil
local desyncCloneChar = nil
local desyncSavedParts = {}
local desyncCloneSavedParts = {}

local function applyGhostTrans(char, transparency, savedTbl, zeroCollide)
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") then
            if p.Name ~= "HumanoidRootPart" then
                if not savedTbl[p] then
                    savedTbl[p] = { trans = p.Transparency, collide = p.CanCollide }
                end
                p.Transparency = math.max(savedTbl[p].trans or 0, transparency)
                if zeroCollide then
                    p.CanCollide = false
                end
            else
                p.Transparency = 1
            end
        elseif p:IsA("Decal") or p:IsA("Texture") then
            if not savedTbl[p] then
                savedTbl[p] = { trans = p.Transparency }
            end
            p.Transparency = math.max(savedTbl[p].trans or 0, transparency)
        elseif p:IsA("BillboardGui") or p:IsA("SurfaceGui") then
            if p:GetAttribute("_InvisOrigEnabled") == nil then
                p:SetAttribute("_InvisOrigEnabled", p.Enabled)
            end
            p.Enabled = false
        end
    end
end

local function restoreGhostTrans(char, savedTbl)
    for part, info in pairs(savedTbl) do
        if part and part.Parent then
            pcall(function()
                part.Transparency = info.trans
                if info.collide ~= nil then
                    part.CanCollide = info.collide
                end
            end)
        end
    end
    if char and char.Parent then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BillboardGui") or p:IsA("SurfaceGui") then
                if p:GetAttribute("_InvisOrigEnabled") ~= nil then
                    p.Enabled = (p:GetAttribute("_InvisOrigEnabled") == true)
                    p:SetAttribute("_InvisOrigEnabled", nil)
                end
            end
        end
    end
end

local function cleanupCloneInvis()
    if V and V.InvisConn then
        pcall(function() V.InvisConn:Disconnect() end)
        V.InvisConn = nil
    end
    if V and V.InvisNoclipConn then
        pcall(function() V.InvisNoclipConn:Disconnect() end)
        V.InvisNoclipConn = nil
    end
    invisActive = false
    if V then V.Invis = false end

    local realChar = desyncRealChar
    local cloneChar = desyncCloneChar
    desyncRealChar = nil
    desyncCloneChar = nil

    if realChar and realChar.Parent then
        local realHRP = realChar:FindFirstChild("HumanoidRootPart")
        local realHum = realChar:FindFirstChildOfClass("Humanoid")
        if realHRP then
            pcall(function()
                realHRP.Anchored = false
                realHRP.AssemblyLinearVelocity = Vector3.zero
                realHRP.AssemblyAngularVelocity = Vector3.zero
            end)
        end
        if realHum then
            pcall(function() realHum.PlatformStand = false end)
        end
        restoreGhostTrans(realChar, desyncSavedParts)
        desyncSavedParts = {}
        pcall(function() LocalPlayer.Character = realChar end)
        local cam = workspace.CurrentCamera
        if cam and realHum then
            cam.CameraSubject = realHum
        end
    else
        desyncSavedParts = {}
    end

    if cloneChar then
        pcall(function() cloneChar:Destroy() end)
    end
    desyncCloneSavedParts = {}
end
_G.cleanupCloneInvis = cleanupCloneInvis

function toggleInvisibility(enabled)
    local targetState
    if enabled ~= nil then
        targetState = (enabled == true)
    else
        targetState = not invisActive
    end

    invisActive = targetState
    V.Invis = targetState

    pcall(function() if invisSound then invisSound:Play() end end)

    if invisActive then
        pcall(function()
            local realChar = desyncRealChar or LocalPlayer.Character
            if not realChar or not realChar.Parent then
                invisActive = false
                V.Invis = false
                if SetInvisToggle then SetInvisToggle(false) end
                return
            end
            local realHum = realChar:FindFirstChildOfClass("Humanoid")
            local realHRP = realChar:FindFirstChild("HumanoidRootPart")
            if not realHum or not realHRP or realHum.Health <= 0 then
                invisActive = false
                V.Invis = false
                if SetInvisToggle then SetInvisToggle(false) end
                return
            end

            if desyncCloneChar then
                pcall(function() desyncCloneChar:Destroy() end)
                desyncCloneChar = nil
            end

            if V.InvisConn then
                pcall(function() V.InvisConn:Disconnect() end)
                V.InvisConn = nil
            end
            if V.InvisNoclipConn then
                pcall(function() V.InvisNoclipConn:Disconnect() end)
                V.InvisNoclipConn = nil
            end

            realChar.Archivable = true
            for _, d in ipairs(realChar:GetDescendants()) do
                pcall(function() d.Archivable = true end)
            end
            local cloneChar = realChar:Clone()
            cloneChar.Name = LocalPlayer.Name .. "_ClientBody"
            local cloneHRP = cloneChar:FindFirstChild("HumanoidRootPart")
            local cloneHum = cloneChar:FindFirstChildOfClass("Humanoid")
            if not cloneHRP or not cloneHum then
                pcall(function() cloneChar:Destroy() end)
                invisActive = false
                V.Invis = false
                if SetInvisToggle then SetInvisToggle(false) end
                return
            end

            desyncRealChar = realChar
            desyncCloneChar = cloneChar
            local serverLockCF = realHRP.CFrame

            realHum.PlatformStand = true
            realHRP.AssemblyLinearVelocity = Vector3.zero
            realHRP.AssemblyAngularVelocity = Vector3.zero
            realHRP.Anchored = true

            desyncSavedParts = {}
            for _, p in ipairs(realChar:GetDescendants()) do
                if p:IsA("BasePart") then
                    desyncSavedParts[p] = { trans = p.Transparency, collide = p.CanCollide }
                    p.CanCollide = false
                end
            end

            V.InvisNoclipConn = RunService.Stepped:Connect(function()
                if not invisActive or not V.Invis or not desyncRealChar or not desyncRealChar.Parent then return end
                for _, p in ipairs(desyncRealChar:GetDescendants()) do
                    if p:IsA("BasePart") and p.CanCollide then
                        p.CanCollide = false
                    end
                end
            end)
            addConnection(V.InvisNoclipConn)

            desyncCloneSavedParts = {}
            applyGhostTrans(cloneChar, 0.6, desyncCloneSavedParts, false)

            cloneChar.Parent = workspace
            cloneHRP.CFrame = serverLockCF
            cloneHRP.Anchored = false

            LocalPlayer.Character = cloneChar
            local cam = workspace.CurrentCamera
            if cam then
                cam.CameraSubject = cloneHum
            end

            V.InvisConn = RunService.Heartbeat:Connect(function()
                if not invisActive or not V.Invis then return end
                if not desyncRealChar or not desyncRealChar.Parent then
                    if SetInvisToggle then SetInvisToggle(false) else toggleInvisibility(false) end
                    return
                end
                local rHum = desyncRealChar:FindFirstChildOfClass("Humanoid")
                local rHRP = desyncRealChar:FindFirstChild("HumanoidRootPart")
                if not rHum or rHum.Health <= 0 or not rHRP then
                    if SetInvisToggle then SetInvisToggle(false) else toggleInvisibility(false) end
                    return
                end
                rHum.PlatformStand = true
                if not rHRP.Anchored then
                    rHRP.Anchored = true
                end
                rHRP.AssemblyLinearVelocity = Vector3.zero
                rHRP.AssemblyAngularVelocity = Vector3.zero
                for _, p in ipairs(desyncRealChar:GetDescendants()) do
                    if p:IsA("BasePart") and p.CanCollide then
                        p.CanCollide = false
                    end
                end
            end)
            addConnection(V.InvisConn)

            notify("Desync Invisible", "Actif : Perso figé sur place, tu bouges librement en fantôme !", Color3.fromRGB(80, 200, 120))
        end)
    else
        cleanupCloneInvis()
        notify("Invisibility", "Mode Invisible Desactive", Color3.fromRGB(255, 90, 90))
    end
end

addConnection(LocalPlayer.CharacterAdded:Connect(function(char)
    if char == desyncCloneChar or char == desyncRealChar then return end
    if desyncCloneChar then
        pcall(function() desyncCloneChar:Destroy() end)
        desyncCloneChar = nil
    end
    desyncRealChar = nil
    desyncSavedParts = {}
    desyncCloneSavedParts = {}
    task.wait(0.4)
    if V and V.Invis then
        toggleInvisibility(true)
    end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        if V and V.AntiRagdoll then
            hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
            hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
            if hum.PlatformStand then hum.PlatformStand = false end
        end
    end
    local animate = char:FindFirstChild("Animate")
    if animate and not (V and V.NoAnim) then
        animate.Disabled = false
    end
end))

local function setDesyncFlyTransparency(char, active)
    if not char or not char.Parent then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") then
            if p.Name ~= "HumanoidRootPart" then
                if active then
                    if p:GetAttribute("_DesyncFlyOrigTrans") == nil then
                        p:SetAttribute("_DesyncFlyOrigTrans", p.Transparency)
                    end
                    p.Transparency = math.max(p:GetAttribute("_DesyncFlyOrigTrans") or 0, 0.6)
                else
                    if p:GetAttribute("_DesyncFlyOrigTrans") ~= nil then
                        if not (V and V.Invis) then
                            p.Transparency = p:GetAttribute("_DesyncFlyOrigTrans") or 0
                        end
                        p:SetAttribute("_DesyncFlyOrigTrans", nil)
                    end
                end
            else
                p.Transparency = 1
            end
        elseif p:IsA("Decal") or p:IsA("Texture") then
            if active then
                if p:GetAttribute("_DesyncFlyOrigTrans") == nil then
                    p:SetAttribute("_DesyncFlyOrigTrans", p.Transparency)
                end
                p.Transparency = math.max(p:GetAttribute("_DesyncFlyOrigTrans") or 0, 0.6)
            else
                if p:GetAttribute("_DesyncFlyOrigTrans") ~= nil then
                    if not (V and V.Invis) then
                        p.Transparency = p:GetAttribute("_DesyncFlyOrigTrans") or 0
                    end
                    p:SetAttribute("_DesyncFlyOrigTrans", nil)
                end
            end
        end
    end
end

function startDesyncFly()
    if V.Fly and SetFlyToggle then pcall(function() SetFlyToggle(false) end) end
    if V.DesyncFlyConn then
        pcall(function() V.DesyncFlyConn:Disconnect() end)
        V.DesyncFlyConn = nil
    end
    if V.DesyncFlyNoclipConn then
        pcall(function() V.DesyncFlyNoclipConn:Disconnect() end)
        V.DesyncFlyNoclipConn = nil
    end

    V.DesyncFly = true
    pcall(function()
        local char = getCharacter()
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local humanoid = char:FindFirstChildOfClass("Humanoid")
        if not hrp or not humanoid then return end

        setDesyncFlyTransparency(char, true)

        humanoid.PlatformStand = true
        hrp.Anchored = true
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero

        local flyPos = hrp.Position

        V.DesyncFlyNoclipConn = RunService.Stepped:Connect(function()
            if not V.DesyncFly then
                if V.DesyncFlyNoclipConn then
                    V.DesyncFlyNoclipConn:Disconnect()
                    V.DesyncFlyNoclipConn = nil
                end
                return
            end
            local currentChar = LocalPlayer.Character
            if currentChar then
                for _, part in pairs(currentChar:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                        if part.Name ~= "HumanoidRootPart" then
                            if part:GetAttribute("_DesyncFlyOrigTrans") == nil then
                                part:SetAttribute("_DesyncFlyOrigTrans", part.Transparency)
                            end
                            if part.Transparency < 0.6 then
                                part.Transparency = 0.6
                            end
                        end
                    elseif (part:IsA("Decal") or part:IsA("Texture")) and part.Transparency < 0.6 then
                        if part:GetAttribute("_DesyncFlyOrigTrans") == nil then
                            part:SetAttribute("_DesyncFlyOrigTrans", part.Transparency)
                        end
                        part.Transparency = 0.6
                    end
                end
            end
        end)
        addConnection(V.DesyncFlyNoclipConn)

        V.DesyncFlyConn = RunService.Heartbeat:Connect(function(dt)
            if not V.DesyncFly or not hrp or not hrp.Parent then
                if V.DesyncFlyConn then
                    V.DesyncFlyConn:Disconnect()
                    V.DesyncFlyConn = nil
                end
                return
            end

            local cam = workspace.CurrentCamera
            if not cam then return end

            local moveDirection = Vector3.zero
            local isFwd = UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up)
            local isLeft = UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Left)
            local isBack = UserInputService:IsKeyDown(Enum.KeyCode.S) or UserInputService:IsKeyDown(Enum.KeyCode.Down)
            local isRight = UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.Right)

            if isFwd then moveDirection = moveDirection + cam.CFrame.LookVector end
            if isLeft then moveDirection = moveDirection - cam.CFrame.RightVector end
            if isBack then moveDirection = moveDirection - cam.CFrame.LookVector end
            if isRight then moveDirection = moveDirection + cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDirection = moveDirection + Vector3.new(0, 1, 0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveDirection = moveDirection - Vector3.new(0, 1, 0) end

            local currentSpeed = V.DesyncFlySpeed or 150
            if V and V.GhostDesync and _G.ensureGhostDesyncRestored then _G.ensureGhostDesyncRestored() end
            if moveDirection.Magnitude > 0 then
                flyPos = flyPos + (moveDirection.Unit * currentSpeed * dt)
                hrp.CFrame = CFrame.new(flyPos, flyPos + cam.CFrame.LookVector)
                if V and V.GhostDesync then V._GhostDesyncRealCF = hrp.CFrame end
            else
                flyPos = hrp.Position
            end
        end)
        addConnection(V.DesyncFlyConn)
    end)
end

function stopDesyncFly()
    V.DesyncFly = false
    if V.DesyncFlyConn then
        pcall(function() V.DesyncFlyConn:Disconnect() end)
        V.DesyncFlyConn = nil
    end
    if V.DesyncFlyNoclipConn then
        pcall(function() V.DesyncFlyNoclipConn:Disconnect() end)
        V.DesyncFlyNoclipConn = nil
    end
    pcall(function()
        local char = getCharacter()
        setDesyncFlyTransparency(char, false)
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local humanoid = char and char:FindFirstChildOfClass("Humanoid")
        if hrp then
            hrp.Anchored = false
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
        end
        if humanoid then
            humanoid.PlatformStand = false
            humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
        if char and not V.Noclip then
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = true
                end
            end
        end
    end)
end

function enableNoAnim()
    V.NoAnim = true
    local char = getCharacter()
    if not char then return end

    local animate = char:FindFirstChild("Animate")
    if animate then
        if not V.OrigAnim then
            V.OrigAnim = animate:Clone()
        end
        animate:Destroy()
    end

    if V.NoAnimConn then V.NoAnimConn:Disconnect() V.NoAnimConn = nil end
    V.NoAnimConn = RunService.RenderStepped:Connect(function()
        if not V.NoAnim then return end
        local char = getCharacter()
        if not char then return end
        local humanoid = char:FindFirstChild("Humanoid")
        if not humanoid then return end
        local animator = humanoid:FindFirstChild("Animator")
        if animator then
            for _, track in pairs(animator:GetPlayingAnimationTracks()) do
                track:Stop()
            end
        end
    end)
    addConnection(V.NoAnimConn)
    notify("Me","No Animations ON", Color3.fromRGB(80, 200, 120))
end

function disableNoAnim()
    V.NoAnim = false
    if V.NoAnimConn then V.NoAnimConn:Disconnect() V.NoAnimConn = nil end

    local char = LocalPlayer.Character or getCharacter()
    if char then
        local animate = char:FindFirstChild("Animate")
        if not animate and V.OrigAnim then
            local newAnimate = V.OrigAnim:Clone()
            newAnimate.Parent = char
            V.OrigAnim = nil
        end
    end
    notify("Me","No Animations OFF", Color3.fromRGB(255, 90, 90))
end

function startSpectate(player)
    if V.Spectate then stopSpectate() end
    V.Spectate = true
    V.SelPlayer = player
    
    if V.SpecConn then V.SpecConn:Disconnect() end
    V.SpecConn = RunService.RenderStepped:Connect(function()
        if not V.Spectate or not V.SelPlayer or not V.SelPlayer.Parent then
            stopSpectate()
            return
        end
        if V.SelPlayer.Character then
            local hum = V.SelPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum and Camera.CameraSubject ~= hum then
                Camera.CameraSubject = hum
            end
        end
    end)
    addConnection(V.SpecConn)
    notify("Spectate","Spectating".. player.Name, Color3.fromRGB(80, 200, 120))
end

function stopSpectate()
    V.Spectate = false
    V.SelPlayer = nil
    if V.SpecConn then V.SpecConn:Disconnect() V.SpecConn = nil end
    pcall(function()
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local cam = workspace.CurrentCamera or Camera
        if cam then
            cam.CameraType = Enum.CameraType.Custom
            if hum then
                cam.CameraSubject = hum
            end
        end
    end)
    notify("Spectate","Spectate OFF", Color3.fromRGB(255, 90, 90))
end
_G.stopSpectate = stopSpectate

function startFling(player)
    if V.Flinging then return end
    V.Flinging = true
    V.FlingTarget = player
    local char = getCharacter()
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")

    if hrp and hum then
        hum.PlatformStand = true
        local rotAngle = 0

        V.FlingConn = RunService.Heartbeat:Connect(function()
            if not V.Flinging or not V.FlingTarget or not V.FlingTarget.Character then
                stopFling()
                return
            end
            local tHrp = V.FlingTarget.Character:FindFirstChild("HumanoidRootPart") or V.FlingTarget.Character:FindFirstChild("Torso") or V.FlingTarget.Character:FindFirstChild("UpperTorso")
            if tHrp and hrp then
                pcall(function()
                    rotAngle = rotAngle + 100
                    
                    local offset = Vector3.new(math.sin(rotAngle) * 1.5, (rotAngle % 3) - 1, math.cos(rotAngle) * 1.5)
                    hrp.CFrame = tHrp.CFrame * CFrame.new(offset) * CFrame.Angles(math.rad(math.random(-180, 180)), math.rad(math.random(-180, 180)), math.rad(math.random(-180, 180)))
                    hrp.AssemblyAngularVelocity = Vector3.new(500000, 500000, 500000)
                    hrp.AssemblyLinearVelocity = Vector3.new(500000, 500000, 500000)

                    for _, part in pairs(char:GetChildren()) do
                        if part:IsA("BasePart") then
                            part.CanCollide = false
                        end
                    end
                end)
            end
        end)
        addConnection(V.FlingConn)
        notify("Troll","Fling 100% Max Power ->".. player.Name, Color3.fromRGB(255, 80, 80))
    end
end

function stopFling()
    V.Flinging = false
    V.FlingTarget = nil
    if V.FlingConn then V.FlingConn:Disconnect() V.FlingConn = nil end
    pcall(function()
        local char = getCharacter()
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hum then hum.PlatformStand = false end
        if hrp then
            hrp.AssemblyAngularVelocity = Vector3.new(0,0,0)
            hrp.AssemblyLinearVelocity = Vector3.new(0,0,0)
        end
        if char then
            for _, part in pairs(char:GetChildren()) do
                if part:IsA("BasePart") and part.Name ~="HumanoidRootPart"then
                    part.CanCollide = true
                end
            end
        end
    end)
    notify("Troll","Fling arrêté.", Color3.fromRGB(255, 80, 80))
end


movementConn = RunService.RenderStepped:Connect(function(dt)
    pcall(function()
        if V and V.GhostDesync and _G.ensureGhostDesyncRestored then _G.ensureGhostDesyncRestored() end
        local char = LocalPlayer.Character
        if not char then return end
        local humanoid = char:FindFirstChildOfClass("Humanoid")
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not humanoid or not hrp or humanoid.Health <= 0 then return end
        if humanoid.SeatPart or humanoid.Sit then return end

        if V.Freecam then
            humanoid.WalkSpeed = 0
            if humanoid.UseJumpPower then
                humanoid.JumpPower = 0
            else
                humanoid.JumpHeight = 0
            end
            hrp.AssemblyLinearVelocity = Vector3.zero
            return
        end

        if not UserInputService:GetFocusedTextBox() and not V.Fly and not V.DesyncFly then
            local isZ = UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up)
            local isS = UserInputService:IsKeyDown(Enum.KeyCode.S) or UserInputService:IsKeyDown(Enum.KeyCode.Down)
            local isQ = UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Left)
            local isD = UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.Right)

            if isZ or isS or isQ or isD then
                local fwd = (isZ and -1 or 0) + (isS and 1 or 0)
                local side = (isD and 1 or 0) + (isQ and -1 or 0)
                local moveVec = Vector3.new(side, 0, fwd)
                if moveVec.Magnitude > 0 then
                    humanoid:Move(moveVec.Unit, true)
                end
            end
        end

        if V.JumpEnabled and V.Jump and V.Jump > 0 then
            humanoid.UseJumpPower = true
            humanoid.JumpPower = V.Jump
        end

        if V.SpeedEnabled and V.Speed and V.Speed > 16 then
            local currentSpeed = V.Speed
            local method = V.SpeedMethod or "Anti-TP CFrame (Recommandé)"

            if humanoid.MoveDirection.Magnitude > 0.05 then
                local moveVec = humanoid.MoveDirection.Unit
                local yVel = hrp.AssemblyLinearVelocity.Y

                if method == "Anti-TP CFrame (Recommandé)" or method == "Velocity" or method == "CFrame (Bypass)" or method == "CFrame" then
                    hrp.AssemblyLinearVelocity = Vector3.new(moveVec.X * currentSpeed, yVel, moveVec.Z * currentSpeed)
                    
                    local baseWS = _OrigWalkSpeed or (getBaseWalkSpeed and getBaseWalkSpeed(humanoid)) or 16
                    if humanoid.WalkSpeed ~= baseWS and not V.VelocitySpoof then
                        humanoid.WalkSpeed = baseWS
                    end
                elseif method == "Humanoid" then
                    humanoid.WalkSpeed = currentSpeed
                elseif method == "VectorForce" then
                    hrp.AssemblyLinearVelocity = moveVec * (currentSpeed * 1.5)
                end
            else
                local yVel = hrp.AssemblyLinearVelocity.Y
                hrp.AssemblyLinearVelocity = Vector3.new(0, yVel, 0)
                local baseWS = _OrigWalkSpeed or (getBaseWalkSpeed and getBaseWalkSpeed(humanoid)) or 16
                if method == "Humanoid" and not V.VelocitySpoof and humanoid.WalkSpeed ~= baseWS then
                    humanoid.WalkSpeed = baseWS
                end
            end
        end

        local isClimbForward = UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up)
        local isClimbBackward = UserInputService:IsKeyDown(Enum.KeyCode.S) or UserInputService:IsKeyDown(Enum.KeyCode.Down)
        local isClimbLeft = UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Left)
        local isClimbRight = UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.Right)

        if V.WallClimb then
            local rayParams = RaycastParams.new()
            rayParams.FilterDescendantsInstances = {char}
            rayParams.FilterType = Enum.RaycastFilterType.Exclude

            local fwdLook = hrp.CFrame.LookVector
            local checkOffsets = {Vector3.new(0, 0, 0), Vector3.new(0, 1.2, 0), Vector3.new(0, -1.2, 0)}
            local hitWallNormal = nil

            for _, offset in ipairs(checkOffsets) do
                local res = workspace:Raycast(hrp.Position + offset, fwdLook * 2.8, rayParams)
                if res and res.Instance and res.Instance.CanCollide and math.abs(res.Normal.Y) < 0.4 then
                    hitWallNormal = res.Normal
                    break
                end
            end

            if hitWallNormal then
                local _, currentYaw, _ = hrp.CFrame:ToOrientation()
                hrp.CFrame = CFrame.new(hrp.Position) * CFrame.Angles(0, currentYaw, 0)

                humanoid.PlatformStand = false
                humanoid.Sit = false

                local climbSpeed = (V.Speed and V.Speed > 16) and V.Speed or 32
                local wallRight = Vector3.new(0, 1, 0):Cross(hitWallNormal).Unit

                local climbVelY = 0
                if isClimbForward then
                    climbVelY = climbSpeed
                elseif isClimbBackward then
                    climbVelY = -climbSpeed
                end

                local climbVelX = 0
                local climbVelZ = 0
                if isClimbLeft then
                    local sideMove = -wallRight * (climbSpeed * 0.8)
                    climbVelX = climbVelX + sideMove.X
                    climbVelZ = climbVelZ + sideMove.Z
                elseif isClimbRight then
                    local sideMove = wallRight * (climbSpeed * 0.8)
                    climbVelX = climbVelX + sideMove.X
                    climbVelZ = climbVelZ + sideMove.Z
                end

                local stickForce = -Vector3.new(hitWallNormal.X, 0, hitWallNormal.Z).Unit * 3.5

                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                    hrp.AssemblyLinearVelocity = Vector3.new(hitWallNormal.X * 28, 55, hitWallNormal.Z * 28)
                    humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                else
                    if climbVelY ~= 0 or climbVelX ~= 0 or climbVelZ ~= 0 then
                        hrp.AssemblyLinearVelocity = Vector3.new(stickForce.X + climbVelX, climbVelY, stickForce.Z + climbVelZ)
                        humanoid:ChangeState(Enum.HumanoidStateType.Climbing)
                    else
                        hrp.AssemblyLinearVelocity = Vector3.new(stickForce.X, 0.15, stickForce.Z)
                        humanoid:ChangeState(Enum.HumanoidStateType.Climbing)
                    end
                end
            else
                if humanoid:GetState() == Enum.HumanoidStateType.Climbing then
                    humanoid:ChangeState(Enum.HumanoidStateType.Running)
                end
                local _, cy, _ = hrp.CFrame:ToOrientation()
                if math.abs(hrp.CFrame.LookVector.Y) > 0.15 or math.abs(hrp.CFrame.UpVector.Y - 1) > 0.05 then
                    hrp.CFrame = CFrame.new(hrp.Position) * CFrame.Angles(0, cy, 0)
                end
            end
        end
    end)
end)
addConnection(movementConn)

antiRagdollCharConn = nil
antiRagdollStateConn = nil

local function enforceAntiRagdollOnChar(char)
    if not char then return end
    pcall(function()
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
            hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
            if hum.PlatformStand and not (V.Fly or V.DesyncFly) then
                hum.PlatformStand = false
            end
        end

        for _, obj in ipairs(char:GetDescendants()) do
            if obj:IsA("Motor6D") and not obj.Enabled then
                obj.Enabled = true
            elseif obj:IsA("BallSocketConstraint") and (obj.Name:lower():find("ragdoll") or obj.Name:lower():find("joint") or obj.Name:lower():find("fall")) then
                pcall(function() obj:Destroy() end)
            elseif obj:IsA("BoolValue") then
                local n = obj.Name:lower()
                if n:find("ragdoll") or n:find("stun") or n:find("knocked") or n:find("fall") or n:find("down") or n:find("rag") then
                    if obj.Value == true then obj.Value = false end
                end
            end
        end
    end)
end

function toggleAntiRagdoll(enabled)
    V.AntiRagdoll = enabled
    pcall(function()
        if V.AntiRagdollConn then V.AntiRagdollConn:Disconnect() V.AntiRagdollConn = nil end
        if antiRagdollCharConn then antiRagdollCharConn:Disconnect() antiRagdollCharConn = nil end
        if antiRagdollStateConn then antiRagdollStateConn:Disconnect() antiRagdollStateConn = nil end

        if enabled then
            local char = LocalPlayer.Character
            enforceAntiRagdollOnChar(char)

            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum then
                antiRagdollStateConn = hum.StateChanged:Connect(function(oldState, newState)
                    if not V.AntiRagdoll then return end
                    if newState == Enum.HumanoidStateType.Ragdoll or newState == Enum.HumanoidStateType.FallingDown then
                        pcall(function()
                            hum:ChangeState(Enum.HumanoidStateType.GettingUp)
                        end)
                    end
                end)
                addConnection(antiRagdollStateConn)
            end

            -- Verification legere sans bloquer le moteur physique
            local timer = 0
            V.AntiRagdollConn = RunService.Heartbeat:Connect(function(dt)
                if not V.AntiRagdoll then return end
                timer = timer + dt
                if timer < 0.2 then return end
                timer = 0

                pcall(function()
                    local c = LocalPlayer.Character
                    if not c then return end
                    local h = c:FindFirstChildOfClass("Humanoid")
                    if h then
                        if h.PlatformStand and not (V.Fly or V.DesyncFly or V.SuperJumpCharge) then
                            h.PlatformStand = false
                            h:ChangeState(Enum.HumanoidStateType.GettingUp)
                        end
                        local st = h:GetState()
                        if st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.FallingDown then
                            h:ChangeState(Enum.HumanoidStateType.GettingUp)
                        end
                    end

                    for _, child in ipairs(c:GetDescendants()) do
                        if child:IsA("Motor6D") and not child.Enabled then
                            child.Enabled = true
                        elseif child:IsA("BallSocketConstraint") and (child.Name:lower():find("ragdoll") or child.Name:lower():find("joint") or child.Name:lower():find("fall")) then
                            pcall(function() child:Destroy() end)
                        elseif child:IsA("BoolValue") then
                            local n = child.Name:lower()
                            if n:find("ragdoll") or n:find("stun") or n:find("knocked") or n:find("down") or n:find("rag") then
                                if child.Value == true then child.Value = false end
                            end
                        end
                    end
                end)
            end)
            addConnection(V.AntiRagdollConn)

            antiRagdollCharConn = LocalPlayer.CharacterAdded:Connect(function(newChar)
                if V.AntiRagdoll then
                    task.wait(0.3)
                    enforceAntiRagdollOnChar(newChar)
                    local newHum = newChar:WaitForChild("Humanoid", 3) or newChar:FindFirstChildOfClass("Humanoid")
                    if newHum then
                        if antiRagdollStateConn then antiRagdollStateConn:Disconnect() end
                        antiRagdollStateConn = newHum.StateChanged:Connect(function(oldState, newState)
                            if not V.AntiRagdoll then return end
                            if newState == Enum.HumanoidStateType.Ragdoll or newState == Enum.HumanoidStateType.FallingDown then
                                pcall(function()
                                    newHum:ChangeState(Enum.HumanoidStateType.GettingUp)
                                end)
                            end
                        end)
                        addConnection(antiRagdollStateConn)
                    end
                end
            end)
            addConnection(antiRagdollCharConn)

            notify("Protection", "Anti-Ragdoll ON", Color3.fromRGB(80, 200, 120))
        else
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum then
                pcall(function()
                    hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
                    hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
                end)
            end
            notify("Protection", "Anti-Ragdoll OFF", Color3.fromRGB(255, 90, 90))
        end
    end)
end
_G.toggleAntiRagdoll = toggleAntiRagdoll

function applyInstant(prompt)
    if V.InstInteract and prompt:IsA("ProximityPrompt") then
        prompt.HoldDuration = 0
    end
end

function toggleInstantInteract(enabled)
    V.InstInteract = enabled
    if enabled then
        for _, obj in pairs(workspace:GetDescendants()) do
            if obj:IsA("ProximityPrompt") then applyInstant(obj) end
        end
        V.Inst1 = workspace.DescendantAdded:Connect(function(obj) applyInstant(obj) end)
        V.Inst2 = ProximityPromptService.PromptShown:Connect(function(prompt) applyInstant(prompt) end)
        addConnection(V.Inst1)
        addConnection(V.Inst2)
        notify("Me","Instant Interact ON", Color3.fromRGB(80, 200, 120))
    else
        if V.Inst1 then V.Inst1:Disconnect() V.Inst1 = nil end
        if V.Inst2 then V.Inst2:Disconnect() V.Inst2 = nil end
        notify("Me","Instant Interact OFF (Rejoin to restore)", Color3.fromRGB(255, 90, 90))
    end
end

function applyInfiniteRange(prompt)
    if V.InfRange and prompt:IsA("ProximityPrompt") then
        if not Cache.Distances[prompt] then
            Cache.Distances[prompt] = {
                MaxActivationDistance = prompt.MaxActivationDistance,
                RequiresLineOfSight = prompt.RequiresLineOfSight
            }
        end
        prompt.MaxActivationDistance = 99999
        prompt.RequiresLineOfSight = false
    end
end

function toggleInfiniteRange(enabled)
    V.InfRange = enabled
    if enabled then
        for _, obj in pairs(workspace:GetDescendants()) do
            if obj:IsA("ProximityPrompt") then applyInfiniteRange(obj) end
        end
        V.Inf1 = workspace.DescendantAdded:Connect(function(obj) applyInfiniteRange(obj) end)
        V.Inf2 = ProximityPromptService.PromptShown:Connect(function(prompt) applyInfiniteRange(prompt) end)
        V.InfRangeConn = RunService.RenderStepped:Connect(function()
            for prompt, _ in pairs(Cache.Distances) do
                if prompt and prompt.Parent then
                    prompt.MaxActivationDistance = 99999
                    prompt.RequiresLineOfSight = false
                else
                    Cache.Distances[prompt] = nil
                end
            end
        end)
        addConnection(V.Inf1)
        addConnection(V.Inf2)
        addConnection(V.InfRangeConn)
        notify("Me","Infinite Interact Range ON", Color3.fromRGB(80, 200, 120))
    else
        if V.Inf1 then V.Inf1:Disconnect() V.Inf1 = nil end
        if V.Inf2 then V.Inf2:Disconnect() V.Inf2 = nil end
        if V.InfRangeConn then V.InfRangeConn:Disconnect() V.InfRangeConn = nil end
        for prompt, data in pairs(Cache.Distances) do
            if prompt and prompt.Parent then
                prompt.MaxActivationDistance = data.MaxActivationDistance
                prompt.RequiresLineOfSight = data.RequiresLineOfSight
            end
        end
        Cache.Distances = {}
        notify("Me","Infinite Interact Range OFF", Color3.fromRGB(255, 90, 90))
    end
end

local _FPSBoostCache = {
    Parts = {},
    Decals = {},
    Effects = {},
    Lighting = {},
    Terrain = {}
}

function applyFPSBoost(obj)
    if not V.FPSBoost then return end
    pcall(function()
        if obj:IsA("BasePart") then
            if not _FPSBoostCache.Parts[obj] then
                _FPSBoostCache.Parts[obj] = {
                    Material = obj.Material,
                    Reflectance = obj.Reflectance,
                    CastShadow = obj.CastShadow
                }
            end
            obj.Material = Enum.Material.SmoothPlastic
            obj.Reflectance = 0
            obj.CastShadow = false
        elseif obj:IsA("Decal") or obj:IsA("Texture") then
            if not _FPSBoostCache.Decals[obj] then
                _FPSBoostCache.Decals[obj] = obj.Transparency
            end
            obj.Transparency = 1
        elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") or obj:IsA("Explosion") or obj:IsA("Highlight") or obj:IsA("PostEffect") then
            if not _FPSBoostCache.Effects[obj] then
                _FPSBoostCache.Effects[obj] = obj.Enabled
            end
            obj.Enabled = false
        end
    end)
end

function toggleFPSBooster(enabled)
    V.FPSBoost = enabled
    if enabled then
        -- 1. Sauvegarde du Lighting sans toucher a la distance de rendu (Render Distance preservee a 100%)
        _FPSBoostCache.Lighting.GlobalShadows = Lighting.GlobalShadows
        Lighting.GlobalShadows = false

        -- 2. Sauvegarde et optimisation du Terrain (Eau & Herbe volumetrique)
        local terr = workspace:FindFirstChildOfClass("Terrain")
        if terr then
            _FPSBoostCache.Terrain = {
                WaterWaveSize = terr.WaterWaveSize,
                WaterWaveSpeed = terr.WaterWaveSpeed,
                WaterReflectance = terr.WaterReflectance,
                WaterTransparency = terr.WaterTransparency,
                Decoration = terr.Decoration
            }
            pcall(function()
                terr.WaterWaveSize = 0
                terr.WaterWaveSpeed = 0
                terr.WaterReflectance = 0
                terr.WaterTransparency = 0
                terr.Decoration = false
            end)
        end

        -- 3. Application massive sur toute la map et le Lighting
        for _, obj in ipairs(workspace:GetDescendants()) do
            applyFPSBoost(obj)
        end
        for _, obj in ipairs(Lighting:GetChildren()) do
            applyFPSBoost(obj)
        end

        -- 4. Ecouteurs d'ajouts dynamiques
        if V.FPSBoost1 then V.FPSBoost1:Disconnect() end
        if V.FPSBoost2 then V.FPSBoost2:Disconnect() end
        V.FPSBoost1 = workspace.DescendantAdded:Connect(function(obj)
            applyFPSBoost(obj)
        end)
        V.FPSBoost2 = Lighting.ChildAdded:Connect(function(obj)
            applyFPSBoost(obj)
        end)

        notify("Server", "FPS Booster Ultra ON (Distance intacte)", Color3.fromRGB(80, 200, 120))
    else
        -- Deconnexion des ecouteurs
        if V.FPSBoost1 then V.FPSBoost1:Disconnect() V.FPSBoost1 = nil end
        if V.FPSBoost2 then V.FPSBoost2:Disconnect() V.FPSBoost2 = nil end

        -- Restauration exacte de toutes les parties
        for obj, data in pairs(_FPSBoostCache.Parts) do
            if obj and obj.Parent then
                pcall(function()
                    obj.Material = data.Material
                    obj.Reflectance = data.Reflectance
                    obj.CastShadow = data.CastShadow
                end)
            end
        end

        -- Restauration des Decals et Textures
        for obj, origTrans in pairs(_FPSBoostCache.Decals) do
            if obj and obj.Parent then
                pcall(function()
                    obj.Transparency = origTrans
                end)
            end
        end

        -- Restauration des particules et effets
        for obj, origEnabled in pairs(_FPSBoostCache.Effects) do
            if obj and obj.Parent then
                pcall(function()
                    obj.Enabled = origEnabled
                end)
            end
        end

        -- Restauration du Terrain
        local terr = workspace:FindFirstChildOfClass("Terrain")
        if terr and _FPSBoostCache.Terrain.Decoration ~= nil then
            pcall(function()
                terr.WaterWaveSize = _FPSBoostCache.Terrain.WaterWaveSize
                terr.WaterWaveSpeed = _FPSBoostCache.Terrain.WaterWaveSpeed
                terr.WaterReflectance = _FPSBoostCache.Terrain.WaterReflectance
                terr.WaterTransparency = _FPSBoostCache.Terrain.WaterTransparency
                terr.Decoration = _FPSBoostCache.Terrain.Decoration
            end)
        end

        -- Restauration du Lighting
        if _FPSBoostCache.Lighting.GlobalShadows ~= nil then
            Lighting.GlobalShadows = _FPSBoostCache.Lighting.GlobalShadows
        else
            Lighting.GlobalShadows = true
        end

        _FPSBoostCache.Parts = {}
        _FPSBoostCache.Decals = {}
        _FPSBoostCache.Effects = {}
        _FPSBoostCache.Lighting = {}
        _FPSBoostCache.Terrain = {}

        notify("Server", "FPS Booster OFF (Monde restaure)", Color3.fromRGB(255, 90, 90))
    end
end

-- ==============================================================
-- [NUIT DE JOLLY : FULL BRIGHT & NO FOG PERSISTANTS + ANTI-VOLUMETRIQUE]
-- ==============================================================
V.NoFog = false
V.Fullbright = false
V.MonsterColor = Color3.fromRGB(255, 38, 60)

local _JollyBaseLighting = {
    Brightness = Lighting.Brightness,
    ClockTime = Lighting.ClockTime,
    GlobalShadows = Lighting.GlobalShadows,
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient,
    ColorShift_Bottom = Lighting.ColorShift_Bottom,
    ColorShift_Top = Lighting.ColorShift_Top,
    ExposureCompensation = Lighting.ExposureCompensation,
    FogEnd = Lighting.FogEnd,
    FogStart = Lighting.FogStart,
    FogColor = Lighting.FogColor,
}
local _JollyPostEffectsCache = {}
local _JollyAtmosphereCache = {}
local _JollyCloudsCache = {}
local _JollyNoFogEffectsCache = {}
local _JollyNoFogParticlesCache = {}
local _JollyNoFogPartsCache = {}
local _JollyNoFogPropConns = {}

local function captureAtmosphereState(atm)
    if atm and atm:IsA("Atmosphere") and not _JollyAtmosphereCache[atm] then
        _JollyAtmosphereCache[atm] = {
            Density = atm.Density,
            Offset = atm.Offset,
            Haze = atm.Haze,
            Glare = atm.Glare,
        }
    end
end

local function captureCloudsState(cl)
    if cl and cl:IsA("Clouds") and not _JollyCloudsCache[cl] then
        _JollyCloudsCache[cl] = {
            Cover = cl.Cover,
            Density = cl.Density,
            Enabled = cl.Enabled,
        }
    end
end

local function isFogNamedObj(inst)
    if not inst then return false end
    local n = string.lower(inst.Name or "")
    local pn = (inst.Parent and string.lower(inst.Parent.Name or "")) or ""
    local combined = n .. " " .. pn
    return string.find(combined, "fog", 1, true)
        or string.find(combined, "mist", 1, true)
        or string.find(combined, "haze", 1, true)
        or string.find(combined, "brouillard", 1, true)
        or string.find(combined, "brume", 1, true)
end

local function enforceFullbrightStep()
    if not V.Fullbright then return end
    if Lighting.GlobalShadows ~= false then Lighting.GlobalShadows = false end
    if Lighting.Brightness ~= 3 then Lighting.Brightness = 3 end
    local white = Color3.fromRGB(255, 255, 255)
    if Lighting.Ambient ~= white then Lighting.Ambient = white end
    if Lighting.OutdoorAmbient ~= white then Lighting.OutdoorAmbient = white end
    if Lighting.ClockTime ~= 14 then Lighting.ClockTime = 14 end
    if Lighting.ExposureCompensation < 0.1 then Lighting.ExposureCompensation = 0.15 end
    for _, eff in ipairs(Lighting:GetChildren()) do
        if eff:IsA("ColorCorrectionEffect") or eff:IsA("BlurEffect") or eff:IsA("DepthOfFieldEffect") or eff:IsA("BloomEffect") then
            if _JollyPostEffectsCache[eff] == nil then
                _JollyPostEffectsCache[eff] = eff.Enabled
            end
            if eff.Enabled then eff.Enabled = false end
        end
    end
end

local function cleanupFullbright()
    V.Fullbright = false
    if V.FullbrightConn then
        pcall(function() V.FullbrightConn:Disconnect() end)
        V.FullbrightConn = nil
    end
    pcall(function()
        Lighting.GlobalShadows = _JollyBaseLighting.GlobalShadows
        Lighting.Brightness = _JollyBaseLighting.Brightness
        Lighting.Ambient = _JollyBaseLighting.Ambient
        Lighting.OutdoorAmbient = _JollyBaseLighting.OutdoorAmbient
        Lighting.ClockTime = _JollyBaseLighting.ClockTime
        Lighting.ExposureCompensation = _JollyBaseLighting.ExposureCompensation
        Lighting.ColorShift_Bottom = _JollyBaseLighting.ColorShift_Bottom
        Lighting.ColorShift_Top = _JollyBaseLighting.ColorShift_Top
    end)
    for eff, origState in pairs(_JollyPostEffectsCache) do
        if eff and eff.Parent then
            pcall(function() eff.Enabled = origState end)
        end
    end
    _JollyPostEffectsCache = {}
end
_G.cleanupFullbright = cleanupFullbright

function toggleFullbright(enabled)
    local nextState = (enabled ~= nil) and (enabled == true) or (not V.Fullbright)
    V.Fullbright = nextState
    if V.FullbrightConn then
        pcall(function() V.FullbrightConn:Disconnect() end)
        V.FullbrightConn = nil
    end
    if nextState then
        _JollyBaseLighting.GlobalShadows = Lighting.GlobalShadows
        _JollyBaseLighting.Brightness = Lighting.Brightness
        _JollyBaseLighting.Ambient = Lighting.Ambient
        _JollyBaseLighting.OutdoorAmbient = Lighting.OutdoorAmbient
        _JollyBaseLighting.ClockTime = Lighting.ClockTime
        _JollyBaseLighting.ExposureCompensation = Lighting.ExposureCompensation
        _JollyBaseLighting.ColorShift_Bottom = Lighting.ColorShift_Bottom
        _JollyBaseLighting.ColorShift_Top = Lighting.ColorShift_Top

        enforceFullbrightStep()
        V.FullbrightConn = RunService.RenderStepped:Connect(enforceFullbrightStep)
        addConnection(V.FullbrightConn)
        notify("3xploit", "Full Bright ACTIVÉ (Anti-Obscurité verrouillé)", Color3.fromRGB(80, 200, 120))
    else
        cleanupFullbright()
        notify("3xploit", "Full Bright DÉSACTIVÉ", Color3.fromRGB(255, 90, 90))
    end
end
_G.toggleFullbright = toggleFullbright

local function neutralizeAtmosphere(atm)
    if not atm or not atm:IsA("Atmosphere") then return end
    captureAtmosphereState(atm)
    if atm.Density ~= 0 then atm.Density = 0 end
    if atm.Offset ~= 0 then atm.Offset = 0 end
    if atm.Haze ~= 0 then atm.Haze = 0 end
    if atm.Glare ~= 0 then atm.Glare = 0 end
    if not _JollyNoFogPropConns[atm] then
        _JollyNoFogPropConns[atm] = atm.Changed:Connect(function()
            if not V.NoFog or not atm.Parent then return end
            pcall(function()
                if atm.Density ~= 0 then atm.Density = 0 end
                if atm.Offset ~= 0 then atm.Offset = 0 end
                if atm.Haze ~= 0 then atm.Haze = 0 end
                if atm.Glare ~= 0 then atm.Glare = 0 end
            end)
        end)
    end
end

local function neutralizeFogVisualObj(obj)
    if not obj or not obj.Parent then return end
    if obj:IsA("Atmosphere") then
        neutralizeAtmosphere(obj)
    elseif obj:IsA("Clouds") then
        captureCloudsState(obj)
        if obj.Enabled then obj.Enabled = false end
    elseif obj:IsA("DepthOfFieldEffect") then
        if _JollyNoFogEffectsCache[obj] == nil then
            _JollyNoFogEffectsCache[obj] = obj.Enabled
        end
        if obj.Enabled then obj.Enabled = false end
    elseif (obj:IsA("ParticleEmitter") or obj:IsA("Smoke") or obj:IsA("Beam")) and isFogNamedObj(obj) then
        if _JollyNoFogParticlesCache[obj] == nil then
            _JollyNoFogParticlesCache[obj] = obj.Enabled
        end
        if obj.Enabled then obj.Enabled = false end
    elseif obj:IsA("BasePart") and isFogNamedObj(obj) and (obj.CanCollide == false or obj.Transparency > 0.05) then
        if _JollyNoFogPartsCache[obj] == nil then
            _JollyNoFogPartsCache[obj] = obj.Transparency
        end
        obj.Transparency = 1
    end
end

local function enforceNoFogStep()
    if not V.NoFog then return end
    if Lighting.FogStart ~= 9e8 then Lighting.FogStart = 9e8 end
    if Lighting.FogEnd ~= 9e9 then Lighting.FogEnd = 9e9 end
    for _, child in ipairs(Lighting:GetDescendants()) do
        if child:IsA("Atmosphere") then
            neutralizeAtmosphere(child)
        elseif child:IsA("Clouds") then
            captureCloudsState(child)
            if child.Enabled then child.Enabled = false end
        elseif child:IsA("DepthOfFieldEffect") then
            if _JollyNoFogEffectsCache[child] == nil then
                _JollyNoFogEffectsCache[child] = child.Enabled
            end
            if child.Enabled then child.Enabled = false end
        end
    end
    local cam = workspace.CurrentCamera
    if cam then
        for _, child in ipairs(cam:GetDescendants()) do
            if child:IsA("DepthOfFieldEffect") or child:IsA("Atmosphere") or isFogNamedObj(child) then
                neutralizeFogVisualObj(child)
            end
        end
    end
end

local function cleanupNoFog()
    V.NoFog = false
    pcall(function() RunService:UnbindFromRenderStep("PearlNoFogLock") end)
    if V.NoFogConn then pcall(function() V.NoFogConn:Disconnect() end) V.NoFogConn = nil end
    if V.NoFogHbConn then pcall(function() V.NoFogHbConn:Disconnect() end) V.NoFogHbConn = nil end
    if V.NoFogLightingConn then pcall(function() V.NoFogLightingConn:Disconnect() end) V.NoFogLightingConn = nil end
    if V.NoFogLightingAddConn then pcall(function() V.NoFogLightingAddConn:Disconnect() end) V.NoFogLightingAddConn = nil end
    if V.NoFogWorkspaceAddConn then pcall(function() V.NoFogWorkspaceAddConn:Disconnect() end) V.NoFogWorkspaceAddConn = nil end

    for inst, conn in pairs(_JollyNoFogPropConns) do
        pcall(function() conn:Disconnect() end)
    end
    _JollyNoFogPropConns = {}

    pcall(function()
        Lighting.FogStart = _JollyBaseLighting.FogStart
        Lighting.FogEnd = _JollyBaseLighting.FogEnd
        Lighting.FogColor = _JollyBaseLighting.FogColor
    end)
    for atm, data in pairs(_JollyAtmosphereCache) do
        if atm and atm.Parent then
            pcall(function()
                atm.Density = data.Density
                atm.Offset = data.Offset
                atm.Haze = data.Haze
                atm.Glare = data.Glare
            end)
        end
    end
    _JollyAtmosphereCache = {}
    for cl, data in pairs(_JollyCloudsCache) do
        if cl and cl.Parent then
            pcall(function()
                cl.Cover = data.Cover
                cl.Density = data.Density
                cl.Enabled = data.Enabled
            end)
        end
    end
    _JollyCloudsCache = {}
    for eff, origState in pairs(_JollyNoFogEffectsCache) do
        if eff and eff.Parent then
            pcall(function() eff.Enabled = origState end)
        end
    end
    _JollyNoFogEffectsCache = {}
    for pt, origState in pairs(_JollyNoFogParticlesCache) do
        if pt and pt.Parent then
            pcall(function() pt.Enabled = origState end)
        end
    end
    _JollyNoFogParticlesCache = {}
    for part, origTrans in pairs(_JollyNoFogPartsCache) do
        if part and part.Parent then
            pcall(function() part.Transparency = origTrans end)
        end
    end
    _JollyNoFogPartsCache = {}
end
_G.cleanupNoFog = cleanupNoFog

function toggleNoFog(enabled)
    local nextState = (enabled ~= nil) and (enabled == true) or (not V.NoFog)
    cleanupNoFog()
    V.NoFog = nextState

    if nextState then
        _JollyBaseLighting.FogStart = Lighting.FogStart
        _JollyBaseLighting.FogEnd = Lighting.FogEnd
        _JollyBaseLighting.FogColor = Lighting.FogColor

        for _, child in ipairs(Lighting:GetDescendants()) do
            neutralizeFogVisualObj(child)
        end
        local terr = workspace:FindFirstChildOfClass("Terrain")
        if terr then
            for _, child in ipairs(terr:GetChildren()) do
                neutralizeFogVisualObj(child)
            end
        end
        task.spawn(function()
            for _, obj in ipairs(workspace:GetDescendants()) do
                if not V.NoFog then break end
                if isFogNamedObj(obj) or obj:IsA("DepthOfFieldEffect") or obj:IsA("Atmosphere") then
                    neutralizeFogVisualObj(obj)
                end
            end
        end)

        enforceNoFogStep()
        pcall(function()
            RunService:BindToRenderStep("PearlNoFogLock", Enum.RenderPriority.Last.Value, enforceNoFogStep)
        end)
        V.NoFogHbConn = RunService.Heartbeat:Connect(enforceNoFogStep)
        addConnection(V.NoFogHbConn)

        V.NoFogLightingConn = Lighting.Changed:Connect(function(prop)
            if not V.NoFog then return end
            if prop == "FogStart" or prop == "FogEnd" then
                pcall(function()
                    if Lighting.FogStart ~= 9e8 then Lighting.FogStart = 9e8 end
                    if Lighting.FogEnd ~= 9e9 then Lighting.FogEnd = 9e9 end
                end)
            end
        end)
        addConnection(V.NoFogLightingConn)

        V.NoFogLightingAddConn = Lighting.DescendantAdded:Connect(function(obj)
            if V.NoFog then
                task.defer(function() neutralizeFogVisualObj(obj) end)
            end
        end)
        addConnection(V.NoFogLightingAddConn)

        V.NoFogWorkspaceAddConn = workspace.DescendantAdded:Connect(function(obj)
            if V.NoFog and (isFogNamedObj(obj) or obj:IsA("DepthOfFieldEffect") or obj:IsA("Atmosphere")) then
                task.defer(function() neutralizeFogVisualObj(obj) end)
            end
        end)
        addConnection(V.NoFogWorkspaceAddConn)

        notify("3xploit", "No Fog ACTIVÉ (Brouillard, Atmosphere & Particules coupés)", Color3.fromRGB(80, 200, 120))
    else
        notify("3xploit", "No Fog DÉSACTIVÉ", Color3.fromRGB(255, 90, 90))
    end
end
_G.toggleNoFog = toggleNoFog

ESPGui = Instance.new("ScreenGui")
ESPGui.Name = "PearlESP"
ESPGui.ResetOnSpawn = false
ESPGui.DisplayOrder = 100
ESPGui.IgnoreGuiInset = true
ESPGui.Enabled = false
ESPGui.Parent = parentTarget

function clearESP()
    for player, obj in pairs(V.ESPObjects) do
        if obj.conn then obj.conn:Disconnect() end
        if obj.box then obj.box:Destroy() end
        if obj.nameLabel then obj.nameLabel:Destroy() end
        if obj.distLabel then obj.distLabel:Destroy() end
        if obj.highlight then obj.highlight:Destroy() end
        if obj.healthBg then obj.healthBg:Destroy() end
        if obj.healthPvText then obj.healthPvText:Destroy() end
        if obj.weaponLabel then obj.weaponLabel:Destroy() end
        if obj.skeletonFolder then obj.skeletonFolder:Destroy() end
        if obj.skeletonHead then obj.skeletonHead:Destroy() end
        if obj.tracerLine then obj.tracerLine:Destroy() end
    end
    V.ESPObjects = {}
end

function createESPForCharacter(charInstance, customName)
    if not charInstance or V.ESPObjects[charInstance] then return end
    if charInstance == LocalPlayer.Character and not V.ESPSelf then return end

    local box = Instance.new("Frame")
    box.Visible = false
    box.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 0
    box.Parent = ESPGui

    local boxStroke = Instance.new("UIStroke")
    boxStroke.Thickness = 1.5
    boxStroke.Parent = box

    local corners = {}
    for i = 1, 8 do
        local cLine = Instance.new("Frame")
        cLine.BorderSizePixel = 0
        cLine.Visible = false
        cLine.ZIndex = 5
        cLine.Parent = box
        table.insert(corners, cLine)
    end

    local nameLabel = Instance.new("TextLabel")
    nameLabel.Visible = false
    nameLabel.BackgroundTransparency = 1
    nameLabel.Font = Enum.Font.GothamMedium
    nameLabel.TextSize = 13
    nameLabel.TextStrokeTransparency = 0
    nameLabel.TextColor3 = V.ESPColor
    nameLabel.Parent = ESPGui

    local distLabel = Instance.new("TextLabel")
    distLabel.Visible = false
    distLabel.BackgroundTransparency = 1
    distLabel.Font = Enum.Font.GothamMedium
    distLabel.TextSize = 12
    distLabel.TextStrokeTransparency = 0
    distLabel.TextColor3 = V.ESPColor
    distLabel.Parent = ESPGui

    local highlight = Instance.new("Highlight")
    highlight.FillColor = V.ESPColor
    highlight.OutlineColor = V.ESPColor
    highlight.FillTransparency = 0.5
    highlight.Enabled = false
    highlight.Parent = nil

    local healthBg = Instance.new("Frame")
    healthBg.Visible = false
    healthBg.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    healthBg.BorderSizePixel = 0
    healthBg.Parent = ESPGui

    local healthBar = Instance.new("Frame")
    healthBar.BorderSizePixel = 0
    healthBar.BackgroundColor3 = Color3.fromRGB(0, 255, 100)
    healthBar.Parent = healthBg

    local healthPvText = Instance.new("TextLabel")
    healthPvText.Visible = false
    healthPvText.BackgroundTransparency = 1
    healthPvText.Font = Enum.Font.GothamBold
    healthPvText.TextSize = 10
    healthPvText.TextStrokeTransparency = 0
    healthPvText.TextColor3 = Color3.fromRGB(0, 230, 120)
    healthPvText.Parent = ESPGui

    local weaponLabel = Instance.new("TextLabel")
    weaponLabel.Visible = false
    weaponLabel.BackgroundTransparency = 1
    weaponLabel.Font = Enum.Font.GothamMedium
    weaponLabel.TextSize = 11
    weaponLabel.TextStrokeTransparency = 0
    weaponLabel.TextColor3 = Color3.fromRGB(255, 220, 100)
    weaponLabel.Parent = ESPGui

    local skeletonFolder = Instance.new("Folder")
    skeletonFolder.Name = "SkeletonLines_" .. (customName or charInstance.Name)
    skeletonFolder.Parent = ESPGui

    local skeletonHead = Instance.new("Frame")
    skeletonHead.Name = "SkeletonHead"
    skeletonHead.AnchorPoint = Vector2.new(0.5, 0.5)
    skeletonHead.BackgroundTransparency = 1
    skeletonHead.BorderSizePixel = 0
    skeletonHead.Visible = false
    skeletonHead.Parent = ESPGui
    local skeletonHeadStroke = Instance.new("UIStroke")
    skeletonHeadStroke.Color = V.ESPColor
    skeletonHeadStroke.Thickness = V.ESPSkeletonThickness or 1.5
    skeletonHeadStroke.Parent = skeletonHead
    local skeletonHeadCorner = Instance.new("UICorner")
    skeletonHeadCorner.CornerRadius = UDim.new(1, 0)
    skeletonHeadCorner.Parent = skeletonHead

    local tracerLine = Instance.new("Frame")
    tracerLine.Visible = false
    tracerLine.BorderSizePixel = 0
    tracerLine.BackgroundColor3 = V.ESPColor
    tracerLine.AnchorPoint = Vector2.new(0.5, 0.5)
    tracerLine.Parent = ESPGui

    V.ESPObjects[charInstance] = {
        box = box, boxStroke = boxStroke, nameLabel = nameLabel, distLabel = distLabel, highlight = highlight,
        healthBg = healthBg, healthBar = healthBar, healthPvText = healthPvText, weaponLabel = weaponLabel,
        skeletonFolder = skeletonFolder, skeletonHead = skeletonHead, skeletonHeadStroke = skeletonHeadStroke, tracerLine = tracerLine
    }

    local conn = RunService.RenderStepped:Connect(function()
        local char = charInstance
        if not char or not char.Parent or not V.ESP then
            box.Visible = false
            nameLabel.Visible = false
            distLabel.Visible = false
            highlight.Parent = nil
            healthBg.Visible = false
            healthPvText.Visible = false
            weaponLabel.Visible = false
            skeletonFolder:ClearAllChildren()
            skeletonHead.Visible = false
            tracerLine.Visible = false
            return
        end
        local hrp = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Head")
        local head = char:FindFirstChild("Head") or hrp
        local hum = char:FindFirstChildOfClass("Humanoid")
        local localChar = LocalPlayer.Character
        local localRoot = localChar and (localChar:FindFirstChild("HumanoidRootPart") or localChar:FindFirstChildWhichIsA("BasePart"))
        local targetRoot = hrp or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Head") or char:FindFirstChildWhichIsA("BasePart")
        if not targetRoot or not localRoot then
            box.Visible = false
            nameLabel.Visible = false
            distLabel.Visible = false
            highlight.Parent = nil
            healthBg.Visible = false
            healthPvText.Visible = false
            weaponLabel.Visible = false
            skeletonFolder:ClearAllChildren()
            skeletonHead.Visible = false
            tracerLine.Visible = false
            return
        end

        local rootPart = hrp or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Head") or char:FindFirstChildWhichIsA("BasePart")
        local resolvedPos = (hrp and hrp.Position) or (rootPart and rootPart.Position) or Vector3.zero
        local resolvedHeadPos = (head and head.Position) or (resolvedPos + Vector3.new(0, 1.5, 0))



        local localHrp = localChar.HumanoidRootPart
        local dist = (localHrp.Position - resolvedPos).Magnitude

        local screenPos, onScreen = Camera:WorldToViewportPoint(resolvedPos)
        if not onScreen or screenPos.Z <= 0.5 then
            box.Visible = false
            for _, c in ipairs(corners) do c.Visible = false end
            nameLabel.Visible = false
            distLabel.Visible = false
            highlight.Parent = nil
            healthBg.Visible = false
            healthPvText.Visible = false
            weaponLabel.Visible = false
            if skeletonFolder then
                for _, child in ipairs(skeletonFolder:GetChildren()) do
                    child.Visible = false
                end
            end
            if skeletonHead then skeletonHead.Visible = false end
            tracerLine.Visible = false
            return
        end

        local vp = Camera.ViewportSize
        local depth = math.max(screenPos.Z, 1)
        local fovRad = math.rad(math.clamp(Camera.FieldOfView, 10, 120))
        local projectedHeight = (5.8 / (2 * depth * math.tan(fovRad / 2))) * vp.Y

        local headPos = Camera:WorldToViewportPoint(resolvedHeadPos + Vector3.new(0, 0.5, 0))
        local legPos = Camera:WorldToViewportPoint(resolvedPos - Vector3.new(0, 3, 0))
        
        local rawHeight
        if headPos.Z > 0.5 and legPos.Z > 0.5 then
            rawHeight = math.abs(headPos.Y - legPos.Y)
            if rawHeight > projectedHeight * 2.2 or rawHeight < projectedHeight * 0.4 then
                rawHeight = projectedHeight
            end
        else
            rawHeight = projectedHeight
        end

        local maxHeight = math.floor(vp.Y * 0.75)
        local height = math.clamp(rawHeight, 14, maxHeight)
        local width = math.clamp(height / 2.2, 8, math.floor(vp.X * 0.55))

        local boxVisible = V.ESPBox or V.ESPFilled or V.ESPCornerBox
        if boxVisible then
            box.Visible = true
            box.Size = UDim2.new(0, width, 0, height)
            box.Position = UDim2.new(0, screenPos.X - width/2, 0, screenPos.Y - height/2)
            boxStroke.Color = V.ESPColor
            boxStroke.Thickness = V.ESPBox and 1.5 or 0
            if V.ESPFilled then
                box.BackgroundColor3 = V.ESPColor
                box.BackgroundTransparency = 0.75
            else
                box.BackgroundTransparency = 1
            end

            if V.ESPCornerBox then
                local cLen = math.clamp(math.floor(width * 0.28), 4, 18)
                corners[1].Size = UDim2.new(0, cLen, 0, 1.5)
                corners[1].Position = UDim2.new(0, 0, 0, 0)
                corners[2].Size = UDim2.new(0, 1.5, 0, cLen)
                corners[2].Position = UDim2.new(0, 0, 0, 0)

                corners[3].Size = UDim2.new(0, cLen, 0, 1.5)
                corners[3].Position = UDim2.new(1, -cLen, 0, 0)
                corners[4].Size = UDim2.new(0, 1.5, 0, cLen)
                corners[4].Position = UDim2.new(1, -1.5, 0, 0)

                corners[5].Size = UDim2.new(0, cLen, 0, 1.5)
                corners[5].Position = UDim2.new(0, 0, 1, -1.5)
                corners[6].Size = UDim2.new(0, 1.5, 0, cLen)
                corners[6].Position = UDim2.new(0, 0, 1, -cLen)

                corners[7].Size = UDim2.new(0, cLen, 0, 1.5)
                corners[7].Position = UDim2.new(1, -cLen, 1, -1.5)
                corners[8].Size = UDim2.new(0, 1.5, 0, cLen)
                corners[8].Position = UDim2.new(1, -1.5, 1, -cLen)

                for _, c in ipairs(corners) do
                    c.BackgroundColor3 = V.ESPColor
                    c.Visible = true
                end
            else
                for _, c in ipairs(corners) do c.Visible = false end
            end
        else
            box.Visible = false
            for _, c in ipairs(corners) do c.Visible = false end
        end

        if V.ESPGlow then
            highlight.Parent = char
            highlight.FillColor = V.ESPColor
            highlight.OutlineColor = V.ESPColor
            highlight.Enabled = true
        else
            highlight.Parent = nil
        end

        if V.ESPName then
            nameLabel.Visible = true
            nameLabel.Text = customName or char.Name
            nameLabel.TextColor3 = V.ESPColor
            nameLabel.Size = UDim2.new(0, 200, 0, 20)
            nameLabel.Position = UDim2.new(0, screenPos.X - 100, 0, screenPos.Y - height/2 - 18)
        else
            nameLabel.Visible = false
        end

        if V.ESPDist then
            distLabel.Visible = true
            distLabel.Text = math.floor(dist) .."m"
            distLabel.TextColor3 = V.ESPColor
            distLabel.Size = UDim2.new(0, 200, 0, 20)
            distLabel.Position = UDim2.new(0, screenPos.X - 100, 0, screenPos.Y + height/2 + 2)
        else
            distLabel.Visible = false
        end

        if V.ESPHealth and hum then
            healthBg.Visible = true
            local barWidth = 4
            healthBg.Size = UDim2.new(0, barWidth, 0, height)
            healthBg.Position = UDim2.new(0, screenPos.X - width/2 - 7, 0, screenPos.Y - height/2)
            
            local healthPct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
            healthBar.Size = UDim2.new(1, 0, healthPct, 0)
            healthBar.Position = UDim2.new(0, 0, 1 - healthPct, 0)
            healthBar.BackgroundColor3 = Color3.fromRGB(math.floor(255 * (1 - healthPct)), math.floor(255 * healthPct), 50)
        else
            healthBg.Visible = false
        end

        if V.ESPPV and hum then
            healthPvText.Visible = true
            local curHp = math.floor(hum.Health + 0.5)
            local maxHp = math.max(hum.MaxHealth, 1)
            local hpRatio = math.clamp(curHp / maxHp, 0, 1)
            healthPvText.Text = tostring(curHp) .. " PV"
            healthPvText.Size = UDim2.new(0, 48, 0, 14)
            healthPvText.Position = UDim2.new(0, screenPos.X - width/2 - 28, 0, screenPos.Y + height/2 + 2)
            healthPvText.TextColor3 = Color3.fromRGB(math.floor(255 * (1 - hpRatio)), math.floor(255 * hpRatio), 60)
        else
            healthPvText.Visible = false
        end

        if (V.ESPPV or HealthPV_Enabled) and hum and (V.ESPHealth or V.ESP) then
            healthPvText.Visible = true
            local curHp = math.max(0, math.floor(hum.Health))
            healthPvText.Text = curHp .. " PV"
            healthPvText.Size = UDim2.new(0, 48, 0, 14)
            healthPvText.Position = UDim2.new(0, screenPos.X - width/2 - 28, 0, screenPos.Y + height/2 + 2)
            local hpRatio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
            healthPvText.TextColor3 = Color3.fromRGB(math.floor(255 * (1 - hpRatio)), math.floor(255 * hpRatio), 60)
        else
            healthPvText.Visible = false
        end

        if V.ESPWeapon then
            local tool = char:FindFirstChildOfClass("Tool")
            if tool then
                weaponLabel.Visible = true
                weaponLabel.Text ="[".. tool.Name .."]"
                weaponLabel.Size = UDim2.new(0, 200, 0, 16)
                weaponLabel.Position = UDim2.new(0, screenPos.X - 100, 0, screenPos.Y + height/2 + (V.ESPDist and 22 or 2))
            else
                weaponLabel.Visible = false
            end
        else
            weaponLabel.Visible = false
        end

        if V.ESPSkeleton and hum and onScreen and screenPos.Z > 0 then
            local isR15 = (hum.RigType == Enum.HumanoidRigType.R15)
            local joints = isR15 and {
                {"Head","UpperTorso"}, {"UpperTorso","LowerTorso"},
                {"UpperTorso","LeftUpperArm"}, {"LeftUpperArm","LeftLowerArm"}, {"LeftLowerArm","LeftHand"},
                {"UpperTorso","RightUpperArm"}, {"RightUpperArm","RightLowerArm"}, {"RightLowerArm","RightHand"},
                {"LowerTorso","LeftUpperLeg"}, {"LeftUpperLeg","LeftLowerLeg"}, {"LeftLowerLeg","LeftFoot"},
                {"LowerTorso","RightUpperLeg"}, {"RightUpperLeg","RightLowerLeg"}, {"RightLowerLeg","RightFoot"}
            } or {
                {"Head","Torso"},
                {"Torso","Left Arm"}, {"Torso","Right Arm"},
                {"Torso","Left Leg"}, {"Torso","Right Leg"}
            }

            local existingLines = skeletonFolder:GetChildren()
            local lineIdx = 0
            local vp = Camera.ViewportSize
            
            for _, pair in ipairs(joints) do
                local p1Part = char:FindFirstChild(pair[1])
                local p2Part = char:FindFirstChild(pair[2])
                if p1Part and p2Part then
                    local p1Pos, onScreen1 = Camera:WorldToViewportPoint(p1Part.Position)
                    local p2Pos, onScreen2 = Camera:WorldToViewportPoint(p2Part.Position)
                    if onScreen1 and onScreen2 and p1Pos.Z > 0 and p2Pos.Z > 0 then
                        if p1Pos.X >= 0 and p1Pos.X <= vp.X and p1Pos.Y >= 0 and p1Pos.Y <= vp.Y and
                           p2Pos.X >= 0 and p2Pos.X <= vp.X and p2Pos.Y >= 0 and p2Pos.Y <= vp.Y then
                            lineIdx = lineIdx + 1
                            local line = existingLines[lineIdx]
                            if not line then
                                line = Instance.new("Frame")
                                line.BorderSizePixel = 0
                                line.AnchorPoint = Vector2.new(0.5, 0.5)
                                line.Parent = skeletonFolder
                            end
                            local distance = (Vector2.new(p2Pos.X, p2Pos.Y) - Vector2.new(p1Pos.X, p1Pos.Y)).Magnitude
                            local angle = math.atan2(p2Pos.Y - p1Pos.Y, p2Pos.X - p1Pos.X)
                            line.BackgroundColor3 = V.ESPColor
                            line.Size = UDim2.new(0, distance, 0, V.ESPSkeletonThickness or 1.5)
                            line.Position = UDim2.new(0, (p1Pos.X + p2Pos.X) / 2, 0, (p1Pos.Y + p2Pos.Y) / 2)
                            line.Rotation = math.deg(angle)
                            line.Visible = true
                        end
                    end
                end
            end
            
            for i = lineIdx + 1, #existingLines do
                existingLines[i].Visible = false
            end
            local headPart = char:FindFirstChild("Head")
            if headPart then
                local headPos, hOnScreen = Camera:WorldToViewportPoint(headPart.Position)
                if hOnScreen and headPos.Z > 0 and headPos.X >= 0 and headPos.X <= vp.X and headPos.Y >= 0 and headPos.Y <= vp.Y then
                    local topPos = Camera:WorldToViewportPoint(headPart.Position + Vector3.new(0, headPart.Size.Y * 0.5, 0))
                    local botPos = Camera:WorldToViewportPoint(headPart.Position - Vector3.new(0, headPart.Size.Y * 0.5, 0))
                    local diam = math.clamp(math.abs(botPos.Y - topPos.Y) * 1.15, 6, 60)
                    skeletonHead.Size = UDim2.new(0, diam, 0, diam)
                    skeletonHead.Position = UDim2.new(0, headPos.X, 0, headPos.Y)
                    skeletonHeadStroke.Color = V.ESPColor
                    skeletonHeadStroke.Thickness = V.ESPSkeletonThickness or 1.5
                    skeletonHead.Visible = true
                else
                    skeletonHead.Visible = false
                end
            else
                skeletonHead.Visible = false
            end
        else
            for _, child in ipairs(skeletonFolder:GetChildren()) do
                child.Visible = false
            end
            skeletonHead.Visible = false
        end

        if V.ESPTracer and onScreen and screenPos.Z > 0 then
            local vp = Camera.ViewportSize
            local originPos = Vector2.new(vp.X / 2, vp.Y)
            if V.ESPTracerOrigin =="Center"then
                originPos = Vector2.new(vp.X / 2, vp.Y / 2)
            elseif V.ESPTracerOrigin =="Mouse"then
                originPos = UserInputService:GetMouseLocation()
            end
            local targetPos = Vector2.new(screenPos.X, screenPos.Y)
            if targetPos.X >= 0 and targetPos.X <= vp.X and targetPos.Y >= 0 and targetPos.Y <= vp.Y then
                local distance = (targetPos - originPos).Magnitude
                local angle = math.atan2(targetPos.Y - originPos.Y, targetPos.X - originPos.X)
                tracerLine.Visible = true
                tracerLine.Size = UDim2.new(0, distance, 0, 1.5)
                tracerLine.Position = UDim2.new(0, (originPos.X + targetPos.X) / 2, 0, (originPos.Y + targetPos.Y) / 2)
                tracerLine.Rotation = math.deg(angle)
                tracerLine.BackgroundColor3 = V.ESPColor
            else
                tracerLine.Visible = false
            end
        else
            tracerLine.Visible = false
        end
    end)
    V.ESPObjects[charInstance].conn = conn
end

function createESPForPlayer(player)
    if V.ESPObjects[player] then return end
    if player == LocalPlayer and not V.ESPSelf then return end

    local box = Instance.new("Frame")
    box.Visible = false
    box.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 0
    box.Parent = ESPGui

    local boxStroke = Instance.new("UIStroke")
    boxStroke.Thickness = 1.5
    boxStroke.Parent = box

    local corners = {}
    for i = 1, 8 do
        local cLine = Instance.new("Frame")
        cLine.BorderSizePixel = 0
        cLine.Visible = false
        cLine.ZIndex = 5
        cLine.Parent = box
        table.insert(corners, cLine)
    end

    local nameLabel = Instance.new("TextLabel")
    nameLabel.Visible = false
    nameLabel.BackgroundTransparency = 1
    nameLabel.Font = Enum.Font.GothamMedium
    nameLabel.TextSize = 13
    nameLabel.TextStrokeTransparency = 0
    nameLabel.TextColor3 = V.ESPColor
    nameLabel.Parent = ESPGui

    local distLabel = Instance.new("TextLabel")
    distLabel.Visible = false
    distLabel.BackgroundTransparency = 1
    distLabel.Font = Enum.Font.GothamMedium
    distLabel.TextSize = 12
    distLabel.TextStrokeTransparency = 0
    distLabel.TextColor3 = V.ESPColor
    distLabel.Parent = ESPGui

    local highlight = Instance.new("Highlight")
    highlight.FillColor = V.ESPColor
    highlight.OutlineColor = V.ESPColor
    highlight.FillTransparency = 0.5
    highlight.Enabled = false
    highlight.Parent = nil

    local healthBg = Instance.new("Frame")
    healthBg.Visible = false
    healthBg.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    healthBg.BorderSizePixel = 0
    healthBg.Parent = ESPGui

    local healthBar = Instance.new("Frame")
    healthBar.BorderSizePixel = 0
    healthBar.BackgroundColor3 = Color3.fromRGB(0, 255, 100)
    healthBar.Parent = healthBg

    local healthPvText = Instance.new("TextLabel")
    healthPvText.Visible = false
    healthPvText.BackgroundTransparency = 1
    healthPvText.Font = Enum.Font.GothamBold
    healthPvText.TextSize = 10
    healthPvText.TextStrokeTransparency = 0
    healthPvText.TextColor3 = Color3.fromRGB(0, 230, 120)
    healthPvText.Parent = ESPGui

    local weaponLabel = Instance.new("TextLabel")
    weaponLabel.Visible = false
    weaponLabel.BackgroundTransparency = 1
    weaponLabel.Font = Enum.Font.GothamMedium
    weaponLabel.TextSize = 11
    weaponLabel.TextStrokeTransparency = 0
    weaponLabel.TextColor3 = Color3.fromRGB(255, 220, 100)
    weaponLabel.Parent = ESPGui

    local skeletonFolder = Instance.new("Folder")
    skeletonFolder.Name ="SkeletonLines_".. player.Name
    skeletonFolder.Parent = ESPGui

    local skeletonHead = Instance.new("Frame")
    skeletonHead.Name = "SkeletonHead"
    skeletonHead.AnchorPoint = Vector2.new(0.5, 0.5)
    skeletonHead.BackgroundTransparency = 1
    skeletonHead.BorderSizePixel = 0
    skeletonHead.Visible = false
    skeletonHead.Parent = ESPGui
    local skeletonHeadStroke = Instance.new("UIStroke")
    skeletonHeadStroke.Color = V.ESPColor
    skeletonHeadStroke.Thickness = V.ESPSkeletonThickness or 1.5
    skeletonHeadStroke.Parent = skeletonHead
    local skeletonHeadCorner = Instance.new("UICorner")
    skeletonHeadCorner.CornerRadius = UDim.new(1, 0)
    skeletonHeadCorner.Parent = skeletonHead

    local tracerLine = Instance.new("Frame")
    tracerLine.Visible = false
    tracerLine.BorderSizePixel = 0
    tracerLine.BackgroundColor3 = V.ESPColor
    tracerLine.AnchorPoint = Vector2.new(0.5, 0.5)
    tracerLine.Parent = ESPGui

    V.ESPObjects[player] = {
        box = box, boxStroke = boxStroke, nameLabel = nameLabel, distLabel = distLabel, highlight = highlight,
        healthBg = healthBg, healthBar = healthBar, healthPvText = healthPvText, weaponLabel = weaponLabel,
        skeletonFolder = skeletonFolder, skeletonHead = skeletonHead, skeletonHeadStroke = skeletonHeadStroke, tracerLine = tracerLine
    }

    local conn = RunService.RenderStepped:Connect(function()
        local char = player.Character
        local isTeam = false
        if V.ESPTeamCheck and player ~= LocalPlayer then
            if player.Team and LocalPlayer.Team and player.Team == LocalPlayer.Team then
                isTeam = true
            elseif player.TeamColor and LocalPlayer.TeamColor and player.TeamColor == LocalPlayer.TeamColor then
                isTeam = true
            end
        end
        if not char or not V.ESP or isTeam then
            box.Visible = false
            nameLabel.Visible = false
            distLabel.Visible = false
            highlight.Parent = nil
            healthBg.Visible = false
            if healthPvText then healthPvText.Visible = false end
            weaponLabel.Visible = false
            if skeletonFolder then
                for _, child in ipairs(skeletonFolder:GetChildren()) do
                    child.Visible = false
                end
            end
            if skeletonHead then skeletonHead.Visible = false end
            if tracerLine then tracerLine.Visible = false end
            return
        end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local head = char:FindFirstChild("Head")
        local hum = char:FindFirstChildOfClass("Humanoid")
        local localChar = LocalPlayer.Character
        local localRoot = localChar and (localChar:FindFirstChild("HumanoidRootPart") or localChar:FindFirstChildWhichIsA("BasePart"))
        local targetRoot = hrp or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Head") or char:FindFirstChildWhichIsA("BasePart")
        if not targetRoot or not localRoot then
            box.Visible = false
            nameLabel.Visible = false
            distLabel.Visible = false
            highlight.Parent = nil
            healthBg.Visible = false
            if healthPvText then healthPvText.Visible = false end
            weaponLabel.Visible = false
            if skeletonFolder then
                for _, child in ipairs(skeletonFolder:GetChildren()) do
                    child.Visible = false
                end
            end
            if skeletonHead then skeletonHead.Visible = false end
            if tracerLine then tracerLine.Visible = false end
            return
        end

        local rootPart = hrp or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Head") or char:FindFirstChildWhichIsA("BasePart")
        local resolvedPos = (hrp and hrp.Position) or (rootPart and rootPart.Position) or Vector3.zero
        local resolvedHeadPos = (head and head.Position) or (resolvedPos + Vector3.new(0, 1.5, 0))



        local localHrp = localChar.HumanoidRootPart
        local dist = (localHrp.Position - resolvedPos).Magnitude

        local screenPos, onScreen = Camera:WorldToViewportPoint(resolvedPos)
        if not onScreen or screenPos.Z <= 0.5 then
            box.Visible = false
            for _, c in ipairs(corners) do c.Visible = false end
            nameLabel.Visible = false
            distLabel.Visible = false
            highlight.Parent = nil
            healthBg.Visible = false
            if healthPvText then healthPvText.Visible = false end
            weaponLabel.Visible = false
            if skeletonFolder then
                for _, child in ipairs(skeletonFolder:GetChildren()) do
                    child.Visible = false
                end
            end
            if skeletonHead then skeletonHead.Visible = false end
            tracerLine.Visible = false
            return
        end

        local vp = Camera.ViewportSize
        local depth = math.max(screenPos.Z, 1)
        local fovRad = math.rad(math.clamp(Camera.FieldOfView, 10, 120))
        local projectedHeight = (5.8 / (2 * depth * math.tan(fovRad / 2))) * vp.Y

        local headPos = Camera:WorldToViewportPoint(resolvedHeadPos + Vector3.new(0, 0.5, 0))
        local legPos = Camera:WorldToViewportPoint(resolvedPos - Vector3.new(0, 3, 0))
        
        local rawHeight
        if headPos.Z > 0.5 and legPos.Z > 0.5 then
            rawHeight = math.abs(headPos.Y - legPos.Y)
            if rawHeight > projectedHeight * 2.2 or rawHeight < projectedHeight * 0.4 then
                rawHeight = projectedHeight
            end
        else
            rawHeight = projectedHeight
        end

        local maxHeight = math.floor(vp.Y * 0.75)
        local height = math.clamp(rawHeight, 14, maxHeight)
        local width = math.clamp(height / 2.2, 8, math.floor(vp.X * 0.55))

        local boxVisible = V.ESPBox or V.ESPFilled or V.ESPCornerBox
        if boxVisible then
            box.Visible = true
            box.Size = UDim2.new(0, width, 0, height)
            box.Position = UDim2.new(0, screenPos.X - width/2, 0, screenPos.Y - height/2)
            boxStroke.Color = V.ESPColor
            boxStroke.Thickness = V.ESPBox and 1.5 or 0
            if V.ESPFilled then
                box.BackgroundColor3 = V.ESPColor
                box.BackgroundTransparency = 0.75
            else
                box.BackgroundTransparency = 1
            end

            if V.ESPCornerBox then
                local cLen = math.clamp(math.floor(width * 0.28), 4, 18)
                corners[1].Size = UDim2.new(0, cLen, 0, 1.5)
                corners[1].Position = UDim2.new(0, 0, 0, 0)
                corners[2].Size = UDim2.new(0, 1.5, 0, cLen)
                corners[2].Position = UDim2.new(0, 0, 0, 0)

                corners[3].Size = UDim2.new(0, cLen, 0, 1.5)
                corners[3].Position = UDim2.new(1, -cLen, 0, 0)
                corners[4].Size = UDim2.new(0, 1.5, 0, cLen)
                corners[4].Position = UDim2.new(1, -1.5, 0, 0)

                corners[5].Size = UDim2.new(0, cLen, 0, 1.5)
                corners[5].Position = UDim2.new(0, 0, 1, -1.5)
                corners[6].Size = UDim2.new(0, 1.5, 0, cLen)
                corners[6].Position = UDim2.new(0, 0, 1, -cLen)

                corners[7].Size = UDim2.new(0, cLen, 0, 1.5)
                corners[7].Position = UDim2.new(1, -cLen, 1, -1.5)
                corners[8].Size = UDim2.new(0, 1.5, 0, cLen)
                corners[8].Position = UDim2.new(1, -1.5, 1, -cLen)

                for _, c in ipairs(corners) do
                    c.BackgroundColor3 = V.ESPColor
                    c.Visible = true
                end
            else
                for _, c in ipairs(corners) do c.Visible = false end
            end
        else
            box.Visible = false
            for _, c in ipairs(corners) do c.Visible = false end
        end

        if V.ESPGlow then
            highlight.Parent = char
            highlight.FillColor = V.ESPColor
            highlight.OutlineColor = V.ESPColor
            highlight.Enabled = true
        else
            highlight.Parent = nil
        end

        if V.ESPName then
            nameLabel.Visible = true
            nameLabel.Text = player.Name
            nameLabel.TextColor3 = V.ESPColor
            nameLabel.Size = UDim2.new(0, 200, 0, 20)
            nameLabel.Position = UDim2.new(0, screenPos.X - 100, 0, screenPos.Y - height/2 - 18)
        else
            nameLabel.Visible = false
        end

        if V.ESPDist then
            distLabel.Visible = true
            distLabel.Text = math.floor(dist) .."m"
            distLabel.TextColor3 = V.ESPColor
            distLabel.Size = UDim2.new(0, 200, 0, 20)
            distLabel.Position = UDim2.new(0, screenPos.X - 100, 0, screenPos.Y + height/2 + 2)
        else
            distLabel.Visible = false
        end

        if V.ESPHealth then
            healthBg.Visible = true
            local barWidth = 4
            healthBg.Size = UDim2.new(0, barWidth, 0, height)
            healthBg.Position = UDim2.new(0, screenPos.X - width/2 - 7, 0, screenPos.Y - height/2)
            
            local healthPct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
            healthBar.Size = UDim2.new(1, 0, healthPct, 0)
            healthBar.Position = UDim2.new(0, 0, 1 - healthPct, 0)
            healthBar.BackgroundColor3 = Color3.fromRGB(math.floor(255 * (1 - healthPct)), math.floor(255 * healthPct), 50)
        else
            healthBg.Visible = false
        end

        if (V.ESPPV or HealthPV_Enabled) and hum then
            healthPvText.Visible = true
            local curHp = math.floor(hum.Health + 0.5)
            local maxHp = math.max(hum.MaxHealth, 1)
            local hpRatio = math.clamp(curHp / maxHp, 0, 1)
            healthPvText.Text = tostring(curHp) .. " PV"
            healthPvText.Size = UDim2.new(0, 48, 0, 14)
            healthPvText.Position = UDim2.new(0, screenPos.X - width/2 - 28, 0, screenPos.Y + height/2 + 2)
            healthPvText.TextColor3 = Color3.fromRGB(math.floor(255 * (1 - hpRatio)), math.floor(255 * hpRatio), 60)
        else
            healthPvText.Visible = false
        end

        if V.ESPWeapon then
            local tool = char:FindFirstChildOfClass("Tool")
            if tool then
                weaponLabel.Visible = true
                weaponLabel.Text ="[".. tool.Name .."]"
                weaponLabel.Size = UDim2.new(0, 200, 0, 16)
                weaponLabel.Position = UDim2.new(0, screenPos.X - 100, 0, screenPos.Y + height/2 + (V.ESPDist and 22 or 2))
            else
                weaponLabel.Visible = false
            end
        else
            weaponLabel.Visible = false
        end

        if V.ESPSkeleton and hum and onScreen and screenPos.Z > 0 then
            local isR15 = (hum.RigType == Enum.HumanoidRigType.R15)
            local joints = isR15 and {
                {"Head","UpperTorso"}, {"UpperTorso","LowerTorso"},
                {"UpperTorso","LeftUpperArm"}, {"LeftUpperArm","LeftLowerArm"}, {"LeftLowerArm","LeftHand"},
                {"UpperTorso","RightUpperArm"}, {"RightUpperArm","RightLowerArm"}, {"RightLowerArm","RightHand"},
                {"LowerTorso","LeftUpperLeg"}, {"LeftUpperLeg","LeftLowerLeg"}, {"LeftLowerLeg","LeftFoot"},
                {"LowerTorso","RightUpperLeg"}, {"RightUpperLeg","RightLowerLeg"}, {"RightLowerLeg","RightFoot"}
            } or {
                {"Head","Torso"},
                {"Torso","Left Arm"}, {"Torso","Right Arm"},
                {"Torso","Left Leg"}, {"Torso","Right Leg"}
            }

            local existingLines = skeletonFolder:GetChildren()
            local lineIdx = 0
            local vp = Camera.ViewportSize
            
            for _, pair in ipairs(joints) do
                local p1Part = char:FindFirstChild(pair[1])
                local p2Part = char:FindFirstChild(pair[2])
                if p1Part and p2Part then
                    local p1Pos, onScreen1 = Camera:WorldToViewportPoint(p1Part.Position)
                    local p2Pos, onScreen2 = Camera:WorldToViewportPoint(p2Part.Position)
                    if onScreen1 and onScreen2 and p1Pos.Z > 0 and p2Pos.Z > 0 then
                        if p1Pos.X >= 0 and p1Pos.X <= vp.X and p1Pos.Y >= 0 and p1Pos.Y <= vp.Y and
                           p2Pos.X >= 0 and p2Pos.X <= vp.X and p2Pos.Y >= 0 and p2Pos.Y <= vp.Y then
                            lineIdx = lineIdx + 1
                            local line = existingLines[lineIdx]
                            if not line then
                                line = Instance.new("Frame")
                                line.BorderSizePixel = 0
                                line.AnchorPoint = Vector2.new(0.5, 0.5)
                                line.Parent = skeletonFolder
                            end
                            local distance = (Vector2.new(p2Pos.X, p2Pos.Y) - Vector2.new(p1Pos.X, p1Pos.Y)).Magnitude
                            local angle = math.atan2(p2Pos.Y - p1Pos.Y, p2Pos.X - p1Pos.X)
                            line.BackgroundColor3 = V.ESPColor
                            line.Size = UDim2.new(0, distance, 0, V.ESPSkeletonThickness or 1.5)
                            line.Position = UDim2.new(0, (p1Pos.X + p2Pos.X) / 2, 0, (p1Pos.Y + p2Pos.Y) / 2)
                            line.Rotation = math.deg(angle)
                            line.Visible = true
                        end
                    end
                end
            end
            
            for i = lineIdx + 1, #existingLines do
                existingLines[i].Visible = false
            end
            local headPart = char:FindFirstChild("Head")
            if headPart then
                local headPos, hOnScreen = Camera:WorldToViewportPoint(headPart.Position)
                if hOnScreen and headPos.Z > 0 and headPos.X >= 0 and headPos.X <= vp.X and headPos.Y >= 0 and headPos.Y <= vp.Y then
                    local topPos = Camera:WorldToViewportPoint(headPart.Position + Vector3.new(0, headPart.Size.Y * 0.5, 0))
                    local botPos = Camera:WorldToViewportPoint(headPart.Position - Vector3.new(0, headPart.Size.Y * 0.5, 0))
                    local diam = math.clamp(math.abs(botPos.Y - topPos.Y) * 1.15, 6, 60)
                    skeletonHead.Size = UDim2.new(0, diam, 0, diam)
                    skeletonHead.Position = UDim2.new(0, headPos.X, 0, headPos.Y)
                    skeletonHeadStroke.Color = V.ESPColor
                    skeletonHeadStroke.Thickness = V.ESPSkeletonThickness or 1.5
                    skeletonHead.Visible = true
                else
                    skeletonHead.Visible = false
                end
            else
                skeletonHead.Visible = false
            end
        else
            for _, child in ipairs(skeletonFolder:GetChildren()) do
                child.Visible = false
            end
            skeletonHead.Visible = false
        end

        if V.ESPTracer and onScreen and screenPos.Z > 0 then
            local vp = Camera.ViewportSize
            local originPos = Vector2.new(vp.X / 2, vp.Y)
            if V.ESPTracerOrigin =="Center"then
                originPos = Vector2.new(vp.X / 2, vp.Y / 2)
            elseif V.ESPTracerOrigin =="Mouse"then
                originPos = UserInputService:GetMouseLocation()
            end
            local targetPos = Vector2.new(screenPos.X, screenPos.Y)
            if targetPos.X >= 0 and targetPos.X <= vp.X and targetPos.Y >= 0 and targetPos.Y <= vp.Y then
                local distance = (targetPos - originPos).Magnitude
                local angle = math.atan2(targetPos.Y - originPos.Y, targetPos.X - originPos.X)
                tracerLine.Visible = true
                tracerLine.Size = UDim2.new(0, distance, 0, 1.5)
                tracerLine.Position = UDim2.new(0, (originPos.X + targetPos.X) / 2, 0, (originPos.Y + targetPos.Y) / 2)
                tracerLine.Rotation = math.deg(angle)
                tracerLine.BackgroundColor3 = V.ESPColor
            else
                tracerLine.Visible = false
            end
        else
            tracerLine.Visible = false
        end
    end)
    V.ESPObjects[player].conn = conn
end

function isNPCModel(model)
    if not model or not model:IsA("Model") then return false end
    if Players:GetPlayerFromCharacter(model) then return false end
    local hum = model:FindFirstChildOfClass("Humanoid")
    local root = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Torso") or model:FindFirstChild("Head")
    return (hum ~= nil and root ~= nil and hum.Health > 0)
end

function refreshESP()
    clearESP()
    if not V.ESP then return end
    for _, player in pairs(Players:GetPlayers()) do createESPForPlayer(player) end
    if V.ESPNPC then
        for _, obj in ipairs(workspace:GetDescendants()) do
            if isNPCModel(obj) then
                createESPForCharacter(obj, "[NPC] " .. obj.Name)
            end
        end
    end
end


task.spawn(function()
    while true do
        task.wait(1.5)
        if V.ESP then
            for _, player in pairs(Players:GetPlayers()) do
                if not V.ESPObjects[player] then createESPForPlayer(player) end
            end
            if V.ESPNPC then
                for _, obj in ipairs(workspace:GetDescendants()) do
                    if isNPCModel(obj) and not V.ESPObjects[obj] then
                        createESPForCharacter(obj, "[NPC] " .. obj.Name)
                    end
                end
            end
        end
    end
end)
Players.PlayerAdded:Connect(function(p)
    if _G.refreshPlayerList then _G.refreshPlayerList() end
    if V.ESP then
        task.wait(0.5)
        createESPForPlayer(p)
    end
end)
Players.PlayerRemoving:Connect(function(p)
    if _G.refreshPlayerList then _G.refreshPlayerList() end
    if V.SelPlayer == p then
        stopSpectate()
    end
    if V.ESPObjects[p] then
        if V.ESPObjects[p].conn then V.ESPObjects[p].conn:Disconnect() end
        if V.ESPObjects[p].box then V.ESPObjects[p].box:Destroy() end
        if V.ESPObjects[p].nameLabel then V.ESPObjects[p].nameLabel:Destroy() end
        if V.ESPObjects[p].distLabel then V.ESPObjects[p].distLabel:Destroy() end
        if V.ESPObjects[p].highlight then V.ESPObjects[p].highlight:Destroy() end
        if V.ESPObjects[p].healthBg then V.ESPObjects[p].healthBg:Destroy() end
        if V.ESPObjects[p].healthPvText then V.ESPObjects[p].healthPvText:Destroy() end
        if V.ESPObjects[p].weaponLabel then V.ESPObjects[p].weaponLabel:Destroy() end
        if V.ESPObjects[p].skeletonFolder then V.ESPObjects[p].skeletonFolder:Destroy() end
        if V.ESPObjects[p].skeletonHead then V.ESPObjects[p].skeletonHead:Destroy() end
        if V.ESPObjects[p].tracerLine then V.ESPObjects[p].tracerLine:Destroy() end
        V.ESPObjects[p] = nil
    end
end)
initStep = "cablage Movement"
-- Clavier configure en AZERTY par defaut
V.KeyboardLayout = "AZERTY" 
createLabel("SPEED & JUMP", MeContent)
_, _, ToggleSpeed = createToggle("Enable Walk Speed", false, function(enabled)
    V.SpeedEnabled = enabled
    if not enabled then
        pcall(function()
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hum and not V.VelocitySpoof then local restoreSpeed = _OrigWalkSpeed or (getBaseWalkSpeed and getBaseWalkSpeed(hum)) or 16; hum.WalkSpeed = restoreSpeed end
            if hrp then
                local yVel = hrp.AssemblyLinearVelocity.Y
                hrp.AssemblyLinearVelocity = Vector3.new(0, yVel, 0)
            end
        end)
    end
    notify("Movement","Walk Speed ".. (enabled and "ON" or "OFF"), enabled and Color3.fromRGB(80, 200, 120) or Color3.fromRGB(255, 90, 90))
end, MeContent,"SpeedEnabled")
createSlider("Walk Speed", 16, 1000, 16, function(val) V.Speed = val end, MeContent,"Speed")

function createValueButton(parent, title, valueText, onChange, configKey)
    local card = createCard(parent, 0, 42)

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(0.55, -10, 0, 16)
    titleLabel.Position = UDim2.new(0, 12, 0, 13)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = title
    titleLabel.TextColor3 = theme.text
    titleLabel.Font = Enum.Font.GothamMedium
    titleLabel.TextSize = 11
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Parent = card

    local valueLabel = Instance.new("TextLabel")
    valueLabel.Size = UDim2.new(0.4, -10, 0, 16)
    valueLabel.Position = UDim2.new(0.55, 2, 0, 13)
    valueLabel.BackgroundTransparency = 1
    valueLabel.Text = valueText
    valueLabel.TextColor3 = theme.accent2
    valueLabel.Font = Enum.Font.GothamBold
    valueLabel.TextSize = 10
    valueLabel.TextXAlignment = Enum.TextXAlignment.Left
    valueLabel.Parent = card

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 64, 0, 24)
    btn.Position = UDim2.new(1, -74, 0.5, -12)
    btn.BackgroundColor3 = theme.cardHover
    btn.BorderSizePixel = 0
    btn.Text = "Changer"
    btn.TextColor3 = theme.text
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 9
    btn.Parent = card
    makeCorner(btn, 7)
    makeStroke(btn, theme.border, 1)
    btn.MouseButton1Click:Connect(function()
        playClick()
        if onChange then
            local newValue = onChange()
            if newValue then
                valueLabel.Text = tostring(newValue)
            end
        end
    end)

    if configKey then
        ConfigRegistry[configKey] = function(val)
            if val ~= nil then
                V[configKey] = val
                valueLabel.Text = tostring(val)
            end
        end
    end

    registerSearchCard(card, title, parent)

    return card, btn, valueLabel
end

speedMethodsList = {"Anti-TP CFrame (Recommandé)", "Humanoid", "Velocity", "VectorForce"}
currentSpeedMethodIdx = 1
speedMethodFrame, speedMethodBtnObj, speedMethodValue = createValueButton(MeContent, "Speed Method", V.SpeedMethod, function()
    local foundIdx = table.find(speedMethodsList, V.SpeedMethod)
    if foundIdx then currentSpeedMethodIdx = foundIdx end
    currentSpeedMethodIdx = (currentSpeedMethodIdx % #speedMethodsList) + 1
    V.SpeedMethod = speedMethodsList[currentSpeedMethodIdx]
    notify("Movement","Méthode de vitesse : ".. V.SpeedMethod, Color3.fromRGB(80, 200, 120))
    return V.SpeedMethod
end, "SpeedMethod")

createToggle("Enable Jump Power", false, function(enabled)
    V.JumpEnabled = enabled
    if not enabled then
        pcall(function()
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum then
                if _OrigUseJumpPower ~= nil then
                    hum.UseJumpPower = _OrigUseJumpPower
                end
                if _OrigJumpPower then
                    hum.JumpPower = _OrigJumpPower
                else
                    hum.JumpPower = 50
                end
                if _OrigJumpHeight then
                    hum.JumpHeight = _OrigJumpHeight
                end
            end
        end)
    end
    notify("Movement","Jump Power ".. (enabled and "ON" or "OFF"), enabled and Color3.fromRGB(80, 200, 120) or Color3.fromRGB(255, 90, 90))
end, MeContent,"JumpEnabled")
createSlider("Jump Power", 50, 300, 50, function(val) V.Jump = val end, MeContent,"Jump")

createToggle("Wall Climb (Spider)", false, function(enabled)
    V.WallClimb = enabled
    if not enabled then
        pcall(function()
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hum and hrp then
                hum.PlatformStand = false
                hum.Sit = false
                local _, ry, _ = hrp.CFrame:ToOrientation()
                hrp.CFrame = CFrame.new(hrp.Position) * CFrame.Angles(0, ry, 0)
                if hum:GetState() == Enum.HumanoidStateType.Climbing then
                    hum:ChangeState(Enum.HumanoidStateType.Running)
                end
            end
        end)
    end
    notify("Movement","Wall Climb ".. (enabled and "ON" or "OFF"), enabled and Color3.fromRGB(80, 200, 120) or Color3.fromRGB(255, 90, 90))
end, MeContent,"WallClimb")

function setupInfiniteStamina(enabled)
    V.InfiniteStamina = enabled
    if V.InfiniteStaminaConn then
        V.InfiniteStaminaConn:Disconnect()
        V.InfiniteStaminaConn = nil
    end
    if V.InfiniteStaminaTask then
        task.cancel(V.InfiniteStaminaTask)
        V.InfiniteStaminaTask = nil
    end
    if V.InfiniteStaminaSubConns then
        for _, conn in ipairs(V.InfiniteStaminaSubConns) do
            pcall(function() conn:Disconnect() end)
        end
        V.InfiniteStaminaSubConns = nil
    end

    if enabled then
        V.InfiniteStaminaSubConns = {}
        local staminaKeywords = {
            "stamina", "energy", "sprint", "sprintenergy", "staminabar",
            "sprintvalue", "dashstamina", "runenergy", "endurance", "fatigue",
            "sprintstamina", "playerstamina"
        }

        local function isStaminaName(str)
            local s = string.lower(tostring(str))
            for _, kw in ipairs(staminaKeywords) do
                if string.find(s, kw, 1, true) then return true end
            end
            return false
        end

        local function lockObject(obj)
            if not obj then return end
            if obj:IsA("NumberValue") or obj:IsA("IntValue") then
                if isStaminaName(obj.Name) then
                    local maxVal = obj:FindFirstChild("MaxValue") or obj:FindFirstChild("Max")
                    local target = (maxVal and maxVal.Value) or 100
                    pcall(function() obj.Value = target end)
                    local c = obj.Changed:Connect(function(newVal)
                        if not V.InfiniteStamina then return end
                        if newVal < target then
                            task.defer(function()
                                if V.InfiniteStamina and obj and obj.Parent then
                                    pcall(function() obj.Value = target end)
                                end
                            end)
                        end
                    end)
                    table.insert(V.InfiniteStaminaSubConns, c)
                end
            elseif obj:IsA("BoolValue") then
                local lowerName = string.lower(obj.Name)
                if lowerName == "exhausted" or lowerName == "tired" or lowerName == "outofbreath" then
                    pcall(function() obj.Value = false end)
                    local c = obj.Changed:Connect(function(newVal)
                        if not V.InfiniteStamina then return end
                        if newVal == true then
                            task.defer(function()
                                if V.InfiniteStamina and obj and obj.Parent then
                                    pcall(function() obj.Value = false end)
                                end
                            end)
                        end
                    end)
                    table.insert(V.InfiniteStaminaSubConns, c)
                end
            end
        end

        local function bindCharacter(char)
            if not char then return end
            pcall(function()
                local attrs = char:GetAttributes()
                for attrName, val in pairs(attrs) do
                    if isStaminaName(attrName) then
                        if type(val) == "number" then
                            char:SetAttribute(attrName, 100)
                        elseif type(val) == "boolean" and (string.find(string.lower(attrName), "tired") or string.find(string.lower(attrName), "exhaust")) then
                            char:SetAttribute(attrName, false)
                        end
                    end
                end
            end)

            local attrConn = char.AttributeChanged:Connect(function(attrName)
                if not V.InfiniteStamina then return end
                if isStaminaName(attrName) then
                    local cur = char:GetAttribute(attrName)
                    if type(cur) == "number" and cur < 100 then
                        char:SetAttribute(attrName, 100)
                    elseif type(cur) == "boolean" and cur == true and (string.find(string.lower(attrName), "tired") or string.find(string.lower(attrName), "exhaust")) then
                        char:SetAttribute(attrName, false)
                    end
                end
            end)
            table.insert(V.InfiniteStaminaSubConns, attrConn)

            for _, child in ipairs(char:GetChildren()) do
                lockObject(child)
                if child:IsA("Folder") or child:IsA("Configuration") or child.Name == "Stats" or child.Name == "Values" then
                    for _, sub in ipairs(child:GetChildren()) do
                        lockObject(sub)
                    end
                end
            end

            local childConn = char.ChildAdded:Connect(function(child)
                if not V.InfiniteStamina then return end
                lockObject(child)
                if child:IsA("Folder") or child:IsA("Configuration") then
                    for _, sub in ipairs(child:GetChildren()) do
                        lockObject(sub)
                    end
                end
            end)
            table.insert(V.InfiniteStaminaSubConns, childConn)
        end

        local char = LocalPlayer.Character
        if char then bindCharacter(char) end

        local charAddedConn = LocalPlayer.CharacterAdded:Connect(function(newChar)
            task.wait(0.3)
            if V.InfiniteStamina then
                bindCharacter(newChar)
            end
        end)
        table.insert(V.InfiniteStaminaSubConns, charAddedConn)

        V.InfiniteStaminaTask = task.spawn(function()
            while V.InfiniteStamina do
                pcall(function()
                    local c = LocalPlayer.Character
                    if c then
                        for attr, val in pairs(c:GetAttributes()) do
                            if isStaminaName(attr) and type(val) == "number" and val < 100 then
                                c:SetAttribute(attr, 100)
                            end
                        end
                        for _, desc in ipairs(c:GetDescendants()) do
                            if (desc:IsA("NumberValue") or desc:IsA("IntValue")) and isStaminaName(desc.Name) then
                                local maxVal = desc:FindFirstChild("MaxValue") or desc:FindFirstChild("Max")
                                local target = (maxVal and maxVal.Value) or 100
                                if desc.Value < target then desc.Value = target end
                            elseif desc:IsA("BoolValue") and (desc.Name == "Exhausted" or desc.Name == "Tired") then
                                desc.Value = false
                            end
                        end
                    end
                    for attr, val in pairs(LocalPlayer:GetAttributes()) do
                        if isStaminaName(attr) and type(val) == "number" and val < 100 then
                            LocalPlayer:SetAttribute(attr, 100)
                        end
                    end
                    local pg = LocalPlayer:FindFirstChild("PlayerGui")
                    if pg then
                        for _, desc in ipairs(pg:GetDescendants()) do
                            if (desc:IsA("NumberValue") or desc:IsA("IntValue")) and isStaminaName(desc.Name) then
                                local maxVal = desc:FindFirstChild("MaxValue") or desc:FindFirstChild("Max")
                                local target = (maxVal and maxVal.Value) or 100
                                if desc.Value < target then desc.Value = target end
                            end
                        end
                    end
                end)
                task.wait(0.15)
            end
        end)

        notify("Movement", "Infinite Stamina ACTIVÉ (0 Lag)", Color3.fromRGB(80, 200, 120))
    else
        notify("Movement", "Infinite Stamina DÉSACTIVÉ", Color3.fromRGB(255, 90, 90))
    end
end
_G.setupInfiniteStamina = setupInfiniteStamina

createToggle("Infinite Stamina (Sprint Infini)", false, function(enabled)
    setupInfiniteStamina(enabled)
end, MeContent, "InfiniteStamina")

superJumpPressTime = nil
superJumpChargeTask = nil
superJumpChargeRing = nil

function createChargeEffect(char)
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    pcall(function()
        local a = Instance.new("Attachment")
        a.Name = "PearlChargeAtt"
        a.Parent = hrp
        local p = Instance.new("ParticleEmitter")
        p.Name = "PearlChargeParticles"
        p.Texture = "rbxassetid://29712167"
        p.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 100, 50)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 220, 0)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 200, 255))
        })
        p.Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.4),
            NumberSequenceKeypoint.new(1, 2)
        })
        p.Transparency = NumberSequence.new(0.2, 0.8)
        p.Lifetime = NumberRange.new(0.3, 0.6)
        p.Rate = 50
        p.Speed = NumberRange.new(5, 15)
        p.SpreadAngle = Vector2.new(180, 180)
        p.Parent = a
    end)
end

function removeChargeEffect(char)
    if not char then return end
    pcall(function()
        for _, desc in pairs(char:GetDescendants()) do
            if desc.Name == "PearlChargeAtt" or desc.Name == "PearlChargeParticles" then
                desc:Destroy()
            end
        end
    end)
end

superJumpAnimTrack = nil
superJumpAnimObject = nil

function playChargeAnimation(hum)
    if not hum then return end
    pcall(function()
        if superJumpAnimTrack then
            superJumpAnimTrack:Stop()
            superJumpAnimTrack:Destroy()
            superJumpAnimTrack = nil
        end
        local anim = Instance.new("Animation")
        anim.AnimationId = (hum.RigType == Enum.RigType.R15) and "rbxassetid://282574440" or "rbxassetid://182436935"
        superJumpAnimObject = anim
        superJumpAnimTrack = hum:LoadAnimation(anim)
        if superJumpAnimTrack then
            superJumpAnimTrack.Priority = Enum.AnimationPriority.Action4
            superJumpAnimTrack.Looped = true
            superJumpAnimTrack:Play(0.15)
            superJumpAnimTrack:AdjustSpeed(0.5)
        end
    end)
end

function stopChargeAnimation()
    pcall(function()
        if superJumpAnimTrack then
            superJumpAnimTrack:Stop(0.1)
            superJumpAnimTrack:Destroy()
            superJumpAnimTrack = nil
        end
        if superJumpAnimObject then
            superJumpAnimObject:Destroy()
            superJumpAnimObject = nil
        end
    end)
end

function toggleSuperJumpCharge(enabled)
    V.SuperJumpCharge = enabled
    if V.SuperJumpConn then V.SuperJumpConn:Disconnect() V.SuperJumpConn = nil end
    if V.SuperJumpEndConn then V.SuperJumpEndConn:Disconnect() V.SuperJumpEndConn = nil end
    if superJumpChargeTask then task.cancel(superJumpChargeTask) superJumpChargeTask = nil end
    local char = LocalPlayer.Character
    removeChargeEffect(char)
    stopChargeAnimation()

    if enabled then
        V.SuperJumpConn = UserInputService.InputBegan:Connect(function(input, gpe)
            if gpe then return end
            if input.KeyCode == Enum.KeyCode.Space then
                local c = LocalPlayer.Character
                local hum = c and c:FindFirstChildOfClass("Humanoid")
                local hrp = c and c:FindFirstChild("HumanoidRootPart")
                if not hum or not hrp then return end
                
                superJumpPressTime = tick()
                createChargeEffect(c)
                playChargeAnimation(hum)
                
                hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
                
                if superJumpChargeTask then task.cancel(superJumpChargeTask) end
                superJumpChargeTask = task.spawn(function()
                    local origWalk = hum.WalkSpeed
                    while UserInputService:IsKeyDown(Enum.KeyCode.Space) and V.SuperJumpCharge do
                        hum.WalkSpeed = math.max(4, origWalk * 0.35)
                        task.wait(0.05)
                    end
                    hum.WalkSpeed = origWalk
                end)
            end
        end)
        addConnection(V.SuperJumpConn)

        V.SuperJumpEndConn = UserInputService.InputEnded:Connect(function(input, gpe)
            if input.KeyCode == Enum.KeyCode.Space and superJumpPressTime then
                local c = LocalPlayer.Character
                local hum = c and c:FindFirstChildOfClass("Humanoid")
                local hrp = c and c:FindFirstChild("HumanoidRootPart")
                local chargeTime = math.min(tick() - superJumpPressTime, 3)
                superJumpPressTime = nil
                removeChargeEffect(c)
                stopChargeAnimation()

                if hum then
                    hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
                end

                if chargeTime >= 0.15 and hrp and hum then
                    local chargeRatio = math.clamp(chargeTime / 2.5, 0.1, 1)
                    local launchVelocity = 160 + (chargeRatio * 420)
                    
                    local bv = Instance.new("BodyVelocity")
                    bv.Name = "SuperJumpLaunch"
                    bv.MaxForce = Vector3.new(1e8, 1e8, 1e8)
                    bv.Velocity = Vector3.new(hrp.AssemblyLinearVelocity.X, launchVelocity, hrp.AssemblyLinearVelocity.Z)
                    bv.Parent = hrp
                    Debris:AddItem(bv, 0.45)
                    
                    hum:ChangeState(Enum.HumanoidStateType.Jumping)
                    notify("Movement", string.format("🚀 SAUT CATAPULTE ! (%d%% Puissance)", math.floor(chargeRatio * 100)), Color3.fromRGB(80, 200, 120))
                end
            end
        end)
        addConnection(V.SuperJumpEndConn)
        notify("Movement", "Super Jump Charge ACTIVÉ (Maintiens ESPACE)", Color3.fromRGB(80, 200, 120))
    else
        local c = LocalPlayer.Character
        local hum = c and c:FindFirstChildOfClass("Humanoid")
        if hum then hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true) end
        stopChargeAnimation()
        notify("Movement", "Super Jump Charge DÉSACTIVÉ", Color3.fromRGB(255, 90, 90))
    end
end
_G.toggleSuperJumpCharge = toggleSuperJumpCharge

createToggle("Super Jump Charge (Saut Catapulte)", false, function(enabled)
    toggleSuperJumpCharge(enabled)
end, MeContent, "SuperJumpCharge")

createToggle("Auto-Bhop (Bunny Hop)", false, function(enabled)
    V.AutoBhop = enabled
    if V.BhopConn then V.BhopConn:Disconnect() V.BhopConn = nil end
    if enabled then
        V.BhopConn = RunService.Heartbeat:Connect(function()
            pcall(function()
                local char = LocalPlayer.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if hum then
                    local state = hum:GetState()
                    local moving = hum.MoveDirection.Magnitude > 0
                    if moving and (state == Enum.HumanoidStateType.Running or (hum.FloorMaterial ~= Enum.Material.Air and state == Enum.HumanoidStateType.Landed)) then
                        hum:ChangeState(Enum.HumanoidStateType.Jumping)
                    end
                end
            end)
        end)
        addConnection(V.BhopConn)
    end
    notify("Movement","Auto-Bhop".. (enabled and"ON"or"OFF"), enabled and Color3.fromRGB(80, 200, 120) or Color3.fromRGB(255, 90, 90))
end, MeContent,"AutoBhop")



function cleanAndResetAllBodies()
    pcall(function()
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                local hrp = player.Character:FindFirstChild("HumanoidRootPart")
                if hrp and not V.HitboxExtender then
                    hrp.Size = Vector3.new(2, 2, 1)
                    hrp.Transparency = 1
                    hrp.Material = Enum.Material.Plastic
                    hrp.CanCollide = false
                end
                local head = player.Character:FindFirstChild("Head")
                if head then
                    local orig = head:FindFirstChild("OriginalSize")
                    if orig and orig:IsA("Vector3Value") then
                        head.Size = orig.Value
                    elseif head:IsA("MeshPart") and head.MeshSize and head.MeshSize.Magnitude > 0 then
                        head.Size = head.MeshSize
                    else
                        local hum = player.Character:FindFirstChildOfClass("Humanoid")
                        if hum and hum.RigType == Enum.HumanoidRigType.R15 then
                            head.Size = Vector3.new(1.2, 1.2, 1.2)
                        end
                    end
                end
            end
        end
    end)
end

cleanAndResetAllBodies()

if V.HitboxConn then V.HitboxConn:Disconnect() end
V.HitboxConn = RunService.RenderStepped:Connect(function()
    if V.HitboxExtender then
        pcall(function()
            local size = V.HitboxSize or 15
            for _, player in pairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character then
                    local hrp = player.Character:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        hrp.Size = Vector3.new(size, size, size)
                        hrp.Transparency = 0.65
                        hrp.Color = Color3.fromRGB(0, 145, 255)
                        hrp.Material = Enum.Material.Neon
                        hrp.CanCollide = false
                    end
                end
            end
        end)
    else
        pcall(function()
            for _, player in pairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character then
                    local hrp = player.Character:FindFirstChild("HumanoidRootPart")
                    if hrp and (hrp.Size ~= Vector3.new(2, 2, 1) or hrp.Transparency ~= 1) then
                        hrp.Size = Vector3.new(2, 2, 1)
                        hrp.Transparency = 1
                        hrp.Material = Enum.Material.Plastic
                        hrp.CanCollide = false
                    end
                end
            end
        end)
    end
end)

createLabel("GRAVITY", MeContent)
createSlider("Gravity", 0, 200, 196, function(val) workspace.Gravity = val end, MeContent)

createLabel("FLIGHT", MeContent)
_, SetFlyToggle, ToggleFly = createToggle("Fly (Normal)", false, function(enabled)
    if enabled then startFly() else stopFly() end
    notify("Movement","Fly".. (enabled and"ON"or"OFF"), enabled and Color3.fromRGB(80, 200, 120) or Color3.fromRGB(255, 90, 90))
end, MeContent,"Fly")
createSlider("Fly Speed (Vitesse 50-2000)", 50, 2000, 300, function(val) V.FlySpeed = val end, MeContent,"FlySpeed")
_, SetDesyncToggle, ToggleDesync = createToggle("Fly (Desynch)", false, function(enabled)
    if enabled then startDesyncFly() else stopDesyncFly() end
    notify("Movement","Desync Fly".. (enabled and"ON"or"OFF"), enabled and Color3.fromRGB(80, 200, 120) or Color3.fromRGB(255, 90, 90))
end, MeContent,"DesyncFly")
createSlider("Fly Speed (Desync 50-2000)", 50, 2000, 300, function(val) V.DesyncFlySpeed = val end, MeContent,"DesyncFlySpeed")

initStep = "cablage Me"
createLabel("HITBOX", MeContent)
createToggle("Hitbox Extender", false, function(enabled)
    V.HitboxExtender = enabled
    if not enabled then
        cleanAndResetAllBodies()
    end
    notify("Combat","Hitbox Extender".. (enabled and"ON"or"OFF"), enabled and Color3.fromRGB(80, 200, 120) or Color3.fromRGB(255, 90, 90))
end, MeContent,"HitboxExtender")
createSlider("Hitbox Size (Taille)", 1, 50, 25, function(val) V.HitboxSize = val end, MeContent,"HitboxSize")

-- [FAKE DEAD : EFFONDREMENT, SON & RELEVEMENT SUR ESPACE / AVANCER]
do
    local fakeDeadActive = false
    local fakeDeadConn = nil

    local function toggleFakeDead(forceState)
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hum or not hrp then return end

        local newState = (forceState ~= nil) and forceState or not fakeDeadActive
        fakeDeadActive = newState

        if newState then
            -- Son authentique Roblox Death ("OOF")
            pcall(function()
                local sound = Instance.new("Sound")
                sound.Name = "FakeDeadOofSound"
                sound.SoundId = "rbxasset://sounds/uuhhh.mp3"
                sound.Volume = 2.0
                sound.Parent = hrp
                sound:Play()
                game:GetService("Debris"):AddItem(sound, 3)
            end)

            -- Effondrement propre au sol SANS s'enfoncer sous la map
            pcall(function()
                hum.PlatformStand = true
                hum:ChangeState(Enum.HumanoidStateType.FallingDown)

                -- Raycast précis vers le sol pour caler le corps au-dessus du sol
                local rayParams = RaycastParams.new()
                rayParams.FilterDescendantsInstances = { char }
                rayParams.FilterType = Enum.RaycastFilterType.Exclude
                local groundRay = workspace:Raycast(hrp.Position, Vector3.new(0, -15, 0), rayParams)
                local groundY = groundRay and groundRay.Position.Y or (hrp.Position.Y - 2.5)

                -- Bascule le corps à l'horizontale posé net au sol
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
                hrp.CFrame = CFrame.new(hrp.Position.X, groundY + 1.2, hrp.Position.Z) * CFrame.Angles(math.rad(-90), hrp.CFrame.Rotation.Y, 0)
            end)
            notify("Me", "Fausse Mort ACTIVE (Espace ou Avancer pour te relever)", Color3.fromRGB(255, 165, 0))

            if fakeDeadConn then fakeDeadConn:Disconnect() end
            fakeDeadConn = UserInputService.InputBegan:Connect(function(input, gpe)
                if gpe then return end
                if not fakeDeadActive then return end
                local kc = input.KeyCode
                if kc == Enum.KeyCode.Space or kc == Enum.KeyCode.W or kc == Enum.KeyCode.A or kc == Enum.KeyCode.S or kc == Enum.KeyCode.D or kc == Enum.KeyCode.Z or kc == Enum.KeyCode.Q then
                    toggleFakeDead(false)
                end
            end)
        else
            pcall(function()
                hum.PlatformStand = false
                hum:ChangeState(Enum.HumanoidStateType.GettingUp)
            end)
            if fakeDeadConn then
                fakeDeadConn:Disconnect()
                fakeDeadConn = nil
            end
            notify("Me", "Tu t'es relevé !", Color3.fromRGB(80, 200, 120))
        end
    end
    _G.toggleFakeDead = toggleFakeDead

    createToggle("Fausse Mort (Fake Dead)", false, function(enabled)
        toggleFakeDead(enabled)
    end, MeContent, "FakeDead")
end
createLabel("PLAYER PHYSICS", MeContent)

_, SetNoclipToggle, ToggleNoclip = createToggle("Noclip", false, function(enabled)
    if enabled then startNoclip() else stopNoclip() end
    notify("Me","Noclip".. (enabled and"ON"or"OFF"), enabled and Color3.fromRGB(80, 200, 120) or Color3.fromRGB(255, 90, 90))
end, MeContent,"Noclip")

createToggle("No Animations", false, function(enabled)
    if enabled then enableNoAnim() else disableNoAnim() end
end, MeContent,"NoAnim")
_, SetInvisToggle, ToggleInvis = createToggle("Invisible", false, function(enabled)
    toggleInvisibility(enabled)
end, MeContent, "Invis")

-- Enregistrer le callback de la touche Invisible (Bind C) immediatement
KeybindCallbacks["Invisible"] = function()
    if ToggleInvis then
        ToggleInvis()
    else
        toggleInvisibility()
    end
end

createToggle("Infinite Jump", false, function(enabled)
    V.InfJump = enabled
    if V.InfJumpConn then
        V.InfJumpConn:Disconnect()
        V.InfJumpConn = nil
    end
    if enabled then
        V.InfJumpConn = UserInputService.JumpRequest:Connect(function()
            if V.InfJump then
                pcall(function()
                    local hum = getHumanoid()
                    if hum then
                        hum:ChangeState(Enum.HumanoidStateType.Jumping)
                    end
                end)
            end
        end)
        addConnection(V.InfJumpConn)
    end
    notify("Me","Infinite Jump".. (enabled and"ON"or"OFF"), enabled and Color3.fromRGB(80, 200, 120) or Color3.fromRGB(255, 90, 90))
end, MeContent,"InfJump")


createToggle("Anti-Ragdoll / Anti-Stun", false, function(enabled)
    toggleAntiRagdoll(enabled)
end, MeContent, "AntiRagdoll")

createLabel("INTERACTIONS & CAMERA", MeContent)
createToggle("Instant Interact (Universal)", false, function(enabled) toggleInstantInteract(enabled) end, MeContent,"InstInteract")
createToggle("Infinite Interact Range", false, function(enabled) toggleInfiniteRange(enabled) end, MeContent,"InfRange")

createLabel("CAMERA", MeContent)
createSlider("FOV Changer", 70, 120, 70, function(val)
    V.FOV = val
    V.CustomFOV = (val ~= 70)
    if val == 70 then
        Camera.FieldOfView = 70
    else
        Camera.FieldOfView = val
    end
end, MeContent,"FOV")

if not _G.NebulaFOVLockSignal then
    _G.NebulaFOVLockSignal = Camera:GetPropertyChangedSignal("FieldOfView"):Connect(function()
        if V and V.CustomFOV and V.FOV and V.FOV ~= 70 then
            if Camera.FieldOfView ~= V.FOV then
                Camera.FieldOfView = V.FOV
            end
        end
    end)
    addConnection(_G.NebulaFOVLockSignal)
end

FreecamMenu = nil
FreecamMenuConn = nil
FreecamTeleportConn = nil
FreecamSelectedIndex = 1
FreecamMenuLabels = {}
FreecamCrosshair = nil
FreecamSavedPos = nil

initStep = "freecam"
function createFreecamCrosshair()
    if FreecamCrosshair then FreecamCrosshair:Destroy() end
FreecamCrosshair = Instance.new("ScreenGui")
FreecamCrosshair.Name ="PearlFreecamCrosshair"
FreecamCrosshair.ResetOnSpawn = false
FreecamCrosshair.DisplayOrder = 100
FreecamCrosshair.Enabled = false
    FreecamCrosshair.Parent = parentTarget

    local Dot = Instance.new("Frame")
    Dot.Size = UDim2.new(0, 6, 0, 6)
    Dot.Position = UDim2.new(0.5, -3, 0.5, -3)
    Dot.BackgroundColor3 = Color3.fromRGB(255, 30, 30)
    Dot.BorderSizePixel = 0
    Dot.Parent = FreecamCrosshair
    
    local DCorner = Instance.new("UICorner")
    DCorner.CornerRadius = UDim.new(1, 0)
    DCorner.Parent = Dot

    local DS = Instance.new("UIStroke")
    DS.Color = Color3.fromRGB(0, 0, 0)
    DS.Thickness = 1.5
    DS.Parent = Dot
end
createFreecamCrosshair()

function teleportPlayerFromFreecam(mode, exitFreecam)
    pcall(function()
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum then return end

        local ghostPart = V.FreecamGhostPart or workspace:FindFirstChild("SeGhost")
        local targetCF = nil
        local refPos = ghostPart and ghostPart.Position or Camera.CFrame.Position
        local refCF = ghostPart and ghostPart.CFrame or Camera.CFrame

        if mode == "Ground" then
            local rayOrigin = refPos
            local rayDirection = Camera.CFrame.LookVector * 1500
            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances = {char, ghostPart}
            local result = workspace:Raycast(rayOrigin, rayDirection, params)
            if result then
                targetCF = CFrame.new(result.Position + Vector3.new(0, 3.5, 0), result.Position + Vector3.new(0, 3.5, 0) + Camera.CFrame.LookVector * Vector3.new(1, 0, 1))
            else
                local downRay = workspace:Raycast(rayOrigin, Vector3.new(0, -2000, 0), params)
                if downRay then
                    targetCF = CFrame.new(downRay.Position + Vector3.new(0, 3.5, 0))
                else
                    targetCF = refCF
                end
            end
        else
            targetCF = refCF
        end

        V.FreecamOriginalCharCF = nil
        hrp.CFrame = targetCF + Vector3.new(0, 1.5, 0)
        hrp.Anchored = false
        pcall(function()
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
        end)

        Camera.CameraType = Enum.CameraType.Custom
        Camera.CameraSubject = hum

        if hum then
            if V.SpeedEnabled and V.Speed then
                hum.WalkSpeed = V.Speed
            else
                local restoredSpeed = V._FreecamPreWalkSpeed or (_OrigWalkSpeed and _OrigWalkSpeed >= 16 and _OrigWalkSpeed) or 16
                hum.WalkSpeed = restoredSpeed
            end

            if V.JumpEnabled and V.Jump then
                hum.UseJumpPower = true
                hum.JumpPower = V.Jump
            else
                if V._FreecamPreUseJumpPower ~= nil then
                    hum.UseJumpPower = V._FreecamPreUseJumpPower
                end
                local restoredJump = V._FreecamPreJumpPower or (_OrigJumpPower and _OrigJumpPower > 0 and _OrigJumpPower) or 50
                hum.JumpPower = restoredJump

                local restoredJumpHeight = V._FreecamPreJumpHeight or (_OrigJumpHeight and _OrigJumpHeight > 0 and _OrigJumpHeight) or 7.2
                hum.JumpHeight = restoredJumpHeight
            end

            hum.AutoRotate = true
            hum.PlatformStand = false
            hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
            hum:SetStateEnabled(Enum.HumanoidStateType.Freefall, true)
            hum:SetStateEnabled(Enum.HumanoidStateType.Running, true)
            hum:SetStateEnabled(Enum.HumanoidStateType.GettingUp, true)
            hum:ChangeState(Enum.HumanoidStateType.GettingUp)

            task.delay(0.08, function()
                pcall(function()
                    if hum and hum.Parent then
                        hum:ChangeState(Enum.HumanoidStateType.Running)
                    end
                end)
            end)
        end

        V.FreecamCharVisible = true
        for _, part in pairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                if part.Name == "HumanoidRootPart" then
                    part.CanCollide = false
                else
                    part.CanCollide = true
                end
                part.Transparency = part:GetAttribute("_FreecamOrigTrans") or 0
                part.LocalTransparencyModifier = 0
            elseif part:IsA("Decal") or part:IsA("Texture") then
                part.Transparency = part:GetAttribute("_FreecamOrigTrans") or 0
            end
        end

        if exitFreecam then
            V._FreecamExplicitTP = true
            V.FreecamOriginalCharCF = nil
            if ghostPart then pcall(function() ghostPart:Destroy() end) V.FreecamGhostPart = nil end
            if SetFreecamToggle then SetFreecamToggle(false) else V.Freecam = false end
            notify("Freecam", "Teleporte (" .. (mode == "Ground" and "Sol" or "Ghost") .. ") - Freecam Fermee", Color3.fromRGB(80, 200, 120))
        else
            V.FreecamOriginalCharCF = hrp.CFrame
            notify("Freecam", "Teleporte (" .. (mode == "Ground" and "Sol" or "Ghost") .. ") - Perso Visible", Color3.fromRGB(80, 200, 120))
        end
    end)
end

FreecamOptionsList = {
    {Name = "TP Perso -> Sol Vise (Safe)", Action = function()
        teleportPlayerFromFreecam("Ground", false)
    end},
    {Name = "TP Perso -> Position Camera", Action = function()
        teleportPlayerFromFreecam("Cam", false)
    end},
    {Name = "TP & Quitter Freecam", Action = function()
        teleportPlayerFromFreecam(V.FreecamTPTargetMode or "Ground", true)
    end},
    {Name = "Fermer Menu (Garder Freecam)", Action = function()
        if FreecamMenu then FreecamMenu.Enabled = false end
        notify("Freecam", "Menu masque. Appuie sur X pour quitter la Freecam.", Color3.fromRGB(180, 180, 195))
    end}
}

function updateFreecamMenuVisuals(hoverIndex)
    local activeIndex = hoverIndex or FreecamSelectedIndex
    for i, btn in ipairs(FreecamMenuLabels) do
        local stroke = btn:FindFirstChildOfClass("UIStroke")
        if i == activeIndex then
            btn.BackgroundColor3 = theme.accent
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
            btn.Text = "  > " .. FreecamOptionsList[i].Name
            if stroke then stroke.Color = theme.accent end
        else
            btn.BackgroundColor3 = theme.card
            btn.TextColor3 = theme.text
            btn.Text = "    " .. FreecamOptionsList[i].Name
            if stroke then stroke.Color = theme.border end
        end
    end
end

function createFreecamMenu()
    if FreecamMenu then FreecamMenu:Destroy() end
    FreecamMenu = Instance.new("ScreenGui")
    FreecamMenu.Name = "PearlFreecamMenu"
    FreecamMenu.ResetOnSpawn = false
    FreecamMenu.DisplayOrder = 999
    FreecamMenu.Enabled = false
    FreecamMenu.Parent = parentTarget

    local MainFrame = Instance.new("Frame")
    MainFrame.Size = UDim2.new(0, 310, 0, 215)
    MainFrame.Position = UDim2.new(0, 30, 0.5, -107)
    MainFrame.BackgroundColor3 = theme.panel
    MainFrame.BorderSizePixel = 0
    MainFrame.Active = true
    MainFrame.Parent = FreecamMenu

    makeCorner(MainFrame, 12)
    makeStroke(MainFrame, theme.border, 1.2)

    local TopAccent = Instance.new("Frame")
    TopAccent.Size = UDim2.new(1, -24, 0, 2)
    TopAccent.Position = UDim2.new(0, 12, 0, 0)
    TopAccent.BackgroundColor3 = theme.accent
    TopAccent.BorderSizePixel = 0
    TopAccent.Parent = MainFrame
    makeCorner(TopAccent, 2)

    local TitleBar = Instance.new("Frame")
    TitleBar.Size = UDim2.new(1, -16, 0, 42)
    TitleBar.Position = UDim2.new(0, 8, 0, 8)
    TitleBar.BackgroundColor3 = theme.panel2
    TitleBar.BorderSizePixel = 0
    TitleBar.Parent = MainFrame
    makeCorner(TitleBar, 8)
    makeStroke(TitleBar, theme.border, 1)

    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, -16, 0, 18)
    Title.Position = UDim2.new(0, 10, 0, 5)
    Title.BackgroundTransparency = 1
    Title.Text = "FREECAM"
    Title.TextColor3 = theme.accent
    Title.Font = Enum.Font.GothamBold
    Title.TextSize = 12
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.Parent = TitleBar

    local SubTitle = Instance.new("TextLabel")
    SubTitle.Size = UDim2.new(1, -16, 0, 14)
    SubTitle.Position = UDim2.new(0, 10, 0, 23)
    SubTitle.BackgroundTransparency = 1
    SubTitle.Text = "ZQSD: Voler  •  Entree / T: TP"
    SubTitle.TextColor3 = theme.sub
    SubTitle.Font = Enum.Font.GothamMedium
    SubTitle.TextSize = 10
    SubTitle.TextXAlignment = Enum.TextXAlignment.Left
    SubTitle.Parent = TitleBar

    local ListFrame = Instance.new("Frame")
    ListFrame.Name = "List"
    ListFrame.Size = UDim2.new(1, -16, 1, -60)
    ListFrame.Position = UDim2.new(0, 8, 0, 56)
    ListFrame.BackgroundTransparency = 1
    ListFrame.Parent = MainFrame

    local Layout = Instance.new("UIListLayout")
    Layout.Padding = UDim.new(0, 6)
    Layout.SortOrder = Enum.SortOrder.LayoutOrder
    Layout.Parent = ListFrame

    FreecamMenuLabels = {}
    for i, opt in ipairs(FreecamOptionsList) do
        local btn = Instance.new("TextButton")
        btn.LayoutOrder = i
        btn.Size = UDim2.new(1, 0, 0, 32)
        btn.BackgroundColor3 = theme.card
        btn.AutoButtonColor = false
        btn.Text = "    " .. opt.Name
        btn.TextColor3 = theme.text
        btn.Font = Enum.Font.GothamMedium
        btn.TextSize = 11
        btn.TextXAlignment = Enum.TextXAlignment.Left
        btn.BorderSizePixel = 0
        btn.Parent = ListFrame

        makeCorner(btn, 8)
        makeStroke(btn, theme.border, 1)

        btn.MouseEnter:Connect(function()
            updateFreecamMenuVisuals(i)
        end)
        btn.MouseLeave:Connect(function()
            updateFreecamMenuVisuals(nil)
        end)
        btn.MouseButton1Click:Connect(function()
            pcall(function() GuiService.SelectedObject = nil end)
            FreecamSelectedIndex = i
            opt.Action()
        end)

        table.insert(FreecamMenuLabels, btn)
    end

    updateFreecamMenuVisuals(nil)
end

createFreecamMenu()


_, SetFreecamToggle, ToggleFreecam = createToggle("Freecam", false, function(enabled)
    V.Freecam = enabled
    pcall(function() GuiService.SelectedObject = nil end)
    if enabled then
        if V and V.GhostDesync and _G.ensureGhostDesyncRestored then _G.ensureGhostDesyncRestored() end
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum then return end

        V.FreecamOriginalCharCF = hrp.CFrame

        -- Sauvegarde des vitesses et puissances de saut reelles du joueur
        if hum.WalkSpeed and hum.WalkSpeed > 0 then
            V._FreecamPreWalkSpeed = hum.WalkSpeed
        end
        if hum.JumpPower and hum.JumpPower > 0 then
            V._FreecamPreJumpPower = hum.JumpPower
        end
        if hum.JumpHeight and hum.JumpHeight > 0 then
            V._FreecamPreJumpHeight = hum.JumpHeight
        end
        V._FreecamPreUseJumpPower = hum.UseJumpPower

        -- Nettoyage de tout ancien SeGhost
        local oldGhost = workspace:FindFirstChild("SeGhost") or V.FreecamGhostPart
        if oldGhost then pcall(function() oldGhost:Destroy() end) V.FreecamGhostPart = nil end

        -- Creation de la Ghost Part (carre bleu / cyan neon avec Highlight)
        local invisPart = Instance.new("Part")
        invisPart.Name = "SeGhost"
        invisPart.Size = Vector3.new(4, 5, 4)
        invisPart.Color = Color3.fromRGB(0, 255, 255)
        invisPart.Material = Enum.Material.Neon
        invisPart.Transparency = 0.6
        invisPart.Anchored = true
        invisPart.CanCollide = false
        invisPart.CFrame = hrp.CFrame
        invisPart.Parent = workspace

        local hl = Instance.new("Highlight")
        hl.Name = "SeGhostHighlight"
        hl.FillColor = Color3.fromRGB(0, 255, 255)
        hl.FillTransparency = 0.5
        hl.OutlineColor = Color3.fromRGB(0, 255, 255)
        hl.OutlineTransparency = 0
        hl.Adornee = invisPart
        hl.Parent = invisPart

        V.FreecamGhostPart = invisPart

        -- Immobiliser le vrai perso sur place de facon invisible sans l'envoyer dans le vide
        hrp.Anchored = true
        pcall(function()
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
        end)

        hum.WalkSpeed = 0
        hum.JumpPower = 0
        hum.JumpHeight = 0
        hum.AutoRotate = false

        for _, part in pairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                if not part:GetAttribute("_FreecamOrigTrans") then
                    part:SetAttribute("_FreecamOrigTrans", part.Transparency)
                end
                part.Transparency = 1
                part.CanCollide = false
            elseif part:IsA("Decal") or part:IsA("Texture") then
                if not part:GetAttribute("_FreecamOrigTrans") then
                    part:SetAttribute("_FreecamOrigTrans", part.Transparency)
                end
                part.Transparency = 1
            end
        end

        -- La camera suit la Ghost Part directement en 3eme personne
        Camera.CameraType = Enum.CameraType.Custom
        Camera.CameraSubject = invisPart
        UserInputService.MouseBehavior = Enum.MouseBehavior.Default
        UserInputService.MouseIconEnabled = true
        if FreecamCrosshair then FreecamCrosshair.Enabled = false end

        -- Boucle de deplacement du SeGhost (ZQSD ou WASD + Espace/Ctrl)
        if V.FreecamConn then V.FreecamConn:Disconnect() end
        V.FreecamConn = RunService.RenderStepped:Connect(function(dt)
            if not V.Freecam or not V.FreecamGhostPart or not V.FreecamGhostPart.Parent then return end
            workspace.CurrentCamera.CameraSubject = V.FreecamGhostPart

            local cam = workspace.CurrentCamera
            local move = Vector3.zero
            local isFwd = UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up)
            local isLeft = UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Left)
            local isBack = UserInputService:IsKeyDown(Enum.KeyCode.S) or UserInputService:IsKeyDown(Enum.KeyCode.Down)
            local isRight = UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.Right)

            if isFwd then move = move + cam.CFrame.LookVector end
            if isBack then move = move - cam.CFrame.LookVector end
            if isLeft then move = move - cam.CFrame.RightVector end
            if isRight then move = move + cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0, 1, 0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move = move - Vector3.new(0, 1, 0) end

            local ghostSpeed = V.FreecamSpeed or 60
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift) then
                ghostSpeed = ghostSpeed * 2.2
            end

            if move.Magnitude > 0 then
                local direction = move.Unit
                V.FreecamGhostPart.CFrame = V.FreecamGhostPart.CFrame + (direction * ghostSpeed * dt)
            end
        end)
        addConnection(V.FreecamConn)

        if FreecamMenu then
            FreecamMenu.Enabled = true
            FreecamSelectedIndex = 1
            updateFreecamMenuVisuals(nil)
        end

        if V.FreecamMenuConn then V.FreecamMenuConn:Disconnect() end
        V.FreecamMenuConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
            if FreecamMenu and FreecamMenu.Enabled then
                local key = input.KeyCode
                if key == Enum.KeyCode.Down then
                    if FreecamSelectedIndex < #FreecamOptionsList then
                        FreecamSelectedIndex = FreecamSelectedIndex + 1
                    else
                        FreecamSelectedIndex = 1
                    end
                    updateFreecamMenuVisuals(nil)
                elseif key == Enum.KeyCode.Up then
                    if FreecamSelectedIndex > 1 then
                        FreecamSelectedIndex = FreecamSelectedIndex - 1
                    else
                        FreecamSelectedIndex = #FreecamOptionsList
                    end
                    updateFreecamMenuVisuals(nil)
                elseif key == Enum.KeyCode.Return or key == Enum.KeyCode.KeypadEnter or key == Enum.KeyCode.Right or key == Enum.KeyCode.T then
                    pcall(function() GuiService.SelectedObject = nil end)
                    if FreecamOptionsList[FreecamSelectedIndex] and FreecamOptionsList[FreecamSelectedIndex].Action then
                        FreecamOptionsList[FreecamSelectedIndex].Action()
                    end
                end
            end
        end)
        addConnection(V.FreecamMenuConn)

        notify("Me", "Freecam Ghost ON (ZQSD pour voler, Espace/Ctrl = Haut/Bas, Entree/T = TP)", Color3.fromRGB(0, 255, 255))
    else
        if V.FreecamConn then V.FreecamConn:Disconnect() V.FreecamConn = nil end
        if V.FreecamMenuConn then V.FreecamMenuConn:Disconnect() V.FreecamMenuConn = nil end

        local char = LocalPlayer.Character
        if char then
            local hrp = char:FindFirstChild("HumanoidRootPart")
            local hum = char:FindFirstChildOfClass("Humanoid")
            local ghostPart = V.FreecamGhostPart or workspace:FindFirstChild("SeGhost")

            if hrp then
                if V._FreecamExplicitTP then
                    V._FreecamExplicitTP = nil
                elseif V.FreecamTPOnDisable then
                    local camCF = Camera.CFrame
                    local destPos = (ghostPart and ghostPart.Position) or camCF.Position
                    local flatLook = Vector3.new(camCF.LookVector.X, 0, camCF.LookVector.Z)
                    local destCF
                    if flatLook.Magnitude > 0.01 then
                        destCF = CFrame.lookAt(destPos, destPos + flatLook.Unit)
                    else
                        destCF = CFrame.new(destPos)
                    end
                    pcall(function() LocalPlayer:RequestStreamAroundAsync(destPos) end)
                    hrp.CFrame = destCF
                else
                    -- Fermeture normale (touche/bind ou toggle) : PAS DE TP, retour exact au perso !
                    if V.FreecamOriginalCharCF then
                        hrp.CFrame = V.FreecamOriginalCharCF
                    end
                end
                V.FreecamOriginalCharCF = nil
                hrp.Anchored = false
                pcall(function()
                    hrp.AssemblyLinearVelocity = Vector3.zero
                    hrp.AssemblyAngularVelocity = Vector3.zero
                end)
            end

            if hum then
                Camera.CameraSubject = hum
                Camera.CameraType = Enum.CameraType.Custom

                -- Restauration exacte de la vitesse
                if V.SpeedEnabled and V.Speed then
                    hum.WalkSpeed = V.Speed
                else
                    local restoredSpeed = V._FreecamPreWalkSpeed or (_OrigWalkSpeed and _OrigWalkSpeed >= 16 and _OrigWalkSpeed) or 16
                    hum.WalkSpeed = restoredSpeed
                end

                -- Restauration exacte du saut (JumpPower & JumpHeight)
                if V.JumpEnabled and V.Jump then
                    hum.UseJumpPower = true
                    hum.JumpPower = V.Jump
                else
                    if V._FreecamPreUseJumpPower ~= nil then
                        hum.UseJumpPower = V._FreecamPreUseJumpPower
                    end
                    local restoredJump = V._FreecamPreJumpPower or (_OrigJumpPower and _OrigJumpPower > 0 and _OrigJumpPower) or 50
                    hum.JumpPower = restoredJump

                    local restoredJumpHeight = V._FreecamPreJumpHeight or (_OrigJumpHeight and _OrigJumpHeight > 0 and _OrigJumpHeight) or 7.2
                    hum.JumpHeight = restoredJumpHeight
                end

                hum.AutoRotate = true
                hum.PlatformStand = false
                hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
                hum:SetStateEnabled(Enum.HumanoidStateType.Freefall, true)
                hum:SetStateEnabled(Enum.HumanoidStateType.Running, true)
                hum:SetStateEnabled(Enum.HumanoidStateType.GettingUp, true)
                hum:ChangeState(Enum.HumanoidStateType.GettingUp)

                task.delay(0.08, function()
                    pcall(function()
                        if hum and hum.Parent then
                            hum:ChangeState(Enum.HumanoidStateType.Running)
                        end
                    end)
                end)
            end

            -- Restauration propre des collisions : HumanoidRootPart ne DOIT JAMAIS avoir CanCollide = true
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    if part.Name == "HumanoidRootPart" then
                        part.CanCollide = false
                    else
                        part.CanCollide = true
                    end
                    part.Transparency = part:GetAttribute("_FreecamOrigTrans") or 0
                    part:SetAttribute("_FreecamOrigTrans", nil)
                    part.LocalTransparencyModifier = 0
                elseif part:IsA("Decal") or part:IsA("Texture") then
                    part.Transparency = part:GetAttribute("_FreecamOrigTrans") or 0
                    part:SetAttribute("_FreecamOrigTrans", nil)
                end
            end
        end

        local gPart = V.FreecamGhostPart or workspace:FindFirstChild("SeGhost")
        if gPart then
            pcall(function() gPart:Destroy() end)
            V.FreecamGhostPart = nil
        end

        Camera.CameraType = Enum.CameraType.Custom
        if FreecamMenu then FreecamMenu.Enabled = false end
        if FreecamCrosshair then FreecamCrosshair.Enabled = false end

        if V.FreecamTPOnDisable then
            notify("Freecam", "Freecam OFF - Perso TP sur Caméra", Color3.fromRGB(80, 200, 120))
        else
            notify("Freecam", "Freecam OFF (Camera Replacee)", Color3.fromRGB(255, 90, 90))
        end
    end
end, MeContent, "Freecam")
createSlider("Freecam Speed", 10, 500, 50, function(val) V.FreecamSpeed = val end, MeContent,"FreecamSpeed")
createToggle("Freecam Cible TP : Sol (ON) / Caméra (OFF)", true, function(enabled)
    V.FreecamTPTargetMode = enabled and "Ground" or "Cam"
    notify("Freecam", "Cible TP Freecam : " .. (enabled and "Sol visé" or "Position Caméra"), Color3.fromRGB(80, 200, 120))
end, MeContent, "FreecamTPMode")
createToggle("Freecam TP sur Caméra (Off Freecam)", false, function(enabled)
    V.FreecamTPOnDisable = enabled
    notify("Freecam", "TP à la caméra au Off : " .. (enabled and "ON" or "OFF"), enabled and Color3.fromRGB(80, 200, 120) or Color3.fromRGB(255, 90, 90))
end, MeContent, "FreecamTPOnDisable")

createLabel("GHOST DESYNC / FAKE-LAG", MeContent)
local function ensureGhostDesyncRestored()
    if not V or not V._GhostDesyncSpoofed then return end
    local c = LocalPlayer.Character
    local r = c and c:FindFirstChild("HumanoidRootPart")
    if r and r.Parent then
        if V._GhostDesyncLastSpoofCF and (r.CFrame.Position - V._GhostDesyncLastSpoofCF.Position).Magnitude > 12 then
            V._GhostDesyncRealCF = r.CFrame
        elseif V._GhostDesyncRealCF then
            r.CFrame = V._GhostDesyncRealCF
            if V._GhostDesyncRealVel then r.AssemblyLinearVelocity = V._GhostDesyncRealVel end
            if V._GhostDesyncRealAngVel then r.AssemblyAngularVelocity = V._GhostDesyncRealAngVel end
        end
    end
    V._GhostDesyncSpoofed = false
end
_G.ensureGhostDesyncRestored = ensureGhostDesyncRestored

local function cleanupGhostDesync()
    pcall(ensureGhostDesyncRestored)
    pcall(function() RunService:UnbindFromRenderStep("PearlGhostDesyncRender") end)
    if V and V._GhostDesyncConn then
        pcall(function() V._GhostDesyncConn:Disconnect() end)
        V._GhostDesyncConn = nil
    end
    if V and V._GhostDesyncSteppedConn then
        pcall(function() V._GhostDesyncSteppedConn:Disconnect() end)
        V._GhostDesyncSteppedConn = nil
    end
    if V and V._GhostDesyncBox then
        pcall(function() V._GhostDesyncBox:Destroy() end)
        V._GhostDesyncBox = nil
    end
    local leftover = workspace:FindFirstChild("PearlGhostDesyncBox")
    if leftover then pcall(function() leftover:Destroy() end) end
    if V then
        V._GhostDesyncSpoofed = false
        V._GhostDesyncRealCF = nil
        V._GhostDesyncServerCF = nil
        V._GhostDesyncLastSpoofCF = nil
    end
end
_G.cleanupGhostDesync = cleanupGhostDesync

createToggle("Ghost Desync (Fake-Lag Positionnel)", false, function(enabled)
    V.GhostDesync = enabled
    if enabled then
        cleanupGhostDesync()
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then
            notify("Me", "Personnage introuvable !", Color3.fromRGB(255, 90, 90))
            V.GhostDesync = false
            return
        end

        V._GhostDesyncRealCF = hrp.CFrame
        V._GhostDesyncRealVel = hrp.AssemblyLinearVelocity
        V._GhostDesyncRealAngVel = hrp.AssemblyAngularVelocity
        V._GhostDesyncServerCF = hrp.CFrame
        V._GhostDesyncLastSpoofCF = hrp.CFrame
        V._GhostDesyncSpoofed = false
        V._GhostDesyncTick = 0

        local boxPart = Instance.new("Part")
        boxPart.Name = "PearlGhostDesyncBox"
        boxPart.Size = Vector3.new(3.8, 5.2, 2.2)
        boxPart.Anchored = true
        boxPart.CanCollide = false
        boxPart.CanQuery = false
        boxPart.CanTouch = false
        boxPart.CastShadow = false
        boxPart.Transparency = 1
        boxPart.CFrame = V._GhostDesyncServerCF * CFrame.new(0, -0.4, 0)
        boxPart.Parent = workspace

        local col = (theme and theme.accent) or Colors.Accent or Color3.fromRGB(145, 120, 255)
        local selBox = Instance.new("SelectionBox")
        selBox.Name = "GhostServerBox"
        selBox.Adornee = boxPart
        selBox.Color3 = col
        selBox.LineThickness = 0.045
        selBox.SurfaceColor3 = col
        selBox.SurfaceTransparency = 0.84
        selBox.Parent = boxPart
        V._GhostDesyncBox = boxPart

        RunService:BindToRenderStep("PearlGhostDesyncRender", Enum.RenderPriority.First.Value, function()
            if not V.GhostDesync or V.Freecam then return end
            ensureGhostDesyncRestored()
        end)

        V._GhostDesyncSteppedConn = RunService.Stepped:Connect(function()
            if not V.GhostDesync or V.Freecam then return end
            ensureGhostDesyncRestored()
        end)
        addConnection(V._GhostDesyncSteppedConn)

        V._GhostDesyncConn = RunService.Heartbeat:Connect(function(dt)
            if not V.GhostDesync or V.Freecam then return end
            local c = LocalPlayer.Character
            local h = c and c:FindFirstChildOfClass("Humanoid")
            local r = c and c:FindFirstChild("HumanoidRootPart")
            if not h or not r or h.Health <= 0 then return end
            if h.SeatPart or h.Sit then
                V._GhostDesyncSpoofed = false
                V._GhostDesyncServerCF = r.CFrame
                if V._GhostDesyncBox and V._GhostDesyncBox.Parent then
                    V._GhostDesyncBox.CFrame = V._GhostDesyncServerCF * CFrame.new(0, -0.4, 0)
                end
                return
            end

            if not V._GhostDesyncSpoofed then
                V._GhostDesyncRealCF = r.CFrame
                V._GhostDesyncRealVel = r.AssemblyLinearVelocity
                V._GhostDesyncRealAngVel = r.AssemblyAngularVelocity
                V._GhostDesyncTick = (V._GhostDesyncTick or 0) + dt

                if V._GhostDesyncTick >= 0.40 then
                    V._GhostDesyncTick = 0
                    V._GhostDesyncServerCF = V._GhostDesyncRealCF
                else
                    V._GhostDesyncSpoofed = true
                    V._GhostDesyncLastSpoofCF = V._GhostDesyncServerCF
                    r.CFrame = V._GhostDesyncServerCF
                    r.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    r.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
                end
            end

            if V._GhostDesyncBox and V._GhostDesyncBox.Parent and V._GhostDesyncServerCF then
                V._GhostDesyncBox.CFrame = V._GhostDesyncServerCF * CFrame.new(0, -0.4, 0)
                local sb = V._GhostDesyncBox:FindFirstChildOfClass("SelectionBox")
                if sb then
                    local curCol = (theme and theme.accent) or Colors.Accent or Color3.fromRGB(145, 120, 255)
                    sb.Color3 = curCol
                    sb.SurfaceColor3 = curCol
                end
            end
        end)
        addConnection(V._GhostDesyncConn)
        notify("Me", "Ghost Desync ACTIVÉ — 0 lag client + Box 3D serveur", Color3.fromRGB(80, 200, 120))
    else
        cleanupGhostDesync()
        notify("Me", "Ghost Desync DÉSACTIVÉ", Color3.fromRGB(255, 90, 90))
    end
end, MeContent, "GhostDesync")

createLabel("ACTIONS", MeContent)
createButton("Outfit Random (Vêtements Aléatoires)", function()
    local ok, err = pcall(function()
        local char = LocalPlayer.Character
        if not char then
            notify("Me","Attends ton personnage...", Color3.fromRGB(255, 165, 0))
            return
        end
        local shirts = {77851408, 59892631, 126099294, 152424424, 18301669, 26417861}
        local pants = {77851404, 59892641, 126099290, 152424416, 18301671, 26417863}
        local graphics = {65409772, 58556241, 71530370, 70601087, 70570051, 70570039}
        local hats = {1028619, 1662548, 1875633, 1048849, 1092204, 13928240, 13928249, 13928253, 13928256}
        local function randomColor()
            return Color3.fromHSV(math.random(), math.random() * 0.4 + 0.6, math.random() * 0.4 + 0.6)
        end
        local shirt = char:FindFirstChildOfClass("Shirt")
        if not shirt then
            shirt = Instance.new("Shirt")
            shirt.Parent = char
        end
        pcall(function()
            shirt.ShirtTemplate = "http://www.roblox.com/asset/?id=" .. shirts[math.random(#shirts)]
        end)
        local pantsInst = char:FindFirstChildOfClass("Pants")
        if not pantsInst then
            pantsInst = Instance.new("Pants")
            pantsInst.Parent = char
        end
        pcall(function()
            pantsInst.PantsTemplate = "http://www.roblox.com/asset/?id=" .. pants[math.random(#pants)]
        end)
        local graphic = char:FindFirstChildOfClass("ShirtGraphic")
        if not graphic then
            graphic = Instance.new("ShirtGraphic")
            graphic.Parent = char
        end
        pcall(function()
            graphic.Graphic = "http://www.roblox.com/asset/?id=" .. graphics[math.random(#graphics)]
        end)
        local bodyColors = char:FindFirstChildOfClass("BodyColors")
        if bodyColors then
            bodyColors.HeadColor3 = randomColor()
            bodyColors.TorsoColor3 = randomColor()
            bodyColors.LeftArmColor3 = randomColor()
            bodyColors.RightArmColor3 = randomColor()
            bodyColors.LeftLegColor3 = randomColor()
            bodyColors.RightLegColor3 = randomColor()
        end
        for _, child in pairs(char:GetChildren()) do
            if child:IsA("Accessory") then
                child:Destroy()
            end
        end
        local newAcc = Instance.new("Accessory")
        newAcc.Name = "RandomHat"
        local handle = Instance.new("Part")
        handle.Name = "Handle"
        handle.Size = Vector3.new(1, 1, 1)
        handle.Parent = newAcc
        local hatId = hats[math.random(#hats)]
        pcall(function()
            handle.MeshId = "http://www.roblox.com/asset/?id=" .. hatId
            handle.TextureID = "http://www.roblox.com/asset/?id=" .. hatId
        end)
        newAcc.Parent = char
        notify("Me","Outfit random appliqué ! (vêtements + couleurs + chapeau)", Color3.fromRGB(80, 200, 120))
    end)
    if not ok then
        notify("Me","Erreur Outfit : " .. tostring(err), Color3.fromRGB(255, 90, 90))
    end
end, MeContent)





createButton("Reset Health (Full Vie)", function()
    pcall(function()
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.Health = hum.MaxHealth
            notify("Me", "Sante restauree au maximum !", Color3.fromRGB(80, 200, 120))
        else
            notify("Me", "Humanoid introuvable !", Color3.fromRGB(255, 90, 90))
        end
    end)
end, MeContent)

function respawnPlayer()
    notify("Me","Instant Respawn...", Color3.fromRGB(255, 165, 0))
    pcall(function()
        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                hum.BreakJointsOnDeath = true
                hum.Health = 0
            end
            
            local head = char:FindFirstChild("Head")
            local torso = char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("HumanoidRootPart")
            if head and torso then
                local neck = head:FindFirstChild("Neck") or torso:FindFirstChild("Neck")
                if neck then
                    neck:Destroy()
                else
                    char:BreakJoints()
                end
            else
                char:BreakJoints()
            end
            
            task.spawn(function()
                task.wait(0.05)
                pcall(function() LocalPlayer:LoadCharacter() end)
            end)
        else
            pcall(function() LocalPlayer:LoadCharacter() end)
        end
    end)
end

createButton("Instant Respawn", function()
    notify("Me","Respawn Instantané...", Color3.fromRGB(255, 165, 0))
    pcall(function()
        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                hum.BreakJointsOnDeath = true
                hum.Health = 0
            end
            
            local head = char:FindFirstChild("Head")
            local torso = char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("HumanoidRootPart")
            if head and torso then
                local neck = head:FindFirstChild("Neck") or torso:FindFirstChild("Neck")
                if neck then
                    neck:Destroy()
                else
                    char:BreakJoints()
                end
            else
                char:BreakJoints()
            end
            
            task.spawn(function()
                task.wait(0.05)
                pcall(function() LocalPlayer:LoadCharacter() end)
            end)
        else
            pcall(function() LocalPlayer:LoadCharacter() end)
        end
    end)
end, MeContent)

initStep = "cablage ESP"

origXRayTransparencies = origXRayTransparencies or {}
origMaterials = origMaterials or {}
origDecalTransparencies = origDecalTransparencies or {}
xrayConn = nil

local function isPlayerOrCharPart(part)
    if not part then return false end
    for _, p in ipairs(Players:GetPlayers()) do
        local c = p.Character
        if c and part:IsDescendantOf(c) then
            return true
        end
    end
    local m = part:FindFirstAncestorOfClass("Model")
    if m and m:FindFirstChildOfClass("Humanoid") then
        return true
    end
    return false
end

local function isFloorOrGround(part)
    if not part or not part:IsA("BasePart") then return false end
    if part:IsA("Terrain") then return true end
    local name = string.lower(part.Name)
    if string.find(name, "floor") or string.find(name, "ground") or string.find(name, "sol") or string.find(name, "baseplate")
        or string.find(name, "road") or string.find(name, "street") or string.find(name, "route") or string.find(name, "pavement")
        or string.find(name, "grass") or string.find(name, "terrain") or string.find(name, "stairs") or string.find(name, "escalier")
        or string.find(name, "sidewalk") or string.find(name, "path") or string.find(name, "trottoir") then
        return true
    end
    local sz = part.Size
    if sz.Y <= 4 and (sz.X >= 18 or sz.Z >= 18) then
        return true
    end
    return false
end

function restoreXRay()
    if xrayConn then
        xrayConn:Disconnect()
        xrayConn = nil
    end
    if origXRayTransparencies then
        for part, orig in pairs(origXRayTransparencies) do
            if part and part.Parent then
                pcall(function() part.Transparency = orig end)
            end
        end
        origXRayTransparencies = {}
    end
    if origMaterials then
        for part, mat in pairs(origMaterials) do
            if part and part.Parent then
                pcall(function() part.Material = mat end)
            end
        end
        origMaterials = {}
    end
    if origDecalTransparencies then
        for dec, orig in pairs(origDecalTransparencies) do
            if dec and dec.Parent then
                pcall(function() dec.Transparency = orig end)
            end
        end
        origDecalTransparencies = {}
    end
end

local function applyPartXRay(obj, targetTrans, style, effKeepFloor, hideDecals)
    if not obj or not obj.Parent then return end
    if obj:IsA("BasePart") then
        if isPlayerOrCharPart(obj) then return end
        if effKeepFloor and isFloorOrGround(obj) then return end

        if origXRayTransparencies[obj] == nil then
            origXRayTransparencies[obj] = obj.Transparency
        end
        if origMaterials[obj] == nil then
            origMaterials[obj] = obj.Material
        end

        pcall(function()
            if origXRayTransparencies[obj] < targetTrans then
                obj.Transparency = targetTrans
            end
            if style == "Verre Lisse" then
                obj.Material = Enum.Material.SmoothPlastic
            elseif style == "ForceField" then
                obj.Material = Enum.Material.ForceField
            end
        end)
    elseif hideDecals and (obj:IsA("Decal") or obj:IsA("Texture")) then
        local p = obj.Parent
        if p and p:IsA("BasePart") and not isPlayerOrCharPart(p) then
            if not effKeepFloor or not isFloorOrGround(p) then
                if origDecalTransparencies[obj] == nil then
                    origDecalTransparencies[obj] = obj.Transparency
                end
                pcall(function() obj.Transparency = 1 end)
            end
        end
    end
end

function updateXRay()
    if not V.XRay then return end
    local targetTrans = (V.XRayTransparency or 65) / 100
    local style = V.XRayStyle or "Murs Propres"
    local keepFloor = (V.XRayKeepFloor ~= false)
    local effKeepFloor = keepFloor and (style ~= "Total X-Ray")
    local hideDecals = (V.XRayHideDecals ~= false)

    for part, orig in pairs(origXRayTransparencies) do
        if part and part.Parent and not isPlayerOrCharPart(part) then
            if effKeepFloor and isFloorOrGround(part) then
                pcall(function()
                    part.Transparency = orig
                    if origMaterials[part] then part.Material = origMaterials[part] end
                end)
            else
                pcall(function()
                    if orig < targetTrans then
                        part.Transparency = targetTrans
                    else
                        part.Transparency = orig
                    end
                    if style == "Verre Lisse" then
                        part.Material = Enum.Material.SmoothPlastic
                    elseif style == "ForceField" then
                        part.Material = Enum.Material.ForceField
                    elseif origMaterials[part] then
                        part.Material = origMaterials[part]
                    end
                end)
            end
        end
    end

    if hideDecals then
        for dec, orig in pairs(origDecalTransparencies) do
            if dec and dec.Parent then
                local p = dec.Parent
                if p and p:IsA("BasePart") and effKeepFloor and isFloorOrGround(p) then
                    pcall(function() dec.Transparency = orig end)
                else
                    pcall(function() dec.Transparency = 1 end)
                end
            end
        end
    else
        for dec, orig in pairs(origDecalTransparencies) do
            if dec and dec.Parent then
                pcall(function() dec.Transparency = orig end)
            end
        end
    end
end

function toggleXRay(enabled)
    V.XRay = enabled
    local targetTrans = (V.XRayTransparency or 65) / 100
    local style = V.XRayStyle or "Murs Propres"
    local keepFloor = (V.XRayKeepFloor ~= false)
    local effKeepFloor = keepFloor and (style ~= "Total X-Ray")
    local hideDecals = (V.XRayHideDecals ~= false)

    if enabled then
        task.spawn(function()
            for _, obj in ipairs(workspace:GetDescendants()) do
                if not V.XRay then break end
                applyPartXRay(obj, targetTrans, style, effKeepFloor, hideDecals)
            end
        end)

        if xrayConn then xrayConn:Disconnect() end
        xrayConn = workspace.DescendantAdded:Connect(function(obj)
            if not V.XRay then return end
            task.wait()
            if not V.XRay then return end
            local curStyle = V.XRayStyle or "Murs Propres"
            local curKeep = (V.XRayKeepFloor ~= false)
            local curEff = curKeep and (curStyle ~= "Total X-Ray")
            applyPartXRay(obj, (V.XRayTransparency or 65) / 100, curStyle, curEff, V.XRayHideDecals ~= false)
        end)
        notify("ESP", "X-Ray PRO ACTIVÉ (" .. tostring(V.XRayTransparency or 65) .. "% - " .. tostring(style) .. ")", Color3.fromRGB(80, 200, 120))
    else
        restoreXRay()
        notify("ESP", "X-Ray DÉSACTIVÉ", Color3.fromRGB(255, 90, 90))
    end
end


-- ==============================================================
-- [NUIT DE JOLLY : VIEW MONSTER (ESP JOLLY / CLOWN / CHASSEUR)]
-- ==============================================================
V.ViewMonster = false
V.MonsterBox = true
V.MonsterGlow = true
V.MonsterAlert = true
V.KeyDoorESP = false

local MonsterESPGui = Instance.new("ScreenGui")
MonsterESPGui.Name = "PearlMonsterESP"
MonsterESPGui.ResetOnSpawn = false
MonsterESPGui.DisplayOrder = 108
MonsterESPGui.IgnoreGuiInset = true
MonsterESPGui.Enabled = false
MonsterESPGui.Parent = parentTarget

local MonsterWarningGui = Instance.new("ScreenGui")
MonsterWarningGui.Name = "PearlMonsterWarningGui"
MonsterWarningGui.ResetOnSpawn = false
MonsterWarningGui.DisplayOrder = 112
MonsterWarningGui.IgnoreGuiInset = true
MonsterWarningGui.Enabled = false
MonsterWarningGui.Parent = parentTarget

local MonsterBanner = Instance.new("Frame")
MonsterBanner.Name = "MonsterProximityBanner"
MonsterBanner.Size = UDim2.new(0, 340, 0, 36)
MonsterBanner.Position = UDim2.new(0.5, -170, 0, 56)
MonsterBanner.BackgroundColor3 = Color3.fromRGB(28, 10, 14)
MonsterBanner.BackgroundTransparency = 0.12
MonsterBanner.BorderSizePixel = 0
MonsterBanner.Visible = false
MonsterBanner.Parent = MonsterWarningGui
makeCorner(MonsterBanner, 9)
local MonsterBannerStroke = makeStroke(MonsterBanner, Color3.fromRGB(255, 45, 65), 1.5)

local MonsterBannerText = Instance.new("TextLabel")
MonsterBannerText.Size = UDim2.new(1, -16, 1, 0)
MonsterBannerText.Position = UDim2.new(0, 8, 0, 0)
MonsterBannerText.BackgroundTransparency = 1
MonsterBannerText.Font = Enum.Font.GothamBold
MonsterBannerText.TextSize = 12
MonsterBannerText.TextColor3 = Color3.fromRGB(255, 95, 110)
MonsterBannerText.Text = "ALERTE MONSTRE"
MonsterBannerText.Parent = MonsterBanner

local MONSTER_KEYWORDS = {
    "jolly", "clown", "monster", "monstre", "killer", "tueur",
    "hunter", "chasseur", "entity", "entite", "enemy", "ennemi",
    "animatronic", "stalker", "slasher", "boss", "demon", "creature", "fiend"
}

local IGNORE_PROP_KEYWORDS = {
    "corpse", "deadbody", "cadavre", "mannequin", "dummy", "statue",
    "locker", "casier", "closet", "bed", "lit", "chair", "table", "door", "porte",
    "plush", "peluche", "poster", "painting", "cutout", "standee", "ragdoll"
}

local KILLER_TOOL_KEYWORDS = {
    "knife", "couteau", "axe", "hache", "chainsaw", "machete", "bat",
    "hammer", "marteau", "cleaver", "claw", "griffe", "scythe", "kill", "weapon", "jolly"
}

local function hasKeyword(str, list)
    if not str or str == "" then return false end
    local lower = string.lower(tostring(str))
    for _, kw in ipairs(list) do
        if string.find(lower, kw, 1, true) then
            return true
        end
    end
    return false
end

local function getMonsterRootPart(model)
    if not model or not model:IsA("Model") then return nil end
    local root = model:FindFirstChild("HumanoidRootPart")
        or model:FindFirstChild("UpperTorso")
        or model:FindFirstChild("Torso")
        or model:FindFirstChild("Head")
        or model.PrimaryPart
    if root and root:IsA("BasePart") then
        return root
    end
    return model:FindFirstChildWhichIsA("BasePart", true)
end

local function isPlayerControlledMonster(player, char)
    if not player or player == LocalPlayer then return false, nil end
    if player.Team then
        local tName = string.lower(player.Team.Name or "")
        if hasKeyword(tName, MONSTER_KEYWORDS) then
            return true, "JOLLY / " .. tostring(player.Team.Name):upper() .. " (@" .. player.Name .. ")"
        end
    end

    for attrName, attrVal in pairs(player:GetAttributes()) do
        local aLower = string.lower(attrName)
        if hasKeyword(aLower, MONSTER_KEYWORDS) and attrVal == true then
            return true, "MONSTRE (@" .. player.Name .. ")"
        end
        if (aLower == "role" or aLower == "team" or aLower == "class") and type(attrVal) == "string" and hasKeyword(attrVal, MONSTER_KEYWORDS) then
            return true, tostring(attrVal):upper() .. " (@" .. player.Name .. ")"
        end
    end

    for _, child in ipairs(player:GetChildren()) do
        if child:IsA("BoolValue") and hasKeyword(child.Name, MONSTER_KEYWORDS) and child.Value == true then
            return true, "MONSTRE (@" .. player.Name .. ")"
        elseif child:IsA("StringValue") and hasKeyword(child.Value, MONSTER_KEYWORDS) then
            return true, tostring(child.Value):upper() .. " (@" .. player.Name .. ")"
        end
    end

    if char then
        if hasKeyword(char.Name, MONSTER_KEYWORDS) then
            return true, tostring(char.Name):upper() .. " (@" .. player.Name .. ")"
        end
        for attrName, attrVal in pairs(char:GetAttributes()) do
            local aLower = string.lower(attrName)
            if hasKeyword(aLower, MONSTER_KEYWORDS) and attrVal == true then
                return true, "MONSTRE (@" .. player.Name .. ")"
            elseif (aLower == "role" or aLower == "type") and type(attrVal) == "string" and hasKeyword(attrVal, MONSTER_KEYWORDS) then
                return true, tostring(attrVal):upper() .. " (@" .. player.Name .. ")"
            end
        end
        for _, item in ipairs(char:GetChildren()) do
            if item:IsA("Tool") and hasKeyword(item.Name, KILLER_TOOL_KEYWORDS) then
                return true, "CHASSEUR / CLOWN (@" .. player.Name .. ")"
            elseif item:IsA("BoolValue") and hasKeyword(item.Name, MONSTER_KEYWORDS) and item.Value == true then
                return true, "MONSTRE (@" .. player.Name .. ")"
            end
        end
    end
    return false, nil
end

local function isMonsterCandidate(model)
    if not model or not model:IsA("Model") or not model.Parent then return false, nil end
    if model == LocalPlayer.Character then return false, nil end
    if string.find(model.Name, "_ClientBody", 1, true) or model.Name == "SeGhost" or model.Name == "PearlGhostDesyncBox" then
        return false, nil
    end

    local p = Players:GetPlayerFromCharacter(model)
    if p then
        return isPlayerControlledMonster(p, model)
    end

    -- Ignore nested sub-models inside another detected character/monster rig
    local parentModel = model.Parent and model.Parent:IsA("Model") and model.Parent or nil
    if parentModel and parentModel ~= workspace then
        if Players:GetPlayerFromCharacter(parentModel) or parentModel:FindFirstChildOfClass("Humanoid") or parentModel:FindFirstChildOfClass("AnimationController") then
            return false, nil
        end
    end

    local root = getMonsterRootPart(model)
    if not root then return false, nil end

    local hum = model:FindFirstChildOfClass("Humanoid")
    local animCtrl = model:FindFirstChildOfClass("AnimationController") or model:FindFirstChildWhichIsA("Animator", true)
    local nameMatch = hasKeyword(model.Name, MONSTER_KEYWORDS)
    local parentNameMatch = model.Parent and model.Parent ~= workspace and hasKeyword(model.Parent.Name, MONSTER_KEYWORDS)

    if hum and hum.Health <= 0 and not nameMatch then
        return false, nil
    end

    if nameMatch or parentNameMatch then
        -- Exclude tiny static plushies/posters without Humanoid/Animator unless reasonably sized character rig
        if not hum and not animCtrl then
            local _, sz = pcall(function() return model:GetExtentsSize() end)
            if typeof(sz) == "Vector3" and (sz.Y < 3.2 or hasKeyword(model.Name, IGNORE_PROP_KEYWORDS)) then
                return false, nil
            end
        end
        local display = (string.lower(model.Name) == "model" and model.Parent and model.Parent.Name) or model.Name
        return true, tostring(display)
    end

    if (hum or animCtrl) and not hasKeyword(model.Name, IGNORE_PROP_KEYWORDS) then
        if model.Parent and hasKeyword(model.Parent.Name, IGNORE_PROP_KEYWORDS) then
            return false, nil
        end
        -- Check if rig has multiple parts or movement capability (monster NPC in workspace)
        local partCount = 0
        for _, d in ipairs(model:GetDescendants()) do
            if d:IsA("BasePart") then
                partCount = partCount + 1
                if partCount >= 3 then break end
            end
        end
        if partCount >= 2 then
            return true, tostring(model.Name)
        end
    end

    return false, nil
end

local monsterESPObjects = {}
local monsterScanConn = nil
local monsterDescConn = nil
local monsterRenderConn = nil

local function removeMonsterVisual(model)
    local data = monsterESPObjects[model]
    if not data then return end
    if data.box then pcall(function() data.box:Destroy() end) end
    if data.tracer then pcall(function() data.tracer:Destroy() end) end
    if data.billboard then pcall(function() data.billboard:Destroy() end) end
    if data.highlight then pcall(function() data.highlight:Destroy() end) end
    monsterESPObjects[model] = nil
end

local function cleanupMonsterESP()
    if monsterRenderConn then pcall(function() monsterRenderConn:Disconnect() end) monsterRenderConn = nil end
    if monsterDescConn then pcall(function() monsterDescConn:Disconnect() end) monsterDescConn = nil end
    if monsterScanConn then task.cancel(monsterScanConn) monsterScanConn = nil end
    for m, _ in pairs(monsterESPObjects) do
        removeMonsterVisual(m)
    end
    monsterESPObjects = {}
    if MonsterESPGui then MonsterESPGui.Enabled = false end
    if MonsterWarningGui then MonsterWarningGui.Enabled = false end
    if MonsterBanner then MonsterBanner.Visible = false end
end
_G.cleanupMonsterESP = cleanupMonsterESP

local function registerMonsterVisual(model, labelName)
    if not model or monsterESPObjects[model] then return end
    local root = getMonsterRootPart(model)
    if not root then return end

    local box = Instance.new("Frame")
    box.Name = "MonsterBox"
    box.BackgroundColor3 = Color3.fromRGB(255, 35, 55)
    box.BackgroundTransparency = 0.86
    box.BorderSizePixel = 0
    box.Visible = false
    box.ZIndex = 15
    box.Parent = MonsterESPGui

    local boxStroke = Instance.new("UIStroke")
    boxStroke.Color = Color3.fromRGB(255, 40, 65)
    boxStroke.Thickness = 2
    boxStroke.Parent = box

    local tracer = Instance.new("Frame")
    tracer.Name = "MonsterTracer"
    tracer.AnchorPoint = Vector2.new(0.5, 0.5)
    tracer.BackgroundColor3 = Color3.fromRGB(255, 45, 65)
    tracer.BorderSizePixel = 0
    tracer.Visible = false
    tracer.ZIndex = 14
    tracer.Parent = MonsterESPGui

    local bb = Instance.new("BillboardGui")
    bb.Name = "MonsterTag"
    bb.Size = UDim2.new(0, 220, 0, 44)
    bb.StudsOffset = Vector3.new(0, 3.8, 0)
    bb.AlwaysOnTop = true
    bb.Adornee = model:FindFirstChild("Head") or root
    bb.Parent = MonsterESPGui

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Name = "Title"
    titleLbl.Size = UDim2.new(1, 0, 0, 20)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBlack
    titleLbl.TextSize = 13
    titleLbl.TextColor3 = Color3.fromRGB(255, 55, 75)
    titleLbl.TextStrokeTransparency = 0.15
    titleLbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    titleLbl.Text = "JOLLY : " .. tostring(labelName or model.Name)
    titleLbl.Parent = bb

    local distLbl = Instance.new("TextLabel")
    distLbl.Name = "Dist"
    distLbl.Size = UDim2.new(1, 0, 0, 16)
    distLbl.Position = UDim2.new(0, 0, 0, 20)
    distLbl.BackgroundTransparency = 1
    distLbl.Font = Enum.Font.GothamBold
    distLbl.TextSize = 11
    distLbl.TextColor3 = Color3.fromRGB(255, 225, 225)
    distLbl.TextStrokeTransparency = 0.2
    distLbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    distLbl.Text = "[0m]"
    distLbl.Parent = bb

    local hl = Instance.new("Highlight")
    hl.Name = "PearlJollyHighlight"
    hl.Adornee = model
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.FillColor = V.MonsterColor or Color3.fromRGB(255, 35, 60)
    hl.OutlineColor = Color3.fromRGB(255, 235, 235)
    hl.FillTransparency = 0.45
    hl.OutlineTransparency = 0
    hl.Enabled = (V.MonsterGlow ~= false)
    hl.Parent = MonsterESPGui

    monsterESPObjects[model] = {
        model = model,
        label = labelName or model.Name,
        box = box,
        boxStroke = boxStroke,
        tracer = tracer,
        billboard = bb,
        titleLbl = titleLbl,
        distLbl = distLbl,
        highlight = hl,
    }
end

local function scanWorkspaceForMonsters()
    if not V.ViewMonster then return 0 end
    local count = 0

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local okM, lbl = isPlayerControlledMonster(p, p.Character)
            if okM then
                registerMonsterVisual(p.Character, lbl)
                count = count + 1
            elseif monsterESPObjects[p.Character] then
                removeMonsterVisual(p.Character)
            end
        end
    end

    for _, desc in ipairs(workspace:GetDescendants()) do
        if desc:IsA("Model") then
            local okM, lbl = isMonsterCandidate(desc)
            if okM then
                registerMonsterVisual(desc, lbl)
                count = count + 1
            end
        end
    end
    return count
end

function toggleViewMonster(enabled)
    local nextState = (enabled ~= nil) and (enabled == true) or (not V.ViewMonster)
    V.ViewMonster = nextState
    cleanupMonsterESP()

    if nextState then
        MonsterESPGui.Enabled = true
        MonsterWarningGui.Enabled = true
        local foundCount = scanWorkspaceForMonsters()

        monsterDescConn = workspace.DescendantAdded:Connect(function(obj)
            if not V.ViewMonster then return end
            task.delay(0.15, function()
                if not V.ViewMonster or not obj or not obj.Parent then return end
                local targetModel = obj:IsA("Model") and obj or obj:FindFirstAncestorOfClass("Model")
                if targetModel then
                    local okM, lbl = isMonsterCandidate(targetModel)
                    if okM then
                        registerMonsterVisual(targetModel, lbl)
                    end
                end
            end)
        end)
        addConnection(monsterDescConn)

        monsterScanConn = task.spawn(function()
            while V.ViewMonster do
                task.wait(1.0)
                if V.ViewMonster then
                    pcall(scanWorkspaceForMonsters)
                end
            end
        end)

        monsterRenderConn = RunService.RenderStepped:Connect(function()
            if not V.ViewMonster then return end
            local cam = workspace.CurrentCamera or Camera
            if not cam then return end
            local myChar = LocalPlayer.Character
            local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
            local refPos = (myHrp and myHrp.Position) or cam.CFrame.Position
            local vp = cam.ViewportSize

            local closestMonsterDist = math.huge
            local closestMonsterName = nil
            local baseCol = V.MonsterColor or Color3.fromRGB(255, 38, 60)

            for model, data in pairs(monsterESPObjects) do
                local root = model and model.Parent and getMonsterRootPart(model)
                if not root then
                    removeMonsterVisual(model)
                else
                    local dist = math.floor((root.Position - refPos).Magnitude)
                    if dist < closestMonsterDist then
                        closestMonsterDist = dist
                        closestMonsterName = data.label or model.Name
                    end

                    local headOrRoot = model:FindFirstChild("Head") or root
                    if data.billboard.Adornee ~= headOrRoot then
                        data.billboard.Adornee = headOrRoot
                    end

                    local isDangerClose = (dist <= 40)
                    local dynCol = isDangerClose and Color3.fromRGB(255, 25, 40) or baseCol

                    data.titleLbl.Text = (isDangerClose and "⚠ " or "") .. tostring(data.label or model.Name)
                    data.titleLbl.TextColor3 = dynCol
                    data.distLbl.Text = "[" .. tostring(dist) .. "m]"
                    data.distLbl.TextColor3 = isDangerClose and Color3.fromRGB(255, 190, 190) or Color3.fromRGB(235, 235, 245)

                    if data.highlight then
                        data.highlight.Enabled = (V.MonsterGlow ~= false)
                        data.highlight.FillColor = dynCol
                    end

                    local screenPos, onScreen = cam:WorldToViewportPoint(root.Position)
                    if onScreen and screenPos.Z > 0 and V.MonsterBox ~= false then
                        local cf, sz = nil, Vector3.new(4, 6, 3)
                        pcall(function() cf, sz = model:GetBoundingBox() end)
                        local halfH = math.clamp((sz and sz.Y or 6) * 0.5, 2.2, 8)
                        local topPt = cam:WorldToViewportPoint((cf and cf.Position or root.Position) + Vector3.new(0, halfH, 0))
                        local botPt = cam:WorldToViewportPoint((cf and cf.Position or root.Position) - Vector3.new(0, halfH, 0))
                        local boxH = math.clamp(math.abs(botPt.Y - topPt.Y), 18, vp.Y * 0.85)
                        local boxW = math.clamp(boxH * 0.62, 14, vp.X * 0.65)

                        data.box.Size = UDim2.new(0, boxW, 0, boxH)
                        data.box.Position = UDim2.new(0, screenPos.X - boxW * 0.5, 0, screenPos.Y - boxH * 0.5)
                        data.box.BackgroundColor3 = dynCol
                        data.boxStroke.Color = dynCol
                        data.box.Visible = true

                        local originVec = Vector2.new(vp.X * 0.5, vp.Y - 6)
                        local destVec = Vector2.new(screenPos.X, screenPos.Y + boxH * 0.5)
                        local delta = destVec - originVec
                        local length = delta.Magnitude
                        data.tracer.Size = UDim2.new(0, length, 0, 1.8)
                        data.tracer.Position = UDim2.new(0, (originVec.X + destVec.X) * 0.5, 0, (originVec.Y + destVec.Y) * 0.5)
                        data.tracer.Rotation = math.deg(math.atan2(delta.Y, delta.X))
                        data.tracer.BackgroundColor3 = dynCol
                        data.tracer.Visible = true
                    else
                        data.box.Visible = false
                        data.tracer.Visible = false
                    end
                end
            end

            if V.MonsterAlert ~= false and closestMonsterName and closestMonsterDist <= 55 then
                MonsterBanner.Visible = true
                MonsterBannerText.Text = "⚠ ATTENTION : " .. tostring(closestMonsterName):upper() .. " À " .. tostring(closestMonsterDist) .. "m !"
                MonsterBannerStroke.Color = (closestMonsterDist <= 25) and Color3.fromRGB(255, 20, 35) or Color3.fromRGB(255, 130, 50)
            else
                MonsterBanner.Visible = false
            end
        end)
        addConnection(monsterRenderConn)

        if foundCount > 0 then
            notify("Visuel", "View Monster ACTIVÉ (" .. tostring(foundCount) .. " entité détectée)", Color3.fromRGB(80, 200, 120))
        else
            notify("Visuel", "View Monster ACTIVÉ (Scan continu de Jolly...)", Color3.fromRGB(80, 200, 120))
        end
    else
        notify("Visuel", "View Monster DÉSACTIVÉ", Color3.fromRGB(255, 90, 90))
    end
end
_G.toggleViewMonster = toggleViewMonster

-- ==============================================================
-- [ESP CLÉS & PORTES (BONUS VISUEL NUIT DE JOLLY)]
-- ==============================================================
local KeyDoorESPGui = Instance.new("ScreenGui")
KeyDoorESPGui.Name = "PearlKeyDoorESP"
KeyDoorESPGui.ResetOnSpawn = false
KeyDoorESPGui.DisplayOrder = 104
KeyDoorESPGui.IgnoreGuiInset = true
KeyDoorESPGui.Enabled = false
KeyDoorESPGui.Parent = parentTarget

local keyDoorTask = nil

local function cleanupKeyDoorESP()
    V.KeyDoorESP = false
    if keyDoorTask then task.cancel(keyDoorTask) keyDoorTask = nil end
    if KeyDoorESPGui then
        KeyDoorESPGui.Enabled = false
        KeyDoorESPGui:ClearAllChildren()
    end
end
_G.cleanupKeyDoorESP = cleanupKeyDoorESP

function toggleKeyDoorESP(enabled)
    local nextState = (enabled ~= nil) and (enabled == true) or (not V.KeyDoorESP)
    V.KeyDoorESP = nextState
    if not nextState then
        cleanupKeyDoorESP()
        notify("Visuel", "ESP Clés & Portes DÉSACTIVÉ", Color3.fromRGB(255, 90, 90))
        return
    end

    KeyDoorESPGui.Enabled = true
    keyDoorTask = task.spawn(function()
        while V.KeyDoorESP do
            pcall(function()
                KeyDoorESPGui:ClearAllChildren()
                local myHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                local refPos = (myHrp and myHrp.Position) or (workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position) or Vector3.zero

                if _G.scanJollyKeysAndDoors then
                    local keys, doors = _G.scanJollyKeysAndDoors()
                    for idx, kInfo in ipairs(keys) do
                        if kInfo.part and kInfo.part.Parent then
                            local d = math.floor((kInfo.part.Position - refPos).Magnitude)
                            local bb = Instance.new("BillboardGui")
                            bb.Name = "KeyTag_" .. idx
                            bb.Size = UDim2.new(0, 150, 0, 28)
                            bb.StudsOffset = Vector3.new(0, 1.8, 0)
                            bb.AlwaysOnTop = true
                            bb.Adornee = kInfo.part
                            bb.Parent = KeyDoorESPGui

                            local lbl = Instance.new("TextLabel")
                            lbl.Size = UDim2.new(1, 0, 1, 0)
                            lbl.BackgroundTransparency = 1
                            lbl.Font = Enum.Font.GothamBold
                            lbl.TextSize = 11
                            lbl.TextColor3 = Color3.fromRGB(255, 215, 55)
                            lbl.TextStrokeTransparency = 0.2
                            lbl.Text = "[CLÉ] " .. tostring(kInfo.name) .. " (" .. d .. "m)"
                            lbl.Parent = bb

                            local hl = Instance.new("Highlight")
                            hl.Adornee = kInfo.inst or kInfo.part
                            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                            hl.FillColor = Color3.fromRGB(255, 210, 40)
                            hl.OutlineColor = Color3.fromRGB(255, 255, 200)
                            hl.FillTransparency = 0.35
                            hl.Parent = KeyDoorESPGui
                        end
                    end

                    for idx, dInfo in ipairs(doors) do
                        if idx <= 8 and dInfo.part and dInfo.part.Parent then
                            local d = math.floor((dInfo.part.Position - refPos).Magnitude)
                            local bb = Instance.new("BillboardGui")
                            bb.Name = "DoorTag_" .. idx
                            bb.Size = UDim2.new(0, 165, 0, 28)
                            bb.StudsOffset = Vector3.new(0, 2.2, 0)
                            bb.AlwaysOnTop = true
                            bb.Adornee = dInfo.part
                            bb.Parent = KeyDoorESPGui

                            local lbl = Instance.new("TextLabel")
                            lbl.Size = UDim2.new(1, 0, 1, 0)
                            lbl.BackgroundTransparency = 1
                            lbl.Font = Enum.Font.GothamBold
                            lbl.TextSize = 11
                            lbl.TextColor3 = Color3.fromRGB(65, 225, 255)
                            lbl.TextStrokeTransparency = 0.2
                            lbl.Text = "[PORTE] " .. tostring(dInfo.name) .. " (" .. d .. "m)"
                            lbl.Parent = bb
                        end
                    end
                end
            end)
            task.wait(1.2)
        end
    end)
    notify("Visuel", "ESP Clés & Portes ACTIVÉ", Color3.fromRGB(80, 200, 120))
end
_G.toggleKeyDoorESP = toggleKeyDoorESP

createLabel("MONSTER ESP (NUIT DE JOLLY)", VisuelContent)
_, SetViewMonsterToggle, ToggleViewMonster = createToggle("View Monster (ESP Jolly / Monstre)", false, function(enabled)
    toggleViewMonster(enabled)
end, VisuelContent, "ViewMonster")

createToggle("Box 2D & Tracer sur le Monstre", true, function(enabled)
    V.MonsterBox = enabled
end, VisuelContent, "MonsterBox")

createToggle("Glow Monstre à Travers les Murs", true, function(enabled)
    V.MonsterGlow = enabled
end, VisuelContent, "MonsterGlow")

createToggle("Alerte Proximité Monstre (< 55m)", true, function(enabled)
    V.MonsterAlert = enabled
    if not enabled and MonsterBanner then MonsterBanner.Visible = false end
end, VisuelContent, "MonsterAlert")

createToggle("ESP Clés & Portes (Objets Map)", false, function(enabled)
    toggleKeyDoorESP(enabled)
end, VisuelContent, "KeyDoorESP")

createLabel("ESP OPTIONS", VisuelContent)
_, SetESPToggle, ToggleESP = createToggle("Enable ESP", false, function(enabled)
    V.ESP = enabled
    if ESPGui then ESPGui.Enabled = enabled end
    refreshESP()
end, VisuelContent,"ESP")
createToggle("Team Check (Masquer Alliés)", false, function(enabled)
    V.ESPTeamCheck = enabled
    refreshESP()
end, VisuelContent, "ESPTeamCheck")
createToggle("Box", false, function(enabled) V.ESPBox = enabled end, VisuelContent,"ESPBox")
createToggle("Corner Box", false, function(enabled) V.ESPCornerBox = enabled end, VisuelContent, "ESPCornerBox")
createToggle("Glow ESP", false, function(enabled) V.ESPGlow = enabled end, VisuelContent,"ESPGlow")
createToggle("Filled Box", false, function(enabled) V.ESPFilled = enabled end, VisuelContent,"ESPFilled")
createToggle("Name", false, function(enabled) V.ESPName = enabled end, VisuelContent,"ESPName")
-- [SPECTATOR LIST : MINI-FENETRE FLOTTANTE QUI AFFICHE QUI ME SPECTATE]
do
    local specGui = nil
    local specListFrame = nil
    local specContainer = nil
    local specCountLbl = nil
    local specItems = {}
    local specConn = nil

    local function createSpectatorWindow()
        if specGui and specGui.Parent then return end
        specGui = Instance.new("ScreenGui")
        specGui.Name = "PearlSpectatorListGui"
        specGui.ResetOnSpawn = false
        specGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

        pcall(function()
            if syn and syn.protect_gui then syn.protect_gui(specGui) end
        end)
        specGui.Parent = CoreGui or LocalPlayer:WaitForChild("PlayerGui")

        local win = Instance.new("Frame")
        win.Name = "SpecWindow"
        win.Size = UDim2.new(0, 210, 0, 140)
        win.Position = UDim2.new(0.02, 0, 0.42, 0)
        win.BackgroundColor3 = Color3.fromRGB(16, 16, 24)
        win.BorderSizePixel = 0
        win.Active = true
        win.Draggable = true
        win.Parent = specGui
        makeCorner(win, 8)
        makeStroke(win, Color3.fromRGB(48, 42, 70), 1.2)

        local header = Instance.new("Frame")
        header.Name = "Header"
        header.Size = UDim2.new(1, 0, 0, 28)
        header.BackgroundColor3 = Color3.fromRGB(22, 20, 32)
        header.BorderSizePixel = 0
        header.Parent = win
        makeCorner(header, 8)

        local hTitle = Instance.new("TextLabel")
        hTitle.Size = UDim2.new(0.65, 0, 1, 0)
        hTitle.Position = UDim2.new(0, 10, 0, 0)
        hTitle.BackgroundTransparency = 1
        hTitle.Text = "SPECTATEURS"
        hTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
        hTitle.Font = Enum.Font.GothamBold
        hTitle.TextSize = 11
        hTitle.TextXAlignment = Enum.TextXAlignment.Left
        hTitle.Parent = header

        specCountLbl = Instance.new("TextLabel")
        specCountLbl.Size = UDim2.new(0, 32, 0, 18)
        specCountLbl.Position = UDim2.new(1, -40, 0.5, -9)
        specCountLbl.BackgroundColor3 = Color3.fromRGB(34, 26, 52)
        specCountLbl.Text = "0"
        specCountLbl.TextColor3 = Color3.fromRGB(180, 145, 255)
        specCountLbl.Font = Enum.Font.GothamBold
        specCountLbl.TextSize = 10
        specCountLbl.Parent = header
        makeCorner(specCountLbl, 9)
        makeStroke(specCountLbl, Color3.fromRGB(80, 60, 130), 1)

        specContainer = Instance.new("ScrollingFrame")
        specContainer.Name = "Container"
        specContainer.Size = UDim2.new(1, -12, 1, -36)
        specContainer.Position = UDim2.new(0, 6, 0, 32)
        specContainer.BackgroundTransparency = 1
        specContainer.BorderSizePixel = 0
        specContainer.ScrollBarThickness = 2
        specContainer.ScrollBarImageColor3 = Color3.fromRGB(140, 75, 255)
        specContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
        specContainer.AutomaticCanvasSize = Enum.AutomaticSize.Y
        specContainer.Parent = win

        local pad = Instance.new("UIPadding")
        pad.PaddingLeft = UDim.new(0, 2)
        pad.PaddingRight = UDim.new(0, 4)
        pad.PaddingTop = UDim.new(0, 2)
        pad.PaddingBottom = UDim.new(0, 4)
        pad.Parent = specContainer

        local layout = Instance.new("UIListLayout")
        layout.Padding = UDim.new(0, 4)
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Parent = specContainer

        specListFrame = win
    end

    local function destroySpectatorWindow()
        if specConn then specConn:Disconnect(); specConn = nil end
        if specGui then specGui:Destroy(); specGui = nil end
        specListFrame = nil
        specContainer = nil
        specCountLbl = nil
        specItems = {}
    end
    _G.destroySpectatorWindow = destroySpectatorWindow

    local lastSpecCheck = 0
    local function updateSpectators()
        if not V.SpectatorList or not specContainer then return end
        local now = tick()
        if now - lastSpecCheck < 0.25 then return end
        lastSpecCheck = now

        local myChar = LocalPlayer.Character
        local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
        if not myHrp then return end

        local currentSpectators = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then
                local isSpectatingMe = false

                -- 1. Attributs specifiques Roblox ou jeux (MM2, Arsenal, Axion, Da Hood, etc.)
                pcall(function()
                    local spectatingAttr = p:GetAttribute("Spectating") or p:GetAttribute("SpectateTarget") or p:GetAttribute("Target") or p:GetAttribute("Watching")
                    if spectatingAttr and (tostring(spectatingAttr) == LocalPlayer.Name or tostring(spectatingAttr) == tostring(LocalPlayer.UserId)) then
                        isSpectatingMe = true
                    end
                end)

                -- 2. ValueObjects (ObjectValue, StringValue) dans le Player ou PlayerGui
                if not isSpectatingMe then
                    pcall(function()
                        local specVal = p:FindFirstChild("Spectating") or p:FindFirstChild("Spectate") or p:FindFirstChild("SpectateTarget") or p:FindFirstChild("CameraSubject")
                        if specVal then
                            if specVal:IsA("ObjectValue") and (specVal.Value == LocalPlayer or specVal.Value == myChar) then
                                isSpectatingMe = true
                            elseif specVal:IsA("StringValue") and (specVal.Value == LocalPlayer.Name) then
                                isSpectatingMe = true
                            end
                        end
                    end)
                end

                -- 3. Joueur mort ou sans corps dont la camera cible le joueur local
                if not isSpectatingMe then
                    pcall(function()
                        local tChar = p.Character
                        local tHum = tChar and tChar:FindFirstChildOfClass("Humanoid")
                        local isDead = (not tChar) or (not tHum) or (tHum.Health <= 0)
                        if isDead then
                            local cam = workspace.CurrentCamera
                            if cam and cam.CameraSubject and (cam.CameraSubject == myChar or cam.CameraSubject == myHrp) then
                                isSpectatingMe = true
                            end
                        end
                    end)
                end

                -- 4. Spectate mutuel enregistre dans V.Spectators
                if not isSpectatingMe and V._ActiveSpectators and V._ActiveSpectators[p] then
                    isSpectatingMe = true
                end

                if isSpectatingMe then
                    table.insert(currentSpectators, p)
                end
            end
        end

        specCountLbl.Text = tostring(#currentSpectators)

        -- Nettoyage des anciennes lignes
        for _, item in pairs(specContainer:GetChildren()) do
            if item:IsA("Frame") or item:IsA("TextLabel") then
                item:Destroy()
            end
        end

        if #currentSpectators == 0 then
            local noneLbl = Instance.new("TextLabel")
            noneLbl.Size = UDim2.new(1, 0, 0, 30)
            noneLbl.BackgroundTransparency = 1
            noneLbl.Text = "Aucun spectateur"
            noneLbl.TextColor3 = Color3.fromRGB(130, 130, 150)
            noneLbl.Font = Enum.Font.GothamMedium
            noneLbl.TextSize = 10
            noneLbl.Parent = specContainer
        else
            for _, p in ipairs(currentSpectators) do
                local row = Instance.new("Frame")
                row.Size = UDim2.new(1, 0, 0, 30)
                row.BackgroundColor3 = Color3.fromRGB(22, 22, 32)
                row.BorderSizePixel = 0
                row.Parent = specContainer
                makeCorner(row, 6)
                makeStroke(row, Color3.fromRGB(44, 44, 60), 1)

                local av = Instance.new("ImageLabel")
                av.Size = UDim2.new(0, 22, 0, 22)
                av.Position = UDim2.new(0, 4, 0.5, -11)
                av.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
                av.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(p.UserId) .. "&w=100&h=100"
                av.BorderSizePixel = 0
                av.Parent = row
                makeCorner(av, 11)

                local nLbl = Instance.new("TextLabel")
                nLbl.Size = UDim2.new(1, -34, 1, 0)
                nLbl.Position = UDim2.new(0, 30, 0, 0)
                nLbl.BackgroundTransparency = 1
                nLbl.Text = p.DisplayName .. " (@" .. p.Name .. ")"
                nLbl.TextColor3 = Color3.fromRGB(240, 240, 250)
                nLbl.Font = Enum.Font.GothamBold
                nLbl.TextSize = 10
                nLbl.TextXAlignment = Enum.TextXAlignment.Left
                nLbl.TextTruncate = Enum.TextTruncate.AtEnd
                nLbl.Parent = row
            end
        end
    end

    createToggle("Spectator List (Qui me regarde)", false, function(enabled)
        V.SpectatorList = enabled
        if enabled then
            createSpectatorWindow()
            if not specConn then
                specConn = RunService.RenderStepped:Connect(updateSpectators)
            end
            notify("ESP", "Spectator List AFFICHÉE", Color3.fromRGB(80, 200, 120))
        else
            destroySpectatorWindow()
            notify("ESP", "Spectator List MASQUÉE", Color3.fromRGB(255, 90, 90))
        end
    end, VisuelContent, "SpectatorList")
end

createToggle("Distance", false, function(enabled) V.ESPDist = enabled end, VisuelContent,"ESPDist")
createToggle("Tracers ESP", false, function(enabled) V.ESPTracer = enabled end, VisuelContent,"ESPTracer")
createToggle("Skeleton ESP", false, function(enabled) V.ESPSkeleton = enabled end, VisuelContent,"ESPSkeleton")
createSlider("Épaisseur Skeleton (Thickness)", 1, 10, 2, function(val)
    V.ESPSkeletonThickness = val
    if VP and VP.HeadDotStroke then
        VP.HeadDotStroke.Thickness = val
    end
end, VisuelContent, "ESPSkeletonThickness")
createToggle("Health Bar ESP", false, function(enabled) V.ESPHealth = enabled end, VisuelContent,"ESPHealth")
createToggle("Afficher PV", false, function(enabled)
    V.ESPPV = enabled
    HealthPV_Enabled = enabled
    if HealthPVTrack and HealthPVThumb then
        AnimateToggle(HealthPVTrack, HealthPVThumb, enabled)
    end
end, VisuelContent, "ESPPV")
createToggle("Weapon / Held Item ESP", false, function(enabled) V.ESPWeapon = enabled end, VisuelContent,"ESPWeapon")
createToggle("NPCs ESP (Entités / PNJ)", false, function(enabled)
    V.ESPNPC = enabled
    refreshESP()
end, VisuelContent, "ESPNPC")

createToggle("X-Ray (Vision murs optimisée)", false, function(enabled)
    toggleXRay(enabled)
end, VisuelContent, "XRay")
createToggle("Garder le Sol Solide (Anti-Vertige)", true, function(enabled)
    V.XRayKeepFloor = enabled
    if V.XRay and updateXRay then updateXRay() end
end, VisuelContent, "XRayKeepFloor")
createToggle("Masquer Textures Flottantes (Clean)", true, function(enabled)
    V.XRayHideDecals = enabled
    if V.XRay and updateXRay then updateXRay() end
end, VisuelContent, "XRayHideDecals")

local xrayStyles = {"Murs Propres", "Verre Lisse", "ForceField", "Total X-Ray"}
local styleCard, styleBtn
styleCard, styleBtn = createButton("Style Visuel X-Ray", function()
    local cur = V.XRayStyle or "Murs Propres"
    local idx = 1
    for i, s in ipairs(xrayStyles) do
        if s == cur then idx = i break end
    end
    idx = (idx % #xrayStyles) + 1
    local nextStyle = xrayStyles[idx]
    V.XRayStyle = nextStyle
    if styleBtn then styleBtn.Text = nextStyle end
    if V.XRay and updateXRay then updateXRay() end
    notify("X-Ray", "Style : " .. nextStyle, Color3.fromRGB(130, 100, 255))
end, VisuelContent, V.XRayStyle or "Murs Propres")
if styleBtn then
    styleBtn.Size = UDim2.new(0, 95, 0, 24)
    styleBtn.Position = UDim2.new(1, -105, 0.5, -12)
end

ConfigRegistry["XRayStyle"] = function(val)
    if val and table.find(xrayStyles, val) then
        V.XRayStyle = val
        if styleBtn then styleBtn.Text = val end
        if V.XRay and updateXRay then updateXRay() end
    end
end

createSlider("X-Ray Transparence", 10, 95, 65, function(val)
    V.XRayTransparency = val
    if V.XRay and updateXRay then updateXRay() end
end, VisuelContent, "XRayTransparency")

droppedItemsFolder = nil
function toggleDroppedItemsESP(enabled)
    V.ESPDropped = enabled
    if droppedItemsFolder then
        droppedItemsFolder:Destroy()
        droppedItemsFolder = nil
    end
    if enabled then
        droppedItemsFolder = Instance.new("Folder")
        droppedItemsFolder.Name ="PearlDroppedItemsESP"
        droppedItemsFolder.Parent = ESPGui

        task.spawn(function()
            while V.ESPDropped do
                task.wait(1.5)
                if not droppedItemsFolder then break end
                droppedItemsFolder:ClearAllChildren()
                for _, obj in pairs(workspace:GetChildren()) do
                    if obj:IsA("Tool") or (obj:IsA("Part") and obj.Name:lower():find("item")) then
                        local handle = obj:FindFirstChild("Handle") or obj
                        if handle and handle:IsA("BasePart") then
                            local billboard = Instance.new("BillboardGui")
                            billboard.Size = UDim2.new(0, 100, 0, 20)
                            billboard.AlwaysOnTop = true
                            billboard.Adornee = handle
                            billboard.Parent = droppedItemsFolder
                            
                            local label = Instance.new("TextLabel")
                            label.Size = UDim2.new(1, 0, 1, 0)
                            label.BackgroundTransparency = 1
                            label.Text ="".. obj.Name
                            label.TextColor3 = Color3.fromRGB(255, 215, 0)
                            label.TextSize = 11
                            label.Font = Enum.Font.GothamBold
                            label.Parent = billboard
                        end
                    end
                end
            end
        end)
    end
end
createToggle("Dropped Items ESP", false, function(enabled) toggleDroppedItemsESP(enabled) end, VisuelContent,"ESPDropped")

do
    local RadarGui = nil
    local RadarFrame = nil
    local radarBlipPool = {}
    local radarConn = nil
    local radarEnemyBadge = nil
    local radarRangeLbl = nil
    local radarCompassLabels = {}

    local function getOrCreateBlip(idx)
        if radarBlipPool[idx] then return radarBlipPool[idx] end

        local blipContainer = Instance.new("Frame")
        blipContainer.Name = "Blip_" .. idx
        blipContainer.Size = UDim2.new(0, 16, 0, 16)
        blipContainer.AnchorPoint = Vector2.new(0.5, 0.5)
        blipContainer.BackgroundTransparency = 1
        blipContainer.BorderSizePixel = 0
        blipContainer.ZIndex = 15
        blipContainer.Visible = false
        blipContainer.Parent = RadarFrame

        -- Halo externe doux
        local glow = Instance.new("Frame")
        glow.Name = "Glow"
        glow.Size = UDim2.new(0, 12, 0, 12)
        glow.AnchorPoint = Vector2.new(0.5, 0.5)
        glow.Position = UDim2.new(0.5, 0, 0.5, 0)
        glow.BackgroundColor3 = Color3.fromRGB(255, 55, 75)
        glow.BackgroundTransparency = 0.72
        glow.BorderSizePixel = 0
        glow.ZIndex = 15
        glow.Parent = blipContainer
        makeCorner(glow, 6)

        -- Point central (Core)
        local dot = Instance.new("Frame")
        dot.Name = "Dot"
        dot.Size = UDim2.new(0, 6, 0, 6)
        dot.AnchorPoint = Vector2.new(0.5, 0.5)
        dot.Position = UDim2.new(0.5, 0, 0.5, 0)
        dot.BorderSizePixel = 0
        dot.BackgroundColor3 = Color3.fromRGB(255, 55, 75)
        dot.ZIndex = 17
        dot.Parent = blipContainer
        makeCorner(dot, 3)
        local dotStroke = makeStroke(dot, Color3.fromRGB(255, 255, 255), 1)

        -- Aiguille de direction (orbitant autour du point par trigonométrie)
        local dirLine = Instance.new("Frame")
        dirLine.Name = "DirLine"
        dirLine.Size = UDim2.new(0, 2, 0, 5)
        dirLine.AnchorPoint = Vector2.new(0.5, 0.5)
        dirLine.Position = UDim2.new(0.5, 0, 0.5, -5)
        dirLine.BorderSizePixel = 0
        dirLine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        dirLine.ZIndex = 16
        dirLine.Parent = blipContainer
        makeCorner(dirLine, 1)

        -- Indicateur d'élévation (▲ = Haut, ▼ = Bas)
        local elevLbl = Instance.new("TextLabel")
        elevLbl.Name = "ElevLbl"
        elevLbl.Size = UDim2.new(0, 12, 0, 8)
        elevLbl.AnchorPoint = Vector2.new(0.5, 0.5)
        elevLbl.Position = UDim2.new(0.5, 0, 0.5, -10)
        elevLbl.BackgroundTransparency = 1
        elevLbl.Font = Enum.Font.GothamBold
        elevLbl.TextSize = 7
        elevLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
        elevLbl.Text = ""
        elevLbl.ZIndex = 18
        elevLbl.Parent = blipContainer

        radarBlipPool[idx] = {
            container = blipContainer,
            glow = glow,
            dot = dot,
            dotStroke = dotStroke,
            dirLine = dirLine,
            elevLbl = elevLbl
        }
        return radarBlipPool[idx]
    end

    local function createRadar2D()
        if RadarGui then RadarGui:Destroy() end
        RadarGui = Instance.new("ScreenGui")
        RadarGui.Name = "PearlTacticalRadar"
        RadarGui.ResetOnSpawn = false
        RadarGui.DisplayOrder = 998
        RadarGui.Parent = getSafeGuiParent()

        local radarDiameter = V.RadarSize or 180
        local radius = radarDiameter / 2

        -- Header Pill Tactique (Compteur ennemis & Portée)
        local HeaderPill = Instance.new("Frame")
        HeaderPill.Name = "RadarHeader"
        HeaderPill.Size = UDim2.new(0, radarDiameter, 0, 24)
        HeaderPill.Position = UDim2.new(1, -(radarDiameter + 25), 0, 46)
        HeaderPill.BackgroundColor3 = Color3.fromRGB(13, 12, 20)
        HeaderPill.BackgroundTransparency = 0.12
        HeaderPill.BorderSizePixel = 0
        HeaderPill.Parent = RadarGui
        makeCorner(HeaderPill, 7)
        makeStroke(HeaderPill, Color3.fromRGB(58, 48, 88), 1)

        local pulseDot = Instance.new("Frame")
        pulseDot.Size = UDim2.new(0, 6, 0, 6)
        pulseDot.AnchorPoint = Vector2.new(0, 0.5)
        pulseDot.Position = UDim2.new(0, 8, 0.5, 0)
        pulseDot.BackgroundColor3 = Color3.fromRGB(155, 90, 255)
        pulseDot.BorderSizePixel = 0
        pulseDot.Parent = HeaderPill
        makeCorner(pulseDot, 3)

        local titleLbl = Instance.new("TextLabel")
        titleLbl.Size = UDim2.new(0, 58, 1, 0)
        titleLbl.Position = UDim2.new(0, 18, 0, 0)
        titleLbl.BackgroundTransparency = 1
        titleLbl.Text = "RADAR 2D"
        titleLbl.TextColor3 = Color3.fromRGB(245, 245, 255)
        titleLbl.Font = Enum.Font.GothamBold
        titleLbl.TextSize = 9
        titleLbl.TextXAlignment = Enum.TextXAlignment.Left
        titleLbl.Parent = HeaderPill

        radarRangeLbl = Instance.new("TextLabel")
        radarRangeLbl.Size = UDim2.new(0, 34, 1, 0)
        radarRangeLbl.AnchorPoint = Vector2.new(0.5, 0)
        radarRangeLbl.Position = UDim2.new(0.46, 0, 0, 0)
        radarRangeLbl.BackgroundTransparency = 1
        radarRangeLbl.Text = tostring(V.RadarRange or 200) .. "m"
        radarRangeLbl.TextColor3 = Color3.fromRGB(165, 155, 195)
        radarRangeLbl.Font = Enum.Font.GothamMedium
        radarRangeLbl.TextSize = 9
        radarRangeLbl.Parent = HeaderPill

        radarEnemyBadge = Instance.new("TextLabel")
        radarEnemyBadge.Size = UDim2.new(0, 68, 0, 16)
        radarEnemyBadge.AnchorPoint = Vector2.new(1, 0.5)
        radarEnemyBadge.Position = UDim2.new(1, -5, 0.5, 0)
        radarEnemyBadge.BackgroundColor3 = Color3.fromRGB(22, 28, 24)
        radarEnemyBadge.Text = "0 ENNEMI"
        radarEnemyBadge.TextColor3 = Color3.fromRGB(80, 225, 125)
        radarEnemyBadge.Font = Enum.Font.GothamBold
        radarEnemyBadge.TextSize = 8
        radarEnemyBadge.Parent = HeaderPill
        makeCorner(radarEnemyBadge, 4)
        makeStroke(radarEnemyBadge, Color3.fromRGB(52, 44, 76), 1)

        -- Radar Circle Frame (Draggable & Super Clean)
        local Container = Instance.new("Frame")
        Container.Name = "RadarContainer"
        Container.Size = UDim2.new(0, radarDiameter, 0, radarDiameter)
        Container.Position = UDim2.new(1, -(radarDiameter + 25), 0, 75)
        Container.BackgroundColor3 = Color3.fromRGB(11, 10, 18)
        Container.BackgroundTransparency = 0.14
        Container.BorderSizePixel = 0
        Container.Active = true
        Container.Draggable = true
        Container.ClipsDescendants = true
        Container.Parent = RadarGui
        makeCorner(Container, radius)
        makeStroke(Container, Color3.fromRGB(140, 82, 255), 1.6)

        -- Anneau de bordure interne subtil
        local innerRim = Instance.new("Frame")
        innerRim.Size = UDim2.new(1, -6, 1, -6)
        innerRim.AnchorPoint = Vector2.new(0.5, 0.5)
        innerRim.Position = UDim2.new(0.5, 0, 0.5, 0)
        innerRim.BackgroundTransparency = 1
        innerRim.Parent = Container
        makeCorner(innerRim, radius - 3)
        makeStroke(innerRim, Color3.fromRGB(36, 32, 54), 1)

        -- Synchronisation du déplacement du header avec le radar
        Container:GetPropertyChangedSignal("Position"):Connect(function()
            HeaderPill.Position = UDim2.new(Container.Position.X.Scale, Container.Position.X.Offset, Container.Position.Y.Scale, Container.Position.Y.Offset - 29)
        end)

        -- Cercles concentriques de distance (33% et 66%)
        local ring1 = Instance.new("Frame")
        ring1.Size = UDim2.new(0.33, 0, 0.33, 0)
        ring1.AnchorPoint = Vector2.new(0.5, 0.5)
        ring1.Position = UDim2.new(0.5, 0, 0.5, 0)
        ring1.BackgroundTransparency = 1
        ring1.Parent = Container
        makeCorner(ring1, math.floor(radius * 0.33))
        makeStroke(ring1, Color3.fromRGB(44, 38, 64), 1)

        local ring2 = Instance.new("Frame")
        ring2.Size = UDim2.new(0.66, 0, 0.66, 0)
        ring2.AnchorPoint = Vector2.new(0.5, 0.5)
        ring2.Position = UDim2.new(0.5, 0, 0.5, 0)
        ring2.BackgroundTransparency = 1
        ring2.Parent = Container
        makeCorner(ring2, math.floor(radius * 0.66))
        makeStroke(ring2, Color3.fromRGB(44, 38, 64), 1)

        -- Lignes de réticule ultra-fines
        local hLine = Instance.new("Frame")
        hLine.Size = UDim2.new(1, -12, 0, 1)
        hLine.AnchorPoint = Vector2.new(0.5, 0.5)
        hLine.Position = UDim2.new(0.5, 0, 0.5, 0)
        hLine.BackgroundColor3 = Color3.fromRGB(38, 34, 56)
        hLine.BorderSizePixel = 0
        hLine.Parent = Container

        local vLine = Instance.new("Frame")
        vLine.Size = UDim2.new(0, 1, 1, -12)
        vLine.AnchorPoint = Vector2.new(0.5, 0.5)
        vLine.Position = UDim2.new(0.5, 0, 0.5, 0)
        vLine.BackgroundColor3 = Color3.fromRGB(38, 34, 56)
        vLine.BorderSizePixel = 0
        vLine.Parent = Container


        -- Points cardinaux rotatifs (N, E, S, W) sur le pourtour
        radarCompassLabels = {}
        local cardinals = {
            { txt = "N", dir = Vector3.new(0, 0, -1), col = Color3.fromRGB(255, 80, 95) },
            { txt = "E", dir = Vector3.new(1, 0, 0),  col = Color3.fromRGB(150, 145, 180) },
            { txt = "S", dir = Vector3.new(0, 0, 1),  col = Color3.fromRGB(150, 145, 180) },
            { txt = "W", dir = Vector3.new(-1, 0, 0), col = Color3.fromRGB(150, 145, 180) }
        }
        for _, cInfo in ipairs(cardinals) do
            local cLbl = Instance.new("TextLabel")
            cLbl.Size = UDim2.new(0, 14, 0, 14)
            cLbl.AnchorPoint = Vector2.new(0.5, 0.5)
            cLbl.Position = UDim2.new(0.5, 0, 0.5, 0)
            cLbl.BackgroundTransparency = 1
            cLbl.Text = cInfo.txt
            cLbl.TextColor3 = cInfo.col
            cLbl.Font = Enum.Font.GothamBold
            cLbl.TextSize = 8
            cLbl.ZIndex = 12
            cLbl.Parent = Container
            table.insert(radarCompassLabels, { lbl = cLbl, dir = cInfo.dir })
        end

        -- Icône centrale (Position joueur local)
        local centerHalo = Instance.new("Frame")
        centerHalo.Size = UDim2.new(0, 14, 0, 14)
        centerHalo.AnchorPoint = Vector2.new(0.5, 0.5)
        centerHalo.Position = UDim2.new(0.5, 0, 0.5, 0)
        centerHalo.BackgroundColor3 = Color3.fromRGB(0, 225, 255)
        centerHalo.BackgroundTransparency = 0.78
        centerHalo.BorderSizePixel = 0
        centerHalo.ZIndex = 19
        centerHalo.Parent = Container
        makeCorner(centerHalo, 7)

        local centerOuter = Instance.new("Frame")
        centerOuter.Size = UDim2.new(0, 7, 0, 7)
        centerOuter.AnchorPoint = Vector2.new(0.5, 0.5)
        centerOuter.Position = UDim2.new(0.5, 0, 0.5, 0)
        centerOuter.BackgroundColor3 = Color3.fromRGB(0, 230, 255)
        centerOuter.BorderSizePixel = 0
        centerOuter.Rotation = 45
        centerOuter.ZIndex = 20
        centerOuter.Parent = Container
        makeCorner(centerOuter, 2)
        makeStroke(centerOuter, Color3.fromRGB(255, 255, 255), 1)

        RadarFrame = Container
    end

    local function cleanupRadar2D()
        if radarConn then pcall(function() radarConn:Disconnect() end) radarConn = nil end
        if RadarGui and RadarGui.Parent then pcall(function() RadarGui:Destroy() end) end
        RadarGui = nil
        RadarFrame = nil
        radarEnemyBadge = nil
        radarRangeLbl = nil
        radarCompassLabels = {}
        table.clear(radarBlipPool)
    end
    _G.cleanupRadar2D = cleanupRadar2D
    _G.toggleRadar2D = toggleRadar2D

    function toggleRadar2D(enabled)
        V.Radar2D = enabled
        cleanupRadar2D()
        if enabled then
            createRadar2D()
            radarConn = RunService.RenderStepped:Connect(function()
                if not V.Radar2D or not RadarFrame or not RadarFrame.Parent then return end
                local char = LocalPlayer.Character
                local myRoot = char and char:FindFirstChild("HumanoidRootPart")
                local cam = workspace.CurrentCamera or Camera
                if not myRoot or not cam then
                    for _, b in pairs(radarBlipPool) do b.container.Visible = false end
                    return
                end

                local maxRange = V.RadarRange or 200
                if radarRangeLbl then
                    radarRangeLbl.Text = tostring(maxRange) .. "m"
                end

                local radarDiameter = V.RadarSize or 180
                local halfRadius = (radarDiameter * 0.5) - 12
                local compassRadius = (radarDiameter * 0.5) - 10
                local blipIndex = 0
                local enemyCount = 0
                local camCFrame = cam.CFrame

                -- Rotation des 4 points cardinaux (N, E, S, W) sur le bord du cercle
                for _, cItem in ipairs(radarCompassLabels) do
                    local relDir = camCFrame:VectorToObjectSpace(cItem.dir)
                    local cAngle = math.atan2(relDir.X, -relDir.Z)
                    local cX = math.sin(cAngle) * compassRadius
                    local cY = -math.cos(cAngle) * compassRadius
                    cItem.lbl.Position = UDim2.new(0.5, cX, 0.5, cY)
                end

                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer and p.Character then
                        local eChar = p.Character
                        local eRoot = eChar:FindFirstChild("HumanoidRootPart")
                        local eHum = eChar:FindFirstChildOfClass("Humanoid")
                        if eRoot and eHum and eHum.Health > 0 then
                            -- Position relative centrée sur le joueur local, orientée selon l'angle caméra
                            local worldDiff = eRoot.Position - myRoot.Position
                            local camRel = camCFrame:VectorToObjectSpace(worldDiff)
                            local hDist = math.sqrt(camRel.X * camRel.X + camRel.Z * camRel.Z)
                            local relY = worldDiff.Y

                            local isTeam = isPlayerTeamMate and isPlayerTeamMate(p)
                            if not isTeam then
                                enemyCount = enemyCount + 1
                            end

                            if hDist <= maxRange * 1.4 then
                                blipIndex = blipIndex + 1
                                local item = getOrCreateBlip(blipIndex)

                                -- Coordonnées polaires centrées exactement sur (0.5, 0.5)
                                local angle = math.atan2(camRel.X, -camRel.Z)
                                local clampedDist = math.clamp(hDist / maxRange, 0, 1)
                                local rDist = clampedDist * halfRadius
                                local dx = math.sin(angle) * rDist
                                local dy = -math.cos(angle) * rDist

                                item.container.Position = UDim2.new(0.5, dx, 0.5, dy)

                                -- Aiguille de direction orbitant parfaitement autour du point (trigonométrie pure)
                                local eLookRel = camCFrame:VectorToObjectSpace(eRoot.CFrame.LookVector)
                                local lookRad = math.atan2(eLookRel.X, -eLookRel.Z)
                                local tipX = math.sin(lookRad) * 5
                                local tipY = -math.cos(lookRad) * 5
                                item.dirLine.Position = UDim2.new(0.5, tipX, 0.5, tipY)
                                item.dirLine.Rotation = math.deg(lookRad)

                                -- Indicateur d'élévation relative (▲ Plus haut / ▼ Plus bas)
                                if relY > 7 then
                                    item.elevLbl.Text = "▲"
                                    item.elevLbl.Position = UDim2.new(0.5, 0, 0.5, -10)
                                    item.elevLbl.TextColor3 = Color3.fromRGB(120, 210, 255)
                                    item.elevLbl.Visible = true
                                elseif relY < -7 then
                                    item.elevLbl.Text = "▼"
                                    item.elevLbl.Position = UDim2.new(0.5, 0, 0.5, 10)
                                    item.elevLbl.TextColor3 = Color3.fromRGB(255, 130, 130)
                                    item.elevLbl.Visible = true
                                else
                                    item.elevLbl.Visible = false
                                end

                                -- Couleurs tactiques
                                local isSel = (V.SelectedJoueurPlayer and V.SelectedJoueurPlayer == p)
                                local isVis = isPlayerVisible and isPlayerVisible(p)
                                local mainCol, strokeCol

                                if isSel then
                                    mainCol = Color3.fromRGB(255, 215, 0)
                                    strokeCol = Color3.fromRGB(255, 255, 255)
                                elseif isTeam then
                                    mainCol = Color3.fromRGB(50, 230, 120)
                                    strokeCol = Color3.fromRGB(165, 255, 195)
                                elseif isVis then
                                    mainCol = Color3.fromRGB(255, 45, 65)
                                    strokeCol = Color3.fromRGB(255, 175, 180)
                                else
                                    mainCol = Color3.fromRGB(175, 95, 255)
                                    strokeCol = Color3.fromRGB(225, 190, 255)
                                end

                                item.dot.BackgroundColor3 = mainCol
                                item.glow.BackgroundColor3 = mainCol
                                item.dotStroke.Color = strokeCol
                                item.dirLine.BackgroundColor3 = strokeCol

                                if hDist > maxRange then
                                    item.dot.BackgroundTransparency = 0.35
                                    item.glow.BackgroundTransparency = 0.88
                                    item.dirLine.BackgroundTransparency = 0.45
                                else
                                    item.dot.BackgroundTransparency = 0
                                    item.glow.BackgroundTransparency = 0.72
                                    item.dirLine.BackgroundTransparency = 0
                                end

                                item.container.Visible = true
                            end
                        end
                    end
                end

                for idx = blipIndex + 1, #radarBlipPool do
                    radarBlipPool[idx].container.Visible = false
                end

                if radarEnemyBadge then
                    if enemyCount > 0 then
                        radarEnemyBadge.Text = tostring(enemyCount) .. " ENNEMI" .. (enemyCount > 1 and "S" or "")
                        radarEnemyBadge.TextColor3 = Color3.fromRGB(255, 80, 95)
                        radarEnemyBadge.BackgroundColor3 = Color3.fromRGB(40, 16, 24)
                    else
                        radarEnemyBadge.Text = "0 ENNEMI"
                        radarEnemyBadge.TextColor3 = Color3.fromRGB(80, 225, 125)
                        radarEnemyBadge.BackgroundColor3 = Color3.fromRGB(18, 30, 24)
                    end
                end
            end)
            addConnection(radarConn)
            notify("ESP", "Radar 2D Tactique ACTIF", Color3.fromRGB(80, 200, 120))
        else
            cleanupRadar2D()
            notify("ESP", "Radar 2D DÉSACTIVÉ", Color3.fromRGB(255, 90, 90))
        end
    end
    local DangerGui = nil
    local DangerBanner = nil
    local DangerLabel = nil
    local dangerConn = nil

    local function createDangerHUD()
        if DangerGui then DangerGui:Destroy() end
        DangerGui = Instance.new("ScreenGui")
        DangerGui.Name = "PearlDangerWarning"
        DangerGui.ResetOnSpawn = false
        DangerGui.DisplayOrder = 999
        DangerGui.Parent = getSafeGuiParent()

        local Banner = Instance.new("Frame")
        Banner.Name = "DangerBanner"
        Banner.Size = UDim2.new(0, 310, 0, 34)
        Banner.Position = UDim2.new(0.5, -155, 0.16, 0)
        Banner.BackgroundColor3 = Color3.fromRGB(26, 12, 14)
        Banner.BackgroundTransparency = 0.2
        Banner.BorderSizePixel = 0
        Banner.Visible = false
        Banner.Parent = DangerGui
        makeCorner(Banner, 8)
        makeStroke(Banner, Color3.fromRGB(255, 60, 75), 1.5)

        local Label = Instance.new("TextLabel")
        Label.Size = UDim2.new(1, 0, 1, 0)
        Label.BackgroundTransparency = 1
        Label.Text = "ATTENTION : VISE PAR UN ENNEMI"
        Label.TextColor3 = Color3.fromRGB(255, 80, 90)
        Label.Font = Enum.Font.GothamBold
        Label.TextSize = 11.5
        Label.Parent = Banner

        DangerBanner = Banner
        DangerLabel = Label
    end

    function toggleDangerWarning(enabled)
        V.DangerWarning = enabled
        if dangerConn then dangerConn:Disconnect() dangerConn = nil end
        if enabled then
            createDangerHUD()
            dangerConn = RunService.RenderStepped:Connect(function()
                if not V.DangerWarning or not DangerBanner or not DangerBanner.Parent then return end
                local char = LocalPlayer.Character
                local myHead = char and (char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart"))
                if not myHead then
                    DangerBanner.Visible = false
                    return
                end

                local closestThreat = nil
                local closestDist = 250

                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer and p.Character then
                        local isTeam = isPlayerTeamMate and isPlayerTeamMate(p)
                        if not isTeam then
                            local eChar = p.Character
                            local eHead = eChar:FindFirstChild("Head") or eChar:FindFirstChild("HumanoidRootPart")
                            local eHum = eChar:FindFirstChildOfClass("Humanoid")
                            if eHead and eHum and eHum.Health > 0 then
                                local toMe = (myHead.Position - eHead.Position)
                                local dist = toMe.Magnitude
                                if dist < closestDist and dist > 2 then
                                    local dirToMe = toMe.Unit
                                    local look = eHead.CFrame.LookVector
                                    local dot = look:Dot(dirToMe)
                                    if dot > 0.93 then
                                        closestThreat = p
                                        closestDist = dist
                                    end
                                end
                            end
                        end
                    end
                end

                if closestThreat then
                    DangerBanner.Visible = true
                    DangerLabel.Text = "VISE PAR " .. closestThreat.DisplayName:upper() .. " (" .. math.floor(closestDist) .. " STUDS)"
                else
                    DangerBanner.Visible = false
                end
            end)
            addConnection(dangerConn)
            notify("ESP", "Alerte de Danger ACTIF", Color3.fromRGB(80, 200, 120))
        else
            if DangerGui then DangerGui:Destroy() DangerGui = nil end
            notify("ESP", "Alerte de Danger DESACTIVE", Color3.fromRGB(255, 90, 90))
        end
    end
end

createLabel("RADAR 2D & ALERTES TACTIQUES", VisuelContent)
createToggle("Radar 2D Tactique", false, function(enabled)
    toggleRadar2D(enabled)
end, VisuelContent, "Radar2D")
createSlider("Portée Radar (50m - 400m)", 50, 400, 200, function(val)
    V.RadarRange = val
    if radarRangeLbl then radarRangeLbl.Text = val .. "m" end
end, VisuelContent, "RadarRange")
createSlider("Taille Radar (140 - 240)", 140, 240, 180, function(val)
    V.RadarSize = val
    if V.Radar2D then
        toggleRadar2D(true)
    end
end, VisuelContent, "RadarSize")

createToggle("Alerte Danger (Vise par un Ennemi)", false, function(enabled)
    toggleDangerWarning(enabled)
end, VisuelContent, "DangerWarning")

arrowESPList = {}
ArrowGui = Instance.new("ScreenGui")
ArrowGui.Name = "PearlArrowGui"
ArrowGui.ResetOnSpawn = false
ArrowGui.DisplayOrder = 9999
ArrowGui.IgnoreGuiInset = true
ArrowGui.Enabled = true
ArrowGui.Parent = parentTarget

function cleanupArrowESP()
    for _, arrow in pairs(arrowESPList) do
        pcall(function() arrow:Destroy() end)
    end
    arrowESPList = {}
end
_G.cleanupArrowESP = cleanupArrowESP

function toggleArrowESP(enabled)
    V.ArrowESP = enabled
    if V.ArrowESPConn then V.ArrowESPConn:Disconnect() V.ArrowESPConn = nil end
    cleanupArrowESP()

    if enabled then
        V.ArrowESPConn = RunService.RenderStepped:Connect(function()
            if not V.ArrowESP then return end
            local myChar = LocalPlayer.Character
            local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
            if not myHrp then
                for _, a in pairs(arrowESPList) do a.Visible = false end
                return
            end

            local vp = Camera.ViewportSize
            local screenCenter = Vector2.new(vp.X / 2, vp.Y / 2)
            local radius = V.ArrowESPRadius or 180
            local curColor = V.ESPColor or Color3.fromRGB(255, 50, 75)

            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character then
                    local pHrp = player.Character:FindFirstChild("HumanoidRootPart")
                    local pHum = player.Character:FindFirstChildOfClass("Humanoid")
                    if pHrp and pHum and pHum.Health > 0 then
                        local screenPos, onScreen = Camera:WorldToViewportPoint(pHrp.Position)
                        local isOffScreen = (not onScreen) or (screenPos.Z < 0) or (screenPos.X < 25 or screenPos.X > vp.X - 25 or screenPos.Y < 25 or screenPos.Y > vp.Y - 25)

                        if isOffScreen then
                            local arrow = arrowESPList[player]
                            if not arrow then
                                arrow = Instance.new("ImageLabel")
                                arrow.Name = "ArrowESP_" .. player.Name
                                arrow.Size = UDim2.new(0, 26, 0, 26)
                                arrow.AnchorPoint = Vector2.new(0.5, 0.5)
                                arrow.BackgroundTransparency = 1
                                arrow.BorderSizePixel = 0
                                arrow.Image = "rbxassetid://7734020942"
                                arrow.ImageColor3 = curColor
                                arrow.ZIndex = 50
                                arrow.Parent = ArrowGui

                                arrowESPList[player] = arrow
                            end

                            arrow.ImageColor3 = curColor

                            local targetScreenPos
                            if screenPos.Z < 0 then
                                targetScreenPos = Vector2.new(vp.X - screenPos.X, vp.Y - screenPos.Y)
                            else
                                targetScreenPos = Vector2.new(screenPos.X, screenPos.Y)
                            end

                            local diff = targetScreenPos - screenCenter
                            local dir = diff.Magnitude > 0 and diff.Unit or Vector2.new(0, -1)
                            local rot = math.deg(math.atan2(dir.Y, dir.X)) + 90

                            arrow.Position = UDim2.new(0, screenCenter.X + (dir.X * radius), 0, screenCenter.Y + (dir.Y * radius))
                            arrow.Rotation = rot
                            arrow.Visible = true
                        else
                            if arrowESPList[player] then
                                arrowESPList[player].Visible = false
                            end
                        end
                    else
                        if arrowESPList[player] then
                            arrowESPList[player].Visible = false
                        end
                    end
                end
            end
        end)
        addConnection(V.ArrowESPConn)
        notify("ESP", "Arrow ESP (Fleches Off-Screen) ACTIVE", Color3.fromRGB(80, 200, 120))
    else
        notify("ESP", "Arrow ESP DESACTIVE", Color3.fromRGB(255, 90, 90))
    end
end
_G.toggleArrowESP = toggleArrowESP

createToggle("Arrow ESP (Fleches Ennemis)", false, function(enabled)
    toggleArrowESP(enabled)
end, VisuelContent, "ArrowESP")
createSlider("Distance Arrow ESP (Centre)", 50, 500, 180, function(val)
    V.ArrowESPRadius = val
end, VisuelContent, "ArrowESPRadius")

--------------------------------------------------------------------------------
-- SOUND SONAR (EXPANDING FOOTSTEP RINGS / VISUAL AUDIO)--------------------------------------------------------------------------------
-- SOUND SONAR (EXPANDING FOOTSTEP RINGS / VISUAL AUDIO)
--------------------------------------------------------------------------------
soundSonarConn = nil
sonarCooldowns = {}

function cleanupSoundSonar()
    if soundSonarConn then pcall(function() soundSonarConn:Disconnect() end) soundSonarConn = nil end
    sonarCooldowns = {}
end
_G.cleanupSoundSonar = cleanupSoundSonar

local function spawnSonarPulse(position, playerColor)
    local terrain = workspace.Terrain
    if not terrain then return end

    local ring = Instance.new("CylinderHandleAdornment")
    ring.Name = "SonarRing"
    ring.Height = 0.15
    ring.Radius = 1.8
    ring.InnerRadius = 1.3
    ring.Color3 = playerColor or V.ESPColor or Color3.fromRGB(100, 210, 255)
    ring.Transparency = 0.2
    ring.AlwaysOnTop = true
    ring.CFrame = CFrame.new(position) * CFrame.Angles(math.rad(90), 0, 0)
    ring.Adornee = terrain
    ring.Parent = terrain

    task.spawn(function()
        local duration = 0.75
        local steps = 24
        local dt = duration / steps
        for i = 1, steps do
            task.wait(dt)
            if not ring or not ring.Parent then break end
            local alpha = i / steps
            ring.Radius = 1.8 + (alpha * 12)
            ring.InnerRadius = math.max(0.5, ring.Radius - 0.7)
            ring.Transparency = 0.2 + (alpha * 0.8)
        end
        if ring and ring.Parent then
            ring:Destroy()
        end
    end)
end

function toggleSoundSonar(enabled)
    V.SoundSonar = enabled
    cleanupSoundSonar()

    if enabled then
        soundSonarConn = RunService.Heartbeat:Connect(function()
            if not V.SoundSonar then return end
            local myChar = LocalPlayer.Character
            local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
            if not myHrp then return end

            local now = tick()

            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character then
                    local pHrp = player.Character:FindFirstChild("HumanoidRootPart")
                    local pHum = player.Character:FindFirstChildOfClass("Humanoid")
                    if pHrp and pHum and pHum.Health > 0 then
                        local isTeammate = V.ESPTeamCheck and player.Team and LocalPlayer.Team and (player.Team == LocalPlayer.Team)
                        local dist = (pHrp.Position - myHrp.Position).Magnitude

                        local vel = pHrp.AssemblyLinearVelocity
                        local isMoving = (vel.Magnitude > 10) or (pHum.MoveDirection.Magnitude > 0.1)

                        if isMoving and dist <= 90 and not isTeammate then
                            local lastPulse = sonarCooldowns[player] or 0
                            if now - lastPulse >= 0.38 then
                                sonarCooldowns[player] = now
                                local footPos = pHrp.Position - Vector3.new(0, 2.5, 0)
                                spawnSonarPulse(footPos, V.ESPColor)
                            end
                        end
                    end
                end
            end
        end)
        addConnection(soundSonarConn)
        notify("ESP", "Sound Sonar (Footstep Rings) ACTIVÉ", Color3.fromRGB(80, 200, 120))
    else
        notify("ESP", "Sound Sonar DÉSACTIVÉ", Color3.fromRGB(255, 90, 90))
    end
end
_G.toggleSoundSonar = toggleSoundSonar

createToggle("Sound Sonar (Footstep Rings)", false, function(enabled)
    toggleSoundSonar(enabled)
end, VisuelContent, "SoundSonar")


tracerOriginsList = {"Bottom","Center","Mouse"}
currentOriginIdx = 1
tracerOriginFrame, tracerBtnObj, tracerOriginValue = createValueButton(VisuelContent, "Tracer Origin", V.ESPTracerOrigin, function()
    currentOriginIdx = (currentOriginIdx % #tracerOriginsList) + 1
    V.ESPTracerOrigin = tracerOriginsList[currentOriginIdx]
    notify("ESP","Origine des Tracers : ".. V.ESPTracerOrigin, Color3.fromRGB(80, 200, 120))
    return V.ESPTracerOrigin
end)

createLabel("COLOR PALETTE", VisuelContent)
do
    local PaletteFrame = Instance.new("Frame")
    PaletteFrame.Size = UDim2.new(1, 0, 0, 40)
    PaletteFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    PaletteFrame.BorderSizePixel = 0
    PaletteFrame.Parent = VisuelContent

    local PaletteCorner = Instance.new("UICorner")
    PaletteCorner.CornerRadius = UDim.new(0, 8)
    PaletteCorner.Parent = PaletteFrame

    local PaletteLayout = Instance.new("UIListLayout")
    PaletteLayout.FillDirection = Enum.FillDirection.Horizontal
    PaletteLayout.Padding = UDim.new(0, 6)
    PaletteLayout.Parent = PaletteFrame

    local PalettePadding = Instance.new("UIPadding")
    PalettePadding.PaddingLeft = UDim.new(0, 10)
    PalettePadding.PaddingTop = UDim.new(0, 7)
    PalettePadding.Parent = PaletteFrame

    local function createPaletteColor(color)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 26, 0, 26)
        btn.BackgroundColor3 = color
        btn.BorderSizePixel = 0
        btn.Text =""
        btn.Parent = PaletteFrame

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 4)
        corner.Parent = btn

        local stroke = Instance.new("UIStroke")
        stroke.Thickness = 1
        stroke.Color = Color3.fromRGB(80, 80, 90)
        stroke.Transparency = 0.6
        stroke.Parent = btn

        btn.MouseButton1Click:Connect(function()
            V.ESPColor = color
            notify("ESP","Color changed", color)
        end)
    end

    createPaletteColor(Color3.fromRGB(255, 60, 60))
    createPaletteColor(Color3.fromRGB(60, 120, 255))
    createPaletteColor(Color3.fromRGB(60, 255, 100))
    createPaletteColor(Color3.fromRGB(255, 255, 255))
    createPaletteColor(Color3.fromRGB(180, 60, 255))
    createPaletteColor(Color3.fromRGB(145, 120, 255))
    createPaletteColor(Color3.fromRGB(255, 180, 60))
end

initStep = "cablage 3xploit"
-- ==============================================================
-- [CATEGORIE 3XPLOIT : FULL BRIGHT, NO FOG & AUTO COMPLETE GAME]
-- ==============================================================
createLabel("VISION & MONDE", ExploitContent)

_, SetFullbrightToggle, ToggleFullbright = createToggle("Full Bright", false, function(enabled)
    toggleFullbright(enabled)
end, ExploitContent, "Fullbright")

_, SetNoFogToggle, ToggleNoFog = createToggle("No Fog", false, function(enabled)
    toggleNoFog(enabled)
end, ExploitContent, "NoFog")

-- ==============================================================
-- [AUTO COMPLETE GAME : TP CLÉS -> PORTE -> RETOUR SPAWN]
-- ==============================================================
createLabel("AUTO COMPLETE GAME (NUIT DE JOLLY)", ExploitContent)

V.AutoCompleteGame = false
V.CustomSpawnCF = nil
V.InitialRoundSpawnCF = nil

pcall(function()
    local c = LocalPlayer.Character
    local r = c and c:FindFirstChild("HumanoidRootPart")
    if r then
        V.InitialRoundSpawnCF = r.CFrame
    end
end)

addConnection(LocalPlayer.CharacterAdded:Connect(function(newChar)
    task.wait(0.6)
    pcall(function()
        local r = newChar:FindFirstChild("HumanoidRootPart")
        if r then
            V.InitialRoundSpawnCF = r.CFrame
        end
    end)
end))

local KEY_PATTERNS = {
    "key", "cle", "clé", "clef", "keycard", "passkey", "masterkey"
}

local EXCLUDE_FROM_KEYS = {
    "door", "porte", "lock", "serrure", "padlock", "cadenas", "gate", "grille",
    "keyhole", "slot", "locker", "casier", "closet", "wardrobe", "keyboard", "clavier", "monkey"
}

local DOOR_PATTERNS = {
    "exit", "sortie", "escape", "finaldoor", "maindoor", "lockeddoor",
    "door", "porte", "lock", "serrure", "padlock", "cadenas", "gate", "grille"
}

local EXCLUDE_FROM_DOORS = {
    "locker", "casier", "closet", "placard", "wardrobe", "armoire",
    "drawer", "tiroir", "cabinet", "fridge", "oven", "toilet", "stall"
}

local function isInsideAnyCharacter(inst)
    if not inst then return false end
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character and inst:IsDescendantOf(p.Character) then
            return true
        end
        local bp = p:FindFirstChild("Backpack")
        if bp and inst:IsDescendantOf(bp) then
            return true
        end
    end
    if monsterESPObjects then
        for m, _ in pairs(monsterESPObjects) do
            if m and inst:IsDescendantOf(m) then
                return true
            end
        end
    end
    return false
end

local function extractTargetPart(obj)
    if not obj then return nil end
    if obj:IsA("BasePart") then return obj end
    if obj:IsA("Attachment") and obj.Parent and obj.Parent:IsA("BasePart") then return obj.Parent end
    if obj:IsA("ProximityPrompt") or obj:IsA("ClickDetector") or obj:IsA("TouchTransmitter") then
        local p = obj.Parent
        if p and p:IsA("BasePart") then return p end
        if p and p:IsA("Attachment") and p.Parent and p.Parent:IsA("BasePart") then return p.Parent end
        local ancModel = obj:FindFirstAncestorOfClass("Model")
        if ancModel then
            return ancModel:FindFirstChild("Handle") or ancModel.PrimaryPart or ancModel:FindFirstChildWhichIsA("BasePart", true)
        end
    end
    if obj:IsA("Tool") or obj:IsA("Model") then
        return obj:FindFirstChild("Handle") or obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
    end
    return nil
end

local function matchesAny(text, patterns)
    if not text or text == "" then return false end
    local s = string.lower(tostring(text))
    for _, pat in ipairs(patterns) do
        if string.find(s, pat, 1, true) then
            return true
        end
    end
    return false
end

local function scanJollyKeysAndDoors()
    local keys = {}
    local doors = {}
    local seenKeyParts = {}
    local seenDoorParts = {}

    local myHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    local refPos = (myHrp and myHrp.Position) or Vector3.zero

    for _, obj in ipairs(workspace:GetDescendants()) do
        if not isInsideAnyCharacter(obj) then
            if obj:IsA("Tool") then
                local fullStr = obj.Name .. " " .. tostring(obj.ToolTip or "")
                if matchesAny(fullStr, KEY_PATTERNS) and not matchesAny(obj.Name, EXCLUDE_FROM_KEYS) then
                    local part = extractTargetPart(obj)
                    if part and not seenKeyParts[part] then
                        seenKeyParts[part] = true
                        table.insert(keys, {
                            inst = obj,
                            part = part,
                            name = obj.Name,
                            prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true),
                            click = obj:FindFirstChildWhichIsA("ClickDetector", true),
                            priority = 1,
                        })
                    end
                end
            elseif obj:IsA("ProximityPrompt") and obj.Enabled then
                local parentName = obj.Parent and obj.Parent.Name or ""
                local ancModel = obj:FindFirstAncestorOfClass("Model")
                local modelName = ancModel and ancModel.Name or ""
                local combined = table.concat({
                    obj.Name or "",
                    obj.ObjectText or "",
                    obj.ActionText or "",
                    parentName,
                    modelName
                }, " ")

                local part = extractTargetPart(obj)
                if part then
                    local isDoorLike = matchesAny(combined, DOOR_PATTERNS) and not matchesAny(combined, EXCLUDE_FROM_DOORS)
                    local isKeyLike = matchesAny(combined, KEY_PATTERNS) and not matchesAny(parentName .. " " .. modelName, EXCLUDE_FROM_KEYS)

                    local actionLower = string.lower((obj.ActionText or "") .. " " .. (obj.ObjectText or ""))
                    local isUnlockAction = string.find(actionLower, "unlock", 1, true)
                        or string.find(actionLower, "open", 1, true)
                        or string.find(actionLower, "ouvrir", 1, true)
                        or string.find(actionLower, "deverrou", 1, true)
                        or string.find(actionLower, "déverrou", 1, true)
                        or string.find(actionLower, "use key", 1, true)
                        or string.find(actionLower, "insert", 1, true)

                    if isKeyLike and not isDoorLike and not isUnlockAction then
                        if not seenKeyParts[part] then
                            seenKeyParts[part] = true
                            local dispName = (obj.ObjectText ~= "" and obj.ObjectText) or (modelName ~= "" and modelName) or parentName
                            table.insert(keys, {
                                inst = ancModel or obj.Parent,
                                part = part,
                                name = dispName,
                                prompt = obj,
                                click = (ancModel or obj.Parent):FindFirstChildWhichIsA("ClickDetector", true),
                                priority = 1,
                            })
                        end
                    elseif isDoorLike or isUnlockAction then
                        if not seenDoorParts[part] then
                            seenDoorParts[part] = true
                            local isExitPriority = matchesAny(combined, {"exit", "sortie", "escape", "final", "main", "lock", "serrure", "padlock", "cadenas", "key", "cle", "clé"})
                            local dispName = (obj.ObjectText ~= "" and obj.ObjectText) or (modelName ~= "" and modelName) or parentName
                            table.insert(doors, {
                                inst = ancModel or obj.Parent,
                                part = part,
                                name = dispName,
                                prompt = obj,
                                click = (ancModel or obj.Parent):FindFirstChildWhichIsA("ClickDetector", true),
                                priority = isExitPriority and 1 or 2,
                            })
                        end
                    end
                end
            elseif obj:IsA("ClickDetector") then
                local parentName = obj.Parent and obj.Parent.Name or ""
                local ancModel = obj:FindFirstAncestorOfClass("Model")
                local modelName = ancModel and ancModel.Name or ""
                local combined = parentName .. " " .. modelName
                local part = extractTargetPart(obj)
                if part then
                    if matchesAny(combined, KEY_PATTERNS) and not matchesAny(combined, EXCLUDE_FROM_KEYS) then
                        if not seenKeyParts[part] then
                            seenKeyParts[part] = true
                            table.insert(keys, {
                                inst = ancModel or obj.Parent,
                                part = part,
                                name = (modelName ~= "" and modelName) or parentName,
                                prompt = (ancModel or obj.Parent):FindFirstChildWhichIsA("ProximityPrompt", true),
                                click = obj,
                                priority = 2,
                            })
                        end
                    elseif matchesAny(combined, DOOR_PATTERNS) and not matchesAny(combined, EXCLUDE_FROM_DOORS) then
                        if not seenDoorParts[part] then
                            seenDoorParts[part] = true
                            local isExitPriority = matchesAny(combined, {"exit", "sortie", "escape", "final", "main", "lock", "serrure", "padlock"})
                            table.insert(doors, {
                                inst = ancModel or obj.Parent,
                                part = part,
                                name = (modelName ~= "" and modelName) or parentName,
                                prompt = (ancModel or obj.Parent):FindFirstChildWhichIsA("ProximityPrompt", true),
                                click = obj,
                                priority = isExitPriority and 1 or 2,
                            })
                        end
                    end
                end
            elseif (obj:IsA("Model") or obj:IsA("BasePart")) and matchesAny(obj.Name, KEY_PATTERNS) and not matchesAny(obj.Name, EXCLUDE_FROM_KEYS) then
                local part = extractTargetPart(obj)
                if part and not seenKeyParts[part] then
                    local hasTouch = part:FindFirstChildOfClass("TouchTransmitter") ~= nil
                    local pr = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
                    local cd = obj:FindFirstChildWhichIsA("ClickDetector", true)
                    if hasTouch or pr or cd or obj:IsA("Model") then
                        seenKeyParts[part] = true
                        table.insert(keys, {
                            inst = obj,
                            part = part,
                            name = obj.Name,
                            prompt = pr,
                            click = cd,
                            priority = (pr or cd or hasTouch) and 1 or 3,
                        })
                    end
                end
            end
        end
    end

    -- Also catch TouchInterest-only locked/exit doors that had no ProximityPrompt or ClickDetector
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("TouchTransmitter") and obj.Parent and obj.Parent:IsA("BasePart") and not isInsideAnyCharacter(obj) then
            local part = obj.Parent
            local ancModel = part:FindFirstAncestorOfClass("Model")
            local combined = part.Name .. " " .. (ancModel and ancModel.Name or "")
            if matchesAny(combined, {"exit", "sortie", "escape", "lock", "serrure", "padlock", "cadenas", "finaldoor", "maindoor", "keydoor", "porte"})
                and not matchesAny(combined, EXCLUDE_FROM_DOORS)
                and not seenDoorParts[part] then
                seenDoorParts[part] = true
                table.insert(doors, {
                    inst = ancModel or part,
                    part = part,
                    name = (ancModel and ancModel.Name) or part.Name,
                    prompt = (ancModel or part):FindFirstChildWhichIsA("ProximityPrompt", true),
                    click = (ancModel or part):FindFirstChildWhichIsA("ClickDetector", true),
                    priority = 1,
                })
            end
        end
    end

    table.sort(keys, function(a, b)
        if a.priority ~= b.priority then return a.priority < b.priority end
        return (a.part.Position - refPos).Magnitude < (b.part.Position - refPos).Magnitude
    end)

    table.sort(doors, function(a, b)
        if a.priority ~= b.priority then return a.priority < b.priority end
        return (a.part.Position - refPos).Magnitude < (b.part.Position - refPos).Magnitude
    end)

    return keys, doors
end
_G.scanJollyKeysAndDoors = scanJollyKeysAndDoors

local function getJollySpawnCFrame(referenceMapPos)
    if V.CustomSpawnCF then
        return V.CustomSpawnCF
    end

    local ref = referenceMapPos
        or (V.InitialRoundSpawnCF and V.InitialRoundSpawnCF.Position)
        or (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character.HumanoidRootPart.Position)
        or Vector3.zero

    local bestSpawnPart = nil
    local bestDist = math.huge

    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("SpawnLocation") then
            local d = (obj.Position - ref).Magnitude
            if d < bestDist then
                bestDist = d
                bestSpawnPart = obj
            end
        elseif obj:IsA("BasePart") then
            local n = string.lower(obj.Name)
            if n == "spawn" or n == "spawnpoint" or n == "playerspawn" or n == "roundspawn" or n == "startspawn" or n == "mapspawn" then
                local d = (obj.Position - ref).Magnitude
                if d < bestDist then
                    bestDist = d
                    bestSpawnPart = obj
                end
            end
        end
    end

    -- Prefer SpawnLocation if it is inside/near the active map (< 850 studs), otherwise use InitialRoundSpawnCF so we don't TP into an isolated pre-game lobby!
    if bestSpawnPart and bestDist <= 850 then
        return bestSpawnPart.CFrame + Vector3.new(0, 3.2, 0)
    end
    if V.InitialRoundSpawnCF then
        return V.InitialRoundSpawnCF + Vector3.new(0, 1.5, 0)
    end
    if bestSpawnPart then
        return bestSpawnPart.CFrame + Vector3.new(0, 3.2, 0)
    end
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    return hrp and hrp.CFrame or CFrame.new(0, 10, 0)
end

local function safeTeleportTo(targetCF)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return false end

    if V and V.GhostDesync and _G.ensureGhostDesyncRestored then
        pcall(_G.ensureGhostDesyncRestored)
    end
    pcall(function() LocalPlayer:RequestStreamAroundAsync(targetCF.Position, 2) end)
    hum.Sit = false
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    hrp.CFrame = targetCF
    return true
end

local function triggerAllInteractionsOn(targetInst, targetPart, promptOverride, clickOverride)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp then return end

    local hand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm") or hrp

    -- 1. TouchTransmitter / TouchInterest
    local partsToTouch = {}
    if targetPart and targetPart:IsA("BasePart") then table.insert(partsToTouch, targetPart) end
    if targetInst and targetInst:IsA("Model") or (targetInst and targetInst:IsA("Tool")) then
        for _, d in ipairs(targetInst:GetDescendants()) do
            if d:IsA("TouchTransmitter") and d.Parent and d.Parent:IsA("BasePart") then
                table.insert(partsToTouch, d.Parent)
            end
        end
    end

    for _, p in ipairs(partsToTouch) do
        pcall(function()
            if firetouchinterest then
                firetouchinterest(hrp, p, 0)
                firetouchinterest(hand, p, 0)
                task.wait(0.03)
                firetouchinterest(hrp, p, 1)
                firetouchinterest(hand, p, 1)
            end
        end)
    end

    -- 2. Tool direct equip if it's a dropped Tool
    if targetInst and targetInst:IsA("Tool") and hum then
        pcall(function() hum:EquipTool(targetInst) end)
    end

    -- 3. ProximityPrompts
    local prompts = {}
    if promptOverride and promptOverride.Parent then table.insert(prompts, promptOverride) end
    if targetInst then
        for _, d in ipairs(targetInst:GetDescendants()) do
            if d:IsA("ProximityPrompt") and d ~= promptOverride then
                table.insert(prompts, d)
            end
        end
    end
    if targetPart then
        for _, d in ipairs(targetPart:GetDescendants()) do
            if d:IsA("ProximityPrompt") and not table.find(prompts, d) then
                table.insert(prompts, d)
            end
        end
    end

    for _, pr in ipairs(prompts) do
        pcall(function()
            local origHold = pr.HoldDuration
            local origDist = pr.MaxActivationDistance
            local origLos = pr.RequiresLineOfSight
            pr.HoldDuration = 0
            pr.MaxActivationDistance = math.max(origDist, 45)
            pr.RequiresLineOfSight = false
            if fireproximityprompt then
                fireproximityprompt(pr)
            else
                pr:InputHoldBegin()
                task.wait(0.06)
                pr:InputHoldEnd()
            end
            task.delay(0.3, function()
                pcall(function()
                    if pr and pr.Parent and not V.InstInteract then
                        pr.HoldDuration = origHold
                    end
                    if pr and pr.Parent and not V.InfRange then
                        pr.MaxActivationDistance = origDist
                        pr.RequiresLineOfSight = origLos
                    end
                end)
            end)
        end)
    end

    -- 4. ClickDetectors
    local clicks = {}
    if clickOverride and clickOverride.Parent then table.insert(clicks, clickOverride) end
    if targetInst then
        for _, d in ipairs(targetInst:GetDescendants()) do
            if d:IsA("ClickDetector") and d ~= clickOverride then
                table.insert(clicks, d)
            end
        end
    end
    for _, cd in ipairs(clicks) do
        pcall(function()
            local origMax = cd.MaxActivationDistance
            cd.MaxActivationDistance = math.max(origMax, 45)
            if fireclickdetector then
                fireclickdetector(cd)
            end
        end)
    end
end

local function collectInventoryKeyTools()
    local list = {}
    local seen = {}
    local bp = LocalPlayer:FindFirstChild("Backpack")
    local char = LocalPlayer.Character
    for _, container in ipairs({ bp, char }) do
        if container then
            for _, item in ipairs(container:GetChildren()) do
                if item:IsA("Tool") and not seen[item] then
                    seen[item] = true
                    table.insert(list, item)
                end
            end
        end
    end
    -- Sort key-named tools first
    table.sort(list, function(a, b)
        local ak = matchesAny(a.Name, KEY_PATTERNS) and 1 or 2
        local bk = matchesAny(b.Name, KEY_PATTERNS) and 1 or 2
        return ak < bk
    end)
    return list
end

local autoCompleteStatusLbl = nil
do
    local stCard = createCard(ExploitContent, 0, 44)
    autoCompleteStatusLbl = Instance.new("TextLabel")
    autoCompleteStatusLbl.Size = UDim2.new(1, -24, 1, 0)
    autoCompleteStatusLbl.Position = UDim2.new(0, 12, 0, 0)
    autoCompleteStatusLbl.BackgroundTransparency = 1
    autoCompleteStatusLbl.Font = Enum.Font.Code
    autoCompleteStatusLbl.TextSize = 10.5
    autoCompleteStatusLbl.TextColor3 = theme.sub
    autoCompleteStatusLbl.TextXAlignment = Enum.TextXAlignment.Left
    autoCompleteStatusLbl.TextTruncate = Enum.TextTruncate.AtEnd
    autoCompleteStatusLbl.ZIndex = 9
    autoCompleteStatusLbl.Text = "Statut Auto Complete : En attente"
    autoCompleteStatusLbl.Parent = stCard
    registerSearchCard(stCard, "Statut Auto Complete Game Jolly Cles Porte", ExploitContent)
end

local function setAutoStatus(txt, col)
    if autoCompleteStatusLbl then
        autoCompleteStatusLbl.Text = txt
        autoCompleteStatusLbl.TextColor3 = col or theme.text
    end
end

local autoCompleteRunning = false
local autoNoclipTempConn = nil
local SetAutoCompleteToggle, ToggleAutoComplete

local function stopAutoCompleteJolly()
    V.AutoCompleteGame = false
    autoCompleteRunning = false
    if autoNoclipTempConn then
        pcall(function() autoNoclipTempConn:Disconnect() end)
        autoNoclipTempConn = nil
    end
end
_G.stopAutoCompleteJolly = stopAutoCompleteJolly

local function executeJollySequence(mode)
    if autoCompleteRunning then
        stopAutoCompleteJolly()
        setAutoStatus("Statut Auto Complete : Interrompu", Color3.fromRGB(255, 140, 60))
        return
    end

    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then
        notify("3xploit", "Personnage introuvable ou mort !", Color3.fromRGB(255, 90, 90))
        if SetAutoCompleteToggle then pcall(function() SetAutoCompleteToggle(false) end) end
        return
    end

    autoCompleteRunning = true
    local startPos = hrp.Position
    local spawnReturnCF = getJollySpawnCFrame(startPos)

    -- Temporary anti-stuck noclip during teleportation
    if autoNoclipTempConn then pcall(function() autoNoclipTempConn:Disconnect() end) end
    autoNoclipTempConn = RunService.Stepped:Connect(function()
        if not autoCompleteRunning then return end
        local c = LocalPlayer.Character
        if c then
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then
                    p.CanCollide = false
                end
            end
        end
    end)

    task.spawn(function()
        local keysCollected = 0
        local doorsTriggered = 0

        pcall(function()
            -- PHASE 1: TP & COLLECT ALL KEYS
            if mode == "FULL" or mode == "KEYS_ONLY" then
                for pass = 1, 2 do
                    if not autoCompleteRunning then break end
                    local keys, _ = scanJollyKeysAndDoors()
                    if #keys == 0 then
                        if pass == 1 then
                            setAutoStatus("Aucune clé au sol détectée -> vérification porte...", Color3.fromRGB(255, 200, 80))
                        end
                        break
                    end

                    for idx, kInfo in ipairs(keys) do
                        if not autoCompleteRunning then break end
                        if kInfo.part and kInfo.part.Parent and not isInsideAnyCharacter(kInfo.part) then
                            setAutoStatus(string.format("Clé %d/%d : TP sur %s...", idx, #keys, tostring(kInfo.name)), Color3.fromRGB(255, 215, 65))
                            local keyCF = CFrame.new(kInfo.part.Position + Vector3.new(0, 1.8, 0))
                            safeTeleportTo(keyCF)
                            task.wait(0.22)
                            triggerAllInteractionsOn(kInfo.inst, kInfo.part, kInfo.prompt, kInfo.click)
                            task.wait(0.14)
                            triggerAllInteractionsOn(kInfo.inst, kInfo.part, kInfo.prompt, kInfo.click)
                            keysCollected = keysCollected + 1
                        end
                    end
                    task.wait(0.2)
                end
            end

            -- PHASE 2: TP TO LOCKED / EXIT DOORS & INSERT/USE KEYS
            if autoCompleteRunning and (mode == "FULL" or mode == "DOORS_ONLY") then
                local _, doors = scanJollyKeysAndDoors()
                local tools = collectInventoryKeyTools()

                -- Filter to prioritize priority-1 doors (exit / locked / key doors) first; cap to 10 max so we don't visit 50 bedroom doors unnecessarily
                local targetDoors = {}
                for _, d in ipairs(doors) do
                    if d.priority == 1 then
                        table.insert(targetDoors, d)
                    end
                end
                if #targetDoors == 0 then
                    for i = 1, math.min(#doors, 6) do
                        table.insert(targetDoors, doors[i])
                    end
                elseif #targetDoors > 10 then
                    local trimmed = {}
                    for i = 1, 10 do trimmed[i] = targetDoors[i] end
                    targetDoors = trimmed
                end

                for idx, dInfo in ipairs(targetDoors) do
                    if not autoCompleteRunning then break end
                    if dInfo.part and dInfo.part.Parent then
                        setAutoStatus(string.format("Porte %d/%d : Déverrouillage %s...", idx, #targetDoors, tostring(dInfo.name)), Color3.fromRGB(90, 205, 255))
                        local offsetDir = dInfo.part.CFrame.LookVector * 1.4
                        local doorStandCF = CFrame.new(dInfo.part.Position + Vector3.new(offsetDir.X, 1.0, offsetDir.Z), dInfo.part.Position)
                        safeTeleportTo(doorStandCF)
                        task.wait(0.20)

                        -- Fire prompt/click/touch without tool first, then equip each key tool and fire again!
                        triggerAllInteractionsOn(dInfo.inst, dInfo.part, dInfo.prompt, dInfo.click)

                        local curChar = LocalPlayer.Character
                        local curHum = curChar and curChar:FindFirstChildOfClass("Humanoid")
                        tools = collectInventoryKeyTools()
                        for _, keyTool in ipairs(tools) do
                            if not autoCompleteRunning then break end
                            if curHum and keyTool and keyTool.Parent then
                                pcall(function() curHum:EquipTool(keyTool) end)
                                task.wait(0.08)
                                pcall(function() keyTool:Activate() end)
                                local handle = keyTool:FindFirstChild("Handle")
                                if handle and firetouchinterest and dInfo.part then
                                    pcall(function()
                                        firetouchinterest(handle, dInfo.part, 0)
                                        task.wait(0.02)
                                        firetouchinterest(handle, dInfo.part, 1)
                                    end)
                                end
                                triggerAllInteractionsOn(dInfo.inst, dInfo.part, dInfo.prompt, dInfo.click)
                            end
                        end
                        doorsTriggered = doorsTriggered + 1
                        task.wait(0.15)
                    end
                end
            end

            -- PHASE 3: RETURN TO SPAWN
            setAutoStatus("Retour au Spawn...", Color3.fromRGB(145, 120, 255))
            safeTeleportTo(spawnReturnCF)
            task.wait(0.12)
            safeTeleportTo(spawnReturnCF)
        end)

        if autoNoclipTempConn then
            pcall(function() autoNoclipTempConn:Disconnect() end)
            autoNoclipTempConn = nil
        end

        -- Restore collision if user didn't have Noclip / Fly enabled
        if not V.Noclip and not V.Fly and not V.DesyncFly then
            pcall(function()
                local c = LocalPlayer.Character
                if c then
                    for _, part in ipairs(c:GetDescendants()) do
                        if part:IsA("BasePart") then
                            part.CanCollide = (part.Name ~= "HumanoidRootPart")
                        end
                    end
                end
            end)
        end

        autoCompleteRunning = false
        V.AutoCompleteGame = false
        if SetAutoCompleteToggle then
            -- Visually reset toggle without re-triggering callback loop
            pcall(function() SetAutoCompleteToggle(false) end)
        end

        local summary = string.format("Terminé ! %d clé(s) + %d porte(s) -> Retour au Spawn", keysCollected, doorsTriggered)
        setAutoStatus(summary, Color3.fromRGB(80, 225, 130))
        notify("3xploit", summary, Color3.fromRGB(80, 200, 120))
    end)
end

local _updatingAutoToggleInternal = false
_, SetAutoCompleteToggle, ToggleAutoComplete = createToggle("Auto Complete Game (Clés + Porte + Spawn)", false, function(enabled)
    if _updatingAutoToggleInternal then return end
    V.AutoCompleteGame = enabled
    if enabled then
        notify("3xploit", "Auto Complete Game LANCÉ : TP Clés -> Porte -> Spawn...", Color3.fromRGB(145, 120, 255))
        executeJollySequence("FULL")
    else
        if autoCompleteRunning then
            stopAutoCompleteJolly()
            local spawnCF = getJollySpawnCFrame()
            safeTeleportTo(spawnCF)
            setAutoStatus("Auto Complete arrêté -> Retour au Spawn", Color3.fromRGB(255, 165, 0))
            notify("3xploit", "Auto Complete arrêté (Retour au Spawn)", Color3.fromRGB(255, 90, 90))
        end
    end
end, ExploitContent, "AutoCompleteGame")

-- Wrap SetAutoCompleteToggle so auto-resetting at the end doesn't fire the stop notification
do
    local rawSetter = SetAutoCompleteToggle
    SetAutoCompleteToggle = function(val)
        _updatingAutoToggleInternal = true
        pcall(rawSetter, val)
        _updatingAutoToggleInternal = false
    end
end

createLabel("ACTIONS RAPIDES (MANUEL)", ExploitContent)

createButton("TP Récupérer Toutes les Clés -> Spawn", function()
    executeJollySequence("KEYS_ONLY")
end, ExploitContent, "Lancer")

createButton("TP Mettre les Clés dans la Porte -> Spawn", function()
    executeJollySequence("DOORS_ONLY")
end, ExploitContent, "Lancer")

createButton("TP Retour au Spawn Immédiat", function()
    local spawnCF = getJollySpawnCFrame()
    if safeTeleportTo(spawnCF) then
        setAutoStatus("Téléporté au Spawn avec succès", Color3.fromRGB(80, 225, 130))
        notify("3xploit", "Téléporté au Spawn !", Color3.fromRGB(80, 200, 120))
    end
end, ExploitContent, "TP")

createButton("Définir Ma Position Actuelle comme Spawn", function()
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if hrp then
        V.CustomSpawnCF = hrp.CFrame
        setAutoStatus("Nouveau Spawn personnalisé enregistré !", Color3.fromRGB(145, 120, 255))
        notify("3xploit", "Position actuelle définie comme Spawn de retour !", Color3.fromRGB(80, 200, 120))
    else
        notify("3xploit", "Personnage introuvable !", Color3.fromRGB(255, 90, 90))
    end
end, ExploitContent, "Sauver")

initStep = "cablage Settings"


function updateThemeAccent(col)
    V.AccentColor = col
    if setAccentColor then
        pcall(function() setAccentColor(col) end)
    end
    notify("Theme","Couleur d'accentuation mise à jour !", col)
end

do
    local KeybindHUDFrame = Instance.new("Frame")
    KeybindHUDFrame.Name ="PearlKeybindHUD"
    KeybindHUDFrame.Size = UDim2.new(0, 200, 0, 230)
    KeybindHUDFrame.Position = UDim2.new(1, -210, 0.25, 0)
    KeybindHUDFrame.BackgroundColor3 = theme.panel
    KeybindHUDFrame.BackgroundTransparency = 0.05
    KeybindHUDFrame.BorderSizePixel = 0
    KeybindHUDFrame.Visible = false
    KeybindHUDFrame.Active = true
    KeybindHUDFrame.Draggable = true
    KeybindHUDFrame.Parent = ScreenGui

    makeCorner(KeybindHUDFrame, 12)
    makeStroke(KeybindHUDFrame, theme.border, 1.2)

    local khHeader = Instance.new("Frame")
    khHeader.Size = UDim2.new(1, -12, 0, 34)
    khHeader.Position = UDim2.new(0, 6, 0, 6)
    khHeader.BackgroundColor3 = theme.panel2
    khHeader.BorderSizePixel = 0
    khHeader.Parent = KeybindHUDFrame
    makeCorner(khHeader, 8)
    makeStroke(khHeader, theme.border, 1)

    local khTitle = Instance.new("TextLabel")
    khTitle.Size = UDim2.new(1, -16, 1, 0)
    khTitle.Position = UDim2.new(0, 10, 0, 0)
    khTitle.BackgroundTransparency = 1
    khTitle.Text = "KEYBINDS HUD"
    khTitle.TextColor3 = theme.accent
    khTitle.Font = Enum.Font.GothamBold
    khTitle.TextSize = 11
    khTitle.TextXAlignment = Enum.TextXAlignment.Left
    khTitle.Parent = khHeader

    local khContent = Instance.new("ScrollingFrame")
    khContent.Size = UDim2.new(1, -12, 1, -48)
    khContent.Position = UDim2.new(0, 6, 0, 44)
    khContent.BackgroundTransparency = 1
    khContent.BorderSizePixel = 0
    khContent.ScrollBarThickness = 2
    khContent.AutomaticCanvasSize = Enum.AutomaticSize.Y
    khContent.CanvasSize = UDim2.new(0, 0, 0, 0)
    khContent.Parent = KeybindHUDFrame

    local khLayout = Instance.new("UIListLayout", khContent)
    khLayout.Padding = UDim.new(0, 4)

    createToggle("Keybind List Overlay", false, function(enabled)
        V.KeybindHUD = enabled
        KeybindHUDFrame.Visible = enabled
        if enabled then notify("Settings","Keybind HUD ON", Color3.fromRGB(80, 200, 120)) end
    end, SettingsContent,"KeybindHUD")

    task.spawn(function()
        while task.wait(0.2) do
            if V.KeybindHUD then
                for _, child in pairs(khContent:GetChildren()) do
                    if child:IsA("Frame") then child:Destroy() end
                end
                for name, key in pairs(Keybinds) do
                    local active = false
                    if name == "Fly" and V.Fly then active = true
                    elseif name == "Noclip" and V.Noclip then active = true
                    elseif name == "Invisible" and V.Invis then active = true
                    elseif name == "DesyncFly" and V.DesyncFly then active = true
                    elseif name == "ESP" and V.ESP then active = true
                    elseif name == "ViewMonster" and V.ViewMonster then active = true
                    elseif name == "Fullbright" and V.Fullbright then active = true
                    elseif name == "NoFog" and V.NoFog then active = true
                    elseif name == "AutoComplete" and V.AutoCompleteGame then active = true
                    elseif name == "Speed" and V.SpeedEnabled then active = true
                    elseif name == "Freecam" and FreecamMenu and FreecamMenu.Enabled then active = true
                    end

                    local row = Instance.new("Frame")
                    row.Size = UDim2.new(1, 0, 0, 26)
                    row.BackgroundColor3 = theme.card
                    row.BorderSizePixel = 0
                    row.Parent = khContent
                    makeCorner(row, 6)
                    makeStroke(row, theme.border, 1)

                    local lbl = Instance.new("TextLabel")
                    lbl.Size = UDim2.new(0.65, 0, 1, 0)
                    lbl.Position = UDim2.new(0, 8, 0, 0)
                    lbl.BackgroundTransparency = 1
                    lbl.Text = name .." [".. key.Name .."]"
                    lbl.TextColor3 = theme.text
                    lbl.Font = Enum.Font.GothamMedium
                    lbl.TextSize = 10
                    lbl.TextXAlignment = Enum.TextXAlignment.Left
                    lbl.Parent = row

                    local statusBadge = Instance.new("TextLabel")
                    statusBadge.Size = UDim2.new(0, 42, 0, 18)
                    statusBadge.Position = UDim2.new(1, -48, 0.5, -9)
                    statusBadge.BackgroundColor3 = active and Color3.fromRGB(25, 55, 35) or theme.panel2
                    statusBadge.Text = active and "ON" or "OFF"
                    statusBadge.TextColor3 = active and Color3.fromRGB(80, 220, 120) or theme.sub
                    statusBadge.Font = Enum.Font.GothamBold
                    statusBadge.TextSize = 9
                    statusBadge.BorderSizePixel = 0
                    statusBadge.Parent = row
                    makeCorner(statusBadge, 4)
                    makeStroke(statusBadge, active and Color3.fromRGB(40, 90, 55) or theme.border, 1)
                end
            end
        end
    end)
end

createLabel("PERSONNALISATION DU MENU", SettingsContent)

createToggle("Bulles Animées (Background)", true, function(enabled)
    V.BubblesEnabled = enabled
    if BubblesContainer then
        BubblesContainer.Visible = enabled
    end
end, SettingsContent,"BubblesEnabled")

createToggle("Fond Sombre (Opacité / Dimmer)", true, function(enabled)
    V.DimmerEnabled = enabled
    if BackgroundDimmer then
        BackgroundDimmer.Visible = (menuOpen and not minimized and enabled) or false
    end
end, SettingsContent,"DimmerEnabled")

createSlider("Opacité Fond Sombre (Dimmer)", 0, 100, 80, function(val)
    V.DimmerOpacity = val
    if BackgroundDimmer then
        BackgroundDimmer.BackgroundTransparency = 1 - (val / 100)
    end
end, SettingsContent,"DimmerOpacity")

createLabel("SYSTEME & ACCESSIBILITE", SettingsContent)

do
    local shiftLockEnabled = false
    local shiftLockActive = false
    local shiftLockConn = nil
    local shiftLockInputConn = nil
    local shiftLockDot = nil

    local function updateShiftLockState(active)
        shiftLockActive = active
        pcall(function()
            if shiftLockActive then
                UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
                local char = LocalPlayer.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if hum then hum.AutoRotate = false end
                if not shiftLockDot then
                    shiftLockDot = Instance.new("Frame")
                    shiftLockDot.Name = "PearlShiftLockDot"
                    shiftLockDot.Size = UDim2.new(0, 6, 0, 6)
                    shiftLockDot.AnchorPoint = Vector2.new(0.5, 0.5)
                    shiftLockDot.Position = UDim2.new(0.5, 0.5, 0.5, 0)
                    shiftLockDot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    shiftLockDot.BorderSizePixel = 0
                    shiftLockDot.ZIndex = 9999
                    shiftLockDot.Parent = ScreenGui
                    makeCorner(shiftLockDot, 3)
                end
                shiftLockDot.Visible = true
            else
                UserInputService.MouseBehavior = Enum.MouseBehavior.Default
                local char = LocalPlayer.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if hum then hum.AutoRotate = true end
                if shiftLockDot then shiftLockDot.Visible = false end
            end
        end)
    end

    createToggle("Shift Lock (Any Games)", false, function(enabled)
        shiftLockEnabled = enabled
        pcall(function() LocalPlayer.DevEnableMouseLock = true end)

        if shiftLockConn then shiftLockConn:Disconnect() shiftLockConn = nil end
        if shiftLockInputConn then shiftLockInputConn:Disconnect() shiftLockInputConn = nil end

        if enabled then
            updateShiftLockState(true)

            shiftLockConn = RunService.RenderStepped:Connect(function()
                if not shiftLockEnabled then return end
                pcall(function()
                    LocalPlayer.DevEnableMouseLock = true
                    if shiftLockActive then
                        if not menuOpen and not UserInputService:GetFocusedTextBox() then
                            UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
                        end
                        local char = LocalPlayer.Character
                        local hrp = char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart)
                        local hum = char and char:FindFirstChildOfClass("Humanoid")
                        if hrp and hum then
                            hum.AutoRotate = false
                            local camLook = Camera.CFrame.LookVector
                            local flat = Vector3.new(camLook.X, 0, camLook.Z)
                            if flat.Magnitude > 0 then
                                hrp.CFrame = CFrame.new(hrp.Position, hrp.Position + flat.Unit)
                            end
                        end
                    end
                end)
            end)
            addConnection(shiftLockConn)

            shiftLockInputConn = UserInputService.InputBegan:Connect(function(input, gpe)
                if gpe then return end
                if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
                    if shiftLockEnabled then
                        updateShiftLockState(not shiftLockActive)
                    end
                end
            end)
            addConnection(shiftLockInputConn)

            notify("Settings", "Shift Lock (Any Games) ON", Color3.fromRGB(80, 200, 120))
        else
            updateShiftLockState(false)
            if shiftLockDot then shiftLockDot:Destroy() shiftLockDot = nil end
            notify("Settings", "Shift Lock (Any Games) OFF", Color3.fromRGB(255, 90, 90))
        end
    end, SettingsContent, "ShiftLockAnyGames")
end

do
    local antiAfkConn = nil
    createToggle("Real Anti-AFK System", false, function(enabled)
        V.AntiAFK = enabled
        if enabled then
            if antiAfkConn then antiAfkConn:Disconnect() end

            -- Desactivation native du signal Idled via getconnections sans VirtualUser
            pcall(function()
                if getconnections then
                    for _, conn in pairs(getconnections(LocalPlayer.Idled)) do
                        if conn.Disable then
                            conn:Disable()
                        elseif conn.Disconnect then
                            conn:Disconnect()
                        end
                    end
                end
            end)

            antiAfkConn = LocalPlayer.Idled:Connect(function()
                if V.AntiAFK then
                    pcall(function()
                        if mouse1click then
                            mouse1click()
                        elseif keypress and keyrelease then
                            keypress(0x20)
                            task.wait(0.05)
                            keyrelease(0x20)
                        end
                    end)
                end
            end)
            addConnection(antiAfkConn)

            task.spawn(function()
                while V.AntiAFK do
                    task.wait(45)
                    if V.AntiAFK then
                        pcall(function()
                            if mouse1click then
                                mouse1click()
                            elseif keypress and keyrelease then
                                keypress(0x20)
                                task.wait(0.05)
                                keyrelease(0x20)
                            end
                        end)
                    end
                end
            end)

            notify("Settings","Real Anti-AFK System ON (Zero Detection)", Color3.fromRGB(80, 200, 120))
        else
            if antiAfkConn then antiAfkConn:Disconnect() antiAfkConn = nil end
            notify("Settings","Anti-AFK System OFF", Color3.fromRGB(255, 90, 90))
        end
    end, SettingsContent,"AntiAFK")
end

createToggle("Notifications", true, function(enabled)
    V.Notif = enabled
    if enabled then
        notify("Settings","Notifications ON", Color3.fromRGB(80, 200, 120))
    end
end, SettingsContent,"Notif")

V.Watermark = true
createToggle("Afficher Watermark", true, function(enabled)
    V.Watermark = enabled
    if Watermark then
        Watermark.Visible = enabled
    end
    notify("Settings", "Watermark " .. (enabled and "ON" or "OFF"), enabled and Color3.fromRGB(80, 200, 120) or Color3.fromRGB(255, 90, 90))
end, SettingsContent, "ShowWatermark")
do
    local MenuKeybindFrame = createCard(SettingsContent, 0, 44)

    local MenuKeyLabel = Instance.new("TextLabel")
    MenuKeyLabel.Size = UDim2.new(0.6, 0, 1, 0)
    MenuKeyLabel.Position = UDim2.new(0, 14, 0, 0)
    MenuKeyLabel.BackgroundTransparency = 1
    MenuKeyLabel.Text = "Menu Toggle Key"
    MenuKeyLabel.TextColor3 = theme.text
    MenuKeyLabel.Font = Enum.Font.GothamMedium
    MenuKeyLabel.TextSize = 12
    MenuKeyLabel.TextXAlignment = Enum.TextXAlignment.Left
    MenuKeyLabel.ZIndex = 8
    MenuKeyLabel.Parent = MenuKeybindFrame

    local MenuKeyBtn = Instance.new("TextButton")
    MenuKeyBtn.Size = UDim2.new(0, 74, 0, 26)
    MenuKeyBtn.Position = UDim2.new(1, -118, 0.5, -13)
    MenuKeyBtn.BackgroundColor3 = theme.cardHover
    MenuKeyBtn.BorderSizePixel = 0
    MenuKeyBtn.Text = (Keybinds.Menu and Keybinds.Menu ~= Enum.KeyCode.Unknown) and Keybinds.Menu.Name or "Aucun"
    MenuKeyBtn.TextColor3 = theme.accent
    MenuKeyBtn.Font = Enum.Font.GothamBold
    MenuKeyBtn.TextSize = 11
    MenuKeyBtn.ZIndex = 8
    MenuKeyBtn.Parent = MenuKeybindFrame

    makeCorner(MenuKeyBtn, 6)
    local menuBtnStroke = makeStroke(MenuKeyBtn, theme.border, 1)

    local MenuClearBtn = Instance.new("TextButton")
    MenuClearBtn.Size = UDim2.new(0, 26, 0, 26)
    MenuClearBtn.Position = UDim2.new(1, -38, 0.5, -13)
    MenuClearBtn.BackgroundColor3 = Color3.fromRGB(40, 22, 26)
    MenuClearBtn.BorderSizePixel = 0
    MenuClearBtn.Text = "X"
    MenuClearBtn.TextColor3 = Color3.fromRGB(255, 90, 95)
    MenuClearBtn.Font = Enum.Font.GothamBold
    MenuClearBtn.TextSize = 11
    MenuClearBtn.ZIndex = 8
    MenuClearBtn.Parent = MenuKeybindFrame
    makeCorner(MenuClearBtn, 6)
    makeStroke(MenuClearBtn, Color3.fromRGB(140, 45, 55), 1)

    MenuClearBtn.MouseEnter:Connect(function()
        TweenService:Create(MenuClearBtn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(65, 28, 35)}):Play()
    end)
    MenuClearBtn.MouseLeave:Connect(function()
        TweenService:Create(MenuClearBtn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(40, 22, 26)}):Play()
    end)
    MenuClearBtn.MouseButton1Click:Connect(function()
        pcall(function() GuiService.SelectedObject = nil end)
        if KeybindSystem and KeybindSystem.Binding and KeybindSystem.BindingName == "Menu" then
            KeybindSystem.Binding = false
            KeybindSystem.BindingName = nil
            KeybindSystem.BindingBtn = nil
        end
        Keybinds.Menu = Enum.KeyCode.Unknown
        MenuKeyBtn.Text = "Aucun"
        MenuKeyBtn.BackgroundColor3 = theme.cardHover
        MenuKeyBtn.TextColor3 = theme.accent
        menuBtnStroke.Color = theme.border
        notify("Settings", "Bind Menu retiré (Insert toujours actif)", Color3.fromRGB(255, 90, 90))
    end)

    KeybindButtons["Menu"] = MenuKeyBtn
    registerSearchCard(MenuKeybindFrame, "Menu Keybind Touche Ouvrir Fermer", SettingsContent)

    MenuKeyBtn.MouseEnter:Connect(function()
        if not (KeybindSystem.Binding and KeybindSystem.BindingName == "Menu") then
            menuBtnStroke.Color = theme.accent
        end
    end)
    MenuKeyBtn.MouseLeave:Connect(function()
        if not (KeybindSystem.Binding and KeybindSystem.BindingName == "Menu") then
            menuBtnStroke.Color = theme.border
        end
    end)

    MenuKeyBtn.MouseButton1Click:Connect(function()
        pcall(function() GuiService.SelectedObject = nil end)
        KeybindSystem.Binding = true
        KeybindSystem.BindingName = "Menu"
        KeybindSystem.BindingBtn = MenuKeyBtn
        MenuKeyBtn.Text = "Press..."
        MenuKeyBtn.BackgroundColor3 = theme.accent
        MenuKeyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        menuBtnStroke.Color = theme.accent
    end)

    createLabel("CLAVIER & DISPOSITION", SettingsContent)
createToggle("Mode Clavier AZERTY (Touches ZQSD)", true, function(enabled)
    V.KeyboardLayout = enabled and "AZERTY" or "QWERTY"
    notify("Settings", enabled and "Clavier AZERTY (ZQSD) Verrouille" or "Clavier QWERTY Actif", Color3.fromRGB(80, 200, 120))
end, SettingsContent, "KeyboardLayoutSetting")
createLabel("KEYBINDS", SettingsContent)
    local function createKeybindButton(name, defaultKey, callback)
        local KeybindFrame = createCard(SettingsContent, 0, 44)

        local Label = Instance.new("TextLabel")
        Label.Size = UDim2.new(0.55, 0, 1, 0)
        Label.Position = UDim2.new(0, 14, 0, 0)
        Label.BackgroundTransparency = 1
        Label.Text = name
        Label.TextColor3 = theme.text
        Label.Font = Enum.Font.GothamMedium
        Label.TextSize = 12
        Label.TextXAlignment = Enum.TextXAlignment.Left
        Label.ZIndex = 8
        Label.Parent = KeybindFrame

        local KeyBtn = Instance.new("TextButton")
        KeyBtn.Size = UDim2.new(0, 74, 0, 26)
        KeyBtn.Position = UDim2.new(1, -118, 0.5, -13)
        KeyBtn.BackgroundColor3 = theme.cardHover
        KeyBtn.BorderSizePixel = 0
        KeyBtn.Text = (Keybinds[name] and Keybinds[name] ~= Enum.KeyCode.Unknown) and Keybinds[name].Name or ((defaultKey and defaultKey ~= Enum.KeyCode.Unknown) and defaultKey.Name or "Aucun")
        KeyBtn.TextColor3 = theme.accent
        KeyBtn.Font = Enum.Font.GothamBold
        KeyBtn.TextSize = 11
        KeyBtn.ZIndex = 8
        KeyBtn.Parent = KeybindFrame

        makeCorner(KeyBtn, 6)
        local btnStroke = makeStroke(KeyBtn, theme.border, 1)

        local ClearBtn = Instance.new("TextButton")
        ClearBtn.Size = UDim2.new(0, 26, 0, 26)
        ClearBtn.Position = UDim2.new(1, -38, 0.5, -13)
        ClearBtn.BackgroundColor3 = Color3.fromRGB(40, 22, 26)
        ClearBtn.BorderSizePixel = 0
        ClearBtn.Text = "X"
        ClearBtn.TextColor3 = Color3.fromRGB(255, 90, 95)
        ClearBtn.Font = Enum.Font.GothamBold
        ClearBtn.TextSize = 11
        ClearBtn.ZIndex = 8
        ClearBtn.Parent = KeybindFrame
        makeCorner(ClearBtn, 6)
        makeStroke(ClearBtn, Color3.fromRGB(140, 45, 55), 1)

        ClearBtn.MouseEnter:Connect(function()
            TweenService:Create(ClearBtn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(65, 28, 35)}):Play()
        end)
        ClearBtn.MouseLeave:Connect(function()
            TweenService:Create(ClearBtn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(40, 22, 26)}):Play()
        end)

        ClearBtn.MouseButton1Click:Connect(function()
            pcall(function() GuiService.SelectedObject = nil end)
            if KeybindSystem and KeybindSystem.Binding and KeybindSystem.BindingName == name then
                KeybindSystem.Binding = false
                KeybindSystem.BindingName = nil
                KeybindSystem.BindingBtn = nil
            end
            Keybinds[name] = Enum.KeyCode.Unknown
            KeyBtn.Text = "Aucun"
            KeyBtn.BackgroundColor3 = theme.cardHover
            KeyBtn.TextColor3 = theme.accent
            btnStroke.Color = theme.border
            if KeybindButtons and KeybindButtons[name] and KeybindButtons[name] ~= KeyBtn then
                KeybindButtons[name].Text = "Aucun"
            end
            if MeKeybindButtons and MeKeybindButtons[name] and MeKeybindButtons[name] ~= KeyBtn then
                MeKeybindButtons[name].Text = "Aucun"
            end
            notify("Settings", "Bind " .. name .. " retiré", Color3.fromRGB(255, 90, 90))
        end)

        KeybindCallbacks[name] = callback
        KeybindButtons[name] = KeyBtn

        KeyBtn.MouseEnter:Connect(function()
            if not (KeybindSystem.Binding and KeybindSystem.BindingName == name) then
                btnStroke.Color = theme.accent
            end
        end)
        KeyBtn.MouseLeave:Connect(function()
            if not (KeybindSystem.Binding and KeybindSystem.BindingName == name) then
                btnStroke.Color = theme.border
            end
        end)

        KeyBtn.MouseButton1Click:Connect(function()
            pcall(function() GuiService.SelectedObject = nil end)
            KeybindSystem.Binding = true
            KeybindSystem.BindingName = name
            KeybindSystem.BindingBtn = KeyBtn
            KeyBtn.Text = "Press..."
            KeyBtn.BackgroundColor3 = theme.accent
            KeyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            btnStroke.Color = theme.accent
        end)
    end


    createKeybindButton("Fly", Keybinds.Fly, function() toggleFlyAction() end)
    createKeybindButton("Noclip", Keybinds.Noclip, ToggleNoclip)
    createKeybindButton("Invisible", Keybinds.Invisible, ToggleInvis)
    createKeybindButton("DesyncFly", Keybinds.DesyncFly, ToggleDesync)
    createKeybindButton("Speed", Keybinds.Speed, ToggleSpeed)
    createKeybindButton("Freecam", Keybinds.Freecam, ToggleFreecam)
    createKeybindButton("Respawn", Keybinds.Respawn, respawnPlayer)
    createKeybindButton("ESP", Keybinds.ESP, ToggleESP)
    createKeybindButton("ViewMonster", Keybinds.ViewMonster, ToggleViewMonster)
    createKeybindButton("Fullbright", Keybinds.Fullbright, ToggleFullbright)
    createKeybindButton("NoFog", Keybinds.NoFog, ToggleNoFog)
    createKeybindButton("AutoComplete", Keybinds.AutoComplete, ToggleAutoComplete)
end

createLabel("UNLOAD", SettingsContent)
createButton("Unload le Hub", function()
    performFullUnload()
end, SettingsContent, "Unload", true)

-- ==============================================================
-- [VERROUILLAGE PERMANENT DE L'ORDRE ORIGINAL (ANTI-DESORDRE RECHERCHE)]
-- ==============================================================
local function lockAllNebulaLayoutOrders()
    for _, p in pairs(panels) do
        if p and p ~= SearchPanel and p:IsA("ScrollingFrame") then
            local counter = 0
            for _, child in ipairs(p:GetChildren()) do
                if child:IsA("GuiObject") and not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
                    counter = counter + 1
                    child.LayoutOrder = counter
                    pcall(function() child:SetAttribute("NebulaOrigOrder", counter) end)
                end
            end
        end
    end
    for _, item in ipairs(AllRegisteredCards) do
        if item.card then
            local attrOrder = nil
            pcall(function() attrOrder = item.card:GetAttribute("NebulaOrigOrder") end)
            if attrOrder and attrOrder > 0 then
                item.origOrder = attrOrder
            elseif item.card.LayoutOrder > 0 then
                item.origOrder = item.card.LayoutOrder
            end
        end
    end
end
pcall(lockAllNebulaLayoutOrders)
_G.lockAllNebulaLayoutOrders = lockAllNebulaLayoutOrders

if V.UnifiedInputConn then V.UnifiedInputConn:Disconnect() end
V.UnifiedInputConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if input.UserInputType == Enum.UserInputType.Keyboard then
        if KeybindSystem.Binding then
            local newKey = input.KeyCode
            local alreadyUsed = false
            for kName, kVal in pairs(Keybinds) do
                if kName ~= KeybindSystem.BindingName and kVal == newKey then
                    alreadyUsed = true
                    break
                end
            end

            if alreadyUsed then
                if KeybindSystem.BindingBtn and Keybinds[KeybindSystem.BindingName] then
                    KeybindSystem.BindingBtn.Text = Keybinds[KeybindSystem.BindingName].Name
                    KeybindSystem.BindingBtn.BackgroundColor3 = theme.cardHover
                    KeybindSystem.BindingBtn.TextColor3 = theme.accent
                    local s = KeybindSystem.BindingBtn:FindFirstChildOfClass("UIStroke")
                    if s then s.Color = theme.border end
                end
                notify("Settings","Key already used by another bind!", Color3.fromRGB(255, 90, 90))
            else
                Keybinds[KeybindSystem.BindingName] = newKey
                if KeybindSystem.BindingBtn then
                    KeybindSystem.BindingBtn.Text = newKey.Name
                    KeybindSystem.BindingBtn.BackgroundColor3 = theme.cardHover
                    KeybindSystem.BindingBtn.TextColor3 = theme.accent
                    local s = KeybindSystem.BindingBtn:FindFirstChildOfClass("UIStroke")
                    if s then s.Color = theme.border end
                end
                if KeybindButtons and KeybindButtons[KeybindSystem.BindingName] and KeybindButtons[KeybindSystem.BindingName] ~= KeybindSystem.BindingBtn then
                    KeybindButtons[KeybindSystem.BindingName].Text = newKey.Name
                end
                if MeKeybindButtons and MeKeybindButtons[KeybindSystem.BindingName] and MeKeybindButtons[KeybindSystem.BindingName] ~= KeybindSystem.BindingBtn then
                    MeKeybindButtons[KeybindSystem.BindingName].Text = newKey.Name
                end
                notify("Settings", KeybindSystem.BindingName .." set to ".. newKey.Name, Color3.fromRGB(80, 200, 120))
            end
            KeybindSystem.Binding = false
            KeybindSystem.BindingName = nil
            KeybindSystem.BindingBtn = nil
            return
        end

        local isMenuKey = (Keybinds and Keybinds.Menu and input.KeyCode == Keybinds.Menu) or (input.KeyCode == Enum.KeyCode.Insert)
        if isMenuKey then
            pcall(function() GuiService.SelectedObject = nil end)
            if not UserInputService:GetFocusedTextBox() then
                if toggleMenu then
                    toggleMenu()
                elseif _G.togglePearlMenu then
                    _G.togglePearlMenu()
                elseif Panel then
                    Panel.Visible = not Panel.Visible
                elseif BloxFruitsPanel then
                    BloxFruitsPanel.Visible = not BloxFruitsPanel.Visible
                end
            end
            return
        end

        local isTyping = (UserInputService:GetFocusedTextBox() ~= nil)
        if not isTyping then
            pcall(function() GuiService.SelectedObject = nil end)

            for name, key in pairs(Keybinds) do
                if name ~= "Menu" and input.KeyCode == key and KeybindCallbacks[name] then
                    local success, err = pcall(KeybindCallbacks[name])
                    if not success then
                        warn("Erreur Keybind ".. name ..": ".. tostring(err))
                    end
                    return
                end
            end
        end
    end
end)
addConnection(V.UnifiedInputConn)

if BloxFruitsPanel then BloxFruitsPanel.Visible = true end
notify("Pearl • Nuit de Jolly", "Menu chargé avec succès !", Color3.fromRGB(80, 200, 120))
