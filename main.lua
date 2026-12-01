local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local Workspace = game:GetService("Workspace")

local localPlayer = Players.LocalPlayer
local targetParent = (gethui and gethui()) or CoreGui or localPlayer:WaitForChild("PlayerGui")

if targetParent:FindFirstChild("BFVizualsHub") then
	targetParent:FindFirstChild("BFVizualsHub"):Destroy()
end

if Workspace:FindFirstChild("BFVizuals_ESP_Folder") then
	Workspace:FindFirstChild("BFVizuals_ESP_Folder"):Destroy()
end

if Workspace:FindFirstChild("BFVizualsArrows") then
	Workspace:FindFirstChild("BFVizualsArrows"):Destroy()
end

if Workspace:FindFirstChild("BFVizualsWaterWalkPart") then
	Workspace:FindFirstChild("BFVizualsWaterWalkPart"):Destroy()
end

pcall(function()
	RunService:UnbindFromRenderStep("BFVizualsAntiShake")
end)

local function safeSetFFlag(flagName, value)
	if type(setfflag) == "function" then
		pcall(setfflag, tostring(flagName), tostring(value))
	end
end

-- 1. Главное окно bf vizuals
local FULL_HEIGHT = 450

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

-- Шапка главного меню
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

-- Контейнер элементов главного меню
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

local function createToggle(text, order, callback, initialState, parentContainer)
	local state = initialState or false
	local container = parentContainer or contentFrame
	local btn = Instance.new("TextButton")
	btn.LayoutOrder = order
	btn.Size = UDim2.new(1, 0, 0, 34)
	btn.BackgroundColor3 = state and Color3.fromRGB(55, 165, 95) or Color3.fromRGB(36, 36, 46)
	btn.Text = text .. (state and ": ВКЛ" or ": ВЫКЛ")
	btn.TextColor3 = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(220, 220, 230)
	btn.Font = Enum.Font.GothamSemibold
	btn.TextSize = 13
	btn.Parent = container

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = btn

	local function setVisualState(newState)
		state = newState
		if state then
			btn.Text = text .. ": ВКЛ"
			btn.BackgroundColor3 = Color3.fromRGB(55, 165, 95)
			btn.TextColor3 = Color3.fromRGB(255, 255, 255)
		else
			btn.Text = text .. ": ВЫКЛ"
			btn.BackgroundColor3 = Color3.fromRGB(36, 36, 46)
			btn.TextColor3 = Color3.fromRGB(220, 220, 230)
		end
	end

	btn.MouseButton1Click:Connect(function()
		setVisualState(not state)
		callback(state)
	end)

	return btn, setVisualState
end

local function createActionButton(text, order, callback, parentContainer)
	local container = parentContainer or contentFrame
	local btn = Instance.new("TextButton")
	btn.LayoutOrder = order
	btn.Size = UDim2.new(1, 0, 0, 34)
	btn.BackgroundColor3 = Color3.fromRGB(48, 38, 64)
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(245, 235, 255)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 13
	btn.Parent = container

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = btn

	btn.MouseButton1Click:Connect(function()
		callback()
	end)

	return btn
end

-- ==========================================
-- ЛОГИКА ОСНОВНЫХ ФУНКЦИЙ
-- ==========================================

-- 1. Убрать туман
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

-- 6. PvP+ (убирает объекты без коллизии)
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

-- ==========================================
-- 2. REDZ / REDZ V2 МОДУЛЬ + FAST CLICKS (R15) + РАН (10000М) + NO SKILL COOLDOWN
-- ==========================================
local autoHakiActive = false
local autoKenActive = false
local walkOnWaterActive = false
local noClipActive = false
local antiAfkActive = false
local fastClicksActive = false
local noSkillCooldownActive = false

local FAST_CLICK_RADIUS = 65
local LAUNCH_HEIGHT_STUDS = 10000

