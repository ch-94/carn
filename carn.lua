-- ==========================================
-- SINGLE SCRIPT LOADER — Mountains2
-- ==========================================
-- SETUP:
--   1. Save the "2xGMK/Baller/Jester/PartyMan" script as -> mountains2.lua
--   2. Run this loader.
--   3. Click the Mountains button to load it.
--   4. Selection is remembered across runs.
-- ==========================================

local Players           = game:GetService("Players")
local CoreGui           = game:GetService("CoreGui")
local TweenService      = game:GetService("TweenService")
local UserInputService  = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local lp = Players.LocalPlayer

-- ==========================================
-- CONFIG
-- ==========================================
local SCRIPT_PATH = "mountains2.lua"
local SELECTION_FILE = "loader_selection_single.txt"

-- ==========================================
-- GUI PARENT RESOLUTION
-- ==========================================
local function resolveGuiParent()
    if type(gethui) == "function" then
        local ok, h = pcall(gethui)
        if ok and h then return h end
    end
    return CoreGui
end

-- ==========================================
-- PERSISTENCE
-- ==========================================
local function saveSelection(selected)
    if type(writefile) ~= "function" then return end
    pcall(writefile, SELECTION_FILE, selected and "mountains2" or "")
end

local function loadSelection()
    if type(readfile) ~= "function" or type(isfile) ~= "function" then
        return false
    end
    local ok, exists = pcall(isfile, SELECTION_FILE)
    if not ok or not exists then return false end
    local ok2, content = pcall(readfile, SELECTION_FILE)
    if not ok2 or type(content) ~= "string" then return false end
    content = content:gsub("%s+", "")
    return content == "mountains2"
end

-- ==========================================
-- STATE
-- ==========================================
local currentLoaded = false

-- ==========================================
-- HELPERS
-- ==========================================
local function isLoadedScriptGuiPresent()
    local function check(container)
        return container ~= nil and container:FindFirstChild("Simple2ButtonGui") ~= nil
    end
    if check(CoreGui) then return true end
    if lp and lp:FindFirstChild("PlayerGui") then
        if check(lp.PlayerGui) then return true end
    end
    if type(gethui) == "function" then
        local ok, h = pcall(gethui)
        if ok and check(h) then return true end
    end
    return false
end

-- Unload the loaded script (find its GUI, trigger its Unload button, destroy GUI)
local function unloadLoadedScript()
    local function tryContainer(container)
        if not container then return end
        local scriptGui = container:FindFirstChild("Simple2ButtonGui")
        if not scriptGui then return end

        local unloadBtn = nil
        for _, desc in ipairs(scriptGui:GetDescendants()) do
            if desc:IsA("TextButton") and desc.Text == "Unload" then
                unloadBtn = desc
                break
            end
        end

        if unloadBtn then
            pcall(function()
                local pos = unloadBtn.AbsolutePosition + (unloadBtn.AbsoluteSize / 2)
                VirtualInputManager:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 1)
                task.wait(0.05)
                VirtualInputManager:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 1)
            end)
            pcall(function() unloadBtn.MouseButton1Click:Fire() end)
            pcall(function() unloadBtn:Click() end)
        end

        pcall(function() scriptGui:Destroy() end)
    end

    tryContainer(CoreGui)
    if lp and lp:FindFirstChild("PlayerGui") then tryContainer(lp.PlayerGui) end
    if type(gethui) == "function" then
        local ok, h = pcall(gethui)
        if ok and h then tryContainer(h) end
    end

    currentLoaded = false
end

-- Load the mountains2 script
local function loadMountains()
    if type(isfile) ~= "function" then
        return false, "executor missing isfile"
    end
    if type(readfile) ~= "function" then
        return false, "executor missing readfile"
    end
    if type(loadstring) ~= "function" then
        return false, "executor missing loadstring"
    end

    local ok, exists = pcall(isfile, SCRIPT_PATH)
    if not ok or not exists then
        return false, "file not found: " .. SCRIPT_PATH
    end

    local ok2, content = pcall(readfile, SCRIPT_PATH)
    if not ok2 or type(content) ~= "string" or content == "" then
        return false, "failed to read: " .. SCRIPT_PATH
    end

    local fn, err = loadstring(content)
    if not fn then
        return false, "compile failed: " .. tostring(err)
    end

    -- Unload any existing script first
    unloadLoadedScript()

    -- Run the new script in a coroutine so its task.wait(7) doesn't block us
    task.spawn(fn)

    currentLoaded = true
    return true
