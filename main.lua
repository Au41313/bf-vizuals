local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local localPlayer = Players.LocalPlayer
local targetParent = (gethui and gethui()) or CoreGui or localPlayer:WaitForChild("PlayerGui")

if targetParent:FindFirstChild("BFVizualsHub") then
	targetParent:FindFirstChild("BFVizualsHub"):Destroy()
end

pcall(function()
	RunService:UnbindFromRenderStep("BFVizualsAntiShake")
end)

local function safeSetFFlag(flagName, value)
	if type(setfflag) == "function" then
		pcall(setfflag, tostring(flagName), tostring(value))
	end
end

-- 1. Создаём главное окно
local FULL_HEIGHT = 374

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "BFVizualsHub"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true

if syn and syn.protect_gui then
	syn.protect_gui(screenGui)
end
screenGui.Parent = targetParent

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 250, 0, FULL_HEIGHT)
mainFrame.Position = UDim2.new(0, 25, 0.5, -math.floor(FULL_HEIGHT / 2))
mainFrame.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.ClipsDescendants = true
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 10)
mainCorner.Parent = mainFrame

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(55, 55, 70)
stroke.Thickness = 1
stroke.Parent = mainFrame

-- Шапка меню
local topBar = Instance.new("Frame")
topBar.Name = "TopBar"
topBar.Size = UDim2.new(1, 0, 0, 36)
topBar.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
topBar.BorderSizePixel = 0
topBar.Parent = mainFrame

local topCorner = Instance.new("UICorner")
topCorner.CornerRadius = UDim.new(0, 10)
topCorner.Parent = topBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -45, 1, 0)
titleLabel.Position = UDim2.new(0, 12, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "bf vizuals"
titleLabel.TextColor3 = Color3.fromRGB(240, 240, 255)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 15
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = topBar

local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.new(0, 26, 0, 26)
minimizeBtn.Position = UDim2.new(1, -32, 0, 5)
minimizeBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 58)
minimizeBtn.Text = "—"
minimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.TextSize = 14
minimizeBtn.Parent = topBar

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 6)
minCorner.Parent = minimizeBtn

-- Контейнер элементов
local contentFrame = Instance.new("Frame")
contentFrame.Size = UDim2.new(1, -20, 1, -44)
contentFrame.Position = UDim2.new(0, 10, 0, 40)
contentFrame.BackgroundTransparency = 1
contentFrame.Parent = mainFrame

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 6)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = contentFrame

local hintLabel = Instance.new("TextLabel")
hintLabel.LayoutOrder = 20
hintLabel.Size = UDim2.new(1, 0, 0, 16)
hintLabel.BackgroundTransparency = 1
hintLabel.Text = "Скрыть / показать меню: G"
hintLabel.TextColor3 = Color3.fromRGB(140, 140, 160)
hintLabel.Font = Enum.Font.Gotham
hintLabel.TextSize = 11
hintLabel.Parent = contentFrame

local function createToggle(text, order, callback)
	local state = false
	local btn = Instance.new("TextButton")
	btn.LayoutOrder = order
	btn.Size = UDim2.new(1, 0, 0, 34)
	btn.BackgroundColor3 = Color3.fromRGB(36, 36, 46)
	btn.Text = text .. ": ВЫКЛ"
	btn.TextColor3 = Color3.fromRGB(220, 220, 230)
	btn.Font = Enum.Font.GothamSemibold
	btn.TextSize = 13
	btn.Parent = contentFrame

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = btn

	btn.MouseButton1Click:Connect(function()
		state = not state
		if state then
			btn.Text = text .. ": ВКЛ"
			btn.BackgroundColor3 = Color3.fromRGB(55, 165, 95)
			btn.TextColor3 = Color3.fromRGB(255, 255, 255)
		else
			btn.Text = text .. ": ВЫКЛ"
			btn.BackgroundColor3 = Color3.fromRGB(36, 36, 46)
			btn.TextColor3 = Color3.fromRGB(220, 220, 230)
		end
		callback(state)
	end)
end

-- ==========================================
-- ЛОГИКА ФУНКЦИЙ
-- ==========================================

-- 1. Убрать туман (No Fog)
local noFogActive = false
local savedAtm = {}
local fogConnections = {}
local watchedAtmospheres = {}

