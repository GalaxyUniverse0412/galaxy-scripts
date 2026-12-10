-- 板ドラゴン 🐉 FTAPで板（パレット）を並べてドラゴンを作るよ
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local lp = Players.LocalPlayer

local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/deividcomsono/Obsidian/main/Library.lua"))()
local Window = Library:CreateWindow({ Title = "板ドラゴン", Center = true, AutoShow = true })
local Tab = Window:AddTab("ドラゴン", "bug", "板でドラゴン")
local Box = Tab:AddLeftGroupbox("作る", "hammer")

local function spawnBoard(cf)
	local folder = workspace:FindFirstChild(lp.Name .. "SpawnedInToys")
	local before = {}
	if folder then
		for _, v in ipairs(folder:GetChildren()) do before[v] = true end
	end
	pcall(function()
		ReplicatedStorage.MenuToys.SpawnToyRemoteFunction:InvokeServer("PalletLightBrown", cf, Vector3.zero)
	end)
	task.wait(0.15)
	folder = workspace:FindFirstChild(lp.Name .. "SpawnedInToys")
	if folder then
		for _, v in ipairs(folder:GetChildren()) do
			if not before[v] then
				task.spawn(function()
					for _ = 1, 60 do
						for _, part in ipairs(v:GetDescendants()) do
							if part:IsA("BasePart") then
								pcall(function() ReplicatedStorage.GrabEvents.SetNetworkOwner:FireServer(part) end)
								part.Anchored = true
								part.CanCollide = false
								part.AssemblyLinearVelocity = Vector3.zero
								part.AssemblyAngularVelocity = Vector3.zero
							end
						end
						if v:IsA("Model") then v:PivotTo(cf) end
						task.wait(0.05)
					end
				end)
				return v
			end
		end
	end
end

-- ドラゴンの形（横から見た点の並び）
local shape = {
	-- 体
	{0,0},{2,0.5},{4,1},{6,1.5},{8,2},{10,2.5},
	-- 首と頭
	{12,3.5},{13.5,5},{15,6},{16.5,6.5},{18,6},
	-- 角
	{15,8},{14,9},
	-- しっぽ
	{-2,0.5},{-4,1.5},{-6,3},{-7,5},
	-- 脚
	{2,-2},{3,-4},{8,-1.5},{9,-3.5},
	-- 羽（上）
	{6,4},{5,6},{4,8},{6,7},{8,8.5},{7,5.5},
}

Box:AddButton("ドラゴンを作る", function()
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	local base = hrp.CFrame * CFrame.new(0, 6, -40)
	task.spawn(function()
		for _, pt in ipairs(shape) do
			spawnBoard(base * CFrame.new(pt[1] * 4, pt[2] * 4, 0) * CFrame.Angles(math.rad(90), 0, 0))
		end
		Library:Notify("できた！", "板ドラゴン完成🐉", 3)
	end)
end)

Box:AddButton("ドラゴンを消す", function()
	local folder = workspace:FindFirstChild(lp.Name .. "SpawnedInToys")
	if folder then
		for _, v in ipairs(folder:GetChildren()) do
			if v.Name == "PalletLightBrown" then
				pcall(function() ReplicatedStorage.MenuToys.DestroyToy:FireServer(v) end)
			end
		end
	end
end)

Library:Notify("板ドラゴン", "ボタンを押してね🐉", 3)
