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

-- 1. Создаём главное окно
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
mainFrame.Size = UDim2.new(0, 245, 0, 278)
mainFrame.Position = UDim2.new(0, 25, 0.5, -139)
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

-- Кнопка сворачивания окна (— / +)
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

-- Контейнер для кнопок функций
local contentFrame = Instance.new("Frame")
contentFrame.Size = UDim2.new(1, -20, 1, -44)
contentFrame.Position = UDim2.new(0, 10, 0, 40)
contentFrame.BackgroundTransparency = 1
contentFrame.Parent = mainFrame

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 7)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = contentFrame

-- Подсказка внизу
local hintLabel = Instance.new("TextLabel")
hintLabel.LayoutOrder = 10
hintLabel.Size = UDim2.new(1, 0, 0, 18)
hintLabel.BackgroundTransparency = 1
hintLabel.Text = "Скрыть / показать меню: G"
hintLabel.TextColor3 = Color3.fromRGB(140, 140, 160)
hintLabel.Font = Enum.Font.Gotham
hintLabel.TextSize = 11
hintLabel.Parent = contentFrame

-- Вспомогательная функция создания переключателей
local function createToggle(text, order, callback)
	local state = false
	local btn = Instance.new("TextButton")
	btn.LayoutOrder = order
	btn.Size = UDim2.new(1, 0, 0, 36)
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
-- ЛОГИКА ФУНКЦИЙ (ОПТИМИЗИРОВАННАЯ)
-- ==========================================

-- 1. Убрать туман (No Fog)
local noFogActive = false
local savedAtm = {}

local function clearLightingFog()
	Lighting.FogStart = 9e9
	Lighting.FogEnd = 9e9
	for _, container in ipairs({Lighting, Workspace.CurrentCamera}) do
		if container then
			for _, obj in ipairs(container:GetChildren()) do
				if obj:IsA("Atmosphere") then
					if not savedAtm[obj] then
						savedAtm[obj] = {Density = obj.Density, Haze = obj.Haze, Glare = obj.Glare}
					end
					obj.Density = 0
					obj.Haze = 0
					obj.Glare = 0
				elseif obj:IsA("DepthOfFieldEffect") then
					obj.Enabled = false
				end
			end
		end
	end
end

createToggle("Убрать туман", 1, function(enabled)
	noFogActive = enabled
	if enabled then
		clearLightingFog()
	else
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

-- 2. Отключение эффектов И качки камеры в 6-й зоне (БЕЗ ЛАГОВ)
local zone6Active = false
local savedZone6CC = {}
local savedZone6Vfx = {}
local lastStableY = nil

-- Проверка конкретного объекта (вызывается только 1 раз при включении или при спавне нового эффекта)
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
	Lighting.FogStart = 9e9
	Lighting.FogEnd = 9e9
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
		-- Сканируем Workspace и Lighting ОДИН раз при нажатии кнопки, а не каждый кадр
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

-- Перехватываем только НОВЫЕ объекты без нагрузки на FPS
Workspace.DescendantAdded:Connect(function(obj)
	if noVfxActive and isVfx(obj) then
		if savedVfx[obj] == nil then savedVfx[obj] = obj.Enabled end
		obj.Enabled = false
	elseif zone6Active then
		processZone6Object(obj)
	end
end)

Lighting.ChildAdded:Connect(function(obj)
	if zone6Active then
		processZone6Object(obj)
	elseif noFogActive and (obj:IsA("Atmosphere") or obj:IsA("DepthOfFieldEffect")) then
		clearLightingFog()
	end
end)

-- 4. Fullbright (Яркий мир без ночи)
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

-- 5. Убрать тени (FPS Boost)
createToggle("Убрать тени (FPS)", 5, function(enabled)
	Lighting.GlobalShadows = not enabled
end)

-- Привязываем стабилизацию камеры к концу рендера (чистая математика, 0 нагрузки на FPS)
pcall(function()
	RunService:UnbindFromRenderStep("BFVizualsAntiShake")
end)
RunService:BindToRenderStep("BFVizualsAntiShake", Enum.RenderPriority.Camera.Value + 100, function()
	if zone6Active then
		stabilizeCamera()
	end
end)

-- Лёгкий цикл удержания только свойств Lighting (без перебора объектов!)
RunService.RenderStepped:Connect(function()
	if noFogActive or zone6Active then
		Lighting.FogStart = 9e9
		Lighting.FogEnd = 9e9
	end
	if zone6Active then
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
		mainFrame:TweenSize(UDim2.new(0, 245, 0, 36), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.18, true)
	else
		minimizeBtn.Text = "—"
		mainFrame:TweenSize(UDim2.new(0, 245, 0, 278), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.18, true)
	end
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if not gameProcessed and input.KeyCode == Enum.KeyCode.G then
		mainFrame.Visible = not mainFrame.Visible
	end
end)
