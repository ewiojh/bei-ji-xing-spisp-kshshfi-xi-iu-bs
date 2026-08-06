-- 简单移速测试
local Player = game.Players.LocalPlayer
local Character = Player.Character or Player.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")

Humanoid.WalkSpeed = 50
print("移速已改为50，当前移速:", Humanoid.WalkSpeed)