end

-- ==========================================
-- CLEANUP OLD LOADER GUI
-- ==========================================
do
    local h = resolveGuiParent()
    if h then
        local old = h:FindFirstChild("SingleScriptLoaderGui")
        if old then old:Destroy() end
    end
    local old = CoreGui:FindFirstChild("SingleScriptLoaderGui")
    if old then old:Destroy() end
end

-- ==========================================
-- GUI
-- ==========================================
local gui = Instance.new("ScreenGui")
gui.Name = "SingleScriptLoaderGui"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = resolveGuiParent()

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 180, 0, 112)
main.Position = UDim2.new(1, -10, 1, -10)
main.AnchorPoint = Vector2.new(1, 1)
main.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
main.BackgroundTransparency = 0.15
main.BorderSizePixel = 0
main.Active = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 8)

-- Title
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -16, 0, 20)
title.Position = UDim2.new(0, 8, 0, 4)
title.BackgroundTransparency = 1
title.Text = "Script Loader"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

-- Mountains2 button (full width)
local mountainsBtn = Instance.new("TextButton")
mountainsBtn.Size = UDim2.new(1, -16, 0, 30)
mountainsBtn.Position = UDim2.new(0, 8, 0, 28)
mountainsBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
mountainsBtn.BorderSizePixel = 0
mountainsBtn.Text = "Mountains2"
mountainsBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
mountainsBtn.Font = Enum.Font.GothamBold
mountainsBtn.TextSize = 12
mountainsBtn.Parent = main
Instance.new("UICorner", mountainsBtn).CornerRadius = UDim.new(0, 4)

-- Status label
local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -16, 0, 16)
statusLabel.Position = UDim2.new(0, 8, 0, 62)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "Not loaded"
statusLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
statusLabel.Font = Enum.Font.Code
statusLabel.TextSize = 10
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.Parent = main

-- Unload button
local unloadBtn = Instance.new("TextButton")
unloadBtn.Size = UDim2.new(1, -16, 0, 22)
unloadBtn.Position = UDim2.new(0, 8, 0, 82)
unloadBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
unloadBtn.BorderSizePixel = 0
unloadBtn.Text = "Unload"
unloadBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
unloadBtn.Font = Enum.Font.GothamBold
unloadBtn.TextSize = 12
unloadBtn.Parent = main
Instance.new("UICorner", unloadBtn).CornerRadius = UDim.new(0, 4)

-- ==========================================
-- VISUAL STATE
-- ==========================================
local function updateButtons()
    if currentLoaded then
        TweenService:Create(mountainsBtn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(50, 180, 50)}):Play()
        statusLabel.Text = "Loaded: Mountains2"
        statusLabel.TextColor3 = Color3.fromRGB(120, 220, 120)
    else
        TweenService:Create(mountainsBtn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(50, 50, 50)}):Play()
        statusLabel.Text = "Not loaded"
        statusLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
    end
end

-- ==========================================
-- SELECTION HANDLERS
-- ==========================================
mountainsBtn.MouseButton1Click:Connect(function()
    if currentLoaded and isLoadedScriptGuiPresent() then
        return -- already loaded
    end
    local ok, err = loadMountains()
    if ok then
        saveSelection(true)
        updateButtons()
    else
        statusLabel.Text = "Error: " .. tostring(err)
        statusLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
    end
end)

unloadBtn.MouseButton1Click:Connect(function()
    unloadLoadedScript()
    saveSelection(false)
    updateButtons()
end)

-- ==========================================
-- DRAGGING
-- ==========================================
local dragging, dragStart, startPos
main.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging, dragStart, startPos = true, input.Position, main.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local d = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
end)

-- ==========================================
-- AUTO-LOAD SAVED SELECTION ON STARTUP
-- ==========================================
task.spawn(function()
    task.wait(0.5)
    local saved = loadSelection()
    if not saved then
        updateButtons()
        return
    end

    task.wait(0.3)
    local ok, err = loadMountains()
    if ok then
        updateButtons()
    else
        statusLabel.Text = "Auto-load failed: " .. tostring(err)
        statusLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
        saveSelection(false)
        currentLoaded = false
        updateButtons()
    end
end)