local function disconnectFogWatchers()
	for _, conn in ipairs(fogConnections) do
		if conn.Connected then
			conn:Disconnect()
		end
	end
	table.clear(fogConnections)
	table.clear(watchedAtmospheres)
end

local function zeroAtmosphere(atm)
	if not atm or not atm:IsA("Atmosphere") then return end
	if not savedAtm[atm] then
		savedAtm[atm] = {
			Density = atm.Density,
			Haze = atm.Haze,
			Glare = atm.Glare
		}
	end
	atm.Density = 0
	atm.Haze = 0
	atm.Glare = 0

	if not watchedAtmospheres[atm] then
		watchedAtmospheres[atm] = true
		table.insert(fogConnections, atm:GetPropertyChangedSignal("Density"):Connect(function()
			if noFogActive and atm.Density ~= 0 then
				atm.Density = 0
			end
		end))
		table.insert(fogConnections, atm:GetPropertyChangedSignal("Haze"):Connect(function()
			if noFogActive and atm.Haze ~= 0 then
				atm.Haze = 0
			end
		end))
		table.insert(fogConnections, atm:GetPropertyChangedSignal("Glare"):Connect(function()
			if noFogActive and atm.Glare ~= 0 then
				atm.Glare = 0
			end
		end))
	end
end

local function clearLightingFog()
	Lighting.FogStart = 1e6
	Lighting.FogEnd = 1e6

	for _, container in ipairs({Lighting, Workspace.CurrentCamera}) do
		if container then
			for _, obj in ipairs(container:GetDescendants()) do
				if obj:IsA("Atmosphere") then
					zeroAtmosphere(obj)
				elseif obj:IsA("DepthOfFieldEffect") then
					obj.Enabled = false
				end
			end
		end
	end
end

local function enableFogWatchers()
	disconnectFogWatchers()
	clearLightingFog()

	table.insert(fogConnections, Lighting:GetPropertyChangedSignal("FogEnd"):Connect(function()
		if noFogActive and Lighting.FogEnd < 1e5 then
			Lighting.FogEnd = 1e6
			Lighting.FogStart = 1e6
		end
	end))

	table.insert(fogConnections, Lighting:GetPropertyChangedSignal("FogStart"):Connect(function()
		if noFogActive and Lighting.FogStart < 1e5 then
			Lighting.FogStart = 1e6
		end
	end))

	table.insert(fogConnections, Lighting.DescendantAdded:Connect(function(obj)
		if not noFogActive then return end
		if obj:IsA("Atmosphere") then
			zeroAtmosphere(obj)
		elseif obj:IsA("DepthOfFieldEffect") then
			obj.Enabled = false
		end
	end))

	if Workspace.CurrentCamera then
		table.insert(fogConnections, Workspace.CurrentCamera.DescendantAdded:Connect(function(obj)
			if not noFogActive then return end
			if obj:IsA("Atmosphere") then
				zeroAtmosphere(obj)
			elseif obj:IsA("DepthOfFieldEffect") then
				obj.Enabled = false
			end
		end))
	end
end

createToggle("Убрать туман", 1, function(enabled)
	noFogActive = enabled
	if enabled then
		enableFogWatchers()
	else
		disconnectFogWatchers()
		Lighting.FogStart = 0
		Lighting.FogEnd = 2500
		for obj, d in pairs(savedAtm) do
			if obj and obj.Parent then
				obj.Density = d.Density
				obj.Haze = d.Haze
				obj.Glare = d.Glare
			end
		end
		table.clear(savedAtm)
	end
end)

-- 2. Без эффектов и качки 6-й зоны
local zone6Active = false
local savedZone6CC = {}
local savedZone6Vfx = {}
local lastStableY = nil