local waterWalkPart = Instance.new("Part")
waterWalkPart.Name = "BFVizualsWaterWalkPart"
waterWalkPart.Size = Vector3.new(18, 1, 18)
waterWalkPart.Transparency = 1
waterWalkPart.Anchored = true
waterWalkPart.CanCollide = false
waterWalkPart.Position = Vector3.new(0, -5000, 0)
waterWalkPart.Parent = Workspace

local function triggerBusoHaki()
	local char = localPlayer.Character
	if not char then return end
	if not char:FindFirstChild("HasBuso") then
		pcall(function()
			local remotes = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
			local commF = remotes and remotes:FindFirstChild("CommF_")
			if commF then
				commF:InvokeServer("Buso")
			end
		end)
	end
end

local function triggerObservationHaki()
	pcall(function()
		local remotes = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
		local commE = remotes and remotes:FindFirstChild("CommE")
		if commE then
			commE:FireServer("Ken", true)
		end
	end)
end

local function clearCooldownsOnContainer(container)
	if not container then return end
	for _, obj in ipairs(container:GetDescendants()) do
		local nameLower = obj.Name:lower()
		if obj:IsA("NumberValue") or obj:IsA("IntValue") then
			if nameLower:find("cooldown") or nameLower:find("cd") or nameLower:find("delay") or nameLower:find("debounce") then
				pcall(function()
					obj.Value = 0
				end)
			end
		elseif obj:IsA("BoolValue") then
			if nameLower:find("cooldown") or nameLower:find("cd") or nameLower:find("debounce") then
				pcall(function()
					obj.Value = false
				end)
			end
		end
	end
	for attrName, _ in pairs(container:GetAttributes()) do
		local attrLower = tostring(attrName):lower()
		if attrLower:find("cooldown") or attrLower:find("cd") or attrLower:find("delay") or attrLower:find("debounce") then
			pcall(function()
				container:SetAttribute(attrName, 0)
			end)
		end
	end
end

local function applyNoSkillCooldown()
	local char = localPlayer.Character
	if char then
		clearCooldownsOnContainer(char)
		local tool = char:FindFirstChildOfClass("Tool")
		if tool then
			clearCooldownsOnContainer(tool)
		end
	end
	local backpack = localPlayer:FindFirstChild("Backpack")
	if backpack then
		for _, item in ipairs(backpack:GetChildren()) do
			if item:IsA("Tool") then
				clearCooldownsOnContainer(item)
			end
		end
	end
end

local function performFastClickR15()
	local char = localPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not char or not hum or not root or hum.Health <= 0 then return end

	local tool = char:FindFirstChildOfClass("Tool")
	if tool then
		pcall(function()
			tool:Activate()
		end)
	end

	pcall(function()
		local cam = Workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local center = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
		local cf = cam and cam.CFrame or CFrame.new()
		VirtualUser:Button1Down(center, cf)
		VirtualUser:Button1Up(center, cf)
	end)
end

local function launchCharacterUp10000m()
	local char = localPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not root then return end

	if hum then
		hum:ChangeState(Enum.HumanoidStateType.Jumping)
	end

	root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z)
	root.CFrame = root.CFrame + Vector3.new(0, LAUNCH_HEIGHT_STUDS, 0)
end

local redzWindow = Instance.new("Frame")
redzWindow.Name = "RedzHubWindow"
redzWindow.Size = UDim2.new(0, 240, 0, 366)
redzWindow.Position = UDim2.new(0, 25, 0.5, 232)
redzWindow.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
redzWindow.BorderSizePixel = 0
redzWindow.Active = true
redzWindow.Draggable = true
redzWindow.Visible = false
redzWindow.Parent = screenGui

local rwCorner = Instance.new("UICorner")
rwCorner.CornerRadius = UDim.new(0, 10)
rwCorner.Parent = redzWindow

local rwStroke = Instance.new("UIStroke")
rwStroke.Color = Color3.fromRGB(210, 65, 75)
rwStroke.Thickness = 1.2
rwStroke.Parent = redzWindow

