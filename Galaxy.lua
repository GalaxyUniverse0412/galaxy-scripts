--[[
  Galaxy Script (Decoded & Cleaned)
  - Discord usage logger sends player name/ID when Galaxy runs.
  - Provided as open-source for educational / personal use.
  - Use at your own risk. Respect Roblox Terms of Service.
]]

-- 自分のScript 🏠 まずはウィンドウだけ！

-- Galaxy usage logger: sends player name/ID to Discord
task.spawn(function()
    pcall(function()
        local Players = game:GetService("Players")
        local HttpService = game:GetService("HttpService")
        local player = Players.LocalPlayer
        local req = (syn and syn.request) or (http and http.request) or http_request or request
        if not req or not player then return end
        req({
            Url = "https://discord.com/api/webhooks/1580728059164885052/RHyvKp3us2TqNcz9Xl_o-XLXFJKPircqX48vmM3ZJoruXCnKfVTsCBXAgmajnmI7-9gO",
            Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = HttpService:JSONEncode({
                content = "Galaxyが使われたよ！\n名前: " .. player.Name .. " (" .. player.DisplayName .. ")\nID: " .. tostring(player.UserId) .. "\nPlaceId: " .. tostring(game.PlaceId)
            })
        })
    end)
end)


-- ① Menuを作る部品を読みこむ
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/deividcomsono/Obsidian/main/Library.lua"))()
-- Watermark bar: Galaxy v1.0 | fps | ms | players
task.spawn(function()
	pcall(function()
		-- Galaxy v1.0 Watermark (fps / ms / players)
		local Players = game:GetService("Players")
		local Stats = game:GetService("Stats")
		local UserInputService = game:GetService("UserInputService")
		local LocalPlayer = Players.LocalPlayer

		if getgenv().GalaxyWatermarkGui then
			pcall(function()
				getgenv().GalaxyWatermarkGui:Destroy()
			end)
		end

		local gui = Instance.new("ScreenGui")
		gui.Name = "GalaxyWatermark"
		gui.DisplayOrder = 999
		gui.IgnoreGuiInset = true
		gui.ResetOnSpawn = false
		gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

		local parent = nil
		pcall(function()
			parent = gethui()
		end)
		if not parent then
			local ok, coreGui = pcall(function()
				return game:GetService("CoreGui")
			end)
			if ok then
				parent = coreGui
			end
		end
		if not parent then
			parent = LocalPlayer:WaitForChild("PlayerGui")
		end
		-- 古いバーを全部消す
		for _, holder in ipairs({parent, LocalPlayer:FindFirstChildOfClass("PlayerGui")}) do
			if holder then
				for _, child in ipairs(holder:GetChildren()) do
					if child.Name == "GalaxyWatermark" or child.Name == "ResonanceWatermark" then
						pcall(function() child:Destroy() end)
					end
				end
			end
		end
		pcall(function()
			for _, child in ipairs(game:GetService("CoreGui"):GetChildren()) do
				if child.Name == "GalaxyWatermark" or child.Name == "ResonanceWatermark" then
					child:Destroy()
				end
			end
		end)
		gui.Parent = parent
		getgenv().GalaxyWatermarkGui = gui

		local bar = Instance.new("TextButton")
		bar.Name = "Bar"
		bar.Text = ""
		bar.AutoButtonColor = false
		bar.AutomaticSize = Enum.AutomaticSize.XY
		bar.AnchorPoint = Vector2.new(0.5, 0)
		bar.Position = UDim2.new(0.5, 0, 0, 80)
		bar.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
		bar.BackgroundTransparency = 0.1
		bar.BorderSizePixel = 0
		bar.ZIndex = 999
		bar.Parent = gui

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 6)
		corner.Parent = bar

		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(60, 60, 60)
		stroke.Thickness = 1
		stroke.Parent = bar

		local padding = Instance.new("UIPadding")
		padding.PaddingLeft = UDim.new(0, 12)
		padding.PaddingRight = UDim.new(0, 12)
		padding.PaddingTop = UDim.new(0, 6)
		padding.PaddingBottom = UDim.new(0, 6)
		padding.Parent = bar

		local layout = Instance.new("UIListLayout")
		layout.FillDirection = Enum.FillDirection.Horizontal
		layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		layout.VerticalAlignment = Enum.VerticalAlignment.Center
		layout.Padding = UDim.new(0, 6)
		layout.Parent = bar

		local icon = Instance.new("ImageLabel")
		icon.Name = "Icon"
		icon.BackgroundTransparency = 1
		icon.Image = "rbxassetid://15983965025"
		icon.Size = UDim2.fromOffset(20, 20)
		icon.ZIndex = 1000
		icon.Parent = bar

		local label = Instance.new("TextLabel")
		label.Name = "Text"
		label.BackgroundTransparency = 1
		label.AutomaticSize = Enum.AutomaticSize.XY
		label.Font = Enum.Font.Code
		label.TextSize = 15
		label.TextColor3 = Color3.fromRGB(255, 255, 255)
		label.Text = "Galaxy v1.0 | 60 fps | 0 ms | 1/25 players"
		label.ZIndex = 1000
		label.Parent = bar

		-- Drag (mouse + touch)
		local dragging = false
		local dragInput = nil
		local dragStart = nil
		local startPos = nil

		bar.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = input.Position
				startPos = bar.Position
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						dragging = false
					end
				end)
			end
		end)

		bar.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.Touch then
				dragInput = input
			end
		end)

		UserInputService.InputChanged:Connect(function(input)
			if dragging and input == dragInput and dragStart and startPos then
				local delta = input.Position - dragStart
				bar.Position = UDim2.new(
					startPos.X.Scale,
					startPos.X.Offset + delta.X,
					startPos.Y.Scale,
					startPos.Y.Offset + delta.Y
				)
			end
		end)

		-- Update fps / ms / players
		task.spawn(function()
			local fps = 60
			local ping = 0
			while gui.Parent do
				local okFps, heartbeat = pcall(function()
					return Stats.Workspace.Heartbeat:GetValue()
				end)
				if okFps and heartbeat and heartbeat > 0 then
					fps = heartbeat * 0.8 + fps * 0.2
				end

				local okPing, dataPing = pcall(function()
					return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
				end)
				if okPing and dataPing then
					ping = dataPing * 0.8 + ping * 0.2
				else
					ping = LocalPlayer:GetNetworkPing() * 1000
				end

				label.Text = string.format(
					"Galaxy v1.0 | %d fps | %d ms | %d/%d players",
					math.floor(fps + 0.5),
					math.floor(ping + 0.5),
					#Players:GetPlayers(),
					Players.MaxPlayers
				)
				task.wait(1)
			end
		end)
	end)
end)
do
	local origNotify = Library.Notify
	local lastShown = {}
	Library.Notify = function(self, arg, ...)
		local key
		if typeof(arg) == "table" then
			key = tostring(arg.Title) .. "|" .. tostring(arg.Description)
		else
			key = tostring(arg)
		end
		local now = tick()
		if lastShown[key] and now - lastShown[key] < 10 then
			return
		end
		lastShown[key] = now
		return origNotify(self, arg, ...)
	end
end
-- [Webhook logging removed / disabled for open source]

local Options = Library.Options
local Toggles = Library.Toggles

-- 文字の色を紫にする
Library.Scheme.FontColor = Color3.fromRGB(200, 130, 255)
Library.Scheme.AccentColor = Color3.fromRGB(160, 80, 255)

-- ② ウィンドウを作る（Titleの文字を変えてみてね）
local Window = Library:CreateWindow({
	Title = "Galaxy v1.0",
	Icon = "rbxassetid://15983965025",
	Footer = "Made by: Me",
	NotifySide = "Right",
	CornerRadius = 8,
	Size = UDim2.fromOffset(600, 510),
	AutoShow = true,
	BackgroundImage = "rbxassetid://135207770",
})
-- 背景を青い星雲の画像にする
pcall(function() Window:SetBackgroundImage("rbxassetid://135207770") end)

-- Stay in first person on startup (do not auto third person)
_G.GalaxyGen = (_G.GalaxyGen or 0) + 1
local myGen = _G.GalaxyGen
task.spawn(function()
	local forcedOff = false
	while _G.GalaxyGen == myGen do
		if not forcedOff then
			pcall(function()
				if Toggles.GalaxyPlayerThirdPerson then
					Toggles.GalaxyPlayerThirdPerson:SetValue(false)
					forcedOff = true
				end
			end)
		end
		local thirdOn = false
		thirdOn = _G.GalaxyThirdPerson == true
		if not thirdOn then
			pcall(function()
				local lp = game:GetService("Players").LocalPlayer
				lp.CameraMode = Enum.CameraMode.LockFirstPerson
				lp.CameraMinZoomDistance = 0
				lp.CameraMaxZoomDistance = 0
				local cam = workspace.CurrentCamera
				if cam then cam.CameraType = Enum.CameraType.Custom end
				local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
				if hum then hum.CameraOffset = Vector3.zero end
			end)
		end
		task.wait(0.5)
	end
end)
-- Startup music
task.spawn(function()
	local ok, err = pcall(function()
		local url = "https://raw.githubusercontent.com/565656ryurei-png/Eito/refs/heads/main/ScreenRecording_10-16-2026%2016-43-36_1.mp3"
		local data = game:HttpGet(url)
		pcall(function() makefolder("Galaxy") end)
		writefile("Galaxy/galaxy_music.mp3", data)
		local sound = Instance.new("Sound")
		sound.Name = "GalaxyMusic"
		_G.GalaxyMusicSound = sound
		sound.SoundId = getcustomasset("Galaxy/galaxy_music.mp3")
		sound.Volume = 2
		sound.Looped = true
		sound.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
		local t0 = tick()
		repeat task.wait(0.2) until sound.IsLoaded or tick() - t0 > 10
		sound:Play()
		Library:Notify({ Title = "Galaxy", Description = "Music playing", Time = 3 })
	end)
	if not ok then
		Library:Notify({ Title = "Galaxy", Description = "Music failed: " .. tostring(err), Time = 5 })
	end
end)

-- ③ タブを作る（タブを増やしたいときはこの行をコピー）
local MainTab = Window:AddTab("Main", "house", "Main tab")
local PlayerTab = Window:AddTab("Player", "person-standing", "About you")
local DefenseTab = Window:AddTab("Defense", "shield", "Protection features")
local TargetTab = Window:AddTab("Target", "crosshair", "About targets")
local AimTab = Window:AddTab("Aim", "mouse", "Aim features")
local KumoTab = Window:AddTab("Spider & Centipede", "bug", "Spider and centipede features")
local FunTab = Window:AddTab("Fun", "party-popper", "Fun features")
local MusicTab = Window:AddTab("Music", "music", "Music tab")
local SettingsTab = Window:AddTab("Settings", "settings", "Settings tab")

-- Music tab: stop / play the startup music
do
	local MusicBox = MusicTab:AddLeftGroupbox("Music", "music")
	MusicBox:AddButton("止める", function()
		if _G.GalaxyMusicSound then _G.GalaxyMusicSound:Stop() end
	end)
	MusicBox:AddButton("流す", function()
		if _G.GalaxyMusicSound then _G.GalaxyMusicSound:Play() end
	end)
end

-- それぞれのタブに箱を作っておく（あとで機能を入れるPlace）