local function processZone6Object(obj)
	if obj:IsA("Atmosphere") then
		obj.Density = 0
		obj.Haze = 0
		obj.Glare = 0
	elseif obj:IsA("ColorCorrectionEffect") then
		if not savedZone6CC[obj] then
			savedZone6CC[obj] = {
				Enabled = obj.Enabled,
				TintColor = obj.TintColor,
				Brightness = obj.Brightness,
				Contrast = obj.Contrast,
				Saturation = obj.Saturation
			}
		end
		obj.Enabled = false
	elseif obj:IsA("DepthOfFieldEffect") or obj:IsA("BlurEffect") or obj:IsA("SunRaysEffect") then
		if savedZone6Vfx[obj] == nil then
			savedZone6Vfx[obj] = obj.Enabled
		end
		obj.Enabled = false
	elseif (obj:IsA("ParticleEmitter") or obj:IsA("Beam") or obj:IsA("Trail")) and obj.Enabled then
		local nameLower = obj.Name:lower()
		local parentName = obj.Parent and obj.Parent.Name:lower() or ""
		if nameLower:find("fog") or nameLower:find("storm") or nameLower:find("rain") or nameLower:find("danger") or parentName:find("fog") or parentName:find("storm") or parentName:find("danger") then
			if savedZone6Vfx[obj] == nil then
				savedZone6Vfx[obj] = obj.Enabled
			end
			obj.Enabled = false
		end
	end
end

local function applyZone6LightingOnce()
	Lighting.FogStart = 1e6
	Lighting.FogEnd = 1e6
	Lighting.FogColor = Color3.fromRGB(160, 190, 220)
	Lighting.Ambient = Color3.fromRGB(185, 185, 195)
	Lighting.OutdoorAmbient = Color3.fromRGB(185, 185, 195)
	Lighting.Brightness = 2

	for _, obj in ipairs(Lighting:GetChildren()) do
		processZone6Object(obj)
	end
	if Workspace.CurrentCamera then
		for _, obj in ipairs(Workspace.CurrentCamera:GetChildren()) do
			processZone6Object(obj)
		end
	end
end

local function stabilizeCamera()
	local cam = Workspace.CurrentCamera
	local char = localPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")

	if hum and hum.CameraOffset ~= Vector3.zero then
		hum.CameraOffset = Vector3.zero
	end

	if cam and root then
		if cam.FieldOfView ~= 70 then
			cam.FieldOfView = 70
		end

		local cf = cam.CFrame
		local rx, ry, rz = cf:ToOrientation()
		local pos = cf.Position

		local isGroundedOnBoat = hum and hum.MoveDirection.Magnitude < 0.1 and math.abs(root.AssemblyLinearVelocity.Y) < 15
		if isGroundedOnBoat then
			if lastStableY == nil then
				lastStableY = pos.Y
			else
				lastStableY = lastStableY + (pos.Y - lastStableY) * 0.04
			end
			pos = Vector3.new(pos.X, lastStableY, pos.Z)
		else
			lastStableY = pos.Y
		end

		cam.CFrame = CFrame.new(pos) * CFrame.fromOrientation(rx, ry, 0)
	end
end

createToggle("Без эффектов 6-й зоны", 2, function(enabled)
	zone6Active = enabled
	lastStableY = nil
	if enabled then
		applyZone6LightingOnce()
		for _, obj in ipairs(Workspace:GetDescendants()) do
			if obj:IsA("ParticleEmitter") or obj:IsA("Beam") or obj:IsA("Trail") then
				processZone6Object(obj)
			end
		end
	else
		Lighting.FogStart = 0
		Lighting.FogEnd = 2500
		for obj, d in pairs(savedZone6CC) do
			if obj and obj.Parent then
				obj.Enabled = d.Enabled
				obj.TintColor = d.TintColor
				obj.Brightness = d.Brightness
				obj.Contrast = d.Contrast
				obj.Saturation = d.Saturation
			end
		end
		table.clear(savedZone6CC)

		for obj, orig in pairs(savedZone6Vfx) do
			if obj and obj.Parent then
				obj.Enabled = orig
			end
		end
		table.clear(savedZone6Vfx)
	end
end)

-- 3. Убрать эффекты скиллов (No VFX)
local noVfxActive = false
local savedVfx = {}
local vfxClasses = {"ParticleEmitter", "Trail", "Beam", "Fire", "Smoke", "Sparkles", "BlurEffect", "BloomEffect"}

local function isVfx(obj)
	for _, c in ipairs(vfxClasses) do
		if obj:IsA(c) then return true end
	end
	return false
end