local rwTopBar = Instance.new("Frame")
rwTopBar.Size = UDim2.new(1, 0, 0, 34)
rwTopBar.BackgroundColor3 = Color3.fromRGB(34, 24, 28)
rwTopBar.BorderSizePixel = 0
rwTopBar.Parent = redzWindow

local rwTopCorner = Instance.new("UICorner")
rwTopCorner.CornerRadius = UDim.new(0, 10)
rwTopCorner.Parent = rwTopBar

local rwTitle = Instance.new("TextLabel")
rwTitle.Size = UDim2.new(1, -36, 1, 0)
rwTitle.Position = UDim2.new(0, 10, 0, 0)
rwTitle.BackgroundTransparency = 1
rwTitle.Text = "Redz / Redz V2"
rwTitle.TextColor3 = Color3.fromRGB(255, 110, 120)
rwTitle.Font = Enum.Font.GothamBold
rwTitle.TextSize = 13
rwTitle.TextXAlignment = Enum.TextXAlignment.Left
rwTitle.Parent = rwTopBar

local rwCloseBtn = Instance.new("TextButton")
rwCloseBtn.Size = UDim2.new(0, 22, 0, 22)
rwCloseBtn.Position = UDim2.new(1, -28, 0, 6)
rwCloseBtn.BackgroundColor3 = Color3.fromRGB(55, 36, 40)
rwCloseBtn.Text = "x"
rwCloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
rwCloseBtn.Font = Enum.Font.GothamBold
rwCloseBtn.TextSize = 13
rwCloseBtn.Parent = rwTopBar

local rwCloseCorner = Instance.new("UICorner")
rwCloseCorner.CornerRadius = UDim.new(0, 6)
rwCloseCorner.Parent = rwCloseBtn

local rwContent = Instance.new("Frame")
rwContent.Size = UDim2.new(1, -16, 1, -42)
rwContent.Position = UDim2.new(0, 8, 0, 38)
rwContent.BackgroundTransparency = 1
rwContent.Parent = redzWindow

local rwLayout = Instance.new("UIListLayout")
rwLayout.Padding = UDim.new(0, 5)
rwLayout.SortOrder = Enum.SortOrder.LayoutOrder
rwLayout.Parent = rwContent

createToggle("Fast Clicks R15 (R:" .. tostring(FAST_CLICK_RADIUS) .. ")", 1, function(enabled)
	fastClicksActive = enabled
end, false, rwContent)

createActionButton("Ран (+10000м вверх)", 2, function()
	launchCharacterUp10000m()
end, rwContent)

createToggle("No Skill Cooldown", 3, function(enabled)
	noSkillCooldownActive = enabled
	if enabled then
		applyNoSkillCooldown()
	end
end, false, rwContent)

createToggle("Auto Buso Haki", 4, function(enabled)
	autoHakiActive = enabled
	if enabled then triggerBusoHaki() end
end, false, rwContent)

createToggle("Auto Ken Haki", 5, function(enabled)
	autoKenActive = enabled
	if enabled then triggerObservationHaki() end
end, false, rwContent)

createToggle("Walk on Water", 6, function(enabled)
	walkOnWaterActive = enabled
	if not enabled then
		waterWalkPart.CanCollide = false
		waterWalkPart.Position = Vector3.new(0, -5000, 0)
	end
end, false, rwContent)

createToggle("No Clip (Сквозь стены)", 7, function(enabled)
	noClipActive = enabled
end, false, rwContent)

createToggle("Anti-AFK", 8, function(enabled)
	antiAfkActive = enabled
end, false, rwContent)

local _, setRedzBtnState = createToggle("Redz / Redz V2 Hub", 8, function(enabled)
	redzWindow.Visible = enabled
end, false)

rwCloseBtn.MouseButton1Click:Connect(function()
	redzWindow.Visible = false
	setRedzBtnState(false)
end)

localPlayer.Idled:Connect(function()
	if antiAfkActive then
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	end
end)