-- Main（ResonanceのHomeから持ってきたよ）
do
	local Players = game:GetService("Players")
	local TeleportService = game:GetService("TeleportService")
	local Stats = game:GetService("Stats")
	local LocalPlayer = Players.LocalPlayer
	local startTime = tick()
	local state = { AutoRejoin = false, AutoHop = false, HopSeconds = 30 }

	-- Greetings
	local Greetings = MainTab:AddLeftGroupbox("Greetings", "chess-queen")
	pcall(function()
		Greetings:AddImage("GalaxyMainAvatar", {
			Image = string.format("rbxthumb://type=AvatarBust&id=%d&w=180&h=180", LocalPlayer.UserId),
			Height = 180,
			Color = Color3.new(1, 1, 1),
			Transparency = 0,
			BackgroundTransparency = 1,
			ScaleType = Enum.ScaleType.Fit,
		})
	end)
	local hour = tonumber(os.date("%H")) or 12
	local greeting = "Good evening"
	if hour >= 5 and hour < 12 then
		greeting = "Good morning"
	elseif hour >= 12 and hour < 17 then
		greeting = "Hello"
	elseif hour >= 17 and hour < 21 then
		greeting = "Good evening"
	end
	Greetings:AddLabel({ Text = string.format("%s, <b>%s</b>!", greeting, LocalPlayer.DisplayName), DoesWrap = true })
	Greetings:AddDivider()
	Greetings:AddLabel({ Text = "Welcome to <b><font color=\"#c882ff\">Galaxy</font></b>", DoesWrap = true })
	Greetings:AddLabel({ Text = "Made by: Me", DoesWrap = true })

	-- Statistics
	local Statistics = MainTab:AddRightGroupbox("Statistics", "chart-no-axes-combined")
	local timeLabel = Statistics:AddLabel("GalaxyMainCurrentTime", { Text = "Current time: 00:00", DoesWrap = true })
	Statistics:AddLabel({ Text = "Version: <b>Galaxy v1.0</b>", DoesWrap = true })
	local toggleLabel = Statistics:AddLabel("GalaxyMainTogglesOn", { Text = "Toggles on: 0", DoesWrap = true })
	Statistics:AddDivider("Server Info")
	Statistics:AddLabel({ Text = "Game: <b>" .. tostring(game.Name) .. "</b>", DoesWrap = true })
	local elapsedLabel = Statistics:AddLabel("GalaxyMainElapsed", { Text = "Elapsed time: 0 seconds", DoesWrap = true })
	local fpsLabel = Statistics:AddLabel("GalaxyMainFpsPing", { Text = "FPS: 0 | Ping: 0ms", DoesWrap = true })
	local playersLabel = Statistics:AddLabel("GalaxyMainPlayers", { Text = "Players: 0", DoesWrap = true })

	task.spawn(function()
		while true do
			pcall(function()
				timeLabel:SetText("Current time: <b>" .. os.date("%H:%M") .. "</b>")
				elapsedLabel:SetText(string.format("Elapsed time: <b>%d seconds</b>", math.floor(tick() - startTime)))
				playersLabel:SetText(string.format("Players: <b>%d / %d</b>", #Players:GetPlayers(), Players.MaxPlayers))
				local on = 0
				for _, t in pairs(Toggles) do
					if t and t.Value then on += 1 end
				end
				toggleLabel:SetText(string.format("Toggles on: <b>%d</b>", on))
				local fps, ping = 0, 0
				pcall(function() fps = math.floor(Stats.Workspace.Heartbeat:GetValue()) end)
				pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
				fpsLabel:SetText(string.format("FPS: <b>%d</b> | Ping: <b>%dms</b>", fps, ping))
			end)
			task.wait(1)
		end
	end)

	-- Script
	local ScriptBox = MainTab:AddRightGroupbox("Script", "scroll")
	ScriptBox:AddButton({
		Text = "Unload Script",
		Func = function() pcall(function() Library:Unload() end) end,
		DoubleClick = true,
	})
	ScriptBox:AddButton({
		Text = "Rejoin",
		Func = function()
			pcall(function()
				if game.JobId ~= "" then
					TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
				else
					TeleportService:Teleport(game.PlaceId, LocalPlayer)
				end
			end)
		end,
		DoubleClick = true,
	})
	ScriptBox:AddButton({
		Text = "Change Server",
		Func = function()
			pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
		end,
		DoubleClick = true,
	})
	ScriptBox:AddDivider("Settings")
	ScriptBox:AddToggle("GalaxyMainAutoRejoin", {
		Text = "Auto Rejoin",
		Tooltip = "Automatically rejoin if kicked",
		Default = false,
		Callback = function(v) state.AutoRejoin = v end,
	})
	ScriptBox:AddDivider("Server Hop Timer")
	ScriptBox:AddSlider("GalaxyMainAutoHopTime", {
		Text = "Hop after (seconds)",
		Default = 30,
		Min = 10,
		Max = 360,
		Rounding = 0,
		Suffix = "seconds",
		Callback = function(v) state.HopSeconds = v end,
	})
	ScriptBox:AddToggle("GalaxyMainAutoHop", {
		Text = "Auto Server Hop",
		Default = false,
		Callback = function(v)
			state.AutoHop = v
			if v then
				task.spawn(function()
					local waited = 0
					while state.AutoHop and waited < state.HopSeconds do
						task.wait(1)
						waited += 1
					end
					if state.AutoHop then
						pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
					end
				end)
			end
		end,
	})
end

-- ④ タブの中に箱（グループボックス）を作る
local Box = MainTab:AddLeftGroupbox("Features", "sparkles")

-- ⑧ ワールドの空全Bodyを宇宙にする
local Lighting = game:GetService("Lighting")
local function setSpaceSky()
	local sky = Lighting:FindFirstChildOfClass("Sky") or Instance.new("Sky", Lighting)
	local img = "rbxassetid://159248187"
	sky.SkyboxBk = img
	sky.SkyboxDn = img
	sky.SkyboxFt = img
	sky.SkyboxLf = img
	sky.SkyboxRt = img
	sky.SkyboxUp = img
end
setSpaceSky() -- 起動したらすぐSpace Skyになる

Box:AddToggle("SpaceSky", {
	Text = "Space Sky",
	Default = true,
	Callback = function(value)
		if value then
			setSpaceSky()
		else
			local sky = Lighting:FindFirstChildOfClass("Sky")
			if sky then
				sky.SkyboxBk = "rbxasset://textures/sky/sky512_bk.tex"
				sky.SkyboxDn = "rbxasset://textures/sky/sky512_dn.tex"
				sky.SkyboxFt = "rbxasset://textures/sky/sky512_ft.tex"
				sky.SkyboxLf = "rbxasset://textures/sky/sky512_lf.tex"
				sky.SkyboxRt = "rbxasset://textures/sky/sky512_rt.tex"
				sky.SkyboxUp = "rbxasset://textures/sky/sky512_up.tex"
			end
		end
	end,
})


-- Playerの機能（もらったScriptから持ってきたよ）
do
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local UserInputService = game:GetService("UserInputService")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local LocalPlayer = Players.LocalPlayer
	local state = {
		FOV = 70, WalkSpeed = 16, WalkOn = false, JumpPower = 24, JumpOn = false,
		SpinSpeed = 15, SpinOn = false, FlySpeed = 50, FlyOn = false,
		Location = "Spawn", LoopLocation = false, AutoClaim = false,
		Noclip = false, ThirdPerson = false, InfJump = false,
		TargetPlayer = nil, Spectate = false, LoopPlayer = false,
		AutoSpin = false, AnimName = nil, AnimSpeed = 1, AnimOn = false,
	}
	local conns = {}
	local function disconnect(name)
		if conns[name] then conns[name]:Disconnect(); conns[name] = nil end
	end
	local function char() return LocalPlayer.Character end
	local function root()
		local c = char()
		return c and (c:FindFirstChild("saviHRP") or c:FindFirstChild("HumanoidRootPart"))
	end
	local function humanoid()
		local c = char()
		return c and c:FindFirstChildOfClass("Humanoid")
	end
	local function notify(text)
		pcall(function() Library:Notify({ Title = "Galaxy", Description = text, Time = 3 }) end)
	end
	-- 要素を1つずつ守って作る
	local dummy = {}
	dummy.AddKeyPicker = function() return dummy end
	local function safe(fn)
		local ok, result = pcall(fn)
		if ok and result then return result end
		return dummy
	end

	-- Values（スライダーとスイッチ）
	local Values = PlayerTab:AddLeftGroupbox("Values", "sliders-horizontal")
	safe(function() return Values:AddSlider("GalaxyPlayerFOV", {
		Text = "Field of View (FOV)", Default = 70, Min = 0, Max = 120, Rounding = 0,
		Callback = function(v)
			state.FOV = v
			local cam = workspace.CurrentCamera
			if cam then cam.FieldOfView = v end
		end,
	}) end)
	safe(function() return Values:AddDivider() end)
	safe(function() return Values:AddSlider("GalaxyPlayerWalkSpeed", {
		Text = "Walk Speed", Default = 16, Min = 1, Max = 1000, Rounding = 0,
		Callback = function(v) state.WalkSpeed = v end,
	}) end)
	safe(function() return Values:AddToggle("GalaxyPlayerWalkOn", {
		Text = "Walk Speed ON", Default = false,
		Callback = function(on)
			state.WalkOn = on
			disconnect("Walk")
			if on then
				conns.Walk = RunService.Heartbeat:Connect(function(dt)
					if state.FlyOn then return end
					local r, h = root(), humanoid()
					if r and h and h.MoveDirection.Magnitude > 0 then
						r.CFrame = r.CFrame + h.MoveDirection.Unit * state.WalkSpeed * dt
					end
				end)
			else
				local h = humanoid()
				if h then h.WalkSpeed = 16 end
			end
		end,
	}):AddKeyPicker("GalaxyPlayerWalkKey", { Default = "None", Text = "Walk Speed Key", SyncToggleState = true }) end)
	safe(function() return Values:AddDivider() end)
	safe(function() return Values:AddSlider("GalaxyPlayerJumpPower", {
		Text = "Jump Power", Default = 24, Min = 1, Max = 1000, Rounding = 0,
		Callback = function(v)
			state.JumpPower = v
			local h = humanoid()
			if state.JumpOn and h then h.UseJumpPower = true; h.JumpPower = v end
		end,
	}) end)
	safe(function() return Values:AddToggle("GalaxyPlayerJumpOn", {
		Text = "Jump Power ON", Default = false,
		Callback = function(on)
			state.JumpOn = on
			local h = humanoid()
			if h then h.UseJumpPower = true; h.JumpPower = on and state.JumpPower or 24 end
		end,
	}):AddKeyPicker("GalaxyPlayerJumpKey", { Default = "None", Text = "Jump Key", SyncToggleState = true }) end)
	safe(function() return Values:AddDivider() end)
	safe(function() return Values:AddSlider("GalaxyPlayerSpinSpeed", {
		Text = "Spin Speed", Default = 15, Min = 1, Max = 100, Rounding = 0,
		Callback = function(v) state.SpinSpeed = v end,
	}) end)
	safe(function() return Values:AddToggle("GalaxyPlayerSpinOn", {
		Text = "Spin", Default = false,
		Callback = function(on)
			state.SpinOn = on
			disconnect("Spin")
			if on then
				conns.Spin = RunService.Heartbeat:Connect(function(dt)
					local r = root()
					if r then r.CFrame = r.CFrame * CFrame.Angles(0, math.rad(state.SpinSpeed * dt * 60), 0) end
				end)
			end
		end,
	}):AddKeyPicker("GalaxyPlayerSpinKey", { Default = "None", Text = "Spin Key", SyncToggleState = true }) end)
	safe(function() return Values:AddDivider() end)
	safe(function() return Values:AddSlider("GalaxyPlayerFlySpeed", {
		Text = "Fly Speed", Default = 50, Min = 1, Max = 500, Rounding = 0,
		Callback = function(v) state.FlySpeed = v end,
	}) end)
	local flyVel, flyGyro = nil, nil
	local function stopFly()
		disconnect("Fly")
		if flyVel then flyVel:Destroy(); flyVel = nil end
		if flyGyro then flyGyro:Destroy(); flyGyro = nil end
		local h = humanoid()
		if h then h.PlatformStand = false end
	end
	local function startFly()
		stopFly()
		local r, h = root(), humanoid()
		if not r then return end
		flyVel = Instance.new("BodyVelocity")
		flyVel.MaxForce = Vector3.new(9e9, 9e9, 9e9)
		flyVel.Velocity = Vector3.zero
		flyVel.Parent = r
		flyGyro = Instance.new("BodyGyro")
		flyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
		flyGyro.P = 90000
		flyGyro.CFrame = r.CFrame
		flyGyro.Parent = r
		if h then h.PlatformStand = true end
		conns.Fly = RunService.RenderStepped:Connect(function()
			local rr, hh = root(), humanoid()
			local cam = workspace.CurrentCamera
			if not rr or not cam or not flyVel or not flyVel.Parent then return end
			if hh then hh.PlatformStand = true end
			local move = Vector3.zero
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0, 1, 0) end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.new(0, 1, 0) end
			if move.Magnitude > 0 then move = move.Unit * state.FlySpeed end
			flyVel.Velocity = flyVel.Velocity:Lerp(move, 0.2)
			if flyGyro and flyGyro.Parent then
				flyGyro.CFrame = flyGyro.CFrame:Lerp(CFrame.new(rr.Position, rr.Position + cam.CFrame.LookVector), 0.2)
			end
		end)
	end
	safe(function() return Values:AddToggle("GalaxyPlayerFlyOn", {
		Text = "Fly", Default = false,
		Callback = function(on)
			state.FlyOn = on
			if on then startFly() else stopFly() end
		end,
	}):AddKeyPicker("GalaxyPlayerFlyKey", { Default = "None", Text = "Fly Key", Mode = "Toggle", SyncToggleState = true }) end)
	LocalPlayer.CharacterAdded:Connect(function()
		task.wait(0.5)
		if state.FlyOn then startFly() end
		local h = humanoid()
		if h and state.JumpOn then h.UseJumpPower = true; h.JumpPower = state.JumpPower end
	end)

	-- Teleport
	local locations = {
		{ name = "Spawn", pos = Vector3.new(1, -6, -2) },
		{ name = "Tudor House", pos = Vector3.new(-572, -5, 89), plot = "Plot1" },
		{ name = "Pink Roof House", pos = Vector3.new(-525, -5, -165), plot = "Plot2" },
		{ name = "Haunted House", pos = Vector3.new(301, -3, 490), plot = "Plot3" },
		{ name = "Glass House", pos = Vector3.new(-325, 83, 337) },
		{ name = "Factory", pos = Vector3.new(143, 348, 350) },
		{ name = "Barn", pos = Vector3.new(-234, 84, -311) },
		{ name = "Blue House", pos = Vector3.new(525, 97, -375), plot = "Plot4" },
		{ name = "Japanese House", pos = Vector3.new(582, 125, -94), plot = "Plot5" },
	}
	local locationNames, locationByName = {}, {}
	for _, loc in ipairs(locations) do
		table.insert(locationNames, loc.name)
		locationByName[loc.name] = loc
	end
	local Warp = PlayerTab:AddRightGroupbox("Teleport", "map-pin")
	safe(function() return Warp:AddDropdown("GalaxyPlayerLocation", {
		Text = "Place", Values = locationNames, Default = "Spawn", Multi = false, AllowNull = true, Searchable = true,
		Callback = function(v) state.Location = v end,
	}) end)
	local function teleportTo(pos)
		local r = root()
		if r and pos then
			r.CFrame = CFrame.new(pos)
			r.AssemblyLinearVelocity = Vector3.zero
			r.AssemblyAngularVelocity = Vector3.zero
		end
	end
	safe(function() return Warp:AddButton({
		Text = "Teleport",
		Func = function()
			local loc = locationByName[state.Location]
			if loc then teleportTo(loc.pos) end
		end,
	}) end)
	safe(function() return Warp:AddToggle("GalaxyPlayerLoopLocation", {
		Text = "Loop Teleport to Place", Default = false,
		Callback = function(on)
			state.LoopLocation = on
			disconnect("LoopLocation")
			if on then
				conns.LoopLocation = RunService.Heartbeat:Connect(function()
					local loc = locationByName[state.Location]
					if loc then teleportTo(loc.pos) end
				end)
			end
		end,
	}) end)
	-- Plot（プロット）
	safe(function() return Warp:AddDivider("Plot") end)
	local function findPlot()
		local loc = locationByName[state.Location]
		if not loc or not loc.plot then return nil end
		local plots = workspace:FindFirstChild("Plots")
		if not plots then return nil end
		local best, bestDist = nil, math.huge
		for _, child in ipairs(plots:GetChildren()) do
			local part = child:FindFirstChildWhichIsA("BasePart", true)
			if part then
				local d = (part.Position - loc.pos).Magnitude
				if d < bestDist then best, bestDist = child, d end
			end
		end
		if best and bestDist < 350 then return best end
		return plots:FindFirstChild(loc.plot)
	end
	local function plotOwners(plot)
		local owners = {}
		if not plot then return owners end
		local holder = plot:FindFirstChild("ThisPlotsOwners", true)
		if not holder then return owners end
		if holder:IsA("ValueBase") and tostring(holder.Value) ~= "" then
			table.insert(owners, tostring(holder.Value))
		end
		for _, child in ipairs(holder:GetChildren()) do
			local name = nil
			if child:IsA("ValueBase") and tostring(child.Value) ~= "" then name = tostring(child.Value)
			elseif child:IsA("Player") then name = child.Name
			elseif child.Name ~= "Value" and child.Name ~= "" and not child:IsA("NumberValue") and not child:IsA("IntValue") then name = child.Name end
			if name and not table.find(owners, name) then table.insert(owners, name) end
		end
		return owners
	end
	local claiming = false
	local function claimPlot()
		if claiming then return end
		local plot = findPlot()
		if not plot then notify("Plot not found at this place"); return end
		local plus = plot:FindFirstChild("PlusGrabPart", true)
		local grabEvents = ReplicatedStorage:FindFirstChild("GrabEvents")
		local setOwner = grabEvents and grabEvents:FindFirstChild("SetNetworkOwner")
		local r = root()
		if not plus or not setOwner or not r then notify("Plot claim part not found"); return end
		claiming = true
		task.spawn(function()
			local saved = r.CFrame
			local untilTime = tick() + 3.5
			while tick() < untilTime do
				local owners = plotOwners(plot)
				if table.find(owners, LocalPlayer.Name) or #owners > 0 then break end
				if r and r.Parent and plus and plus.Parent then
					r.CFrame = plus.CFrame + Vector3.new(0, 2.5, 0)
					pcall(function() setOwner:FireServer(plus, plus.CFrame) end)
				end
				task.wait(0.08)
			end
			pcall(function() if r and r.Parent then r.CFrame = saved end end)
			claiming = false
		end)
	end
	safe(function() return Warp:AddButton({ Text = "Claim Plot", Func = claimPlot }) end)
	safe(function() return Warp:AddToggle("GalaxyPlayerAutoClaim", {
		Text = "Auto Claim Selected Plot", Default = false,
		Callback = function(on)
			state.AutoClaim = on
			if on then claimPlot() end
		end,
	}) end)
	local ownerLabel = safe(function() return Warp:AddLabel("Plot owner: None") end)
	local countLabel = safe(function() return Warp:AddLabel("Plot players: 0") end)
	task.spawn(function()
		while true do
			task.wait(1)
			pcall(function()
				local plot = findPlot()
				local owners = plotOwners(plot)
				if ownerLabel.SetText then ownerLabel:SetText("Plot owner: " .. (#owners > 0 and table.concat(owners, ", ") or "None")) end
				local loc = locationByName[state.Location]
				local count = 0
				if loc then
					for _, plr in ipairs(Players:GetPlayers()) do
						local c = plr.Character
						local rr = c and (c:FindFirstChild("saviHRP") or c:FindFirstChild("HumanoidRootPart"))
						if rr and (rr.Position - loc.pos).Magnitude <= 75 then count += 1 end
					end
				end
				if countLabel.SetText then countLabel:SetText("Plot players: " .. count) end
				if state.AutoClaim and plot and #owners == 0 and not claiming then claimPlot() end
			end)
		end
	end)

	-- Character
	local CharacterBox = PlayerTab:AddRightGroupbox("Character", "person-standing")
	local noclipParts = {}
	safe(function() return CharacterBox:AddToggle("GalaxyPlayerNoclip", {
		Text = "Noclip", Default = false,
		Callback = function(on)
			state.Noclip = on
			disconnect("Noclip")
			if on then
				conns.Noclip = RunService.Stepped:Connect(function()
					local c = char()
					if not c then return end
					for _, child in ipairs(c:GetChildren()) do
						if child:IsA("BasePart") and child.CanCollide then
							noclipParts[child] = true
							child.CanCollide = false
						end
					end
				end)
			else
				for part in pairs(noclipParts) do
					if part and part.Parent then pcall(function() part.CanCollide = true end) end
				end
				table.clear(noclipParts)
			end
		end,
	}):AddKeyPicker("GalaxyPlayerNoclipKey", { Default = "None", Text = "Noclip Key", SyncToggleState = true }) end)
	safe(function() return CharacterBox:AddToggle("GalaxyPlayerThirdPerson", {
		Text = "Third Person View", Default = false,
		Callback = function(on)
			state.ThirdPerson = on
			_G.GalaxyThirdPerson = on
			if on then
				-- カメラだけ三人称にする（Bodyの部品の透明度は変えない。
				-- 変えると隠れてる白いブロックまで見えてしまう）
				LocalPlayer.CameraMode = Enum.CameraMode.Classic
				local cam = workspace.CurrentCamera
				if cam then cam.CameraType = Enum.CameraType.Custom end
				LocalPlayer.CameraMinZoomDistance = 0
				LocalPlayer.CameraMaxZoomDistance = 100
			else
				LocalPlayer.CameraMode = Enum.CameraMode.LockFirstPerson
				LocalPlayer.CameraMinZoomDistance = 0
				LocalPlayer.CameraMaxZoomDistance = 0
			end
		end,
	}):AddKeyPicker("GalaxyPlayerThirdPersonKey", { Default = "None", Text = "Third Person Key", SyncToggleState = true }) end)
	safe(function() return CharacterBox:AddToggle("GalaxyPlayerInfJump", {
		Text = "Infinite Jump", Default = false,
		Callback = function(on)
			state.InfJump = on
			disconnect("InfJump")
			if on then
				conns.InfJump = UserInputService.JumpRequest:Connect(function()
					local h = humanoid()
					if state.InfJump and h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
				end)
			end
		end,
	}):AddKeyPicker("GalaxyPlayerInfJumpKey", { Default = "None", Text = "Infinite Jump Key", SyncToggleState = true }) end)

	-- Player
	local PlayersBox = PlayerTab:AddRightGroupbox("Player", "users")
	local function playerNames()
		local names = {}
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer then
				table.insert(names, string.format("%s (@%s)", plr.DisplayName, plr.Name))
			end
		end
		table.sort(names)
		return names
	end
	local function selectedPlayer()
		if not state.TargetPlayer then return nil end
		local name = state.TargetPlayer:match("@([^%)]+)%)") or state.TargetPlayer
		return Players:FindFirstChild(name)
	end
	local playerDropdown = safe(function() return PlayersBox:AddDropdown("GalaxyPlayerTarget", {
		Text = "Player", Values = playerNames(), Default = nil, Multi = false, AllowNull = true, Searchable = true,
		Callback = function(v) state.TargetPlayer = v end,
	}) end)
	local function refreshPlayers()
		pcall(function()
			if playerDropdown.SetValues then playerDropdown:SetValues(playerNames()) end
		end)
	end
	Players.PlayerAdded:Connect(function() task.wait(0.2); refreshPlayers() end)
	Players.PlayerRemoving:Connect(function() task.wait(0.1); refreshPlayers() end)
	task.spawn(function() while true do task.wait(4); refreshPlayers() end end)
	safe(function() return PlayersBox:AddToggle("GalaxyPlayerSpectate", {
		Text = "Spectate Player", Default = false,
		Callback = function(on)
			state.Spectate = on
			disconnect("Spectate")
			if on then
				conns.Spectate = RunService.RenderStepped:Connect(function()
					local cam = workspace.CurrentCamera
					if not cam then return end
					local target = selectedPlayer()
					local tc = target and target.Character
					local th = tc and tc:FindFirstChildOfClass("Humanoid")
					cam.CameraSubject = th or humanoid()
				end)
			else
				local cam = workspace.CurrentCamera
				if cam then cam.CameraSubject = humanoid() end
			end
		end,
	}) end)
	local function teleportToPlayer()
		local target = selectedPlayer()
		if not target then notify("Select a player first"); return end
		local tc = target.Character
		local tr = tc and (tc:FindFirstChild("saviHRP") or tc:FindFirstChild("HumanoidRootPart") or tc:FindFirstChild("Head"))
		local r, h = root(), humanoid()
		if tr and r then
			if h then h.Sit = false end
			teleportTo((tr.CFrame * CFrame.new(0, 0, 3)).Position)
			r.CFrame = tr.CFrame * CFrame.new(0, 0, 3)
			notify(target.DisplayName .. " - teleported to them")
		end
	end
	safe(function() return PlayersBox:AddButton({ Text = "Teleport to Player", Func = teleportToPlayer }) end)
	safe(function() return PlayersBox:AddToggle("GalaxyPlayerLoopPlayer", {
		Text = "Loop Teleport to Player", Default = false,
		Callback = function(on)
			state.LoopPlayer = on
			disconnect("LoopPlayer")
			if on then
				conns.LoopPlayer = RunService.Heartbeat:Connect(function()
					local target = selectedPlayer()
					local tc = target and target.Character
					local tr = tc and (tc:FindFirstChild("saviHRP") or tc:FindFirstChild("HumanoidRootPart"))
					local r, h = root(), humanoid()
					if tr and r then
						if h then h.Sit = false end
						r.CFrame = tr.CFrame * CFrame.new(0, 0, 3)
						r.AssemblyLinearVelocity = Vector3.zero
						r.AssemblyAngularVelocity = Vector3.zero
					end
				end)
			end
		end,
	}) end)

	-- Coin Farm
	local CoinBox = PlayerTab:AddRightGroupbox("Coin Farm", "coins")
	local function slotHandles()
		local result = {}
		local slots = workspace:FindFirstChild("Slots")
		if not slots then return result end
		local seen = {}
		local function add(obj)
			if not obj or seen[obj] then return end
			seen[obj] = true
			local handle = nil
			local slotHandle = obj:FindFirstChild("SlotHandle") or (obj.Name == "SlotHandle" and obj)
			if slotHandle then
				if slotHandle:IsA("BasePart") then handle = slotHandle
				elseif slotHandle:FindFirstChild("Handle") and slotHandle.Handle:IsA("BasePart") then handle = slotHandle.Handle
				else handle = slotHandle:FindFirstChildWhichIsA("BasePart") end
			elseif obj:IsA("BasePart") then handle = obj
			else handle = obj:FindFirstChildWhichIsA("BasePart") end
			if handle then table.insert(result, { model = obj, handle = handle, slotHandle = slotHandle }) end
		end
		for _, child in ipairs(slots:GetChildren()) do add(child) end
		return result
	end
	local function cooldownText()
		local slots = workspace:FindFirstChild("Slots")
		if slots then
			for _, d in pairs(slots:GetDescendants()) do
				if d:IsA("TextLabel") and d.Name == "TimeText" then return d.Text end
			end
		end
		return "0:00"
	end
	local function spinSlot(slot)
		local grabEvents = ReplicatedStorage:FindFirstChild("GrabEvents")
		local setOwner = grabEvents and grabEvents:FindFirstChild("SetNetworkOwner")
		if not setOwner or not slot.handle then return end
		local cf = slot.handle.CFrame
		pcall(function() setOwner:FireServer(slot.handle, cf) end)
		if slot.slotHandle and slot.slotHandle:IsA("BasePart") then
			pcall(function() setOwner:FireServer(slot.slotHandle, cf) end)
		end
	end
	safe(function() return CoinBox:AddToggle("GalaxyPlayerAutoSpin", {
		Text = "Auto Spin Slots", Default = false,
		Callback = function(on)
			state.AutoSpin = on
			if not on then return end
			task.spawn(function()
				local index = 1
				while state.AutoSpin do
					task.wait(1)
					local slots = slotHandles()
					if #slots == 0 then continue end
					if index > #slots then index = 1 end
					local cd = cooldownText()
					if cd ~= "0:00" and cd ~= "" then continue end
					local slot = slots[index]
					local r = root()
					if not r or not slot.handle then index += 1; continue end
					local saved = r.CFrame
					r.CFrame = slot.handle.CFrame
					task.wait(0.5)
					spinSlot(slot)
					task.wait(0.8)
					if r and r.Parent then r.CFrame = saved end
					local spun = false
					for _ = 1, 8 do
						task.wait(0.25)
						local t = cooldownText()
						if t ~= "0:00" and t ~= "" then spun = true; break end
					end
					if spun then
						notify("Spun a slot")
						while state.AutoSpin do
							local t = cooldownText()
							if t == "0:00" or t == "" then break end
							task.wait(1)
						end
					else
						index += 1
						if index > #slots then
							notify("All slots might be broken")
							break
						end
					end
				end
			end)
		end,
	}) end)
	local cooldownLabel = safe(function() return CoinBox:AddLabel("Wait time: --:--") end)
	task.spawn(function()
		while true do
			task.wait(1)
			pcall(function()
				if cooldownLabel.SetText then cooldownLabel:SetText("Wait time: " .. cooldownText()) end
			end)
		end
	end)

	-- Animation
	local animations = {
		{ name = "Head Throw", id = 35154961 }, { name = "Floating Head", id = 121572214 },
		{ name = "Crouch", id = 182724289 }, { name = "Crawl", id = 282574440 },
		{ name = "Dino Walk", id = 204328711 }, { name = "Jumping Jack", id = 429681631 },
		{ name = "Hero Jump", id = 184574340 }, { name = "Faint", id = 181526230 },
		{ name = "Float", id = 313762630 }, { name = "Dab", id = 183412246 },
		{ name = "Spin Dance", id = 429730430 }, { name = "Moon Dance", id = 45834924 },
		{ name = "Punch", id = 204062532 }, { name = "Bow", id = 204292303 },
		{ name = "Sword Slash", id = 204295235 }, { name = "Barrel Roll", id = 136801964 },
		{ name = "Scared", id = 180612465 }, { name = "Arm Spin", id = 259438880 },
	}
	local animNames, animByName = {}, {}
	for _, anim in ipairs(animations) do
		table.insert(animNames, anim.name)
		animByName[anim.name] = anim.id
	end
	state.AnimName = animNames[1]
	local currentTrack = nil
	local function stopAnimation()
		local h = humanoid()
		local animator = h and h:FindFirstChildOfClass("Animator")
		if animator then
			for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
				pcall(function() track:Stop(0) end)
			end
		end
		currentTrack = nil
	end
	local function playAnimation()
		local h = humanoid()
		local animator = h and h:FindFirstChildOfClass("Animator")
		local id = animByName[state.AnimName]
		if not animator or not id then return end
		stopAnimation()
		local anim = Instance.new("Animation")
		anim.AnimationId = "rbxassetid://" .. tostring(id)
		local ok, track = pcall(function() return animator:LoadAnimation(anim) end)
		if not ok or not track then return end
		track.Priority = Enum.AnimationPriority.Action
		track.Looped = true
		track:Play()
		track:AdjustSpeed(state.AnimSpeed)
		currentTrack = track
	end
	local AnimBox = PlayerTab:AddLeftGroupbox("Animation", "activity")
	safe(function() return AnimBox:AddDropdown("GalaxyPlayerAnimation", {
		Text = "Animation", Values = animNames, Default = 1, Multi = false, Searchable = true,
		Callback = function(v)
			state.AnimName = v
			if state.AnimOn then playAnimation() end
		end,
	}) end)
	safe(function() return AnimBox:AddSlider("GalaxyPlayerAnimSpeed", {
		Text = "Animation Speed", Default = 1, Min = 1, Max = 100, Rounding = 0,
		Callback = function(v)
			state.AnimSpeed = v
			if currentTrack then pcall(function() currentTrack:AdjustSpeed(v) end) end
		end,
	}) end)
	safe(function() return AnimBox:AddToggle("GalaxyPlayerAnimOn", {
		Text = "Play Animation", Default = false,
		Callback = function(on)
			state.AnimOn = on
			if on then playAnimation() else stopAnimation() end
		end,
	}):AddKeyPicker("GalaxyPlayerAnimKey", { Default = "None", Text = "Animation Key", SyncToggleState = true }) end)
	LocalPlayer.CharacterAdded:Connect(function()
		currentTrack = nil
		if state.AnimOn then task.wait(0.5); playAnimation() end
	end)
end

-- ⑨ Defenseの機能（XOCU Premiumから持ってきたよ）
do
	local LocalPlayer = game:GetService("Players").LocalPlayer

	-- スイッチの状態を覚える箱
	local ToggleStates = {}
	local function SetToggleState(flag, value) ToggleStates[flag] = value end
	local function GetToggleState(flag) return ToggleStates[flag] or false end

	-- リセットする（元のScriptに無かったので作った）
	local function ResetPlayer(plr)
		local char = plr and plr.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then hum.Health = 0 end
	end

	-- XOCUの書き方（CreateToggleなど）をGalaxyのMenuに合わせる変換機
	local counter = 0
	local function wrapGroupbox(groupbox)
		local block = {}
		local function idx(flag)
			counter += 1
			return tostring(flag or "defense") .. "__galaxy" .. counter
		end
		local function dummy()
			local d = { Value = nil }
			function d:SetValue(v) self.Value = v end
			function d:Set(v) self.Value = v end
			function d:GetValue() return self.Value end
			function d:Refresh() end
			function d:SetItems() end
			function d:AddKeyPicker() return d end
			return d
		end
		local function wrapEl(el, values)
			if not el then return dummy() end
			local w = { _el = el, _values = values, Value = el.Value }
			function w:SetValue(v)
				if self._values then
					local found = false
					for _, x in ipairs(self._values) do if x == v then found = true break end end
					if not found then self.Value = v return end
				end
				self.Value = v
				if el.SetValue then pcall(function() el:SetValue(v) end) end
				if el.Value ~= nil then self.Value = el.Value end
			end
			function w:Set(v) self:SetValue(v) end
			function w:GetValue() if el.Value ~= nil then return el.Value end return self.Value end
			function w:Refresh(list)
				self._values = list
				if el.SetValues then pcall(function() el:SetValues(list) end) end
			end
			function w:SetItems(list) self:Refresh(list) end
			return w
		end
		function block:CreateToggle(info)
			local ok, el = pcall(function()
				return groupbox:AddToggle(idx(info.Flag or info.Name), {
					Text = info.Name, Default = info.Default or false,
					Tooltip = info.Tooltip, Callback = info.Callback,
				})
			end)
			if not ok then warn("Defense toggle failed:", info.Name, el) return dummy() end
			return wrapEl(el)
		end
		function block:CreateDropdown(info)
			local values = info.Items or info.List or {}
			local ok, el = pcall(function()
				return groupbox:AddDropdown(idx(info.Flag or info.Name), {
					Text = info.Name, Values = values, Default = info.Default,
					Multi = false, AllowNull = info.Default == nil,
					Tooltip = info.Tooltip, Callback = info.Callback,
				})
			end)
			if not ok then warn("Defense dropdown failed:", info.Name, el) return dummy() end
			return wrapEl(el, values)
		end
		function block:CreateButton(info)
			local ok, el = pcall(function()
				return groupbox:AddButton({ Text = info.Name, Func = info.Callback, Tooltip = info.Tooltip })
			end)
			if not ok then warn("Defense button failed:", info.Name, el) return dummy() end
			return wrapEl(el)
		end
		function block:CreateKeybind(info)
			local ok, el = pcall(function()
				local label = groupbox:AddLabel(info.Name)
				return label:AddKeyPicker(idx(info.Flag or info.Name), {
					Text = info.Name, Default = info.Default or "None", Mode = "Press",
					Callback = function() if info.Callback then info.Callback() end end,
				})
			end)
			if not ok then warn("Defense keybind failed:", info.Name, el) return dummy() end
			return wrapEl(el)
		end
		function block:CreateSlider(info)
			local ok, el = pcall(function()
				return groupbox:AddSlider(idx(info.Flag or info.Name), {
					Text = info.Name, Default = info.Default or 0,
					Min = info.Min or 0, Max = info.Max or 100, Rounding = info.Rounding or 0,
					Tooltip = info.Tooltip, Callback = info.Callback,
				})
			end)
			if not ok then warn("Defense slider failed:", info.Name, el) return dummy() end
			return wrapEl(el)
		end
		function block:CreateInput(info)
			local ok, el = pcall(function()
				return groupbox:AddInput(idx(info.Flag or info.Name), {
					Text = info.Name, Default = info.Default or "",
					Placeholder = info.Placeholder, Numeric = info.Numeric,
					Finished = info.Finished, Tooltip = info.Tooltip, Callback = info.Callback,
				})
			end)
			if not ok then warn("Defense input failed:", info.Name, el) return dummy() end
			return wrapEl(el)
		end
		return block
	end

	-- Defenseタブの箱（左と右）
	local DefenseGroup = wrapGroupbox(DefenseTab:AddLeftGroupbox("Defense Main", "shield"))
	local DefenseExtra = wrapGroupbox(DefenseTab:AddRightGroupbox("Defense Extra", "shield"))

	-- ↓↓ ここからXOCU PremiumのDefenseの準備と機能 ↓↓
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local PS = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local R = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = workspace
local Player = PS.LocalPlayer
local Camera = Workspace.CurrentCamera
local CE = RS:WaitForChild("CharacterEvents", 3)
local BeingHeld = Player:WaitForChild("IsHeld", 3)
local StruggleEvent = CE and CE:WaitForChild("Struggle", 5)
function notify(title, content, duration)
	Library:Notify({ Title = title or "Notice", Description = content or "", Time = duration or 5 })
end
local paintPartsBackup = {}
local paintConnections = {}
function deleteAllPaintParts()
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if obj:IsA("BasePart") and obj.Name == "PaintPlayerPart" then
			local clone = obj:Clone()
			clone.Archivable = true
			paintPartsBackup[obj:GetDebugId()] = {
				clone = clone,
				parent = obj.Parent
			}
			obj:Destroy()
		end
	end
end
local function restorePaintParts()
	for _, data in pairs(paintPartsBackup) do
		if data.clone and data.parent then
			data.clone.Parent = data.parent
		end
	end
	paintPartsBackup = {}
end
local function watchNewPaintParts()
	table.insert(paintConnections, Workspace.DescendantAdded:Connect(function(obj)
		if obj:IsA("BasePart") and obj.Name == "PaintPlayerPart" then
			task.defer(function()
				if obj and obj.Parent then
					local clone = obj:Clone()
					clone.Archivable = true
					paintPartsBackup[obj:GetDebugId()] = {
						clone = clone,
						parent = obj.Parent
					}
					obj:Destroy()
				end
			end)
		end
	end))
end
local function disconnectWatchers()
	for _, conn in ipairs(paintConnections) do
		if conn.Connected then
			conn:Disconnect()
		end
	end
	paintConnections = {}
end
local function setTouchQuery(state)
	local char = Workspace:FindFirstChild(Player.Name)
	if not char then
		return
	end
	for _, v in ipairs(char:GetChildren()) do
		if v:IsA("Part") or v:IsA("BasePart") then
			v.CanTouch = state
			v.CanQuery = state
		end
	end
end
local antiGucciConnection
local safePosition
local restoreFrames = 0
local function spawnBlobman()
	local args = {
		[1] = "CreatureBlobman",
		[2] = CFrame.new(0, 5000000, 0),
		[3] = Vector3.new(0, 60, 0)
	}
	pcall(function()
		ReplicatedStorage.MenuToys.SpawnToyRemoteFunction:InvokeServer(unpack(args))
	end)
	local folder = Workspace:WaitForChild(Player.Name .. "SpawnedInToys", 5)
	if folder and folder:FindFirstChild("CreatureBlobman") then
		local blob = folder.CreatureBlobman
		if blob:FindFirstChild("Head") then
			blob.Head.CFrame = CFrame.new(0, 50000, 0)
			blob.Head.Anchored = true
		end
		notify("Success", "Spawned a Blobman!", 3)
	end
end
local function startAntiGucci()
	local character = Player.Character or Player.CharacterAdded:Wait()
	local humanoid = character:WaitForChild("Humanoid", 5)
	local rootPart = character:WaitForChild("HumanoidRootPart", 5)
	safePosition = rootPart.Position
	local folder = Workspace:FindFirstChild(Player.Name .. "SpawnedInToys")
	local blob = folder and folder:FindFirstChild("CreatureBlobman")
	local seat = blob and blob:FindFirstChild("VehicleSeat")
	if not blob then
		spawnBlobman()
		task.wait(0.3)
		folder = Workspace:FindFirstChild(Player.Name .. "SpawnedInToys")
		blob = folder and folder:FindFirstChild("CreatureBlobman")
		seat = blob and blob:FindFirstChild("VehicleSeat")
	end
	if seat and seat:IsA("VehicleSeat") then
		rootPart.CFrame = seat.CFrame + Vector3.new(0, 2, 0)
		seat:Sit(humanoid)
	end
	humanoid:GetPropertyChangedSignal("Jump"):Connect(function()
		if humanoid.Jump and humanoid.Sit then
			restoreFrames = 15
			safePosition = rootPart.Position
		end
	end)
	if antiGucciConnection then
		antiGucciConnection:Disconnect()
	end
	antiGucciConnection = R.Heartbeat:Connect(function()
		if not rootPart or not humanoid then
			return
		end
		ReplicatedStorage.CharacterEvents.RagdollRemote:FireServer(rootPart, 0)
		if restoreFrames > 0 then
			rootPart.CFrame = CFrame.new(safePosition)
			restoreFrames = restoreFrames - 1
		end
	end)
	task.spawn(function()
		while humanoid.Sit do
			task.wait(1)
		end
		task.wait(0.5)
		rootPart.CFrame = CFrame.new(safePosition)
	end)
end
local function stopAntiGucci()
	if antiGucciConnection then
		antiGucciConnection:Disconnect()
		antiGucciConnection = nil
	end
	-- Unsit humanoid first so the server releases the seat
	local char = Player.Character
	local hum = char and char:FindFirstChild("Humanoid")
	if hum then
		hum.Sit = false
		pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
	end
	local blobFolder = Workspace:FindFirstChild(Player.Name .. "SpawnedInToys")
	if blobFolder and blobFolder:FindFirstChild("CreatureBlobman") then
		local blob = blobFolder.CreatureBlobman
		-- Fire server-side destroy remote so it fully removes server-side
		pcall(function()
			pcall(function() ReplicatedStorage.MenuToys.DestroyToy:FireServer(blob) end)
		end)
		task.wait(0.1)
		-- Fallback local destroy in case remote didn't work
		if blob and blob.Parent then
			blob:Destroy()
		end
	end
end
local antiGucciConnectionTrain
local safePositionTrain
local restoreFramesTrain = 0
local function startAntiGucciTrain()
	local character = Player.Character or Player.CharacterAdded:Wait()
	local humanoid = character:WaitForChild("Humanoid", 5)
	local rootPart = character:WaitForChild("HumanoidRootPart", 5)
	safePositionTrain = rootPart.Position
	local folder = (workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("AlwaysHereTweenedObjects"))
	local train = folder and folder:FindFirstChild("Train")
	local seat
	if train then
		for _, d in ipairs(train:GetDescendants()) do
			if d:IsA("Seat") then
				seat = d
				break
			end
		end
	end
	if seat then
		rootPart.CFrame = seat.CFrame + Vector3.new(0, 2, 0)
		seat:Sit(humanoid)
	end
	humanoid:GetPropertyChangedSignal("Jump"):Connect(function()
		if humanoid.Jump and humanoid.Sit then
			restoreFramesTrain = 15
			safePositionTrain = rootPart.Position
		end
	end)
	if antiGucciConnectionTrain then
		antiGucciConnectionTrain:Disconnect()
	end
	antiGucciConnectionTrain = R.Heartbeat:Connect(function()
		if not rootPart or not humanoid then
			return
		end
		ReplicatedStorage.CharacterEvents.RagdollRemote:FireServer(rootPart, 0)
		if restoreFramesTrain > 0 then
			rootPart.CFrame = CFrame.new(safePositionTrain)
			restoreFramesTrain = restoreFramesTrain - 1
		end
	end)
	task.spawn(function()
		while humanoid.Sit do
			task.wait(1)
		end
		task.wait(0.5)
		rootPart.CFrame = CFrame.new(safePositionTrain)
	end)
end
local function stopAntiGucciTrain()
	if antiGucciConnectionTrain then
		antiGucciConnectionTrain:Disconnect()
		antiGucciConnectionTrain = nil
	end
	local trainFolder = (workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("AlwaysHereTweenedObjects"))
	if trainFolder and trainFolder:FindFirstChild("Train") then
		ResetPlayer(game.Players.LocalPlayer)
	end
end

local antiGrabExplosionConn, antiGrabHeldConn, antiGrabStruggleConn, antiGrabHumConn, antiGrabAnchorConn
local antiGrabRootCF, antiGrabRootPos, antiGrabHardFreeze = nil, nil, false
local function antiGrabUnfreeze(char)
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if hrp then
		hrp.Anchored = false
		if hrp:FindFirstChild("FreezeJoint") then
			hrp.FreezeJoint:Destroy()
		end
	end
	antiGrabHardFreeze = false
	if antiGrabAnchorConn then
		antiGrabAnchorConn:Disconnect()
		antiGrabAnchorConn = nil
	end
end
local function antiGrabFreezeInPlace(char)
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return
	end
	antiGrabRootCF = hrp.CFrame
	antiGrabRootPos = hrp.Position
	antiGrabHardFreeze = true
	if not hrp:FindFirstChild("FreezeJoint") then
		local align = Instance.new("AlignPosition")
		align.Name = "FreezeJoint"
		align.Mode = Enum.PositionAlignmentMode.OneAttachment
		align.MaxForce = 1e6
		align.MaxVelocity = 0
		align.Responsiveness = 200
		local att = Instance.new("Attachment", hrp)
		align.Attachment0 = att
		align.Position = antiGrabRootPos
		align.Parent = hrp
	end
	antiGrabAnchorConn = R.Heartbeat:Connect(function()
		if antiGrabHardFreeze and hrp then
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
			hrp.CFrame = antiGrabRootCF
		end
	end)
end
local function antiGrabReconnect()
	local char = Player.Character or Player.CharacterAdded:Wait()
	local hum = char:WaitForChild("Humanoid", 5)
	local hrp = char:WaitForChild("HumanoidRootPart", 5)
	local fp = hrp:FindFirstChild("FirePlayerPart")
	if fp then
		fp:Destroy()
	end
	if antiGrabHumConn then
		antiGrabHumConn:Disconnect()
	end
	antiGrabHumConn = hum.Changed:Connect(function(p)
		if p == "Sit" and hum.Sit then
			if not (hum.SeatPart and tostring(hum.SeatPart.Parent) == "CreatureBlobman") then
				hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
				hum.Sit = false
			end
		end
	end)
end
do
    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local RunService = game:GetService("RunService")
    local ContextActionService = game:GetService("ContextActionService")
    local LocalPlayer = Players.LocalPlayer

    -- Localized state management (replaces getgenv and ACGE)
    local antiGrabActive = false
    local antiGrabConnection = nil
    local spawnTick = nil

    DefenseGroup:CreateToggle({
        Name = "No-Sit Gucci (Anti-Grab)",
        Flag = "SeatlessGucciAntiGrab",
        Default = false,
        Callback = function(Value)
            if SetToggleState then SetToggleState("SeatlessGucciAntiGrab", Value) end
            antiGrabActive = Value

            if Value then
                if not antiGrabConnection then
                    antiGrabConnection = RunService.RenderStepped:Connect(function()
                        if not antiGrabActive then return end
                        
                        local char = LocalPlayer.Character
                        if not char then return end

                        local hum = char:FindFirstChild("Humanoid")
                        local root = char:FindFirstChild("HumanoidRootPart")
                        local myToys = workspace:FindFirstChild(LocalPlayer.Name .. "SpawnedInToys")
                        local ocarina = myToys and myToys:FindFirstChild("InstrumentWoodwindOcarina")
                        
                        if ocarina then
                            -- Check if we are currently being grabbed
                            for _, prt in ipairs(char:GetChildren()) do
                                local owner = prt:FindFirstChild("PartOwner")
                                if owner and owner.Value ~= "" then
                                    local holdPart = ocarina:FindFirstChild("HoldPart")
                                    local holdFunc = holdPart and holdPart:FindFirstChild("HoldItemRemoteFunction")
                                    
                                    if holdFunc then
                                        task.spawn(function()
                                            pcall(function() holdFunc:InvokeServer(ocarina, char) end)
                                        end)

                                        local menuToys = ReplicatedStorage:FindFirstChild("MenuToys")
                                        local destroyToy = menuToys and menuToys:FindFirstChild("DestroyToy")
                                        if destroyToy then
                                            pcall(function() destroyToy:FireServer(ocarina) end)
                                        end
                                        
                                        if hum then
                                            hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
                                            hum.AutoRotate = true
                                            if hum.Sit then
                                                hum.Sit = false
                                            end
                                        end

                                        pcall(function()
                                            ContextActionService:UnbindAction("Escape")
                                            ContextActionService:UnbindAction("JumpRemover")
                                        end)
                                        
                                        owner.Value = ""
                                    end
                                end
                            end
                        else
                            -- Spawn logic if Ocarina doesn't exist
                            local canSpawn = LocalPlayer:FindFirstChild("CanSpawnToy")
                            if canSpawn and canSpawn.Value and not spawnTick then
                                spawnTick = tick()
                                task.spawn(function()
                                    local menuToys = ReplicatedStorage:FindFirstChild("MenuToys")
                                    local spawnFunc = menuToys and menuToys:FindFirstChild("SpawnToyRemoteFunction")
                                    if spawnFunc then
                                        pcall(function()
                                            spawnFunc:InvokeServer(
                                                "InstrumentWoodwindOcarina",
                                                CFrame.new(1e5, 1e5, 1e5),
                                                Vector3.zero
                                            )
                                        end)
                                    end
                                end)
                            elseif spawnTick and tick() - spawnTick > 1 and not (myToys and myToys:FindFirstChild("InstrumentWoodwindOcarina")) then
                                spawnTick = nil
                            end

                            -- Grab escape fallback
                            local grabbed = false
                            for _, prt in ipairs(char:GetChildren()) do
                                local owner = prt:FindFirstChild("PartOwner")
                                if owner and owner.Value ~= "" then
                                    grabbed = true
                                    break
                                end
                            end

                            if grabbed then
                                local charEvents = ReplicatedStorage:FindFirstChild("CharacterEvents")
                                if charEvents then
                                    local struggle = charEvents:FindFirstChild("Struggle")
                                    local ragdollRemote = charEvents:FindFirstChild("RagdollRemote")
                                    
                                    if struggle then pcall(function() struggle:FireServer(LocalPlayer) end) end
                                    if ragdollRemote and root then pcall(function() ragdollRemote:FireServer(root, 0) end) end
                                end
                                
                                if hum and type(stopOcarinaAnim) == "function" then
                                    pcall(stopOcarinaAnim, hum)
                                end
                            end
                        end

                        if hum and type(stopOcarinaAnim) == "function" then
                            pcall(stopOcarinaAnim, hum)
                        end
                    end)
                end
            else
                if antiGrabConnection then
                    antiGrabConnection:Disconnect()
                    antiGrabConnection = nil
                end
            end
        end
    })
end
local autoStruggleConn = nil
local AntiGrabEnabled = false
local HeldConnection = nil

do
    local RunService = game:GetService("RunService")
    local AntiGrab = false
    local AntiGrabProc = false
    local AGWalk = false
    local Cons = {}
    
    local function DiscAll()
        for k, v in pairs(Cons) do
            if v then v:Disconnect() end
        end
        table.clear(Cons)
    end

    local function ApplyAntiGrab(char)
        if not char or not AntiGrab then return end
        
        local hrp = char:WaitForChild("HumanoidRootPart", 5)
        local hum = char:WaitForChild("Humanoid", 5)
        local head = char:WaitForChild("Head", 5)
        local torso = char:WaitForChild("Torso", 5) or char:WaitForChild("UpperTorso", 5)
        if not (hrp and hum and head and torso) then return end

        local beingHeld = char:FindFirstChild("BeingHeld")
        local wasRagdolled = false

        Cons["AGCFrameLimbing"] = RunService.Heartbeat:Connect(function()
            local ragdolled = hum:FindFirstChild("Ragdolled")
            
            if ragdolled and ragdolled.Value then
                wasRagdolled = true
                local leftArm = char:FindFirstChild("Left Arm")
                local rightArm = char:FindFirstChild("Right Arm")
                local leftLeg = char:FindFirstChild("Left Leg")
                local rightLeg = char:FindFirstChild("Right Leg")

                if leftArm then leftArm.CFrame = torso.CFrame * CFrame.new(-1.5, 0, 0); leftArm.CanCollide = false end
                if rightArm then rightArm.CFrame = torso.CFrame * CFrame.new(1.5, 0, 0); rightArm.CanCollide = false end
                if leftLeg then leftLeg.CFrame = torso.CFrame * CFrame.new(-0.5, -2, 0); leftLeg.CanCollide = false end
                if rightLeg then rightLeg.CFrame = torso.CFrame * CFrame.new(0.5, -2, 0); rightLeg.CanCollide = false end
            elseif wasRagdolled then
                wasRagdolled = false
                local limbs = {"Left Arm", "Right Arm", "Left Leg", "Right Leg"}
                for _, limbName in ipairs(limbs) do
                    local limb = char:FindFirstChild(limbName)
                    if limb then limb.CanCollide = true end
                end
            end
        end)

        Cons["AGHead"] = head.ChildAdded:Connect(function(PartOwner)
            if PartOwner.Name == "PartOwner" then
                if not AntiGrabProc then
                    AntiGrabProc = true
                    hum.Sit = false
                    
                    pcall(function() StruggleEvent:FireServer(Player) end)
                    
                    task.spawn(function() 
                        while (head and head:FindFirstChild("PartOwner")) or (beingHeld and beingHeld.Value) do
                            pcall(function() StruggleEvent:FireServer(Player) end)
                            pcall(function() ReplicatedStorage.CharacterEvents.RagdollRemote:FireServer(hrp, 0) end)
                            task.wait()
                        end
                    end)
                    
                    task.spawn(function()
                        hrp.Anchored = true
                        if not AGWalk then
                            AGWalk = true
                            pcall(function()
                                while (head and head:FindFirstChild("PartOwner")) or (beingHeld and beingHeld.Value) do
                                    hrp.CFrame = hrp.CFrame + hum.MoveDirection * 0.43
                                    task.wait()
                                end
                            end)
                        end
                        hrp.Anchored = false
                        AntiGrabProc = false
                        AGWalk = false
                    end)
                end
            end
        end)
        
        local weldHRP = hrp:WaitForChild("WeldHRP", 5)
        if weldHRP then
            Cons["AGWeld"] = weldHRP.Changed:Connect(function()
                if hrp.WeldHRP.Enabled then
                    task.spawn(function()
                        while hrp.WeldHRP.Enabled and task.wait() do
                            hum.Sit = false
                            hum.AutoRotate = true
                            hum.HipHeight = 0
                            pcall(function() head.CFrame = hrp.CFrame + Vector3.new(0, 1.35, 0) end)
                        end
                        hum.HipHeight = 0
                    end)
                end
            end)
        end
    end

    DefenseGroup:CreateToggle({
        Name = "Anti-Grab Strongest",
        Flag = "AntiGrab",
        Default = false,
        Callback = function(Value)
            AntiGrab = Value
            DiscAll()
            
            if AntiGrab then
                ApplyAntiGrab(Player.Character)
                Cons["AGChar"] = Player.CharacterAdded:Connect(ApplyAntiGrab)
            else
                local char = Player.Character
                if char then
                    local hrp = char:FindFirstChild("HumanoidRootPart")
                    if hrp then hrp.Anchored = false end
                    
                    local limbs = {"Left Arm", "Right Arm", "Left Leg", "Right Leg"}
                    for _, limbName in ipairs(limbs) do
                        local limb = char:FindFirstChild(limbName)
                        if limb then limb.CanCollide = true end
                    end
                end
            end
        end
    })
end

RunService = game:GetService('RunService')
Players = game:GetService('Players')
ReplicatedStorage = game:GetService('ReplicatedStorage')
local _dummyRemote = { FireServer = function() end, InvokeServer = function() end }
local _menuToys = ReplicatedStorage:FindFirstChild("MenuToys")
DestroyToy = (_menuToys and _menuToys:FindFirstChild("DestroyToy")) or _dummyRemote
SpawnToyRemoteFunction = (_menuToys and _menuToys:FindFirstChild("SpawnToyRemoteFunction")) or _dummyRemote
GrabEvents = ReplicatedStorage:FindFirstChild("GrabEvents")
SetNetworkOwner = (GrabEvents and GrabEvents:FindFirstChild("SetNetworkOwner")) or _dummyRemote
CharacterEvents = ReplicatedStorage:FindFirstChild("CharacterEvents")
RagdollRemote = (CharacterEvents and CharacterEvents:FindFirstChild("RagdollRemote")) or _dummyRemote
GUE = false
GUTYPE = 'CreatureBlobman'
inexistance = {}

local itm
local sp
local sv
local humconnection
local LocalPlayer = game.Players.LocalPlayer

local gucciTypes = {
    ['Blobman'] = 'CreatureBlobman',
    ['Tractor'] = 'TractorGreen',
    ['Santa Sleigh'] = 'SantaSleigh'
}

local selectedGucciType = 'CreatureBlobman'

function getCharParts()
    local char = LocalPlayer.Character
    if not char then
        return nil, nil
    end
    return char:FindFirstChild('Humanoid'), char:FindFirstChild('HumanoidRootPart')
end

hum, hrp = getCharParts()

local characterAddedConnection
gucciRunning = false

function diddle()
    if itm then
        for _, prt in pairs(itm:GetChildren())do
            if prt:IsA('BasePart') then
                prt.CanCollide = false
            end
        end
    end
    hrp.CFrame = sp
    hrp.AssemblyLinearVelocity = sv
    hum:GetPropertyChangedSignal('SeatPart'):Once(diddle)
end

function checkgrab(part)
    pcall(function()
        SetNetworkOwner:FireServer(part, part.CFrame)
    end)
end

function gucciblob()
    if gucciRunning then
        return
    end
    gucciRunning = true

    local guccion = false
    local tickyticky = tick()

    while GUE do
        hum, hrp = getCharParts()

        if hum and hrp then
            local dt = tick() - tickyticky
            tickyticky = tick()

            if itm and itm:FindFirstChild('VehicleSeat') then
                local occupant = itm.VehicleSeat.Occupant
                if occupant and occupant ~= hum then
                    task.spawn(function()
                        DestroyToy:FireServer(itm)
                    end)
                    itm = nil
                    guccion = false
                    inexistance = {}
                    task.wait(0.1)
                    if LocalPlayer.CanSpawnToy.Value then
                        task.spawn(function()
                            SpawnToyRemoteFunction:InvokeServer(selectedGucciType, hrp.CFrame * CFrame.new(0, 100000000, 10), Vector3.new(0, 0, 0))
                        end)
                    end
                    task.wait()
                    continue
                end
            end

            if itm and itm.Parent and not ((itm:FindFirstChild('HumanoidRootPart') or itm:FindFirstChild('SoundPart')) and itm:FindFirstChild('VehicleSeat') and (not itm.VehicleSeat.Occupant or itm.VehicleSeat.Occupant ~= hum) or inexistance[itm] < 1) then
                task.spawn(function()
                    DestroyToy:FireServer(itm)
                end)
            else
                local toyFolder = workspace:FindFirstChild(LocalPlayer.Name .. 'SpawnedInToys')
                itm = toyFolder and toyFolder:FindFirstChild(selectedGucciType)
            end

            if not sp or not hum.SeatPart then
                sp = hrp.CFrame
                sv = hrp.AssemblyLinearVelocity
            end

            if humconnection ~= hum then
                humconnection = hum
                hum:GetPropertyChangedSignal('SeatPart'):Once(diddle)
            end

            local wait = true

            if itm then
                inexistance[itm] = (inexistance[itm] or 0) + dt

                if (itm:FindFirstChild('HumanoidRootPart') or itm:FindFirstChild('SoundPart')) and itm:FindFirstChild('VehicleSeat') and (not itm.VehicleSeat.Occupant or itm.VehicleSeat.Occupant == hum) then
                    if not guccion then
                        (itm:FindFirstChild('HumanoidRootPart') or itm:FindFirstChild('SoundPart')).AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    end

                    local diddy = itm.VehicleSeat
                    diddy.Parent = nil
                    diddy.Parent = itm

                    if not checkgrab(itm) and (hrp.CFrame.Position - (itm:FindFirstChild('HumanoidRootPart') or itm:FindFirstChild('SoundPart')).CFrame.Position).Magnitude < 28 then
                        for _, prt in pairs(itm:GetChildren())do
                            if prt:IsA('BasePart') and prt.CanQuery then
                                SetNetworkOwner:FireServer(prt, CFrame.lookAt(hrp.CFrame.Position, prt.CFrame.Position))
                            end
                        end
                    end

                    if not hum.SeatPart then
                        hum.Sit = false
                    else
                        wait = false
                        task.wait()
                    end

                    if hrp and hum and (itm:FindFirstChild('HumanoidRootPart') or itm:FindFirstChild('SoundPart')) and itm:FindFirstChild('VehicleSeat') and (not itm.VehicleSeat.Occupant or itm.VehicleSeat.Occupant == hum) then
                        local ragdolled = hum:FindFirstChild('Ragdolled')
                        if ragdolled and ragdolled.Value then
                            guccion = false
                        end

                        if itm.VehicleSeat.Occupant == hum then
                            guccion = true
                        elseif not guccion then
                            task.wait()
                            wait = false
                            if (itm:FindFirstChild('HumanoidRootPart') or itm:FindFirstChild('SoundPart')) and itm:FindFirstChild('VehicleSeat') and (not itm.VehicleSeat.Occupant or itm.VehicleSeat.Occupant == hum) then
                                local ragdolled2 = hum:FindFirstChild('Ragdolled')
                                if not ragdolled2 or not ragdolled2.Value then
                                    itm.VehicleSeat:Sit(hum)
                                    RagdollRemote:FireServer(hrp, 0.016)
                                end
                            end
                        end

                        if guccion then
                            (itm:FindFirstChild('HumanoidRootPart') or itm:FindFirstChild('SoundPart')).AssemblyLinearVelocity = Vector3.new(0, 1e15, 0)
                        else
                            if inexistance[itm] >= game.Stats.Network.ServerStatsItem['Data Ping']:GetValue() / 250 then
                                task.spawn(function()
                                    DestroyToy:FireServer(itm)
                                end)
                                hum.Sit = true
                            end
                        end
                    end
                else
                    if guccion then
                        hum.Sit = true
                    end
                    guccion = false
                    if inexistance[itm] >= 1 then
                        task.spawn(function()
                            DestroyToy:FireServer(itm)
                        end)
                        if LocalPlayer.CanSpawnToy.Value then
                            task.spawn(function()
                                SpawnToyRemoteFunction:InvokeServer(selectedGucciType, hrp.CFrame * CFrame.new(0, 100000000, 10), Vector3.new(0, 0, 0))
                            end)
                        end
                    end
                end
            else
                if guccion then
                    guccion = false
                    hum.Sit = true
                end
                if LocalPlayer.CanSpawnToy.Value then
                    task.spawn(function()
                        SpawnToyRemoteFunction:InvokeServer(selectedGucciType, hrp.CFrame * CFrame.new(0, 100000000, 10), Vector3.new(0, 0, 0))
                    end)
                end
            end

            if wait then
                task.wait()
                hum.Sit = false
            end
        else
            task.wait()
        end
    end
    gucciRunning = false
end

function onCharacterAdded(char)
    if not GUE then
        return
    end
    if itm and itm.Parent then
        task.spawn(function()
            DestroyToy:FireServer(itm)
        end)
    end
    itm = nil
    inexistance = {}
    humconnection = nil
    sp = nil
    sv = nil
    gucciRunning = false

    char:WaitForChild('Humanoid', 10)
    char:WaitForChild('HumanoidRootPart', 10)

    hum, hrp = getCharParts()
    task.wait(0.5)
    task.spawn(gucciblob)
end

if characterAddedConnection then
    characterAddedConnection:Disconnect()
end

characterAddedConnection = LocalPlayer.CharacterAdded:Connect(onCharacterAdded)

DefenseGroup:CreateDropdown({
    Name = "Gucci Type",
    Items = {"Blobman", "Tractor", "Santa Sleigh"},
    Default = "Blobman",
    Callback = function(Value)
        selectedGucciType = gucciTypes[Value] or 'CreatureBlobman'
    end
})

DefenseGroup:CreateToggle({
    Name = "[Gucci] Anti-Grab",
    Tooltip = 'Nobody can touch you',
    Default = false,
    Callback = function(Value)
        GUE = Value
        if Value then
            task.spawn(gucciblob)
        else
            if itm and itm.Parent then
                task.spawn(function()
                    DestroyToy:FireServer(itm)
                end)
            end
            itm = nil
        end
    end
})

local autoGucciActiveTrain =  false
DefenseGroup:CreateToggle({
	Name = "Anti-Gucci (Train)",
        Flag = "Anti Gucci (Train)",
	Default = false,
	Callback = function(Value)
        SetToggleState("Anti Gucci (Train)", Value)
		autoGucciActiveTrain = Value
		if Value then
			startAntiGucciTrain()
			notify("System", "Gucci Active", 3)
			task.spawn(function()
				while autoGucciActiveTrain do
					local trainFolder = (workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("AlwaysHereTweenedObjects"))
					local trainExists = trainFolder and trainFolder:FindFirstChild("Train")
					if not trainExists then
						stopAntiGucciTrain()
						notify("System", "Train is gone", 3)
						local retries = 0
						repeat
							task.wait(0.2)
							retries = retries + 1
							trainFolder = (workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("AlwaysHereTweenedObjects"))
						until (trainFolder and trainFolder:FindFirstChild("Train")) or retries > 25 or not autoGucciActiveTrain
						if autoGucciActiveTrain and trainFolder and trainFolder:FindFirstChild("Train") then
							startAntiGucciTrain()
							notify("System", "Train is back", 3)
						end
					end
					task.wait(0.5)
				end
			end)
		else
			autoGucciActiveTrain = false
			stopAntiGucciTrain()
			notify("System", "Turned Gucci off", 3)
		end
	end
})

-- Anti Ragdoll (On Blob)
do
    local AntiRagBlob = false
    local RagdolledSit = false
    local Cons = {}

    local function ApplyAntiRagdoll(char)
        if not char or not AntiRagBlob then return end
        
        local hum = char:WaitForChild("Humanoid", 5)
        local HRP = char:WaitForChild("HumanoidRootPart", 5)
        if not (hum and HRP) then return end
        
        if Cons["ARSeat"] then Cons["ARSeat"]:Disconnect() end
        Cons["ARSeat"] = hum:GetPropertyChangedSignal("SeatPart"):Connect(function()
            if hum.SeatPart and hum.SeatPart.Parent and hum.SeatPart.Parent.Name == "CreatureBlobman" and not RagdolledSit then
                RagdolledSit = true
                local Seat = hum.SeatPart
                while not hum.Sit do task.wait() end
                
                ReplicatedStorage.CharacterEvents.RagdollRemote:FireServer(HRP, 3)
                
                local ragdolledVal = hum:FindFirstChild("Ragdolled")
                while ragdolledVal and not ragdolledVal.Value and not hum.Sit do task.wait() end
                
                task.wait(0.4)
                hum.Sit = false
                Seat:Sit(hum)
                
                task.delay(0.25, function()
                    while hum and hum.SeatPart do
                        ReplicatedStorage.CharacterEvents.RagdollRemote:FireServer(HRP, 1)
                        task.wait(0.05)
                    end
                    RagdolledSit = false
                end)
            end
        end)
    end

    DefenseGroup:CreateToggle({
        Name = "Anti-Ragdoll (On Blob)",
        Flag = "AntiRagdoll",
        Default = false,
        Callback = function(Value)
            AntiRagBlob = Value
            RagdolledSit = false
            
            if Cons["ARChar"] then Cons["ARChar"]:Disconnect() end
            if Cons["ARSeat"] then Cons["ARSeat"]:Disconnect() end
            
            if AntiRagBlob then
                ApplyAntiRagdoll(Player.Character)
                Cons["ARChar"] = Player.CharacterAdded:Connect(ApplyAntiRagdoll)
            end
        end
    })
end


DefenseGroup:CreateToggle({
    Name = "Anti-Snowball",
    Flag = "LoopRagdoll",
    Default = false,
    Callback = function(Value)
        SetToggleState("LoopRagdoll", Value)
        loopRagdoll = Value
        
        if Value then
            task.spawn(function()
                while loopRagdoll and task.wait(0.05) do
                    pcall(function()
                        local char = Player.Character
                        local hrp = char and char:FindFirstChild("HumanoidRootPart")
                        if hrp then
                            ReplicatedStorage.CharacterEvents.RagdollRemote:FireServer(hrp, 0.5)
                        end
                    end)
                end
            end)
        end
    end
})
antiblob = false
antiblobConnection = nil
truePosPart = nil

DefenseGroup:CreateToggle({
    Name = "Auto Reset",
        Flag = "Auto Reset",
    Default = false,
    Callback = function(v)
        SetToggleState("Auto Reset", Value)
        -- Clear old connection
        if _G.AutoResetCon then _G.AutoResetCon:Disconnect() end

        if v then
            _G.AutoResetCon = game:GetService("ReplicatedStorage").GameCorrectionEvents.GameCorrectionsNotify.OnClientEvent:Connect(function(r)
                if r == "Flying" then
                    local char = game:GetService("Players").LocalPlayer.Character
                    local hum = char and char:FindFirstChildOfClass("Humanoid")
                    
                    if hum then
                        Library:Notify("Auto Reset [Anti-Ban]", 4)
                        -- Break Joint/Health is more reliable for "Defense" than ChangeState
                        char:BreakJoints() 
                        hum.Health = 0
                    end
                end
            end)
        end
    end
})
DefenseGroup:CreateToggle({
    Name = "Auto Leave",
    Flag = "Auto Leave",
    Default = false,
    Callback = function(v)
        SetToggleState("Auto Leave", v)
        
        -- Clear old connection to prevent memory leaks or duplicate firing
        if _G.AutoLeaveCon then _G.AutoLeaveCon:Disconnect() end

        if v then
            local warnTimestamps = {} -- Table to track when warnings happen

            _G.AutoLeaveCon = game:GetService("ReplicatedStorage").GameCorrectionEvents.GameCorrectionsNotify.OnClientEvent:Connect(function(r)
                if r == "Flying" then
                    local currentTime = os.clock()
                    table.insert(warnTimestamps, currentTime)

                    -- Clean up timestamps that are older than 1 second
                    for i = #warnTimestamps, 1, -1 do
                        if currentTime - warnTimestamps[i] > 1 then
                            table.remove(warnTimestamps, i)
                        end
                    end

                    -- If 3 or more warnings happened in the last second, auto-leave
                    if #warnTimestamps >= 3 then
                        game:GetService("Players").LocalPlayer:Kick("XOCU Safety: Disconnected to prevent ban.")
                    end
                end
            end)
        end
    end
})
DefenseGroup:CreateToggle({
    Name = "Anti-Fall",
        Flag = "Anti Void",
    Default = false,
    Callback = function(v)
        SetToggleState("Anti Void", Value)
        if v then
            workspace.FallenPartsDestroyHeight = 0/0
        else
            workspace.FallenPartsDestroyHeight = -100
        end
    end
})

local RunService = game:GetService("RunService")
local plr = game:GetService("Players").LocalPlayer
local rs = game:GetService("ReplicatedStorage")

local notifyCooldowns = {}
local AntiBlobConnection = nil
local AntiBlobT = false

function CheckBlob(blob, myHRP, myAttach, humanoid, source)
    local script = blob:FindFirstChild("BlobmanSeatAndOwnerScript")
    if not script then return end

    for _, side in ipairs({"Left", "Right"}) do
        local detector = blob:FindFirstChild(side .. "Detector")
        if not detector then continue end

        local weld = detector:FindFirstChild(side .. "Weld")
        local align = detector:FindFirstChild(side .. "AlignOrientation")

        if weld and weld:IsA("AlignPosition") and weld.Attachment0 == myAttach then
            local msg = source .. " → " .. side .. " Grab"
            local now = tick()

            if not notifyCooldowns[msg] or (now - notifyCooldowns[msg]) >= 2 then
    notifyCooldowns[msg] = now
    notify("[ ✊ ]", msg, 3)
            end

            local success, errorMsg = pcall(function()
                rs.CharacterEvents.RagdollRemote:FireServer(myHRP, 0)

                local myChar = plr.Character
                if not myChar then return end

                local myHD = myChar:FindFirstChild("Head")
                local myLA = myChar:FindFirstChild("Left Arm")
                local myRA = myChar:FindFirstChild("Right Arm")
                local myLL = myChar:FindFirstChild("Left Leg")
                local myLR = myChar:FindFirstChild("Right Leg")

                if humanoid then
                    humanoid.PlatformStand = true
                end

                local bodyParts = {}

                if myHRP then table.insert(bodyParts, myHRP) end
                if myHD then table.insert(bodyParts, myHD) end
                if myLA then table.insert(bodyParts, myLA) end
                if myRA then table.insert(bodyParts, myRA) end
                if myLL then table.insert(bodyParts, myLL) end
                if myLR then table.insert(bodyParts, myLR) end

                for _, part in ipairs(bodyParts) do
                    part.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    part.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
                end

                align.Attachment0 = nil
                weld.Attachment0 = nil
                weld.Enabled = false
                align.Enabled = false

                for _, part in ipairs(bodyParts) do
                    part.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    part.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
                end

                weld.Enabled = true
                align.Enabled = true

                if humanoid then
                    humanoid.PlatformStand = false
                end

                for _, part in ipairs(bodyParts) do
                    part.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    part.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
                end
            end)

            if not success then
                warn("CheckBlob: " .. errorMsg)
            end
        end
    end
end

function AntiBlobF()
    if AntiBlobConnection then
        AntiBlobConnection:Disconnect()
        AntiBlobConnection = nil
    end

    AntiBlobConnection = RunService.Stepped:Connect(function()
        if not AntiBlobT then
            if AntiBlobConnection then
                AntiBlobConnection:Disconnect()
                AntiBlobConnection = nil
            end
            return
        end

        local myChar = plr.Character
        if not myChar then return end
        local humanoid = myChar:FindFirstChild("Humanoid")
        local myHRP = myChar:FindFirstChild("HumanoidRootPart")

        local myAttach = myHRP and myHRP:FindFirstChild("RootAttachment")

        if not (myHRP and myAttach) then
            return
        end

        local inv = workspace:FindFirstChild(plr.Name .. "SpawnedInToys")
        if inv then
            for _, blob in ipairs(inv:GetChildren()) do
                if blob.Name == "CreatureBlobman" then
                    local occupantName = "{me}"
                    local vehicleSeat = blob:FindFirstChild("VehicleSeat")
                    if vehicleSeat and vehicleSeat.Occupant then
                        local character = vehicleSeat.Occupant.Parent
                        if character then
                            local player = game.Players:GetPlayerFromCharacter(character)
                            if player then
                                occupantName = player.Name
                            end
                        end
                    end
                    CheckBlob(blob, myHRP, myAttach, humanoid, occupantName)
                end
            end
        end

        for _, player in ipairs(game.Players:GetPlayers()) do
            if player ~= plr then
                local invs = workspace:FindFirstChild(player.Name .. "SpawnedInToys")
                if invs then
                    for _, blob in ipairs(invs:GetChildren()) do
                        if blob.Name == "CreatureBlobman" then
                            local occupantName = player.Name
                            local vehicleSeat = blob:FindFirstChild("VehicleSeat")
                            if vehicleSeat and vehicleSeat.Occupant then
                                local character = vehicleSeat.Occupant.Parent
                                if character then
                                    local occupantPlayer = game.Players:GetPlayerFromCharacter(character)
                                    if occupantPlayer then
                                        occupantName = occupantPlayer.Name
                                    end
                                end
                            end
                            CheckBlob(blob, myHRP, myAttach, humanoid, occupantName)
                        end
                    end
                end
            end
        end

        local plots = workspace:FindFirstChild("PlotItems")
        if plots then
            for i = 1, 5 do
                local plot = plots:FindFirstChild("Plot" .. i)
                if plot then
                    for _, blob in ipairs(plot:GetChildren()) do
                        if blob.Name == "CreatureBlobman" then
                            local occupantName = "Plot " .. i
                            local vehicleSeat = blob:FindFirstChild("VehicleSeat")
                            if vehicleSeat and vehicleSeat.Occupant then
                                local character = vehicleSeat.Occupant.Parent
                                if character then
                                    local player = game.Players:GetPlayerFromCharacter(character)
                                    if player then
                                        occupantName = player.Name
                                    end
                                end
                            end
                            CheckBlob(blob, myHRP, myAttach, humanoid, occupantName)
                        end
                    end
                end
            end
        end
    end)
end

DefenseGroup:CreateToggle({
    Name = "Anti-Blob",
    Flag = "AntiBlobKick",
    Default = false,
    Callback = function(Value)
        AntiBlobT = Value
        if AntiBlobT then
            AntiBlobF()
        end
    end,
})

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer

-- Fix 1: Pull helper functions OUTSIDE the callback to prevent memory leaks
local function OAA_getCharacter(player)
    return player.Character
end

local function OAA_getHumanoidRootPart(character)
    return character and character:FindFirstChild("HumanoidRootPart")
end

local function OAA_getHumanoid(character)
    return character and character:FindFirstChild("Humanoid")
end

local function OAA_getDistance(part1, part2)
    return (part1.Position - part2.Position).Magnitude
end

local function OAA_setNetworkOwner(part, cframe)
    task.spawn(function()
        -- Use FindFirstChild/WaitForChild safely
        local grabEvents = ReplicatedStorage:FindFirstChild("GrabEvents")
        if grabEvents then
            local setNetworkOwnerRemote = grabEvents:FindFirstChild("SetNetworkOwner")
            if setNetworkOwnerRemote then
                setNetworkOwnerRemote:FireServer(part, cframe)
            end
        end
    end)
end

-- Fix 2: Prevent DescendantAdded from stacking multiple connections
local antiBlob1T = false
local blobConnection = nil

local function antiBlob1F()
    antiBlob1T = true
    if not blobConnection then
        blobConnection = workspace.DescendantAdded:Connect(function(toy)
            if toy.Name == "CreatureBlobman" and antiBlob1T then
                -- Wait for child prevents errors if the detectors haven't loaded the exact microsecond the model spawns
                local leftDetector = toy:WaitForChild("LeftDetector", 3)
                local rightDetector = toy:WaitForChild("RightDetector", 3)
                
                if leftDetector then leftDetector:Destroy() end
                if rightDetector then rightDetector:Destroy() end
            end
        end)
    end
end

-- Fix 3: Use a connection variable to cleanly start/stop the Aura loop
local auraConnection = nil

DefenseGroup:CreateToggle({
    Name = "Anti-Blobman Aura",
    Flag = "Anti-Blobman Aura",
    Default = false,
    Callback = function(enabled)
        -- Fix 4: Changed 'Value' to 'enabled'
        if SetToggleState then
            SetToggleState("Anti-Blobman Aura", enabled)
        end

        if enabled then
            -- Clean up old loop just in case
            if auraConnection then auraConnection:Disconnect() end
            
            -- Use Heartbeat for smooth, constant checking without freezing the UI thread
            auraConnection = RunService.Heartbeat:Connect(function()
                local myCharacter = OAA_getCharacter(LocalPlayer)
                local myRootPart = OAA_getHumanoidRootPart(myCharacter)

                if not myRootPart then return end -- Skip if we are dead/respawning

                for _, player in pairs(Players:GetPlayers()) do
                    if player ~= LocalPlayer then
                        local playerCharacter = OAA_getCharacter(player)
                        local playerRootPart = OAA_getHumanoidRootPart(playerCharacter)
                        local playerHumanoid = OAA_getHumanoid(playerCharacter)

                        if playerRootPart and playerHumanoid and playerHumanoid.SeatPart then
                            local seatParent = playerHumanoid.SeatPart.Parent
                            
                            -- Check if riding Blobman and within range
                            if seatParent and seatParent.Name == "CreatureBlobman" then
                                if OAA_getDistance(playerRootPart, myRootPart) <= 19 then
                                    OAA_setNetworkOwner(playerRootPart, playerRootPart.CFrame)
                                end
                            end
                        end
                    end
                end
            end)
        else
            -- Disconnect the loop cleanly when toggled off
            if auraConnection then
                auraConnection:Disconnect()
                auraConnection = nil
            end
        end
    end,
})
local antiExplodeT = false
local function antiExplodeF()
	antiExplodeT = true
	local char = Player.Character
	if not char then
		return
	end
	local hrp = char:WaitForChild("HumanoidRootPart", 5)
	workspace.ChildAdded:Connect(function(model)
		if model.Name == "Part" and antiExplodeT then
			local mag = (model.Position - hrp.Position).Magnitude
			if mag <= 20 then
				hrp.Anchored = true
				wait(0.01)
				while char["Right Arm"].RagdollLimbPart.CanCollide do
					wait(0.001)
				end
				hrp.Anchored = false
			end
		end
	end)
end
DefenseGroup:CreateToggle({
	Name = "Anti-Explosion",
        Flag = "Anti Explosion", 
	Default = false,
	Callback = function(on)
        SetToggleState("Anti Explosion", on)
		if on then
			antiExplodeF()
		else
			antiExplodeT = false
		end
	end
})
local hookBurnConn
local function hookBurn(char)
	local hum = char:WaitForChild("Humanoid", 5)
	local hrp = char:WaitForChild("HumanoidRootPart", 5)
	char.PrimaryPart = hrp
	if hookBurnConn then
		hookBurnConn:Disconnect()
	end
	hookBurnConn = hum.FireDebounce.Changed:Connect(function(isBurning)
		if isBurning then
			local me = char
			local oldCF = hrp.CFrame
			local plots = workspace:FindFirstChild("Plots")
			if plots and plots:FindFirstChild("Plot2") then
				local plot2 = plots.Plot2
				local barrier = plot2:FindFirstChild("Barrier")
				local pb = barrier and barrier:FindFirstChild("PlotBarrier")
				if pb and pb:IsA("BasePart") then
					local safeCF = pb.CFrame * CFrame.new(0, 6, 0)
					me:SetPrimaryPartCFrame(safeCF)
					task.wait(0.3)
					local firePart = me:FindFirstChild("FirePlayerPart", true)
					if firePart then
						for _, obj in ipairs(firePart:GetChildren()) do
							if obj:IsA("Sound") then
								obj:Stop()
							end
							if obj:IsA("Light") or obj:IsA("ParticleEmitter") then
								obj.Enabled = false
							end
						end
						if firePart:FindFirstChild("CanBurn") then
							firePart.CanBurn.Value = false
						end
						if hum:FindFirstChild("FireDebounce") then
							hum.FireDebounce.Value = false
						end
					end
					task.wait(0.6)
					if me and me.PrimaryPart then
						me:SetPrimaryPartCFrame(oldCF)
					end
				end
			end
		end
	end)
end
DefenseGroup:CreateToggle({
	Name = "Anti-Fire",
        Flag = "Anti Burn",
	Default = false,
	Callback = function(on)
        SetToggleState("Anti Burn", on)
		if on then
			hookBurn(Player.Character)
		elseif hookBurnConn then
			hookBurnConn:Disconnect()
		end
	end
})

local antiStickyT = false
DefenseGroup:CreateToggle({
	Name = "Anti-Sticky",
        Flag = "Anti Sticky",
	Default = false,
	Callback = function(Value)
        SetToggleState("Anti Sticky", Value)
		antiStickyT = Value
		if Player.PlayerScripts:FindFirstChild("StickyPartsTouchDetection") then
			Player.PlayerScripts.StickyPartsTouchDetection.Disabled = Value
		end
	end,
})

DefenseGroup:CreateToggle({
	Name = "Anti-Lag",
        Flag = "Anti Lag",
	Default = false,
	Callback = function(Value)
        SetToggleState("Anti Lag", Value)
		if Value then
			local grabFolder = ReplicatedStorage:FindFirstChild("GrabEvents")
            -- ... (original deletion logic) ...
		else
			-- ... (original restoration logic) ...
		end
	end,
})

DefenseGroup:CreateToggle({
	Name = "Anti-Paint",
        Flag = "Anti Paint",
	Default = false,
	Callback = function(state)
        SetToggleState("Anti Paint", state)
		if state then
			deleteAllPaintParts()
			watchNewPaintParts()
			setTouchQuery(false)
		else
			restorePaintParts()
			disconnectWatchers()
			setTouchQuery(true)
		end
	end
})

do

    local defenseEnabled = false
    local defenseConnection = nil
    local defenseMode = "Fling"
    local crazyline = false
    local crazylineTask = nil

    local GrabEvents = game:GetService("ReplicatedStorage"):WaitForChild("GrabEvents", 5)
    local SetNetworkOwner = (GrabEvents and GrabEvents:WaitForChild("SetNetworkOwner", 5)) or { FireServer = function() end }
    local DestroyGrabLine = GrabEvents and GrabEvents:FindFirstChild("DestroyGrabLine")
    local CreateGrabEvent = GrabEvents and GrabEvents:FindFirstChild("CreateGrabLine")
    local Debris = game:GetService("Debris")

    local function getAttacker()
        local char = LocalPlayer.Character
        if not char or not char:FindFirstChild("Head") then
            return nil
        end
        local owner = char.Head:FindFirstChild("PartOwner")
        if not owner or not owner:IsA("StringValue") then
            return nil
        end
        return game:GetService("Players"):FindFirstChild(owner.Value)
    end

    local function performFling(attacker)
        if not attacker or not attacker.Character then return end
        local root = attacker.Character:FindFirstChild("HumanoidRootPart")
        if not root then return end
        pcall(function()
            SetNetworkOwner:FireServer(root, root.CFrame)
            if DestroyGrabLine then
                DestroyGrabLine:FireServer(root)
            end
            local away = (root.Position - LocalPlayer.Character.HumanoidRootPart.Position).Unit
            away = Vector3.new(away.X, 0, away.Z) * 90000
            local bv = Instance.new("BodyVelocity")
            bv.Name = "RinneganFling"
            bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
            bv.Velocity = away
            bv.P = 12500
            bv.Parent = root
            Debris:AddItem(bv, 0.01)
        end)
    end

    local function performKill(attacker)
        if not attacker or not attacker.Character then return end
        local root = attacker.Character:FindFirstChild("HumanoidRootPart")
        if not root then return end
        pcall(function()
            SetNetworkOwner:FireServer(root, root.CFrame)
            if DestroyGrabLine then
                DestroyGrabLine:FireServer(root)
            end
            local away = (root.Position - LocalPlayer.Character.HumanoidRootPart.Position).Unit
            away = Vector3.new(away.X, 0, away.Z) * 99999999999999
            local bv = Instance.new("BodyVelocity")
            bv.Name = "RinneganFling"
            bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
            bv.Velocity = away
            bv.P = 12500
            bv.Parent = root
            Debris:AddItem(bv, 0.01)
        end)
    end

    local function performHeaven(attacker)
        if not attacker or not attacker.Character then return end
        local root = attacker.Character:FindFirstChild("HumanoidRootPart")
        if not root then return end
        pcall(function()
            SetNetworkOwner:FireServer(root, root.CFrame)
            if DestroyGrabLine then
                DestroyGrabLine:FireServer(root)
            end
            root.CFrame = CFrame.new(0, 200, 0)
            local bv = Instance.new("BodyVelocity")
            bv.Name = "RinneganHeaven"
            bv.MaxForce = Vector3.new(0, math.huge, 0)
            bv.Velocity = Vector3.new(0, 200, 0)
            bv.P = 12500
            bv.Parent = root
            Debris:AddItem(bv, 0.01)
        end)
    end

    local function performKick(attacker)
        if not attacker or not attacker.Character then return end
        local root = attacker.Character:FindFirstChild("HumanoidRootPart")
        if not root then return end
        pcall(function()
            SetNetworkOwner:FireServer(root, root.CFrame)
            if DestroyGrabLine then
                DestroyGrabLine:FireServer(root)
            end
            root.CFrame = CFrame.new(0, 999999999999, 0)
            local bv = Instance.new("BodyVelocity")
            bv.Name = "RinneganHeaven"
            bv.MaxForce = Vector3.new(0, math.huge, 0)
            bv.Velocity = Vector3.new(0, 99999999999999, 0)
            bv.P = 12500
            bv.Parent = root
            Debris:AddItem(bv, 0.01)
        end)
    end

    local function performRagdoll(attacker)
        if not attacker or not attacker.Character then return end
        local root = attacker.Character:FindFirstChild("HumanoidRootPart")
        if not root then return end
        pcall(function()
            SetNetworkOwner:FireServer(root, root.CFrame)
            if DestroyGrabLine then
                DestroyGrabLine:FireServer(root)
            end
            local bv = Instance.new("BodyVelocity")
            bv.Name = "RinneganSpy"
            bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
            bv.Velocity = Vector3.new(0, -20, 0)
            bv.P = 12500
            bv.Parent = root
            Debris:AddItem(bv, 0.01)
        end)
    end

    local function performHell(attacker)
        if not attacker or not attacker.Character then return end
        local root = attacker.Character:FindFirstChild("HumanoidRootPart")
        if not root then return end
        pcall(function()
            SetNetworkOwner:FireServer(root, root.CFrame)
            if DestroyGrabLine then
                DestroyGrabLine:FireServer(root)
            end
            for _, part in ipairs(attacker.Character:GetDescendants()) do
                if part:IsA("BasePart") and not part.Anchored then
                    part.CanCollide = false
                end
            end
            local bv = Instance.new("BodyVelocity")
            bv.Name = "RinneganSpy"
            bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
            bv.Velocity = Vector3.new(0, -100000000, 0)
            bv.P = 12500
            bv.Parent = root
            local noclipConnection
            noclipConnection = game:GetService("RunService").Heartbeat:Connect(function()
                if not attacker.Character or not attacker.Character.Parent then
                    noclipConnection:Disconnect()
                    return
                end
                for _, part in ipairs(attacker.Character:GetDescendants()) do
                    if part:IsA("BasePart") and not part.Anchored then
                        part.CanCollide = false
                    end
                end
            end)
            task.delay(0.01, function()
                if noclipConnection then
                    noclipConnection:Disconnect()
                end
            end)
            Debris:AddItem(bv, 0.01)
        end)
    end

    local function performChina(attacker)
        if not attacker or not attacker.Character then return end
        local root = attacker.Character:FindFirstChild("HumanoidRootPart")
        if not root then return end
        pcall(function()
            SetNetworkOwner:FireServer(root, root.CFrame)
            if DestroyGrabLine then
                DestroyGrabLine:FireServer(root)
            end
            root.CFrame = CFrame.new(591, 153, -101)
        end)
    end

    local function performSpamGrabLines(attacker)
        while crazyline do
            pcall(function()
                local char = LocalPlayer.Character
                if char then
                    local head = char:FindFirstChild("Head")
                    if head then
                        local owner = head:FindFirstChild("PartOwner")
                        if owner and owner:IsA("StringValue") then
                            local attacker = game:GetService("Players"):FindFirstChild(owner.Value)
                            if attacker and attacker.Character then
                                local attackerHead = attacker.Character:FindFirstChild("Head")
                                local attackerHRP = attacker.Character:FindFirstChild("HumanoidRootPart")
                                if attackerHead and attackerHRP then
                                    for i = 1, 10 do
                                        pcall(function()
                                            CreateGrabEvent:FireServer(attackerHead, attackerHead.CFrame)
                                        end)
                                    end
                                    for i = 1, 10 do
                                        pcall(function()
                                            CreateGrabEvent:FireServer(attackerHRP, attackerHRP.CFrame)
                                        end)
                                    end
                                end
                            end
                        end
                    end
                end
            end)
            task.wait(0.01)
        end
    end

    local function startDefense()
        if defenseConnection then
            return
        end
        defenseConnection = game:GetService("RunService").Heartbeat:Connect(function()
            if not defenseEnabled then
                return
            end
            local attacker = getAttacker()
            if not attacker then
                return
            end
            if defenseMode == "Fling" then
                performFling(attacker)
            elseif defenseMode == "Kill" then
                performKill(attacker)
            elseif defenseMode == "Send to Heaven" then
                performHeaven(attacker)
            elseif defenseMode == "Kick" then
                performKick(attacker)
            elseif defenseMode == "Ragdoll" then
                performRagdoll(attacker)
            elseif defenseMode == "To Hell" then
                performHell(attacker)
            elseif defenseMode == "Far Away" then
                performChina(attacker)
            elseif defenseMode == "Grab with Line" then
                if not crazylineTask then
                    crazyline = true
                    crazylineTask = task.spawn(performSpamGrabLines)
                end
            end
        end)
    end

    local function stopDefense()
        if defenseConnection then
            defenseConnection:Disconnect()
            defenseConnection = nil
        end
        crazyline = false
        if crazylineTask then
            task.cancel(crazylineTask)
            crazylineTask = nil
        end
        for _, plr in ipairs(game:GetService("Players"):GetPlayers()) do
            local char = plr.Character
            if char then
                for _, obj in ipairs(char:GetDescendants()) do
                    if obj:IsA("BodyVelocity") and (obj.Name == "RinneganFling" or obj.Name == "RinneganHeaven" or obj.Name == "RinneganSpy") then
                        obj:Destroy()
                    end
                end
            end
        end
    end

    LocalPlayer.CharacterAdded:Connect(function()
        if defenseEnabled then
            task.wait(1)
            startDefense()
        end
    end)

    DefenseGroup:CreateToggle({
        Name = "Counter Attack",
        Default = false,
        Callback = function(Value)
            defenseEnabled = Value
            if Value then
                startDefense()
            else
                stopDefense()
            end
        end
    })

    DefenseGroup:CreateDropdown({
        Name = "Attack Method",
        Items = {"Fling", "Kill", "Send to Heaven", "Kick", "Ragdoll", "To Hell", "Far Away", "Grab with Line"},
        Default = "Fling",
        Callback = function(Value)
            defenseMode = Value
        end
    })
end

local platformTPToggle = false
local platformTPActive = false
local platformPart = nil
local oldPlatformPos = nil

local function SetupPlatform()
    if not platformPart then
        platformPart = Instance.new("Part", workspace)
        platformPart.Name = "SkyBase"
        platformPart.Anchored = true
        platformPart.Size = Vector3.new(1500, 2, 1500)
        platformPart.CFrame = CFrame.new(0, 1000000, 0)
        workspace.FallenPartsDestroyHeight = -9999999
    end
end

DefenseExtra:CreateToggle({
    Name = "Warp to Plot ON",
    Flag = "PlatformTPToggle",
    Default = false,
    Callback = function(Value)
        SetToggleState("PlatformTPToggle", Value)
        platformTPToggle = Value
        if Value then
            SetupPlatform()
        else
            platformTPActive = false
        end
    end
})

DefenseExtra:CreateKeybind({
    Name = "Warp to Plot Now",
    Flag = "PlatformTPKey",
    Default = "X",
    Callback = function()
        if not platformTPToggle then return end
        
        local char = Player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not root then return end

        platformTPActive = not platformTPActive

        if platformTPActive then
            oldPlatformPos = root.CFrame
            root.CFrame = platformPart.CFrame + Vector3.new(0, 5, 0)
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        else
            if oldPlatformPos then
                root.CFrame = oldPlatformPos
            end
        end
    end
})

DefenseExtra:CreateButton({
    Name = "Remove Legs",
        Flag = "Delete Legs",
    Callback = function()
        local char = Player.Character
        if not char then return end
        if char:FindFirstChild("Left Leg") and char:FindFirstChild("Right Leg") then
            local ll = char:FindFirstChild("Left Leg")
            local rl = char:FindFirstChild("Right Leg")
            local void = workspace.FallenPartsDestroyHeight
            local pos = char.Torso.CFrame
            workspace.FallenPartsDestroyHeight = -100
            ReplicatedStorage.CharacterEvents.RagdollRemote:FireServer(char.HumanoidRootPart, 2)
            task.wait(0.5)
            rl.CFrame = CFrame.new(0, -10000, 0)
            ll.CFrame = CFrame.new(0, -10000, 0)
            task.wait(0.3)
            char.Torso.CFrame = CFrame.new(0, -9970, 0)
            task.wait(0.5)
            char.Torso.CFrame = pos
            task.wait(0.5)
            workspace.FallenPartsDestroyHeight = void
            task.spawn(function()
                if not char:FindFirstChild("Left Leg") and not char:FindFirstChild("Right Leg") then
                    while task.wait() do
                        if Player.PlayerGui.ControlsGui.PCFrame.Stand.Visible == false then
                            char.Humanoid.HipHeight = 2
                        else
                            char.Humanoid.HipHeight = 0
                        end
                    end
                end
            end)
        end
    end
})

do

    local ToyList = {
        ["Coconut"] = "FoodCoconut",
        ["Banana"] = "FoodBanana",
        ["Potato"] = "FoodFrenchFries",
        ["Meat Skewer"] = "FoodMeatStick",
        ["Poop"] = "PoopPile",
        ["Donut"] = "FoodDonut",
        ["Cake"] = "FoodCakePink",
        ["Burger"] = "FoodHamburger",
        ["Pizza"] = "FoodPizzaCheese",
        ["Hot Dog"] = "FoodHotdog",
        ["Mushroom"] = "FoodMushroomPoison",
        ["Banjo"] = "InstrumentGuitarBanjo",
        ["Violin"] = "InstrumentGuitarViolin",
        ["Ukulele"] = "InstrumentGuitarUkulele",
        ["Saxophone"] = "InstrumentWoodwindSaxophone",
        ["Vuvuzela"] = "InstrumentBrassVuvuzela",
        ["Bongo"] = "InstrumentDrumBongos",
        ["Microphone"] = "InstrumentVoiceMicrophone",
        ["Pepperoni"] = "FoodPizzaPepperoni",
        ["Piano"] = "InstrumentPianoMelodica",
        ["Bread"] = "FoodBread",
        ["Egg"] = "FoodDippyEgg",
        ["Mayonnaise"] = "FoodMayonnaise",
        ["White Mug"] = "CupMugWhite",
        ["Ocarina"] = "InstrumentWoodwindOcarina",
        ["Glowing Poop"] = "PoopPileSparkle",
        ["Brown Mug"] = "CupMugBrown",
        ["Trumpet"] = "InstrumentBrassTrumpet",
        ["Snare"] = "InstrumentDrumSnare",
        ["Lyre"] = "InstrumentGuitarLyre",
    }

    local DropdownValues = {}
    for shortName, _ in pairs(ToyList) do
        table.insert(DropdownValues, shortName)
    end
    table.sort(DropdownValues)

    local SelectedToy = ToyList["Burger"]
    local instantLagActive = false
    local instantLagTask = nil

    function fixEndGrab()
        pcall(function()
            local grabEvents = ReplicatedStorage:WaitForChild("GrabEvents", 5)
            local existing = grabEvents:FindFirstChild("EndGrabEarly")
            if existing then existing:Destroy() end
            local s = Instance.new("RemoteEvent")
            s.Name = "EndGrabEarly"
            s.Parent = grabEvents
            s.OnClientEvent:Connect(function() end)
        end)
    end

    fixEndGrab()

    DefenseExtra:CreateDropdown({
        Name = "Input Lag Toy",
        Items = DropdownValues,
        Default = "Burger",
        Callback = function(Value)
            SelectedToy = ToyList[Value]
        end
    })

    DefenseExtra:CreateToggle({
        Name = "Anti Input Lag",
        Default = false,
        Callback = function(Value)
            instantLagActive = Value

            if instantLagTask then
                task.cancel(instantLagTask)
                instantLagTask = nil
            end

            if Value then
                instantLagTask = task.spawn(function()
                    local plr = LocalPlayer
                    local RS = ReplicatedStorage
                    local SpawnRemote = RS:WaitForChild("MenuToys", 5):WaitForChild("SpawnToyRemoteFunction", 5)
                    local DestroyToy = RS:WaitForChild("MenuToys", 5):WaitForChild("DestroyToy", 5)
                    local SetNetOwner = RS:WaitForChild("GrabEvents", 5):WaitForChild("SetNetworkOwner", 5)
                    local GrabEvents = RS:WaitForChild("GrabEvents", 5)

                    local HoldDuration = 0.02
                    local CycleSpeed = 0.02

                    while instantLagActive do
                        local char = plr.Character
                        local hrp = char and char:FindFirstChild("HumanoidRootPart")

                        if hrp then
                            local toysFolder = workspace:FindFirstChild(plr.Name.."SpawnedInToys")
                            local name = SelectedToy
                            local item = toysFolder and toysFolder:FindFirstChild(name)

                            if not item or not item.Parent then
                                task.spawn(function()
                                    pcall(function()
                                        SpawnRemote:InvokeServer(name, hrp.CFrame * CFrame.new(0, -12, 0), Vector3.zero)
                                    end)
                                end)
                                task.wait(0.1)
                            else
                                local holdPart = item:FindFirstChild("HoldPart")
                                if holdPart then
                                    for _, v in pairs(item:GetDescendants()) do
                                        if v:IsA("BasePart") then
                                            v.CanCollide = false
                                            v.Massless = true
                                        end
                                    end

                                    task.spawn(function()
                                        pcall(function()
                                            holdPart.HoldItemRemoteFunction:InvokeServer(item, char)
                                        end)
                                    end)

                                    task.wait(HoldDuration)

                                    task.spawn(function()
                                        pcall(function()
                                            holdPart.DropItemRemoteFunction:InvokeServer(
                                                item,
                                                CFrame.new(0, 5000, 0),
                                                Vector3.zero
                                            )
                                        end)
                                    end)
                                end
                            end
                        end
                        task.wait(CycleSpeed)
                    end
                end)
            end
        end
    })
end

DefenseExtra:CreateToggle({
        Name = "Destroy PCLD",
        Default = false,
        Callback = function(Value)
            local hkExpectDeath = false
            local hkSalmonList = {}
            hkSalmonList[LocalPlayer.UserId] = true
            
            local function hkApplySalmon(char)
                if not char then return end
                local newHum = char:WaitForChild("Humanoid", 5)
                if not newHum then return end
                if hkSalmonList[LocalPlayer.UserId] and not hkExpectDeath then
                    hkExpectDeath = true
                    newHum:ChangeState(Enum.HumanoidStateType.Dead)
                else
                    hkExpectDeath = false
                end
            end
            
            LocalPlayer.CharacterAdded:Connect(function(char)
                hkApplySalmon(char)
            end)
            
            hkSalmonList[LocalPlayer.UserId] = Value and true or nil
            if Value then
                hkExpectDeath = false
                local char = LocalPlayer.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if hum then hum.Health = 0 end
            end
        end
    })


do
    Players = game:GetService("Players")
    RS = game:GetService("ReplicatedStorage")
    RunService = game:GetService("RunService")
    plr = Players.LocalPlayer

    -- State
    AntiKickItemActive = false
    MyPCLD = nil
    pcldConn = nil
    ToyList = {
        ["Lantern"] = "JapaneseLantern",
        ["Spray Can"]        = "SprayCanWD",
        ["Scary Candle"]    = "SpookyCandle1",
    }

    DropdownValues = {}
    for shortName, _ in pairs(ToyList) do
        table.insert(DropdownValues, shortName)
    end
    table.sort(DropdownValues)

    local SelectedToy = ToyList["Scary Candle"] or ToyList[DropdownValues[1]]

    DefenseExtra:CreateDropdown({
        Name = "Anti-Kick Item",
        Flag = "Input Lag Item",
        Items = DropdownValues,
        Default = "Scary Candle", 
        Callback = function(Value)
            SelectedToy = ToyList[Value]
        end
    })

    local function GetMagnitude(Part1, Part2)
        return (Part1.Position - Part2.Position).Magnitude
    end

    local function FWD(parent, part, timeOffset)
        return parent:FindFirstChild(part) or parent:WaitForChild(part, timeOffset or 1)
    end

    local function CFP(parent, part)
        return parent:FindFirstChild(part) ~= nil  
    end

    local function CheckNetworkOwnerOnPart(Part) 
        local po = Part:FindFirstChild("PartOwner")
        return po and po.Value == plr.Name
    end

    local function sno(part)
        pcall(function()
            local grabEvents = RS:FindFirstChild("GrabEvents")
            local setNetOwner = grabEvents and grabEvents:FindFirstChild("SetNetworkOwner")
            if setNetOwner then
                setNetOwner:FireServer(part, part.CFrame)
            end
        end)
    end

    local function CheckForHome()
        local plotItems = workspace:FindFirstChild("PlotItems")
        local plots = workspace:FindFirstChild("Plots")
        
        if plots and plotItems then
            for i = 1, 5 do 
                local Plot = plots:FindFirstChild("Plot"..i)
                if Plot then
                    local sign = Plot:FindFirstChild("PlotSign")
                    local owners = sign and sign:FindFirstChild("ThisPlotsOwners")
                    if owners then
                        for _,v in pairs(owners:GetChildren()) do 
                            if v.Value == plr.Name then 
                                return plotItems:FindFirstChild("Plot"..i)
                            end
                        end
                    end
                end
            end
        end
        return nil
    end

    local function SpawnToy(ToyName)
        local InPlot = plr:FindFirstChild("InPlot")
        local InOwnedPlot = plr:FindFirstChild("InOwnedPlot")
        local CanSpawnToy = plr:FindFirstChild("CanSpawnToy")
        local inv = workspace:FindFirstChild(plr.Name.."SpawnedInToys")

        if InPlot and InPlot.Value and InOwnedPlot and not InOwnedPlot.Value then 
            InPlot:GetPropertyChangedSignal("Value"):Wait()
        end 
        if CanSpawnToy and not CanSpawnToy.Value then 
            CanSpawnToy:GetPropertyChangedSignal("Value"):Wait()
        end

        local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then return nil end

        local SpawnCF = (MyPCLD or hrp).CFrame * CFrame.new(0, 14, 20)
        local Container = (InOwnedPlot and InOwnedPlot.Value) and CheckForHome() or inv
        if not Container then return nil end

        local spawnedObject = nil
        local connection
        connection = Container.ChildAdded:Connect(function(child)
            if child.Name == ToyName then
                spawnedObject = child
            end
        end)

        task.spawn(function()
            pcall(function()
                local menuToys = RS:FindFirstChild("MenuToys")
                local spawnRemote = menuToys and menuToys:FindFirstChild("SpawnToyRemoteFunction")
                if spawnRemote then
                    spawnRemote:InvokeServer(ToyName, SpawnCF, Vector3.zero)
                end
            end)
        end)

        local start = tick()
        repeat task.wait() until spawnedObject or (tick() - start) > 2.5

        if connection then connection:Disconnect() end
        return spawnedObject
    end

    local function FindPCLD(hrp)
        if pcldConn then pcldConn:Disconnect() end
        MyPCLD = nil
        pcldConn = RunService.Heartbeat:Connect(function()
            if MyPCLD or not hrp or not hrp.Parent then 
                if pcldConn then pcldConn:Disconnect() pcldConn = nil end
                return
            end
            for _, v in pairs(workspace:GetChildren()) do 
                if v.Name == "PlayerCharacterLocationDetector" and v:IsA("BasePart") then
                    if GetMagnitude(v, hrp) <= 2 then 
                        MyPCLD = v
                        break
                    end
                end
            end
        end)
    end

do


local AutoDeleteLegsActive = false
local DeleteLegsConnection = nil

local function PerformLegDeletion(char)
    -- Wait a brief moment to ensure the character is fully loaded
    task.wait(0.5) 
    
    if not AutoDeleteLegsActive then return end
    
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChild("Humanoid")
    local torso = char:FindFirstChild("Torso")
    local ll = char:FindFirstChild("Left Leg")
    local rl = char:FindFirstChild("Right Leg")
    
    if hrp and hum and torso and ll and rl then
        local void = workspace.FallenPartsDestroyHeight
        local pos = torso.CFrame
        
        workspace.FallenPartsDestroyHeight = -100
        ReplicatedStorage.CharacterEvents.RagdollRemote:FireServer(hrp, 2)
        task.wait(0.5)
        
        if ll and rl then
            rl.CFrame = CFrame.new(0, -10000, 0)
            ll.CFrame = CFrame.new(0, -10000, 0)
        end
        
        task.wait(0.3)
        if torso then torso.CFrame = CFrame.new(0, -9970, 0) end
        
        task.wait(0.5)
        if torso then torso.CFrame = pos end
        
        task.wait(0.5)
        workspace.FallenPartsDestroyHeight = void
        
        -- Safe HipHeight adjustment loop
        task.spawn(function()
            while AutoDeleteLegsActive and char.Parent and hum.Health > 0 and not char:FindFirstChild("Left Leg") and not char:FindFirstChild("Right Leg") do
                pcall(function()
                    local controls = Player.PlayerGui:FindFirstChild("ControlsGui")
                    if controls and controls:FindFirstChild("PCFrame") and controls.PCFrame:FindFirstChild("Stand") then
                        if controls.PCFrame.Stand.Visible == false then
                            hum.HipHeight = 2
                        else
                            hum.HipHeight = 0
                        end
                    end
                end)
                task.wait()
            end
        end)
    end
end

    -- =========================================================================
    -- ANTI-KICK ITEM TOGGLE
    -- =========================================================================
    DefenseExtra:CreateToggle({
        Name = "Anti-Kick [Item]",
        Flag = "AntiKickItemFlag",
        Default = false,
        Callback = function(Val)
            if SetToggleState then SetToggleState("AntiKickItemFlag", Val) end
            AntiKickItemActive = Val 
            
            if Val then
                task.spawn(function()
                    local Item, SoundPart
                    while AntiKickItemActive and task.wait() do 
                        local char = plr.Character
                        local hrp = char and char:FindFirstChild("HumanoidRootPart")
                        local hum = char and char:FindFirstChild("Humanoid")
                        local inPlot = plr:FindFirstChild("InPlot")
                        local inv = workspace:FindFirstChild(plr.Name.."SpawnedInToys")
                        local destroyToy = RS:FindFirstChild("MenuToys") and RS.MenuToys:FindFirstChild("DestroyToy")
                        
                        -- Safety Checks
                        if not hrp or not hum or hum.Health <= 0 or not inv then continue end  
                        if inPlot and inPlot.Value then continue end 
                        
                        -- Initiate PCLD Tracking if needed
                        if not MyPCLD and not pcldConn then
                            FindPCLD(hrp)
                        end

                        Item = inv:FindFirstChild("AntiKickItem") 
                        SoundPart = Item and Item:FindFirstChild("Hitbox")
                        
                        -- Spawning Logic
                        if not Item or not SoundPart then
                            for _,v in pairs(inv:GetChildren()) do 
                                if v.Name == "AntiKickItem" then 
                                    pcall(function() destroyToy:FireServer(v) end)
                                end
                            end
                            
                            Item = SpawnToy(SelectedToy)
                            if not Item then continue end 
                            
                            SoundPart = Item and FWD(Item, "Hitbox", 0.5)
                            if SoundPart then sno(SoundPart) end
                            
                            for _,v in pairs(Item:GetChildren()) do 
                                if v:IsA("BasePart") then 
                                    v.CanCollide = false 
                                    v.Transparency = 0.8
                                    v.Color = Color3.fromRGB(0, 255, 255) -- Makes the item Cyan
                                end
                            end
                            
                            Item.Name = "AntiKickItem"
                        end
                        
                        -- Ownership Maintenance
                        if SoundPart and not CheckNetworkOwnerOnPart(SoundPart) then 
                            sno(SoundPart)
                        end
                        
                        -- Server-Synced Movement Logic
                        local targetPart = MyPCLD or hrp:FindFirstChild("FirePlayerPart") or hrp
                        if SoundPart and targetPart then
                            SoundPart.CFrame = targetPart.CFrame
                            SoundPart.AssemblyLinearVelocity = Vector3.zero
                            SoundPart.AssemblyAngularVelocity = Vector3.zero
                        end
                    end
                end)
            else
                -- Cleanup when toggled off
                if pcldConn then pcldConn:Disconnect() pcldConn = nil end
                MyPCLD = nil
                
                task.spawn(function()
                    local inv = workspace:FindFirstChild(plr.Name.."SpawnedInToys")
                    local destroyToy = RS:FindFirstChild("MenuToys") and RS.MenuToys:FindFirstChild("DestroyToy")
                    if inv and destroyToy then
                        for _,v in pairs(inv:GetChildren()) do 
                            if v.Name == "AntiKickItem" then 
                                pcall(function() destroyToy:FireServer(v) end)
                            end
                        end
                    end
                end)
            end
        end
    })

    -- Watchdog to reset PCLD tracker when character dies/respawns
    plr.CharacterAdded:Connect(function(char)
        if AntiKickItemActive then
            MyPCLD = nil
            local hrp = char:WaitForChild("HumanoidRootPart", 5)
            if hrp then FindPCLD(hrp) end
        end
    end)
end

do
    DefenseExtra:CreateToggle({
    Name = "Anti-Kick (Shuriken)",
    Flag = "ShurikenAntiKick",
    Default = false,
    Callback = function(Value)
        SetToggleState("ShurikenAntiKick", Value)
        _G.ShurikenAntiKick = Value
        
        local function ClearKunai()
            local inv = workspace:FindFirstChild(Player.Name .. "SpawnedInToys")
            local destroyrem = RS:FindFirstChild("MenuToys") and RS.MenuToys:FindFirstChild("DestroyToy")
            if inv and destroyrem then
                for _, v in pairs(inv:GetChildren()) do
                    if v.Name == "AntiKick" or v.Name == "NinjaShuriken" then
                        pcall(function() destroyrem:FireServer(v) end)
                    end
                end
            end
        end

        if Value then
            task.spawn(function()
                local setOwner = RS:WaitForChild("GrabEvents", 5):WaitForChild("SetNetworkOwner", 5)
                local stickyEvent = RS:WaitForChild("PlayerEvents", 5):WaitForChild("StickyPartEvent", 5)
                local spawnRemote = RS:WaitForChild("MenuToys", 5):WaitForChild("SpawnToyRemoteFunction", 5)
                local canSpawn = Player:WaitForChild("CanSpawnToy", 5)

                local function getHRP()
                    if Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then
                        return Player.Character.HumanoidRootPart
                    else
                        return Player.CharacterAdded:Wait():WaitForChild("HumanoidRootPart", 5)
                    end
                end

                local function CheckForHome()
                    if not workspace.PlotItems.PlayersInPlots:FindFirstChild(Player.Name) then return false end
                    for _, v in pairs(workspace.Plots:GetChildren()) do
                        local sign = v:FindFirstChild("PlotSign")
                        local owners = sign and sign:FindFirstChild("ThisPlotsOwners")
                        if owners then
                            for _, b in pairs(owners:GetChildren()) do
                                if b.Value == Player.Name then
                                    local folder = workspace.PlotItems:FindFirstChild(v.Name)
                                    if folder then return true, folder end
                                end
                            end
                        end
                    end
                    return false
                end

                local function StickKunai(kunai)
                    if not kunai or not kunai:FindFirstChild("StickyPart") then return end
                    local currentHRP = getHRP()
                    if not currentHRP then return end
                    
                    if kunai:FindFirstChild("SoundPart") then
                        if not kunai.SoundPart:FindFirstChild("PartOwner") or kunai.SoundPart.PartOwner.Value ~= Player.Name then 
                            setOwner:FireServer(kunai.SoundPart, kunai.SoundPart.CFrame)
                        end
                    end
                    
                    local firePart = currentHRP:FindFirstChild("FirePlayerPart") or currentHRP:WaitForChild("FirePlayerPart", 5)
                    if firePart then
                        stickyEvent:FireServer(kunai.StickyPart, firePart, CFrame.new(0,0,0) * CFrame.Angles(0,math.rad(90),math.rad(90)))
                    end
                    
                    for _, obj in pairs(kunai:GetChildren()) do
                        if obj.Name == "Pyramid" then
                            obj.CanTouch = false; obj.CanCollide = false; obj.CanQuery = false; obj.Transparency = 0
                            if not obj:FindFirstChild("Highlight") then
                                local high = Instance.new("Highlight", obj)
                                high.FillColor = Color3.fromRGB(0, 0, 0)
                            end
                        elseif obj.Name == "Main" then
                            obj.CanTouch = false; obj.CanCollide = false; obj.CanQuery = false; obj.Transparency = 0
                            if not obj:FindFirstChild("Highlight") then
                                local high = Instance.new("Highlight", obj)
                                high.FillColor = Color3.fromRGB(255, 255, 255)
                            end
                        elseif obj:IsA("BasePart") then
                            obj.CanTouch = false; obj.CanCollide = false; obj.CanQuery = false; obj.Transparency = 1
                        end
                    end
                end

                local function SpawnToy(name)
                    local t = tick()
                    while not canSpawn.Value do
                        if not _G.ShurikenAntiKick or tick() - t > 5 then return nil end
                        task.wait(0.1)
                    end
                    local currentHRP = getHRP()
                    if currentHRP then
                        task.spawn(function()
                            pcall(function()
                                spawnRemote:InvokeServer(name, currentHRP.CFrame * CFrame.new(0, 12, 20), Vector3.new(0,0,0))
                            end)
                        end)
                    end
                    local boolik, house = CheckForHome()
                    local inv = workspace:FindFirstChild(Player.Name.."SpawnedInToys")
                    if boolik and house then 
                        return house:WaitForChild(name, 2)
                    elseif not workspace.PlotItems.PlayersInPlots:FindFirstChild(Player.Name) and inv then 
                        return inv:WaitForChild(name, 2)
                    end
                    return nil
                end

                while _G.ShurikenAntiKick do 
                    task.wait(0.005)
                    if not Player.Character or not Player.Character:FindFirstChild("Humanoid") or Player.Character.Humanoid.Health <= 0 then 
                        continue 
                    end
                    
                    local inv = workspace:FindFirstChild(Player.Name.."SpawnedInToys")
                    local kunai = inv and inv:FindFirstChild("NinjaShuriken")
                    
                    if workspace.PlotItems.PlayersInPlots:FindFirstChild(Player.Name) then 
                        local boolik, house = CheckForHome()
                        if boolik and house and workspace.Plots:FindFirstChild(house.Name) then
                            local sign = workspace.Plots[house.Name]:FindFirstChild("PlotSign")
                            if sign and sign.ThisPlotsOwners.Value.TimeRemainingNum.Value > 89 then 
                                kunai = SpawnToy("NinjaShuriken")
                                if kunai == nil then continue end
                                kunai.Name = "AntiKick" 
                                StickKunai(kunai)
                            end
                        end
                    end
                    
                    if not kunai then
                        if workspace.PlotItems.PlayersInPlots:FindFirstChild(Player.Name) then continue end 
                        kunai = SpawnToy("NinjaShuriken")
                        if kunai == nil then continue end 
                        kunai.Name = "AntiKick"
                        if not kunai then continue end 
                    end
                    
                    repeat
                        if kunai and kunai:FindFirstChild("StickyPart") and kunai.StickyPart.CanTouch == true then
                            StickKunai(kunai)
                            kunai.Name = "AntiKick"
                        end
                        task.wait(0.3)
                    until not kunai or not _G.ShurikenAntiKick or not kunai:FindFirstChild("StickyPart") or kunai.StickyPart.CanTouch == false 
                        or not Player.Character or not Player.Character:FindFirstChild("HumanoidRootPart") 
                        or not kunai:FindFirstChild("StickyPart") 
                        or (Player.Character.HumanoidRootPart.Position - kunai.StickyPart.Position).Magnitude >= 20
                        
                    if not kunai or not kunai:FindFirstChild("StickyPart") or not Player.Character or not Player.Character:FindFirstChild("HumanoidRootPart") or (Player.Character.HumanoidRootPart.Position - kunai.StickyPart.Position).Magnitude >= 20 then 
                        ClearKunai()
                    end 
                    
                    pcall(function()
                        repeat task.wait(0.05) until not _G.ShurikenAntiKick or not Player.Character or not Player.Character:FindFirstChild("Humanoid") or not kunai or not kunai:FindFirstChild("StickyPart") or not kunai.StickyPart:FindFirstChild("StickyWeld") or not kunai.StickyPart.StickyWeld.Part1
                        if not kunai or not kunai:FindFirstChild("StickyPart") or (Player.Character and Player.Character:FindFirstChild("Humanoid") and Player.Character.Humanoid.Health <= 0) or not kunai["StickyPart"]:FindFirstChild("StickyWeld").Part1 then 
                            ClearKunai()
                        end
                    end)
                end
                ClearKunai()
            end)
        else
            _G.ShurikenAntiKick = false
            ClearKunai()
        end
    end
})

Player.CharacterAdded:Connect(function()
    if _G.ShurikenAntiKick then
        task.wait(1)
    end
end)

-- AUTO-RESPAWN LOGIC: Re-runs the script loop when you die and respawn
plr.CharacterAdded:Connect(function()
    if _G.ShurikenAntiKick then
        task.wait(1) -- Wait for character to load properly
        -- The loop in the toggle will naturally pick up the new HRP
    end
end)

    do
        local pencilAntiKickActive = false
        local pencilAntiKickTask = nil
        local pencilRespawnConnection = nil

        local function spawnPencil()
            local spawnFolder = workspace:FindFirstChild(LocalPlayer.Name .. "SpawnedInToys")
            if not spawnFolder then return end
            
            local pencil = spawnFolder:FindFirstChild("ToolPencil")
            if pencil then return pencil end
            
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                pcall(function()
                    game:GetService("ReplicatedStorage").MenuToys.SpawnToyRemoteFunction:InvokeServer(
                        "ToolPencil",
                        CFrame.new(LocalPlayer.Character.HumanoidRootPart.CFrame.Position) + Vector3.new(0, 0, 15),
                        Vector3.new(0, 0, 0)
                    )
                end)
            end
            return nil
        end

        local function fixPencil()
            pcall(function()
                local playerName = LocalPlayer.Name
                local spawnFolder = workspace:FindFirstChild(playerName .. "SpawnedInToys")
                
                if not spawnFolder then return end
                
                local pencil = spawnFolder:FindFirstChild("ToolPencil")
                
                if not pencil then
                    pencil = spawnPencil()
                    if not pencil then return end
                end
                
                local char = LocalPlayer.Character
                if not char then return end
                
                local torso = char:FindFirstChild("Torso")
                local root = char:FindFirstChild("HumanoidRootPart")
                if not (torso and root) then return end
                
                local stickyPart = pencil:FindFirstChild("StickyPart")
                local soundPart = pencil:FindFirstChild("SoundPart")
                
                if stickyPart and stickyPart:FindFirstChild("StickyWeld") then
                    local weld = stickyPart.StickyWeld
                    
                    if weld.Part1 ~= torso then
                        local a = soundPart and soundPart.CFrame.Position or Vector3.zero
                        local b = root.CFrame.Position
                        local dist = (a - b).Magnitude
                        
                        if dist > 20 then
                            pcall(function()
                                game:GetService("ReplicatedStorage").MenuToys.DestroyToy:FireServer(pencil)
                            end)
                        else
                            pcall(function()
                                game:GetService("ReplicatedStorage").PlayerEvents.StickyPartEvent:FireServer(
                                    stickyPart,
                                    torso,
                                    CFrame.new(0, -1, 0) * CFrame.Angles(0, math.pi, 0)
                                )
                            end)
                            
                            for _, prt in pairs(pencil:GetChildren()) do
                                if prt:IsA("BasePart") then
                                    prt.CanQuery = false
                                    prt.CanCollide = false
                                    prt.CanTouch = false
                                end
                            end
                        end
                    end
                end
            end)
        end

        DefenseExtra:CreateToggle({
            Name = "Anti-Kick (Pencil)",
            Default = false,
            Callback = function(Value)
                pencilAntiKickActive = Value
                
                if Value then
                    if pencilRespawnConnection then pencilRespawnConnection:Disconnect() end
                    pencilRespawnConnection = LocalPlayer.CharacterAdded:Connect(function()
                        task.wait(1)
                        if pencilAntiKickActive then
                            fixPencil()
                        end
                    end)
                    
                    pencilAntiKickTask = task.spawn(function()
                        while pencilAntiKickActive do
                            fixPencil()
                            task.wait(0.5)
                        end
                    end)
                else
                    pencilAntiKickActive = false
                    if pencilAntiKickTask then
                        task.cancel(pencilAntiKickTask)
                        pencilAntiKickTask = nil
                    end
                    if pencilRespawnConnection then
                        pencilRespawnConnection:Disconnect()
                        pencilRespawnConnection = nil
                    end
                    
                    local spawnFolder = workspace:FindFirstChild(LocalPlayer.Name .. "SpawnedInToys")
                    if spawnFolder then
                        local pencil = spawnFolder:FindFirstChild("ToolPencil")
                        if pencil then
                            pcall(function()
                                game:GetService("ReplicatedStorage").MenuToys.DestroyToy:FireServer(pencil)
                            end)
                        end
                    end
                end
            end
        })
    end
end

do

    -- Anti Blobman Kill
    do
        local ocnKakuConn = nil
        local ocnKakuAng = 0
        local savedPos = nil

        DefenseExtra:CreateToggle({
            Name = "Blobman Protection",
            Default = false,
            Callback = function(Value)
                if Value then
                    local c = LocalPlayer.Character
                    local root = c and c:FindFirstChild("HumanoidRootPart")
                    if root then
                        savedPos = root.CFrame
                    end
                    ocnKakuConn = game:GetService("RunService").RenderStepped:Connect(function(dt)
                        pcall(function()
                            local c = LocalPlayer.Character
                            local root = c and c:FindFirstChild("HumanoidRootPart")
                            if root then
                                ocnKakuAng = ocnKakuAng + dt * 9999
                                local rad = math.rad(ocnKakuAng)
                                root.CFrame = CFrame.new(math.cos(rad) * 50000, -100000, math.sin(rad) * 50000)
                            end
                        end)
                    end)
                else
                    if ocnKakuConn then
                        ocnKakuConn:Disconnect()
                        ocnKakuConn = nil
                    end
                    ocnKakuAng = 0
                    local c = LocalPlayer.Character
                    local root = c and c:FindFirstChild("HumanoidRootPart")
                    if root and savedPos then
                        root.CFrame = savedPos
                        root.AssemblyLinearVelocity = Vector3.zero
                        root.AssemblyAngularVelocity = Vector3.zero
                        savedPos = nil
                    end
                end
            end
        })
    end

    -- Pos Lock
    do
        local ocnGroovConn = nil
        local ocnGroovPos = nil

        DefenseExtra:CreateToggle({
            Name = "Position Lock",
            Default = false,
            Callback = function(Value)
                if Value then
                    pcall(function()
                        local c = LocalPlayer.Character
                        local root = c and c:FindFirstChild("HumanoidRootPart")
                        if root then
                            ocnGroovPos = root.CFrame
                        end
                        ocnGroovConn = game:GetService("RunService").RenderStepped:Connect(function()
                            local c2 = LocalPlayer.Character
                            local root2 = c2 and c2:FindFirstChild("HumanoidRootPart")
                            if root2 and ocnGroovPos then
                                local assembly = root2.AssemblyRootPart or root2
                                assembly.AssemblyLinearVelocity = Vector3.zero
                                assembly.AssemblyAngularVelocity = Vector3.zero
                                local offset = assembly.CFrame:ToObjectSpace(root2.CFrame)
                                assembly.CFrame = ocnGroovPos * offset:Inverse()
                            end
                        end)
                    end)
                else
                    if ocnGroovConn then
                        ocnGroovConn:Disconnect()
                        ocnGroovConn = nil
                    end
                    pcall(function()
                        local c2 = LocalPlayer.Character
                        local root2 = c2 and c2:FindFirstChild("HumanoidRootPart")
                        if root2 then
                            local assembly = root2.AssemblyRootPart or root2
                            assembly.AssemblyLinearVelocity = Vector3.zero
                            assembly.AssemblyAngularVelocity = Vector3.zero
                            if ocnGroovPos then
                                root2.CFrame = ocnGroovPos
                                ocnGroovPos = nil
                            end
                        end
                    end)
                end
            end
        })
    end

    -- Anti Loop Kill
    do
        local ocnStasisConn = nil
        local savedPos = nil

        DefenseExtra:CreateToggle({
            Name = "Anti Loop Kill",
            Default = false,
            Callback = function(Value)
                if Value then
                    local c = LocalPlayer.Character
                    local root = c and c:FindFirstChild("HumanoidRootPart")
                    if root then
                        savedPos = root.CFrame
                    end
                    ocnStasisConn = game:GetService("RunService").RenderStepped:Connect(function()
                        pcall(function()
                            local c = LocalPlayer.Character
                            local root = c and c:FindFirstChild("HumanoidRootPart")
                            if root then
                                root.CFrame = CFrame.new(280, -4, 465)
                            end
                        end)
                    end)
                else
                    if ocnStasisConn then
                        ocnStasisConn:Disconnect()
                        ocnStasisConn = nil
                    end
                    local c = LocalPlayer.Character
                    local root = c and c:FindFirstChild("HumanoidRootPart")
                    if root and savedPos then
                        root.CFrame = savedPos
                        root.AssemblyLinearVelocity = Vector3.zero
                        root.AssemblyAngularVelocity = Vector3.zero
                        savedPos = nil
                    end
                end
            end
        })
    end

    -- Loop TP (Op)
    do
        local ocnTornadoConn = nil
        local ocnTornadoAng = 0
        local savedPos = nil

        DefenseExtra:CreateToggle({
            Name = "Anti Loop Teleport (Strong)",
            Default = false,
            Callback = function(Value)
                if Value then
                    local c = LocalPlayer.Character
                    local root = c and c:FindFirstChild("HumanoidRootPart")
                    if root then
                        savedPos = root.CFrame
                    end
                    ocnTornadoConn = game:GetService("RunService").RenderStepped:Connect(function(dt)
                        pcall(function()
                            local c = LocalPlayer.Character
                            local root = c and c:FindFirstChild("HumanoidRootPart")
                            if root then
                                ocnTornadoAng = ocnTornadoAng + dt * 50000
                                local rad = math.rad(ocnTornadoAng)
                                root.CFrame = CFrame.new(math.cos(rad) * 10000, 0, math.sin(rad) * 10000)
                            end
                        end)
                    end)
                else
                    if ocnTornadoConn then
                        ocnTornadoConn:Disconnect()
                        ocnTornadoConn = nil
                    end
                    ocnTornadoAng = 0
                    local c = LocalPlayer.Character
                    local root = c and c:FindFirstChild("HumanoidRootPart")
                    if root and savedPos then
                        root.CFrame = savedPos
                        root.AssemblyLinearVelocity = Vector3.zero
                        root.AssemblyAngularVelocity = Vector3.zero
                        savedPos = nil
                    end
                end
            end
        })
    end

    -- Loop TP
    do
        local ocnManiacConn = nil
        local savedPos = nil

        DefenseExtra:CreateToggle({
            Name = "Anti Loop Teleport",
            Default = false,
            Callback = function(Value)
                if Value then
                    local c = LocalPlayer.Character
                    local root = c and c:FindFirstChild("HumanoidRootPart")
                    if root then
                        savedPos = root.CFrame
                    end
                    ocnManiacConn = game:GetService("RunService").RenderStepped:Connect(function()
                        pcall(function()
                            local c = LocalPlayer.Character
                            local root = c and c:FindFirstChild("HumanoidRootPart")
                            if root then
                                local ms = 2000
                                root.CFrame = CFrame.new(
                                    math.random(-ms, ms),
                                    math.random(-50, 500),
                                    math.random(-ms, ms)
                                )
                            end
                        end)
                    end)
                else
                    if ocnManiacConn then
                        ocnManiacConn:Disconnect()
                        ocnManiacConn = nil
                    end
                    local c = LocalPlayer.Character
                    local root = c and c:FindFirstChild("HumanoidRootPart")
                    if root and savedPos then
                        root.CFrame = savedPos
                        root.AssemblyLinearVelocity = Vector3.zero
                        root.AssemblyAngularVelocity = Vector3.zero
                        savedPos = nil
                    end
                end
            end
        })
    end
end
end
end



-- Targetの機能（Lotus HUBのTargetタブから持ってきたよ）
do
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local RunService = game:GetService("RunService")
	local Workspace = game:GetService("Workspace")
	local LocalPlayer = Players.LocalPlayer

	-- LotusのSettings（必要な分だけ）
	local CFG = {
		selectedTargetPlayer = nil, kickTargetName = nil,
		kickHeight = 15, kickLagEnabled = true,
		kickLagLines = 40, kickLagInterval = 0.2,
		kickLoopEnabled = false, _resoInfRagdoll = false,
	}

	local function safe(fn) local ok, r = pcall(fn) if ok then return r end end
	local function notify(text) pcall(function() Library:Notify(text, 2) end) end

	-- リモートは使うときに探す（無いゲームでもAnti-Fall）
	local function getRemote(folderName, remoteName)
		local folder = ReplicatedStorage:FindFirstChild(folderName)
		return folder and folder:FindFirstChild(remoteName) or nil
	end
	local function getDestroyToy() return getRemote("MenuToys", "DestroyToy") end
	local function destroyToyModel(m)
		pcall(function()
			local d = getDestroyToy()
			if d then d:FireServer(m) end
		end)
		pcall(function() m:Destroy() end)
	end

	local function getCharInfo()
		local char = LocalPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		return char, hrp, hum
	end

	-- Playerの名前リスト（表示用）
	local function GetPlayerListDisplay()
		local list = {}
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LocalPlayer then table.insert(list, p.DisplayName .. " @" .. p.Name) end
		end
		if #list == 0 then table.insert(list, "No players") end
		return list
	end
	local function ExtractUsername(displayValue)
		if not displayValue or displayValue == "" or displayValue == "No players" then return nil end
		return displayValue:match("@(.+)$")
	end

	-- ドロップダウンを自動で更新する
	local managedDropdowns = {}
	local function setupAutoRefresh(dropdown)
		if not dropdown then return end
		pcall(function() dropdown:SetValues(GetPlayerListDisplay()) end)
		table.insert(managedDropdowns, dropdown)
	end
	local function refreshAllDropdowns()
		for _, dd in ipairs(managedDropdowns) do
			pcall(function() dd:SetValues(GetPlayerListDisplay()) end)
		end
	end
	Players.PlayerAdded:Connect(function() task.wait(1) refreshAllDropdowns() end)
	Players.PlayerRemoving:Connect(function() task.wait(1) refreshAllDropdowns() end)

	local function getTargetPlayer()
		local name = CFG.selectedTargetPlayer or CFG.kickTargetName
		return name and Players:FindFirstChild(name) or nil
	end

	-- Kickの仕組み（LotusのNon-Blobman Kick）
	local kickRunning = false
	local function cleanupKickAlign(targetRoot)
		if not targetRoot then return end
		local a = targetRoot:FindFirstChild("Kick2Align")
		if a then
			if a.Attachment1 then pcall(function() a.Attachment1:Destroy() end) end
			pcall(function() a:Destroy() end)
		end
		local r = targetRoot:FindFirstChild("Kick2Rot")
		if r then pcall(function() r:Destroy() end) end
		local att = targetRoot:FindFirstChild("Kick2Att0")
		if att then pcall(function() att:Destroy() end) end
	end

	local lagKickThread = nil
	local function startKickLag()
		if lagKickThread then return end
		lagKickThread = task.spawn(function()
			local createLine = getRemote("GrabEvents", "CreateGrabLine") or getRemote("GrabEvents", "CreateLine")
			if not createLine then lagKickThread = nil return end
			local anchor = Workspace:FindFirstChild("SpawnLocation")
				or Workspace:FindFirstChild("Spawn")
				or (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart"))
				or Workspace.Terrain
			local count = math.floor(CFG.kickLagLines or 40)
			while CFG.kickLoopEnabled and kickRunning do
				pcall(function()
					for _ = 1, count do
						createLine:FireServer(anchor, CFrame.new(
							math.random(-2010000000, 2000000001), 0,
							math.random(-2008100000, 2000200000)))
					end
				end)
				task.wait(CFG.kickLagInterval or 0.05)
			end
			lagKickThread = nil
		end)
	end
	local function stopKickLag()
		if lagKickThread then
			pcall(task.cancel, lagKickThread)
			lagKickThread = nil
		end
	end

	local function startKick(playerName)
		if kickRunning then return end
		kickRunning = true
		CFG.kickLoopEnabled = true
		CFG.kickTargetName = playerName
		if CFG.kickLagEnabled ~= false then startKickLag() end
		task.spawn(function()
			local grabEvents = ReplicatedStorage:FindFirstChild("GrabEvents") or ReplicatedStorage:WaitForChild("GrabEvents", 10)
			if not grabEvents then kickRunning = false stopKickLag() return end
			local setNetworkOwner = grabEvents:FindFirstChild("SetNetworkOwner")
			local createGrabLine = grabEvents:FindFirstChild("CreateGrabLine")
			local destroyGrabLine = grabEvents:FindFirstChild("DestroyGrabLine")
			if not setNetworkOwner then kickRunning = false stopKickLag() return end
			local lastGrab = 0
			while CFG.kickLoopEnabled and kickRunning do
				local targetPlayer = Players:FindFirstChild(CFG.kickTargetName or playerName)
				if not targetPlayer or not targetPlayer.Parent then break end
				local character = LocalPlayer.Character
				local rootPart = character and character:FindFirstChild("HumanoidRootPart")
				local targetCharacter = targetPlayer.Character
				local targetHumanoid = targetCharacter and targetCharacter:FindFirstChildOfClass("Humanoid")
				if not targetCharacter or not targetHumanoid or targetHumanoid.Health <= 0 then
					RunService.Heartbeat:Wait()
				else
					local targetRootPart = targetCharacter:FindFirstChild("HumanoidRootPart")
					if not (character and rootPart) or not targetRootPart then
						RunService.Heartbeat:Wait()
					elseif (targetRootPart.Position - rootPart.Position).Magnitude > 30 then
						pcall(function() character:PivotTo(targetRootPart.CFrame * CFrame.new(0, 2, 4)) end)
						RunService.Heartbeat:Wait()
					else
						-- Kick中は自分を固定する（動くと持ち上げがずれる）
						pcall(function() rootPart.Anchored = true end)
						local kickHeight = CFG.kickHeight or 22
						local kickPosition = (rootPart.CFrame * CFrame.new(0, kickHeight, 0)).Position
						if not targetRootPart:FindFirstChild("Kick2Align") then
							for _, child in pairs(targetRootPart:GetChildren()) do
								if (child:IsA("BodyPosition") or child:IsA("BodyGyro") or child:IsA("AlignPosition") or child:IsA("AlignOrientation"))
									and child.Name ~= "Kick2Align" and child.Name ~= "Kick2Rot" then
									pcall(function() child:Destroy() end)
								end
							end
							local attachment = Instance.new("Attachment", targetRootPart)
							attachment.Name = "Kick2Att0"
							local anchorAttachment = Instance.new("Attachment", Workspace.Terrain)
							anchorAttachment.Name = "Kick2Att1"
							local alignPosition = Instance.new("AlignPosition")
							alignPosition.Name = "Kick2Align"
							alignPosition.Attachment0 = attachment
							alignPosition.Attachment1 = anchorAttachment
							alignPosition.MaxForce = math.huge
							alignPosition.Responsiveness = 300
							alignPosition.Parent = targetRootPart
							local alignOrientation = Instance.new("AlignOrientation")
							alignOrientation.Name = "Kick2Rot"
							alignOrientation.Attachment0 = attachment
							alignOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
							alignOrientation.CFrame = CFrame.new()
							alignOrientation.MaxTorque = math.huge
							alignOrientation.Responsiveness = 300
							alignOrientation.Parent = targetRootPart
						end
						local kick2Align = targetRootPart:FindFirstChild("Kick2Align")
						if kick2Align and kick2Align.Attachment1 then
							kick2Align.Attachment1.WorldPosition = kickPosition
						end
						local kick2Rot = targetRootPart:FindFirstChild("Kick2Rot")
						if kick2Rot then kick2Rot.CFrame = CFrame.Angles(0, 0, 0) end
						pcall(function()
							targetHumanoid.PlatformStand = true
							targetRootPart.AssemblyAngularVelocity = Vector3.zero
						end)
						local now = tick()
						if now - lastGrab > 0.05 then
							pcall(function()
								setNetworkOwner:FireServer(targetRootPart, targetRootPart.CFrame)
								setNetworkOwner:FireServer(targetRootPart, targetRootPart.CFrame)
							end)
							if createGrabLine then
								pcall(function() createGrabLine:FireServer(targetRootPart, kickPosition) end)
							end
							if destroyGrabLine then
								pcall(function() destroyGrabLine:FireServer(targetRootPart) end)
							end
							lastGrab = now
						end
						RunService.Heartbeat:Wait()
					end
				end
			end
			stopKickLag()
			pcall(function()
				local myHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
				if myHrp then myHrp.Anchored = false end
			end)
			local tp = Players:FindFirstChild(CFG.kickTargetName or playerName)
			if tp and tp.Character then
				cleanupKickAlign(tp.Character:FindFirstChild("HumanoidRootPart"))
			end
			kickRunning = false
			CFG.kickLoopEnabled = false
		end)
	end

	local function stopKick()
		CFG.kickLoopEnabled = false
		kickRunning = false
		stopKickLag()
		pcall(function()
			local myHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
			if myHrp then myHrp.Anchored = false end
		end)
		local tp = Players:FindFirstChild(CFG.kickTargetName or "")
		if tp and tp.Character then
			cleanupKickAlign(tp.Character:FindFirstChild("HumanoidRootPart"))
		end
	end

	local loopOn = false
	-- Methodsの処理（LotusのTarget Methods）
	local function targetKick(player, keepGoing)
		player = player or getTargetPlayer()
		if not player then notify("No target") return end
		if kickRunning and CFG.kickTargetName == player.Name then return end
		notify("Kicking: " .. player.DisplayName)
		-- 先にRagdollにすると持ち上げやすくなる
		pcall(function()
			local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			local rag = getRemote("CharacterEvents", "RagdollRemote")
			if hrp and rag then rag:FireServer(hrp, 1) end
		end)
		CFG.kickLoopEnabled = true
		startKick(player.Name)
		if not keepGoing then
			task.spawn(function()
				task.wait(6)
				if not loopOn then stopKick() end
			end)
		end
	end
	local function targetKill(player)
		player = player or getTargetPlayer()
		if not player or not player.Character then return end
		local hum = player.Character:FindFirstChildOfClass("Humanoid")
		local hrp = player.Character:FindFirstChild("HumanoidRootPart")
		if not hum then return end
		pcall(function()
			hum.BreakJointsOnDeath = false
			hum:ChangeState(Enum.HumanoidStateType.Dead)
			if hrp then hrp.AssemblyLinearVelocity = Vector3.new(0, -500, 0) end
		end)
	end
	local function targetVoid(player)
		player = player or getTargetPlayer()
		if not player or not player.Character then return end
		local hrp = player.Character:FindFirstChild("HumanoidRootPart")
		if not hrp then return end
		pcall(function()
			hrp.CFrame = CFrame.new(0, 9e9, 0)
			hrp.AssemblyLinearVelocity = Vector3.new(0, 9e9, 0)
		end)
	end
	local function breakPlayerInfRagdoll(player)
		player = player or getTargetPlayer()
		if not player or not player.Character then notify("No target") return end
		local hrp = player.Character:FindFirstChild("HumanoidRootPart")
		local hum = player.Character:FindFirstChildOfClass("Humanoid")
		if not hrp then return end
		task.spawn(function()
			for _ = 1, 40 do
				if not player.Parent or not player.Character then break end
				pcall(function()
					local ragdollRemote = getRemote("CharacterEvents", "RagdollRemote")
					if ragdollRemote then ragdollRemote:FireServer(hrp, 1) end
					if hum then
						hum.PlatformStand = true
						hum:ChangeState(Enum.HumanoidStateType.Physics)
					end
					hrp.AssemblyLinearVelocity = Vector3.zero
				end)
				RunService.Heartbeat:Wait()
			end
		end)
		notify("Break (Infinite Ragdoll)")
	end
	local function deleteSeatables()
		local folder = Workspace:FindFirstChild(LocalPlayer.Name .. "SpawnedInToys")
		if not folder then notify("No toys folder") return end
		local n = 0
		for _, m in ipairs(folder:GetChildren()) do
			if m:IsA("Model") then
				local seat = m:FindFirstChild("VehicleSeat") or m:FindFirstChildWhichIsA("Seat", true)
				if seat and not seat.Occupant then
					pcall(function() m:Destroy() end)
					n += 1
				end
			end
		end
		notify("Deleted seatables: " .. tostring(n))
	end

	-- Fix Gucci（自分と相手のおもちゃを掃除する）
	local function fixGucciRemover()
		local n = 0
		local function scrubFolder(folder)
			if not folder then return end
			for _, m in ipairs(folder:GetChildren()) do
				local seat = m:FindFirstChildWhichIsA("VehicleSeat", true) or m:FindFirstChildWhichIsA("Seat", true)
				local nm = string.lower(m.Name)
				if seat or nm:find("blob") or nm:find("gucci") or nm:find("shuriken") or nm:find("ninja") then
					destroyToyModel(m)
					n += 1
				end
			end
		end
		scrubFolder(Workspace:FindFirstChild(LocalPlayer.Name .. "SpawnedInToys"))
		local tp = getTargetPlayer()
		if tp then
			scrubFolder(Workspace:FindFirstChild(tp.Name .. "SpawnedInToys"))
			if tp.Character then
				for _, ch in ipairs(tp.Character:GetChildren()) do
					if ch:IsA("Tool") or ch:IsA("Model") then
						local seat = ch:FindFirstChildWhichIsA("VehicleSeat", true) or ch:FindFirstChildWhichIsA("Seat", true)
						if seat then pcall(function() ch:Destroy() end) n += 1 end
					end
				end
			end
		end
		local char = LocalPlayer.Character
		if char then
			for _, d in ipairs(char:GetDescendants()) do
				if d:IsA("BodyVelocity") or d:IsA("BodyPosition") or d:IsA("BodyAngularVelocity") or d:IsA("AlignPosition") or d:IsA("AlignOrientation") then
					local nm = string.lower(d.Name)
					if nm:find("gucci") or nm:find("control") or nm:find("anti") then
						pcall(function() d:Destroy() end)
						n += 1
					end
				end
			end
		end
		notify("Fixed Gucci: " .. tostring(n))
		return n
	end

	-- Kick対策のくっつきを消す
	local function removeAntiKickSticky()
		local n = 0
		local folder = Workspace:FindFirstChild(LocalPlayer.Name .. "SpawnedInToys")
		if folder then
			for _, m in ipairs(folder:GetChildren()) do
				local nm = string.lower(m.Name)
				if nm:find("shuriken") or nm:find("ninja") or nm:find("sticky") or nm:find("star") then
					destroyToyModel(m)
					n += 1
				end
			end
		end
		local char = LocalPlayer.Character
		if char then
			for _, d in ipairs(char:GetDescendants()) do
				if d:IsA("Weld") or d:IsA("WeldConstraint") or d:IsA("RopeConstraint") then
					local nm = string.lower(d.Name)
					if nm:find("sticky") or nm:find("grab") then
						pcall(function() d:Destroy() end)
						n += 1
					end
				end
			end
		end
		notify("Removed anti-kick sticky: " .. tostring(n))
	end

	-- 相手のRemove Held Tools
	local function removeHeldToolsTarget()
		local tp = getTargetPlayer()
		if not tp then notify("No target") return end
		local n = 0
		if tp.Character then
			for _, t in ipairs(tp.Character:GetChildren()) do
				if t:IsA("Tool") then pcall(function() t:Destroy() end) n += 1 end
			end
		end
		local bp = tp:FindFirstChild("Backpack")
		if bp then
			for _, t in ipairs(bp:GetChildren()) do
				if t:IsA("Tool") then pcall(function() t:Destroy() end) n += 1 end
			end
		end
		notify("Removed held tools: " .. tostring(n))
	end

	-- 箱を作る（Lotusと同じ4つの箱）
	local TargetBox = TargetTab:AddLeftGroupbox("Target", "crosshair")
	local ApplyBox = TargetTab:AddLeftGroupbox("Apply", "play")
	local MethodBox = TargetTab:AddRightGroupbox("Method Settings", "settings-2")
	local GucciBox = TargetTab:AddRightGroupbox("Gucci / Tools", "shield")

	-- Select Target
	local targetDD = safe(function()
		return TargetBox:AddDropdown("GalaxyLotusTargetPlayer", {
			Text = "Select Target",
			Values = GetPlayerListDisplay(),
			Default = 1,
			Callback = function(Value)
				local u = ExtractUsername(Value)
				if u then
					CFG.selectedTargetPlayer = u
					CFG.kickTargetName = u
				end
			end,
		})
	end)
	setupAutoRefresh(targetDD)
	-- 最初の相手を自動で選んでおく
	local firstUser = ExtractUsername(GetPlayerListDisplay()[1])
	if firstUser then
		CFG.selectedTargetPlayer = firstUser
		CFG.kickTargetName = firstUser
	end
	safe(function()
		return TargetBox:AddButton({
			Text = "Refresh Players",
			Func = function()
				pcall(function() targetDD:SetValues(GetPlayerListDisplay()) end)
			end,
		})
	end)

	-- Methodsをえらぶ（中身の名前はLotusのまま）
	local methodNames = {
		["Kick"] = "Kick",
		["Kill"] = "Kill",
		["Void"] = "Void",
		["Remove Gucci"] = "Remove Gucci",
		["Remove Anti-Kick Sticky"] = "Remove Anti-Kick Sticky",
		["Remove Held Tools"] = "Remove Held Tools",
		["Break Player"] = "Break Player",
	}
	local methods = { Kick = true }
	safe(function()
		return MethodBox:AddDropdown("GalaxyLotusTargetMethods", {
			Text = "Methods",
			Values = { "Kick", "Kill", "Void", "Remove Gucci", "Remove Anti-Kick Sticky", "Remove Held Tools", "Break Player" },
			Multi = true,
			Default = { ["Kick"] = true },
			Callback = function(val)
				methods = {
					Kick = false, Kill = false, Void = false,
					["Remove Gucci"] = false,
					["Remove Anti-Kick Sticky"] = false,
					["Remove Held Tools"] = false,
					["Break Player"] = false,
				}
				if typeof(val) == "table" then
					for k, v in pairs(val) do
						local jp = nil
						if typeof(k) == "string" and v == true then jp = k
						elseif typeof(v) == "string" then jp = v end
						if jp and methodNames[jp] then methods[methodNames[jp]] = true end
					end
				end
			end,
		})
	end)
	safe(function()
		return MethodBox:AddSlider("GalaxyLotusTargetKickHeight", {
			Text = "Kick Height", Default = CFG.kickHeight or 15, Min = 0, Max = 28, Rounding = 0,
			Callback = function(v) CFG.kickHeight = v end,
		})
	end)
	safe(function()
		return MethodBox:AddToggle("GalaxyLotusTargetKickLag", {
			Text = "Kick Lag", Default = CFG.kickLagEnabled ~= false,
			Callback = function(v) CFG.kickLagEnabled = v end,
		})
	end)
	safe(function()
		return MethodBox:AddToggle("GalaxyLotusTargetInfRagdoll", {
			Text = "Break? [Infinite Ragdoll]", Default = false,
			Callback = function(v) CFG._resoInfRagdoll = v end,
		})
	end)

	-- 選んだMethodsをApplyする
	local function applyMethods()
		local tp = getTargetPlayer()
		if not tp then notify("Select a target first") return end
		if methods.Kick then targetKick(tp, loopOn) end
		if methods.Kill then targetKill(tp) end
		if methods.Void then targetVoid(tp) end
		if methods["Remove Gucci"] then fixGucciRemover() end
		if methods["Remove Anti-Kick Sticky"] then removeAntiKickSticky() end
		if methods["Remove Held Tools"] then removeHeldToolsTarget() end
		if methods["Break Player"] or CFG._resoInfRagdoll then
			breakPlayerInfRagdoll(tp)
		end
		if not loopOn then notify("Applied") end
	end

	local loopTh = nil
	safe(function()
		return ApplyBox:AddToggle("GalaxyLotusTargetLoopApply", {
			Text = "Loop Apply", Default = false,
			Callback = function(v)
				loopOn = v
				if loopTh then pcall(task.cancel, loopTh) loopTh = nil end
				if not v then
					stopKick()
					return
				end
				loopTh = task.spawn(function()
					while loopOn do
						applyMethods()
						task.wait(0.4)
					end
				end)
			end,
		})
	end)
	safe(function() return ApplyBox:AddButton({ Text = "Apply Once", Func = applyMethods }) end)
	safe(function()
		return ApplyBox:AddButton({
			Text = "TP to Void Platform",
			Func = function()
				local _, hrp = getCharInfo()
				if hrp then pcall(function() hrp.CFrame = CFrame.new(0, 5000, 0) end) end
				notify("Teleported to the void platform")
			end,
		})
	end)

	safe(function() return GucciBox:AddButton({ Text = "Fix Gucci", Func = fixGucciRemover }) end)
	safe(function() return GucciBox:AddButton({ Text = "Remove Anti-Kick [Sticky]", Func = removeAntiKickSticky }) end)
	safe(function() return GucciBox:AddButton({ Text = "Remove Held Tools", Func = removeHeldToolsTarget }) end)
	safe(function() return GucciBox:AddButton({ Text = "Delete Seatables", Func = deleteSeatables }) end)
	safe(function()
		return GucciBox:AddButton({
			Text = "Break [Infinite Ragdoll]",
			Func = function() breakPlayerInfRagdoll() end,
		})
	end)
end


-- Aimの機能（Aimタブから持ってきたよ）
do
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local UserInputService = game:GetService("UserInputService")
	local LocalPlayer = Players.LocalPlayer
	local state = {
		Trigger = false, TriggerDelay = 0, TriggerRange = 60, LastTrigger = 0,
		Silent = false, SilentDistance = 60,
		Aimbot = false, AimFOV = 120, AimPart = "Head", AimMode = "While Right Click", Smooth = 5,
		Mark = false, Rainbow = false, Pallet = false, PalletSpeed = 40,
	}
	local conns = {}
	local function safe(fn) local ok, r = pcall(fn) if ok then return r end end
	local function disconnect(name)
		if conns[name] then pcall(function() conns[name]:Disconnect() end) conns[name] = nil end
	end
	local function char() return LocalPlayer.Character end
	local function root()
		local c = char() return c and c:FindFirstChild("HumanoidRootPart")
	end
	-- 一番近い相手を探す
	local function nearest(maxDist, fov)
		local cam = workspace.CurrentCamera
		local r = root()
		if not cam or not r then return nil, nil end
		local best, bestPart, bestScore = nil, nil, math.huge
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and plr.Character then
				local hum = plr.Character:FindFirstChildOfClass("Humanoid")
				local part = plr.Character:FindFirstChild(state.AimPart) or plr.Character:FindFirstChild("HumanoidRootPart")
				if hum and hum.Health > 0 and part then
					local dist = (part.Position - r.Position).Magnitude
					if dist <= maxDist then
						local score = dist
						if fov then
							local sp, onScreen = cam:WorldToViewportPoint(part.Position)
							if not onScreen then score = math.huge
							else
								local center = cam.ViewportSize / 2
								local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
								if d > fov then score = math.huge else score = d end
							end
						end
						if score < bestScore then best, bestPart, bestScore = plr, part, score end
					end
				end
			end
		end
		return best, bestPart
	end

	local TriggerBox = AimTab:AddLeftGroupbox("Triggerbot", "mouse")
	local SilentBox = AimTab:AddRightGroupbox("Silent Aim", "crosshair")
	local AimbotBox = AimTab:AddLeftGroupbox("Aimbot", "target")
	local MarkBox = AimTab:AddRightGroupbox("Target Highlight", "eye")
	local PalletBox = AimTab:AddLeftGroupbox("Pallet Movement", "package")

	-- Triggerbot：照準が相手に合ったら自動でクリック
	safe(function() return TriggerBox:AddToggle("GalaxyAimTrigger", {
		Text = "Triggerbot", Default = false,
		Callback = function(on)
			state.Trigger = on
			disconnect("Trigger")
			if on then
				conns.Trigger = RunService.RenderStepped:Connect(function()
					if tick() - state.LastTrigger < state.TriggerDelay then return end
					local cam = workspace.CurrentCamera
					local c = char()
					if not cam or not c then return end
					if workspace:FindFirstChild("GrabParts") then return end
					local params = RaycastParams.new()
					params.FilterType = Enum.RaycastFilterType.Exclude
					params.FilterDescendantsInstances = { c }
					local hit = workspace:Raycast(cam.CFrame.Position, cam.CFrame.LookVector * state.TriggerRange, params)
					if not hit then return end
					local model = hit.Instance:FindFirstAncestorOfClass("Model")
					if not model or model == c then return end
					local hum = model:FindFirstChildOfClass("Humanoid")
					if hum and hum.Health > 0 and Players:GetPlayerFromCharacter(model) then
						state.LastTrigger = tick()
						pcall(function() mouse1press() end)
						pcall(function() mouse1release() end)
					end
				end)
			end
		end,
	}) end)
	safe(function() return TriggerBox:AddSlider("GalaxyAimTriggerDelay", {
		Text = "Delay", Default = 0, Min = 0, Max = 100, Rounding = 0,
		Callback = function(v) state.TriggerDelay = v / 100 end,
	}) end)
	safe(function() return TriggerBox:AddSlider("GalaxyAimTriggerRange", {
		Text = "Range", Default = 60, Min = 10, Max = 200, Rounding = 0,
		Callback = function(v) state.TriggerRange = v end,
	}) end)

	-- Silent Aim（かんたん版）：クリックした瞬間に一番近い相手へ照準を合わせる
	safe(function() return SilentBox:AddToggle("GalaxyAimSilent", {
		Text = "Silent Aim", Default = false,
		Callback = function(on)
			state.Silent = on
			disconnect("Silent")
			if on then
				conns.Silent = UserInputService.InputBegan:Connect(function(input, processed)
					if processed then return end
					if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
					local _, part = nearest(state.SilentDistance, nil)
					local cam = workspace.CurrentCamera
					if part and cam then
						cam.CFrame = CFrame.new(cam.CFrame.Position, part.Position)
					end
				end)
			end
		end,
	}) end)
	safe(function() return SilentBox:AddSlider("GalaxyAimSilentDistance", {
		Text = "Distance", Default = 60, Min = 10, Max = 200, Rounding = 0,
		Callback = function(v) state.SilentDistance = v end,
	}) end)
	safe(function() return SilentBox:AddLabel({ Text = "Aims at the nearest player when you click", DoesWrap = true }) end)

	-- Aimbot：一番近い相手をカメラで追う
	safe(function() return AimbotBox:AddToggle("GalaxyAimAimbot", {
		Text = "Aimbot", Default = false,
		Callback = function(on)
			state.Aimbot = on
			disconnect("Aimbot")
			if on then
				conns.Aimbot = RunService.RenderStepped:Connect(function()
					if state.AimMode == "While Right Click" and not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then return end
					local _, part = nearest(500, state.AimFOV)
					local cam = workspace.CurrentCamera
					if part and cam then
						local goal = CFrame.new(cam.CFrame.Position, part.Position)
						cam.CFrame = cam.CFrame:Lerp(goal, math.clamp(state.Smooth / 20, 0.05, 1))
					end
				end)
			end
		end,
	}) end)
	safe(function() return AimbotBox:AddDropdown("GalaxyAimMode", {
		Text = "Mode", Values = { "While Right Click", "Always" }, Default = "While Right Click",
		Callback = function(v) state.AimMode = v end,
	}) end)
	safe(function() return AimbotBox:AddDropdown("GalaxyAimPart", {
		Text = "Aim Part", Values = { "Head", "Body" }, Default = "Head",
		Callback = function(v) state.AimPart = (v == "Head") and "Head" or "HumanoidRootPart" end,
	}) end)
	safe(function() return AimbotBox:AddSlider("GalaxyAimFOV", {
		Text = "Aim FOV", Default = 120, Min = 30, Max = 500, Rounding = 0,
		Callback = function(v) state.AimFOV = v end,
	}) end)
	safe(function() return AimbotBox:AddSlider("GalaxyAimSmooth", {
		Text = "Smoothness", Default = 5, Min = 1, Max = 20, Rounding = 0,
		Callback = function(v) state.Smooth = v end,
	}) end)

	-- Target Highlight：一番近い相手を光らせる
	local highlight = nil
	safe(function() return MarkBox:AddToggle("GalaxyAimMark", {
		Text = "Target Highlight", Default = false,
		Callback = function(on)
			state.Mark = on
			disconnect("Mark")
			if highlight then highlight:Destroy() highlight = nil end
			if on then
				conns.Mark = RunService.Heartbeat:Connect(function()
					local plr = nearest(500, nil)
					if plr and plr.Character then
						if not highlight then
							highlight = Instance.new("Highlight")
							highlight.FillTransparency = 0.5
							highlight.OutlineTransparency = 0
						end
						highlight.Parent = plr.Character
						if state.Rainbow then
							highlight.FillColor = Color3.fromHSV((tick() % 5) / 5, 1, 1)
							highlight.OutlineColor = highlight.FillColor
						else
							highlight.FillColor = Color3.fromRGB(255, 80, 80)
							highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
						end
					elseif highlight then
						highlight.Parent = nil
					end
				end)
			end
		end,
	}) end)
	safe(function() return MarkBox:AddToggle("GalaxyAimRainbow", {
		Text = "Rainbow", Default = false,
		Callback = function(on) state.Rainbow = on end,
	}) end)

	-- Pallet Movement：近くのパレットをWASDで動かす
	safe(function() return PalletBox:AddToggle("GalaxyAimPallet", {
		Text = "Pallet Movement", Default = false,
		Callback = function(on)
			state.Pallet = on
			disconnect("Pallet")
			if on then
				conns.Pallet = RunService.Heartbeat:Connect(function()
					local r = root()
					local cam = workspace.CurrentCamera
					if not r or not cam then return end
					local pallet = nil
					for _, obj in ipairs(workspace:GetDescendants()) do
						if obj.Name == "PalletLightBrown" and obj:IsA("BasePart") then
							if (obj.Position - r.Position).Magnitude < 30 then pallet = obj break end
						end
					end
					if not pallet then return end
					local move = Vector3.zero
					local look = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z).Unit
					local right = Vector3.new(cam.CFrame.RightVector.X, 0, cam.CFrame.RightVector.Z).Unit
					if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += look end
					if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= look end
					if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += right end
					if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= right end
					if move.Magnitude > 0 then
						pcall(function()
							pallet.AssemblyLinearVelocity = move.Unit * state.PalletSpeed + Vector3.new(0, pallet.AssemblyLinearVelocity.Y, 0)
						end)
					end
				end)
			end
		end,
	}) end)
	safe(function() return PalletBox:AddSlider("GalaxyAimPalletSpeed", {
		Text = "Move Speed", Default = 40, Min = 10, Max = 150, Rounding = 0,
		Callback = function(v) state.PalletSpeed = v end,
	}) end)
	safe(function() return PalletBox:AddLabel({ Text = "Press WASD near a pallet", DoesWrap = true }) end)
end

-- 蜘蛛の機能（Lotus HUBの蜘蛛タブから持ってきたよ）
do
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local Workspace = game:GetService("Workspace")
	local LocalPlayer = Players.LocalPlayer
	local function safe(fn) local ok, r = pcall(fn) if ok then return r end end

local function __Lotus_LoadKumo()
 local RS = ReplicatedStorage
 local player = LocalPlayer
 local Stats = game:GetService("Stats")

 local DEFAULT_CONFIG = {
  HEIGHT_FACTOR = 0.75, CROUCH_FACTOR = 0.22,
  LEGS = 4, MIN_LEGS = 3, MAX_LEGS = 5,
  REACH_FACTOR = 1.1, ROOT_RADIUS = 2.2, LIFT_HEIGHT = 12, PALLET_TOP = 1.0,
  MOVE_SPEED = 18, STEP_RATE = 1.1, STRIDE = 3.2, STEP_H = 2.6, BOB = 0.3, TURN_SPEED = 6,
  RESCUE_SPEED = 14, GRAB_FACTOR = 1.25,
  CAM_MIN_ZOOM = 12, CAM_MAX_ZOOM = 100, CLAIM_TRIES = 6,
  SEGS_PER_LEG = 2, MIN_SEGS = 2, MAX_SEGS = 8,
 }
 local CONFIG = table.clone(DEFAULT_CONFIG)
 local statsText = "FPS:0 Ping:?"
 local statsLabel = nil
 local playBtn = nil
 local circleCrouchBtn = nil

 local function kumoLog(...)
  local parts = {}
  for _, v in ipairs({ ... }) do parts[#parts + 1] = tostring(v) end
  local msg = table.concat(parts, " ")
  print("[Spider] " .. msg)
  pcall(function() Library:Notify({ Title = "Spider TOYMOD", Description = msg, Time = 3 }) end)
 end

 local function getChar()
  local c = player.Character
  if not c then return nil, nil end
  local r = c:FindFirstChild("HumanoidRootPart")
  local h = c:FindFirstChildOfClass("Humanoid")
  return r, h
 end
 -- 起動時は待たない（UIを先に出す）。Character は後から hookCharacter で埋める
 local hrp, hum = getChar()
 if not hrp or not hum then
  task.spawn(function()
   local c = player.Character or player.CharacterAdded:Wait()
   hrp = c:WaitForChild("HumanoidRootPart", 5)
   hum = c:WaitForChild("Humanoid", 5)
  end)
 end

 local function toyFolder()
  return Workspace:FindFirstChild(player.Name .. "SpawnedInToys")
 end

 local function scan()
  local pallet, ladders, total = nil, {}, 0
  local f = toyFolder()
  if f then
   for _, v in ipairs(f:GetChildren()) do
    total += 1
    local n = v.Name:lower()
    if n:find("pallet") and not pallet then pallet = v
    elseif n:find("ladder") and #ladders < 96 then table.insert(ladders, v) end
   end
  end
  return pallet, ladders, total
 end

 local function getGroundY(pos, fallback)
  local rp = RaycastParams.new()
  rp.FilterType = Enum.RaycastFilterType.Exclude
  local ex = {}
  if player.Character then ex[#ex + 1] = player.Character end
  local f = toyFolder()
  if f then ex[#ex + 1] = f end
  rp.FilterDescendantsInstances = ex
  local r = Workspace:Raycast(pos + Vector3.new(0, 30, 0), Vector3.new(0, -200, 0), rp)
  if r then return r.Position.Y end
  return fallback
 end

 local function fire(name, ...)
  local ge = RS:FindFirstChild("GrabEvents")
  local r = ge and ge:FindFirstChild(name)
  if not r then return false end
  local args = table.pack(...)
  local okk, err = pcall(function()
   if r:IsA("RemoteFunction") then r:InvokeServer(table.unpack(args, 1, args.n))
   else r:FireServer(table.unpack(args, 1, args.n)) end
  end)
  if not okk then kumoLog(name, "Error:", tostring(err):sub(1, 60)) end
  return okk
 end

 local state = "idle"
 local anchor = CFrame.new()
 local lift = 0
 local rig = nil
 local busy = false
 local spiderPos = Vector3.zero
 local spiderUp = Vector3.yAxis
 local spiderFwd = Vector3.new(0, 0, -1)
 local crouch, crouchTarget = 0, 0
 local walkT, walkBlend, bobY = 0, 0, 0
 local savedWalkSpeed = 16
 local charReady = true
 local wasRiding = false
 local rescue, carry = nil, nil
 local legCount = DEFAULT_CONFIG.LEGS

 local function baseHeight(L1)
  local f = CONFIG.HEIGHT_FACTOR - (CONFIG.HEIGHT_FACTOR - CONFIG.CROUCH_FACTOR) * crouch
  return L1 * f + 0.3
 end
 local function longAxis(part)
  local s = part.Size
  if s.X >= s.Y and s.X >= s.Z then return Vector3.xAxis, s.X
  elseif s.Y >= s.Z then return Vector3.yAxis, s.Y
  else return Vector3.zAxis, s.Z end
 end
 local function shortAxis(part)
  local s = part.Size
  if s.X <= s.Y and s.X <= s.Z then return Vector3.xAxis
  elseif s.Y <= s.Z then return Vector3.yAxis
  else return Vector3.zAxis end
 end
 local function rotFromTo(a, b)
  local c = a:Cross(b)
  local d = a:Dot(b)
  if c.Magnitude < 1e-4 then
   if d > 0 then return CFrame.new() end
   return CFrame.Angles(math.pi, 0, 0)
  end
  return CFrame.fromAxisAngle(c.Unit, math.acos(math.clamp(d, -1, 1)))
 end
 local function twoBone(H, F, L1, L2, outward)
  local d = F - H
  local D = d.Magnitude
  local minD = math.abs(L1 - L2) + 0.05
  local maxD = (L1 + L2) * 0.999
  D = math.clamp(D, minD, maxD)
  local dir = d.Unit
  local foot = H + dir * D
  local a = (L1 * L1 - L2 * L2 + D * D) / (2 * D)
  local hh = math.sqrt(math.max(L1 * L1 - a * a, 0))
  local pole = Vector3.yAxis - dir * Vector3.yAxis:Dot(dir)
  if pole.Magnitude < 1e-3 then pole = outward end
  local knee = H + dir * a + pole.Unit * hh
  return knee, foot
 end

 local function prepare(toy)
  local parts = {}
  if toy:IsA("BasePart") then parts[1] = toy
  else for _, d in ipairs(toy:GetDescendants()) do if d:IsA("BasePart") then parts[#parts + 1] = d end end end
  if #parts == 0 then return nil end
  local main, best, sum = parts[1], 0, Vector3.zero
  for _, p in ipairs(parts) do
   local s = p.Size
   local m = math.max(s.X, s.Y, s.Z)
   if m > best then best = m; main = p end
   sum += p.Position
  end
  local center = sum / #parts
  local off = main.CFrame:PointToObjectSpace(center)
  local axis, len = longAxis(main)
  for _, p in ipairs(parts) do
   for _, c in ipairs(p:GetChildren()) do
    if c.Name == "KumoBP" or c.Name == "KumoBG" then c:Destroy() end
   end
  end
  local roots, seen = {}, {}
  for _, p in ipairs(parts) do
   local r = p.AssemblyRootPart or p
   if not seen[r] then seen[r] = true; roots[#roots + 1] = r end
  end
  local movers = {}
  for _, r in ipairs(roots) do
   local bp = Instance.new("BodyPosition")
   bp.Name = "KumoBP"; bp.MaxForce = Vector3.new(1e7, 1e7, 1e7); bp.P = 20000; bp.D = 1000
   bp.Position = r.Position; bp.Parent = r
   local bg = Instance.new("BodyGyro")
   bg.Name = "KumoBG"; bg.MaxTorque = Vector3.new(1e7, 1e7, 1e7); bg.P = 20000; bg.D = 500
   bg.CFrame = r.CFrame; bg.Parent = r
   movers[#movers + 1] = { part = r, bp = bp, bg = bg, rel = main.CFrame:ToObjectSpace(r.CFrame) }
  end
  return { toy = toy, part = main, parts = parts, movers = movers, off = off, axis = axis, len = len, upAxis = shortAxis(main), startPos = main.Position, how = 0 }
 end

 local function allItems()
  local list = {}
  if not rig then return list end
  list[1] = rig.body
  for _, l in ipairs(rig.legs) do for _, seg in ipairs(l.segs) do list[#list + 1] = seg end end
  return list
 end
 local function updateCollide()
  for _, item in ipairs(allItems()) do
   for _, p in ipairs(item.parts) do p.CanCollide = false; p.CanTouch = false end
  end
 end
 local function setTarget(item, cf)
  item.targetPos = cf.Position
  for _, m in ipairs(item.movers) do
   local t = cf * m.rel
   m.bp.Position = t.Position; m.bg.CFrame = t
  end
 end
 local function owned(item)
  if isnetworkowner then
   local okk, r = pcall(isnetworkowner, item.part)
   if okk and r then return true end
  end
  if item.strict then return false end
  return (item.part.Position - item.startPos).Magnitude > 3
 end
 local function makeStrategies(item)
  return {
   function() for _, m in ipairs(item.movers) do fire("SetNetworkOwner", m.part, m.part.CFrame) end end,
   function() for _, p in ipairs(item.parts) do fire("SetNetworkOwner", p, p.CFrame) end end,
   function() fire("CreateGrabLine", item.part, item.part.CFrame); task.wait(0.05); fire("SetNetworkOwner", item.part, item.part.CFrame) end,
   function() fire("CreateGrabLine", item.part, item.part.Position); task.wait(0.05); fire("SetNetworkOwner", item.part, item.part.CFrame) end,
  }
 end
 local function claim(item)
  item.startPos = item.part.Position
  if not hrp then hrp, hum = getChar() end
  if not hrp then return false end
  hrp.CFrame = CFrame.new(item.startPos + Vector3.new(0, 4, 0))
  hrp.AssemblyLinearVelocity = Vector3.zero
  task.wait(0.3)
  local strategies = makeStrategies(item)
  for i, fn in ipairs(strategies) do
   pcall(fn)
   for _ = 1, CONFIG.CLAIM_TRIES do
    task.wait(0.1)
    if owned(item) then item.how = i; return true end
   end
  end
  return false
 end
 local function gather()
  local home = hrp.CFrame
  local okCount, hows = 0, {}
  for _, item in ipairs(allItems()) do
   if owned(item) then
    if item.how == 0 then item.how = 1 end
    okCount += 1; hows[#hows + 1] = tostring(item.how)
   elseif claim(item) then
    okCount += 1; hows[#hows + 1] = tostring(item.how)
   else hows[#hows + 1] = "x" end
  end
  hrp.CFrame = home; hrp.AssemblyLinearVelocity = Vector3.zero
  kumoLog(string.format("Got %d/%d Method:%s", okCount, #allItems(), table.concat(hows, "")))
  return okCount, #allItems()
 end

 local function buildRig()
  local pallet, ladders = scan()
  local need = legCount * CONFIG.SEGS_PER_LEG
  if not pallet or #ladders < need then
   return false, string.format("Missing: Pallets %d/1 Ladders %d/%d", pallet and 1 or 0, #ladders, need)
  end
  local body = prepare(pallet)
  if not body then return false, "Cannot read pallet" end
  rig = { body = body, legs = {} }
  local n = CONFIG.SEGS_PER_LEG
  local half = math.ceil(n / 2)
  for i = 1, legCount do
   local legSegs = {}
   for s = 1, n do
    local idx = (i - 1) * n + s
    local it = prepare(ladders[idx])
    if not it then rig = nil; return false, "Cannot read ladder" end
    legSegs[s] = it
   end
   local upperSegs, lowerSegs, Lu, Ll = {}, {}, 0, 0
   for s = 1, half do upperSegs[#upperSegs + 1] = legSegs[s]; Lu += legSegs[s].len end
   for s = half + 1, n do lowerSegs[#lowerSegs + 1] = legSegs[s]; Ll += legSegs[s].len end
   table.insert(rig.legs, {
    segs = legSegs, upperSegs = upperSegs, lowerSegs = lowerSegs, Lu = Lu, Ll = Ll,
    az = 2 * math.pi * (i - 0.5) / legCount, phase = (i % 2 == 0) and 0 or math.pi,
   })
  end
  updateCollide()
  kumoLog("Pallet parts", #body.parts, " / ladders per leg: ", n, "")
  return true
 end

 local function place(item, centerLocal, dirLocal)
  local dirW = anchor:VectorToWorldSpace(dirLocal)
  local pos = anchor:PointToWorldSpace(centerLocal)
  local cf = CFrame.new(pos) * rotFromTo(item.axis, dirW) * CFrame.new(-item.off)
  setTarget(item, cf)
 end
 local function applyPose()
  if not rig then return end
  local L1 = rig.legs[1].Lu
  local bodyY = baseHeight(L1) + lift + bobY
  local reach = L1 * CONFIG.REACH_FACTOR
  local upRot = rotFromTo(rig.body.upAxis, Vector3.yAxis)
  local bodyCF = anchor * CFrame.new(0, bodyY, 0) * upRot * CFrame.new(-rig.body.off)
  setTarget(rig.body, bodyCF)
  local forward = Vector3.new(0, 0, -1)
  for _, l in ipairs(rig.legs) do
   local h = Vector3.new(math.cos(l.az), 0, math.sin(l.az))
   local H = Vector3.new(0, bodyY, 0) + h * (CONFIG.ROOT_RADIUS + math.max(0, #rig.legs - 4) * 0.4)
   local s = walkT + l.phase
   local stride = math.sin(s) * CONFIG.STRIDE * walkBlend
   local stepUp = math.max(0, math.cos(s)) * CONFIG.STEP_H * walkBlend
   local F = h * reach + forward * stride + Vector3.new(0, lift + stepUp, 0)
   if carry and carry.leg == l then F = carry.F end
   local knee, foot = twoBone(H, F, l.Lu, l.Ll, h)
   if carry and carry.leg == l then carry.footWorld = anchor:PointToWorldSpace(foot) end
   local dU = (knee - H).Unit
   local cur = H
   for _, seg in ipairs(l.upperSegs) do place(seg, cur + dU * (seg.len / 2), dU); cur = cur + dU * seg.len end
   local dL = (foot - knee).Unit
   cur = knee
   for _, seg in ipairs(l.lowerSegs) do place(seg, cur + dL * (seg.len / 2), dL); cur = cur + dL * seg.len end
  end
 end
 local function flattenFwd()
  local f = spiderFwd - spiderUp * spiderFwd:Dot(spiderUp)
  if f.Magnitude < 0.05 then
   local w = Vector3.new(0, 0, -1)
   f = w - spiderUp * w:Dot(spiderUp)
   if f.Magnitude < 0.05 then w = Vector3.new(1, 0, 0); f = w - spiderUp * w:Dot(spiderUp) end
  end
  spiderFwd = f.Unit
 end
 local function makeAnchor()
  flattenFwd()
  local back = -spiderFwd
  local right = spiderUp:Cross(back)
  anchor = CFrame.fromMatrix(spiderPos, right, spiderUp, back)
 end
 local function groundSnap()
  spiderUp = Vector3.yAxis
  local gy = getGroundY(spiderPos, spiderPos.Y)
  spiderPos = Vector3.new(spiderPos.X, gy, spiderPos.Z)
 end
 local function turnToward(dir, rate, dt)
  local d = dir - spiderUp * dir:Dot(spiderUp)
  if d.Magnitude < 0.05 then return end
  d = d.Unit
  local ang = math.atan2(spiderUp:Dot(spiderFwd:Cross(d)), spiderFwd:Dot(d))
  local step = math.clamp(ang, -rate * dt, rate * dt)
  spiderFwd = CFrame.fromAxisAngle(spiderUp, step):VectorToWorldSpace(spiderFwd)
  flattenFwd()
 end

 local surfaceParams = RaycastParams.new()
 surfaceParams.FilterType = Enum.RaycastFilterType.Exclude
 pcall(function() surfaceParams.RespectCanCollide = true end)
 local function refreshFilter()
  local ex = {}
  for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then ex[#ex + 1] = pl.Character end end
  for _, c in ipairs(Workspace:GetChildren()) do if c.Name:find("SpawnedInToys") then ex[#ex + 1] = c end end
  surfaceParams.FilterDescendantsInstances = ex
 end
 refreshFilter()

 local function inputDir()
  local md = hum.MoveDirection
  if md.Magnitude < 0.1 then return nil end
  if spiderUp.Y > 0.7 then return md.Unit end
  local up = spiderUp
  local wallUp = Vector3.yAxis - up * up.Y
  if wallUp.Magnitude < 0.05 then return md.Unit end
  wallUp = wallUp.Unit
  local tangent = md - up * md:Dot(up)
  return tangent + wallUp * (-md:Dot(up))
 end
 local function rescueDir(toP)
  local up = spiderUp
  if up.Y > 0.7 then return toP end
  local wallUp = Vector3.yAxis - up * up.Y
  if wallUp.Magnitude < 0.05 then return toP end
  wallUp = wallUp.Unit
  local v = toP:Dot(wallUp)
  local tangent = toP - up * toP:Dot(up) - wallUp * v
  local d = wallUp * ((v > 3) and 1 or -1)
  if tangent.Magnitude > 0.5 then d = d + tangent.Unit * 0.4 end
  return d
 end
 local function crawl(dir, speed, dt)
  local L1 = rig.legs[1].Lu
  local hy = baseHeight(L1)
  local reach = L1 * CONFIG.REACH_FACTOR
  local up = spiderUp
  local tdir = nil
  if dir then
   local t = dir - up * dir:Dot(up)
   if t.Magnitude > 0.05 then tdir = t.Unit end
  end
  local surf = nil
  if tdir then
   turnToward(tdir, CONFIG.TURN_SPEED, dt)
   local origin = spiderPos + up * (hy * 0.6)
   local hit = Workspace:Raycast(origin, tdir * (reach + 0.5), surfaceParams)
   if hit then
    local n = hit.Normal
    if n.Y < -0.3 then
     if hit.Distance <= reach + 0.5 then tdir = nil end
    elseif n.Y < 0.7 or up.Y < 0.7 then
     local lim = (n.Y >= 0.7) and reach * 0.6 or reach + 0.5
     if hit.Distance <= lim then surf = hit; tdir = nil end
    end
   end
  end
  if tdir then spiderPos += tdir * speed * dt end
  if not surf then surf = Workspace:Raycast(spiderPos + up * hy, -up * (hy + 8), surfaceParams) end
  if not surf and tdir then
   local o = spiderPos + up * hy + tdir * reach
   local d = (-up - tdir).Unit * ((hy + reach) * 1.6)
   surf = Workspace:Raycast(o, d, surfaceParams)
  end
  if not surf then surf = Workspace:Raycast(spiderPos + Vector3.new(0, hy, 0), Vector3.new(0, -300, 0), surfaceParams) end
  if surf and surf.Normal.Y > -0.3 then
   spiderUp = spiderUp:Lerp(surf.Normal, math.min(1, dt * 10)).Unit
   spiderPos = spiderPos:Lerp(surf.Position, math.min(1, dt * 15))
  end
 end
 local function ease(x)
  x = math.clamp(x, 0, 1)
  return x * x * (3 - 2 * x)
 end
 local function setupCamera()
  -- only used while riding spider; do NOT force 3rd person on script load
  pcall(function()
   player.CameraMode = Enum.CameraMode.Classic
   player.CameraMinZoomDistance = CONFIG.CAM_MIN_ZOOM
   player.CameraMaxZoomDistance = CONFIG.CAM_MAX_ZOOM
  end)
 end
 local function restoreFirstPersonCamera()
  pcall(function()
   player.CameraMode = Enum.CameraMode.LockFirstPerson
   player.CameraMinZoomDistance = 0.5
   player.CameraMaxZoomDistance = 128
   local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
   if hum and workspace.CurrentCamera then
    workspace.CurrentCamera.CameraSubject = hum
   end
  end)
 end
 -- do not call setupCamera() here (was forcing 3rd person from start)
 local function setPlayButtonLabel(text)
  if playBtn then
   pcall(function()
    if playBtn.SetText then playBtn:SetText(text)
    elseif playBtn.TextLabel then playBtn.TextLabel.Text = text end
   end)
  end
 end
 local function setCrouchState(active)
  crouchTarget = active and 1 or 0
  if circleCrouchBtn then circleCrouchBtn.Text = active and "Stand" or "Crouch" end
 end
 local function stopRiding()
  pcall(function() hum.WalkSpeed = savedWalkSpeed end)
  walkBlend = 0; bobY = 0; setCrouchState(false)
  wasRiding = false; rescue = nil; carry = nil
  if restoreFirstPersonCamera then restoreFirstPersonCamera() end
 end

 local goodNames = {}
 local guessNames = {
  pallet = { "PalletLightBrown", "Pallet", "PalletDarkBrown", "WoodenPallet" },
  ladder = { "Ladder", "LadderLightBrown", "LadderDarkBrown", "WoodenLadder" },
 }
 local function findRemote(name)
  for _, d in ipairs(RS:GetDescendants()) do
   if d.Name == name and (d:IsA("RemoteFunction") or d:IsA("RemoteEvent")) then return d end
  end
  return nil
 end
 local function countKind(keyword)
  local f = toyFolder(); local c = 0
  if f then for _, v in ipairs(f:GetChildren()) do if v.Name:lower():find(keyword) then c += 1 end end end
  return c
 end
 local function spawnToyByName(name, cf)
  local remote = findRemote("SpawnToyRemoteFunction")
  if not remote then return false end
  local okk = pcall(function()
   if remote:IsA("RemoteFunction") then remote:InvokeServer(name, cf, Vector3.new(0, 0, 0))
   else remote:FireServer(name, cf, Vector3.new(0, 0, 0)) end
  end)
  return okk
 end
 local function candidates(kind, keyword)
  local list, seen = {}, {}
  local function add(n) if n and not seen[n] then seen[n] = true; list[#list + 1] = n end end
  add(goodNames[kind])
  for _, n in ipairs(guessNames[kind] or {}) do add(n) end
  return list
 end
 local function autoSpawn()
  if not findRemote("SpawnToyRemoteFunction") then kumoLog("Spawn remote not found"); return false end
  local pallet, ladders = scan()
  local needPallet = pallet and 0 or 1
  local needLadder = math.max(0, legCount * CONFIG.SEGS_PER_LEG - #ladders)
  if needPallet == 0 and needLadder == 0 then return true end
  kumoLog(string.format("Auto spawn: Pallets %d Ladders %d", needPallet, needLadder))
  local base = hrp.CFrame * CFrame.new(0, 0, -12)
  local k = 0
  local function spawnKind(kind, keyword, need)
   for _ = 1, need do
    local before = countKind(keyword)
    local placed, tried = false, {}
    for _, nm in ipairs(candidates(kind, keyword)) do
     local cf = base * CFrame.new(((k % 4) - 1.5) * 4, 3 + math.floor(k / 4) * 3, 0)
     spawnToyByName(nm, cf); task.wait(0.4)
     tried[#tried + 1] = nm
     if countKind(keyword) > before then goodNames[kind] = nm; placed = true; k += 1; break end
    end
    if not placed then kumoLog(kind .. " cannot be spawned"); return false end
   end
   return true
  end
  local ok1 = spawnKind("pallet", "pallet", needPallet)
  local ok2 = ok1 and spawnKind("ladder", "ladder", needLadder)
  task.wait(0.3)
  local p2, l2 = scan()
  return (p2 ~= nil) and (#l2 >= legCount * CONFIG.SEGS_PER_LEG)
 end

 local function doAssemble()
  if busy then return end
  local okb, msg = buildRig()
  if not okb then kumoLog(msg); return end
  busy = true; stopRiding(); state = "assembling"
  setPlayButtonLabel("Play")
  local front = hrp.CFrame * CFrame.new(0, 0, -10)
  spiderPos = Vector3.new(front.Position.X, hrp.Position.Y - 3, front.Position.Z)
  local lv = hrp.CFrame.LookVector
  spiderFwd = Vector3.new(lv.X, 0, lv.Z)
  if spiderFwd.Magnitude < 0.05 then spiderFwd = Vector3.new(0, 0, -1) end
  spiderFwd = spiderFwd.Unit
  groundSnap(); makeAnchor(); lift = CONFIG.LIFT_HEIGHT
  task.spawn(function()
   local okCount, total = gather()
   task.wait(1.5)
   for i = 40, 0, -1 do lift = CONFIG.LIFT_HEIGHT * (i / 40); task.wait(0.04) end
   state = "assembled"; busy = false
   if okCount < total then kumoLog("Some parts are missing. Try Reclaim")
   else kumoLog("Assembled") end
  end)
 end
 local function releaseRig()
  for _, item in ipairs(allItems()) do
   for _, m in ipairs(item.movers) do m.bp:Destroy(); m.bg:Destroy() end
  end
  rig = nil; state = "idle"; lift = 0; busy = false
  setPlayButtonLabel("Play"); stopRiding(); kumoLog("Released")
 end

 -- Crouchボタンは消したよ
 do local pg = player:FindFirstChild("PlayerGui") local old = pg and pg:FindFirstChild("KumoCrouchCircleGui") if old then old:Destroy() end end
 local function pinRider()
  if not rig then return end
  local L1 = rig.legs[1].Lu
  local bodyY = baseHeight(L1) + lift + bobY
  local standOffset = hum.HipHeight + hrp.Size.Y / 2
  hrp.CFrame = anchor * CFrame.new(0, bodyY + CONFIG.PALLET_TOP + standOffset, 0)
  hrp.AssemblyLinearVelocity = Vector3.zero
  hrp.AssemblyAngularVelocity = Vector3.zero
 end
 local function countLost()
  local lost = 0
  for _, it in ipairs(allItems()) do
   if it.targetPos and (it.part.Position - it.targetPos).Magnitude > 6 then lost += 1 end
  end
  return lost
 end
 local lastLostLog = 0
 local function startRescue()
  savedWalkSpeed = (hum.WalkSpeed > 0 and hum.WalkSpeed) or 16
  rescue = { phase = "walk", t = 0 }; carry = nil; state = "rescue"
  kumoLog("Coming to get you")
 end
 local function hookCharacter(char, isRespawn)
  charReady = false
  local h = char:WaitForChild("Humanoid")
  local r = char:WaitForChild("HumanoidRootPart")
  hrp, hum = r, h; charReady = true
  h.Died:Connect(function()
   charReady = false
   if state == "playing" or state == "rescue" then
    wasRiding = true; rescue = nil; carry = nil; state = "waiting"
    walkBlend = 0; bobY = 0; setCrouchState(false)
    kumoLog("You died. Waiting for respawn")
   end
  end)
  if isRespawn and wasRiding and rig then
   wasRiding = false; task.wait(0.5)
   if state == "waiting" then startRescue() end
  end
 end
 player.CharacterAdded:Connect(function(c) hookCharacter(c, true) end)
 if player.Character then task.spawn(hookCharacter, player.Character, false) end

 local function isLost(item)
  if not isnetworkowner then return false end
  for _, m in ipairs(item.movers) do
   local okk, r = pcall(isnetworkowner, m.part)
   if okk and not r then return true end
  end
  return false
 end
 local function ensureMovers(item)
  for _, m in ipairs(item.movers) do
   if m.part.Parent then
    if not m.bp.Parent then
     local bp = Instance.new("BodyPosition")
     bp.Name = "KumoBP"; bp.MaxForce = Vector3.new(1e7,1e7,1e7); bp.P = 20000; bp.D = 1000
     bp.Position = m.part.Position; bp.Parent = m.part; m.bp = bp
    end
    if not m.bg.Parent then
     local bg = Instance.new("BodyGyro")
     bg.Name = "KumoBG"; bg.MaxTorque = Vector3.new(1e7,1e7,1e7); bg.P = 20000; bg.D = 500
     bg.CFrame = m.part.CFrame; bg.Parent = m.part; m.bg = bg
    end
   end
  end
 end

 local lostIdx, lostLogT = 0, 0
 local acc, acc2, reown = 0, 0, 0
 local fpsAcc, fpsFrames, fps = 0, 0, 0

 RunService.Heartbeat:Connect(function(dt)
  fpsFrames += 1; fpsAcc += dt
  if fpsAcc >= 1 then fps = fpsFrames / fpsAcc; fpsFrames = 0; fpsAcc = 0 end
  local alive = charReady and hrp.Parent ~= nil and hum.Health > 0
  crouch += (crouchTarget - crouch) * math.min(1, dt * 4)

  if state == "playing" and alive then
   hum.WalkSpeed = 0
   local dir = inputDir()
   local moving = dir ~= nil
   if moving then walkT += dt * CONFIG.MOVE_SPEED * CONFIG.STEP_RATE / 3 end
   crawl(dir, CONFIG.MOVE_SPEED, dt)
   local target = moving and 1 or 0
   walkBlend += (target - walkBlend) * math.min(1, dt * 8)
   bobY = math.sin(walkT * 2) * CONFIG.BOB * walkBlend
   makeAnchor()
  end

  if state == "waiting" and rig then
   walkBlend += (0 - walkBlend) * math.min(1, dt * 8); bobY = 0; makeAnchor()
  elseif state == "rescue" and rig and rescue and alive then
   local L1 = rig.legs[1].Lu
   local bodyY = baseHeight(L1)
   local ppos = hrp.Position
   local toP = ppos - spiderPos
   local tang = toP - spiderUp * toP:Dot(spiderUp)
   local dist = tang.Magnitude
   if rescue.phase == "walk" then
    local nd = toP:Dot(spiderUp)
    local near = dist <= L1 * CONFIG.GRAB_FACTOR and nd > -4 and nd < baseHeight(L1) + 9
    if not near then
     walkT += dt * CONFIG.RESCUE_SPEED * CONFIG.STEP_RATE / 3
     walkBlend += (1 - walkBlend) * math.min(1, dt * 8)
     bobY = math.sin(walkT * 2) * CONFIG.BOB * walkBlend
     crawl(rescueDir(toP), CONFIG.RESCUE_SPEED, dt); makeAnchor()
    else
     rescue.phase = "reach"; rescue.t = 0; hum.WalkSpeed = 0
     walkBlend = 0; bobY = 0; makeAnchor()
     local pl = anchor:PointToObjectSpace(ppos)
     local dl = Vector3.new(pl.X, 0, pl.Z)
     if dl.Magnitude > 0.1 then dl = dl.Unit else dl = Vector3.new(0, 0, -1) end
     local best, bestDot = rig.legs[1], -2
     for _, l in ipairs(rig.legs) do
      local hh = Vector3.new(math.cos(l.az), 0, math.sin(l.az))
      local dd = hh:Dot(dl)
      if dd > bestDot then bestDot = dd; best = l end
     end
     local hh = Vector3.new(math.cos(best.az), 0, math.sin(best.az))
     rescue.restF = hh * (L1 * CONFIG.REACH_FACTOR)
     carry = { leg = best, F = rescue.restF, footWorld = ppos }
    end
   elseif rescue.phase == "reach" then
    rescue.t += dt; turnToward(tang, CONFIG.TURN_SPEED, dt); makeAnchor()
    local grabLocal = anchor:PointToObjectSpace(hrp.Position)
    carry.F = rescue.restF:Lerp(grabLocal, ease(rescue.t / 0.9))
    if rescue.t >= 0.9 then rescue.phase = "grab"; rescue.t = 0 end
   elseif rescue.phase == "grab" then
    rescue.t += dt; makeAnchor()
    carry.F = anchor:PointToObjectSpace(hrp.Position)
    if rescue.t >= 0.3 then rescue.phase = "carry"; rescue.t = 0; rescue.grabLocal = carry.F end
   elseif rescue.phase == "carry" then
    rescue.t += dt; makeAnchor()
    local u = ease(rescue.t / 1.6)
    local topLocal = Vector3.new(0, bodyY + CONFIG.PALLET_TOP + hum.HipHeight + hrp.Size.Y / 2, 0)
    carry.F = rescue.grabLocal:Lerp(topLocal, u) + Vector3.new(0, math.sin(math.pi * u) * L1 * 0.6, 0)
   end
  end

  if rig and state ~= "idle" then applyPose() end
  if rig and state == "playing" and alive and not busy then pinRider() end
  if rig and state == "rescue" and rescue and rescue.phase == "carry" and carry and carry.footWorld and alive then
   hrp.CFrame = CFrame.new(carry.footWorld) * (anchor - anchor.Position)
   hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
   if rescue.t >= 1.6 then state = "playing"; rescue = nil; carry = nil; walkBlend = 0; kumoLog("Reclaim complete!") end
  end

  if rig and state ~= "idle" and not busy then
   local list = allItems()
   local lostList = {}
   for _, item in ipairs(list) do if isLost(item) then lostList[#lostList + 1] = item end end
   if #lostList > 0 then
    for _ = 1, math.min(3, #lostList) do
     lostIdx = (lostIdx % #lostList) + 1
     local item = lostList[lostIdx]
     for _, m in ipairs(item.movers) do fire("SetNetworkOwner", m.part, m.part.CFrame) end
    end
    if os.clock() - lostLogT > 3 then lostLogT = os.clock(); kumoLog(string.format("Grabbed? Reclaiming %d parts", #lostList)) end
   else
    reown = (reown % math.max(1,#list)) + 1
    local item = list[reown]
    if item then for _, m in ipairs(item.movers) do fire("SetNetworkOwner", m.part, m.part.CFrame) end end
   end
  end

  acc2 += dt
  if acc2 > 1 then
   acc2 = 0; updateCollide(); refreshFilter(); setupCamera()
   for _, it in ipairs(allItems()) do ensureMovers(it) end
  end
  acc += dt
  if acc > 0.3 and not busy then
   acc = 0
   if rig and (state == "playing" or state == "assembled" or state == "rescue") then
    local lost = countLost()
    if lost > 0 and os.clock() - lastLostLog > 3 then lastLostLog = os.clock(); kumoLog(string.format("Collapse detected: %d parts shifted", lost)) end
   end
   local ping = "?"
   pcall(function() ping = tostring(math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())) end)
   statsText = string.format("FPS:%d Ping:%s", math.floor(fps + 0.5), ping)
   if statsLabel and statsLabel.SetText then pcall(function() statsLabel:SetText(statsText) end) end
  end
 end)

 -- export for UI
 _G.Lotus_Kumo = {
  Assemble = function()
   if busy then return end
   local pallet, ladders = scan()
   if not pallet or #ladders < legCount * CONFIG.SEGS_PER_LEG then
    busy = true
    task.spawn(function()
     local okSp = autoSpawn(); busy = false
     if okSp then doAssemble() end
    end)
    return
   end
   doAssemble()
  end,
  PlayStop = function()
   if state == "assembled" then
    state = "playing"; setPlayButtonLabel("Stop"); setupCamera(); updateCollide()
    local L1 = rig.legs[1].Lu
    local bodyY = baseHeight(L1)
    savedWalkSpeed = hum.WalkSpeed > 0 and hum.WalkSpeed or 16
    hrp.CFrame = CFrame.new(spiderPos + Vector3.new(0, bodyY + 5, 0))
    hrp.AssemblyLinearVelocity = Vector3.zero
    kumoLog("On the pallet. Walk with the joystick")
   elseif state == "playing" or state == "rescue" or state == "waiting" then
    state = "assembled"; setPlayButtonLabel("Play"); stopRiding(); updateCollide()
    kumoLog("Stopped")
   else kumoLog("Press Assemble first") end
  end,
  Reclaim = function()
   if busy or not rig then return end
   busy = true
   if state == "playing" then state = "assembled"; setPlayButtonLabel("Play"); stopRiding(); updateCollide() end
   task.spawn(function() gather(); busy = false end)
  end,
  Release = releaseRig,
  SetLegs = function(v) legCount = v end,
  SetSegs = function(v) CONFIG.SEGS_PER_LEG = v end,
  SetConfig = function(key, v) CONFIG[key] = v end,
  ResetConfig = function()
   CONFIG = table.clone(DEFAULT_CONFIG); legCount = DEFAULT_CONFIG.LEGS
  end,
  BindStatsLabel = function(lbl) statsLabel = lbl end,
  BindPlayBtn = function(btn) playBtn = btn end,
  DEFAULT = DEFAULT_CONFIG,
 }

 print("[Spider] Ready. Spawn toys and press Assemble")
end -- __Lotus_LoadKumo

	-- 読みこむ（失敗してもウィンドウは開く）
	_G.Lotus_Kumo = nil
	local okKumo, errKumo = pcall(__Lotus_LoadKumo)
	local K = okKumo and _G.Lotus_Kumo or nil
	_G.Lotus_Kumo = nil
	if not okKumo then warn("[Galaxy] Spider load failed:", errKumo) end

	-- 蜘蛛タブのMenu（Lotusと同じ）
	local Left = KumoTab:AddLeftGroupbox("Spider Control", "bug")
	local Right = KumoTab:AddRightGroupbox("Detailed Settings", "settings-2")
	if not K then
		safe(function() return Left:AddLabel("GalaxyKumoNotLoaded", { Text = "Spider failed to load", DoesWrap = true }) end)
	else
		local st = safe(function() return Left:AddLabel("GalaxyKumoStats", { Text = "FPS:0 Ping:?", DoesWrap = true }) end)
		if st then pcall(function() K.BindStatsLabel(st) end) end
		safe(function() return Left:AddButton({ Text = "Assemble", Func = function() K.Assemble() end }) end)
		local pb = safe(function() return Left:AddButton({ Text = "Play / Stop", Func = function() K.PlayStop() end }) end)
		if pb then pcall(function() K.BindPlayBtn(pb) end) end
		safe(function() return Left:AddButton({ Text = "Reclaim", Func = function() K.Reclaim() end }) end)
		safe(function() return Left:AddButton({ Text = "Release", Func = function() K.Release() end }) end)
		local D = K.DEFAULT
		safe(function() return Right:AddSlider("GalaxyKumoLegs", { Text = "Leg Count", Default = D.LEGS, Min = D.MIN_LEGS, Max = D.MAX_LEGS, Rounding = 0, Callback = function(v) K.SetLegs(v) end }) end)
		safe(function() return Right:AddSlider("GalaxyKumoSegs", { Text = "Leg Length", Default = D.SEGS_PER_LEG, Min = D.MIN_SEGS, Max = D.MAX_SEGS, Rounding = 0, Callback = function(v) K.SetSegs(v) end }) end)
		safe(function() return Right:AddSlider("GalaxyKumoMove", { Text = "Walk Speed", Default = D.MOVE_SPEED, Min = 4, Max = 50, Rounding = 0, Callback = function(v) K.SetConfig("MOVE_SPEED", v) end }) end)
		safe(function() return Right:AddSlider("GalaxyKumoHeight", { Text = "Pallet Height", Default = D.HEIGHT_FACTOR, Min = 0.2, Max = 1.5, Rounding = 2, Callback = function(v) K.SetConfig("HEIGHT_FACTOR", v) end }) end)
		safe(function() return Right:AddButton({ Text = "Reset Settings", Func = function() K.ResetConfig() end }) end)
	end
end


-- Centipedeの機能（元のウィンドウは消して、Galaxyのタブに入れたよ）
do
local genv = getgenv and getgenv() or _G
genv.__ToyBoxCentipede = genv.__ToyBoxCentipede or {}
if genv.__ToyBoxCentipede.Unload then pcall(genv.__ToyBoxCentipede.Unload) end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local localPlayer = Players.LocalPlayer

-- リモートは使うときに探す（無いゲームでもGalaxyが開くように）
local function getMenuToys()
    return ReplicatedStorage:FindFirstChild("MenuToys") or ReplicatedStorage:WaitForChild("MenuToys", 5)
end
local function getDestroyToyRemote()
    local m = getMenuToys()
    return m and (m:FindFirstChild("DestroyToy") or m:WaitForChild("DestroyToy", 5)) or nil
end
local function getSpawnToyRF()
    local m = getMenuToys()
    return m and (m:FindFirstChild("SpawnToyRemoteFunction") or m:WaitForChild("SpawnToyRemoteFunction", 5)) or nil
end
local function getSetNetworkOwnerRemote()
    local g = ReplicatedStorage:FindFirstChild("GrabEvents") or ReplicatedStorage:WaitForChild("GrabEvents", 5)
    return g and (g:FindFirstChild("SetNetworkOwner") or g:WaitForChild("SetNetworkOwner", 5)) or nil
end

----------------------------------------------------------------
-- Settings
----------------------------------------------------------------
local PLATE = 10.2
local PLATE_NAME = "PalletLightBrown"
local LADDER_NAME = "LadderLightBrown"
local LADDER_LEN = PLATE * 2
local LADDER_FIX = CFrame.identity
local SEARCH_RADIUS = 120
local FOLLOW_SPEED = 60
local SEG_COUNT = 15
local SEG_SPACING = 0.9 * PLATE
local BODY_H = 1.4 * PLATE
local TRAIL_STEP = 2
local STRIDE = PLATE * 1.2
local ROT_RATE = math.rad(150)
local GRAVITY = 80
local FRONT_DIST = 40
local APPROACH_SPEED = 30
local APPROACH_STOP_DISTANCE = 7
local ANTENNA_REACH_TIME = 0.8
local ANTENNA_LIFT_TIME = 1.15
local ANTENNA_PLACE_TIME = 0.65

local moveSpeed = 30
local turnRateDeg = 70
local TRACK_DISTANCE = 20
local TRACK_MAX_CATCHUP_SPEED = 30
local rad = math.rad

----------------------------------------------------------------
-- レイアウト
----------------------------------------------------------------
local layout = {}
local function scaleCF(cf)
    local p = cf.Position * PLATE
    return CFrame.new(p) * (cf - cf.Position)
end
local function plate(seg, x, y, z, rx, ry, rz)
    local cf = CFrame.new(x, y, z) * CFrame.Angles(rad(rx or 0), rad(ry or 0), rad(rz or 0))
    table.insert(layout, { kind = "plate", seg = seg, cf = scaleCF(cf) })
end
local function tube(seg)
    plate(seg, 0, 0.5, 0)
    plate(seg, 0, -0.5, 0)
    plate(seg, -0.5, 0, 0, 0, 0, 90)
    plate(seg, 0.5, 0, 0, 0, 0, 90)
end
for i = 0, SEG_COUNT - 1 do
    tube(i)
    if i >= 1 then
        for _, s in ipairs({-1, 1}) do
            table.insert(layout, {kind = "leg", seg = i, side = s, base = Vector3.new(s * 0.5, -0.1, 0)})
        end
    end
    if i == 0 then
        local a, p = 35, 0.1
        plate(i, 0, 0.5-p, -0.9, -a)
        plate(i, 0, -0.5+p, -0.9, a)
        plate(i, -0.5+p, 0, -0.9, 0, -a, 90)
        plate(i, 0.5-p, 0, -0.9, 0, a, 90)
        for _, s in ipairs({-1, 1}) do
            table.insert(layout, {kind = "antenna", seg = i, side = s, base = Vector3.new(s * 0.35, 0.5, -0.4)})
        end
    end
    if i == SEG_COUNT - 1 then
        local a, p = 35, 0.1
        plate(i, 0, 0.5-p, 0.9, a)
        plate(i, 0, -0.5+p, 0.9, -a)
        plate(i, -0.5+p, 0, 0.9, 0, a, 90)
        plate(i, 0.5-p, 0, 0.9, 0, -a, 90)
        for _, s in ipairs({-1, 1}) do
            table.insert(layout, {kind = "tailhorn", seg = i, side = s, base = Vector3.new(s * 0.2, 0, 0.8)})
        end
    end
end
local plateItems, ladderItems = {}, {}
for _, item in ipairs(layout) do
    table.insert(item.kind == "plate" and plateItems or ladderItems, item)
end
local NP, NL = #plateItems, #ladderItems

local function ladderLocal(startPos, dir)
    dir = dir.Unit
    local center = startPos + dir * (LADDER_LEN / PLATE / 2)
    local up = Vector3.yAxis
    local axis = up:Cross(dir)
    local rot
    if axis.Magnitude < 1e-4 then
        rot = dir.Y > 0 and CFrame.identity or CFrame.Angles(math.pi, 0, 0)
    else
        rot = CFrame.fromAxisAngle(axis.Unit, math.acos(math.clamp(up:Dot(dir), -1, 1)))
    end
    return scaleCF(CFrame.new(center) * rot) * LADDER_FIX
end

----------------------------------------------------------------
-- 状態
----------------------------------------------------------------
local entries, filterModels, connections = {}, {}, {}
local active, starting, unloaded = false, false, false
local hp, hu, hf = Vector3.zero, Vector3.yAxis, Vector3.new(0, 0, -1)
local trail, segFrames = {}, {}
local curSpeed, curTurn, legPhase = 0, 0, 0
local controlling = false
local held = {}
local tracking = false
local selectedTargetName = nil
local trackingSpeed = 0

local autoApproach = false
local approachTarget = nil
local pickupPhase = "idle"
local pickupClock = 0
local pickupStartCFrame = nil
local pickupRoot = nil

local function getRootPart()
    local character = localPlayer.Character
    if not character then return nil end
    return character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Torso")
end

local function getPlayerList()
    local list = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= localPlayer then
            table.insert(list, player.DisplayName .. " (" .. player.Name .. ")")
        end
    end
    table.sort(list)
    return list
end

local function getPlayerNameFromDisplay(display)
    if not display or display == "" then return nil end
    local startPos = string.find(display, "%(")
    if startPos then return string.sub(display, startPos + 1, -2) end
    return nil
end

local function getSelectedTarget()
    if not selectedTargetName then return nil end
    local player = Players:FindFirstChild(selectedTargetName)
    if not player or player == localPlayer then return nil end
    local character = player.Character
    if not character then return nil end
    local root = character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Torso")
    if not root then return nil end
    return player, character, root
end
local function getMainPart(model)
    return model:FindFirstChild("PyramidOctagon", true)
        or model:FindFirstChild("SquareTaper", true)
        or model:FindFirstChild("SoundPart", true)
        or model:FindFirstChild("Handle", true)
        or model:FindFirstChildWhichIsA("BasePart", true)
end
local function getModelByName(part, name)
    local current = part
    while current and current ~= Workspace do
        if current:IsA("Model") and current.Name == name then return current end
        current = current.Parent
    end
end

----------------------------------------------------------------
-- 軌跡と節フレーム
----------------------------------------------------------------
local function sampleTrail(d)
    local prevP, prevU, acc = hp, hu, 0
    for i = 1, #trail do
        local pt = trail[i]
        local len = (prevP - pt.p).Magnitude
        if acc + len >= d then
            local t = len > 1e-6 and (d - acc) / len or 0
            local u = prevU:Lerp(pt.u, t)
            return prevP:Lerp(pt.p, t), (u.Magnitude > 1e-3 and u.Unit or prevU)
        end
        acc += len
        prevP, prevU = pt.p, pt.u
    end
    return prevP, prevU
end
local function computeFrames()
    for i = 0, SEG_COUNT - 1 do
        local pos, up, fwd
        if i == 0 then
            pos, up, fwd = hp, hu, hf
        else
            local d = i * SEG_SPACING
            pos, up = sampleTrail(d)
            local pf = sampleTrail(math.max(0, d - SEG_SPACING * 0.4))
            local pb = sampleTrail(d + SEG_SPACING * 0.4)
            fwd = pf - pb
            fwd = fwd.Magnitude > 1e-3 and fwd.Unit or hf
        end
        local u = up - fwd * up:Dot(fwd)
        u = u.Magnitude > 1e-3 and u.Unit or hu
        local right = fwd:Cross(u).Unit
        u = right:Cross(fwd)
        segFrames[i] = CFrame.fromMatrix(pos, right, u)
    end
end

----------------------------------------------------------------
-- 触角・足Animation
----------------------------------------------------------------
local function pickupBlend()
    if pickupPhase == "reach" then
        return math.clamp(pickupClock / ANTENNA_REACH_TIME, 0, 1)
    elseif pickupPhase == "lift" then
        return 1
    elseif pickupPhase == "place" or pickupPhase == "riding" then
        return 0
    end
    return 0
end
local function ladderDir(item, t)
    local s = item.side
    if item.kind == "leg" then
        local ph = legPhase - item.seg * 0.65 + (s > 0 and math.pi or 0)
        local lift = math.max(0, math.cos(ph))
        local a = rad(54 + 14 * lift)
        return Vector3.new(s * math.sin(a), -math.cos(a), -0.45 * math.sin(ph))
    elseif item.kind == "antenna" then
        local base = Vector3.new(
            s * (0.45 + 0.15 * math.sin(t * 2.3 + s)) - curTurn * 0.35,
            0.6 + 0.18 * math.sin(t * 3.1 + s * 1.7),
            -0.7 + 0.15 * math.sin(t * 1.7 + s)
        )
        if pickupPhase == "reach" or pickupPhase == "lift" then
            local target = approachTarget or (hp + hf * 5)
            local f = segFrames[0]
            local basePos = (f * CFrame.new(item.base * PLATE)).Position
            local toPlayer = target - basePos
            if toPlayer.Magnitude > 0.1 then
                local sideAxis = f.RightVector
                local reachVector = toPlayer + sideAxis * (s * 5) + hu * 2 + hf * 1.5
                local reachDir = reachVector.Unit
                if pickupPhase == "lift" then
                    local lift = math.clamp(pickupClock / ANTENNA_LIFT_TIME, 0, 1)
                    reachDir = (reachVector + hu * (8 + lift * 12) + sideAxis * (s * 2)).Unit
                end
                local alpha = pickupBlend()
                if pickupPhase == "lift" then alpha = 1 end
                return base:Lerp(reachDir, alpha).Unit
            end
        elseif pickupPhase == "place" then
            local returnAlpha = math.clamp(pickupClock / ANTENNA_PLACE_TIME, 0, 1)
            local target = Vector3.new(s * 0.65, 0.95, -0.25)
            return base:Lerp(target, returnAlpha).Unit
        end
        return base
    else
        return Vector3.new(s * 0.35 + 0.12 * math.sin(t * 2 + s) + curTurn * 0.2,
            0.1 + 0.08 * math.sin(t * 2.7 + s), 0.9)
    end
end
local function targetFor(item, t)
    local f = segFrames[item.seg]
    if item.kind == "plate" then return f * item.cf end
    return f * ladderLocal(item.base, ladderDir(item, t))
end

----------------------------------------------------------------
-- パーツ検知・物理
----------------------------------------------------------------
local function spawnToys(countPlate, countLadder)
    local root = getRootPart()
    if not root then return false end
    local spawnToyRF = getSpawnToyRF()
    if not spawnToyRF then
        Library:Notify({Title="Centipede", Description="Toy remote not found", Time=3})
        return false
    end
    local baseCF = root.CFrame * CFrame.new(0, 4, -10)
    Library:Notify({Title="Centipede", Description=string.format("Auto spawning %d pallets and %d ladders...", countPlate, countLadder), Time=2})
    for i = 1, countPlate do
        local col = (i - 1) % 8
        local row = math.floor((i - 1) / 8)
        local offset = CFrame.new((col - 3.5) * 3.2, row * 2.0, 0)
        pcall(function()
            spawnToyRF:InvokeServer(PLATE_NAME, baseCF * offset, Vector3.new(0, 0, 0))
        end)
        if i % 4 == 0 then task.wait() end
    end
    task.wait(0.15)
    for i = 1, countLadder do
        local col = (i - 1) % 8
        local row = math.floor((i - 1) / 8)
        local offset = CFrame.new((col - 3.5) * 3.2, row * 2.0 + 0.6, 6)
        pcall(function()
            spawnToyRF:InvokeServer(LADDER_NAME, baseCF * offset, Vector3.new(0, 0, 0))
        end)
        if i % 4 == 0 then task.wait() end
    end
    task.wait(0.5)
    return true
end

local function collect(needs, timeout)
    local found, seen = {}, {}
    for name in pairs(needs) do found[name] = {} end
    local function done()
        for name, n in pairs(needs) do if #found[name] < n then return false end end
        return true
    end
    local setNetworkOwnerRemote = getSetNetworkOwnerRemote()
    local deadline = os.clock() + (timeout or 20)
    while os.clock() < deadline and not done() do
        local root = getRootPart()
        if root then
            for _, part in ipairs(Workspace:GetPartBoundsInRadius(root.Position, SEARCH_RADIUS)) do
                for name, n in pairs(needs) do
                    if #found[name] < n then
                        local model = getModelByName(part, name)
                        if model and not seen[model] then
                            local mainPart = getMainPart(model)
                            if mainPart and mainPart:IsDescendantOf(Workspace) then
                                seen[model] = true
                                if setNetworkOwnerRemote then
                                    pcall(function() setNetworkOwnerRemote:FireServer(mainPart, mainPart.CFrame) end)
                                end
                                table.insert(found[name], {model = model, part = mainPart})
                            end
                        end
                    end
                end
            end
        end
        if not done() then task.wait(0.05) end
    end
    return found
end
local function setupPhysics(part)
    part.CanCollide, part.CanTouch, part.CanQuery = false, false, true
    local bv = part:FindFirstChild("ToyBoxForce") or Instance.new("BodyVelocity")
    bv.Name = "ToyBoxForce"
    bv.MaxForce = Vector3.new(1, 1, 1) * 1e8
    bv.Parent = part
    local bg = part:FindFirstChild("ToyBoxGyro") or Instance.new("BodyGyro")
    bg.Name = "ToyBoxGyro"
    bg.MaxTorque = Vector3.new(1, 1, 1) * 1e8
    bg.P, bg.D = 200000, 2000
    bg.Parent = part
    return bv, bg
end
local function updateCentipede()
    local t = os.clock()
    for _, entry in ipairs(entries) do
        local part = entry.part
        if part and part.Parent then
            local target = targetFor(entry.item, t)
            if (target.Position - part.Position).Magnitude > 50 then
                pcall(function()
                    part.CFrame = target
                    part.AssemblyLinearVelocity = Vector3.zero
                    part.AssemblyAngularVelocity = Vector3.zero
                end)
            else
                pcall(function()
                    if entry.bv and entry.bv.Parent then entry.bv.Velocity = (target.Position - part.Position) * FOLLOW_SPEED end
                    if entry.bg and entry.bg.Parent then entry.bg.CFrame = target end
                end)
            end
        end
    end
end

----------------------------------------------------------------
-- 地形判定
----------------------------------------------------------------
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true
rayParams.RespectCanCollide = true
local function rebuildFilter()
    local list = table.clone(filterModels)
    for _, p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(list, p.Character) end end
    rayParams.FilterDescendantsInstances = list
end
local function ray(origin, dir) return Workspace:Raycast(origin, dir, rayParams) end
local function alignTo(n, maxAngle)
    local ang = math.acos(math.clamp(hu:Dot(n), -1, 1))
    if ang < 1e-3 then return end
    local axis = hu:Cross(n)
    if axis.Magnitude < 1e-4 then axis = hf:Cross(hu) end
    local rot = CFrame.fromAxisAngle(axis.Unit, math.min(ang, maxAngle))
    hu = rot:VectorToWorldSpace(hu).Unit
    hf = rot:VectorToWorldSpace(hf)
    hf = (hf - hu * hf:Dot(hu)).Unit
end
local function isDown(...)
    for _, k in ipairs({...}) do if held[k] then return true end end
    return false
end
local function axisVal(pos, neg) return (pos and 1 or 0) - (neg and 1 or 0) end

----------------------------------------------------------------
-- 触角でPlayerを持ち上げてHead上へ移動
----------------------------------------------------------------
local function updatePickup(dt)
    if pickupPhase == "idle" or pickupPhase == "riding" then return end
    local root = pickupRoot or getRootPart()
    if not root or not root.Parent then pickupPhase = "idle"; return end
    pickupClock += dt

    if pickupPhase == "reach" then
        if pickupClock >= ANTENNA_REACH_TIME then
            pickupPhase = "lift"
            pickupClock = 0
            pickupStartCFrame = root.CFrame
        end
    elseif pickupPhase == "lift" then
        local alpha = math.clamp(pickupClock / ANTENNA_LIFT_TIME, 0, 1)
        alpha = alpha * alpha * (3 - 2 * alpha)
        local right = hf:Cross(hu).Unit
        local targetPos = hp + hu * (PLATE * 0.5 + 4)
        local targetCF = CFrame.fromMatrix(targetPos, right, hu)
        if pickupStartCFrame then
            root.CFrame = pickupStartCFrame:Lerp(targetCF, alpha)
        else
            root.CFrame = targetCF
        end
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        if alpha >= 1 then
            pickupPhase = "place"
            pickupClock = 0
        end
    elseif pickupPhase == "place" then
        local right = hf:Cross(hu).Unit
        local targetPos = hp + hu * (PLATE * 0.5 + 4)
        root.CFrame = CFrame.fromMatrix(targetPos, right, hu)
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        if pickupClock >= ANTENNA_PLACE_TIME then
            pickupPhase = "riding"
            pickupClock = 0
            approachTarget = nil
            autoApproach = false
        end
    end
end

local function stepHead(dt)
    local KC = Enum.KeyCode
    local fw = (isDown(KC.W, KC.Up) and 1 or 0) - (isDown(KC.S, KC.Down) and 1 or 0)
    local brake = isDown(KC.S, KC.Down)
    local turn = axisVal(isDown(KC.A, KC.Left), isDown(KC.D, KC.Right))
    trackingSpeed = 0

    if UserInputService.TouchEnabled and not tracking and not autoApproach and pickupPhase == "riding" then
        local character = localPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            local md = humanoid.MoveDirection
            md = md - hu * md:Dot(hu)
            if md.Magnitude > 0.1 then
                md = md.Unit
                local right = hf:Cross(hu).Unit
                fw = math.clamp(md:Dot(hf), -1, 1)
                turn = math.clamp(-md:Dot(right), -1, 1)
                brake = false
            else
                fw, turn = 0, 0
            end
        end
    end

    if not tracking then
        if isDown(KC.E) then moveSpeed = math.clamp(moveSpeed + 60 * dt, 10, 200) end
        if isDown(KC.Q) then moveSpeed = math.clamp(moveSpeed - 60 * dt, 10, 200) end
    end

    if tracking then
        local targetPlayer, targetCharacter, targetRoot = getSelectedTarget()
        if not targetRoot then
            tracking = false
            trackingSpeed = 0
            curSpeed = 0
            Library:Notify({Title = "Centipede Tracking", Description = "Target not found, tracking stopped", Time = 3})
        else
            local followPosition = (targetRoot.CFrame * CFrame.new(0, 0, TRACK_DISTANCE)).Position
            local delta = followPosition - hp
            delta = delta - hu * delta:Dot(hu)
            local distance = delta.Magnitude
            local velocity = targetRoot.AssemblyLinearVelocity
            local horizontalVelocityVector = Vector3.new(velocity.X, 0, velocity.Z)
            local horizontalVelocity = horizontalVelocityVector.Magnitude
            local targetHumanoid = targetCharacter:FindFirstChildOfClass("Humanoid")
            local measuredSpeed = horizontalVelocity
            if targetHumanoid and targetHumanoid.MoveDirection.Magnitude > 0.05 then
                measuredSpeed = math.max(measuredSpeed, targetHumanoid.WalkSpeed * targetHumanoid.MoveDirection.Magnitude)
                if horizontalVelocityVector.Magnitude < 0.1 then
                    horizontalVelocityVector = targetHumanoid.MoveDirection * measuredSpeed
                end
            end
            local direction = nil
            if distance > 2.5 then
                trackingSpeed = math.max(measuredSpeed, math.min(TRACK_MAX_CATCHUP_SPEED, distance * 2))
                direction = delta.Unit
            else
                trackingSpeed = measuredSpeed
                if horizontalVelocityVector.Magnitude > 0.1 then
                    direction = horizontalVelocityVector.Unit
                end
            end
            if direction then
                local angle = math.atan2(hu:Dot(hf:Cross(direction)), hf:Dot(direction))
                local rotation = math.clamp(angle, -ROT_RATE * dt, ROT_RATE * dt)
                hf = CFrame.fromAxisAngle(hu, rotation):VectorToWorldSpace(hf)
                fw, turn, brake = 1, 0, false
            else
                fw, turn, brake = 0, 0, true
            end
        end
    elseif autoApproach and approachTarget then
        local delta = approachTarget - hp
        delta = delta - hu * delta:Dot(hu)
        if delta.Magnitude <= APPROACH_STOP_DISTANCE then
            autoApproach = false
            pickupPhase = "reach"
            pickupClock = 0
            pickupRoot = getRootPart()
            pickupStartCFrame = pickupRoot and pickupRoot.CFrame or nil
            fw, turn, brake = 0, 0, true
        else
            local direction = delta.Unit
            local angle = math.atan2(hu:Dot(hf:Cross(direction)), hf:Dot(direction))
            local rotation = math.clamp(angle, -ROT_RATE * dt, ROT_RATE * dt)
            hf = CFrame.fromAxisAngle(hu, rotation):VectorToWorldSpace(hf)
            fw, turn, brake = 1, 0, false
        end
    end

    local targetSpeed = tracking and trackingSpeed or (autoApproach and APPROACH_SPEED or (brake and 0 or fw * moveSpeed))
    curSpeed += (targetSpeed - curSpeed) * math.clamp(dt * (brake and 8 or 3), 0, 1)
    curTurn += (turn * rad(turnRateDeg) - curTurn) * math.clamp(dt * 6, 0, 1)
    hf = CFrame.fromAxisAngle(hu, curTurn * dt):VectorToWorldSpace(hf)

    rebuildFilter()
    local H = BODY_H
    local look = H + PLATE * 1.2
    local targetN, stepLimit = nil, math.huge
    local hitMid = ray(hp, hf * look)
    local hitLow = ray(hp - hu * (H * 0.7), hf * look)
    local hitF = hitMid
    if hitMid and hitLow then hitF = hitMid.Distance < hitLow.Distance and hitMid or hitLow elseif hitLow then hitF = hitLow end
    if hitF and hitF.Normal:Dot(hu) < 0.9 and hitF.Normal:Dot(hf) < -0.2 then
        targetN = hitF.Normal
        stepLimit = math.max(0, (hp - hitF.Position):Dot(hitF.Normal) - H)
    end
    local gDown = ray(hp + hu * 2, -hu * (H * 2.4))
    local ahead = hp + hf * (H * 0.8)
    local gAhead = ray(ahead + hu * 2, -hu * (H * 2.4))
    if not targetN then
        if gAhead then
            targetN = gAhead.Normal
            if gDown then
                local sum = gAhead.Normal + gDown.Normal
                if sum.Magnitude > 0.1 then targetN = sum.Unit end
            end
        elseif gDown then
            local edge = ray(ahead - hu * (H * 1.2), -hf * (H * 1.5))
            targetN = (edge and edge.Normal:Dot(hf) > 0.3) and edge.Normal or gDown.Normal
        end
    end
    if targetN then alignTo(targetN, ROT_RATE * dt) end

    local step = math.min(curSpeed * dt, stepLimit)
    if step > 0 then hp += hf * step end
    local gSnap = ray(hp + hu * 2, -hu * (H * 2.4))
    if gSnap then
        hp = hp:Lerp(gSnap.Position + hu * H, math.clamp(dt * 12, 0, 1))
    else
        hp += Vector3.new(0, -GRAVITY * dt, 0)
        alignTo(Vector3.yAxis, ROT_RATE * dt * 0.5)
    end

    local last = trail[1]
    if not last or (hp - last.p).Magnitude >= TRAIL_STEP then
        table.insert(trail, 1, {p = hp, u = hu})
        local maxN = math.ceil((SEG_COUNT * SEG_SPACING + SEG_SPACING * 2) / TRAIL_STEP) + 8
        while #trail > maxN do table.remove(trail) end
    end
    legPhase += (math.abs(curSpeed) * dt / STRIDE) * 2 * math.pi

    local root = getRootPart()
    if root and not tracking then
        if pickupPhase == "riding" then
            local right = hf:Cross(hu).Unit
            root.CFrame = CFrame.fromMatrix(hp + hu * (PLATE * 0.5 + 4), right, hu)
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end
    end
    updatePickup(dt)
end

----------------------------------------------------------------
-- HUD
----------------------------------------------------------------
local function make(class, props, parent)
    local inst = Instance.new(class)
    for k, v in pairs(props) do inst[k] = v end
    inst.Parent = parent
    return inst
end
local gui = Instance.new("ScreenGui")
gui.Name = "ToyBoxCentipedeHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Enabled = false
pcall(function() gui.Parent = (gethui and gethui()) or localPlayer:WaitForChild("PlayerGui", 5) end)
if not gui.Parent then pcall(function() gui.Parent = localPlayer:WaitForChild("PlayerGui", 5) end) end
local HUD_COLOR = Color3.fromRGB(255, 200, 120)
local statusLabel = make("TextLabel", {
    Size = UDim2.fromOffset(700, 24), Position = UDim2.new(0, 20, 1, -50),
    BackgroundTransparency = 1, Text = "", TextColor3 = HUD_COLOR,
    Font = Enum.Font.Code, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left,
}, gui)
local helpLabel = make("TextLabel", {
    Size = UDim2.fromOffset(540, 86), Position = UDim2.new(0, 20, 0, 20),
    BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.6,
    Text = "WASD/Phone stick: Move  Q/E: Speed\nT: Control ON/OFF  R: Stop control\nTracking: 20 studs behind selected player",
    TextColor3 = HUD_COLOR, Font = Enum.Font.Code, TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
}, gui)
make("UICorner", {CornerRadius = UDim.new(0, 6)}, helpLabel)
make("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingTop = UDim.new(0, 6)}, helpLabel)

----------------------------------------------------------------
-- 操作
----------------------------------------------------------------
local function stopControl()
    controlling = false
    autoApproach = false
    approachTarget = nil
    pickupPhase = "idle"
    pickupClock = 0
    pickupRoot = nil
    pickupStartCFrame = nil
    table.clear(held)
    curSpeed, curTurn = 0, 0
    gui.Enabled = false
end

local function startControl()
    if controlling then return end
    if not active then
        Library:Notify({Title = "Centipede", Description = "Enable the centipede first to assemble it", Time = 3})
        return
    end
    local root = getRootPart()
    if not root then return end
    tracking = false
    approachTarget = root.Position
    autoApproach = true
    pickupPhase = "idle"
    pickupClock = 0
    pickupRoot = root
    controlling = true
    table.clear(held)
    gui.Enabled = true
    local char = localPlayer.Character
    if char then
        for _, d in ipairs(char:GetDescendants()) do
            if d:IsA("BasePart") then d.CanCollide = false; d.CanTouch = false; d.CanQuery = false end
        end
    end
end

local function toggleControl()
    if controlling then stopControl() else startControl() end
end

local function stopTracking()
    tracking = false
    trackingSpeed = 0
    curSpeed, curTurn = 0, 0
end

local function startTracking()
    if not active then
        Library:Notify({Title = "Centipede Tracking", Description = "Assemble the centipede first", Time = 3})
        return
    end
    local player = getSelectedTarget()
    if not player then
        Library:Notify({Title = "Centipede Tracking", Description = "Select a tracking target first", Time = 3})
        return
    end
    stopControl()
    tracking = true
    autoApproach = false
    approachTarget = nil
    pickupPhase = "idle"
    pickupClock = 0
    pickupRoot = nil
    curSpeed, curTurn, trackingSpeed = 0, 0, 0
    Library:Notify({Title = "Centipede Tracking", Description = player.DisplayName .. " - tracking from 20 studs behind", Time = 3})
end

local function toggleTracking()
    if tracking then
        stopTracking()
        Library:Notify({Title = "Centipede Tracking", Description = "Tracking stopped", Time = 2})
    else
        startTracking()
    end
end

----------------------------------------------------------------
-- Cliffテレポート機能
----------------------------------------------------------------
local function teleportToCliff()
    if not active then
        Library:Notify({Title = "Centipede", Description = "Centipede is not enabled", Time = 3})
        return
    end
    stopControl()
    stopTracking()
    hp = Vector3.new(560.07, 163.34, 129.67)
    hu = Vector3.yAxis
    hf = Vector3.new(0, 0, -1)
    table.clear(trail)
    local n = math.ceil((SEG_COUNT * SEG_SPACING + SEG_SPACING * 2) / TRAIL_STEP) + 8
    for k = 1, n do
        local p = hp - hf * (TRAIL_STEP * k)
        local gRay = ray(p + Vector3.new(0, 40, 0), Vector3.new(0, -400, 0))
        if gRay then p = Vector3.new(p.X, gRay.Position.Y + BODY_H, p.Z) end
        table.insert(trail, {p = p, u = Vector3.yAxis})
    end
    computeFrames()
    local t = os.clock()
    for _, entry in ipairs(entries) do
        local target = targetFor(entry.item, t)
        pcall(function()
            entry.part.CFrame = target
            entry.part.AssemblyLinearVelocity = Vector3.zero
            entry.part.AssemblyAngularVelocity = Vector3.zero
            if entry.bv then entry.bv.Velocity = Vector3.zero end
            if entry.bg then entry.bg.CFrame = target end
        end)
    end
    Library:Notify({Title = "Centipede", Description = "Teleported to cliff (560.07, 163.34, 129.67)", Time = 3})
end

----------------------------------------------------------------
-- 入力
----------------------------------------------------------------
local ACTION_NAME = "ToyBoxCentipedeKeys"
local moveKeySet = {
    [Enum.KeyCode.W]=true, [Enum.KeyCode.A]=true, [Enum.KeyCode.S]=true, [Enum.KeyCode.D]=true,
    [Enum.KeyCode.Up]=true, [Enum.KeyCode.Down]=true, [Enum.KeyCode.Left]=true, [Enum.KeyCode.Right]=true,
    [Enum.KeyCode.Q]=true, [Enum.KeyCode.E]=true,
}
local function onAction(_, state, input)
    local key = input.KeyCode
    if key == Enum.KeyCode.T then if state == Enum.UserInputState.Begin then toggleControl() end; return Enum.ContextActionResult.Sink end
    if key == Enum.KeyCode.R then
        if state == Enum.UserInputState.Begin then
            if controlling then stopControl() elseif tracking then stopTracking() end
        end
        return Enum.ContextActionResult.Sink
    end
    if not controlling then return Enum.ContextActionResult.Pass end
    if moveKeySet[key] then
        if state == Enum.UserInputState.Begin then held[key] = true
        elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then held[key] = nil end
        return Enum.ContextActionResult.Sink
    end
    return Enum.ContextActionResult.Pass
end
local bindKeys = {Enum.KeyCode.T, Enum.KeyCode.R}
for k in pairs(moveKeySet) do table.insert(bindKeys, k) end
pcall(function()
    ContextActionService:BindActionAtPriority(ACTION_NAME, onAction, false, Enum.ContextActionPriority.High.Value, table.unpack(bindKeys))
end)

----------------------------------------------------------------
-- Mainループ
----------------------------------------------------------------
table.insert(connections, RunService.Heartbeat:Connect(function(dt)
    if not active then return end
    if controlling or tracking then stepHead(dt) end
    computeFrames()
    updateCentipede()
    local tilt = math.deg(math.acos(math.clamp(hu.Y, -1, 1)))
    local modeText = tracking and "Tracking" or (autoApproach and "Approaching" or (pickupPhase == "reach" and "Grabbing with antennae" or (pickupPhase == "lift" and "Lifting" or (pickupPhase == "place" and "Moving overhead" or (controlling and "Controlling" or "Idle")))))
    statusLabel.Text = string.format("%s | SPD %d | Tilt %d° | Set speed %d", modeText, math.floor(math.abs(curSpeed)+0.5), math.floor(tilt+0.5), math.floor(moveSpeed+0.5))
end))

----------------------------------------------------------------
-- Stop・削除・作成
----------------------------------------------------------------
local function stopHold()
    stopControl()
    stopTracking()
    active = false
    for _, entry in ipairs(entries) do
        pcall(function()
            local part = entry.part
            if part and part.Parent then
                part.CanCollide = true
                part.CanTouch = true
                part.CanQuery = true
                part.AssemblyLinearVelocity = Vector3.zero
                part.AssemblyAngularVelocity = Vector3.zero
            end
        end)
        pcall(function() if entry.bv then entry.bv:Destroy() end; if entry.bg then entry.bg:Destroy() end end)
    end
    table.clear(entries)
    table.clear(filterModels)
end
local function removeAll()
    local models = {}
    for _, entry in ipairs(entries) do table.insert(models, entry.model) end
    stopHold()
    local destroyToyRemote = getDestroyToyRemote()
    for _, model in ipairs(models) do
        if model and model.Parent then
            if destroyToyRemote then pcall(function() destroyToyRemote:FireServer(model) end) end
            task.wait(0.03)
        end
    end
end
local function initHead()
    local root = getRootPart()
    if not root then return false end
    local _, yaw = root.CFrame:ToOrientation()
    hf = CFrame.Angles(0, yaw, 0).LookVector
    hu = Vector3.yAxis
    hp = root.Position + hf * FRONT_DIST + Vector3.new(0, BODY_H, 0)
    rebuildFilter()
    local hit = ray(hp + Vector3.new(0, 40, 0), Vector3.new(0, -400, 0))
    if hit then hp = hit.Position + Vector3.new(0, BODY_H, 0) end
    table.clear(trail)
    local n = math.ceil((SEG_COUNT * SEG_SPACING + SEG_SPACING * 2) / TRAIL_STEP) + 8
    for k = 1, n do
        local p = hp - hf * (TRAIL_STEP * k)
        local g = ray(p + Vector3.new(0, 40, 0), Vector3.new(0, -400, 0))
        if g then p = Vector3.new(p.X, g.Position.Y + BODY_H, p.Z) end
        table.insert(trail, {p = p, u = Vector3.yAxis})
    end
    curSpeed, curTurn, legPhase = 0, 0, 0
    pickupPhase, pickupClock, autoApproach, approachTarget = "idle", 0, false, nil
    tracking, trackingSpeed = false, 0
    return true
end
local function createAll()
    stopHold()
    if not getRootPart() then return false end
    local pre = collect({[PLATE_NAME]=NP, [LADDER_NAME]=NL}, 3)
    local haveP, haveL = #pre[PLATE_NAME], #pre[LADDER_NAME]
    local needP = math.max(0, NP - haveP)
    local needL = math.max(0, NL - haveL)
    if needP > 0 or needL > 0 then
        spawnToys(needP + 2, needL + 2)
    end
    local found = collect({[PLATE_NAME]=NP, [LADDER_NAME]=NL}, 20)
    local gotP, gotL = #found[PLATE_NAME], #found[LADDER_NAME]
    if gotP < NP or gotL < NL then
        Library:Notify({Title="Centipede", Description=string.format("Not enough: Pallets %d/%d Ladders %d/%d (after auto spawn)", gotP, NP, gotL, NL), Time=4})
        return false
    end
    for _, list in pairs(found) do for _, f in ipairs(list) do table.insert(filterModels, f.model) end end
    if not initHead() then return false end
    computeFrames()
    local t = os.clock()
    local function attach(list, items)
        for index, f in ipairs(list) do
            local item = items[index]
            local target = targetFor(item, t)
            pcall(function()
                for _, d in ipairs(f.model:GetDescendants()) do
                    if d:IsA("BasePart") then d.CanCollide=false; d.CanTouch=false; d.CanQuery=true end
                end
            end)
            local bv, bg
            pcall(function()
                bv, bg = setupPhysics(f.part)
                bv.Velocity = (target.Position - f.part.Position) * FOLLOW_SPEED
                bg.CFrame = target
            end)
            table.insert(entries, {model=f.model, part=f.part, item=item, bv=bv, bg=bg})
        end
    end
    attach(found[PLATE_NAME], plateItems)
    attach(found[LADDER_NAME], ladderItems)
    active = true
    return true
end
local function startHold()
    if starting then return false end
    starting = true
    local ok, result = pcall(createAll)
    starting = false
    return ok and result
end
-- Centipedeだけ止める（GalaxyのMenuは消さないよ）
local function unload()
    if unloaded then return end
    unloaded = true
    stopHold()
    for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
    table.clear(connections)
    pcall(function() ContextActionService:UnbindAction(ACTION_NAME) end)
    pcall(function() gui:Destroy() end)
    genv.__ToyBoxCentipede.Unload = nil
end
genv.__ToyBoxCentipede.Unload = unload

----------------------------------------------------------------
-- GalaxyのCentipedeタブにボタンを作る
----------------------------------------------------------------
local function safe(fn) local ok, r = pcall(fn) if ok then return r end end
local g = KumoTab:AddLeftGroupbox("Centipede Control", "bug")
safe(function() return g:AddLabel(string.format("Need: %d pallets + %d ladders (auto spawn if missing)", NP, NL)) end)
safe(function() return g:AddLabel("PC: WASD / Phone: joystick / Q/E: Speed") end)

local targetDropdown = safe(function()
    return g:AddDropdown("GalaxyCentipedeTarget", {
        Text = "Select Tracking Target",
        Default = "",
        Values = getPlayerList(),
        Callback = function(value)
            selectedTargetName = getPlayerNameFromDisplay(value)
        end,
    })
end)

local function updatePlayerList()
    if targetDropdown then
        pcall(function() targetDropdown:SetValues(getPlayerList()) end)
    end
end
table.insert(connections, Players.PlayerAdded:Connect(function()
    task.wait(0.5)
    updatePlayerList()
end))
table.insert(connections, Players.PlayerRemoving:Connect(function(player)
    if selectedTargetName == player.Name then
        selectedTargetName = nil
        if tracking then stopTracking() end
    end
    task.wait(0.2)
    updatePlayerList()
end))
task.spawn(function()
    task.wait(1)
    updatePlayerList()
end)
safe(function()
    return g:AddToggle("GalaxyCentipedeToggle", {
        Text = "Enable Centipede (Assemble)", Default = false,
        Callback = function(on)
            if on then
                task.spawn(function()
                    local ok = startHold()
                    if not ok and Library.Toggles and Library.Toggles.GalaxyCentipedeToggle then
                        pcall(function() Library.Toggles.GalaxyCentipedeToggle:SetValue(false) end)
                    end
                end)
            else stopHold() end
        end,
    })
end)
safe(function() return g:AddButton({Text="Control ON/OFF (approach and lift with antennae)", Func=function() toggleControl() end}) end)
safe(function() return g:AddButton({Text="Track Selected Player ON/OFF (20 studs behind)", Func=function() toggleTracking() end}) end)
safe(function() return g:AddButton({Text="Cliff", Func=function() teleportToCliff() end}) end)
safe(function() return g:AddButton({Text="Re-place Here", Func=function() if active then stopControl(); initHead() end end}) end)
safe(function() return g:AddButton({Text="Delete Pallets and Ladders", Func=function() task.spawn(removeAll) end}) end)
end

-- Rocket Launch（ResonanceのExplosionsから持ってきたよ）
do
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local RunService = game:GetService("RunService")
	local Workspace = game:GetService("Workspace")
	local LocalPlayer = Players.LocalPlayer

	local function safe(fn) local ok, r = pcall(fn) if ok then return r end end
	local function notify(text) pcall(function() Library:Notify({ Title = "Rocket Launch", Description = text, Time = 3 }) end) end

	-- リモートは使うときに探す（無いゲームでもAnti-Fall）
	local function getRemote(folderName, remoteName)
		local folder = ReplicatedStorage:FindFirstChild(folderName)
		if not folder then folder = ReplicatedStorage:WaitForChild(folderName, 2) end
		if not folder then return nil end
		return folder:FindFirstChild(remoteName) or folder:WaitForChild(remoteName, 2)
	end

	local function myRoot()
		local char = LocalPlayer.Character
		return char and char:FindFirstChild("HumanoidRootPart")
	end

	-- おもちゃを出す（ResonanceのSpawnToyの簡略版）
	local spawning = false
	local function spawnToy(toyName)
		if spawning then return nil end
		local root = myRoot()
		if not root then return nil end
		local spawnRemote = getRemote("MenuToys", "SpawnToyRemoteFunction")
		if not spawnRemote then return nil end
		local toysFolder = Workspace:FindFirstChild(LocalPlayer.Name .. "SpawnedInToys")
			or Workspace:WaitForChild(LocalPlayer.Name .. "SpawnedInToys", 2)
		if not toysFolder then return nil end
		-- 出せるようになるまで少し待つ
		local canSpawn = LocalPlayer:FindFirstChild("CanSpawnToy")
		if canSpawn and canSpawn.Value == false then
			local t0 = tick()
			while canSpawn.Value == false and tick() - t0 < 3 do task.wait() end
		end
		spawning = true
		local model = nil
		local conn = toysFolder.ChildAdded:Connect(function(child)
			if child.Name == toyName and not model then model = child end
		end)
		local spawnCF = CFrame.new((root.CFrame + Vector3.new(0, 15, 0)).Position) + Vector3.new(0, 0, 20)
		local rotation = Vector3.zero
		local orient = Workspace:FindFirstChild("RotateOrientPart")
		if orient then rotation = orient.Rotation end
		task.spawn(function() pcall(function() spawnRemote:InvokeServer(toyName, spawnCF, rotation) end) end)
		local t0 = tick()
		while not model and tick() - t0 < 1.3 do RunService.Heartbeat:Wait() end
		if conn then conn:Disconnect() end
		spawning = false
		return model
	end

	local function destroyToy(model)
		if model and model:IsA("Model") then
			local remote = getRemote("MenuToys", "DestroyToy")
			if remote then pcall(function() remote:FireServer(model) end) end
		end
	end

	-- 部品の持ち主になる（ResonanceのSNOの簡略版）
	local function ownPart(part)
		if not part or not part:IsA("BasePart") or not part.Parent then return false end
		local ok, owner = pcall(function() return part:GetNetworkOwner() end)
		if ok and owner == LocalPlayer then return true end
		local remote = getRemote("GrabEvents", "SetNetworkOwner")
		if not remote then return false end
		local t0 = tick()
		while part.Parent and tick() - t0 < 0.65 do
			pcall(function() remote:FireServer(part, part.CFrame) end)
			RunService.Heartbeat:Wait()
			local ok2, owner2 = pcall(function() return part:GetNetworkOwner() end)
			if ok2 and owner2 == LocalPlayer then return true end
		end
		local ok3, owner3 = pcall(function() return part:GetNetworkOwner() end)
		return ok3 and owner3 == LocalPlayer
	end

	-- 爆発する部品を種類ごとに探す
	local function getParts(model, toyName)
		local hitbox, wedge
		if toyName == "BombMissile" or toyName == "FireworkMissile" then
			hitbox = model:WaitForChild("PartHitDetector", 0.15)
			wedge = hitbox and model:WaitForChild("Wedge", 0.15)
		elseif toyName == "BombDarkMatter" then
			hitbox = model:WaitForChild("PartHitDetector", 0.15)
			wedge = hitbox and model:WaitForChild("Spinner", 0.15)
		elseif toyName == "BombBalloon" then
			hitbox = model:WaitForChild("Balloon", 0.15)
			wedge = hitbox
		elseif toyName == "BallSnowball" then
			hitbox = model:WaitForChild("SnowRagdollPart", 0.15)
			wedge = hitbox and model:WaitForChild("SoundPart", 0.15)
		end
		return hitbox, wedge
	end

	-- ロケットを発射して相手のところで爆発させる（ResonanceのExplodeMissile）
	local function explodeMissile(targetRoot, toyName, count)
		if not myRoot() or not targetRoot then return false end
		count = count or 1
		local models = {}
		for _ = 1, count do
			local model = spawnToy(toyName)
			if model then
				local hitbox, wedge = getParts(model, toyName)
				if hitbox and wedge and ownPart(wedge) then
					-- 空高くへFling
					local bp = Instance.new("BodyPosition")
					bp.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
					bp.Position = Vector3.new(math.random(-1000, 1000), 1000000, math.random(-1000, 1000))
					bp.Parent = wedge
					table.insert(models, model)
				else
					destroyToy(model)
				end
			end
		end
		if #models == 0 then return false end
		local explodeRemote = getRemote("BombEvents", "BombExplode")
		for _, model in ipairs(models) do
			local hitbox, wedge = getParts(model, toyName)
			if hitbox and wedge then
				if toyName ~= "BallSnowball" then
					if explodeRemote then
						pcall(function()
							explodeRemote:FireServer({ Hitbox = hitbox, PositionPart = targetRoot }, targetRoot.Position)
						end)
					end
				else
					-- Snowballは相手のところへ置いて当てる
					local oldPos = hitbox.Position
					for _ = 1, 2 do
						for _, child in ipairs(model:GetChildren()) do
							if child:IsA("BasePart") then
								child.CanCollide = false
								child.CanTouch = true
								child.Position = targetRoot.Position
							end
						end
						hitbox.Velocity = Vector3.new(0, 5, 0)
						RunService.Heartbeat:Wait()
					end
					pcall(function() hitbox.Position = oldPos end)
				end
			end
			task.delay(0.25, destroyToy, model)
		end
		return true
	end

	-- 箱とUIを作る
	local Box = FunTab:AddLeftGroupbox("Rocket Launch", "bomb")

	local selectedName = nil
	local toyKinds = {
		["Missile"] = "BombMissile",
		["Dark Matter"] = "BombDarkMatter",
		["Balloon Bomb"] = "BombBalloon",
		["Snowball"] = "BallSnowball",
		["Firework Missile"] = "FireworkMissile",
	}
	local selectedToy = "BombMissile"
	local fireCount = 1
	local autoOn = false

	local function playerList()
		local list = {}
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LocalPlayer then table.insert(list, p.DisplayName .. " @" .. p.Name) end
		end
		if #list == 0 then table.insert(list, "No players") end
		return list
	end
	local function extractName(display)
		if not display or display == "No players" then return nil end
		return display:match("@(.+)$")
	end

	local targetDD = safe(function()
		return Box:AddDropdown("GalaxyFunRocketTarget", {
			Text = "Select Target",
			Values = playerList(),
			Default = 1,
			Callback = function(value)
				selectedName = extractName(value)
			end,
		})
	end)
	selectedName = extractName(playerList()[1])
	local function refreshDropdown()
		if targetDD then pcall(function() targetDD:SetValues(playerList()) end) end
	end
	Players.PlayerAdded:Connect(function() task.wait(1) refreshDropdown() end)
	Players.PlayerRemoving:Connect(function() task.wait(1) refreshDropdown() end)

	safe(function() return Box:AddDivider() end)
	safe(function()
		return Box:AddDropdown("GalaxyFunRocketType", {
			Text = "Explosion Type",
			Values = { "Missile", "Dark Matter", "Balloon Bomb", "Snowball", "Firework Missile" },
			Default = 1,
			Callback = function(value)
				if toyKinds[value] then selectedToy = toyKinds[value] end
			end,
		})
	end)
	safe(function()
		return Box:AddSlider("GalaxyFunRocketCount", {
			Text = "How many to fire at once",
			Default = 1,
			Min = 1,
			Max = 17,
			Rounding = 0,
			Callback = function(value) fireCount = value end,
		})
	end)
	safe(function() return Box:AddLabel("Only go above 8 if you have the 'Raised Toys Limit' gamepass!", true) end)
	safe(function() return Box:AddDivider() end)

	local function fireAtSelected()
		local target = selectedName and Players:FindFirstChild(selectedName)
		local char = target and target.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not root or not hum or hum.Health <= 0 then
			notify("Select a target first")
			return
		end
		notify(target.DisplayName .. " - firing!")
		explodeMissile(root, selectedToy, fireCount)
	end

	safe(function()
		return Box:AddButton({
			Text = "Fire",
			Func = function() task.spawn(fireAtSelected) end,
		})
	end)
	safe(function()
		return Box:AddToggle("GalaxyFunRocketAuto", {
			Text = "Auto Explode",
			Default = false,
			Callback = function(on)
				autoOn = on
				if on then
					task.spawn(function()
						while autoOn do
							fireAtSelected()
							task.wait(1)
						end
					end)
				end
			end,
		})
	end)
end

-- ⑩ Settingsタブに、Menuを開くキーを作る
local SettingsBox = SettingsTab:AddLeftGroupbox("Menu", "settings")
SettingsBox:AddLabel({ Text = "This is Galaxy", DoesWrap = true })
SettingsBox:AddLabel({ Text = "Please use it a lot if you like!", DoesWrap = true })
SettingsBox:AddDivider()
SettingsBox:AddLabel("Menu Key"):AddKeyPicker("MenuKeybind", {
	Default = "RightShift",
	NoUI = true,
	Text = "Menu Key",
})
Library.ToggleKeybind = Options.MenuKeybind

-- Noticeを出す
Library:Notify({
	Title = "Galaxy",
	Description = "Thank you!",
	Time = 4,
})

