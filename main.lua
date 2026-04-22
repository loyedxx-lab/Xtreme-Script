-- [[ XtremeX Hub | Custom FPS Edition 🎯 ]] --
-- Created by: Creator Azed

local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/xHeptc/Kavo-UI-Library/main/source.lua"))()
local Window = Library.CreateLib("XtremeX Hub 👻", "Midnight")

-- [ المتغيرات الأساسية ]
local player = game.Players.LocalPlayer
local mouse = player:GetMouse()
local camera = game.Workspace.CurrentCamera
local RunService = game:GetService("RunService")

-- إعدادات الأيم بوت
local aimbotEnabled = false
local autoFire = false
local wallCheck = false
local fovRadius = 100
local fovVisible = true

-- [ إنشاء دائرة الـ FOV ]
local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 1
FOVCircle.Color = Color3.fromRGB(255, 255, 255)
FOVCircle.Filled = false
FOVCircle.Transparency = 1

-- [ الخانة الرئيسية - Main ]
local MainTab = Window:NewTab("Main 🏠")
local MainSection = MainTab:NewSection("Socials")
MainSection:NewButton("Discord Server", "اضغط لنسخ رابط السيرفر", function()
    setclipboard("https://discord.gg/k65qGKHmg")
    game.StarterGui:SetCore("SendNotification", {Title = "XtremeX", Text = "تم نسخ الرابط بنجاح! ✅"})
end)

-- [ خانة المميزات - Xtreme Features ]
local XTab = Window:NewTab("Xtreme Features 🔥")
local EspSection = XTab:NewSection("Visuals (ESP)")
local AimSection = XTab:NewSection("Aimbot & Combat")

-- 1. نظام الـ ESP (مربعات وخطوط حمراء)
EspSection:NewToggle("Enable ESP (Box & Line)", "كشف أماكن باللون الأحمر", function(state)
    _G.EspActive = state
end)

-- 2. نظام الـ Aimbot (على الرأس فقط)
AimSection:NewToggle("Aimbot (Head)", "تثبيت الأيم على الرأس فوراً", function(state)
    aimbotEnabled = state
end)

AimSection:NewToggle("Auto Fire", "إطلاق نار تلقائي عند كشف العدو", function(state)
    autoFire = state
end)

AimSection:NewToggle("Wall Check", "لا يثبت الأيم إذا كان العدو خلف جدار", function(state)
    wallCheck = state
end)

-- 3. إعدادات الـ FOV
AimSection:NewSlider("FOV Size", "تحكم في حجم دائرة الأيم", 500, 10, function(s)
    fovRadius = s
end)

AimSection:NewToggle("Show FOV", "إظهار/إخفاء دائرة الأيم", function(state)
    fovVisible = state
end)

-- [ منطق الـ Aimbot و الـ ESP ]
RunService.RenderStepped:Connect(function()
    -- تحديث دائرة الـ FOV
    FOVCircle.Radius = fovRadius
    FOVCircle.Visible = fovVisible
    FOVCircle.Position = Vector2.new(mouse.X, mouse.Y + 36)

    -- منطق الأيم بوت
    if aimbotEnabled then
        local target = nil
        local dist = fovRadius
        
        for _, v in pairs(game.Players:GetPlayers()) do
            if v ~= player and v.Character and v.Character:FindFirstChild("Head") then
                local head = v.Character.Head
                local pos, onScreen = camera:WorldToViewportPoint(head.Position)
                
                if onScreen then
                    local magnitude = (Vector2.new(pos.X, pos.Y) - Vector2.new(mouse.X, mouse.Y)).magnitude
                    if magnitude < dist then
                        -- فحص الجدار (Wall Check)
                        local ray = true
                        if wallCheck then
                            local parts = camera:GetPartsObscuringTarget({head.Position}, {player.Character, v.Character})
                            if #parts > 0 then ray = false end
                        end
                        
                        if ray then
                            target = head
                            dist = magnitude
                        end
                    end
                end
            end
        end
        
        if target then
            camera.CFrame = CFrame.new(camera.CFrame.Position, target.Position)
            if autoFire then
                mouse1click()
            end
        end
    end

    -- منطق الـ ESP (المربعات والخطوط)
    if _G.EspActive then
        for _, v in pairs(game.Players:GetPlayers()) do
            if v ~= player and v.Character and v.Character:FindFirstChild("HumanoidRootPart") then
                local hrp = v.Character.HumanoidRootPart
                -- إنشاء الخط (Tracer) والمربع إذا لم يكونوا موجودين
                if not hrp:FindFirstChild("XLine") then
                    local line = Instance.new("LineHandleAdornment", hrp)
                    line.Name = "XLine"
                    line.Length = 5000
                    line.Thickness = 2
                    line.Color3 = Color3.fromRGB(255, 0, 0)
                    line.AlwaysOnTop = true
                    line.ZIndex = 10
                    line.Adornee = hrp

                    local box = Instance.new("BoxHandleAdornment", hrp)
                    box.Name = "XBox"
                    box.Size = Vector3.new(4, 6, 0.5)
                    box.Color3 = Color3.fromRGB(255, 0, 0)
                    box.AlwaysOnTop = true
                    box.Transparency = 0.5
                    box.Adornee = hrp
                end
            end
        end
    else
        -- حذف الـ ESP عند الإغلاق
        for _, v in pairs(game.Players:GetPlayers()) do
            if v.Character and v.Character:FindFirstChild("HumanoidRootPart") then
                if v.Character.HumanoidRootPart:FindFirstChild("XLine") then v.Character.HumanoidRootPart.XLine:Destroy() end
                if v.Character.HumanoidRootPart:FindFirstChild("XBox") then v.Character.HumanoidRootPart.XBox:Destroy() end
            end
        end
    end
end)

