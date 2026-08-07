-- 加载Orion库
local OrionLib = loadstring(game:HttpGet("https://raw.githubusercontent.com/Qanuir/orion-ui/refs/heads/main/source.lua"))()

-- 创建主窗口
local Window = OrionLib:MakeWindow({
    Name = "北极星",
    HidePremium = false,
    SaveConfig = true,
    ConfigFolder = "MyScript"
})

-- 创建公告标签页
local AnnouncementTab = Window:MakeTab({
    Name = "公告",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

AnnouncementTab:AddLabel("════════════════════════")
AnnouncementTab:AddLabel("  欢 迎 使 用 北 极 星")
AnnouncementTab:AddLabel("════════════════════════")
AnnouncementTab:AddLabel("  本脚本由无数个日夜")
AnnouncementTab:AddLabel("  交错制作而成")
AnnouncementTab:AddLabel("  谢谢您的游玩！")
AnnouncementTab:AddLabel("════════════════════════")
AnnouncementTab:AddLabel("  ✨ 制作团队 ✨")
AnnouncementTab:AddLabel("════════════════════════")
AnnouncementTab:AddLabel("  主程序：开发者")
AnnouncementTab:AddLabel("  测试：测试团队")
AnnouncementTab:AddLabel("  美术：设计组")
AnnouncementTab:AddLabel("  特别感谢：所有玩家")
AnnouncementTab:AddLabel("════════════════════════")

-- ==================== 通用标签页 ====================
local GeneralTab = Window:MakeTab({
    Name = "通用",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

GeneralTab:AddLabel("════════════════════════")
GeneralTab:AddLabel("  功 能 列 表")
GeneralTab:AddLabel("════════════════════════")

local Player = game.Players.LocalPlayer
local Character = Player.Character or Player.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local Camera = workspace.CurrentCamera

local InfiniteJumpEnabled = false
local JumpConnection = nil
local CurrentWalkSpeed = 16
local SpeedMode = 1
local AutoJumpEnabled = false
local AutoJumpConnection = nil
local AutoJumpSpeed = 0.5
local AutoJumpTimer = 0
local CameraWallEnabled = false
local TouchFlingEnabled = false
local FlingPower = 100
local TouchConnection = nil
local SpinEnabled = false
local SpinSpeed = 0
local SpinSpeedMode = 1
local SpinSpeed2 = 0
local SpinConnection = nil
local NoFallDamageEnabled = false
local NoFallConnection = nil
local NoclipEnabled = false
local NoclipConnection = nil
local InstantInteractEnabled = false
local InstantInteractConnection = nil
local FirstPersonEnabled = false
local DeleteMode = false
local DeleteConnection = nil
local DeletedObjects = {}
local SelfFreezeEnabled = false
local SelfFreezeConnection = nil
local GhostModeEnabled = false
local GhostConnection = nil

Player.CharacterAdded:Connect(function(newChar)
    Character = newChar
    Humanoid = newChar:WaitForChild("Humanoid")
    if InfiniteJumpEnabled then
        Humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
    end
    if Humanoid and CurrentWalkSpeed then
        Humanoid.WalkSpeed = CurrentWalkSpeed
    end
    if SpinEnabled then
        SpinConnection = game:GetService("RunService").Heartbeat:Connect(function()
            if SpinEnabled and Character and Character:FindFirstChild("HumanoidRootPart") then
                local currentSpeed = (SpinSpeedMode == 2) and SpinSpeed2 or SpinSpeed
                Character.HumanoidRootPart.CFrame = Character.HumanoidRootPart.CFrame * CFrame.Angles(0, math.rad(currentSpeed), 0)
            end
        end)
    end
    if TouchFlingEnabled then
        SetupTouchFling()
    end
    if NoFallDamageEnabled then
        SetupNoFall()
    end
    if NoclipEnabled then
        SetupNoclip()
    end
end)

function SetupTouchFling()
    if TouchConnection then
        TouchConnection:Disconnect()
        TouchConnection = nil
    end
    if not TouchFlingEnabled then return end
    local char = Player.Character
    if not char then return end
    local rootPart = char:FindFirstChild("HumanoidRootPart")
    if not rootPart then return end
    TouchConnection = rootPart.Touched:Connect(function(hit)
        if not TouchFlingEnabled then return end
        if not hit or not hit.Parent then return end
        local targetChar = hit.Parent
        if not targetChar:FindFirstChild("Humanoid") then
            targetChar = hit.Parent.Parent
            if not targetChar or not targetChar:FindFirstChild("Humanoid") then
                return
            end
        end
        if targetChar == char then return end
        local targetPlayer = game.Players:GetPlayerFromCharacter(targetChar)
        if not targetPlayer or targetPlayer == Player then return end
        local root = targetChar:FindFirstChild("HumanoidRootPart")
        if root then
            local bv = Instance.new("BodyVelocity")
            bv.Velocity = Vector3.new(
                math.random(-FlingPower, FlingPower),
                math.random(FlingPower * 0.5, FlingPower * 1.5),
                math.random(-FlingPower, FlingPower)
            )
            bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
            bv.Parent = root
            game:GetService("Debris"):AddItem(bv, 0.5)
            print("甩飞了:", targetPlayer.Name)
        end
    end)
end

function SetupNoFall()
    if NoFallConnection then
        NoFallConnection:Disconnect()
        NoFallConnection = nil
    end
    if not NoFallDamageEnabled then return end
    NoFallConnection = game:GetService("RunService").Heartbeat:Connect(function()
        if NoFallDamageEnabled and Character and Character:FindFirstChild("Humanoid") then
            local humanoid = Character.Humanoid
            if humanoid and humanoid:GetState() == Enum.HumanoidStateType.FallingDown then
                humanoid:ChangeState(Enum.HumanoidStateType.Landed)
            end
        end
    end)
end

function SetupNoclip()
    if NoclipConnection then
        NoclipConnection:Disconnect()
        NoclipConnection = nil
    end
    if not NoclipEnabled then return end
    NoclipConnection = game:GetService("RunService").Heartbeat:Connect(function()
        if not NoclipEnabled then return end
        local char = Player.Character
        if not char then return end
        for _, part in pairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end)
end

function StartAutoJump()
    if AutoJumpConnection then
        AutoJumpConnection:Disconnect()
        AutoJumpConnection = nil
    end
    if AutoJumpEnabled then
        AutoJumpTimer = 0
        AutoJumpConnection = game:GetService("RunService").Heartbeat:Connect(function(deltaTime)
            if AutoJumpEnabled and Humanoid and Humanoid.Parent then
                AutoJumpTimer = AutoJumpTimer + deltaTime
                if Humanoid.FloorMaterial ~= Enum.Material.Air and AutoJumpTimer >= AutoJumpSpeed then
                    Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                    AutoJumpTimer = 0
                end
            end
        end)
    end
end

GeneralTab:AddToggle({
    Name = "无限跳跃",
    Default = false,
    Callback = function(Value)
        InfiniteJumpEnabled = Value
        if Value then
            Humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
            if not JumpConnection then
                JumpConnection = game:GetService("UserInputService").JumpRequest:Connect(function()
                    if InfiniteJumpEnabled and Humanoid and Humanoid.Parent then
                        Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                    end
                end)
            end
            print("无限跳跃已开启")
            OrionLib:MakeNotification({Name = "✅ 已开启", Content = "无限跳跃已开启", Image = "rbxassetid://4483345998", Time = 2})
        else
            if JumpConnection then
                JumpConnection:Disconnect()
                JumpConnection = nil
            end
            print("无限跳跃已关闭")
            OrionLib:MakeNotification({Name = "❌ 已关闭", Content = "无限跳跃已关闭", Image = "rbxassetid://4483345998", Time = 2})
        end
    end
})

GeneralTab:AddSlider({
    Name = "第一版移速 (上限360)",
    Min = 16,
    Max = 360,
    Default = 16,
    Color = Color3.fromRGB(100, 200, 255),
    Increment = 1,
    ValueName = "速度",
    Callback = function(Value)
        if SpeedMode == 1 then
            CurrentWalkSpeed = Value
            if Humanoid then
                Humanoid.WalkSpeed = Value
            end
            print("第一版移速已设为:", Value)
        end
    end
})

GeneralTab:AddSlider({
    Name = "第二版移速 (上限999)",
    Min = 16,
    Max = 999,
    Default = 16,
    Color = Color3.fromRGB(255, 200, 100),
    Increment = 1,
    ValueName = "速度",
    Callback = function(Value)
        if SpeedMode == 2 then
            CurrentWalkSpeed = Value
            if Humanoid then
                Humanoid.WalkSpeed = Value
            end
            print("第二版移速已设为:", Value)
        end
    end
})

GeneralTab:AddToggle({
    Name = "启用第二版移速",
    Default = false,
    Callback = function(Value)
        SpeedMode = Value and 2 or 1
        local mode = SpeedMode == 1 and "第一版移速" or "第二版移速"
        print("已切换到", mode)
        OrionLib:MakeNotification({Name = "🔄 已切换", Content = mode, Image = "rbxassetid://4483345998", Time = 2})
    end
})

GeneralTab:AddSlider({
    Name = "视野控制 (FOV)",
    Min = 70,
    Max = 120,
    Default = 70,
    Color = Color3.fromRGB(0, 255, 255),
    Increment = 1,
    ValueName = "°",
    Callback = function(Value)
        if Camera then
            Camera.FieldOfView = Value
            print("视野已设为:", Value, "°")
        end
    end
})

GeneralTab:AddButton({
    Name = "重置视野 (70°)",
    Callback = function()
        if Camera then
            Camera.FieldOfView = 70
            print("视野已重置为70°")
        end
    end
})

GeneralTab:AddToggle({
    Name = "凝固视角",
    Default = false,
    Callback = function(Value)
        CameraWallEnabled = Value
        if Camera then
            if Value then
                Camera.CameraType = Enum.CameraType.Scriptable
                print("凝固视角已开启")
                OrionLib:MakeNotification({Name = "✅ 已开启", Content = "凝固视角已开启", Image = "rbxassetid://4483345998", Time = 2})
            else
                Camera.CameraType = Enum.CameraType.Custom
                print("凝固视角已关闭")
                OrionLib:MakeNotification({Name = "❌ 已关闭", Content = "凝固视角已关闭", Image = "rbxassetid://4483345998", Time = 2})
            end
        end
    end
})

GeneralTab:AddToggle({
    Name = "自动跳跃",
    Default = false,
    Callback = function(Value)
        AutoJumpEnabled = Value
        if Value then
            StartAutoJump()
            print("自动跳跃已开启，间隔:", AutoJumpSpeed, "秒")
            OrionLib:MakeNotification({Name = "✅ 已开启", Content = "自动跳跃已开启", Image = "rbxassetid://4483345998", Time = 2})
        else
            if AutoJumpConnection then
                AutoJumpConnection:Disconnect()
                AutoJumpConnection = nil
            end
            print("自动跳跃已关闭")
            OrionLib:MakeNotification({Name = "❌ 已关闭", Content = "自动跳跃已关闭", Image = "rbxassetid://4483345998", Time = 2})
        end
    end
})

GeneralTab:AddSlider({
    Name = "自动跳跃速度",
    Min = 0.01,
    Max = 1,
    Default = 0.5,
    Color = Color3.fromRGB(255, 200, 0),
    Increment = 0.01,
    ValueName = "秒",
    Callback = function(Value)
        AutoJumpSpeed = Value
        print("自动跳跃间隔已设为:", Value, "秒")
        if AutoJumpEnabled then
            StartAutoJump()
        end
    end
})

GeneralTab:AddLabel("════════════════════════")
GeneralTab:AddLabel("  人 物 旋 转")
GeneralTab:AddLabel("════════════════════════")

GeneralTab:AddToggle({
    Name = "开启人物旋转",
    Default = false,
    Callback = function(Value)
        SpinEnabled = Value
        if Value then
            if SpinConnection then
                SpinConnection:Disconnect()
                SpinConnection = nil
            end
            SpinConnection = game:GetService("RunService").Heartbeat:Connect(function()
                if SpinEnabled and Character and Character:FindFirstChild("HumanoidRootPart") then
                    local currentSpeed = (SpinSpeedMode == 2) and SpinSpeed2 or SpinSpeed
                    Character.HumanoidRootPart.CFrame = Character.HumanoidRootPart.CFrame * CFrame.Angles(0, math.rad(currentSpeed), 0)
                end
            end)
            print("人物旋转已开启，速度:", (SpinSpeedMode == 2) and SpinSpeed2 or SpinSpeed)
            OrionLib:MakeNotification({Name = "✅ 已开启", Content = "人物旋转已开启", Image = "rbxassetid://4483345998", Time = 2})
        else
            if SpinConnection then
                SpinConnection:Disconnect()
                SpinConnection = nil
            end
            print("人物旋转已关闭")
            OrionLib:MakeNotification({Name = "❌ 已关闭", Content = "人物旋转已关闭", Image = "rbxassetid://4483345998", Time = 2})
        end
    end
})

GeneralTab:AddSlider({
    Name = "第一版旋转速度 (上限120)",
    Min = 0,
    Max = 120,
    Default = 0,
    Color = Color3.fromRGB(255, 100, 200),
    Increment = 1,
    ValueName = "°/秒",
    Callback = function(Value)
        SpinSpeed = Value
        print("第一版旋转速度已设为:", Value, "°/秒")
    end
})

GeneralTab:AddToggle({
    Name = "启用第二版旋转",
    Default = false,
    Callback = function(Value)
        SpinSpeedMode = Value and 2 or 1
        local mode = SpinSpeedMode == 1 and "第一版旋转" or "第二版旋转"
        print("已切换到", mode)
        OrionLib:MakeNotification({Name = "🔄 已切换", Content = mode, Image = "rbxassetid://4483345998", Time = 2})
    end
})

GeneralTab:AddSlider({
    Name = "第二版旋转速度 (上限999)",
    Min = 0,
    Max = 999,
    Default = 0,
    Color = Color3.fromRGB(200, 100, 255),
    Increment = 1,
    ValueName = "°/秒",
    Callback = function(Value)
        SpinSpeed2 = Value
        print("第二版旋转速度已设为:", Value, "°/秒")
    end
})

GeneralTab:AddLabel("════════════════════════")
GeneralTab:AddLabel("  触 碰 甩 飞")
GeneralTab:AddLabel("════════════════════════")

GeneralTab:AddToggle({
    Name = "触碰甩飞 (碰人就飞)",
    Default = false,
    Callback = function(Value)
        TouchFlingEnabled = Value
        if Value then
            SetupTouchFling()
            print("触碰甩飞已开启，力量:", FlingPower)
            OrionLib:MakeNotification({Name = "✅ 已开启", Content = "触碰甩飞已开启", Image = "rbxassetid://4483345998", Time = 2})
        else
            if TouchConnection then
                TouchConnection:Disconnect()
                TouchConnection = nil
            end
            print("触碰甩飞已关闭")
            OrionLib:MakeNotification({Name = "❌ 已关闭", Content = "触碰甩飞已关闭", Image = "rbxassetid://4483345998", Time = 2})
        end
    end
})

GeneralTab:AddSlider({
    Name = "甩飞力量",
    Min = 20,
    Max = 500,
    Default = 100,
    Color = Color3.fromRGB(255, 150, 0),
    Increment = 10,
    ValueName = "力量",
    Callback = function(Value)
        FlingPower = Value
        print("甩飞力量已设为:", Value)
    end
})

GeneralTab:AddLabel("════════════════════════")
GeneralTab:AddLabel("  穿 墙")
GeneralTab:AddLabel("════════════════════════")

GeneralTab:AddToggle({
    Name = "开启穿墙",
    Default = false,
    Callback = function(Value)
        NoclipEnabled = Value
        if Value then
            SetupNoclip()
            print("穿墙已开启")
            OrionLib:MakeNotification({Name = "✅ 已开启", Content = "穿墙已开启", Image = "rbxassetid://4483345998", Time = 2})
        else
            if NoclipConnection then
                NoclipConnection:Disconnect()
                NoclipConnection = nil
            end
            local char = Player.Character
            if char then
                for _, part in pairs(char:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = true
                    end
                end
            end
            print("穿墙已关闭")
            OrionLib:MakeNotification({Name = "❌ 已关闭", Content = "穿墙已关闭", Image = "rbxassetid://4483345998", Time = 2})
        end
    end
})

GeneralTab:AddLabel("════════════════════════")
GeneralTab:AddLabel("  防 摔 落 伤 害")
GeneralTab:AddLabel("════════════════════════")

GeneralTab:AddToggle({
    Name = "开启防摔落",
    Default = false,
    Callback = function(Value)
        NoFallDamageEnabled = Value
        if Value then
            SetupNoFall()
            print("防摔落已开启")
            OrionLib:MakeNotification({Name = "✅ 已开启", Content = "防摔落已开启", Image = "rbxassetid://4483345998", Time = 2})
        else
            if NoFallConnection then
                NoFallConnection:Disconnect()
                NoFallConnection = nil
            end
            print("防摔落已关闭")
            OrionLib:MakeNotification({Name = "❌ 已关闭", Content = "防摔落已关闭", Image = "rbxassetid://4483345998", Time = 2})
        end
    end
})

GeneralTab:AddLabel("════════════════════════")
GeneralTab:AddLabel("  秒 互 动")
GeneralTab:AddLabel("════════════════════════")

GeneralTab:AddToggle({
    Name = "开启秒互动",
    Default = false,
    Callback = function(Value)
        InstantInteractEnabled = Value
        if Value then
            if InstantInteractConnection then
                InstantInteractConnection:Disconnect()
                InstantInteractConnection = nil
            end
            InstantInteractConnection = game:GetService("RunService").Heartbeat:Connect(function()
                if not InstantInteractEnabled then return end
                local playerGui = Player:FindFirstChild("PlayerGui")
                if not playerGui then return end
                for _, gui in pairs(playerGui:GetDescendants()) do
                    if gui:IsA("Frame") and gui.Name:lower():find("progress") then
                        pcall(function()
                            gui.Size = UDim2.new(1, 0, 1, 0)
                        end)
                    end
                    if gui:IsA("TextButton") and gui.Visible then
                        local text = gui.Text or ""
                        if text:lower():find("互动") or text:lower():find("拾取") or text:lower():find("获取") then
                            pcall(function()
                                gui:FireServer()
                            end)
                        end
                    end
                end
                pcall(function()
                    local replicatedStorage = game:GetService("ReplicatedStorage")
                    local remote = replicatedStorage:FindFirstChild("InteractRemote")
                    if remote then
                        remote:FireServer()
                    end
                end)
            end)
            print("秒互动已开启")
            OrionLib:MakeNotification({Name = "✅ 已开启", Content = "秒互动已开启", Image = "rbxassetid://4483345998", Time = 2})
        else
            if InstantInteractConnection then
                InstantInteractConnection:Disconnect()
                InstantInteractConnection = nil
            end
            print("秒互动已关闭")
            OrionLib:MakeNotification({Name = "❌ 已关闭", Content = "秒互动已关闭", Image = "rbxassetid://4483345998", Time = 2})
        end
    end
})

GeneralTab:AddLabel("════════════════════════")
GeneralTab:AddLabel("  强 制 视 角")
GeneralTab:AddLabel("════════════════════════")

GeneralTab:AddToggle({
    Name = "开启强制第一人称",
    Default = false,
    Callback = function(Value)
        FirstPersonEnabled = Value
        if Value then
            Player.CameraMode = Enum.CameraMode.LockFirstPerson
            print("已切换到强制第一人称")
            OrionLib:MakeNotification({Name = "✅ 已开启", Content = "强制第一人称已开启", Image = "rbxassetid://4483345998", Time = 2})
        else
            Player.CameraMode = Enum.CameraMode.Classic
            print("已切换回第三人称")
            OrionLib:MakeNotification({Name = "❌ 已关闭", Content = "已切换回第三人称", Image = "rbxassetid://4483345998", Time = 2})
        end
    end
})

GeneralTab:AddButton({
    Name = "恢复默认视角 (第三人称)",
    Callback = function()
        Player.CameraMode = Enum.CameraMode.Classic
        FirstPersonEnabled = false
        print("已恢复第三人称")
        OrionLib:MakeNotification({Name = "🔄 已恢复", Content = "已恢复第三人称视角", Image = "rbxassetid://4483345998", Time = 2})
    end
})

GeneralTab:AddLabel("════════════════════════")
GeneralTab:AddLabel("  删 除 / 恢 复 建 筑")
GeneralTab:AddLabel("════════════════════════")

GeneralTab:AddToggle({
    Name = "开启删除模式 (点击建筑删除)",
    Default = false,
    Callback = function(Value)
        DeleteMode = Value
        if Value then
            local Mouse = Player:GetMouse()
            DeleteConnection = Mouse.Button1Down:Connect(function()
                if not DeleteMode then return end
                local target = Mouse.Target
                if not target then return end
                if target:FindFirstAncestorOfClass("Model") then
                    local model = target:FindFirstAncestorOfClass("Model")
                    if model and model:FindFirstChild("Humanoid") then
                        print("不能删除玩家角色")
                        return
                    end
                end
                if target.Name:lower():find("terrain") then
                    print("不能删除地形")
                    return
                end
                local objToDelete = target
                if target.Parent and target.Parent:IsA("Model") then
                    objToDelete = target.Parent
                end
                table.insert(DeletedObjects, {
                    Object = objToDelete,
                    Parent = objToDelete.Parent,
                    Name = objToDelete.Name,
                    CFrame = objToDelete:IsA("BasePart") and objToDelete.CFrame or nil
                })
                pcall(function()
                    objToDelete:Destroy()
                    print("已删除:", objToDelete.Name)
                    OrionLib:MakeNotification({Name = "🗑️ 已删除", Content = objToDelete.Name, Image = "rbxassetid://4483345998", Time = 1})
                end)
            end)
            print("删除模式已开启，点击建筑删除")
            OrionLib:MakeNotification({Name = "✅ 已开启", Content = "删除模式已开启，点击建筑删除", Image = "rbxassetid://4483345998", Time = 2})
        else
            if DeleteConnection then
                DeleteConnection:Disconnect()
                DeleteConnection = nil
            end
            print("删除模式已关闭")
            OrionLib:MakeNotification({Name = "❌ 已关闭", Content = "删除模式已关闭", Image = "rbxassetid://4483345998", Time = 2})
        end
    end
})

GeneralTab:AddButton({
    Name = "一键恢复建筑物",
    Callback = function()
        local count = 0
        for _, data in pairs(DeletedObjects) do
            pcall(function()
                local newObj = Instance.new(data.Object.ClassName or "Model")
                newObj.Name = data.Name
                newObj.Parent = data.Parent or workspace
                if data.CFrame and newObj:IsA("BasePart") then
                    newObj.CFrame = data.CFrame
                end
                count = count + 1
            end)
        end
        DeletedObjects = {}
        print("已恢复:", count, "个建筑")
        OrionLib:MakeNotification({Name = "🔄 已恢复", Content = "已恢复 " .. count .. " 个建筑", Image = "rbxassetid://4483345998", Time = 2})
    end
})

GeneralTab:AddButton({
    Name = "清空删除记录",
    Callback = function()
        DeletedObjects = {}
        print("删除记录已清空")
        OrionLib:MakeNotification({Name = "🗑️ 已清空", Content = "删除记录已清空", Image = "rbxassetid://4483345998", Time = 2})
    end
})

GeneralTab:AddLabel("════════════════════════")
GeneralTab:AddLabel("  自 己 定 格")
GeneralTab:AddLabel("════════════════════════")

GeneralTab:AddToggle({
    Name = "开启自己定格",
    Default = false,
    Callback = function(Value)
        SelfFreezeEnabled = Value
        if Value then
            if SelfFreezeConnection then
                SelfFreezeConnection:Disconnect()
                SelfFreezeConnection = nil
            end
            SelfFreezeConnection = game:GetService("RunService").Heartbeat:Connect(function()
                if not SelfFreezeEnabled then return end
                local char = Player.Character
                if not char then return end
                local humanoid = char:FindFirstChild("Humanoid")
                local rootPart = char:FindFirstChild("HumanoidRootPart")
                if not humanoid or not rootPart then return end
                humanoid.PlatformStand = true
                pcall(function()
                    humanoid.WalkSpeed = 0
                    humanoid.JumpPower = 0
                end)
                rootPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                rootPart.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
            end)
            print("自己定格已开启")
            OrionLib:MakeNotification({Name = "✅ 已开启", Content = "自己定格已开启", Image = "rbxassetid://4483345998", Time = 2})
        else
            if SelfFreezeConnection then
                SelfFreezeConnection:Disconnect()
                SelfFreezeConnection = nil
            end
            local char = Player.Character
            if char then
                local humanoid = char:FindFirstChild("Humanoid")
                if humanoid then
                    humanoid.PlatformStand = false
                    pcall(function()
                        humanoid.WalkSpeed = 16
                        humanoid.JumpPower = 50
                    end)
                end
            end
            print("自己定格已关闭")
            OrionLib:MakeNotification({Name = "❌ 已关闭", Content = "自己定格已关闭", Image = "rbxassetid://4483345998", Time = 2})
        end
    end
})

GeneralTab:AddLabel("════════════════════════")
GeneralTab:AddLabel("  隐 身（视 角 分 离）")
GeneralTab:AddLabel("════════════════════════")

GeneralTab:AddToggle({
    Name = "开启隐身（视角分离）",
    Default = false,
    Callback = function(Value)
        GhostModeEnabled = Value
        if Value then
            local char = Player.Character
            if not char then return end
            local rootPart = char:FindFirstChild("HumanoidRootPart")
            if not rootPart then return end
            local camera = workspace.CurrentCamera
            local camPos = camera.CFrame
            local farAway = Vector3.new(99999, 99999, 99999)
            rootPart.CFrame = CFrame.new(farAway)
            local humanoid = char:FindFirstChild("Humanoid")
            if humanoid then
                humanoid.PlatformStand = true
            end
            if GhostConnection then
                GhostConnection:Disconnect()
                GhostConnection = nil
            end
            GhostConnection = game:GetService("RunService").RenderStepped:Connect(function()
                if not GhostModeEnabled then return end
                camera.CFrame = camPos
            end)
            print("隐身已开启，视角留在原地")
            OrionLib:MakeNotification({Name = "👻 已开启", Content = "隐身已开启，视角留在原地", Image = "rbxassetid://4483345998", Time = 2})
        else
            if GhostConnection then
                GhostConnection:Disconnect()
                GhostConnection = nil
            end
            local char = Player.Character
            if char then
                local rootPart = char:FindFirstChild("HumanoidRootPart")
                if rootPart then
                    rootPart.CFrame = CFrame.new(0, 10, 0)
                end
                local humanoid = char:FindFirstChild("Humanoid")
                if humanoid then
                    humanoid.PlatformStand = false
                end
            end
            local camera = workspace.CurrentCamera
            camera.CFrame = CFrame.new(0, 10, 0)
            print("隐身已关闭，角色已返回")
            OrionLib:MakeNotification({Name = "❌ 已关闭", Content = "隐身已关闭，角色已返回", Image = "rbxassetid://4483345998", Time = 2})
        end
    end
})

GeneralTab:AddLabel("════════════════════════")
GeneralTab:AddLabel("  重 生")
GeneralTab:AddLabel("════════════════════════")

GeneralTab:AddButton({
    Name = "立即重生 (自杀)",
    Callback = function()
        local Player = game.Players.LocalPlayer
        local Character = Player.Character
        if Character then
            local Humanoid = Character:FindFirstChild("Humanoid")
            if Humanoid then
                Humanoid.Health = 0
                print("已重生")
                OrionLib:MakeNotification({Name = "🔄 已重生", Content = "角色已重生", Image = "rbxassetid://4483345998", Time = 2})
            else
                print("找不到 Humanoid")
            end
        else
            print("找不到角色")
        end
    end
})

GeneralTab:AddButton({
    Name = "强力甩飞 (Ultimate Fling GUI)",
    Callback = function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/K1LAS1K/Ultimate-Fling-GUI/main/flingscript.lua"))()
        print("强力甩飞已加载")
    end
})

GeneralTab:AddButton({
    Name = "全能甩飞 (Universal Fling GUI)",
    Callback = function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/nvkob1/rbxscripts/refs/heads/main/FlingGUI/FlingGUI.lua"))()
        print("全能甩飞已加载")
    end
})

-- ==================== 飞行标签页 ====================
local FlyTab = Window:MakeTab({
    Name = "飞行",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

FlyTab:AddLabel("════════════════════════")
FlyTab:AddLabel("  飞 行 模 式")
FlyTab:AddLabel("════════════════════════")

FlyTab:AddButton({
    Name = "祖国人飞行 (汉化)",
    Callback = function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/kongbaNB/-/refs/heads/main/祖国人汉化"))()
        print("祖国人飞行已启动")
    end
})

FlyTab:AddButton({
    Name = "Akbarshox 飞行 V3",
    Callback = function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/Administration1boo/solid-octo-succotash/refs/heads/main/Akbarshox%20Fly%20V3%E2%9A%A1"))()
        print("Akbarshox V3 飞行已执行")
    end
})

FlyTab:AddLabel("════════════════════════")
FlyTab:AddLabel("  操 作 说 明")
FlyTab:AddLabel("  祖国人：按提示操作")
FlyTab:AddLabel("  Akbarshox V3：按提示操作")
FlyTab:AddLabel("════════════════════════")-- ==================== 人物透视标签页 ====================
local ESPTab = Window:MakeTab({
    Name = "人物透视",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

ESPTab:AddLabel("════════════════════════")
ESPTab:AddLabel("  人 物 透 视")
ESPTab:AddLabel("════════════════════════")

local Player = game.Players.LocalPlayer
local Camera = workspace.CurrentCamera
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local HighlightEnabled = false
local TracerEnabled = false
local NameEnabled = false
local DistEnabled = false
local ESPTeamCheck = false
local Box2DEnabled = false

local ESPObjects = {}
local ESPConnections = {}
local Box2DObjects = {}
local Box2DConnections = {}

local function ClearESP()
    for _, obj in pairs(ESPObjects) do
        pcall(function() obj:Destroy() end)
    end
    ESPObjects = {}
    for _, conn in pairs(ESPConnections) do
        pcall(function() conn:Disconnect() end)
    end
    ESPConnections = {}
end

local function ClearBox2D()
    for _, obj in pairs(Box2DObjects) do
        pcall(function() obj:Destroy() end)
    end
    Box2DObjects = {}
    for _, conn in pairs(Box2DConnections) do
        pcall(function() conn:Disconnect() end)
    end
    Box2DConnections = {}
end

local function GetColor(target)
    if ESPTeamCheck and target.Team == Player.Team then
        return Color3.fromRGB(0, 100, 255)
    end
    return Color3.fromRGB(255, 0, 0)
end

local function CreateBox2DForPlayer(target)
    if target == Player then return end
    
    local function SetupCharacter(character)
        if not character then return end
        local hrp = character:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        if hrp:FindFirstChild("WindBoxESP") then return end
        
        local bbGui = Instance.new("BillboardGui")
        bbGui.Name = "WindBoxESP"
        bbGui.Adornee = hrp
        bbGui.Size = UDim2.new(4.5, 0, 6, 0)
        bbGui.AlwaysOnTop = true
        bbGui.Enabled = Box2DEnabled
        bbGui.Parent = hrp
        
        local boxFrame = Instance.new("Frame")
        boxFrame.Size = UDim2.new(1, 0, 1, 0)
        boxFrame.BackgroundTransparency = 1
        boxFrame.BorderSizePixel = 0
        boxFrame.Parent = bbGui
        
        local boxStroke = Instance.new("UIStroke")
        boxStroke.Color = Color3.fromRGB(0, 229, 255)
        boxStroke.Thickness = 1.8
        boxStroke.Parent = boxFrame
        
        local nameLabel = Instance.new("TextLabel")
        nameLabel.Text = target.Name
        nameLabel.Font = Enum.Font.GothamBold
        nameLabel.TextSize = 11
        nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        nameLabel.Position = UDim2.new(0, 0, 0, -16)
        nameLabel.Size = UDim2.new(1, 0, 0, 14)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Parent = boxFrame
        
        table.insert(Box2DObjects, bbGui)
    end
    
    if target.Character then SetupCharacter(target.Character) end
    local conn = target.CharacterAdded:Connect(SetupCharacter)
    table.insert(Box2DConnections, conn)
end

local function UpdateBox2D()
    ClearBox2D()
    if not Box2DEnabled then return end
    
    for _, target in pairs(Players:GetPlayers()) do
        if target ~= Player then
            CreateBox2DForPlayer(target)
        end
    end
end

local function UpdateESP()
    ClearESP()
    if not HighlightEnabled and not TracerEnabled and not NameEnabled and not DistEnabled then
        return
    end

    for _, target in pairs(Players:GetPlayers()) do
        if target == Player then continue end
        local targetChar = target.Character
        if not targetChar or not targetChar:FindFirstChild("HumanoidRootPart") then
            continue
        end
        
        local rootPart = targetChar.HumanoidRootPart
        local color = GetColor(target)
        
        if HighlightEnabled then
            local highlight = Instance.new("Highlight")
            highlight.Adornee = targetChar
            highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            highlight.FillColor = color
            highlight.FillTransparency = 0.5
            highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
            highlight.OutlineTransparency = 0
            highlight.Parent = targetChar
            table.insert(ESPObjects, highlight)
        end
        
        if NameEnabled or DistEnabled then
            local billboard = Instance.new("BillboardGui")
            billboard.Size = UDim2.new(0, 150, 0, 40)
            billboard.StudsOffset = Vector3.new(0, 3, 0)
            billboard.AlwaysOnTop = true
            billboard.Parent = rootPart
            
            if NameEnabled then
                local nameLabel = Instance.new("TextLabel")
                nameLabel.Size = UDim2.new(1, 0, 0.5, 0)
                nameLabel.Position = UDim2.new(0, 0, 0, 0)
                nameLabel.BackgroundTransparency = 1
                nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
                nameLabel.Text = target.Name
                nameLabel.TextScaled = true
                nameLabel.Font = Enum.Font.SourceSansBold
                nameLabel.Parent = billboard
            end
            
            if DistEnabled then
                local distLabel = Instance.new("TextLabel")
                distLabel.Size = UDim2.new(1, 0, 0.5, 0)
                distLabel.Position = UDim2.new(0, 0, 0.5, 0)
                distLabel.BackgroundTransparency = 1
                distLabel.TextColor3 = Color3.fromRGB(255, 255, 0)
                distLabel.Text = "0m"
                distLabel.TextScaled = true
                distLabel.Font = Enum.Font.SourceSans
                distLabel.Parent = billboard
                
                local conn = RunService.Heartbeat:Connect(function()
                    if not DistEnabled then
                        if billboard then billboard.Enabled = false end
                        return
                    end
                    local localChar = Player.Character
                    local targetChar = target.Character
                    if not localChar or not targetChar then
                        if billboard then billboard.Enabled = false end
                        return
                    end
                    local localRoot = localChar:FindFirstChild("HumanoidRootPart")
                    local targetRoot = targetChar:FindFirstChild("HumanoidRootPart")
                    if not localRoot or not targetRoot then
                        if billboard then billboard.Enabled = false end
                        return
                    end
                    local dist = math.floor((targetRoot.Position - localRoot.Position).Magnitude)
                    if distLabel then
                        distLabel.Text = dist .. "m"
                    end
                end)
                table.insert(ESPConnections, conn)
            end
            table.insert(ESPObjects, billboard)
        end
        
        if TracerEnabled then
            local tracer = Drawing.new("Line")
            tracer.Thickness = 1.5
            tracer.Transparency = 1
            tracer.Visible = false
            table.insert(ESPObjects, tracer)
            
            local conn = RunService.RenderStepped:Connect(function()
                if not TracerEnabled then
                    tracer.Visible = false
                    return
                end
                local localChar = Player.Character
                local targetChar = target.Character
                if not localChar or not targetChar then
                    tracer.Visible = false
                    return
                end
                local localRoot = localChar:FindFirstChild("HumanoidRootPart")
                local targetRoot = targetChar:FindFirstChild("HumanoidRootPart")
                if not localRoot or not targetRoot then
                    tracer.Visible = false
                    return
                end
                local localPos, localOn = Camera:WorldToViewportPoint(localRoot.Position)
                local targetPos, targetOn = Camera:WorldToViewportPoint(targetRoot.Position)
                if localOn and targetOn then
                    tracer.From = Vector2.new(localPos.X, localPos.Y)
                    tracer.To = Vector2.new(targetPos.X, targetPos.Y)
                    tracer.Color = GetColor(target)
                    tracer.Visible = true
                else
                    tracer.Visible = false
                end
            end)
            table.insert(ESPConnections, conn)
        end
    end
end

Players.PlayerAdded:Connect(function(target)
    if HighlightEnabled or TracerEnabled or NameEnabled or DistEnabled then
        task.wait(0.5)
        UpdateESP()
    end
    if Box2DEnabled then
        task.wait(0.5)
        CreateBox2DForPlayer(target)
    end
end)

Players.PlayerRemoving:Connect(function()
    UpdateESP()
    if Box2DEnabled then
        UpdateBox2D()
    end
end)

for _, target in pairs(Players:GetPlayers()) do
    if target ~= Player then
        target.CharacterAdded:Connect(function()
            task.wait(0.5)
            UpdateESP()
            if Box2DEnabled then
                UpdateBox2D()
            end
        end)
    end
end

ESPTab:AddToggle({
    Name = "2D方框 (BillboardGui)",
    Default = false,
    Callback = function(Value)
        Box2DEnabled = Value
        if Value then
            UpdateBox2D()
            print("2D方框已开启")
            OrionLib:MakeNotification({Name = "✅ 已开启", Content = "2D方框已开启", Image = "rbxassetid://4483345998", Time = 2})
        else
            ClearBox2D()
            print("2D方框已关闭")
            OrionLib:MakeNotification({Name = "❌ 已关闭", Content = "2D方框已关闭", Image = "rbxassetid://4483345998", Time = 2})
        end
    end
})

ESPTab:AddToggle({
    Name = "高亮 (Highlight)",
    Default = false,
    Callback = function(Value)
        HighlightEnabled = Value
        UpdateESP()
        print("高亮:", Value and "已开启" or "已关闭")
    end
})

ESPTab:AddToggle({
    Name = "射线 (Tracer)",
    Default = false,
    Callback = function(Value)
        TracerEnabled = Value
        UpdateESP()
        print("射线:", Value and "已开启" or "已关闭")
    end
})

ESPTab:AddToggle({
    Name = "显示名字",
    Default = false,
    Callback = function(Value)
        NameEnabled = Value
        UpdateESP()
        print("显示名字:", Value and "已开启" or "已关闭")
    end
})

ESPTab:AddToggle({
    Name = "显示距离",
    Default = false,
    Callback = function(Value)
        DistEnabled = Value
        UpdateESP()
        print("显示距离:", Value and "已开启" or "已关闭")
    end
})

ESPTab:AddToggle({
    Name = "队伍检测 (队友蓝/敌人红)",
    Default = false,
    Callback = function(Value)
        ESPTeamCheck = Value
        UpdateESP()
        print("队伍检测:", Value and "已开启" or "已关闭")
    end
})

ESPTab:AddButton({
    Name = "刷新人物透视",
    Callback = function()
        UpdateESP()
        UpdateBox2D()
        print("人物透视已刷新")
    end
})

ESPTab:AddLabel("════════════════════════")
ESPTab:AddLabel("  说 明")
ESPTab:AddLabel("  2D方框：青蓝色边框")
ESPTab:AddLabel("  高亮：玩家身上发光")
ESPTab:AddLabel("  射线：指向玩家")
ESPTab:AddLabel("  名字+距离：头顶显示")
ESPTab:AddLabel("  每个功能独立开关")
ESPTab:AddLabel("════════════════════════")

-- ==================== 物品透视标签页 ====================
local ItemTab = Window:MakeTab({
    Name = "物品透视",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

ItemTab:AddLabel("════════════════════════")
ItemTab:AddLabel("  物 品 透 视")
ItemTab:AddLabel("════════════════════════")

local ItemHighlightEnabled = false
local ItemNameEnabled = false
local ItemDistEnabled = false
local DoorHighlightEnabled = false
local ItemObjects = {}
local ItemConnections = {}

local function ClearItemESP()
    for _, obj in pairs(ItemObjects) do
        pcall(function() obj:Destroy() end)
    end
    ItemObjects = {}
    for _, conn in pairs(ItemConnections) do
        pcall(function() conn:Disconnect() end)
    end
    ItemConnections = {}
end

local function IsDoor(obj)
    if not obj then return false end
    local name = obj.Name:lower()
    if name:find("door") or name:find("门") then
        return true
    end
    if obj:IsA("Model") then
        for _, child in pairs(obj:GetChildren()) do
            if child:IsA("BasePart") and (child.Name:lower():find("door") or child.Name:lower():find("门")) then
                return true
            end
        end
    end
    return false
end

local function GetDoorRoot(door)
    if door:IsA("BasePart") then
        return door
    end
    local root = door:FindFirstChildWhichIsA("BasePart")
    if root then
        return root
    end
    return door
end

local function IsDroppedItem(item)
    if not item then return false end
    if item:IsA("BasePart") or item:IsA("Tool") then
        if item:FindFirstAncestorOfClass("Model") then
            local model = item:FindFirstAncestorOfClass("Model")
            if model and model:FindFirstChild("Humanoid") then
                return false
            end
        end
        if item.Parent == workspace then
            return false
        end
        return true
    end
    return false
end

local function GetItemName(item)
    if item:IsA("Tool") then
        return item.Name
    elseif item:IsA("BasePart") and item.Parent then
        if item.Parent:IsA("Tool") then
            return item.Parent.Name
        end
        return item.Name
    end
    return "物品"
end

local function UpdateItemESP()
    ClearItemESP()
    if not ItemHighlightEnabled and not ItemNameEnabled and not ItemDistEnabled and not DoorHighlightEnabled then
        return
    end
    
    if DoorHighlightEnabled then
        for _, obj in pairs(workspace:GetDescendants()) do
            if IsDoor(obj) then
                local rootPart = GetDoorRoot(obj)
                if rootPart and rootPart:IsA("BasePart") then
                    local highlight = Instance.new("Highlight")
                    highlight.Adornee = obj
                    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    highlight.FillColor = Color3.fromRGB(0, 255, 150)
                    highlight.FillTransparency = 0.3
                    highlight.OutlineColor = Color3.fromRGB(0, 255, 200)
                    highlight.OutlineTransparency = 0
                    highlight.Parent = obj
                    table.insert(ItemObjects, highlight)
                    
                    local nameGui = Instance.new("BillboardGui")
                    nameGui.Adornee = rootPart
                    nameGui.Size = UDim2.new(0, 120, 0, 20)
                    nameGui.StudsOffset = Vector3.new(0, 2, 0)
                    nameGui.AlwaysOnTop = true
                    nameGui.Parent = rootPart
                    
                    local label = Instance.new("TextLabel")
                    label.Size = UDim2.new(1, 0, 1, 0)
                    label.BackgroundTransparency = 1
                    label.TextColor3 = Color3.fromRGB(0, 255, 150)
                    label.Text = "🚪 " .. obj.Name
                    label.TextScaled = true
                    label.Font = Enum.Font.SourceSansBold
                    label.Parent = nameGui
                    table.insert(ItemObjects, nameGui)
                end
            end
        end
    end
    
    for _, obj in pairs(workspace:GetDescendants()) do
        if IsDroppedItem(obj) then
            local rootPart = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart")
            if not rootPart then continue end
            
            if ItemHighlightEnabled then
                local highlight = Instance.new("Highlight")
                highlight.Adornee = obj
                highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                highlight.FillColor = Color3.fromRGB(255, 255, 0)
                highlight.FillTransparency = 0.3
                highlight.OutlineColor = Color3.fromRGB(255, 200, 0)
                highlight.OutlineTransparency = 0
                highlight.Parent = obj
                table.insert(ItemObjects, highlight)
            end
            
            if ItemNameEnabled or ItemDistEnabled then
                local billboard = Instance.new("BillboardGui")
                billboard.Size = UDim2.new(0, 120, 0, 30)
                billboard.StudsOffset = Vector3.new(0, 2, 0)
                billboard.AlwaysOnTop = true
                billboard.Parent = rootPart
                
                if ItemNameEnabled then
                    local nameLabel = Instance.new("TextLabel")
                    nameLabel.Size = UDim2.new(1, 0, 0.5, 0)
                    nameLabel.Position = UDim2.new(0, 0, 0, 0)
                    nameLabel.BackgroundTransparency = 1
                    nameLabel.TextColor3 = Color3.fromRGB(255, 255, 0)
                    nameLabel.Text = GetItemName(obj)
                    nameLabel.TextScaled = true
                    nameLabel.Font = Enum.Font.SourceSansBold
                    nameLabel.Parent = billboard
                end
                
                if ItemDistEnabled then
                    local distLabel = Instance.new("TextLabel")
                    distLabel.Size = UDim2.new(1, 0, 0.5, 0)
                    distLabel.Position = UDim2.new(0, 0, 0.5, 0)
                    distLabel.BackgroundTransparency = 1
                    distLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
                    distLabel.Text = "0m"
                    distLabel.TextScaled = true
                    distLabel.Font = Enum.Font.SourceSans
                    distLabel.Parent = billboard
                    
                    local conn = game:GetService("RunService").Heartbeat:Connect(function()
                        if not ItemDistEnabled or not billboard then
                            if billboard then billboard.Enabled = false end
                            return
                        end
                        local localChar = Player.Character
                        if not localChar then return end
                        local localRoot = localChar:FindFirstChild("HumanoidRootPart")
                        if not localRoot then return end
                        local targetRoot = rootPart
                        if not targetRoot then return end
                        local dist = math.floor((targetRoot.Position - localRoot.Position).Magnitude)
                        if distLabel then
                            distLabel.Text = dist .. "m"
                        end
                    end)
                    table.insert(ItemConnections, conn)
                end
                table.insert(ItemObjects, billboard)
            end
        end
    end
end

ItemTab:AddToggle({
    Name = "门透视",
    Default = false,
    Callback = function(Value)
        DoorHighlightEnabled = Value
        UpdateItemESP()
        print("门透视:", Value and "已开启" or "已关闭")
    end
})

ItemTab:AddToggle({
    Name = "物品高亮",
    Default = false,
    Callback = function(Value)
        ItemHighlightEnabled = Value
        UpdateItemESP()
        print("物品高亮:", Value and "已开启" or "已关闭")
    end
})

ItemTab:AddToggle({
    Name = "显示物品名称",
    Default = false,
    Callback = function(Value)
        ItemNameEnabled = Value
        UpdateItemESP()
        print("显示物品名称:", Value and "已开启" or "已关闭")
    end
})

ItemTab:AddToggle({
    Name = "显示物品距离",
    Default = false,
    Callback = function(Value)
        ItemDistEnabled = Value
        UpdateItemESP()
        print("显示物品距离:", Value and "已开启" or "已关闭")
    end
})

ItemTab:AddButton({
    Name = "刷新物品透视",
    Callback = function()
        UpdateItemESP()
        print("物品透视已刷新")
    end
})

ItemTab:AddLabel("════════════════════════")
ItemTab:AddLabel("  说 明")
ItemTab:AddLabel("  门透视：绿色高亮标记门")
ItemTab:AddLabel("  物品高亮：黄色发光标记")
ItemTab:AddLabel("  名称：显示物品名字")
ItemTab:AddLabel("  距离：显示离你多远")
ItemTab:AddLabel("════════════════════════")-- ==================== NPC透视标签页 ====================
local NPCTab = Window:MakeTab({
    Name = "NPC透视",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

NPCTab:AddLabel("════════════════════════")
NPCTab:AddLabel("  NPC 透 视")
NPCTab:AddLabel("════════════════════════")

local Player = game.Players.LocalPlayer
local Camera = workspace.CurrentCamera
local RunService = game:GetService("RunService")

local NPCBoxEnabled = false
local NPCTracerEnabled = false
local NPCNameEnabled = false
local NPCDistEnabled = false

local NPCObjects = {}
local NPCConnections = {}

local function IsNPC(model)
    if not model or not model:IsA("Model") then return false end
    if game.Players:GetPlayerFromCharacter(model) then return false end
    if model == Player.Character then return false end
    if model:FindFirstChild("Humanoid") then
        return true
    end
    return false
end

local function ClearNPCESP()
    for _, obj in pairs(NPCObjects) do
        pcall(function() obj:Destroy() end)
    end
    NPCObjects = {}
    for _, conn in pairs(NPCConnections) do
        pcall(function() conn:Disconnect() end)
    end
    NPCConnections = {}
end

local function GetNPCRoot(npc)
    local root = npc:FindFirstChild("HumanoidRootPart")
    if root then return root end
    root = npc:FindFirstChild("Head")
    if root then return root end
    root = npc:FindFirstChild("Torso")
    if root then return root end
    for _, part in pairs(npc:GetChildren()) do
        if part:IsA("BasePart") then
            return part
        end
    end
    return nil
end

local function CreateNPCESP(npc)
    if not IsNPC(npc) then return end
    local rootPart = GetNPCRoot(npc)
    if not rootPart then return end
    
    if NPCBoxEnabled then
        if not npc:FindFirstChild("NPCBoxESP") then
            local bbGui = Instance.new("BillboardGui")
            bbGui.Name = "NPCBoxESP"
            bbGui.Adornee = rootPart
            bbGui.Size = UDim2.new(4.5, 0, 6, 0)
            bbGui.AlwaysOnTop = true
            bbGui.Parent = rootPart
            
            local boxFrame = Instance.new("Frame")
            boxFrame.Size = UDim2.new(1, 0, 1, 0)
            boxFrame.BackgroundTransparency = 1
            boxFrame.BorderSizePixel = 0
            boxFrame.Parent = bbGui
            
            local boxStroke = Instance.new("UIStroke")
            boxStroke.Color = Color3.fromRGB(255, 200, 0)
            boxStroke.Thickness = 1.8
            boxStroke.Parent = boxFrame
            
            table.insert(NPCObjects, bbGui)
        end
    end
    
    if NPCNameEnabled then
        local nameGui = Instance.new("BillboardGui")
        nameGui.Name = "NPCNameESP"
        nameGui.Adornee = rootPart
        nameGui.Size = UDim2.new(0, 150, 0, 20)
        nameGui.StudsOffset = Vector3.new(0, 3.5, 0)
        nameGui.AlwaysOnTop = true
        nameGui.Parent = rootPart
        
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.TextColor3 = Color3.fromRGB(255, 200, 0)
        label.Text = npc.Name
        label.TextScaled = true
        label.Font = Enum.Font.SourceSansBold
        label.Parent = nameGui
        
        table.insert(NPCObjects, nameGui)
    end
    
    if NPCDistEnabled then
        local distGui = Instance.new("BillboardGui")
        distGui.Name = "NPCDistESP"
        distGui.Adornee = rootPart
        distGui.Size = UDim2.new(0, 100, 0, 16)
        distGui.StudsOffset = Vector3.new(0, 0, 0)
        distGui.AlwaysOnTop = true
        distGui.Parent = rootPart
        
        local distLabel = Instance.new("TextLabel")
        distLabel.Size = UDim2.new(1, 0, 1, 0)
        distLabel.BackgroundTransparency = 1
        distLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        distLabel.Text = "0m"
        distLabel.TextScaled = true
        distLabel.Font = Enum.Font.SourceSans
        distLabel.Parent = distGui
        
        table.insert(NPCObjects, distGui)
        
        local conn = RunService.Heartbeat:Connect(function()
            if not NPCDistEnabled then
                distGui.Enabled = false
                return
            end
            local localChar = Player.Character
            if not localChar then return end
            local localRoot = localChar:FindFirstChild("HumanoidRootPart")
            if not localRoot then return end
            local npcRoot = GetNPCRoot(npc)
            if not npcRoot then return end
            local dist = math.floor((npcRoot.Position - localRoot.Position).Magnitude)
            distLabel.Text = dist .. "m"
            distGui.Enabled = true
        end)
        table.insert(NPCConnections, conn)
    end
    
    if NPCTracerEnabled then
        local tracer = Drawing.new("Line")
        tracer.Thickness = 1.5
        tracer.Transparency = 1
        tracer.Visible = false
        table.insert(NPCObjects, tracer)
        
        local conn = RunService.RenderStepped:Connect(function()
            if not NPCTracerEnabled then
                tracer.Visible = false
                return
            end
            local localChar = Player.Character
            if not localChar then return end
            local localRoot = localChar:FindFirstChild("HumanoidRootPart")
            if not localRoot then return end
            local npcRoot = GetNPCRoot(npc)
            if not npcRoot then
                tracer.Visible = false
                return
            end
            local localPos, localOn = Camera:WorldToViewportPoint(localRoot.Position)
            local npcPos, npcOn = Camera:WorldToViewportPoint(npcRoot.Position)
            if localOn and npcOn then
                tracer.From = Vector2.new(localPos.X, localPos.Y)
                tracer.To = Vector2.new(npcPos.X, npcPos.Y)
                tracer.Color = Color3.fromRGB(255, 200, 0)
                tracer.Visible = true
            else
                tracer.Visible = false
            end
        end)
        table.insert(NPCConnections, conn)
    end
end

local function UpdateNPCESP()
    ClearNPCESP()
    if not NPCBoxEnabled and not NPCTracerEnabled and not NPCNameEnabled and not NPCDistEnabled then
        return
    end
    for _, npc in pairs(workspace:GetDescendants()) do
        if npc:IsA("Model") and IsNPC(npc) then
            CreateNPCESP(npc)
        end
    end
end

workspace.DescendantAdded:Connect(function(obj)
    if obj:IsA("Model") and IsNPC(obj) then
        if NPCBoxEnabled or NPCTracerEnabled or NPCNameEnabled or NPCDistEnabled then
            task.wait(0.3)
            CreateNPCESP(obj)
        end
    end
end)

NPCTab:AddToggle({
    Name = "2D方框 (NPC)",
    Default = false,
    Callback = function(Value)
        NPCBoxEnabled = Value
        UpdateNPCESP()
        print("NPC方框:", Value and "已开启" or "已关闭")
    end
})

NPCTab:AddToggle({
    Name = "射线 (NPC)",
    Default = false,
    Callback = function(Value)
        NPCTracerEnabled = Value
        UpdateNPCESP()
        print("NPC射线:", Value and "已开启" or "已关闭")
    end
})

NPCTab:AddToggle({
    Name = "显示名字 (NPC)",
    Default = false,
    Callback = function(Value)
        NPCNameEnabled = Value
        UpdateNPCESP()
        print("NPC名字:", Value and "已开启" or "已关闭")
    end
})

NPCTab:AddToggle({
    Name = "显示距离 (NPC)",
    Default = false,
    Callback = function(Value)
        NPCDistEnabled = Value
        UpdateNPCESP()
        print("NPC距离:", Value and "已开启" or "已关闭")
    end
})

NPCTab:AddButton({
    Name = "刷新NPC透视",
    Callback = function()
        UpdateNPCESP()
        print("NPC透视已刷新")
    end
})

NPCTab:AddLabel("════════════════════════")
NPCTab:AddLabel("  NPC 透 视 说 明")
NPCTab:AddLabel("  方框：橙色边框")
NPCTab:AddLabel("  射线：指向NPC")
NPCTab:AddLabel("  名字+距离：头顶显示")
NPCTab:AddLabel("  每个功能独立开关")
NPCTab:AddLabel("════════════════════════")

-- ==================== 道具透视标签页 ====================
local Item2Tab = Window:MakeTab({
    Name = "道具透视",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

Item2Tab:AddLabel("════════════════════════")
Item2Tab:AddLabel("  道 具 透 视")
Item2Tab:AddLabel("════════════════════════")

local Player = game.Players.LocalPlayer
local Camera = workspace.CurrentCamera
local RunService = game:GetService("RunService")

local Item2BoxEnabled = false
local Item2HighlightEnabled = false
local Item2TracerEnabled = false
local Item2NameEnabled = false
local Item2DistEnabled = false

local Item2Objects = {}
local Item2Connections = {}

local function ClearItem2ESP()
    for _, obj in pairs(Item2Objects) do
        pcall(function() obj:Destroy() end)
    end
    Item2Objects = {}
    for _, conn in pairs(Item2Connections) do
        pcall(function() conn:Disconnect() end)
    end
    Item2Connections = {}
end

local function IsPickupItem(item)
    if not item then return false end
    if item:IsA("Tool") then
        return true
    end
    if item:IsA("BasePart") then
        local tool = item:FindFirstAncestorOfClass("Tool")
        if tool then
            return true
        end
        local parent = item.Parent
        if parent and parent:IsA("Model") then
            if parent:FindFirstChildWhichIsA("Tool") then
                return true
            end
            if parent:FindFirstChild("Handle") and parent:FindFirstChildWhichIsA("BasePart") then
                return true
            end
        end
        return false
    end
    if item:IsA("Model") then
        if item:FindFirstChildWhichIsA("Tool") then
            return true
        end
        if item:FindFirstChild("Handle") then
            return true
        end
        return false
    end
    return false
end

local function GetItemRoot(item)
    if item:IsA("BasePart") then
        return item
    end
    local root = item:FindFirstChild("Handle")
    if root and root:IsA("BasePart") then
        return root
    end
    root = item:FindFirstChildWhichIsA("BasePart")
    if root then
        return root
    end
    if item:IsA("Tool") then
        for _, child in pairs(item:GetChildren()) do
            if child:IsA("BasePart") then
                return child
            end
        end
    end
    return item
end

local function GetItemName(item)
    if item:IsA("Tool") then
        return item.Name
    elseif item:IsA("BasePart") and item.Parent then
        if item.Parent:IsA("Tool") then
            return item.Parent.Name
        end
        if item.Parent:IsA("Model") then
            local tool = item.Parent:FindFirstChildWhichIsA("Tool")
            if tool then
                return tool.Name
            end
        end
        return item.Name
    end
    if item:IsA("Model") then
        local tool = item:FindFirstChildWhichIsA("Tool")
        if tool then
            return tool.Name
        end
        return item.Name
    end
    return "道具"
end

local function GetItemSize(item)
    local root = GetItemRoot(item)
    if root and root:IsA("BasePart") then
        return root.Size
    end
    return Vector3.new(2, 2, 2)
end

local function CreateItem2ESP(item)
    if not IsPickupItem(item) then return end
    
    local rootPart = GetItemRoot(item)
    if not rootPart or not rootPart:IsA("BasePart") then
        return
    end
    
    local itemSize = GetItemSize(item)
    local itemName = GetItemName(item)
    
    local maxSize = math.max(itemSize.X, itemSize.Y, itemSize.Z)
    local scale = math.clamp(maxSize / 2, 0.3, 4)
    
    if Item2BoxEnabled then
        if not item:FindFirstChild("Item2BoxESP") then
            local bbGui = Instance.new("BillboardGui")
            bbGui.Name = "Item2BoxESP"
            bbGui.Adornee = rootPart
            bbGui.Size = UDim2.new(scale * 1.2, 0, scale * 1.2, 0)
            bbGui.AlwaysOnTop = true
            bbGui.Parent = rootPart
            
            local boxFrame = Instance.new("Frame")
            boxFrame.Size = UDim2.new(1, 0, 1, 0)
            boxFrame.BackgroundTransparency = 1
            boxFrame.BorderSizePixel = 0
            boxFrame.Parent = bbGui
            
            local boxStroke = Instance.new("UIStroke")
            boxStroke.Color = Color3.fromRGB(0, 229, 255)
            boxStroke.Thickness = 1.8
            boxStroke.Parent = boxFrame
            
            table.insert(Item2Objects, bbGui)
        end
    end
    
    if Item2HighlightEnabled then
        if not item:FindFirstChild("Item2Highlight") then
            local highlight = Instance.new("Highlight")
            highlight.Name = "Item2Highlight"
            highlight.Adornee = item
            highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            highlight.FillColor = Color3.fromRGB(255, 255, 0)
            highlight.FillTransparency = 0.3
            highlight.OutlineColor = Color3.fromRGB(255, 200, 0)
            highlight.OutlineTransparency = 0
            highlight.Parent = item
            table.insert(Item2Objects, highlight)
        end
    end
    
    if Item2NameEnabled then
        local nameGui = Instance.new("BillboardGui")
        nameGui.Name = "Item2NameESP"
        nameGui.Adornee = rootPart
        nameGui.Size = UDim2.new(0, 150, 0, 20)
        nameGui.StudsOffset = Vector3.new(0, scale * 1.2 + 1, 0)
        nameGui.AlwaysOnTop = true
        nameGui.Parent = rootPart
        
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.TextColor3 = Color3.fromRGB(255, 255, 0)
        label.Text = itemName
        label.TextScaled = true
        label.Font = Enum.Font.SourceSansBold
        label.Parent = nameGui
        
        table.insert(Item2Objects, nameGui)
    end
    
    if Item2DistEnabled then
        local distGui = Instance.new("BillboardGui")
        distGui.Name = "Item2DistESP"
        distGui.Adornee = rootPart
        distGui.Size = UDim2.new(0, 100, 0, 16)
        distGui.StudsOffset = Vector3.new(0, -scale * 1.2 - 1, 0)
        distGui.AlwaysOnTop = true
        distGui.Parent = rootPart
        
        local distLabel = Instance.new("TextLabel")
        distLabel.Size = UDim2.new(1, 0, 1, 0)
        distLabel.BackgroundTransparency = 1
        distLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        distLabel.Text = "0m"
        distLabel.TextScaled = true
        distLabel.Font = Enum.Font.SourceSans
        distLabel.Parent = distGui
        
        table.insert(Item2Objects, distGui)
        
        local conn = RunService.Heartbeat:Connect(function()
            if not Item2DistEnabled then
                distGui.Enabled = false
                return
            end
            local localChar = Player.Character
            if not localChar then return end
            local localRoot = localChar:FindFirstChild("HumanoidRootPart")
            if not localRoot then return end
            local targetRoot = rootPart
            if not targetRoot then return end
            local dist = math.floor((targetRoot.Position - localRoot.Position).Magnitude)
            distLabel.Text = dist .. "m"
            distGui.Enabled = true
        end)
        table.insert(Item2Connections, conn)
    end
    
    if Item2TracerEnabled then
        local tracer = Drawing.new("Line")
        tracer.Thickness = 1.5
        tracer.Transparency = 1
        tracer.Visible = false
        table.insert(Item2Objects, tracer)
        
        local conn = RunService.RenderStepped:Connect(function()
            if not Item2TracerEnabled then
                tracer.Visible = false
                return
            end
            local localChar = Player.Character
            if not localChar then return end
            local localRoot = localChar:FindFirstChild("HumanoidRootPart")
            if not localRoot then return end
            local targetRoot = rootPart
            if not targetRoot then return end
            local localPos, localOn = Camera:WorldToViewportPoint(localRoot.Position)
            local targetPos, targetOn = Camera:WorldToViewportPoint(targetRoot.Position)
            if localOn and targetOn then
                tracer.From = Vector2.new(localPos.X, localPos.Y)
                tracer.To = Vector2.new(targetPos.X, targetPos.Y)
                tracer.Color = Color3.fromRGB(255, 255, 0)
                tracer.Visible = true
            else
                tracer.Visible = false
            end
        end)
        table.insert(Item2Connections, conn)
    end
end

local function UpdateItem2ESP()
    ClearItem2ESP()
    if not Item2BoxEnabled and not Item2HighlightEnabled and not Item2TracerEnabled and not Item2NameEnabled and not Item2DistEnabled then
        return
    end
    
    for _, obj in pairs(workspace:GetDescendants()) do
        if IsPickupItem(obj) then
            CreateItem2ESP(obj)
        end
    end
end

workspace.DescendantAdded:Connect(function(obj)
    if IsPickupItem(obj) then
        if Item2BoxEnabled or Item2HighlightEnabled or Item2TracerEnabled or Item2NameEnabled or Item2DistEnabled then
            task.wait(0.3)
            CreateItem2ESP(obj)
        end
    end
end)

Item2Tab:AddToggle({
    Name = "方框 (道具)",
    Default = false,
    Callback = function(Value)
        Item2BoxEnabled = Value
        UpdateItem2ESP()
        print("道具方框:", Value and "已开启" or "已关闭")
    end
})

Item2Tab:AddToggle({
    Name = "高亮 (道具)",
    Default = false,
    Callback = function(Value)
        Item2HighlightEnabled = Value
        UpdateItem2ESP()
        print("道具高亮:", Value and "已开启" or "已关闭")
    end
})

Item2Tab:AddToggle({
    Name = "射线 (道具)",
    Default = false,
    Callback = function(Value)
        Item2TracerEnabled = Value
        UpdateItem2ESP()
        print("道具射线:", Value and "已开启" or "已关闭")
    end
})

Item2Tab:AddToggle({
    Name = "名称 (道具)",
    Default = false,
    Callback = function(Value)
        Item2NameEnabled = Value
        UpdateItem2ESP()
        print("道具名称:", Value and "已开启" or "已关闭")
    end
})

Item2Tab:AddToggle({
    Name = "距离 (道具)",
    Default = false,
    Callback = function(Value)
        Item2DistEnabled = Value
        UpdateItem2ESP()
        print("道具距离:", Value and "已开启" or "已关闭")
    end
})

Item2Tab:AddButton({
    Name = "刷新道具透视",
    Callback = function()
        UpdateItem2ESP()
        print("道具透视已刷新")
    end
})

Item2Tab:AddLabel("════════════════════════")
Item2Tab:AddLabel("  说 明")
Item2Tab:AddLabel("  识别所有可拾取道具")
Item2Tab:AddLabel("  方框和高亮自动适配大小")
Item2Tab:AddLabel("  每个功能独立开关")
Item2Tab:AddLabel("════════════════════════")-- ==================== 背景音乐加载器（悬浮球 + 拖动条0-100） ====================
local MusicTab = Window:MakeTab({
    Name = "背景音乐",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

MusicTab:AddLabel("════════════════════════")
MusicTab:AddLabel("  背 景 音 乐 加 载 器")
MusicTab:AddLabel("════════════════════════")

MusicTab:AddButton({
    Name = "⚡ 加载背景音乐悬浮球",
    Callback = function()
        loadstring([[
            local Player = game.Players.LocalPlayer
            local CurrentSound = nil
            local MusicUI = nil
            local currentVolume = 80
            local isLoop = true

            local function CreateMusicUI()
                if MusicUI then
                    MusicUI:Destroy()
                    MusicUI = nil
                end
                
                local screenGui = Instance.new("ScreenGui")
                screenGui.Name = "MusicBall"
                screenGui.Parent = game:GetService("CoreGui")
                
                local ball = Instance.new("TextButton")
                ball.Name = "MusicBall"
                ball.Size = UDim2.new(0, 55, 0, 55)
                ball.Position = UDim2.new(0.9, -30, 0.1, 10)
                ball.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
                ball.Text = "⚡"
                ball.TextColor3 = Color3.fromRGB(255, 255, 255)
                ball.TextSize = 28
                ball.Font = Enum.Font.GothamBold
                ball.BorderSizePixel = 0
                ball.Draggable = true
                ball.Active = true
                ball.Parent = screenGui
                
                local ballCorner = Instance.new("UICorner")
                ballCorner.CornerRadius = UDim.new(1, 0)
                ballCorner.Parent = ball
                
                local menuFrame = Instance.new("Frame")
                menuFrame.Name = "MenuFrame"
                menuFrame.Size = UDim2.new(0, 300, 0, 300)
                menuFrame.Position = UDim2.new(0.5, -150, 0.5, -150)
                menuFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
                menuFrame.BackgroundTransparency = 0.1
                menuFrame.BorderSizePixel = 2
                menuFrame.BorderColor3 = Color3.fromRGB(0, 150, 255)
                menuFrame.Visible = false
                menuFrame.Draggable = true
                menuFrame.Active = true
                menuFrame.Parent = screenGui
                
                local menuCorner = Instance.new("UICorner")
                menuCorner.CornerRadius = UDim.new(0, 12)
                menuCorner.Parent = menuFrame
                
                local titleBar = Instance.new("Frame")
                titleBar.Size = UDim2.new(1, 0, 0, 35)
                titleBar.Position = UDim2.new(0, 0, 0, 0)
                titleBar.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
                titleBar.BackgroundTransparency = 0.3
                titleBar.BorderSizePixel = 0
                titleBar.Parent = menuFrame
                
                local titleCorner = Instance.new("UICorner")
                titleCorner.CornerRadius = UDim.new(0, 12)
                titleCorner.Parent = titleBar
                
                local titleText = Instance.new("TextLabel")
                titleText.Size = UDim2.new(1, -40, 1, 0)
                titleText.Position = UDim2.new(0, 10, 0, 0)
                titleText.Text = "🎵 背景音乐"
                titleText.TextColor3 = Color3.fromRGB(255, 255, 255)
                titleText.TextSize = 16
                titleText.Font = Enum.Font.GothamBold
                titleText.TextXAlignment = Enum.TextXAlignment.Left
                titleText.BackgroundTransparency = 1
                titleText.Parent = titleBar
                
                local minBtn = Instance.new("TextButton")
                minBtn.Size = UDim2.new(0, 30, 0, 30)
                minBtn.Position = UDim2.new(1, -35, 0, 2)
                minBtn.Text = "−"
                minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
                minBtn.TextSize = 20
                minBtn.Font = Enum.Font.GothamBold
                minBtn.BackgroundTransparency = 1
                minBtn.BorderSizePixel = 0
                minBtn.Parent = titleBar
                
                local idInput = Instance.new("TextBox")
                idInput.Size = UDim2.new(1, -20, 0, 30)
                idInput.Position = UDim2.new(0, 10, 0, 45)
                idInput.Text = "rbxassetid://"
                idInput.PlaceholderText = "请输入音频ID"
                idInput.TextColor3 = Color3.fromRGB(255, 255, 255)
                idInput.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
                idInput.BorderSizePixel = 1
                idInput.BorderColor3 = Color3.fromRGB(100, 100, 120)
                idInput.Font = Enum.Font.SourceSans
                idInput.TextScaled = true
                idInput.Parent = menuFrame
                
                local playBtn = Instance.new("TextButton")
                playBtn.Size = UDim2.new(0, 80, 0, 30)
                playBtn.Position = UDim2.new(0.5, -85, 0, 85)
                playBtn.Text = "▶ 播放"
                playBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
                playBtn.TextSize = 14
                playBtn.Font = Enum.Font.GothamBold
                playBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 50)
                playBtn.BorderSizePixel = 0
                playBtn.Parent = menuFrame
                
                local stopBtn = Instance.new("TextButton")
                stopBtn.Size = UDim2.new(0, 80, 0, 30)
                stopBtn.Position = UDim2.new(0.5, 5, 0, 85)
                stopBtn.Text = "⏹ 停止"
                stopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
                stopBtn.TextSize = 14
                stopBtn.Font = Enum.Font.GothamBold
                stopBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
                stopBtn.BorderSizePixel = 0
                stopBtn.Parent = menuFrame
                
                local loopBtn = Instance.new("TextButton")
                loopBtn.Size = UDim2.new(0, 80, 0, 28)
                loopBtn.Position = UDim2.new(0.5, -40, 0, 125)
                loopBtn.Text = "🔁 循环"
                loopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
                loopBtn.TextSize = 12
                loopBtn.Font = Enum.Font.GothamBold
                loopBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
                loopBtn.BorderSizePixel = 0
                loopBtn.Parent = menuFrame
                
                local volTrack = Instance.new("Frame")
                volTrack.Size = UDim2.new(0.8, 0, 0, 20)
                volTrack.Position = UDim2.new(0.1, 0, 0, 170)
                volTrack.BackgroundColor3 = Color3.fromRGB(38, 38, 48)
                volTrack.BorderSizePixel = 0
                volTrack.Parent = menuFrame
                
                local volTrackCorner = Instance.new("UICorner")
                volTrackCorner.CornerRadius = UDim.new(0, 10)
                volTrackCorner.Parent = volTrack
                
                local volFill = Instance.new("Frame")
                volFill.Size = UDim2.new(0.8, 0, 1, 0)
                volFill.BackgroundColor3 = Color3.fromRGB(0, 229, 255)
                volFill.BorderSizePixel = 0
                volFill.Parent = volTrack
                
                local volFillCorner = Instance.new("UICorner")
                volFillCorner.CornerRadius = UDim.new(0, 10)
                volFillCorner.Parent = volFill
                
                local volLabel = Instance.new("TextLabel")
                volLabel.Size = UDim2.new(0.8, 0, 0, 25)
                volLabel.Position = UDim2.new(0.1, 0, 0, 200)
                volLabel.Text = "80%"
                volLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
                volLabel.TextSize = 14
                volLabel.Font = Enum.Font.GothamBold
                volLabel.BackgroundTransparency = 1
                volLabel.Parent = menuFrame
                
                local isDragging = false
                
                local function UpdateVolume(relX)
                    relX = math.clamp(relX, 0, 1)
                    currentVolume = math.floor(relX * 100)
                    volFill.Size = UDim2.new(relX, 0, 1, 0)
                    volLabel.Text = currentVolume .. "%"
                    if CurrentSound then
                        CurrentSound.Volume = currentVolume / 100
                    end
                end
                
                volTrack.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        isDragging = true
                        local relX = math.clamp((input.Position.X - volTrack.AbsolutePosition.X) / volTrack.AbsoluteSize.X, 0, 1)
                        UpdateVolume(relX)
                    end
                end)
                
                volTrack.InputEnded:Connect(function()
                    isDragging = false
                end)
                
                game:GetService("UserInputService").InputChanged:Connect(function(input)
                    if isDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                        local relX = math.clamp((input.Position.X - volTrack.AbsolutePosition.X) / volTrack.AbsoluteSize.X, 0, 1)
                        UpdateVolume(relX)
                    end
                end)
                
                local function PlayMusic(id)
                    if not id or id == "" then
                        print("请输入音频ID")
                        return
                    end
                    if not string.find(id, "rbxassetid://") then
                        id = "rbxassetid://" .. id
                    end
                    if CurrentSound then
                        CurrentSound:Stop()
                        CurrentSound:Destroy()
                        CurrentSound = nil
                    end
                    CurrentSound = Instance.new("Sound")
                    CurrentSound.SoundId = id
                    CurrentSound.Looped = isLoop
                    CurrentSound.Volume = currentVolume / 100
                    local playerGui = Player:FindFirstChild("PlayerGui")
                    if playerGui then
                        CurrentSound.Parent = playerGui
                    else
                        CurrentSound.Parent = Player
                    end
                    CurrentSound:Play()
                    print("正在播放:", id, "音量:", currentVolume .. "%")
                end
                
                local function StopMusic()
                    if CurrentSound then
                        CurrentSound:Stop()
                        CurrentSound:Destroy()
                        CurrentSound = nil
                    end
                    print("音乐已停止")
                end
                
                ball.MouseButton1Click:Connect(function()
                    menuFrame.Visible = not menuFrame.Visible
                end)
                
                minBtn.MouseButton1Click:Connect(function()
                    menuFrame.Visible = false
                end)
                
                playBtn.MouseButton1Click:Connect(function()
                    local id = idInput.Text
                    if id == "rbxassetid://" or id == "" then
                        print("请输入音频ID")
                        return
                    end
                    PlayMusic(id)
                end)
                
                stopBtn.MouseButton1Click:Connect(function()
                    StopMusic()
                end)
                
                loopBtn.MouseButton1Click:Connect(function()
                    isLoop = not isLoop
                    loopBtn.Text = isLoop and "🔁 循环" or "🔁 单次"
                    loopBtn.BackgroundColor3 = isLoop and Color3.fromRGB(0, 150, 255) or Color3.fromRGB(100, 100, 100)
                    if CurrentSound then
                        CurrentSound.Looped = isLoop
                    end
                end)
                
                idInput:GetPropertyChangedSignal("Text"):Connect(function()
                    if not string.find(idInput.Text, "rbxassetid://") then
                        idInput.Text = "rbxassetid://"
                        idInput.CursorPosition = #idInput.Text
                    end
                end)
                
                MusicUI = screenGui
            end
            
            CreateMusicUI()
            print("背景音乐悬浮球已加载")
        ]])()
        OrionLib:MakeNotification({Name = "⚡ 已加载", Content = "背景音乐悬浮球已加载", Image = "rbxassetid://4483345998", Time = 2})
    end
})

MusicTab:AddLabel("════════════════════════")
MusicTab:AddLabel("  说 明")
MusicTab:AddLabel("  点击按钮加载悬浮球")
MusicTab:AddLabel("  点击⚡球展开菜单")
MusicTab:AddLabel("  拖动条控制音量0-100%")
MusicTab:AddLabel("════════════════════════")

-- ==================== 其他标签页 ====================
local OtherTab = Window:MakeTab({
    Name = "其他",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

OtherTab:AddLabel("════════════════════════")
OtherTab:AddLabel("  坐 下 / 站 立")
OtherTab:AddLabel("════════════════════════")

local SeatPart = nil

OtherTab:AddButton({
    Name = "立即坐下",
    Callback = function()
        local char = Player.Character
        if not char then return end
        local humanoid = char:FindFirstChild("Humanoid")
        if not humanoid then return end
        
        if humanoid.SeatPart then
            humanoid.Sit = false
            print("已站立")
            OrionLib:MakeNotification({Name = "🧍 已站立", Content = "已站立", Image = "rbxassetid://4483345998", Time = 1})
            return
        end
        
        local rootPart = char:FindFirstChild("HumanoidRootPart")
        if not rootPart then return end
        
        SeatPart = Instance.new("Part")
        SeatPart.Name = "TempSeat"
        SeatPart.Size = Vector3.new(2, 0.5, 2)
        SeatPart.Position = rootPart.Position - Vector3.new(0, 0.5, 0)
        SeatPart.Anchored = true
        SeatPart.Transparency = 1
        SeatPart.CanCollide = false
        SeatPart.Parent = workspace
        
        humanoid.Sit = true
        humanoid.SeatPart = SeatPart
        
        print("已坐下")
        OrionLib:MakeNotification({Name = "🪑 已坐下", Content = "已坐下", Image = "rbxassetid://4483345998", Time = 1})
    end
})

OtherTab:AddButton({
    Name = "立即站立",
    Callback = function()
        local char = Player.Character
        if not char then return end
        local humanoid = char:FindFirstChild("Humanoid")
        if not humanoid then return end
        
        humanoid.Sit = false
        humanoid.SeatPart = nil
        
        if SeatPart then
            SeatPart:Destroy()
            SeatPart = nil
        end
        
        print("已站立")
        OrionLib:MakeNotification({Name = "🧍 已站立", Content = "已站立", Image = "rbxassetid://4483345998", Time = 1})
    end
})

OtherTab:AddLabel("════════════════════════")
OtherTab:AddLabel("  跳 高 距 离")
OtherTab:AddLabel("════════════════════════")

local JumpPowerEnabled = false
local OriginalJumpPower = 50

OtherTab:AddToggle({
    Name = "开启自定义跳高",
    Default = false,
    Callback = function(Value)
        JumpPowerEnabled = Value
        local char = Player.Character
        if not char then return end
        local humanoid = char:FindFirstChild("Humanoid")
        if not humanoid then return end
        
        if Value then
            OriginalJumpPower = humanoid.JumpPower
            humanoid.JumpPower = 80
            print("跳高已开启，当前跳高:", humanoid.JumpPower)
            OrionLib:MakeNotification({Name = "✅ 已开启", Content = "跳高已开启", Image = "rbxassetid://4483345998", Time = 2})
        else
            humanoid.JumpPower = OriginalJumpPower
            print("跳高已关闭，恢复默认:", humanoid.JumpPower)
            OrionLib:MakeNotification({Name = "❌ 已关闭", Content = "跳高已关闭", Image = "rbxassetid://4483345998", Time = 2})
        end
    end
})

OtherTab:AddSlider({
    Name = "跳高高度 (上限120)",
    Min = 20,
    Max = 120,
    Default = 80,
    Color = Color3.fromRGB(100, 200, 255),
    Increment = 1,
    ValueName = "高度",
    Callback = function(Value)
        if JumpPowerEnabled then
            local char = Player.Character
            if not char then return end
            local humanoid = char:FindFirstChild("Humanoid")
            if humanoid then
                humanoid.JumpPower = Value
                print("跳高高度已设为:", Value)
            end
        else
            print("请先开启自定义跳高")
        end
    end
})

OtherTab:AddLabel("════════════════════════")
OtherTab:AddLabel("  趴 下")
OtherTab:AddLabel("════════════════════════")

local ProneEnabled = false
local ProneConnection = nil

OtherTab:AddToggle({
    Name = "开启趴下",
    Default = false,
    Callback = function(Value)
        ProneEnabled = Value
        local char = Player.Character
        if not char then return end
        local humanoid = char:FindFirstChild("Humanoid")
        local rootPart = char:FindFirstChild("HumanoidRootPart")
        if not humanoid or not rootPart then return end
        
        if Value then
            humanoid:ChangeState(Enum.HumanoidStateType.Physics)
            rootPart.Size = Vector3.new(2, 0.5, 4)
            rootPart.Position = rootPart.Position - Vector3.new(0, 1, 0)
            
            ProneConnection = game:GetService("RunService").Heartbeat:Connect(function()
                if not ProneEnabled then return end
                local char = Player.Character
                if not char then return end
                local rootPart = char:FindFirstChild("HumanoidRootPart")
                if rootPart then
                    rootPart.Size = Vector3.new(2, 0.5, 4)
                end
            end)
            print("趴下已开启")
            OrionLib:MakeNotification({Name = "✅ 已开启", Content = "趴下已开启", Image = "rbxassetid://4483345998", Time = 2})
        else
            if ProneConnection then
                ProneConnection:Disconnect()
                ProneConnection = nil
            end
            rootPart.Size = Vector3.new(2, 2, 2)
            rootPart.Position = rootPart.Position + Vector3.new(0, 1, 0)
            humanoid:ChangeState(Enum.HumanoidStateType.Running)
            print("趴下已关闭")
            OrionLib:MakeNotification({Name = "❌ 已关闭", Content = "趴下已关闭", Image = "rbxassetid://4483345998", Time = 2})
        end
    end
})

-- ==================== 传送标签页（修复版 + 全部传送） ====================
local TeleportTab = Window:MakeTab({
    Name = "传送",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

TeleportTab:AddLabel("════════════════════════")
TeleportTab:AddLabel("  玩 家 传 送")
TeleportTab:AddLabel("════════════════════════")

local Player = game.Players.LocalPlayer
local Players = game:GetService("Players")
local TeleportList = {}
local OriginalPositions = {}
local AllTeleported = false
local TeleportTool = nil
local TeleportToolConnection = nil

-- 保存所有玩家原位
local function SaveAllPositions()
    OriginalPositions = {}
    local count = 0
    for _, p in pairs(Players:GetPlayers()) do
        local char = p.Character
        if char then
            local rootPart = char:FindFirstChild("HumanoidRootPart")
            if rootPart then
                OriginalPositions[p.UserId] = rootPart.CFrame
                count = count + 1
            end
        end
    end
    print("已保存", count, "个玩家的位置")
    OrionLib:MakeNotification({Name = "💾 已保存", Content = "已保存 " .. count .. " 个玩家位置", Image = "rbxassetid://4483345998", Time = 2})
end

-- 全部传送
local function TeleportAllTo(targetPos)
    if not targetPos then return end
    local count = 0
    for _, p in pairs(Players:GetPlayers()) do
        local char = p.Character
        if char then
            local rootPart = char:FindFirstChild("HumanoidRootPart")
            if rootPart then
                rootPart.CFrame = CFrame.new(targetPos + Vector3.new(0, 2, 0))
                count = count + 1
            end
        end
    end
    print("已传送", count, "个玩家")
    OrionLib:MakeNotification({Name = "📤 全部传送", Content = "已传送 " .. count .. " 个玩家", Image = "rbxassetid://4483345998", Time = 2})
end

-- 全部回到原位
local function TeleportAllBack()
    local count = 0
    for _, p in pairs(Players:GetPlayers()) do
        local char = p.Character
        if char then
            local rootPart = char:FindFirstChild("HumanoidRootPart")
            if rootPart and OriginalPositions[p.UserId] then
                rootPart.CFrame = OriginalPositions[p.UserId]
                count = count + 1
            end
        end
    end
    print("已回到原位", count, "个玩家")
    OrionLib:MakeNotification({Name = "📍 全部返回", Content = count .. " 个玩家已回到原位", Image = "rbxassetid://4483345998", Time = 2})
end

-- 传送玩家列表
local function RefreshTeleportList()
    for _, btn in pairs(TeleportList) do
        pcall(function() btn:Destroy() end)
    end
    TeleportList = {}
    
    local playerList = {}
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= Player then
            table.insert(playerList, p)
        end
    end
    
    if #playerList == 0 then
        TeleportTab:AddLabel("━━━ 没有其他玩家 ━━━")
        return
    end
    
    TeleportTab:AddLabel("━━━ 点击玩家传送 ━━━")
    
    for i, target in pairs(playerList) do
        local btn = TeleportTab:AddButton({
            Name = "📤 " .. target.Name,
            Callback = function()
                local char = target.Character
                if not char then
                    OrionLib:MakeNotification({Name = "❌ 失败", Content = "目标玩家不在游戏中", Image = "rbxassetid://4483345998", Time = 2})
                    return
                end
                local rootPart = char:FindFirstChild("HumanoidRootPart")
                if not rootPart then
                    OrionLib:MakeNotification({Name = "❌ 失败", Content = "找不到目标位置", Image = "rbxassetid://4483345998", Time = 2})
                    return
                end
                
                local myChar = Player.Character
                if not myChar then return end
                local myRoot = myChar:FindFirstChild("HumanoidRootPart")
                if not myRoot then return end
                
                myRoot.CFrame = CFrame.new(rootPart.Position + Vector3.new(0, 2, 0))
                print("已传送到:", target.Name)
                OrionLib:MakeNotification({Name = "📤 已传送", Content = "已传送到 " .. target.Name, Image = "rbxassetid://4483345998", Time = 2})
            end
        })
        table.insert(TeleportList, btn)
    end
end

-- 重置传送列表
local function ResetTeleportList()
    for _, btn in pairs(TeleportList) do
        pcall(function() btn:Destroy() end)
    end
    TeleportList = {}
    OriginalPositions = {}
    AllTeleported = false
    print("传送列表已重置")
    OrionLib:MakeNotification({Name = "🔄 已重置", Content = "传送列表已重置", Image = "rbxassetid://4483345998", Time = 2})
    RefreshTeleportList()
end

-- ====== 菜单按钮 ======
TeleportTab:AddButton({
    Name = "💾 保存所有玩家位置",
    Callback = function()
        SaveAllPositions()
    end
})

TeleportTab:AddButton({
    Name = "📤 全部传送到我这里",
    Callback = function()
        local char = Player.Character
        if not char then return end
        local rootPart = char:FindFirstChild("HumanoidRootPart")
        if not rootPart then
            OrionLib:MakeNotification({Name = "❌ 失败", Content = "找不到你的位置", Image = "rbxassetid://4483345998", Time = 2})
            return
        end
        if not OriginalPositions or next(OriginalPositions) == nil then
            SaveAllPositions()
        end
        TeleportAllTo(rootPart.Position)
    end
})

TeleportTab:AddButton({
    Name = "📍 全部回到原位",
    Callback = function()
        if not OriginalPositions or next(OriginalPositions) == nil then
            OrionLib:MakeNotification({Name = "⚠️ 提示", Content = "请先保存所有玩家位置", Image = "rbxassetid://4483345998", Time = 2})
            return
        end
        TeleportAllBack()
    end
})

TeleportTab:AddButton({
    Name = "🔄 刷新玩家列表",
    Callback = function()
        RefreshTeleportList()
        OrionLib:MakeNotification({Name = "🔄 已刷新", Content = "玩家列表已刷新", Image = "rbxassetid://4483345998", Time = 2})
    end
})

TeleportTab:AddButton({
    Name = "🗑️ 重置传送列表",
    Callback = function()
        ResetTeleportList()
    end
})

Players.PlayerAdded:Connect(function()
    RefreshTeleportList()
end)

Players.PlayerRemoving:Connect(function()
    RefreshTeleportList()
end)

task.wait(0.5)
RefreshTeleportList()

TeleportTab:AddLabel("════════════════════════")
TeleportTab:AddLabel("  传 送 道 具")
TeleportTab:AddLabel("════════════════════════")

TeleportTab:AddButton({
    Name = "📦 获取传送道具",
    Callback = function()
        if TeleportTool then
            TeleportTool:Destroy()
            TeleportTool = nil
        end
        if TeleportToolConnection then
            TeleportToolConnection:Disconnect()
            TeleportToolConnection = nil
        end
        
        local tool = Instance.new("Tool")
        tool.Name = "传送"
        tool.RequiresHandle = false
        tool.Parent = Player.Backpack or Player.StarterGear
        
        TeleportToolConnection = game:GetService("UserInputService").TouchTap:Connect(function(touch, processed)
            if processed then return end
            local char = Player.Character
            if not char then return end
            local currentTool = char:FindFirstChildOfClass("Tool")
            if not currentTool or currentTool.Name ~= "传送" then return end
            
            local camera = workspace.CurrentCamera
            local ray = camera:ScreenPointToRay(touch.Position.X, touch.Position.Y)
            local hit, pos, normal = workspace:FindPartOnRay(ray, char)
            if hit and pos then
                local rootPart = char:FindFirstChild("HumanoidRootPart")
                if rootPart then
                    rootPart.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
                    print("传送道具：已传送到", pos)
                    OrionLib:MakeNotification({Name = "📤 已传送", Content = "传送到点击位置", Image = "rbxassetid://4483345998", Time = 2})
                end
            end
        end)
        
        TeleportTool = tool
        print("传送道具已创建，在背包中")
        OrionLib:MakeNotification({Name = "📦 已获取", Content = "传送道具已在背包中", Image = "rbxassetid://4483345998", Time = 2})
    end
})

TeleportTab:AddLabel("════════════════════════")
TeleportTab:AddLabel("  说 明")
TeleportTab:AddLabel("  点击玩家名传送到他身边")
TeleportTab:AddLabel("  保存位置后可以全部传送/返回")
TeleportTab:AddLabel("  获取传送道具点击地面传送")
TeleportTab:AddLabel("════════════════════════")-- ==================== 本地方块子页（自动生成 + 速度调节 + 透明度） ====================
local BlockTab = Window:MakeTab({
    Name = "本地方块",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

BlockTab:AddLabel("════════════════════════")
BlockTab:AddLabel("  本 地 方 块（自动生成）")
BlockTab:AddLabel("════════════════════════")

local Player = game.Players.LocalPlayer
local LocalBlock = nil
local BlockSize = Vector3.new(5, 1, 5)
local BlockColor = Color3.fromRGB(0, 150, 255)
local BlockTransparency = 0.3
local AutoEnabled = false
local UpdateSpeed = 0.1
local AutoConnection = nil
local Timer = 0

local function ClearBlock()
    if LocalBlock then
        LocalBlock:Destroy()
        LocalBlock = nil
    end
end

local function CreateBlock(position)
    ClearBlock()
    LocalBlock = Instance.new("Part")
    LocalBlock.Size = BlockSize
    LocalBlock.Position = position
    LocalBlock.Anchored = true
    LocalBlock.Transparency = BlockTransparency
    LocalBlock.Color = BlockColor
    LocalBlock.Material = Enum.Material.SmoothPlastic
    LocalBlock.Parent = workspace
    LocalBlock.CanCollide = true
end

local function AutoGenerate()
    if not AutoEnabled then return end
    local char = Player.Character
    if not char then return end
    local rootPart = char:FindFirstChild("HumanoidRootPart")
    if not rootPart then return end
    local pos = rootPart.Position - Vector3.new(0, BlockSize.Y/2 + 1, 0)
    CreateBlock(pos)
end

BlockTab:AddToggle({
    Name = "开启本地方块",
    Default = false,
    Callback = function(Value)
        AutoEnabled = Value
        if Value then
            Timer = 0
            if AutoConnection then
                AutoConnection:Disconnect()
                AutoConnection = nil
            end
            AutoGenerate()
            AutoConnection = game:GetService("RunService").Heartbeat:Connect(function(deltaTime)
                if not AutoEnabled then return end
                Timer = Timer + deltaTime
                if Timer >= UpdateSpeed then
                    Timer = 0
                    AutoGenerate()
                end
            end)
            print("本地方块已开启")
            OrionLib:MakeNotification({Name = "✅ 已开启", Content = "本地方块已开启", Image = "rbxassetid://4483345998", Time = 2})
        else
            if AutoConnection then
                AutoConnection:Disconnect()
                AutoConnection = nil
            end
            ClearBlock()
            print("本地方块已关闭")
            OrionLib:MakeNotification({Name = "❌ 已关闭", Content = "本地方块已关闭", Image = "rbxassetid://4483345998", Time = 2})
        end
    end
})

BlockTab:AddSlider({
    Name = "生成速度（秒/次）",
    Min = 0.05,
    Max = 2,
    Default = 0.1,
    Color = Color3.fromRGB(100, 200, 255),
    Increment = 0.05,
    ValueName = "秒",
    Callback = function(Value)
        UpdateSpeed = Value
        print("生成速度已设为:", Value, "秒")
    end
})

BlockTab:AddSlider({
    Name = "方块大小",
    Min = 1,
    Max = 20,
    Default = 5,
    Color = Color3.fromRGB(255, 200, 100),
    Increment = 1,
    ValueName = "大小",
    Callback = function(Value)
        BlockSize = Vector3.new(Value, 1, Value)
        if LocalBlock then
            LocalBlock.Size = BlockSize
        end
    end
})

BlockTab:AddSlider({
    Name = "方块透明度（粉）",
    Min = 1,
    Max = 100,
    Default = 70,
    Color = Color3.fromRGB(255, 100, 200),
    Increment = 1,
    ValueName = "%",
    Callback = function(Value)
        BlockTransparency = 1 - (Value / 100)
        if LocalBlock then
            LocalBlock.Transparency = BlockTransparency
        end
        print("透明度已设为:", Value, "%")
    end
})

BlockTab:AddDropdown({
    Name = "方块颜色",
    Default = "蓝色",
    Options = {"红色", "蓝色", "绿色", "黄色", "紫色", "橙色", "粉色", "白色"},
    Callback = function(Value)
        local colors = {
            ["红色"] = Color3.fromRGB(255, 0, 0),
            ["蓝色"] = Color3.fromRGB(0, 150, 255),
            ["绿色"] = Color3.fromRGB(0, 255, 0),
            ["黄色"] = Color3.fromRGB(255, 255, 0),
            ["紫色"] = Color3.fromRGB(255, 0, 255),
            ["橙色"] = Color3.fromRGB(255, 150, 0),
            ["粉色"] = Color3.fromRGB(255, 100, 200),
            ["白色"] = Color3.fromRGB(255, 255, 255)
        }
        BlockColor = colors[Value] or Color3.fromRGB(0, 150, 255)
        if LocalBlock then
            LocalBlock.Color = BlockColor
        end
    end
})

BlockTab:AddButton({
    Name = "删除方块",
    Callback = function()
        ClearBlock()
        print("方块已删除")
        OrionLib:MakeNotification({Name = "🗑️ 已删除", Content = "方块已删除", Image = "rbxassetid://4483345998", Time = 2})
    end
})

BlockTab:AddLabel("════════════════════════")
BlockTab:AddLabel("  说 明")
BlockTab:AddLabel("  开启后在脚下自动生成方块")
BlockTab:AddLabel("  可调节生成速度")
BlockTab:AddLabel("  可调大小、颜色、透明度")
BlockTab:AddLabel("════════════════════════")

-- ==================== 脚本链接子页 ====================
local LinkTab = Window:MakeTab({
    Name = "脚本链接",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

LinkTab:AddLabel("════════════════════════")
LinkTab:AddLabel("  脚 本 链 接")
LinkTab:AddLabel("════════════════════════")

LinkTab:AddLabel("")
LinkTab:AddLabel("  点击下方按钮复制加载命令")
LinkTab:AddLabel("  粘贴到注入器即可执行")
LinkTab:AddLabel("")

LinkTab:AddButton({
    Name = "📋 复制本脚本加载命令",
    Callback = function()
        local cmd = 'loadstring(game:HttpGet("https://raw.githubusercontent.com/ewiojh/bei-ji-xing-spisp-kshshfi-xi-iu-bs/main/beijixing%20hub%20git%20hub%20.lua"))()'
        local success = pcall(function()
            setclipboard(cmd)
        end)
        if success then
            print("加载命令已复制:", cmd)
            OrionLib:MakeNotification({Name = "📋 已复制", Content = "加载命令已复制到剪贴板", Image = "rbxassetid://4483345998", Time = 3})
        else
            print("复制失败，请手动复制:", cmd)
            OrionLib:MakeNotification({Name = "❌ 复制失败", Content = "请手动复制命令", Image = "rbxassetid://4483345998", Time = 3})
        end
    end
})

LinkTab:AddLabel("")
LinkTab:AddLabel("════════════════════════")
LinkTab:AddLabel("  说 明")
LinkTab:AddLabel("  点击按钮即可复制")
LinkTab:AddLabel("  粘贴到注入器执行")
LinkTab:AddLabel("════════════════════════")

-- ==================== 翻译脚本标签页 ====================
local TranslateTab = Window:MakeTab({
    Name = "翻译脚本",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

TranslateTab:AddLabel("════════════════════════")
TranslateTab:AddLabel("  翻 译 脚 本")
TranslateTab:AddLabel("════════════════════════")

TranslateTab:AddLabel("")
TranslateTab:AddLabel("  TX Script")
TranslateTab:AddLabel("  全自动翻译")
TranslateTab:AddLabel("")

TranslateTab:AddButton({
    Name = "启动全自动翻译",
    Callback = function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/JsYb666/Item/refs/heads/main/Auto-language"))()
        print("全自动翻译已启动")
        OrionLib:MakeNotification({Name = "✅ 翻译已启动", Content = "TX Script 全自动翻译已加载", Image = "rbxassetid://4483345998", Time = 3})
    end
})

TranslateTab:AddLabel("")
TranslateTab:AddLabel("════════════════════════")
TranslateTab:AddLabel("  说 明")
TranslateTab:AddLabel("  点击按钮即可启动")
TranslateTab:AddLabel("  自动翻译游戏内文本")
TranslateTab:AddLabel("  来源：TX Script")
TranslateTab:AddLabel("════════════════════════")

-- ==================== 自瞄标签页 ====================
local AimbotTab = Window:MakeTab({
    Name = "自瞄",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

AimbotTab:AddLabel("════════════════════════")
AimbotTab:AddLabel("  自 瞄 功 能")
AimbotTab:AddLabel("════════════════════════")

AimbotTab:AddButton({
    Name = "加载自瞄",
    Callback = function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/1215203698741/Roblox-ESP-Antibot-V3/refs/heads/main/V3.0phone.lua"))()
        print("自瞄已加载")
        OrionLib:MakeNotification({Name = "✅ 自瞄已加载", Content = "自瞄功能已启动", Image = "rbxassetid://4483345998", Time = 3})
    end
})

AimbotTab:AddLabel("════════════════════════")
AimbotTab:AddLabel("  说 明")
AimbotTab:AddLabel("  点击按钮加载自瞄")
AimbotTab:AddLabel("  按脚本提示操作")
AimbotTab:AddLabel("════════════════════════")

-- ==================== 脚本仓库标签页 ====================
local ScriptTab = Window:MakeTab({
    Name = "脚本仓库",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

ScriptTab:AddLabel("════════════════════════")
ScriptTab:AddLabel("  脚 本 仓 库")
ScriptTab:AddLabel("════════════════════════")

ScriptTab:AddButton({
    Name = "生命句子 (Life Sentence)",
    Callback = function()
        loadstring(game:HttpGet("https://rawscripts.net/raw/FIXES-Life-Sentence-Astral-56266"))()
        print("生命句子已加载")
        OrionLib:MakeNotification({Name = "✅ 已加载", Content = "生命句子已加载", Image = "rbxassetid://4483345998", Time = 2})
    end
})

ScriptTab:AddButton({
    Name = "抓包脚本",
    Callback = function()
        loadstring(game:HttpGet('https://pastefy.app/EVVdCgPf/raw'))()
        print("抓包脚本已加载")
        OrionLib:MakeNotification({Name = "✅ 已加载", Content = "抓包脚本已加载", Image = "rbxassetid://4483345998", Time = 2})
    end
})

ScriptTab:AddButton({
    Name = "YI脚本 (YI_HUB)",
    Callback = function()
        getgenv().YI_HUB="YI_HUB群979312897"
        loadstring(game:HttpGet('https://raw.githubusercontent.com/YI-HUB-TEAM/YIscript/refs/heads/main/YI_HUB'))("")
        print("YI脚本已加载")
        OrionLib:MakeNotification({Name = "✅ 已加载", Content = "YI脚本已加载", Image = "rbxassetid://4483345998", Time = 2})
    end
})

ScriptTab:AddButton({
    Name = "夜脚本 (yejiaoben)",
    Callback = function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/ylt410/roblox-Script/refs/heads/main/yejiaoben"))()
        print("夜脚本已加载")
        OrionLib:MakeNotification({Name = "✅ 已加载", Content = "夜脚本已加载", Image = "rbxassetid://4483345998", Time = 2})
    end
})

ScriptTab:AddButton({
    Name = "动作脚本1 (Gaze Emotes)",
    Callback = function()
        loadstring(game:HttpGet("https://rawscripts.net/raw/Universal-Script-Gaze-emotes-updated-by-Rubo-213871"))()
        print("动作脚本1已加载")
        OrionLib:MakeNotification({Name = "✅ 已加载", Content = "动作脚本1已加载", Image = "rbxassetid://4483345998", Time = 2})
    end
})

ScriptTab:AddButton({
    Name = "动作脚本2 (I Emote Script)",
    Callback = function()
        loadstring(game:HttpGet("https://rawscripts.net/raw/Universal-Script-7yd7-I-Emote-Script-48024"))()
        print("动作脚本2已加载")
        OrionLib:MakeNotification({Name = "✅ 已加载", Content = "动作脚本2已加载", Image = "rbxassetid://4483345998", Time = 2})
    end
})

ScriptTab:AddButton({
    Name = "ROB V3脚本",
    Callback = function()
        loadstring(game:HttpGet("https://raw.gitcode.com/ROB5201314/robscript/raw/main/ROB.V3"))()
        print("ROB V3已加载")
        OrionLib:MakeNotification({Name = "✅ 已加载", Content = "ROB V3已加载", Image = "rbxassetid://4483345998", Time = 2})
    end
})

ScriptTab:AddButton({
    Name = "TX脚本 (TX V3.0)",
    Callback = function()
        TX = "TX Script"
        loadstring(Game:HttpGet("https://raw.githubusercontent.com/JsYb666/TX-Free/refs/heads/main/TX-V3.0"))()
        print("TX脚本已加载")
        OrionLib:MakeNotification({Name = "✅ 已加载", Content = "TX脚本已加载", Image = "rbxassetid://4483345998", Time = 2})
    end
})

ScriptTab:AddButton({
    Name = "LYY专用俄亥俄州",
    Callback = function()
        loadstring(game:HttpGet("https://api.luarmor.net/files/v4/loaders/bdddbe30b5ca877b98929762e2f594e7.lua"))()
        print("LYY专用已加载")
        OrionLib:MakeNotification({Name = "✅ 已加载", Content = "LYY专用俄亥俄州已加载", Image = "rbxassetid://4483345998", Time = 2})
    end
})

ScriptTab:AddLabel("════════════════════════")
ScriptTab:AddLabel("  仓 库 说 明")
ScriptTab:AddLabel("  点击按钮加载对应脚本")
ScriptTab:AddLabel("  共9个脚本合集")
ScriptTab:AddLabel("  加载后按提示操作")
ScriptTab:AddLabel("════════════════════════")

-- ==================== 魔法子页 ====================
local MagicTab = Window:MakeTab({
    Name = "魔法",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

MagicTab:AddLabel("════════════════════════")
MagicTab:AddLabel("  魔 法 功 能")
MagicTab:AddLabel("════════════════════════")

local Player = game.Players.LocalPlayer

local function SetPartTransparency(partName, transparent)
    local char = Player.Character
    if not char then return end
    local part = char:FindFirstChild(partName)
    if part and part:IsA("BasePart") then
        part.Transparency = transparent and 1 or 0
        part.CanCollide = not transparent
    end
end

MagicTab:AddToggle({
    Name = "假断腿（别人可见）",
    Default = false,
    Callback = function(Value)
        for _, name in pairs({"LeftLeg", "RightLeg", "LeftFoot", "RightFoot"}) do
            SetPartTransparency(name, Value)
        end
        print("假断腿:", Value and "已开启" or "已关闭")
    end
})

MagicTab:AddToggle({
    Name = "假无头（别人可见）",
    Default = false,
    Callback = function(Value)
        SetPartTransparency("Head", Value)
        print("假无头:", Value and "已开启" or "已关闭")
    end
})

MagicTab:AddButton({
    Name = "恢复所有部位",
    Callback = function()
        for _, name in pairs({"LeftLeg", "RightLeg", "LeftFoot", "RightFoot", "Head"}) do
            SetPartTransparency(name, false)
        end
        print("已恢复所有部位")
        OrionLib:MakeNotification({Name = "🔄 已恢复", Content = "所有部位已恢复正常", Image = "rbxassetid://4483345998", Time = 2})
    end
})

MagicTab:AddLabel("════════════════════════")
MagicTab:AddLabel("  说 明")
MagicTab:AddLabel("  假断腿/假无头别人也能看到")
MagicTab:AddLabel("  关闭开关即可恢复")
MagicTab:AddLabel("  不会真的删除角色部件")
MagicTab:AddLabel("════════════════════════")

-- ==================== 初始化 ====================
OrionLib:Init()

wait(0.5)
OrionLib:MakeNotification({
    Name = "🌟 欢迎使用北极星",
    Content = "本脚本由无数个日夜交错制作\n\n谢谢您的游玩！",
    Image = "rbxassetid://4483345998",
    Time = 5
})