createToggle("Убрать эффекты (VFX)", 3, function(enabled)
	noVfxActive = enabled
	if enabled then
		for _, obj in ipairs(Workspace:GetDescendants()) do
			if isVfx(obj) then
				if savedVfx[obj] == nil then savedVfx[obj] = obj.Enabled end
				obj.Enabled = false
			end
		end
		for _, obj in ipairs(Lighting:GetChildren()) do
			if isVfx(obj) then
				if savedVfx[obj] == nil then savedVfx[obj] = obj.Enabled end
				obj.Enabled = false
			end
		end
	else
		for obj, orig in pairs(savedVfx) do
			if obj and obj.Parent then obj.Enabled = orig end
		end
		table.clear(savedVfx)
	end
end)

-- 4. Fullbright
local fullbrightActive = false
local savedLight = {
	Ambient = Lighting.Ambient,
	OutdoorAmbient = Lighting.OutdoorAmbient,
	Brightness = Lighting.Brightness,
	ClockTime = Lighting.ClockTime
}

createToggle("Fullbright (День)", 4, function(enabled)
	fullbrightActive = enabled
	if enabled then
		savedLight.Ambient = Lighting.Ambient
		savedLight.OutdoorAmbient = Lighting.OutdoorAmbient
		savedLight.Brightness = Lighting.Brightness
	else
		Lighting.Ambient = savedLight.Ambient
		Lighting.OutdoorAmbient = savedLight.OutdoorAmbient
		Lighting.Brightness = savedLight.Brightness
	end
end)

-- 5. Убрать тени
createToggle("Убрать тени (FPS)", 5, function(enabled)
	Lighting.GlobalShadows = not enabled
end)

-- 6. PvP+ (убирает объекты без коллизии, не трогая игроков)
local pvpPlusActive = false
local savedNonCollidable = {}

local function isPlayerCharacterPart(obj)
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Character and obj:IsDescendantOf(plr.Character) then
			return true
		end
	end
	return false
end

local function hideIfNonCollidable(obj)
	if not pvpPlusActive then return end
	if obj:IsA("BasePart") and not obj:IsA("Terrain") then
		if obj.CanCollide == false and not isPlayerCharacterPart(obj) then
			if savedNonCollidable[obj] == nil then
				savedNonCollidable[obj] = obj.Transparency
			end
			obj.Transparency = 1
		end
	end
end

local function restoreNonCollidable()
	for obj, origTransparency in pairs(savedNonCollidable) do
		if obj and obj.Parent then
			obj.Transparency = origTransparency
		end
	end
	table.clear(savedNonCollidable)
end

createToggle("PvP+ (Без non-collidable)", 6, function(enabled)
	pvpPlusActive = enabled
	if enabled then
		for _, obj in ipairs(Workspace:GetDescendants()) do
			hideIfNonCollidable(obj)
		end
	else
		restoreNonCollidable()
	end
end)

-- 7. FastFlags (4 уровня)
local fflagLevel = 1
local savedFFlagVisuals = {}
local savedShadowsState = Lighting.GlobalShadows

local function restoreLevel4Visuals()
	for obj, state in pairs(savedFFlagVisuals) do
		if obj and obj.Parent then
			if obj:IsA("Decal") or obj:IsA("Texture") then
				obj.Transparency = state
			elseif obj:IsA("BasePart") then
				obj.Material = state
			elseif obj:IsA("PostEffect") then
				obj.Enabled = state
			end
		end
	end
	table.clear(savedFFlagVisuals)
	Lighting.GlobalShadows = savedShadowsState
end