-- ==========================================
-- 3. ОТДЕЛЬНОЕ ОКНО: ИГРОКИ, FPS И PING
-- ==========================================
local playersWindow = Instance.new("Frame")
playersWindow.Name = "PlayersWindow"
playersWindow.Size = UDim2.new(0, 275, 0, 340)
playersWindow.Position = UDim2.new(0, 290, 0.5, -170)
playersWindow.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
playersWindow.BorderSizePixel = 0
playersWindow.Active = true
playersWindow.Draggable = true
playersWindow.Visible = true
playersWindow.Parent = screenGui

local pwCorner = Instance.new("UICorner")
pwCorner.CornerRadius = UDim.new(0, 10)
pwCorner.Parent = playersWindow

local pwStroke = Instance.new("UIStroke")
pwStroke.Color = Color3.fromRGB(55, 55, 70)
pwStroke.Thickness = 1
pwStroke.Parent = playersWindow

local pwTopBar = Instance.new("Frame")
pwTopBar.Size = UDim2.new(1, 0, 0, 38)
pwTopBar.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
pwTopBar.BorderSizePixel = 0
pwTopBar.Parent = playersWindow

local pwTopCorner = Instance.new("UICorner")
pwTopCorner.CornerRadius = UDim.new(0, 10)
pwTopCorner.Parent = pwTopBar

local statsLabel = Instance.new("TextLabel")
statsLabel.Size = UDim2.new(1, -40, 1, 0)
statsLabel.Position = UDim2.new(0, 10, 0, 0)
statsLabel.BackgroundTransparency = 1
statsLabel.Text = "FPS: -- | Ping: -- ms"
statsLabel.TextColor3 = Color3.fromRGB(130, 220, 165)
statsLabel.Font = Enum.Font.GothamBold
statsLabel.TextSize = 12
statsLabel.TextXAlignment = Enum.TextXAlignment.Left
statsLabel.Parent = pwTopBar

local closePlayersBtn = Instance.new("TextButton")
closePlayersBtn.Size = UDim2.new(0, 24, 0, 24)
closePlayersBtn.Position = UDim2.new(1, -30, 0, 7)
closePlayersBtn.BackgroundColor3 = Color3.fromRGB(55, 38, 42)
closePlayersBtn.Text = "x"
closePlayersBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closePlayersBtn.Font = Enum.Font.GothamBold
closePlayersBtn.TextSize = 14
closePlayersBtn.Parent = pwTopBar

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 6)
closeCorner.Parent = closePlayersBtn

local playersList = Instance.new("ScrollingFrame")
playersList.Name = "PlayersList"
playersList.Size = UDim2.new(1, -16, 1, -48)
playersList.Position = UDim2.new(0, 8, 0, 42)
playersList.BackgroundTransparency = 1
playersList.BorderSizePixel = 0
playersList.ScrollBarThickness = 4
playersList.CanvasSize = UDim2.new(0, 0, 0, 0)
playersList.AutomaticCanvasSize = Enum.AutomaticSize.Y
playersList.Parent = playersWindow

local playersLayout = Instance.new("UIListLayout")
playersLayout.Padding = UDim.new(0, 5)
playersLayout.SortOrder = Enum.SortOrder.Name
playersLayout.Parent = playersList

-- Карточка выбранного игрока (ESP + цвет + Отследить стрелочками)
local selectedCard = Instance.new("Frame")
selectedCard.Name = "SelectedPlayerCard"
selectedCard.Size = UDim2.new(0, 235, 0, 162)
selectedCard.Position = UDim2.new(0, 575, 0.5, -81)
selectedCard.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
selectedCard.BorderSizePixel = 0
selectedCard.Active = true
selectedCard.Draggable = true
selectedCard.Visible = false
selectedCard.Parent = screenGui

local scCorner = Instance.new("UICorner")
scCorner.CornerRadius = UDim.new(0, 10)
scCorner.Parent = selectedCard

