-- ================================================
--   JJS | Todo Perfect Swap (Mobile) - 0.52s Version
--   Fix: Không fire M1 khi dùng Special (R)
-- ================================================

local Players    = game:GetService("Players")
local SG         = game:GetService("StarterGui")
local TW         = game:GetService("TweenService")
local LP         = Players.LocalPlayer

local function notify(t, b)
    pcall(function()
        SG:SetCore("SendNotification", {Title=t, Text=b, Duration=3})
    end)
end

-- Exact remotes
local RE = game:GetService("ReplicatedStorage")
    :WaitForChild("Knit")
    :WaitForChild("Knit")
    :WaitForChild("Services")
    :WaitForChild("TodoService")
    :WaitForChild("RE")

local RightActivated = RE:WaitForChild("RightActivated")
local Activated      = RE:WaitForChild("Activated")

print("[Todo] RightActivated: " .. RightActivated:GetFullName())
print("[Todo] Activated:      " .. Activated:GetFullName())

local enabled  = false
local canFire  = true

-- __namecall hook - Chỉ kích hoạt khi là RightActivated thật sự
local mt         = getrawmetatable(game)
local old_nc     = mt.__namecall
setreadonly(mt, false)

mt.__namecall = newcclosure(function(self, ...)
    local method = getnamecallmethod()
    local args = {...}

    -- Chỉ xử lý khi là RightActivated:FireServer
    if enabled and method == "FireServer" and self == RightActivated then
        local result = old_nc(self, ...)

        if canFire then
            canFire = false
            task.spawn(function()
                task.wait(0.52)        -- Delay 0.52s cho Perfect Swap
                Activated:FireServer(false)
                print("[Todo] Perfect Swap M1 fired after 0.52s!")
                task.wait(0.15)
                canFire = true
            end)
        end

        return result
    end

    -- Bỏ qua tất cả các remote khác (bao gồm Special R)
    return old_nc(self, ...)
end)

setreadonly(mt, true)
print("[Todo] __namecall hook installed! (0.52s + Fix Special)")

-- ── GUI ───────────────────────────────────────────────
local old = LP.PlayerGui:FindFirstChild("TodoGui")
if old then old:Destroy() end

local sg = Instance.new("ScreenGui")
sg.Name           = "TodoGui"
sg.ResetOnSpawn   = false
sg.IgnoreGuiInset = true
sg.DisplayOrder   = 9999
sg.Parent         = LP.PlayerGui

local frame = Instance.new("Frame")
frame.Name             = "Frame"
frame.Size             = UDim2.new(0, 220, 0, 90)
frame.Position         = UDim2.new(0.5, -110, 1, -170)
frame.BackgroundColor3 = Color3.fromRGB(8, 8, 14)
frame.BorderSizePixel  = 0
frame.Active           = true
frame.Draggable        = true
frame.Parent           = sg
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 14)

local bdr = Instance.new("UIStroke")
bdr.Thickness = 2
bdr.Color     = Color3.fromRGB(80, 50, 200)
bdr.Parent    = frame

local lbl = Instance.new("TextLabel")
lbl.Size                  = UDim2.new(1, 0, 0, 26)
lbl.Position              = UDim2.new(0, 0, 0, 5)
lbl.BackgroundTransparency = 1
lbl.Text                  = "⚡ Todo Perfect Swap"
lbl.TextColor3            = Color3.fromRGB(200, 180, 255)
lbl.Font                  = Enum.Font.GothamBold
lbl.TextSize              = 13
lbl.Parent                = frame

local btn = Instance.new("TextButton")
btn.Size             = UDim2.new(1, -16, 0, 50)
btn.Position         = UDim2.new(0, 8, 0, 32)
btn.BackgroundColor3 = Color3.fromRGB(55, 30, 150)
btn.Text             = "TAP TO ENABLE ❌"
btn.TextColor3       = Color3.fromRGB(255, 255, 255)
btn.Font             = Enum.Font.GothamBold
btn.TextSize         = 16
btn.BorderSizePixel  = 0
btn.AutoButtonColor  = false
btn.Parent           = frame
Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)

local function refresh()
    if enabled then
        btn.BackgroundColor3 = Color3.fromRGB(18, 145, 45)
        btn.Text             = "PERFECT SWAP: ON ✅\nTAP TO DISABLE"
        bdr.Color            = Color3.fromRGB(30, 210, 65)
        lbl.TextColor3       = Color3.fromRGB(30, 230, 70)
    else
        btn.BackgroundColor3 = Color3.fromRGB(55, 30, 150)
        btn.Text             = "TAP TO ENABLE ❌"
        bdr.Color            = Color3.fromRGB(80, 50, 200)
        lbl.TextColor3       = Color3.fromRGB(200, 180, 255)
    end
end

btn.MouseButton1Click:Connect(function()
    enabled = not enabled
    refresh()
    notify(
        enabled and "✅ Perfect Swap ON" or "❌ Perfect Swap OFF",
        enabled and "Swap normally — M1 fires after 0.52s!" or "Disabled."
    )
    print("[Todo] " .. (enabled and "ON" or "OFF"))
end)

btn.MouseEnter:Connect(function()
    TW:Create(btn, TweenInfo.new(0.1), {
        BackgroundColor3 = enabled
            and Color3.fromRGB(28, 180, 58)
            or  Color3.fromRGB(80, 50, 190)
    }):Play()
end)
btn.MouseLeave:Connect(function() refresh() end)

refresh()
task.wait(0.5)
notify("✅ Todo Perfect Swap Loaded", "Tap to enable — Swap normally!")
print("[Todo] Ready. Swap to trigger Perfect Swap (0.52s delay)")