local function applyFastFlagLevel(level)
	fflagLevel = level

	if level == 1 then
		restoreLevel4Visuals()
		safeSetFFlag("DFIntTaskSchedulerTargetFps", "240")
		safeSetFFlag("FFlagDebugDisablePostFx", "False")
		safeSetFFlag("DFFlagDebugPerfMode", "False")
		safeSetFFlag("FIntDebugForceMSAASamples", "0")
		return
	end

	if level == 2 then
		restoreLevel4Visuals()
		safeSetFFlag("FIntDebugForceMSAASamples", "0")
		safeSetFFlag("FFlagDebugDisablePostFx", "True")
		safeSetFFlag("DFFlagDebugPerfMode", "False")
		for _, obj in ipairs(Lighting:GetChildren()) do
			if obj:IsA("BloomEffect") or obj:IsA("SunRaysEffect") or obj:IsA("DepthOfFieldEffect") then
				if savedFFlagVisuals[obj] == nil then
					savedFFlagVisuals[obj] = obj.Enabled
				end
				obj.Enabled = false
			end
		end
		return
	end

	if level == 3 then
		restoreLevel4Visuals()
		safeSetFFlag("FIntDebugForceMSAASamples", "0")
		safeSetFFlag("FFlagDebugDisablePostFx", "True")
		safeSetFFlag("DFFlagDebugPerfMode", "True")
		safeSetFFlag("FIntRenderLocalLightUpdatesMin", "1")
		safeSetFFlag("FIntRenderLocalLightUpdatesMax", "2")
		if savedFFlagVisuals._shadows == nil then
			savedShadowsState = Lighting.GlobalShadows
			savedFFlagVisuals._shadows = true
		end
		Lighting.GlobalShadows = false
		for _, obj in ipairs(Lighting:GetChildren()) do
			if obj:IsA("PostEffect") then
				if savedFFlagVisuals[obj] == nil then
					savedFFlagVisuals[obj] = obj.Enabled
				end
				obj.Enabled = false
			end
		end
		return
	end

	if level == 4 then
		safeSetFFlag("FIntDebugForceMSAASamples", "0")
		safeSetFFlag("FFlagDebugDisablePostFx", "True")
		safeSetFFlag("DFFlagDebugPerfMode", "True")
		safeSetFFlag("FFlagSimAdaptiveTimestepping", "True")
		safeSetFFlag("FIntRenderLocalLightUpdatesMin", "1")
		safeSetFFlag("FIntRenderLocalLightUpdatesMax", "1")
		if savedFFlagVisuals._shadows == nil then
			savedShadowsState = Lighting.GlobalShadows
			savedFFlagVisuals._shadows = true
		end
		Lighting.GlobalShadows = false

		for _, obj in ipairs(Lighting:GetChildren()) do
			if obj:IsA("PostEffect") then
				if savedFFlagVisuals[obj] == nil then
					savedFFlagVisuals[obj] = obj.Enabled
				end
				obj.Enabled = false
			end
		end

		for _, obj in ipairs(Workspace:GetDescendants()) do
			if (obj:IsA("Decal") or obj:IsA("Texture")) and savedFFlagVisuals[obj] == nil then
				savedFFlagVisuals[obj] = obj.Transparency
				obj.Transparency = 1
			elseif obj:IsA("BasePart") and not obj:IsA("Terrain") and savedFFlagVisuals[obj] == nil then
				if obj.Material ~= Enum.Material.SmoothPlastic and obj.Material ~= Enum.Material.Plastic then
					savedFFlagVisuals[obj] = obj.Material
					obj.Material = Enum.Material.SmoothPlastic
				end
			end
		end
	end
end

local fflagBox = Instance.new("Frame")
fflagBox.LayoutOrder = 7
fflagBox.Size = UDim2.new(1, 0, 0, 56)
fflagBox.BackgroundColor3 = Color3.fromRGB(32, 32, 42)
fflagBox.BorderSizePixel = 0
fflagBox.Parent = contentFrame

local fflagBoxCorner = Instance.new("UICorner")
fflagBoxCorner.CornerRadius = UDim.new(0, 8)
fflagBoxCorner.Parent = fflagBox

local fflagLabel = Instance.new("TextLabel")
fflagLabel.Size = UDim2.new(1, -12, 0, 20)
fflagLabel.Position = UDim2.new(0, 6, 0, 3)
fflagLabel.BackgroundTransparency = 1
fflagLabel.Text = "FastFlags: Ур. 1 (Обычный)"
fflagLabel.TextColor3 = Color3.fromRGB(235, 235, 248)
fflagLabel.Font = Enum.Font.GothamSemibold
fflagLabel.TextSize = 12
fflagLabel.TextXAlignment = Enum.TextXAlignment.Left
fflagLabel.Parent = fflagBox