local scStroke = Instance.new("UIStroke")
scStroke.Color = Color3.fromRGB(80, 120, 220)
scStroke.Thickness = 1.2
scStroke.Parent = selectedCard

local scTitle = Instance.new("TextLabel")
scTitle.Size = UDim2.new(1, -34, 0, 28)
scTitle.Position = UDim2.new(0, 10, 0, 4)
scTitle.BackgroundTransparency = 1
scTitle.Text = "Игрок"
scTitle.TextColor3 = Color3.fromRGB(245, 245, 255)
scTitle.Font = Enum.Font.GothamBold
scTitle.TextSize = 13
scTitle.TextXAlignment = Enum.TextXAlignment.Left
scTitle.TextTruncate = Enum.TextTruncate.AtEnd
scTitle.Parent = selectedCard

local scCloseBtn = Instance.new("TextButton")
scCloseBtn.Size = UDim2.new(0, 22, 0, 22)
scCloseBtn.Position = UDim2.new(1, -28, 0, 7)
scCloseBtn.BackgroundColor3 = Color3.fromRGB(50, 38, 42)
scCloseBtn.Text = "x"
scCloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
scCloseBtn.Font = Enum.Font.GothamBold
scCloseBtn.TextSize = 13
scCloseBtn.Parent = selectedCard

local scCloseCorner = Instance.new("UICorner")
scCloseCorner.CornerRadius = UDim.new(0, 6)
scCloseBtn.Parent = scCloseBtn

local espToggleBtn = Instance.new("TextButton")
espToggleBtn.Size = UDim2.new(1, -20, 0, 32)
espToggleBtn.Position = UDim2.new(0, 10, 0, 36)
espToggleBtn.BackgroundColor3 = Color3.fromRGB(38, 38, 50)
espToggleBtn.Text = "ESP (Обводка): ВЫКЛ"
espToggleBtn.TextColor3 = Color3.fromRGB(230, 230, 240)
espToggleBtn.Font = Enum.Font.GothamSemibold
espToggleBtn.TextSize = 12
espToggleBtn.Parent = selectedCard

local espBtnCorner = Instance.new("UICorner")
espBtnCorner.CornerRadius = UDim.new(0, 7)
espBtnCorner.Parent = espToggleBtn

local espColors = {
	Color3.fromRGB(255, 65, 65),
	Color3.fromRGB(65, 185, 255),
	Color3.fromRGB(70, 225, 115),
	Color3.fromRGB(255, 205, 55),
	Color3.fromRGB(190, 85, 255)
}
local selectedColorIndex = 1

local colorRow = Instance.new("Frame")
colorRow.Size = UDim2.new(1, -20, 0, 24)
colorRow.Position = UDim2.new(0, 10, 0, 74)
colorRow.BackgroundTransparency = 1
colorRow.Parent = selectedCard

local colorButtons = {}
for idx, col in ipairs(espColors) do
	local cBtn = Instance.new("TextButton")
	cBtn.Size = UDim2.new(0.18, 0, 1, 0)
	cBtn.Position = UDim2.new((idx - 1) * 0.205, 0, 0, 0)
	cBtn.BackgroundColor3 = col
	cBtn.Text = (idx == selectedColorIndex) and "+" or ""
	cBtn.TextColor3 = Color3.fromRGB(15, 15, 20)
	cBtn.Font = Enum.Font.GothamBold
	cBtn.TextSize = 14
	cBtn.Parent = colorRow

	local cCorner = Instance.new("UICorner")
	cCorner.CornerRadius = UDim.new(0, 5)
	cCorner.Parent = cBtn

	colorButtons[idx] = cBtn
end

local trackToggleBtn = Instance.new("TextButton")
trackToggleBtn.Size = UDim2.new(1, -20, 0, 32)
trackToggleBtn.Position = UDim2.new(0, 10, 0, 106)
trackToggleBtn.BackgroundColor3 = Color3.fromRGB(38, 38, 50)
trackToggleBtn.Text = "Отследить (Стрелки): ВЫКЛ"
trackToggleBtn.TextColor3 = Color3.fromRGB(230, 230, 240)
trackToggleBtn.Font = Enum.Font.GothamSemibold
trackToggleBtn.TextSize = 12
trackToggleBtn.Parent = selectedCard

