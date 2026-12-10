-- ドラゴン 🐉 自分だけ見えるドラゴンを作るよ（落ちないよ）
local Players = game:GetService("Players")
local lp = Players.LocalPlayer

local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/deividcomsono/Obsidian/main/Library.lua"))()
local Window = Library:CreateWindow({ Title = "ドラゴン", Center = true, AutoShow = true })
local Tab = Window:AddTab("ドラゴン", "bug", "ドラゴンを作る")
local Box = Tab:AddLeftGroupbox("作る", "hammer")

local folder
local function part(parent, size, cf, color, shape)
	local p = Instance.new("Part")
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	if shape then p.Shape = shape end
	p.Parent = parent
	return p
end

Box:AddButton("ドラゴンを作る", function()
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	if folder then folder:Destroy() end
	folder = Instance.new("Folder")
	folder.Name = "MyDragon"
	folder.Parent = workspace
	local base = hrp.CFrame * CFrame.new(0, 0, -30)
	local green = Color3.fromRGB(60, 180, 90)
	local dark = Color3.fromRGB(35, 120, 60)
	local belly = Color3.fromRGB(240, 230, 170)
	local wing = Color3.fromRGB(150, 90, 220)
	-- 体（まるい玉をつなげる）
	for i = 0, 6 do
		local s = 7 - math.abs(i - 3) * 0.7
		part(folder, Vector3.new(s, s, s), base * CFrame.new(i * 4 - 12, 6 + math.sin(i) * 0.5, 0), green, Enum.PartType.Ball)
		part(folder, Vector3.new(s * 0.8, s * 0.6, s * 0.8), base * CFrame.new(i * 4 - 12, 4.2, 0), belly, Enum.PartType.Ball)
	end
	-- 首と頭
	part(folder, Vector3.new(4, 4, 4), base * CFrame.new(15, 8, 0), green, Enum.PartType.Ball)
	part(folder, Vector3.new(5, 4.5, 4.5), base * CFrame.new(19, 10, 0), green, Enum.PartType.Ball)
	part(folder, Vector3.new(4, 2.5, 3), base * CFrame.new(23, 9.3, 0), dark) -- 口
	-- 角
	part(folder, Vector3.new(0.8, 4, 0.8), base * CFrame.new(17.5, 13.5, 1.5) * CFrame.Angles(0, 0, math.rad(25)), belly)
	part(folder, Vector3.new(0.8, 4, 0.8), base * CFrame.new(17.5, 13.5, -1.5) * CFrame.Angles(0, 0, math.rad(25)), belly)
	-- 目
	part(folder, Vector3.new(0.9, 0.9, 0.9), base * CFrame.new(21, 11, 2), Color3.new(0, 0, 0), Enum.PartType.Ball)
	part(folder, Vector3.new(0.9, 0.9, 0.9), base * CFrame.new(21, 11, -2), Color3.new(0, 0, 0), Enum.PartType.Ball)
	-- しっぽ
	for i = 1, 5 do
		local s = 4.5 - i * 0.7
		part(folder, Vector3.new(s, s, s), base * CFrame.new(-14 - i * 3.5, 6 + i * 1.2, 0), dark, Enum.PartType.Ball)
	end
	-- 羽
	part(folder, Vector3.new(10, 0.4, 7), base * CFrame.new(-2, 12, 6) * CFrame.Angles(math.rad(-30), math.rad(20), 0), wing)
	part(folder, Vector3.new(10, 0.4, 7), base * CFrame.new(-2, 12, -6) * CFrame.Angles(math.rad(30), math.rad(-20), 0), wing)
	-- 脚
	for _, x in ipairs({ -8, 8 }) do
		for _, z in ipairs({ 3, -3 }) do
			part(folder, Vector3.new(2.5, 6, 2.5), base * CFrame.new(x, 1, z), dark)
		end
	end
	Library:Notify("できた！", "ドラゴン完成🐉", 3)
end)

Box:AddButton("ドラゴンを消す", function()
	if folder then folder:Destroy() folder = nil end
end)

Library:Notify("ドラゴン", "ボタンを押してね🐉", 3)