local levelNames = {
	[1] = "Ур. 1 (Обычный)",
	[2] = "Ур. 2 (Мин. потери)",
	[3] = "Ур. 3 (Производит.)",
	[4] = "Ур. 4 (Макс. буст)"
}

local levelButtons = {}
for lvl = 1, 4 do
	local lvlBtn = Instance.new("TextButton")
	lvlBtn.Size = UDim2.new(0.23, 0, 0, 24)
	lvlBtn.Position = UDim2.new(0.015 + (lvl - 1) * 0.245, 0, 0, 26)
	lvlBtn.BackgroundColor3 = (lvl == 1) and Color3.fromRGB(55, 165, 95) or Color3.fromRGB(48, 48, 62)
	lvlBtn.Text = tostring(lvl)
	lvlBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	lvlBtn.Font = Enum.Font.GothamBold
	lvlBtn.TextSize = 12
	lvlBtn.Parent = fflagBox

	local bCorner = Instance.new("UICorner")
	bCorner.CornerRadius = UDim.new(0, 6)
	bCorner.Parent = lvlBtn

	levelButtons[lvl] = lvlBtn

	lvlBtn.MouseButton1Click:Connect(function()
		fflagLabel.Text = "FastFlags: " .. levelNames[lvl]
		for idx, b in ipairs(levelButtons) do
			b.BackgroundColor3 = (idx == lvl) and Color3.fromRGB(55, 165, 95) or Color3.fromRGB(48, 48, 62)
		end
		applyFastFlagLevel(lvl)
	end)
end

Workspace.DescendantAdded:Connect(function(obj)
	if noVfxActive and isVfx(obj) then
		if savedVfx[obj] == nil then savedVfx[obj] = obj.Enabled end
		obj.Enabled = false
	elseif zone6Active then
		processZone6Object(obj)
	end

	if pvpPlusActive then
		hideIfNonCollidable(obj)
	end

	if fflagLevel == 4 then
		if (obj:IsA("Decal") or obj:IsA("Texture")) and savedFFlagVisuals[obj] == nil then
			savedFFlagVisuals[obj] = obj.Transparency
			obj.Transparency = 1
		elseif obj:IsA("BasePart") and not obj:IsA("Terrain") and savedFFlagVisuals[obj] == nil then
			if obj.Material ~= Enum.Material.SmoothPlastic and obj.Material ~= Enum.Material.Plastic then
				savedFFlagVisuals[obj] = obj.Material
				obj.Material = Enum.Material.SmoothPlastic
			end
		end
	end
end)

Lighting.ChildAdded:Connect(function(obj)
	if zone6Active then
		processZone6Object(obj)
	end
	if fflagLevel >= 2 and obj:IsA("PostEffect") then
		if savedFFlagVisuals[obj] == nil then
			savedFFlagVisuals[obj] = obj.Enabled
		end
		obj.Enabled = false
	end
end)

RunService:BindToRenderStep("BFVizualsAntiShake", Enum.RenderPriority.Camera.Value + 100, function()
	if zone6Active then
		stabilizeCamera()
	end
end)

RunService.RenderStepped:Connect(function()
	if zone6Active then
		Lighting.FogStart = 1e6
		Lighting.FogEnd = 1e6
		Lighting.Ambient = Color3.fromRGB(185, 185, 195)
		Lighting.OutdoorAmbient = Color3.fromRGB(185, 185, 195)
		Lighting.Brightness = 2
	end
	if fullbrightActive then
		Lighting.Ambient = Color3.fromRGB(200, 200, 200)
		Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 200)
		Lighting.Brightness = 2
		Lighting.ClockTime = 14
	end
end)

-- ==========================================
-- СВОРАЧИВАНИЕ И СКРЫТИЕ МЕНЮ (КЛАВИША G)
-- ==========================================
local minimized = false
minimizeBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	if minimized then
		minimizeBtn.Text = "+"
		mainFrame:TweenSize(UDim2.new(0, 250, 0, 36), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.18, true)
	else
		minimizeBtn.Text = "—"
		mainFrame:TweenSize(UDim2.new(0, 250, 0, FULL_HEIGHT), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.18, true)
	end
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if not gameProcessed and input.KeyCode == Enum.KeyCode.G then
		mainFrame.Visible = not mainFrame.Visible
	end
end)