local trackBtnCorner = Instance.new("UICorner")
trackBtnCorner.CornerRadius = UDim.new(0, 7)
trackBtnCorner.Parent = trackToggleBtn

local currentTargetPlayer = nil
local espHighlights = {}
local espFolder = Instance.new("Folder")
espFolder.Name = "BFVizuals_ESP_Folder"
espFolder.Parent = Workspace

local trackEnabled = false
local arrowFolder = Instance.new("Folder")
arrowFolder.Name = "BFVizualsArrows"
arrowFolder.Parent = Workspace

local ARROW_COUNT = 7
local arrowParts = {}
local arrowLabels = {}

for i = 1, ARROW_COUNT do
	local part = Instance.new("Part")
	part.Name = "ArrowStep_" .. i
	part.Size = Vector3.new(0.4, 0.4, 0.4)
	part.Transparency = 1
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Parent = arrowFolder

	local bGui = Instance.new("BillboardGui")
	bGui.Size = UDim2.new(0, 44, 0, 30)
	bGui.AlwaysOnTop = true
	bGui.Parent = part

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = ">>"
	lbl.TextColor3 = espColors[selectedColorIndex]
	lbl.TextStrokeTransparency = 0.15
	lbl.Font = Enum.Font.ArialBold
	lbl.TextSize = 20
	lbl.Parent = bGui

	arrowParts[i] = part
	arrowLabels[i] = lbl
end

local function hideArrows()
	for i = 1, ARROW_COUNT do
		arrowParts[i].CFrame = CFrame.new(0, -5000, 0)
	end
end

local function removeEspForPlayer(plr)
	local data = espHighlights[plr]
	if data then
		if data.Highlight and data.Highlight.Parent then
			data.Highlight:Destroy()
		end
		espHighlights[plr] = nil
	end
end

local function applyEspForPlayer(plr, enabled, color)
	if not plr or plr == localPlayer then return end
	removeEspForPlayer(plr)

	if enabled then
		local char = plr.Character
		local hl = Instance.new("Highlight")
		hl.Name = "ESP_" .. plr.Name
		hl.Adornee = char
		hl.FillColor = color
		hl.FillTransparency = 0.55
		hl.OutlineColor = color
		hl.OutlineTransparency = 0
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.Enabled = (char ~= nil)
		hl.Parent = espFolder

		espHighlights[plr] = {
			Highlight = hl,
			Color = color
		}
	end
end

local function refreshSelectedCardUI()
	if not currentTargetPlayer then
		selectedCard.Visible = false
		return
	end
	scTitle.Text = currentTargetPlayer.DisplayName .. " (@" .. currentTargetPlayer.Name .. ")"
	local activeEsp = espHighlights[currentTargetPlayer] ~= nil
	local activeCol = activeEsp and espHighlights[currentTargetPlayer].Color or espColors[selectedColorIndex]

	espToggleBtn.Text = activeEsp and "ESP (Обводка): ВКЛ" or "ESP (Обводка): ВЫКЛ"
	espToggleBtn.BackgroundColor3 = activeEsp and Color3.fromRGB(55, 165, 95) or Color3.fromRGB(38, 38, 50)

	trackToggleBtn.Text = trackEnabled and "Отследить (Стрелки): ВКЛ" or "Отследить (Стрелки): ВЫКЛ"
	trackToggleBtn.BackgroundColor3 = trackEnabled and Color3.fromRGB(55, 165, 95) or Color3.fromRGB(38, 38, 50)

	for idx, col in ipairs(espColors) do
		colorButtons[idx].Text = (col == activeCol) and "+" or ""
	end
end

espToggleBtn.MouseButton1Click:Connect(function()
	if not currentTargetPlayer then return end
	local isOn = espHighlights[currentTargetPlayer] ~= nil
	applyEspForPlayer(currentTargetPlayer, not isOn, espColors[selectedColorIndex])
	refreshSelectedCardUI()
end)

for idx, col in ipairs(espColors) do
	colorButtons[idx].MouseButton1Click:Connect(function()
		selectedColorIndex = idx
		for _, lbl in ipairs(arrowLabels) do
			lbl.TextColor3 = col
		end
		if currentTargetPlayer and espHighlights[currentTargetPlayer] then
			applyEspForPlayer(currentTargetPlayer, true, col)
		end
		refreshSelectedCardUI()
	end)
end

trackToggleBtn.MouseButton1Click:Connect(function()
	if not currentTargetPlayer then return end
	trackEnabled = not trackEnabled
	if not trackEnabled then
		hideArrows()
	end
	refreshSelectedCardUI()
end)

scCloseBtn.MouseButton1Click:Connect(function()
	selectedCard.Visible = false
	currentTargetPlayer = nil
	trackEnabled = false
	hideArrows()
end)

local playerRows = {}

local function rebuildPlayerRow(plr)
	if plr == localPlayer then return end
	if playerRows[plr] then
		playerRows[plr]:Destroy()
		playerRows[plr] = nil
	end

	local row = Instance.new("TextButton")
	row.Name = plr.Name
	row.Size = UDim2.new(1, 0, 0, 38)
	row.BackgroundColor3 = Color3.fromRGB(34, 34, 44)
	row.Text = ""
	row.AutoButtonColor = true
	row.Parent = playersList

	local rCorner = Instance.new("UICorner")
	rCorner.CornerRadius = UDim.new(0, 7)
	rCorner.Parent = row

	local avatar = Instance.new("ImageLabel")
	avatar.Size = UDim2.new(0, 28, 0, 28)
	avatar.Position = UDim2.new(0, 5, 0, 5)
	avatar.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
	avatar.Image = ""
	avatar.Parent = row

	local avCorner = Instance.new("UICorner")
	avCorner.CornerRadius = UDim.new(1, 0)
	avCorner.Parent = avatar

	task.spawn(function()
		local ok, content = pcall(function()
			return Players:GetUserThumbnailAsync(plr.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
		end)
		if ok and content and avatar and avatar.Parent then
			avatar.Image = content
		end
	end)

	local nameLbl = Instance.new("TextLabel")
	nameLbl.Size = UDim2.new(1, -42, 1, 0)
	nameLbl.Position = UDim2.new(0, 39, 0, 0)
	nameLbl.BackgroundTransparency = 1
	nameLbl.Text = plr.DisplayName .. " (@" .. plr.Name .. ")"
	nameLbl.TextColor3 = Color3.fromRGB(235, 235, 245)
	nameLbl.Font = Enum.Font.GothamSemibold
	nameLbl.TextSize = 12
	nameLbl.TextXAlignment = Enum.TextXAlignment.Left
	nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
	nameLbl.Parent = row

	row.MouseButton1Click:Connect(function()
		currentTargetPlayer = plr
		selectedCard.Visible = true
		refreshSelectedCardUI()
	end)

	plr.CharacterAdded:Connect(function(newChar)
		local data = espHighlights[plr]
		if data and data.Highlight and data.Highlight.Parent then
			data.Highlight.Adornee = newChar
			data.Highlight.Enabled = true
		end
	end)

	plr.CharacterRemoving:Connect(function()
		local data = espHighlights[plr]
		if data and data.Highlight and data.Highlight.Parent then
			data.Highlight.Enabled = false
			data.Highlight.Adornee = nil
		end
	end)

	playerRows[plr] = row
end

for _, plr in ipairs(Players:GetPlayers()) do
	rebuildPlayerRow(plr)
end

Players.PlayerAdded:Connect(rebuildPlayerRow)
Players.PlayerRemoving:Connect(function(plr)
	if playerRows[plr] then
		playerRows[plr]:Destroy()
		playerRows[plr] = nil
	end
	removeEspForPlayer(plr)
	if currentTargetPlayer == plr then
		currentTargetPlayer = nil
		selectedCard.Visible = false
		trackEnabled = false
		hideArrows()
	end
end)

local _, setPlayersWinBtnState = createToggle("Окно игроков", 9, function(enabled)
	playersWindow.Visible = enabled
	if not enabled then
		selectedCard.Visible = false
	end
end, true)

closePlayersBtn.MouseButton1Click:Connect(function()
	playersWindow.Visible = false
	selectedCard.Visible = false
	setPlayersWinBtnState(false)
end)

-- ==========================================
-- СОБЫТИЯ И ЦИКЛЫ (БЕЗ НАГРУЗКИ НА FPS)
-- ==========================================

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

local statsTimer = 0
local frameCounter = 0
local hakiTimer = 0
local clickTimer = 0
local cooldownTimer = 0

RunService.RenderStepped:Connect(function(dt)
	frameCounter += 1
	statsTimer += dt
	hakiTimer += dt
	clickTimer += dt
	cooldownTimer += dt

	if statsTimer >= 1 then
		local fps = math.floor(frameCounter / statsTimer + 0.5)
		local pingMs = 0
		pcall(function()
			local pingItem = Stats.Network.ServerStatsItem["Data Ping"]
			if pingItem then
				pingMs = math.floor(pingItem:GetValue() + 0.5)
			end
		end)
		if pingMs == 0 and localPlayer.GetNetworkPing then
			pcall(function()
				pingMs = math.floor(localPlayer:GetNetworkPing() * 1000 + 0.5)
			end)
		end
		statsLabel.Text = string.format("FPS: %d | Ping: %d ms", fps, pingMs)
		frameCounter = 0
		statsTimer = 0
	end

	if fastClicksActive and clickTimer >= 0.03 then
		performFastClickR15()
		clickTimer = 0
	end

	if noSkillCooldownActive and cooldownTimer >= 0.15 then
		applyNoSkillCooldown()
		cooldownTimer = 0
	end

	if hakiTimer >= 2 then
		if autoHakiActive then
			triggerBusoHaki()
		end
		if autoKenActive then
			triggerObservationHaki()
		end
		hakiTimer = 0
	end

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

	local char = localPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")

	if walkOnWaterActive and root then
		waterWalkPart.CanCollide = true
		waterWalkPart.Position = Vector3.new(root.Position.X, -1.5, root.Position.Z)
	elseif not walkOnWaterActive then
		waterWalkPart.CanCollide = false
	end

	if noClipActive and char then
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") and part.CanCollide then
				part.CanCollide = false
			end
		end
	end

	if trackEnabled and currentTargetPlayer and currentTargetPlayer.Character then
		local targetRoot = currentTargetPlayer.Character:FindFirstChild("HumanoidRootPart")
		if root and targetRoot then
			local startPos = root.Position + Vector3.new(0, 2.2, 0)
			local endPos = targetRoot.Position + Vector3.new(0, 2.2, 0)
			local totalDist = (endPos - startPos).Magnitude
			local maxSpan = math.min(totalDist, 90)
			local dir = totalDist > 0.1 and (endPos - startPos).Unit or Vector3.new(0, 0, -1)

			for i = 1, ARROW_COUNT do
				local frac = i / (ARROW_COUNT + 1)
				local stepPos = startPos + dir * (maxSpan * frac)
				arrowParts[i].CFrame = CFrame.lookAt(stepPos, stepPos + dir)
			end
		else
			hideArrows()
		end
	elseif not trackEnabled then
		hideArrows()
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
		local nextVis = not mainFrame.Visible
		mainFrame.Visible = nextVis
		if not nextVis then
			playersWindow.Visible = false
			selectedCard.Visible = false
			redzWindow.Visible = false
		end
	end
end)
