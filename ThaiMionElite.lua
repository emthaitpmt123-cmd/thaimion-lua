local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")
local CoreGui = game:GetService("CoreGui")
local VirtualUser = game:GetService("VirtualUser")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

_G.__TM_ELITE = _G.__TM_ELITE or {}
local TM = _G.__TM_ELITE

TM.Services = {
	Players = Players,
	RunService = RunService,
	TweenService = TweenService,
	UserInputService = UserInputService,
	Workspace = Workspace,
	Lighting = Lighting,
	Stats = Stats,
	CoreGui = CoreGui,
	VirtualUser = VirtualUser,
	TeleportService = TeleportService,
	HttpService = HttpService,
}

TM.LocalPlayer = Players.LocalPlayer

TM.THEME = {
	GlassMain = Color3.fromRGB(238, 245, 255),
	GlassMainAlpha = 0.68,
	GlassSide = Color3.fromRGB(224, 236, 252),
	GlassSideAlpha = 0.72,
	GlassRow = Color3.fromRGB(255, 255, 255),
	GlassRowAlpha = 0.56,
	GlassPillOff = Color3.fromRGB(182, 196, 218),
	AccentBlue = Color3.fromRGB(32, 132, 255),
	AccentCyan = Color3.fromRGB(14, 165, 233),
	AccentGreen = Color3.fromRGB(22, 185, 120),
	AccentRed = Color3.fromRGB(232, 68, 86),
	StrokeGlass = Color3.fromRGB(255, 255, 255),
	StrokeActive = Color3.fromRGB(64, 152, 255),
	TextLight = Color3.fromRGB(255, 255, 255),
	TextMuted = Color3.fromRGB(92, 112, 142),
	TextDark = Color3.fromRGB(18, 28, 46),
}

local function getGuiParent()
	local ok, res = pcall(function() return CoreGui end)
	if ok and res then return res end
	return TM.LocalPlayer:FindFirstChildOfClass("PlayerGui") or TM.LocalPlayer:WaitForChild("PlayerGui", 10)
end

TM.PGui = getGuiParent()
if not TM.PGui then return end

for _, name in ipairs({
	"ThaiMionElite_LiquidGlass",
	"ThaiMionElite_BannerGui",
	"ThaiMionElite_TPFloatingGui",
	"ThaiMionElite_StatsGui",
	"ThaiMionElite_TracerGui",
}) do
	local old = TM.PGui:FindFirstChild(name)
	if old then pcall(function() old:Destroy() end) end
end
local RunService = TM.Services.RunService
local Workspace = TM.Services.Workspace

local springItems = {}

function TM.triggerSpring(target, startScale, stiffness, damping)
	if not target or not target.Parent then return end
	local sc = target:FindFirstChildOfClass("UIScale")
	if not sc then
		sc = Instance.new("UIScale")
		sc.Parent = target
	end
	sc.Scale = startScale or 0.9
	springItems[target] = {
		scaleInst = sc, scale = startScale or 0.9, vel = 0, target = 1.0,
		k = stiffness or 220, d = damping or 13.5,
	}
end

RunService.RenderStepped:Connect(function(dt)
	local clampedDt = math.min(dt, 0.05)
	for inst, item in pairs(springItems) do
		if not inst or not inst.Parent or not item.scaleInst or not item.scaleInst.Parent then
			springItems[inst] = nil
		else
			local force = (item.target - item.scale) * item.k
			item.vel = (item.vel + force * clampedDt) * math.exp(-item.d * clampedDt)
			item.scale = item.scale + item.vel * clampedDt
			item.scaleInst.Scale = item.scale
			if math.abs(item.target - item.scale) < 0.0012 and math.abs(item.vel) < 0.002 then
				item.scale, item.vel, item.scaleInst.Scale = item.target, 0, item.target
				springItems[inst] = nil
			end
		end
	end
end)

function TM.addCorner(inst, radius)
	local old = inst:FindFirstChildOfClass("UICorner")
	if old then old:Destroy() end
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 999)
	c.Parent = inst
	return c
end

function TM.addStroke(inst, color, thickness, transparency)
	local old = inst:FindFirstChildOfClass("UIStroke")
	if old then old:Destroy() end
	local s = Instance.new("UIStroke")
	s.Color = color or TM.THEME.StrokeGlass
	s.Thickness = thickness or 1.25
	s.Transparency = transparency or 0.25
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
	return s
end

function TM.addGlassSheen(inst, cornerRadius)
	if not inst or not inst.Parent then return end
	local old = inst:FindFirstChild("TM_GlassSheen")
	if old then old:Destroy() end
	local sheen = Instance.new("Frame")
	sheen.Name = "TM_GlassSheen"
	sheen.Size = UDim2.new(1, 0, 0.52, 0)
	sheen.Position = UDim2.new(0, 0, 0, 0)
	sheen.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	sheen.BackgroundTransparency = 0.72
	sheen.BorderSizePixel = 0
	sheen.ZIndex = math.max(1, inst.ZIndex)
	sheen.Active = false
	sheen.Parent = inst
	TM.addCorner(sheen, cornerRadius or 24)
	local grad = Instance.new("UIGradient")
	grad.Rotation = 90
	grad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.22),
		NumberSequenceKeypoint.new(0.65, 0.72),
		NumberSequenceKeypoint.new(1, 1),
	})
	grad.Parent = sheen
	return sheen
end

function TM.bubblePop(target) TM.triggerSpring(target, 0.89, 220, 13) end

function TM.isPointerStart(input)
	local t = input.UserInputType
	return t == Enum.UserInputType.Touch or t == Enum.UserInputType.MouseButton1
end

function TM.clampPositionToScreen(target, xOffset, yOffset)
	local cam = Workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	local w = math.max(40, target.AbsoluteSize.X)
	local h = math.max(24, target.AbsoluteSize.Y)
	local maxX = math.max(0, vp.X - math.min(w, 64))
	local maxY = math.max(0, vp.Y - math.min(h, 38))
	return UDim2.new(0, math.floor(math.clamp(xOffset, 0, maxX) + 0.5), 0, math.floor(math.clamp(yOffset, 0, maxY) + 0.5))
end

function TM.attachFreeDrag(handle, target, onTapCallback, isDragAllowedFn)
	local activeInput, startPos, baseX, baseY, changedConn, endedConn, dragged = nil, nil, 0, 0, nil, nil, false
	local function cleanup()
		if changedConn then changedConn:Disconnect() changedConn = nil end
		if endedConn then endedConn:Disconnect() endedConn = nil end
		activeInput, startPos = nil, nil
	end
	handle.InputBegan:Connect(function(input)
		if activeInput ~= nil or not TM.isPointerStart(input) then return end
		if isDragAllowedFn and not isDragAllowedFn() then
			if onTapCallback then task.defer(onTapCallback) end
			return
		end
		activeInput = input
		startPos = Vector2.new(input.Position.X, input.Position.Y)
		if target.Position.X.Scale == 0 and target.Position.Y.Scale == 0 then
			baseX, baseY = target.Position.X.Offset, target.Position.Y.Offset
		else
			baseX, baseY = target.AbsolutePosition.X, target.AbsolutePosition.Y
		end
		dragged = false
		changedConn = input.Changed:Connect(function()
			if input ~= activeInput or not startPos then return end
			if input.UserInputState == Enum.UserInputState.Change then
				local cur = Vector2.new(input.Position.X, input.Position.Y)
				local dx, dy = cur.X - startPos.X, cur.Y - startPos.Y
				if math.abs(dx) > 4 or math.abs(dy) > 4 then dragged = true end
				if dragged then target.Position = TM.clampPositionToScreen(target, baseX + dx, baseY + dy) end
			elseif input.UserInputState == Enum.UserInputState.End or input.UserInputState == Enum.UserInputState.Cancel then
				local wasTap = not dragged
				cleanup()
				if wasTap and onTapCallback then onTapCallback() end
			end
		end)
		endedConn = input.Ended:Connect(function()
			local wasTap = not dragged
			cleanup()
			if wasTap and onTapCallback then onTapCallback() end
		end)
	end)
end

function TM.getParentScrollPage(inst)
	local cur = inst.Parent
	while cur do
		if cur:IsA("ScrollingFrame") then return cur end
		cur = cur.Parent
	end
	return nil
end
local T = TM.THEME
local TweenService = TM.Services.TweenService

function TM.makeNoteCard(parent, noteText)
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, -2, 0, 28)
	card.BackgroundColor3 = Color3.fromRGB(228, 240, 255)
	card.BackgroundTransparency = 0.45
	card.BorderSizePixel = 0
	card.Parent = parent
	TM.addCorner(card, 999)
	TM.addStroke(card, T.StrokeGlass, 1, 0.38)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -20, 1, 0)
	lbl.Position = UDim2.new(0, 12, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = tostring(noteText or "")
	lbl.TextColor3 = T.TextMuted
	lbl.TextSize = 10.5
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.Parent = card
	return card
end

function TM.makeToggleRow(parent, labelPrefix, initialState, onToggle)
	local state = initialState and true or false
	local row = Instance.new("TextButton")
	row.Size = UDim2.new(1, -2, 0, 38)
	row.BackgroundColor3 = T.GlassRow
	row.BackgroundTransparency = state and 0.36 or T.GlassRowAlpha
	row.BorderSizePixel = 0
	row.AutoButtonColor = false
	row.Text = ""
	row.Active = true
	row.Parent = parent
	TM.addCorner(row, 999)
	local st = TM.addStroke(row, state and T.StrokeActive or T.StrokeGlass, 1.25, state and 0.15 or 0.35)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -68, 1, 0)
	lbl.Position = UDim2.new(0, 14, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelPrefix
	lbl.TextColor3 = T.TextDark
	lbl.TextSize = 12
	lbl.Font = Enum.Font.GothamBold
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.Parent = row

	local pill = Instance.new("Frame")
	pill.Size = UDim2.new(0, 42, 0, 22)
	pill.AnchorPoint = Vector2.new(1, 0.5)
	pill.Position = UDim2.new(1, -10, 0.5, 0)
	pill.BackgroundColor3 = state and T.AccentBlue or T.GlassPillOff
	pill.BackgroundTransparency = state and 0.08 or 0.25
	pill.BorderSizePixel = 0
	pill.Parent = row
	TM.addCorner(pill, 999)
	TM.addStroke(pill, T.StrokeGlass, 1.1, 0.25)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 16, 0, 16)
	knob.AnchorPoint = Vector2.new(0, 0.5)
	knob.Position = state and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
	knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	knob.BorderSizePixel = 0
	knob.Parent = pill
	TM.addCorner(knob, 999)

	local function refresh(animate)
		lbl.TextColor3 = T.TextDark
		row.BackgroundColor3 = state and Color3.fromRGB(226, 240, 255) or T.GlassRow
		row.BackgroundTransparency = state and 0.34 or T.GlassRowAlpha
		st.Color = state and T.StrokeActive or T.StrokeGlass
		st.Transparency = state and 0.15 or 0.35
		local targetKnobPos = state and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
		local targetPillCol = state and T.AccentBlue or T.GlassPillOff
		if animate then
			TweenService:Create(knob, TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = targetKnobPos }):Play()
			TweenService:Create(pill, TweenInfo.new(0.22, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { BackgroundColor3 = targetPillCol }):Play()
			TM.bubblePop(row)
		else
			knob.Position, pill.BackgroundColor3 = targetKnobPos, targetPillCol
		end
	end
	refresh(false)

	row.Activated:Connect(function()
		state = not state
		refresh(true)
		if onToggle then onToggle(state) end
	end)

	return row, function(val)
		state = val and true or false
		refresh(false)
		if onToggle then onToggle(state) end
	end
end

function TM.makeSliderCard(parent, titlePrefix, minVal, maxVal, defaultVal, unitSuffix, onChanged)
	local currentVal = math.clamp(defaultVal, minVal, maxVal)
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, -2, 0, 44)
	card.BackgroundColor3 = T.GlassRow
	card.BackgroundTransparency = T.GlassRowAlpha
	card.BorderSizePixel = 0
	card.Active = true
	card.Parent = parent
	TM.addCorner(card, 999)
	TM.addStroke(card, T.StrokeGlass, 1.15, 0.35)

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(0.46, -8, 1, 0)
	titleLbl.Position = UDim2.new(0, 14, 0, 0)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = titlePrefix
	titleLbl.TextColor3 = T.TextDark
	titleLbl.TextSize = 11.5
	titleLbl.Font = Enum.Font.GothamBold
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
	titleLbl.Parent = card

	local valLbl = Instance.new("TextLabel")
	valLbl.Size = UDim2.new(0, 56, 1, 0)
	valLbl.Position = UDim2.new(0.46, 0, 0, 0)
	valLbl.BackgroundTransparency = 1
	valLbl.Text = tostring(currentVal) .. (unitSuffix or "")
	valLbl.TextColor3 = T.TextDark
	valLbl.TextSize = 11.5
	valLbl.Font = Enum.Font.GothamBold
	valLbl.TextXAlignment = Enum.TextXAlignment.Center
	valLbl.Parent = card

	local hitBox = Instance.new("TextButton")
	hitBox.Size = UDim2.new(0.35, -10, 0, 26)
	hitBox.Position = UDim2.new(0.63, 0, 0.5, -13)
	hitBox.BackgroundTransparency = 1
	hitBox.BorderSizePixel = 0
	hitBox.Text = ""
	hitBox.AutoButtonColor = false
	hitBox.Active = true
	hitBox.Parent = card

	local track = Instance.new("Frame")
	track.Size = UDim2.new(1, 0, 0, 5)
	track.Position = UDim2.new(0, 0, 0.5, -2.5)
	track.BackgroundColor3 = Color3.fromRGB(165, 182, 208)
	track.BackgroundTransparency = 0.25
	track.BorderSizePixel = 0
	track.Parent = hitBox
	TM.addCorner(track, 999)

	local ratio = (currentVal - minVal) / math.max(1, (maxVal - minVal))
	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(ratio, 0, 1, 0)
	fill.BackgroundColor3 = T.AccentBlue
	fill.BorderSizePixel = 0
	fill.Parent = track
	TM.addCorner(fill, 999)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 14, 0, 14)
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Position = UDim2.new(ratio, 0, 0.5, 0)
	knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	knob.BorderSizePixel = 0
	knob.Parent = track
	TM.addCorner(knob, 999)
	TM.addStroke(knob, T.AccentBlue, 1.5, 0.1)

	local activeInput, changedConn, endedConn
	local parentScroll = TM.getParentScrollPage(card)

	local function setSliderByX(posX)
		local r = math.clamp((posX - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
		local nextVal = math.floor(minVal + r * (maxVal - minVal) + 0.5)
		local newRatio = (nextVal - minVal) / math.max(1, (maxVal - minVal))
		fill.Size, knob.Position = UDim2.new(newRatio, 0, 1, 0), UDim2.new(newRatio, 0, 0.5, 0)
		valLbl.Text = tostring(nextVal) .. (unitSuffix or "")
		if nextVal ~= currentVal then
			currentVal = nextVal
			if onChanged then onChanged(currentVal) end
		end
	end

	local function finishSlide()
		if changedConn then changedConn:Disconnect() changedConn = nil end
		if endedConn then endedConn:Disconnect() endedConn = nil end
		activeInput = nil
		if parentScroll then parentScroll.ScrollingEnabled = true end
	end

	hitBox.InputBegan:Connect(function(input)
		if activeInput ~= nil or not TM.isPointerStart(input) then return end
		activeInput = input
		if parentScroll then parentScroll.ScrollingEnabled = false end
		setSliderByX(input.Position.X)
		changedConn = input.Changed:Connect(function()
			if input ~= activeInput then return end
			if input.UserInputState == Enum.UserInputState.Change then
				setSliderByX(input.Position.X)
			elseif input.UserInputState == Enum.UserInputState.End or input.UserInputState == Enum.UserInputState.Cancel then
				setSliderByX(input.Position.X)
				finishSlide()
			end
		end)
		endedConn = input.Ended:Connect(function()
			setSliderByX(input.Position.X)
			finishSlide()
		end)
	end)
end

function TM.makeNumberInputCard(parent, titlePrefix, minVal, maxVal, defaultVal, suffixText, onChanged)
	local currentVal = math.clamp(defaultVal, minVal, maxVal)
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, -2, 0, 38)
	card.BackgroundColor3 = T.GlassRow
	card.BackgroundTransparency = T.GlassRowAlpha
	card.BorderSizePixel = 0
	card.Active = true
	card.Parent = parent
	TM.addCorner(card, 999)
	TM.addStroke(card, T.StrokeGlass, 1.15, 0.35)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.55, -10, 1, 0)
	lbl.Position = UDim2.new(0, 14, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = titlePrefix .. " (" .. tostring(minVal) .. "-" .. tostring(maxVal) .. ")"
	lbl.TextColor3 = T.TextDark
	lbl.TextSize = 11.5
	lbl.Font = Enum.Font.GothamBold
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.Parent = card

	local box = Instance.new("TextBox")
	box.Size = UDim2.new(0.4, -10, 0, 26)
	box.Position = UDim2.new(0.58, 0, 0.5, -13)
	box.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	box.BackgroundTransparency = 0.25
	box.BorderSizePixel = 0
	box.ClearTextOnFocus = false
	box.Text = tostring(currentVal) .. (suffixText or "")
	box.TextColor3 = T.TextDark
	box.TextSize = 11.5
	box.Font = Enum.Font.GothamBold
	box.Parent = card
	TM.addCorner(box, 999)
	TM.addStroke(box, T.AccentBlue, 1.15, 0.2)

	box.FocusLost:Connect(function()
		local rawDigits = string.match(box.Text or "", "%d+")
		local num = math.clamp(math.floor((tonumber(rawDigits) or currentVal) + 0.5), minVal, maxVal)
		currentVal = num
		box.Text = tostring(currentVal) .. (suffixText or "")
		if onChanged then onChanged(currentVal) end
	end)

	return box, function(val)
		currentVal = math.clamp(math.floor(tonumber(val) or defaultVal), minVal, maxVal)
		box.Text = tostring(currentVal) .. (suffixText or "")
		if onChanged then onChanged(currentVal) end
	end
end

function TM.makeTextInputCard(parent, titlePrefix, defaultText, placeholderText, onChanged)
	local currentStr = tostring(defaultText or "")
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, -2, 0, 38)
	card.BackgroundColor3 = T.GlassRow
	card.BackgroundTransparency = T.GlassRowAlpha
	card.BorderSizePixel = 0
	card.Active = true
	card.Parent = parent
	TM.addCorner(card, 999)
	TM.addStroke(card, T.StrokeGlass, 1.15, 0.35)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.42, -10, 1, 0)
	lbl.Position = UDim2.new(0, 14, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = titlePrefix
	lbl.TextColor3 = T.TextDark
	lbl.TextSize = 11.5
	lbl.Font = Enum.Font.GothamBold
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.Parent = card

	local box = Instance.new("TextBox")
	box.Size = UDim2.new(0.54, -10, 0, 26)
	box.Position = UDim2.new(0.44, 0, 0.5, -13)
	box.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	box.BackgroundTransparency = 0.25
	box.BorderSizePixel = 0
	box.ClearTextOnFocus = false
	box.Text = currentStr
	box.PlaceholderText = placeholderText or "Please enter the music ID"
	box.TextColor3 = T.TextDark
	box.PlaceholderColor3 = T.TextMuted
	box.TextSize = 11.5
	box.Font = Enum.Font.GothamBold
	box.Parent = card
	TM.addCorner(box, 999)
	TM.addStroke(box, T.AccentBlue, 1.15, 0.2)

	box.FocusLost:Connect(function()
		currentStr = tostring(box.Text or "")
		if onChanged then onChanged(currentStr) end
	end)
	return box
end
local T = TM.THEME
local TweenService = TM.Services.TweenService
local Workspace = TM.Services.Workspace

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ThaiMionElite_LiquidGlass"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = TM.PGui
TM.ScreenGui = ScreenGui

local BannerGui = Instance.new("ScreenGui")
BannerGui.Name = "ThaiMionElite_BannerGui"
BannerGui.ResetOnSpawn = false
BannerGui.IgnoreGuiInset = true
BannerGui.DisplayOrder = 50
BannerGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
BannerGui.Parent = TM.PGui
TM.BannerGui = BannerGui

local StatsGui = Instance.new("ScreenGui")
StatsGui.Name = "ThaiMionElite_StatsGui"
StatsGui.ResetOnSpawn = false
StatsGui.IgnoreGuiInset = true
StatsGui.DisplayOrder = 45
StatsGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
StatsGui.Parent = TM.PGui
TM.StatsGui = StatsGui

local PILL_Y = 14
local TOP_PILL_SIZE = UDim2.new(0, 104, 0, 28)

local TopStatsBar = Instance.new("TextButton")
TopStatsBar.Name = "TopStatsBar"
TopStatsBar.Size = UDim2.new(0, 214, 0, 24)
TopStatsBar.Position = UDim2.new(0, 14, 0, 14)
TopStatsBar.BackgroundColor3 = T.GlassMain
TopStatsBar.BackgroundTransparency = 0.56
TopStatsBar.BorderSizePixel = 0
TopStatsBar.Text = ""
TopStatsBar.AutoButtonColor = false
TopStatsBar.Active = true
TopStatsBar.Visible = false
TopStatsBar.Parent = StatsGui
TM.addCorner(TopStatsBar, 999)
TM.addStroke(TopStatsBar, T.StrokeGlass, 1.35, 0.2)
TM.addGlassSheen(TopStatsBar, 999)
TM.TopStatsBar = TopStatsBar

local StatsLabel = Instance.new("TextLabel")
StatsLabel.Size = UDim2.new(1, -10, 1, 0)
StatsLabel.Position = UDim2.new(0, 5, 0, 0)
StatsLabel.BackgroundTransparency = 1
StatsLabel.Text = "FPS 60 • 35ms • 512MB"
StatsLabel.TextColor3 = T.TextDark
StatsLabel.TextSize = 10
StatsLabel.Font = Enum.Font.GothamBold
StatsLabel.TextXAlignment = Enum.TextXAlignment.Center
StatsLabel.TextTruncate = Enum.TextTruncate.AtEnd
StatsLabel.Parent = TopStatsBar
TM.StatsLabel = StatsLabel

TM.attachFreeDrag(TopStatsBar, TopStatsBar, function() TM.bubblePop(TopStatsBar) end, function() return true end)

function TM.showSuccessBanner(titleText, subText)
	local banner = Instance.new("Frame")
	banner.Size = UDim2.new(0, 310, 0, 50)
	banner.AnchorPoint = Vector2.new(0.5, 0)
	banner.Position = UDim2.new(0.5, 0, 0, -70)
	banner.BackgroundColor3 = T.GlassMain
	banner.BackgroundTransparency = 0.52
	banner.BorderSizePixel = 0
	banner.Parent = BannerGui
	TM.addCorner(banner, 999)
	TM.addStroke(banner, T.StrokeGlass, 1.35, 0.18)
	TM.addGlassSheen(banner, 999)

	local dot = Instance.new("Frame")
	dot.Size = UDim2.new(0, 10, 0, 10)
	dot.Position = UDim2.new(0, 16, 0.5, -5)
	dot.BackgroundColor3 = T.AccentGreen
	dot.BorderSizePixel = 0
	dot.Parent = banner
	TM.addCorner(dot, 999)

	local mainLbl = Instance.new("TextLabel")
	mainLbl.Size = UDim2.new(1, -40, 0, 20)
	mainLbl.Position = UDim2.new(0, 34, 0, 6)
	mainLbl.BackgroundTransparency = 1
	mainLbl.Text = titleText or "Loaded Successfully"
	mainLbl.TextColor3 = T.TextDark
	mainLbl.TextSize = 13
	mainLbl.Font = Enum.Font.GothamBold
	mainLbl.TextXAlignment = Enum.TextXAlignment.Left
	mainLbl.Parent = banner

	local subLbl = Instance.new("TextLabel")
	subLbl.Size = UDim2.new(1, -40, 0, 15)
	subLbl.Position = UDim2.new(0, 34, 0, 26)
	subLbl.BackgroundTransparency = 1
	subLbl.Text = subText or "THAIMION ELITE is ready"
	subLbl.TextColor3 = T.TextMuted
	subLbl.TextSize = 10.5
	subLbl.Font = Enum.Font.GothamMedium
	subLbl.TextXAlignment = Enum.TextXAlignment.Left
	subLbl.Parent = banner

	local slideIn = TweenService:Create(banner, TweenInfo.new(0.42, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = UDim2.new(0.5, 0, 0, 46) })
	slideIn:Play()
	slideIn.Completed:Wait()
	task.wait(1.65)
	local slideOut = TweenService:Create(banner, TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { Position = UDim2.new(0.5, 0, 0, -70) })
	slideOut:Play()
	slideOut.Completed:Wait()
	banner:Destroy()
end

local function getCenterX()
	local cam = Workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	return math.floor(vp.X * 0.5 + 0.5)
end

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.AnchorPoint = Vector2.new(0.5, 0)
MainFrame.Size = TOP_PILL_SIZE
MainFrame.Position = UDim2.new(0, getCenterX(), 0, PILL_Y)
MainFrame.BackgroundColor3 = T.GlassMain
MainFrame.BackgroundTransparency = T.GlassMainAlpha
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Active = true
MainFrame.Visible = false
MainFrame.Parent = ScreenGui
TM.addCorner(MainFrame, 999)
TM.addStroke(MainFrame, T.StrokeGlass, 1.5, 0.16)
TM.addGlassSheen(MainFrame, 24)
TM.MainFrame = MainFrame

local PillLabelBtn = Instance.new("TextButton")
PillLabelBtn.Name = "TopPillButton"
PillLabelBtn.Size = UDim2.new(1, 0, 1, 0)
PillLabelBtn.BackgroundTransparency = 1
PillLabelBtn.Text = "show TM"
PillLabelBtn.TextColor3 = T.TextDark
PillLabelBtn.TextSize = 12
PillLabelBtn.Font = Enum.Font.GothamBold
PillLabelBtn.AutoButtonColor = false
PillLabelBtn.Active = true
PillLabelBtn.Visible = true
PillLabelBtn.Parent = MainFrame

local InnerBody = Instance.new("Frame")
InnerBody.Name = "InnerBody"
InnerBody.Size = UDim2.new(1, 0, 1, 0)
InnerBody.BackgroundTransparency = 1
InnerBody.Visible = false
InnerBody.Parent = MainFrame

local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, -46, 0, 38)
TopBar.Position = UDim2.new(0, 0, 0, 0)
TopBar.BackgroundTransparency = 1
TopBar.Active = true
TopBar.Parent = InnerBody

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -14, 1, 0)
TitleLabel.Position = UDim2.new(0, 16, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "THAIMION ELITE"
TitleLabel.TextColor3 = T.TextDark
TitleLabel.TextSize = 14
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.TextTruncate = Enum.TextTruncate.AtEnd
TitleLabel.Parent = TopBar

local MinBtn = Instance.new("TextButton")
MinBtn.Name = "MinimizeToPillBtn"
MinBtn.Size = UDim2.new(0, 32, 0, 24)
MinBtn.Position = UDim2.new(1, -40, 0, 7)
MinBtn.BackgroundColor3 = T.GlassRow
MinBtn.BackgroundTransparency = 0.42
MinBtn.BorderSizePixel = 0
MinBtn.AutoButtonColor = false
MinBtn.Text = "—"
MinBtn.TextColor3 = T.TextDark
MinBtn.TextSize = 13
MinBtn.Font = Enum.Font.GothamBold
MinBtn.Parent = InnerBody
TM.addCorner(MinBtn, 999)
TM.addStroke(MinBtn, T.StrokeGlass, 1.15, 0.3)

local SideBar = Instance.new("ScrollingFrame")
SideBar.Name = "SideBar"
SideBar.Size = UDim2.new(0, 118, 1, -46)
SideBar.Position = UDim2.new(0, 10, 0, 40)
SideBar.BackgroundColor3 = T.GlassSide
SideBar.BackgroundTransparency = T.GlassSideAlpha
SideBar.BorderSizePixel = 0
SideBar.ScrollBarThickness = 2
SideBar.ScrollBarImageColor3 = T.AccentBlue
SideBar.CanvasSize = UDim2.new(0, 0, 0, 0)
SideBar.AutomaticCanvasSize = Enum.AutomaticSize.Y
SideBar.Parent = InnerBody
TM.addCorner(SideBar, 22)
TM.addStroke(SideBar, T.StrokeGlass, 1.2, 0.32)

local SideList = Instance.new("UIListLayout")
SideList.FillDirection = Enum.FillDirection.Vertical
SideList.HorizontalAlignment = Enum.HorizontalAlignment.Center
SideList.SortOrder = Enum.SortOrder.LayoutOrder
SideList.Padding = UDim.new(0, 4)
SideList.Parent = SideBar

local SidePad = Instance.new("UIPadding")
SidePad.PaddingTop, SidePad.PaddingBottom, SidePad.PaddingLeft, SidePad.PaddingRight = UDim.new(0, 6), UDim.new(0, 6), UDim.new(0, 6), UDim.new(0, 6)
SidePad.Parent = SideBar

local ContentArea = Instance.new("Frame")
ContentArea.Name = "ContentArea"
ContentArea.Size = UDim2.new(1, -142, 1, -46)
ContentArea.Position = UDim2.new(0, 134, 0, 40)
ContentArea.BackgroundTransparency = 1
ContentArea.ClipsDescendants = true
ContentArea.Parent = InnerBody
local T = TM.THEME
local RunService = TM.Services.RunService
local Workspace = TM.Services.Workspace

local MainFrame = TM.MainFrame
local mainCorner = MainFrame and MainFrame:FindFirstChildOfClass("UICorner")
local mainSheen = MainFrame and MainFrame:FindFirstChild("TM_GlassSheen")
local PillLabelBtn = MainFrame and MainFrame:FindFirstChild("TopPillButton")
local InnerBody = MainFrame and MainFrame:FindFirstChild("InnerBody")
local TopBar = InnerBody and InnerBody:FindFirstChild("TopBar")
local MinBtn = InnerBody and InnerBody:FindFirstChild("MinimizeToPillBtn")

local function getCenterX()
	local cam = Workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	return math.floor(vp.X * 0.5 + 0.5)
end

local PILL_Y = 14
local TOP_PILL_SIZE = UDim2.new(0, 104, 0, 28)
local FULL_SIZE = UDim2.new(0, 504, 0, 326)
local isMenuOpen, hasCustomDragPos, savedOpenPos = false, false, UDim2.new(0, getCenterX(), 0, 52)
local morphState = {
	active = false, opening = false,
	w = TOP_PILL_SIZE.X.Offset, h = TOP_PILL_SIZE.Y.Offset, vw = 0, vh = 0,
	x = getCenterX(), y = PILL_Y, vx = 0, vy = 0, r = 999, vr = 0,
	targetW = TOP_PILL_SIZE.X.Offset, targetH = TOP_PILL_SIZE.Y.Offset,
	targetX = getCenterX(), targetY = PILL_Y, targetR = 999,
}

RunService.RenderStepped:Connect(function(dt)
	if not MainFrame then return end
	if not morphState.active then
		if not isMenuOpen and MainFrame.Visible then
			local cx = getCenterX()
			if math.abs(MainFrame.Position.X.Offset - cx) > 1 or MainFrame.Position.Y.Offset ~= PILL_Y then
				MainFrame.AnchorPoint, MainFrame.Position = Vector2.new(0.5, 0), UDim2.new(0, cx, 0, PILL_Y)
			end
		end
		return
	end
	local stepDt = math.min(dt, 0.033)
	morphState.vw = (morphState.vw + (morphState.targetW - morphState.w) * 240 * stepDt) * math.exp(-15.5 * stepDt)
	morphState.w = morphState.w + morphState.vw * stepDt
	morphState.vh = (morphState.vh + (morphState.targetH - morphState.h) * 240 * stepDt) * math.exp(-15.5 * stepDt)
	morphState.h = morphState.h + morphState.vh * stepDt
	morphState.vx = (morphState.vx + (morphState.targetX - morphState.x) * 250 * stepDt) * math.exp(-16.0 * stepDt)
	morphState.x = morphState.x + morphState.vx * stepDt
	morphState.vy = (morphState.vy + (morphState.targetY - morphState.y) * 250 * stepDt) * math.exp(-16.0 * stepDt)
	morphState.y = morphState.y + morphState.vy * stepDt
	morphState.vr = (morphState.vr + (morphState.targetR - morphState.r) * 260 * stepDt) * math.exp(-17.0 * stepDt)
	morphState.r = morphState.r + morphState.vr * stepDt

	if mainCorner then mainCorner.CornerRadius = UDim.new(0, math.floor(math.clamp(morphState.r, 24, 999) + 0.5)) end
	MainFrame.Size = UDim2.new(0, math.max(TOP_PILL_SIZE.X.Offset, math.floor(morphState.w + 0.5)), 0, math.max(TOP_PILL_SIZE.Y.Offset, math.floor(morphState.h + 0.5)))
	MainFrame.Position = UDim2.new(0, math.floor(morphState.x + 0.5), 0, math.floor(morphState.y + 0.5))
	if morphState.opening and morphState.w >= FULL_SIZE.X.Offset * 0.78 and InnerBody then InnerBody.Visible = true end

	local doneSize = math.abs(morphState.targetW - morphState.w) < 1.2 and math.abs(morphState.targetH - morphState.h) < 1.2 and math.abs(morphState.vw) < 3 and math.abs(morphState.vh) < 3
	local donePos = math.abs(morphState.targetX - morphState.x) < 1.2 and math.abs(morphState.targetY - morphState.y) < 1.2 and math.abs(morphState.vx) < 3 and math.abs(morphState.vy) < 3
	local doneRad = math.abs(morphState.targetR - morphState.r) < 2.0
	if doneSize and donePos and doneRad then
		morphState.active = false
		MainFrame.Size, MainFrame.Position = UDim2.new(0, morphState.targetW, 0, morphState.targetH), UDim2.new(0, morphState.targetX, 0, morphState.targetY)
		if mainCorner then mainCorner.CornerRadius = UDim.new(0, morphState.targetR) end
		if morphState.opening then
			if InnerBody then InnerBody.Visible = true end
			if PillLabelBtn then PillLabelBtn.Visible = false end
			if mainSheen then mainSheen.Visible = true end
		else
			if InnerBody then InnerBody.Visible = false end
			if PillLabelBtn then PillLabelBtn.Visible = true end
			if mainSheen then mainSheen.Visible = false end
			TM.bubblePop(MainFrame)
		end
	end
end)

local function setMenuOpen(openState, instant)
	if not MainFrame then return end
	isMenuOpen = openState and true or false
	TM.isMenuOpen = isMenuOpen
	local centerX = getCenterX()
	MainFrame.AnchorPoint = Vector2.new(0.5, 0)
	local curW, curH = math.max(TOP_PILL_SIZE.X.Offset, MainFrame.AbsoluteSize.X), math.max(TOP_PILL_SIZE.Y.Offset, MainFrame.AbsoluteSize.Y)
	local curR = mainCorner and mainCorner.CornerRadius.Offset or 999

	if openState then
		morphState.active = false
		if PillLabelBtn then PillLabelBtn.Visible = false end
		local targetX, targetY = hasCustomDragPos and savedOpenPos.X.Offset or centerX, hasCustomDragPos and savedOpenPos.Y.Offset or 52
		if instant then
			MainFrame.Position, MainFrame.Size = UDim2.new(0, targetX, 0, targetY), FULL_SIZE
			if mainCorner then mainCorner.CornerRadius = UDim.new(0, 24) end
			if mainSheen then mainSheen.Visible = true end
			if InnerBody then InnerBody.Visible = true end
			return
		end
		local startX = MainFrame.Position.X.Scale == 0 and MainFrame.Position.X.Offset or centerX
		local startY = MainFrame.Position.Y.Scale == 0 and MainFrame.Position.Y.Offset or PILL_Y
		if mainSheen then mainSheen.Visible = true end
		if InnerBody then InnerBody.Visible = false end
		morphState.w, morphState.h, morphState.vw, morphState.vh = curW, curH, 0, 0
		morphState.x, morphState.y, morphState.vx, morphState.vy = startX, startY, 0, 0
		morphState.r, morphState.vr = (curR > 0) and curR or 999, 0
		morphState.targetW, morphState.targetH, morphState.targetX, morphState.targetY, morphState.targetR = FULL_SIZE.X.Offset, FULL_SIZE.Y.Offset, targetX, targetY, 24
		morphState.opening, morphState.active = true, true
	else
		morphState.active = false
		if InnerBody then InnerBody.Visible = false end
		if instant then
			MainFrame.Position, MainFrame.Size = UDim2.new(0, centerX, 0, PILL_Y), TOP_PILL_SIZE
			if mainCorner then mainCorner.CornerRadius = UDim.new(0, 999) end
			if mainSheen then mainSheen.Visible = false end
			if PillLabelBtn then PillLabelBtn.Visible = true end
			return
		end
		local startX = MainFrame.Position.X.Scale == 0 and MainFrame.Position.X.Offset or centerX
		local startY = MainFrame.Position.Y.Scale == 0 and MainFrame.Position.Y.Offset or 52
		if hasCustomDragPos then savedOpenPos = UDim2.new(0, startX, 0, startY) end
		morphState.w, morphState.h, morphState.vw, morphState.vh = curW, curH, 0, 0
		morphState.x, morphState.y, morphState.vx, morphState.vy = startX, startY, 0, 0
		morphState.r, morphState.vr = (curR > 0) and curR or 24, 0
		morphState.targetW, morphState.targetH, morphState.targetX, morphState.targetY, morphState.targetR = TOP_PILL_SIZE.X.Offset, TOP_PILL_SIZE.Y.Offset, centerX, PILL_Y, 999
		morphState.opening, morphState.active = false, true
	end
end

TM.setMenuOpen = setMenuOpen
if PillLabelBtn then PillLabelBtn.Activated:Connect(function() if not isMenuOpen then setMenuOpen(true, false) end end) end

do
	local activeInput, startPos, baseX, baseY, changedConn, endedConn
	local function cleanup()
		if changedConn then changedConn:Disconnect() changedConn = nil end
		if endedConn then endedConn:Disconnect() endedConn = nil end
		activeInput, startPos = nil, nil
	end
	if TopBar and MainFrame then
		TopBar.InputBegan:Connect(function(input)
			if not isMenuOpen or activeInput ~= nil or not TM.isPointerStart(input) then return end
			activeInput, startPos = input, Vector2.new(input.Position.X, input.Position.Y)
			MainFrame.AnchorPoint = Vector2.new(0.5, 0)
			baseX, baseY = MainFrame.Position.X.Offset, MainFrame.Position.Y.Offset
			changedConn = input.Changed:Connect(function()
				if input ~= activeInput or not startPos then return end
				if input.UserInputState == Enum.UserInputState.Change then
					local cur = Vector2.new(input.Position.X, input.Position.Y)
					local dx, dy = cur.X - startPos.X, cur.Y - startPos.Y
					if math.abs(dx) > 3 or math.abs(dy) > 3 then
						hasCustomDragPos = true
						MainFrame.Position = UDim2.new(0, math.floor(baseX + dx + 0.5), 0, math.floor(baseY + dy + 0.5))
						savedOpenPos = MainFrame.Position
					end
				elseif input.UserInputState == Enum.UserInputState.End or input.UserInputState == Enum.UserInputState.Cancel then
					cleanup()
				end
			end)
			endedConn = input.Ended:Connect(cleanup)
		end)
	end
end

if MinBtn then MinBtn.Activated:Connect(function() if isMenuOpen then setMenuOpen(false, false) end end) end

TM.pages, TM.tabButtons = {}, {}
local SideBar = InnerBody and InnerBody:FindFirstChild("SideBar")
local ContentArea = InnerBody and InnerBody:FindFirstChild("ContentArea")

function TM.createPage(name)
	local page = Instance.new("ScrollingFrame")
	page.Name = name .. "Page"
	page.Size, page.BackgroundTransparency, page.BorderSizePixel = UDim2.new(1, 0, 1, 0), 1, 0
	page.ScrollBarThickness, page.ScrollBarImageColor3 = 3, T.AccentBlue
	page.CanvasSize, page.AutomaticCanvasSize = UDim2.new(0, 0, 0, 0), Enum.AutomaticSize.Y
	page.ScrollingEnabled, page.ClipsDescendants, page.Visible, page.Parent = true, true, false, ContentArea
	local pad = Instance.new("UIPadding")
	pad.PaddingTop, pad.PaddingBottom, pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 2), UDim.new(0, 8), UDim.new(0, 2), UDim.new(0, 6)
	pad.Parent = page
	local list = Instance.new("UIListLayout")
	list.Padding, list.SortOrder, list.Parent = UDim.new(0, 6), Enum.SortOrder.LayoutOrder, page
	TM.pages[name] = page
	return page
end

function TM.createTabButton(name, order)
	local btn = Instance.new("TextButton")
	btn.Name, btn.LayoutOrder, btn.Size = name .. "Tab", order, UDim2.new(1, 0, 0, 29)
	btn.BackgroundColor3, btn.BackgroundTransparency, btn.BorderSizePixel = T.GlassRow, 0.56, 0
	btn.AutoButtonColor, btn.Text, btn.TextColor3, btn.TextSize = false, name, T.TextDark, 11
	btn.Font, btn.TextXAlignment, btn.TextTruncate, btn.Parent = Enum.Font.GothamBold, Enum.TextXAlignment.Left, Enum.TextTruncate.AtEnd, SideBar
	TM.addCorner(btn, 999)
	local st = TM.addStroke(btn, T.StrokeGlass, 1.1, 0.35)
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft, pad.Parent = UDim.new(0, 12), btn
	TM.tabButtons[name] = { button = btn, stroke = st }
	return btn
end

function TM.selectTab(name)
	for k, p in pairs(TM.pages) do p.Visible = (k == name) end
	for k, item in pairs(TM.tabButtons) do
		local active = (k == name)
		item.button.BackgroundColor3 = active and T.AccentBlue or T.GlassRow
		item.button.BackgroundTransparency = active and 0.14 or 0.56
		item.button.TextColor3 = active and T.TextLight or T.TextDark
		if item.stroke then item.stroke.Color, item.stroke.Transparency = T.StrokeGlass, active and 0.15 or 0.35 end
	end
end

local orderedTabs = { "Main", "Tool TM", "Aim", "Anti-System", "Auto-Farm", "Fake FPS", "Fake Device", "Teleport", "Theme" }
for idx, tabName in ipairs(orderedTabs) do
	TM.createPage(tabName)
	local b = TM.createTabButton(tabName, idx)
	b.Activated:Connect(function()
		TM.selectTab(tabName)
		TM.bubblePop(TM.pages[tabName])
	end)
end
TM.state = TM.state or {
	speedEnabled = false, speedValue = 80,
	jumpEnabled = false, jumpValue = 120,
	infJumpEnabled = false,
	flyEnabled = false, flySpeed = 65, flyButtonActive = false,
	fixLagEnabled = false, brightMapEnabled = false,
	antiAfkEnabled = false, antiFlingEnabled = false, antiAimEnabled = false,
	antiVoidEnabled = false, antiRagdollEnabled = false,
	autoLootEnabled = false, autoEquipEnabled = false, autoRejoinEnabled = false,
	autoServerHopEnabled = false, autoClickEnabled = false, autoClickInterval = 0.08,
	autoResetEnabled = false,
	fakeFpsEnabled = false, fakeFpsValue = 1000,
	fakePingEnabled = false, fakePingValue = 12,
	fakeDeviceEnabled = false, fakeDevicePlatform = "iOS",
	noclipEnabled = false, aimHeadEnabled = false, aimFov = 140,
	cameraFovEnabled = false, cameraFovDegrees = 70, defaultCameraFov = 70,
	wallbangEnabled = false, espEnabled = false,
	selectedTarget = nil, tpButtonActive = false, stickFrontEnabled = false, flingTargetEnabled = false,
	spamHeavyEnabled = false, pullRange = 700, pullOrbitEnabled = false,
	soundBoxEnabled = false, soundIdInput = "", lastAppliedSoundId = "", lastRetryClock = 0,
	activeThemePreset = nil, lockedClockTime = nil, lockedLatitude = nil,
	flingSpinAngle = 0, antiAimAngle = 0, plasticRunning = false, lastSafePos = nil,
}

TM.setters = TM.setters or {}
TM.themeSetters = TM.themeSetters or {}
TM.espObjects = TM.espObjects or {}
TM.groundReflectionCache = TM.groundReflectionCache or {}

local S = TM.state
local Workspace = TM.Services.Workspace
local LocalPlayer = TM.LocalPlayer

function TM.setCameraFovSafe(val)
	local cam = Workspace.CurrentCamera
	if not cam then return end
	pcall(function() cam.FieldOfView = math.clamp(tonumber(val) or 70, 30, 120) end)
end

local function extractNumericAssetId(raw)
	local bestDigits = nil
	for digits in string.gmatch(tostring(raw or ""), "%d+") do
		if not bestDigits or #digits > #bestDigits then bestDigits = digits end
	end
	return bestDigits
end

local function formatSoundAssetId(raw)
	local digits = extractNumericAssetId(raw)
	if digits and digits ~= "" then return "rbxassetid://" .. digits end
	local trimmed = tostring(raw or ""):match("^%s*(.-)%s*$")
	if trimmed == "" then return "" end
	if string.find(trimmed, "rbxassetid://", 1, true) == 1 then return trimmed end
	return trimmed
end

function TM.destroyFakeBoxSound()
	S.lastAppliedSoundId = ""
	for _, key in ipairs({ "fakeBoxSound", "fakeAudioPlayer", "fakeAudioEmitter", "fakeBoxAttachment" }) do
		local obj = TM[key]
		if obj then
			pcall(function()
				if obj.Stop then obj:Stop() end
				obj:Destroy()
			end)
			TM[key] = nil
		end
	end
end

local function ensureFakeBoxSound()
	local char = LocalPlayer.Character
	local anchor = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso"))
	if not anchor then return nil, nil end

	if not TM.fakeBoxAttachment or not TM.fakeBoxAttachment.Parent or not TM.fakeBoxAttachment:IsDescendantOf(anchor) then
		if TM.fakeBoxAttachment then pcall(function() TM.fakeBoxAttachment:Destroy() end) end
		local att = Instance.new("Attachment")
		att.Name, att.Position, att.Parent = "TM_FakeBox_Attachment", Vector3.new(0, 1.4, 0), anchor
		TM.fakeBoxAttachment = att
	end

	if not TM.fakeBoxSound or not TM.fakeBoxSound.Parent or not TM.fakeBoxSound:IsDescendantOf(TM.fakeBoxAttachment) then
		if TM.fakeBoxSound then pcall(function() TM.fakeBoxSound:Destroy() end) end
		local snd = Instance.new("Sound")
		snd.Name, snd.Looped, snd.Volume = "TM_FakeBox_Sound", true, 2.0
		snd.RollOffMode, snd.RollOffMinDistance, snd.RollOffMaxDistance = Enum.RollOffMode.InverseTapered, 12, 95
		snd.Parent = TM.fakeBoxAttachment
		TM.fakeBoxSound = snd
	end

	pcall(function()
		if not TM.fakeAudioPlayer or not TM.fakeAudioPlayer.Parent or not TM.fakeAudioPlayer:IsDescendantOf(TM.fakeBoxAttachment) then
			if TM.fakeAudioPlayer then TM.fakeAudioPlayer:Destroy() end
			local pObj = Instance.new("AudioPlayer")
			pObj.Name, pObj.Looping, pObj.Volume, pObj.Parent = "TM_FakeBox_AudioPlayer", true, 2.0, TM.fakeBoxAttachment
			TM.fakeAudioPlayer = pObj
		end
		if not TM.fakeAudioEmitter or not TM.fakeAudioEmitter.Parent or not TM.fakeAudioEmitter:IsDescendantOf(TM.fakeBoxAttachment) then
			if TM.fakeAudioEmitter then TM.fakeAudioEmitter:Destroy() end
			local eObj = Instance.new("AudioEmitter")
			eObj.Name, eObj.Parent = "TM_FakeBox_AudioEmitter", TM.fakeBoxAttachment
			TM.fakeAudioEmitter = eObj
		end
		if TM.fakeAudioPlayer and TM.fakeAudioEmitter then
			local wire = TM.fakeAudioPlayer:FindFirstChild("TM_BoxWire") or Instance.new("Wire")
			wire.Name, wire.SourceInstance, wire.TargetInstance, wire.Parent = "TM_BoxWire", TM.fakeAudioPlayer, TM.fakeAudioEmitter, TM.fakeAudioPlayer
		end
	end)

	return TM.fakeBoxSound, TM.fakeAudioPlayer
end

function TM.syncProximitySoundBox()
	if not S.soundBoxEnabled then TM.destroyFakeBoxSound() return end
	local assetId = formatSoundAssetId(S.soundIdInput)
	if assetId == "" then return end
	local snd, audioPlayerObj = ensureFakeBoxSound()
	if not snd then return end
	local idChanged = (S.lastAppliedSoundId ~= assetId) or (snd.SoundId ~= assetId)
	S.lastAppliedSoundId = assetId

	pcall(function()
		if snd.SoundId ~= assetId then snd.SoundId = assetId end
		snd.Looped, snd.Volume = true, 2.0
		snd.RollOffMode, snd.RollOffMinDistance, snd.RollOffMaxDistance = Enum.RollOffMode.InverseTapered, 12, 95
		if idChanged then snd:Stop() snd.TimePosition = 0 snd:Play() elseif not snd.IsPlaying then snd:Play() end
	end)
	pcall(function()
		if audioPlayerObj then
			if audioPlayerObj.AssetId ~= assetId then audioPlayerObj.AssetId = assetId end
			audioPlayerObj.Looping, audioPlayerObj.Volume = true, 2.0
			if idChanged then
				if audioPlayerObj.Stop then audioPlayerObj:Stop() end
				if audioPlayerObj.Play then audioPlayerObj:Play() end
			elseif audioPlayerObj.IsPlaying == false and audioPlayerObj.Play then
				audioPlayerObj:Play()
			end
		end
	end)
	local now = tick()
	if now - S.lastRetryClock >= 2.0 then
		S.lastRetryClock = now
		pcall(function() if snd.TimeLength == 0 and snd.SoundId ~= "" then snd:Stop() snd:Play() end end)
	end
end
local S = TM.state
local Lighting = TM.Services.Lighting
local Workspace = TM.Services.Workspace
local Players = TM.Services.Players
local LocalPlayer = TM.LocalPlayer

function TM.applyJumpToHumanoid(hum, val)
	if not hum then return end
	pcall(function() hum.UseJumpPower = true hum.JumpPower = val end)
	pcall(function() if not hum.UseJumpPower then hum.JumpHeight = math.clamp(val * 0.25, 7.2, 250) end end)
end

local function captureLightingOnce()
	if TM.savedLighting then return end
	TM.savedLighting = {
		ClockTime = Lighting.ClockTime, GeographicLatitude = Lighting.GeographicLatitude,
		Brightness = Lighting.Brightness, GlobalShadows = Lighting.GlobalShadows,
		ShadowSoftness = Lighting.ShadowSoftness, FogStart = Lighting.FogStart,
		FogEnd = Lighting.FogEnd, FogColor = Lighting.FogColor,
		Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient,
		ColorShift_Top = Lighting.ColorShift_Top, ColorShift_Bottom = Lighting.ColorShift_Bottom,
		EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
		EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
		ExposureCompensation = Lighting.ExposureCompensation,
	}
end

local function getOrCreateShaderInstance(className, name)
	local existing = Lighting:FindFirstChild(name)
	if existing and existing:IsA(className) then return existing end
	local inst = Instance.new(className)
	inst.Name, inst.Parent = name, Lighting
	return inst
end

local function clearGroundReflectionEffects()
	if TM.groundBounceLight then pcall(function() TM.groundBounceLight:Destroy() end) TM.groundBounceLight = nil end
	if TM.groundBounceAttachment then pcall(function() TM.groundBounceAttachment:Destroy() end) TM.groundBounceAttachment = nil end
	for part, prevRef in pairs(TM.groundReflectionCache) do
		if part and part.Parent then pcall(function() part.Reflectance = prevRef end) end
	end
	TM.groundReflectionCache = {}
end

local function applyGroundReflectionAndBounce(bounceColor, bounceBrightness)
	local char = LocalPlayer.Character
	local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso"))
	if root then
		if not TM.groundBounceAttachment or not TM.groundBounceAttachment.Parent or not TM.groundBounceAttachment:IsDescendantOf(root) then
			if TM.groundBounceAttachment then pcall(function() TM.groundBounceAttachment:Destroy() end) end
			local att = Instance.new("Attachment")
			att.Name, att.Position, att.Parent = "TM_GroundBounce_Att", Vector3.new(0, -2.2, 0), root
			TM.groundBounceAttachment = att
		end
		if not TM.groundBounceLight or not TM.groundBounceLight.Parent or not TM.groundBounceLight:IsDescendantOf(TM.groundBounceAttachment) then
			if TM.groundBounceLight then pcall(function() TM.groundBounceLight:Destroy() end) end
			local pt = Instance.new("PointLight")
			pt.Name, pt.Range, pt.Shadows, pt.Parent = "TM_GroundBounce_Light", 22, false, TM.groundBounceAttachment
			TM.groundBounceLight = pt
		end
		pcall(function()
			TM.groundBounceLight.Color, TM.groundBounceLight.Brightness, TM.groundBounceLight.Enabled = bounceColor, bounceBrightness, true
		end)
	end

	task.spawn(function()
		local okList, all = pcall(function() return Workspace:GetDescendants() end)
		if not okList or not all then return end
		local count = 0
		for i = 1, math.min(#all, 1600) do
			if not S.activeThemePreset then break end
			local inst = all[i]
			if inst and inst.Parent and inst:IsA("BasePart") and inst.Anchored and inst.Transparency < 0.5 then
				if inst.Size.X >= 14 and inst.Size.Z >= 14 and inst.Size.Y <= 16 and TM.groundReflectionCache[inst] == nil then
					TM.groundReflectionCache[inst] = inst.Reflectance
					local targetRef = 0.08
					if inst.Material == Enum.Material.SmoothPlastic or inst.Material == Enum.Material.Concrete or inst.Material == Enum.Material.Slate or inst.Material == Enum.Material.Cobblestone or inst.Material == Enum.Material.Brick or inst.Material == Enum.Material.Pavement then
						targetRef = 0.14
					elseif inst.Material == Enum.Material.Metal or inst.Material == Enum.Material.DiamondPlate or inst.Material == Enum.Material.Marble or inst.Material == Enum.Material.Granite then
						targetRef = 0.2
					end
					pcall(function() inst.Reflectance = math.max(inst.Reflectance, targetRef) end)
				end
			end
			count += 1
			if count % 250 == 0 then task.wait() end
		end
	end)
end

function TM.updateGroundBounceFollow()
	if not S.activeThemePreset then return end
	local char = LocalPlayer.Character
	local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso"))
	if root and (not TM.groundBounceAttachment or not TM.groundBounceAttachment.Parent or not TM.groundBounceAttachment:IsDescendantOf(root)) then
		applyGroundReflectionAndBounce(Lighting.ColorShift_Bottom, (S.activeThemePreset == "Night") and 0.35 or 0.52)
	end
end

local function removeCustomShaders()
	clearGroundReflectionEffects()
	for _, n in ipairs({ "TM_Shader_Sky", "TM_Shader_Atmosphere", "TM_Shader_ColorCorrection", "TM_Shader_Bloom", "TM_Shader_SunRays", "TM_Shader_DOF" }) do
		local obj = Lighting:FindFirstChild(n)
		if obj then pcall(function() obj:Destroy() end) end
	end
end

function TM.restoreOriginalLighting()
	S.lockedClockTime, S.lockedLatitude = nil, nil
	removeCustomShaders()
	if not TM.savedLighting then return end
	pcall(function() for k, v in pairs(TM.savedLighting) do Lighting[k] = v end end)
end

function TM.applyShaderTimePreset(presetName)
	captureLightingOnce()
	S.activeThemePreset = presetName
	if not presetName then TM.restoreOriginalLighting() return end
	if S.brightMapEnabled and TM.setters.brightMap then S.brightMapEnabled = false TM.setters.brightMap(false) end
	for _, child in ipairs(Lighting:GetChildren()) do
		if child:IsA("Sky") and child.Name ~= "TM_Shader_Sky" then pcall(function() child:Destroy() end) end
	end
	local sky, atmo = getOrCreateShaderInstance("Sky", "TM_Shader_Sky"), getOrCreateShaderInstance("Atmosphere", "TM_Shader_Atmosphere")
	local cc, bloom = getOrCreateShaderInstance("ColorCorrectionEffect", "TM_Shader_ColorCorrection"), getOrCreateShaderInstance("BloomEffect", "TM_Shader_Bloom")
	local sunRays, dof = getOrCreateShaderInstance("SunRaysEffect", "TM_Shader_SunRays"), getOrCreateShaderInstance("DepthOfFieldEffect", "TM_Shader_DOF")
	sky.CelestialBodiesShown, cc.Enabled, bloom.Enabled, sunRays.Enabled, dof.Enabled = true, true, true, true, true

	pcall(function()
		Lighting.GlobalShadows, Lighting.EnvironmentSpecularScale, Lighting.EnvironmentDiffuseScale = true, 1.0, 1.0
		if presetName == "Daytime" then
			S.lockedClockTime, S.lockedLatitude = 10.2, 16
			Lighting.ClockTime, Lighting.GeographicLatitude, Lighting.Brightness, Lighting.ExposureCompensation, Lighting.ShadowSoftness = 10.2, 16, 2.45, 0.04, 0.22
			Lighting.Ambient, Lighting.OutdoorAmbient = Color3.fromRGB(118, 132, 152), Color3.fromRGB(168, 192, 222)
			Lighting.ColorShift_Top, Lighting.ColorShift_Bottom = Color3.fromRGB(255, 248, 236), Color3.fromRGB(178, 206, 238)
			Lighting.FogColor, Lighting.FogStart, Lighting.FogEnd = Color3.fromRGB(186, 214, 244), 320, 12000
			sky.SunAngularSize, sky.MoonAngularSize, sky.StarCount = 22, 11, 0
			atmo.Density, atmo.Offset, atmo.Color, atmo.Decay, atmo.Glare, atmo.Haze = 0.21, 0.25, Color3.fromRGB(194, 222, 248), Color3.fromRGB(112, 166, 228), 0.28, 0.65
			cc.Brightness, cc.Contrast, cc.Saturation, cc.TintColor = 0, 0.14, 0.12, Color3.fromRGB(255, 253, 249)
			bloom.Intensity, bloom.Size, bloom.Threshold = 0.42, 24, 1.65
			sunRays.Intensity, sunRays.Spread, dof.FarIntensity, dof.FocusDistance, dof.InFocusRadius, dof.NearIntensity = 0.16, 0.78, 0.06, 180, 110, 0
			applyGroundReflectionAndBounce(Color3.fromRGB(190, 216, 245), 0.52)
		elseif presetName == "Sunset" then
			S.lockedClockTime, S.lockedLatitude = 17.75, 22
			Lighting.ClockTime, Lighting.GeographicLatitude, Lighting.Brightness, Lighting.ExposureCompensation, Lighting.ShadowSoftness = 17.75, 22, 2.2, 0.02, 0.34
			Lighting.Ambient, Lighting.OutdoorAmbient = Color3.fromRGB(114, 82, 74), Color3.fromRGB(196, 128, 86)
			Lighting.ColorShift_Top, Lighting.ColorShift_Bottom = Color3.fromRGB(252, 174, 108), Color3.fromRGB(182, 118, 88)
			Lighting.FogColor, Lighting.FogStart, Lighting.FogEnd = Color3.fromRGB(224, 146, 98), 140, 6500
			sky.SunAngularSize, sky.MoonAngularSize, sky.StarCount = 26, 11, 400
			atmo.Density, atmo.Offset, atmo.Color, atmo.Decay, atmo.Glare, atmo.Haze = 0.27, 0.3, Color3.fromRGB(238, 162, 108), Color3.fromRGB(188, 92, 62), 0.35, 1.1
			cc.Brightness, cc.Contrast, cc.Saturation, cc.TintColor = 0, 0.16, 0.18, Color3.fromRGB(255, 228, 204)
			bloom.Intensity, bloom.Size, bloom.Threshold = 0.46, 26, 1.6
			sunRays.Intensity, sunRays.Spread, dof.FarIntensity, dof.FocusDistance, dof.InFocusRadius, dof.NearIntensity = 0.22, 0.82, 0.08, 160, 95, 0
			applyGroundReflectionAndBounce(Color3.fromRGB(218, 146, 98), 0.55)
		elseif presetName == "Night" then
			S.lockedClockTime, S.lockedLatitude = 0.5, 26
			Lighting.ClockTime, Lighting.GeographicLatitude, Lighting.Brightness, Lighting.ExposureCompensation, Lighting.ShadowSoftness = 0.5, 26, 1.15, 0.04, 0.4
			Lighting.Ambient, Lighting.OutdoorAmbient = Color3.fromRGB(46, 62, 94), Color3.fromRGB(68, 92, 134)
			Lighting.ColorShift_Top, Lighting.ColorShift_Bottom = Color3.fromRGB(116, 152, 212), Color3.fromRGB(72, 98, 142)
			Lighting.FogColor, Lighting.FogStart, Lighting.FogEnd = Color3.fromRGB(18, 26, 46), 90, 4200
			sky.SunAngularSize, sky.MoonAngularSize, sky.StarCount = 14, 18, 4500
			atmo.Density, atmo.Offset, atmo.Color, atmo.Decay, atmo.Glare, atmo.Haze = 0.28, 0.2, Color3.fromRGB(42, 66, 114), Color3.fromRGB(16, 26, 52), 0.18, 0.95
			cc.Brightness, cc.Contrast, cc.Saturation, cc.TintColor = 0.01, 0.15, 0.1, Color3.fromRGB(224, 236, 255)
			bloom.Intensity, bloom.Size, bloom.Threshold = 0.55, 28, 1.35
			sunRays.Intensity, sunRays.Spread, dof.FarIntensity, dof.FocusDistance, dof.InFocusRadius, dof.NearIntensity = 0.1, 0.7, 0.08, 160, 95, 0
			applyGroundReflectionAndBounce(Color3.fromRGB(88, 118, 168), 0.36)
		elseif presetName == "Cloudy" then
			S.lockedClockTime, S.lockedLatitude = 14.8, 30
			Lighting.ClockTime, Lighting.GeographicLatitude, Lighting.Brightness, Lighting.ExposureCompensation, Lighting.ShadowSoftness = 14.8, 30, 1.85, 0.02, 0.65
			Lighting.Ambient, Lighting.OutdoorAmbient = Color3.fromRGB(116, 126, 140), Color3.fromRGB(156, 170, 188)
			Lighting.ColorShift_Top, Lighting.ColorShift_Bottom = Color3.fromRGB(214, 224, 238), Color3.fromRGB(164, 178, 196)
			Lighting.FogColor, Lighting.FogStart, Lighting.FogEnd = Color3.fromRGB(176, 190, 208), 110, 4800
			sky.SunAngularSize, sky.MoonAngularSize, sky.StarCount = 18, 11, 0
			atmo.Density, atmo.Offset, atmo.Color, atmo.Decay, atmo.Glare, atmo.Haze = 0.32, 0.3, Color3.fromRGB(186, 202, 222), Color3.fromRGB(122, 140, 164), 0.15, 1.45
			cc.Brightness, cc.Contrast, cc.Saturation, cc.TintColor = 0, 0.12, 0.06, Color3.fromRGB(242, 246, 252)
			bloom.Intensity, bloom.Size, bloom.Threshold = 0.38, 24, 1.6
			sunRays.Intensity, sunRays.Spread, dof.FarIntensity, dof.FocusDistance, dof.InFocusRadius, dof.NearIntensity = 0.08, 0.72, 0.08, 150, 90, 0
			applyGroundReflectionAndBounce(Color3.fromRGB(174, 188, 206), 0.45)
		elseif presetName == "Shore" then
			S.lockedClockTime, S.lockedLatitude = 8.8, 15
			Lighting.ClockTime, Lighting.GeographicLatitude, Lighting.Brightness, Lighting.ExposureCompensation, Lighting.ShadowSoftness = 8.8, 15, 2.3, 0.04, 0.24
			Lighting.Ambient, Lighting.OutdoorAmbient = Color3.fromRGB(112, 142, 162), Color3.fromRGB(158, 202, 224)
			Lighting.ColorShift_Top, Lighting.ColorShift_Bottom = Color3.fromRGB(244, 250, 255), Color3.fromRGB(148, 204, 228)
			Lighting.FogColor, Lighting.FogStart, Lighting.FogEnd = Color3.fromRGB(172, 218, 238), 240, 10000
			sky.SunAngularSize, sky.MoonAngularSize, sky.StarCount = 22, 11, 0
			atmo.Density, atmo.Offset, atmo.Color, atmo.Decay, atmo.Glare, atmo.Haze = 0.2, 0.22, Color3.fromRGB(180, 224, 246), Color3.fromRGB(98, 170, 212), 0.26, 0.72
			cc.Brightness, cc.Contrast, cc.Saturation, cc.TintColor = 0, 0.14, 0.16, Color3.fromRGB(248, 253, 255)
			bloom.Intensity, bloom.Size, bloom.Threshold = 0.42, 24, 1.65
			sunRays.Intensity, sunRays.Spread, dof.FarIntensity, dof.FocusDistance, dof.InFocusRadius, dof.NearIntensity = 0.15, 0.76, 0.06, 180, 110, 0
			applyGroundReflectionAndBounce(Color3.fromRGB(156, 212, 236), 0.52)
		end
	end)
end

function TM.applyBrightMap(on)
	captureLightingOnce()
	if on then
		S.activeThemePreset, S.lockedClockTime, S.lockedLatitude = nil, nil, nil
		for _, fn in pairs(TM.themeSetters) do fn(false) end
		removeCustomShaders()
		pcall(function()
			Lighting.ClockTime, Lighting.Brightness, Lighting.GlobalShadows = 14, 2.6, false
			Lighting.FogStart, Lighting.FogEnd = 0, 100000
			Lighting.Ambient, Lighting.OutdoorAmbient = Color3.fromRGB(190, 195, 205), Color3.fromRGB(215, 220, 230)
			for _, eff in ipairs(Lighting:GetChildren()) do
				if eff:IsA("Atmosphere") then eff.Density, eff.Haze = 0, 0
				elseif eff:IsA("ColorCorrectionEffect") or eff:IsA("BloomEffect") or eff:IsA("BlurEffect") or eff:IsA("SunRaysEffect") or eff:IsA("DepthOfFieldEffect") then eff.Enabled = false end
			end
		end)
	else
		TM.restoreOriginalLighting()
	end
end

local function isAnyPlayerCharacterDescendant(obj)
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Character and obj:IsDescendantOf(plr.Character) then return true end
	end
	return false
end

function TM.startSmoothPlasticStrip()
	if S.plasticRunning then return end
	S.plasticRunning = true
	task.spawn(function()
		pcall(function()
			local terrain = Workspace:FindFirstChildOfClass("Terrain")
			if terrain then terrain.WaterWaveSize, terrain.WaterWaveSpeed, terrain.WaterReflectance, terrain.WaterTransparency = 0, 0, 0, 0.95 end
		end)
		local okList, all = pcall(function() return Workspace:GetDescendants() end)
		if okList and all then
			local step = 0
			for _, obj in ipairs(all) do
				if not S.fixLagEnabled then break end
				if not isAnyPlayerCharacterDescendant(obj) then
					if obj:IsA("SurfaceAppearance") then pcall(function() obj:Destroy() end)
					elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") or obj:IsA("PointLight") or obj:IsA("SpotLight") or obj:IsA("SurfaceLight") then pcall(function() obj.Enabled = false end)
					elseif obj:IsA("Decal") or obj:IsA("Texture") then pcall(function() obj.Transparency = 1 end)
					elseif obj:IsA("BasePart") then pcall(function() obj.Material, obj.CastShadow = Enum.Material.SmoothPlastic, false if obj:IsA("MeshPart") then obj.TextureID = "" end end)
					elseif obj:IsA("SpecialMesh") then pcall(function() obj.TextureId = "" end) end
				end
				step += 1
				if step % 180 == 0 then task.wait() end
			end
		end
		S.plasticRunning = false
	end)
end
local S = TM.state
local UserInputService = TM.Services.UserInputService
local VirtualUser = TM.Services.VirtualUser
local TeleportService = TM.Services.TeleportService
local HttpService = TM.Services.HttpService
local Workspace = TM.Services.Workspace
local Players = TM.Services.Players
local LocalPlayer = TM.LocalPlayer

local function isFpsTextObject(inst)
	if not (inst:IsA("TextLabel") or inst:IsA("TextBox")) or inst.Name == "StatsLabel" then return false end
	local guiAncestor = inst:FindFirstAncestorWhichIsA("BillboardGui") or inst:FindFirstAncestorWhichIsA("SurfaceGui")
	local char = LocalPlayer.Character
	local onMyCharacter = guiAncestor and char and guiAncestor:IsDescendantOf(char)
	local lowerName, lowerText = string.lower(inst.Name), string.lower(inst.Text or "")
	local looksLikeFps = string.find(lowerName, "fps", 1, true) ~= nil or string.find(lowerText, "fps", 1, true) ~= nil
	return (onMyCharacter or looksLikeFps) and looksLikeFps
end

local function formatFpsText(oldText, val)
	local numStr = tostring(val)
	if string.find(oldText, "%d+") then return string.gsub(oldText, "%d+", numStr, 1) end
	return "FPS: " .. numStr
end

function TM.applyFakeFpsToSupportedHeadUi()
	if not S.fakeFpsEnabled then return end
	local char = LocalPlayer.Character
	if not char then return end
	for _, desc in ipairs(char:GetDescendants()) do
		if isFpsTextObject(desc) then pcall(function() desc.Text = formatFpsText(desc.Text, S.fakeFpsValue) end) end
	end
end

local function isPingTextObject(inst)
	if not (inst:IsA("TextLabel") or inst:IsA("TextBox")) or inst.Name == "StatsLabel" then return false end
	local guiAncestor = inst:FindFirstAncestorWhichIsA("BillboardGui") or inst:FindFirstAncestorWhichIsA("SurfaceGui")
	local char = LocalPlayer.Character
	local onMyCharacter = guiAncestor and char and guiAncestor:IsDescendantOf(char)
	local lowerName, lowerText = string.lower(inst.Name), string.lower(inst.Text or "")
	local looksLikePing = string.find(lowerName, "ping", 1, true) ~= nil or string.find(lowerText, "ping", 1, true) ~= nil or string.find(lowerText, "ms", 1, true) ~= nil
	return (onMyCharacter or looksLikePing) and looksLikePing
end

local function formatPingText(oldText, val)
	local numStr = tostring(val)
	if string.find(oldText, "%d+") then return string.gsub(oldText, "%d+", numStr, 1) end
	return "Ping: " .. numStr .. "ms"
end

function TM.applyFakePingToSupportedUi()
	if not S.fakePingEnabled then return end
	local char = LocalPlayer.Character
	if not char then return end
	for _, desc in ipairs(char:GetDescendants()) do
		if isPingTextObject(desc) then pcall(function() desc.Text = formatPingText(desc.Text, S.fakePingValue) end) end
	end
end

local DEVICE_PRESETS = {
	iOS = { label = "iOS", osName = "iOS", platform = "iOS" },
	Android = { label = "Android", osName = "Android", platform = "Android" },
	Windows = { label = "Windows", osName = "Windows", platform = "Windows" },
	Linux = { label = "Linux", osName = "Linux", platform = "Linux" },
	macOS = { label = "macOS", osName = "macOS", platform = "macOS" },
	PlayStation = { label = "PlayStation", osName = "PlayStation", platform = "Console" },
	Xbox = { label = "Xbox", osName = "Xbox", platform = "Console" },
}
TM.DEVICE_PRESETS = DEVICE_PRESETS

local function isDeviceTextObject(inst)
	if not (inst:IsA("TextLabel") or inst:IsA("TextBox")) or inst.Name == "StatsLabel" then return false end
	local guiAncestor = inst:FindFirstAncestorWhichIsA("BillboardGui") or inst:FindFirstAncestorWhichIsA("SurfaceGui")
	local char = LocalPlayer.Character
	local onMyCharacter = guiAncestor and char and guiAncestor:IsDescendantOf(char)
	local lowerName, lowerText = string.lower(inst.Name), string.lower(inst.Text or "")
	local looksLikeDevice = string.find(lowerName, "device", 1, true) ~= nil or string.find(lowerName, "platform", 1, true) ~= nil
		or string.find(lowerName, "os", 1, true) ~= nil or string.find(lowerText, "ios", 1, true) ~= nil
		or string.find(lowerText, "android", 1, true) ~= nil or string.find(lowerText, "windows", 1, true) ~= nil
		or string.find(lowerText, "linux", 1, true) ~= nil or string.find(lowerText, "macos", 1, true) ~= nil
		or string.find(lowerText, "playstation", 1, true) ~= nil or string.find(lowerText, "xbox", 1, true) ~= nil
		or string.find(lowerText, "mobile", 1, true) ~= nil or string.find(lowerText, "pc", 1, true) ~= nil
	return (onMyCharacter or looksLikeDevice) and looksLikeDevice
end

function TM.applyFakeDeviceToCharacterAndUi()
	if not S.fakeDeviceEnabled then return end
	local info = DEVICE_PRESETS[S.fakeDevicePlatform] or DEVICE_PRESETS.iOS
	local char = LocalPlayer.Character
	if char then
		pcall(function()
			char:SetAttribute("Device", info.label)
			char:SetAttribute("Platform", info.platform)
			char:SetAttribute("OS", info.osName)
		end)
		for _, desc in ipairs(char:GetDescendants()) do
			if isDeviceTextObject(desc) then pcall(function() desc.Text = info.label end) end
		end
	end
	pcall(function()
		LocalPlayer:SetAttribute("Device", info.label)
		LocalPlayer:SetAttribute("Platform", info.platform)
		LocalPlayer:SetAttribute("OS", info.osName)
	end)
end

local deviceHookInstalled = false
function TM.installDeviceHookIfSupported()
	if deviceHookInstalled or not hookmetamethod then return end
	deviceHookInstalled = true
	pcall(function()
		local oldNamecall
		oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
			local method = getnamecallmethod()
			if S.fakeDeviceEnabled and self == UserInputService and method == "GetPlatform" then
				local p = S.fakeDevicePlatform
				if p == "iOS" then return Enum.Platform.IOS end
				if p == "Android" then return Enum.Platform.Android end
				if p == "Windows" then return Enum.Platform.Windows end
				if p == "Linux" then return Enum.Platform.Linux end
				if p == "macOS" then return Enum.Platform.OSX end
				if p == "PlayStation" then return Enum.Platform.PS4 end
				if p == "Xbox" then return Enum.Platform.XBoxOne end
			end
			return oldNamecall(self, ...)
		end)
	end)
end

LocalPlayer.Idled:Connect(function()
	if not S.antiAfkEnabled then return end
	pcall(function()
		VirtualUser:CaptureController()
		VirtualUser:ClickButton2(Vector2.new(0, 0))
	end)
end)

function TM.clearRagdollConstraints()
	local char = LocalPlayer.Character
	if not char then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then
		pcall(function()
			hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
			hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
			hum.PlatformStand = false
			local st = hum:GetState()
			if st == Enum.HumanoidStateType.FallingDown or st == Enum.HumanoidStateType.Ragdoll then
				hum:ChangeState(Enum.HumanoidStateType.GettingUp)
			end
		end)
	end
	for _, desc in ipairs(char:GetDescendants()) do
		if desc:IsA("BallSocketConstraint") or desc:IsA("HingeConstraint") or desc:IsA("NoCollisionConstraint") then
			if desc.Name == "TM_AntiFling_NoCollide" then continue end
			pcall(function() desc.Enabled = false end)
		elseif desc:IsA("BodyGyro") or desc:IsA("BodyPosition") or desc:IsA("BodyAngularVelocity") then
			pcall(function() desc:Destroy() end)
		end
	end
end

function TM.syncAntiFlingCollisions()
	local char = LocalPlayer.Character
	if not char then return end
	local myParts = {}
	for _, p in ipairs(char:GetDescendants()) do
		if p:IsA("BasePart") then table.insert(myParts, p) end
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			for _, otherPart in ipairs(plr.Character:GetDescendants()) do
				if otherPart:IsA("BasePart") then
					if S.antiFlingEnabled then
						pcall(function() otherPart.CanCollide = false end)
					end
				end
			end
		end
	end
	for _, p in ipairs(myParts) do
		local nc = p:FindFirstChild("TM_AntiFling_NoCollide")
		if S.antiFlingEnabled and not nc then
			pcall(function()
				local c = Instance.new("NoCollisionConstraint")
				c.Name, c.Part0, c.Part1, c.Parent = "TM_AntiFling_NoCollide", p, p, p
			end)
		elseif not S.antiFlingEnabled and nc then
			pcall(function() nc:Destroy() end)
		end
	end
end

function TM.runAutoLootAndEquip()
	local char = LocalPlayer.Character
	local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso"))
	local hum = char and char:FindFirstChildOfClass("Humanoid")

	if S.autoLootEnabled and root then
		for _, desc in ipairs(Workspace:GetDescendants()) do
			if desc:IsA("ProximityPrompt") and desc.Enabled then
				local parentPart = desc.Parent and (desc.Parent:IsA("BasePart") and desc.Parent or desc.Parent:FindFirstChildWhichIsA("BasePart"))
				if not parentPart or (root.Position - parentPart.Position).Magnitude <= (desc.MaxActivationDistance + 12) then
					pcall(function()
						desc.HoldDuration = 0
						if fireproximityprompt then fireproximityprompt(desc) else desc:InputHoldBegin() desc:InputHoldEnd() end
					end)
				end
			elseif desc:IsA("TouchTransmitter") and desc.Parent and desc.Parent:IsA("BasePart") then
				if (root.Position - desc.Parent.Position).Magnitude <= 18 then
					pcall(function()
						if firetouchinterest then
							firetouchinterest(root, desc.Parent, 0)
							firetouchinterest(root, desc.Parent, 1)
						else
							desc.Parent.CFrame = root.CFrame
						end
					end)
				end
			end
		end
	end

	if S.autoEquipEnabled and hum and char then
		local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
		if backpack then
			for _, item in ipairs(backpack:GetChildren()) do
				if item:IsA("Tool") then
					pcall(function()
						hum:EquipTool(item)
						item:Activate()
					end)
					break
				end
			end
		end
		for _, tool in ipairs(char:GetChildren()) do
			if tool:IsA("Tool") then pcall(function() tool:Activate() end) end
		end
	end
end

function TM.triggerAutoServerHop()
	local placeId = game.PlaceId
	local jobId = game.JobId
	local cursor = ""
	for _ = 1, 3 do
		local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100%s", placeId, cursor ~= "" and ("&cursor=" .. cursor) or "")
		local ok, raw = pcall(function() return game:HttpGet(url) end)
		if not ok or not raw then break end
		local decoded = nil
		pcall(function() decoded = HttpService:JSONDecode(raw) end)
		if decoded and type(decoded.data) == "table" then
			for _, srv in ipairs(decoded.data) do
				local playing = tonumber(srv.playing) or 0
				local maxPlayers = tonumber(srv.maxPlayers) or 0
				if srv.id and srv.id ~= jobId and playing > 0 and playing < maxPlayers then
					pcall(function() TeleportService:TeleportToPlaceInstance(placeId, srv.id, LocalPlayer) end)
					return
				end
			end
			if decoded.nextPageCursor then cursor = decoded.nextPageCursor else break end
		else
			break
		end
	end
	pcall(function() TeleportService:Teleport(placeId, LocalPlayer) end)
end

function TM.triggerAutoReset()
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then pcall(function() hum.Health = 0 end) end
	if char then pcall(function() char:BreakJoints() end) end
end
local S = TM.state
local T = TM.THEME
local Workspace = TM.Services.Workspace
local LocalPlayer = TM.LocalPlayer

function TM.clearEspForPlayer(plr)
	local data = TM.espObjects[plr]
	if data then
		if data.highlight then pcall(function() data.highlight:Destroy() end) end
		if data.billboard then pcall(function() data.billboard:Destroy() end) end
		TM.espObjects[plr] = nil
	end
end

function TM.clearAllEsp()
	for plr in pairs(TM.espObjects) do TM.clearEspForPlayer(plr) end
end

local TracerGui = Instance.new("ScreenGui")
TracerGui.Name, TracerGui.ResetOnSpawn, TracerGui.IgnoreGuiInset, TracerGui.DisplayOrder, TracerGui.Parent =
	"ThaiMionElite_TracerGui", false, true, 30, TM.PGui
TM.TracerGui = TracerGui

local fovRingFrame = Instance.new("Frame")
fovRingFrame.Name, fovRingFrame.AnchorPoint = "FovRing", Vector2.new(0.5, 0.5)
fovRingFrame.Size, fovRingFrame.Position = UDim2.new(0, S.aimFov * 2, 0, S.aimFov * 2), UDim2.new(0.5, 0, 0.5, 0)
fovRingFrame.BackgroundTransparency, fovRingFrame.Visible, fovRingFrame.Parent = 1, false, TracerGui
TM.addCorner(fovRingFrame, 999)
TM.addStroke(fovRingFrame, Color3.fromRGB(255, 255, 255), 1.9, 0.12)
TM.fovRingFrame = fovRingFrame

local FloatingTPGui = Instance.new("ScreenGui")
FloatingTPGui.Name, FloatingTPGui.ResetOnSpawn, FloatingTPGui.IgnoreGuiInset, FloatingTPGui.DisplayOrder, FloatingTPGui.ZIndexBehavior, FloatingTPGui.Parent =
	"ThaiMionElite_TPFloatingGui", false, true, 60, Enum.ZIndexBehavior.Sibling, TM.PGui
TM.FloatingTPGui = FloatingTPGui

local function teleportAlongScreenCenter()
	local cam = Workspace.CurrentCamera
	if not cam then return end
	local myChar = LocalPlayer.Character
	local myRoot = myChar and (myChar:FindFirstChild("HumanoidRootPart") or myChar:FindFirstChild("Torso") or myChar:FindFirstChild("UpperTorso"))
	local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
	if not myChar or not myRoot then return end

	local viewportCenter = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
	local unitRay = cam:ViewportPointToRay(viewportCenter.X, viewportCenter.Y)
	local params = RaycastParams.new()
	params.FilterType, params.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, { myChar }
	local result = Workspace:Raycast(unitRay.Origin, unitRay.Direction * 1000, params)
	local destPos = result and (result.Position + Vector3.new(0, 2.2, 0)) or (unitRay.Origin + unitRay.Direction * 1000)
	local flatLook = Vector3.new(unitRay.Direction.X, 0, unitRay.Direction.Z)
	local finalCFrame = (flatLook.Magnitude > 0.001) and CFrame.lookAt(destPos, destPos + flatLook) or CFrame.new(destPos)

	if myHum then myHum.Sit, myHum.PlatformStand = false, false end
	myRoot.AssemblyLinearVelocity, myRoot.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
	myRoot.CFrame = finalCFrame
	pcall(function() myChar:PivotTo(finalCFrame) end)
end

local QuickTPBtn = Instance.new("TextButton")
QuickTPBtn.Name, QuickTPBtn.Size, QuickTPBtn.Position = "QuickTPButton", UDim2.new(0, 126, 0, 38), UDim2.new(0, 260, 0, 250)
QuickTPBtn.BackgroundColor3, QuickTPBtn.BackgroundTransparency, QuickTPBtn.BorderSizePixel = T.GlassMain, 0.54, 0
QuickTPBtn.Text, QuickTPBtn.TextColor3, QuickTPBtn.TextSize, QuickTPBtn.Font = "TP TM", T.TextDark, 13, Enum.Font.GothamBold
QuickTPBtn.AutoButtonColor, QuickTPBtn.Active, QuickTPBtn.ZIndex, QuickTPBtn.Visible, QuickTPBtn.Parent = false, true, 25, false, FloatingTPGui
TM.addCorner(QuickTPBtn, 999)
TM.addStroke(QuickTPBtn, T.StrokeGlass, 1.4, 0.2)
TM.addGlassSheen(QuickTPBtn, 999)
TM.attachFreeDrag(QuickTPBtn, QuickTPBtn, teleportAlongScreenCenter)
TM.QuickTPBtn = QuickTPBtn

local FlyTMBtn = Instance.new("TextButton")
FlyTMBtn.Name, FlyTMBtn.Size, FlyTMBtn.Position = "FlyTMButton", UDim2.new(0, 112, 0, 34), UDim2.new(0, 136, 0, 252)
FlyTMBtn.BackgroundColor3, FlyTMBtn.BackgroundTransparency, FlyTMBtn.BorderSizePixel = T.GlassMain, 0.54, 0
FlyTMBtn.Text, FlyTMBtn.TextColor3, FlyTMBtn.TextSize, FlyTMBtn.Font = "Fly TM: OFF", T.TextDark, 12, Enum.Font.GothamBold
FlyTMBtn.AutoButtonColor, FlyTMBtn.Active, FlyTMBtn.ZIndex, FlyTMBtn.Visible, FlyTMBtn.Parent = false, true, 25, false, FloatingTPGui
TM.addCorner(FlyTMBtn, 999)
local flyBtnStroke = TM.addStroke(FlyTMBtn, T.StrokeGlass, 1.35, 0.2)
TM.addGlassSheen(FlyTMBtn, 999)
TM.FlyTMBtn = FlyTMBtn

function TM.refreshFlyTMVisual()
	if not FlyTMBtn then return end
	FlyTMBtn.Visible = S.flyButtonActive and true or false
	if S.flyEnabled then
		FlyTMBtn.Text = "Fly TM: ON"
		FlyTMBtn.BackgroundColor3 = T.AccentBlue
		FlyTMBtn.BackgroundTransparency = 0.16
		FlyTMBtn.TextColor3 = T.TextLight
		if flyBtnStroke then flyBtnStroke.Color = T.StrokeGlass end
	else
		FlyTMBtn.Text = "Fly TM: OFF"
		FlyTMBtn.BackgroundColor3 = T.GlassMain
		FlyTMBtn.BackgroundTransparency = 0.54
		FlyTMBtn.TextColor3 = T.TextDark
		if flyBtnStroke then flyBtnStroke.Color = T.StrokeGlass end
	end
end

TM.attachFreeDrag(FlyTMBtn, FlyTMBtn, function()
	local nextFly = not S.flyEnabled
	if TM.setters.fly then TM.setters.fly(nextFly) else S.flyEnabled = nextFly TM.refreshFlyTMVisual() end
	TM.bubblePop(FlyTMBtn)
end)
local S = TM.state
local LocalPlayer = TM.LocalPlayer
local UserInputService = TM.Services.UserInputService

local mainPage = TM.pages.Main

local _, setSpeed = TM.makeToggleRow(mainPage, "Speed", false, function(on)
	S.speedEnabled = on
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.WalkSpeed = on and S.speedValue or 16 end
end)
TM.setters.speed = setSpeed

TM.makeSliderCard(mainPage, "Speed", 16, 1000, S.speedValue, "", function(v)
	S.speedValue = v
	if S.speedEnabled then
		local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then hum.WalkSpeed = S.speedValue end
	end
end)

local _, setJump = TM.makeToggleRow(mainPage, "High Jump", false, function(on)
	S.jumpEnabled = on
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then TM.applyJumpToHumanoid(hum, on and S.jumpValue or 50) end
end)
TM.setters.jump = setJump

TM.makeSliderCard(mainPage, "Jump Power", 50, 450, S.jumpValue, "", function(v)
	S.jumpValue = v
	if S.jumpEnabled then
		local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then TM.applyJumpToHumanoid(hum, S.jumpValue) end
	end
end)

local _, setInfJump = TM.makeToggleRow(mainPage, "Infinite Jump", false, function(on) S.infJumpEnabled = on end)
TM.setters.infJump = setInfJump

UserInputService.JumpRequest:Connect(function()
	if not S.infJumpEnabled then return end
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso"))
	if hum and root then
		pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
		local boostY = S.jumpEnabled and math.clamp(S.jumpValue * 0.75, 42, 180) or 52
		root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, boostY, root.AssemblyLinearVelocity.Z)
	end
end)

local _, setFly = TM.makeToggleRow(mainPage, "Fly (Fly TM)", false, function(on)
	S.flyEnabled = on
	S.flyButtonActive = on or S.flyButtonActive
	if on then
		S.flyButtonActive = true
		if TM.setters.flyBtn then TM.setters.flyBtn(true) end
	end
	TM.refreshFlyTMVisual()
end)
TM.setters.fly = setFly

local _, setFlyBtn = TM.makeToggleRow(mainPage, "Show Fly TM Button", false, function(on)
	S.flyButtonActive = on
	TM.refreshFlyTMVisual()
	if on and TM.FlyTMBtn then
		TM.FlyTMBtn.Position = TM.clampPositionToScreen(TM.FlyTMBtn, TM.FlyTMBtn.AbsolutePosition.X, TM.FlyTMBtn.AbsolutePosition.Y)
		TM.bubblePop(TM.FlyTMBtn)
	end
end)
TM.setters.flyBtn = setFlyBtn

TM.makeSliderCard(mainPage, "Fly Speed", 16, 350, S.flySpeed, "", function(v) S.flySpeed = v end)

local _, setFixLag = TM.makeToggleRow(mainPage, "Fix Lag (Smooth Plastic)", false, function(on)
	S.fixLagEnabled = on
	if on then TM.startSmoothPlasticStrip() end
end)
TM.setters.fixLag = setFixLag

local _, setBrightMap = TM.makeToggleRow(mainPage, "Bright Map", false, function(on)
	S.brightMapEnabled = on
	TM.applyBrightMap(on)
end)
TM.setters.brightMap = setBrightMap
local S = TM.state
local T = TM.THEME
local LocalPlayer = TM.LocalPlayer

local toolPage = TM.pages["Tool TM"]
TM.makeTextInputCard(toolPage, "Sound Box ID", "", "Please enter the music ID", function(txt)
	S.soundIdInput = txt
	if S.soundBoxEnabled then TM.syncProximitySoundBox() end
end)

local _, setSoundBox = TM.makeToggleRow(toolPage, "My Sound Box", false, function(on)
	S.soundBoxEnabled = on
	if on then TM.syncProximitySoundBox() else TM.destroyFakeBoxSound() end
end)
TM.setters.soundBox = setSoundBox

local _, setSpam = TM.makeToggleRow(toolPage, "Spam Heavy Remz", false, function(on) S.spamHeavyEnabled = on end)
TM.setters.spam = setSpam

TM.makeSliderCard(toolPage, "Pull Range", 25, 700, S.pullRange, " m", function(v) S.pullRange = v end)

local _, setOrbit = TM.makeToggleRow(toolPage, "Pull Orbit", false, function(on) S.pullOrbitEnabled = on end)
TM.setters.orbit = setOrbit

local _, setEsp = TM.makeToggleRow(toolPage, "ESP Rainbow & Name", false, function(on)
	S.espEnabled = on
	if not on then TM.clearAllEsp() end
end)
TM.setters.esp = setEsp

local resetBtn = Instance.new("TextButton")
resetBtn.Size, resetBtn.BackgroundColor3, resetBtn.BackgroundTransparency = UDim2.new(1, -2, 0, 36), T.AccentRed, 0.16
resetBtn.BorderSizePixel, resetBtn.AutoButtonColor, resetBtn.Text = 0, false, "Restore / Reset All"
resetBtn.TextColor3, resetBtn.TextSize, resetBtn.Font, resetBtn.Parent = T.TextLight, 12, Enum.Font.GothamBold, toolPage
TM.addCorner(resetBtn, 999)
TM.addStroke(resetBtn, T.StrokeGlass, 1.15, 0.3)

resetBtn.Activated:Connect(function()
	TM.bubblePop(resetBtn)
	for _, fn in pairs(TM.setters) do fn(false) end
	for _, fn in pairs(TM.themeSetters) do fn(false) end
	TM.destroyFakeBoxSound()
	TM.applyShaderTimePreset(nil)
	TM.setCameraFovSafe(S.defaultCameraFov)
	TM.refreshFlyTMVisual()
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.WalkSpeed = 16 TM.applyJumpToHumanoid(hum, 50) end
end)
local S = TM.state
local aimPage = TM.pages.Aim

local _, setAimHead = TM.makeToggleRow(aimPage, "Aim Head (FOV)", false, function(on)
	S.aimHeadEnabled = on
	if TM.fovRingFrame then TM.fovRingFrame.Visible = on end
end)
TM.setters.aimHead = setAimHead

TM.makeSliderCard(aimPage, "Aim FOV", 40, 350, S.aimFov, " px", function(v)
	S.aimFov = v
	if TM.fovRingFrame then TM.fovRingFrame.Size = UDim2.new(0, S.aimFov * 2, 0, S.aimFov * 2) end
end)

local _, setCameraFov = TM.makeToggleRow(aimPage, "Custom Camera FOV", false, function(on)
	S.cameraFovEnabled = on
	TM.setCameraFovSafe(on and S.cameraFovDegrees or S.defaultCameraFov)
end)
TM.setters.cameraFov = setCameraFov

TM.makeSliderCard(aimPage, "Camera FOV (°)", 30, 120, S.cameraFovDegrees, "°", function(v)
	S.cameraFovDegrees = v
	if S.cameraFovEnabled then TM.setCameraFovSafe(S.cameraFovDegrees) end
end)

local _, setWallbang = TM.makeToggleRow(aimPage, "Wallbang", false, function(on) S.wallbangEnabled = on end)
TM.setters.wallbang = setWallbang

local _, setNoclipAim = TM.makeToggleRow(aimPage, "Noclip (Đi xuyên tường)", false, function(on)
	S.noclipEnabled = on
end)
TM.setters.noclip = setNoclipAim
local S = TM.state
local antiPage = TM.pages["Anti-System"]

local _, setAntiAfk = TM.makeToggleRow(antiPage, "Anti-AFK", false, function(on) S.antiAfkEnabled = on end)
TM.setters.antiAfk = setAntiAfk

local _, setAntiFling = TM.makeToggleRow(antiPage, "Anti-Fling", false, function(on)
	S.antiFlingEnabled = on
	TM.syncAntiFlingCollisions()
end)
TM.setters.antiFling = setAntiFling

local _, setAntiAim = TM.makeToggleRow(antiPage, "Anti-Aim (Spinbot)", false, function(on) S.antiAimEnabled = on end)
TM.setters.antiAim = setAntiAim

local _, setAntiVoid = TM.makeToggleRow(antiPage, "Anti-Void", false, function(on) S.antiVoidEnabled = on end)
TM.setters.antiVoid = setAntiVoid

local _, setAntiRagdoll = TM.makeToggleRow(antiPage, "Anti-Ragdoll / Anti-Stun", false, function(on)
	S.antiRagdollEnabled = on
	if on then TM.clearRagdollConstraints() end
end)
TM.setters.antiRagdoll = setAntiRagdoll
local S = TM.state
local autoPage = TM.pages["Auto-Farm"]

local _, setAutoLoot = TM.makeToggleRow(autoPage, "Auto-Loot (Fast Pickup)", false, function(on)
	S.autoLootEnabled = on
	if on then TM.runAutoLootAndEquip() end
end)
TM.setters.autoLoot = setAutoLoot

local _, setAutoEquip = TM.makeToggleRow(autoPage, "Auto Equip / Use", false, function(on)
	S.autoEquipEnabled = on
	if on then TM.runAutoLootAndEquip() end
end)
TM.setters.autoEquip = setAutoEquip

local _, setAutoRejoin = TM.makeToggleRow(autoPage, "Auto Rejoin", false, function(on) S.autoRejoinEnabled = on end)
TM.setters.autoRejoin = setAutoRejoin

local _, setAutoHop = TM.makeToggleRow(autoPage, "Auto Server Hop", false, function(on)
	S.autoServerHopEnabled = on
	if on then TM.triggerAutoServerHop() end
end)
TM.setters.autoHop = setAutoHop

local _, setAutoClick = TM.makeToggleRow(autoPage, "Auto Click / Tap", false, function(on) S.autoClickEnabled = on end)
TM.setters.autoClick = setAutoClick

TM.makeSliderCard(autoPage, "Tap Delay (ms)", 20, 500, math.floor(S.autoClickInterval * 1000 + 0.5), " ms", function(v)
	S.autoClickInterval = math.max(0.02, v / 1000)
end)

local _, setAutoReset = TM.makeToggleRow(autoPage, "Auto Reset", false, function(on)
	S.autoResetEnabled = on
	if on then
		TM.triggerAutoReset()
		task.defer(function()
			S.autoResetEnabled = false
			if TM.setters.autoReset then TM.setters.autoReset(false) end
		end)
	end
end)
TM.setters.autoReset = setAutoReset
local S = TM.state
local T = TM.THEME

local fakeFpsPage = TM.pages["Fake FPS"]
_, TM.setFakeFpsInput = TM.makeNumberInputCard(fakeFpsPage, "Fake FPS", 1, 10000, S.fakeFpsValue, " FPS", function(v)
	S.fakeFpsValue = v
	TM.applyFakeFpsToSupportedHeadUi()
end)

local _, setFakeFps = TM.makeToggleRow(fakeFpsPage, "Fake FPS (Head Map)", false, function(on)
	S.fakeFpsEnabled = on
	if on then TM.applyFakeFpsToSupportedHeadUi() end
end)
TM.setters.fakeFps = setFakeFps

TM.makeNoteCard(fakeFpsPage, "Note: This is only for use in maps that display FPS")

_, TM.setFakePingInput = TM.makeNumberInputCard(fakeFpsPage, "Fake Ping", 1, 999, S.fakePingValue, " ms", function(v)
	S.fakePingValue = v
	TM.applyFakePingToSupportedUi()
end)

local _, setFakePing = TM.makeToggleRow(fakeFpsPage, "Fake Ping (ms)", false, function(on)
	S.fakePingEnabled = on
	if on then TM.applyFakePingToSupportedUi() end
end)
TM.setters.fakePing = setFakePing

local fakeDevicePage = TM.pages["Fake Device"]
local devicePickerFrame = Instance.new("Frame")
devicePickerFrame.Size, devicePickerFrame.BackgroundColor3, devicePickerFrame.BackgroundTransparency, devicePickerFrame.BorderSizePixel =
	UDim2.new(1, -2, 0, 68), T.GlassRow, T.GlassRowAlpha, 0
devicePickerFrame.Parent = fakeDevicePage
TM.addCorner(devicePickerFrame, 18)
TM.addStroke(devicePickerFrame, T.StrokeGlass, 1.15, 0.35)

local deviceHeaderLbl = Instance.new("TextLabel")
deviceHeaderLbl.Size, deviceHeaderLbl.Position, deviceHeaderLbl.BackgroundTransparency = UDim2.new(1, -16, 0, 18), UDim2.new(0, 12, 0, 4), 1
deviceHeaderLbl.Text, deviceHeaderLbl.TextColor3, deviceHeaderLbl.TextSize = "Device Format", T.TextDark, 11
deviceHeaderLbl.Font, deviceHeaderLbl.TextXAlignment, deviceHeaderLbl.Parent = Enum.Font.GothamBold, Enum.TextXAlignment.Left, devicePickerFrame

local deviceGrid = Instance.new("Frame")
deviceGrid.Size, deviceGrid.Position, deviceGrid.BackgroundTransparency, deviceGrid.Parent = UDim2.new(1, -16, 0, 42), UDim2.new(0, 8, 0, 22), 1, devicePickerFrame

local gridLayout = Instance.new("UIGridLayout")
gridLayout.CellSize, gridLayout.CellPadding, gridLayout.SortOrder, gridLayout.Parent = UDim2.new(0.24, -2, 0, 19), UDim2.new(0, 4, 0, 4), Enum.SortOrder.LayoutOrder, deviceGrid

local deviceOrder = { "iOS", "Android", "Windows", "Linux", "macOS", "PlayStation", "Xbox" }
local deviceButtons = {}

local function refreshDeviceButtons()
	for name, btn in pairs(deviceButtons) do
		local selected = (S.fakeDevicePlatform == name)
		btn.BackgroundColor3 = selected and T.AccentBlue or Color3.fromRGB(255, 255, 255)
		btn.BackgroundTransparency = selected and 0.14 or 0.45
		btn.TextColor3 = selected and T.TextLight or T.TextDark
	end
end

for i, devName in ipairs(deviceOrder) do
	local btn = Instance.new("TextButton")
	btn.LayoutOrder, btn.BackgroundColor3, btn.BackgroundTransparency, btn.BorderSizePixel = i, Color3.fromRGB(255, 255, 255), 0.45, 0
	btn.AutoButtonColor, btn.Text, btn.TextColor3, btn.TextSize = false, devName, T.TextDark, 10
	btn.Font, btn.TextTruncate, btn.Parent = Enum.Font.GothamBold, Enum.TextTruncate.AtEnd, deviceGrid
	TM.addCorner(btn, 999)
	TM.addStroke(btn, T.StrokeGlass, 1, 0.35)
	btn.Activated:Connect(function()
		S.fakeDevicePlatform = devName
		refreshDeviceButtons()
		TM.bubblePop(btn)
		if S.fakeDeviceEnabled then
			TM.installDeviceHookIfSupported()
			TM.applyFakeDeviceToCharacterAndUi()
		end
	end)
	deviceButtons[devName] = btn
end
refreshDeviceButtons()

local _, setFakeDevice = TM.makeToggleRow(fakeDevicePage, "Fake Device / OS", false, function(on)
	S.fakeDeviceEnabled = on
	if on then
		TM.installDeviceHookIfSupported()
		TM.applyFakeDeviceToCharacterAndUi()
	end
end)
TM.setters.fakeDevice = setFakeDevice
local S = TM.state
local T = TM.THEME
local Players = TM.Services.Players
local LocalPlayer = TM.LocalPlayer

local tpPage = TM.pages.Teleport
local _, setTpBtn = TM.makeToggleRow(tpPage, "Activate TP Button", false, function(on)
	S.tpButtonActive = on
	if TM.QuickTPBtn then
		TM.QuickTPBtn.Visible = on
		if on then
			TM.QuickTPBtn.Position = TM.clampPositionToScreen(TM.QuickTPBtn, TM.QuickTPBtn.AbsolutePosition.X, TM.QuickTPBtn.AbsolutePosition.Y)
			TM.bubblePop(TM.QuickTPBtn)
		end
	end
end)
TM.setters.tpBtn = setTpBtn

local playerListFrame = Instance.new("ScrollingFrame")
playerListFrame.Size, playerListFrame.BackgroundColor3, playerListFrame.BackgroundTransparency, playerListFrame.BorderSizePixel =
	UDim2.new(1, -2, 0, 108), T.GlassRow, T.GlassRowAlpha, 0
playerListFrame.ScrollBarThickness, playerListFrame.ScrollBarImageColor3 = 3, T.AccentBlue
playerListFrame.CanvasSize, playerListFrame.AutomaticCanvasSize, playerListFrame.Parent = UDim2.new(0, 0, 0, 0), Enum.AutomaticSize.Y, tpPage
TM.addCorner(playerListFrame, 20)
TM.addStroke(playerListFrame, T.StrokeGlass, 1.15, 0.35)

local playerListPad = Instance.new("UIPadding")
playerListPad.PaddingTop, playerListPad.PaddingBottom, playerListPad.PaddingLeft, playerListPad.PaddingRight = UDim.new(0, 6), UDim.new(0, 6), UDim.new(0, 6), UDim.new(0, 6)
playerListPad.Parent = playerListFrame

local playerListLayout = Instance.new("UIListLayout")
playerListLayout.Padding, playerListLayout.Parent = UDim.new(0, 5), playerListFrame

local playerRowButtons = {}
local function updatePlayerRowVisuals()
	for plr, row in pairs(playerRowButtons) do
		if plr and plr.Parent and row and row.Parent then
			local isSel = (S.selectedTarget == plr)
			row.BackgroundColor3 = isSel and T.AccentGreen or Color3.fromRGB(255, 255, 255)
			row.BackgroundTransparency = isSel and 0.16 or 0.42
			row.TextColor3 = isSel and T.TextLight or T.TextDark
			row.Text = (isSel and "✓ " or "• ") .. plr.Name
		end
	end
end

local function rebuildPlayerList()
	for plr, row in pairs(playerRowButtons) do
		if row then pcall(function() row:Destroy() end) end
		playerRowButtons[plr] = nil
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local row = Instance.new("TextButton")
			row.Size, row.BackgroundColor3, row.BackgroundTransparency, row.BorderSizePixel = UDim2.new(1, -4, 0, 26), Color3.fromRGB(255, 255, 255), 0.42, 0
			row.AutoButtonColor, row.Text, row.TextColor3, row.TextSize = false, "• " .. plr.Name, T.TextDark, 11.5
			row.Font, row.TextXAlignment, row.Active, row.Parent = Enum.Font.GothamBold, Enum.TextXAlignment.Left, true, playerListFrame
			TM.addCorner(row, 999)
			TM.addStroke(row, T.StrokeGlass, 1.1, 0.35)
			row.MouseButton1Click:Connect(function()
				S.selectedTarget = plr
				updatePlayerRowVisuals()
				TM.bubblePop(row)
			end)
			playerRowButtons[plr] = row
		end
	end
	updatePlayerRowVisuals()
end

rebuildPlayerList()
Players.PlayerAdded:Connect(rebuildPlayerList)
Players.PlayerRemoving:Connect(function(plr)
	TM.clearEspForPlayer(plr)
	if S.selectedTarget == plr then S.selectedTarget = nil end
	rebuildPlayerList()
end)

local _, setStickFront = TM.makeToggleRow(tpPage, "Stick Front", false, function(on) S.stickFrontEnabled = on end)
TM.setters.stickFront = setStickFront

local _, setFlingTarget = TM.makeToggleRow(tpPage, "Fling Target", false, function(on) S.flingTargetEnabled = on end)
TM.setters.flingTarget = setFlingTarget

local themePage = TM.pages.Theme
local themeLock = false
local function selectTimeTheme(presetKey, enabledState)
	if themeLock then return end
	themeLock = true
	for k, fn in pairs(TM.themeSetters) do
		if k ~= presetKey then fn(false) end
	end
	themeLock = false
	TM.applyShaderTimePreset(enabledState and presetKey or nil)
end

for _, presetName in ipairs({ "Daytime", "Sunset", "Night", "Cloudy", "Shore" }) do
	local _, setter = TM.makeToggleRow(themePage, presetName, false, function(on) selectTimeTheme(presetName, on) end)
	TM.themeSetters[presetName] = setter
end

local resetThemeBtn = Instance.new("TextButton")
resetThemeBtn.Size, resetThemeBtn.BackgroundColor3, resetThemeBtn.BackgroundTransparency = UDim2.new(1, -2, 0, 36), T.AccentBlue, 0.16
resetThemeBtn.BorderSizePixel, resetThemeBtn.AutoButtonColor, resetThemeBtn.Text = 0, false, "Reset Default Theme"
resetThemeBtn.TextColor3, resetThemeBtn.TextSize, resetThemeBtn.Font, resetThemeBtn.Parent = T.TextLight, 12, Enum.Font.GothamBold, themePage
TM.addCorner(resetThemeBtn, 999)
TM.addStroke(resetThemeBtn, T.StrokeGlass, 1.15, 0.3)
resetThemeBtn.Activated:Connect(function()
	TM.bubblePop(resetThemeBtn)
	for _, fn in pairs(TM.themeSetters) do fn(false) end
	TM.applyShaderTimePreset(nil)
end)
local S = TM.state
local Players = TM.Services.Players
local Workspace = TM.Services.Workspace
local RunService = TM.Services.RunService
local Lighting = TM.Services.Lighting
local VirtualUser = TM.Services.VirtualUser
local LocalPlayer = TM.LocalPlayer

function TM.getTargetHeadOrRoot(plr)
	if not plr or not plr.Parent then return nil, nil end
	local char = plr.Character
	if not char then return nil, nil end
	local head = char:FindFirstChild("Head")
	local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso") or char:FindFirstChildWhichIsA("BasePart")
	return head, root
end

function TM.getBestTargetInFov()
	local cam = Workspace.CurrentCamera
	if not cam then return nil end
	local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
	local bestHead, bestDist = nil, S.aimFov
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			local head = plr.Character:FindFirstChild("Head")
			local hum = plr.Character:FindFirstChildOfClass("Humanoid")
			if head and hum and hum.Health > 0 then
				local screenPos, onScreen = cam:WorldToViewportPoint(head.Position)
				if onScreen and screenPos.Z > 0 then
					local d = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
					if d <= bestDist then
						local clearLine = true
						if not S.wallbangEnabled then
							local params = RaycastParams.new()
							params.FilterType, params.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, { LocalPlayer.Character, plr.Character }
							if Workspace:Raycast(cam.CFrame.Position, head.Position - cam.CFrame.Position, params) then clearLine = false end
						end
						if clearLine then bestDist, bestHead = d, head end
					end
				end
			end
		end
	end
	return bestHead
end

TM.unanchoredParts, TM.unanchoredLookup, TM.pulledCollisionCache = TM.unanchoredParts or {}, TM.unanchoredLookup or {}, TM.pulledCollisionCache or {}

local function isCharacterPart(part)
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Character and part:IsDescendantOf(plr.Character) then return true end
	end
	return false
end

local function isVehicleSeatPart(part) return part:IsA("VehicleSeat") or part:IsA("Seat") end

local function trackPotentialGravityPart(inst)
	if not inst or not inst:IsA("BasePart") or inst.Name == "Terrain" or inst:IsDescendantOf(Workspace.Terrain) then return end
	if inst.Anchored or TM.unanchoredLookup[inst] then return end
	TM.unanchoredLookup[inst] = true
	table.insert(TM.unanchoredParts, inst)
end

local function untrackGravityPart(inst)
	if not TM.unanchoredLookup[inst] then return end
	TM.unanchoredLookup[inst], TM.pulledCollisionCache[inst] = nil, nil
	for i = #TM.unanchoredParts, 1, -1 do
		if TM.unanchoredParts[i] == inst then table.remove(TM.unanchoredParts, i) break end
	end
end

function TM.restorePulledParts()
	for part, prevCollide in pairs(TM.pulledCollisionCache) do
		if part and part.Parent then
			pcall(function()
				part.CanCollide = prevCollide
				local bv = part:FindFirstChild("TM_Pull_BV")
				if bv then bv:Destroy() end
			end)
		end
	end
	TM.pulledCollisionCache = {}
end

task.spawn(function()
	local okList, all = pcall(function() return Workspace:GetDescendants() end)
	if not okList or not all then return end
	for i = 1, math.min(#all, 2500) do
		trackPotentialGravityPart(all[i])
		if i % 350 == 0 then task.wait() end
	end
end)

Workspace.DescendantAdded:Connect(function(inst) if inst:IsA("BasePart") then trackPotentialGravityPart(inst) end end)
Workspace.DescendantRemoving:Connect(function(inst) if TM.unanchoredLookup[inst] then untrackGravityPart(inst) end end)

local lastRemoteScan, lastFakeFpsBroadcast, lastFullPartRefresh, lastAutoLootClock, lastAutoClickClock = 0, 0, 0, 0, 0
local cachedRemotes, spamPulseTimer, orbitAngle = {}, 0, 0

local function refreshAllUnanchoredParts()
	local okList, all = pcall(function() return Workspace:GetDescendants() end)
	if not okList or not all then return end
	for i = 1, math.min(#all, 2500) do
		local inst = all[i]
		if inst and inst:IsA("BasePart") and not inst.Anchored and not TM.unanchoredLookup[inst] and inst.Name ~= "Terrain" then
			TM.unanchoredLookup[inst] = true
			table.insert(TM.unanchoredParts, inst)
		end
	end
end

local function refreshSpamRemotes()
	local list, keywords = {}, { "heavy", "remz", "skill", "atk", "attack", "hit", "damage", "swing", "punch", "shoot", "fire", "use", "item", "tool", "drop", "spawn", "throw", "equip", "action", "ability", "cast" }
	for _, desc in ipairs(game:GetDescendants()) do
		if desc:IsA("RemoteEvent") or desc:IsA("RemoteFunction") then
			local lowerName = string.lower(desc.Name)
			for _, kw in ipairs(keywords) do
				if string.find(lowerName, kw, 1, true) then table.insert(list, desc) break end
			end
			if #list >= 65 then break end
		end
	end
	cachedRemotes = list
end

local function broadcastFakeFpsRemotes(val)
	for _, desc in ipairs(game:GetDescendants()) do
		if desc:IsA("RemoteEvent") and string.find(string.lower(desc.Name), "fps", 1, true) then
			pcall(function() desc:FireServer(val) end)
		end
	end
end

RunService.Stepped:Connect(function()
	if (S.noclipEnabled or S.flingTargetEnabled or S.flyEnabled) and LocalPlayer.Character then
		for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
			if part:IsA("BasePart") then part.CanCollide = false end
		end
	end
end)

RunService.Heartbeat:Connect(function(dt)
	local now = tick()
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso"))

	if S.antiVoidEnabled and root and hum and hum.Health > 0 then
		if root.Position.Y > -65 and root.AssemblyLinearVelocity.Y > -45 then
			S.lastSafePos = root.CFrame
		elseif root.Position.Y < -85 and S.lastSafePos then
			root.AssemblyLinearVelocity, root.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
			root.CFrame = S.lastSafePos + Vector3.new(0, 3, 0)
			pcall(function() char:PivotTo(root.CFrame) end)
		end
	end

	if S.antiRagdollEnabled then TM.clearRagdollConstraints() end
	if S.antiFlingEnabled then TM.syncAntiFlingCollisions() end

	if S.antiAimEnabled and root then
		S.antiAimAngle = (S.antiAimAngle + dt * 36) % (math.pi * 2)
		local _, yaw, _ = root.CFrame:ToEulerAnglesYXZ()
		root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, yaw + dt * 36, 0)
	end

	if S.flyEnabled and root and hum then
		local cam = Workspace.CurrentCamera
		local moveDir = hum.MoveDirection
		local vel = Vector3.zero
		if moveDir.Magnitude > 0.01 and cam then
			local lookFlat = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
			local forwardUnit = lookFlat.Magnitude > 0.001 and lookFlat.Unit or Vector3.new(0, 0, -1)
			local rightFlat = Vector3.new(cam.CFrame.RightVector.X, 0, cam.CFrame.RightVector.Z)
			local rightUnit = rightFlat.Magnitude > 0.001 and rightFlat.Unit or Vector3.new(1, 0, 0)
			local fDot = moveDir:Dot(forwardUnit)
			local rDot = moveDir:Dot(rightUnit)
			local dir3D = (cam.CFrame.LookVector * fDot) + (rightUnit * rDot)
			if dir3D.Magnitude > 0.001 then vel = dir3D.Unit * S.flySpeed end
		end
		hum.PlatformStand = false
		root.AssemblyLinearVelocity, root.AssemblyAngularVelocity = vel, Vector3.zero
		root.CFrame = root.CFrame + (vel * dt)
	end

	if (S.autoLootEnabled or S.autoEquipEnabled) and (now - lastAutoLootClock >= 0.45) then
		lastAutoLootClock = now
		TM.runAutoLootAndEquip()
	end

	if S.autoClickEnabled and (now - lastAutoClickClock >= S.autoClickInterval) then
		lastAutoClickClock = now
		if char then
			for _, child in ipairs(char:GetChildren()) do
				if child:IsA("Tool") then pcall(function() child:Activate() end) end
			end
		end
		pcall(function()
			local cam = Workspace.CurrentCamera
			local pt = cam and Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5) or Vector2.new(300, 300)
			if VirtualUser.Button1Down and VirtualUser.Button1Up then
				VirtualUser:Button1Down(pt)
				VirtualUser:Button1Up(pt)
			end
		end)
	end

	if S.lockedClockTime ~= nil and Lighting.ClockTime ~= S.lockedClockTime then
		pcall(function()
			Lighting.ClockTime = S.lockedClockTime
			if S.lockedLatitude ~= nil then Lighting.GeographicLatitude = S.lockedLatitude end
		end)
	end
	if S.activeThemePreset then TM.updateGroundBounceFollow() end
	if S.soundBoxEnabled then TM.syncProximitySoundBox() end
	if hum and S.speedEnabled and hum.WalkSpeed ~= S.speedValue then hum.WalkSpeed = S.speedValue end
	if hum and S.jumpEnabled then TM.applyJumpToHumanoid(hum, S.jumpValue) end

	if S.fakeFpsEnabled then
		TM.applyFakeFpsToSupportedHeadUi()
		if now - lastFakeFpsBroadcast >= 0.75 then
			lastFakeFpsBroadcast = now
			broadcastFakeFpsRemotes(S.fakeFpsValue)
		end
	end
	if S.fakePingEnabled then TM.applyFakePingToSupportedUi() end
	if S.fakeDeviceEnabled then TM.applyFakeDeviceToCharacterAndUi() end

	if S.brightMapEnabled and Lighting.ClockTime ~= 14 then
		pcall(function() Lighting.ClockTime, Lighting.Brightness, Lighting.GlobalShadows = 14, 2.6, false end)
	end

	if S.stickFrontEnabled and S.selectedTarget and char and root then
		local tHead, tRoot = TM.getTargetHeadOrRoot(S.selectedTarget)
		local anchorPart = tHead or tRoot
		if anchorPart then
			local facePos = anchorPart.Position + anchorPart.CFrame.LookVector * 3.0
			local stickCF = CFrame.lookAt(facePos, Vector3.new(anchorPart.Position.X, facePos.Y, anchorPart.Position.Z))
			if hum then hum.Sit, hum.PlatformStand = false, false end
			root.AssemblyLinearVelocity, root.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
			root.CFrame = stickCF
			pcall(function() char:PivotTo(stickCF) end)
		end
	end

	if S.flingTargetEnabled and S.selectedTarget and char and root then
		local _, tRoot = TM.getTargetHeadOrRoot(S.selectedTarget)
		if tRoot then
			S.flingSpinAngle += dt * 85
			local wave = math.sin(S.flingSpinAngle * 0.7)
			local slamPos = tRoot.Position + Vector3.new(math.cos(S.flingSpinAngle) * 1.1, wave * 1.1, math.sin(S.flingSpinAngle) * 1.1) + (tRoot.AssemblyLinearVelocity * 0.045)
			local slamCF = CFrame.new(slamPos) * CFrame.Angles(S.flingSpinAngle * 2.2, S.flingSpinAngle * 3.1, math.rad(75 * wave))
			if hum then hum.Sit = false end
			root.CFrame = slamCF
			pcall(function() char:PivotTo(slamCF) end)
			root.AssemblyLinearVelocity = Vector3.new(math.cos(S.flingSpinAngle) * 0.95, 1.85, math.sin(S.flingSpinAngle) * 0.95).Unit * 380
			root.AssemblyAngularVelocity = Vector3.new(1100, 1400, 1100)
		end
	end

	if S.pullOrbitEnabled and root and char then
		pcall(function()
			LocalPlayer.SimulationRadius, LocalPlayer.MaximumSimulationRadius = 10000, 10000
			if sethiddenproperty then
				sethiddenproperty(LocalPlayer, "SimulationRadius", 10000)
				sethiddenproperty(LocalPlayer, "MaximumSimulationRadius", 10000)
			end
		end)
		if now - lastFullPartRefresh >= 3.0 then lastFullPartRefresh = now refreshAllUnanchoredParts() end
		orbitAngle += dt * 7.5
		local rootPos, pulledCount = root.Position, 0
		for i = #TM.unanchoredParts, 1, -1 do
			local obj = TM.unanchoredParts[i]
			if not obj or not obj.Parent or obj.Anchored then
				TM.unanchoredLookup[obj], TM.pulledCollisionCache[obj] = nil, nil
				table.remove(TM.unanchoredParts, i)
			elseif not obj:IsDescendantOf(char) and not isCharacterPart(obj) and not isVehicleSeatPart(obj) then
				if (rootPos - obj.Position).Magnitude <= S.pullRange then
					pulledCount += 1
					if TM.pulledCollisionCache[obj] == nil then TM.pulledCollisionCache[obj] = obj.CanCollide end
					pcall(function() obj.CanCollide, obj.Massless = false, true end)
					local ringRadius = 6.5 + ((pulledCount % 6) * 3.2)
					local heightOffset = 1.5 + ((pulledCount % 7) * 1.8)
					local theta = orbitAngle + (pulledCount * 0.38)
					local desiredPos = rootPos + Vector3.new(math.cos(theta) * ringRadius, heightOffset, math.sin(theta) * ringRadius)
					local vel = (desiredPos - obj.Position) * 24
					if vel.Magnitude > 260 then vel = vel.Unit * 260 end
					pcall(function()
						obj.AssemblyLinearVelocity, obj.AssemblyAngularVelocity = vel, Vector3.new(20, 34, 20)
						local bv = obj:FindFirstChild("TM_Pull_BV") or Instance.new("BodyVelocity")
						bv.Name, bv.MaxForce, bv.P, bv.Velocity, bv.Parent = "TM_Pull_BV", Vector3.new(1e7, 1e7, 1e7), 12000, vel, obj
					end)
				end
			end
		end
	elseif next(TM.pulledCollisionCache) ~= nil then
		TM.restorePulledParts()
	end

	if S.spamHeavyEnabled then
		if now - lastRemoteScan >= 1.5 then lastRemoteScan = now refreshSpamRemotes() end
		spamPulseTimer += dt
		if spamPulseTimer >= 0.06 then
			spamPulseTimer = 0
			if char then
				for _, child in ipairs(char:GetChildren()) do
					if child:IsA("Tool") then pcall(function() child:Activate() end) end
				end
			end
			for _, remote in ipairs(cachedRemotes) do
				if remote and remote.Parent then
					if remote:IsA("RemoteEvent") then pcall(function() remote:FireServer() end)
					elseif remote:IsA("RemoteFunction") then task.spawn(function() pcall(function() remote:InvokeServer() end) end) end
				end
			end
		end
	end
end)
local S = TM.state
local T = TM.THEME
local TweenService = TM.Services.TweenService
local RunService = TM.Services.RunService
local Workspace = TM.Services.Workspace
local Players = TM.Services.Players
local Stats = TM.Services.Stats
local TeleportService = TM.Services.TeleportService
local LocalPlayer = TM.LocalPlayer

local fpsCounter, fpsTimer, statsBubbleClock = 0, 0, 0

local function getPingMs()
	if S.fakePingEnabled then return math.max(0, math.floor(tonumber(S.fakePingValue) or 0)) end
	local pingVal = 0
	pcall(function()
		local net = Stats and Stats:FindFirstChild("Network")
		local item = net and net:FindFirstChild("ServerStatsItem") and net.ServerStatsItem:FindFirstChild("Data Ping")
		if item then pingVal = math.max(0, math.floor(item:GetValue() + 0.5)) end
	end)
	return pingVal
end

local function getMemoryMb()
	local memMb = 0
	pcall(function() if Stats and Stats.GetTotalMemoryUsageMb then memMb = math.max(0, math.floor(Stats:GetTotalMemoryUsageMb() + 0.5)) end end)
	return memMb
end

local statsScale = TM.TopStatsBar and TM.TopStatsBar:FindFirstChildOfClass("UIScale")
if TM.TopStatsBar and not statsScale then
	statsScale = Instance.new("UIScale")
	statsScale.Scale, statsScale.Parent = 1, TM.TopStatsBar
end

RunService.RenderStepped:Connect(function(dt)
	fpsCounter += 1
	fpsTimer += dt
	statsBubbleClock += dt

	if statsScale and TM.TopStatsBar and TM.TopStatsBar.Visible then
		statsScale.Scale = 1 + (math.sin(statsBubbleClock * 2.4) * 0.014)
	end

	if fpsTimer >= 0.5 then
		local fpsNow = S.fakeFpsEnabled and math.max(1, math.floor(tonumber(S.fakeFpsValue) or 60)) or math.max(1, math.floor(fpsCounter / fpsTimer + 0.5))
		if TM.StatsLabel then
			local devTag = S.fakeDeviceEnabled and (" • " .. tostring(S.fakeDevicePlatform)) or ""
			TM.StatsLabel.Text = string.format("FPS %d • %dms • %dMB%s", fpsNow, getPingMs(), getMemoryMb(), devTag)
		end
		fpsCounter, fpsTimer = 0, 0
	end

	local cam = Workspace.CurrentCamera
	if cam then
		if S.cameraFovEnabled then
			local curFov = 70
			pcall(function() curFov = cam.FieldOfView end)
			if math.abs(curFov - S.cameraFovDegrees) > 0.1 then TM.setCameraFovSafe(S.cameraFovDegrees) end
		else
			pcall(function() S.defaultCameraFov = cam.FieldOfView end)
		end
	end

	local center = cam and Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5) or Vector2.zero
	if TM.fovRingFrame then
		TM.fovRingFrame.Visible = S.aimHeadEnabled
		TM.fovRingFrame.Size = UDim2.new(0, S.aimFov * 2, 0, S.aimFov * 2)
		TM.fovRingFrame.Position = UDim2.new(0, center.X, 0, center.Y)
	end

	if S.aimHeadEnabled and cam then
		local head = TM.getBestTargetInFov()
		if head then pcall(function() cam.CFrame = CFrame.lookAt(cam.CFrame.Position, head.Position) end) end
	end

	if S.espEnabled then
		local rainbowColor = Color3.fromHSV((tick() * 0.25) % 1, 0.85, 1)
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and plr.Character then
				local head = plr.Character:FindFirstChild("Head")
				local hum = plr.Character:FindFirstChildOfClass("Humanoid")
				if head and hum and hum.Health > 0 then
					local data = TM.espObjects[plr]
					if not data then
						local hl = Instance.new("Highlight")
						hl.FillTransparency, hl.OutlineTransparency, hl.Parent = 0.7, 0, plr.Character
						local bb = Instance.new("BillboardGui")
						bb.Size, bb.StudsOffset, bb.AlwaysOnTop, bb.Parent = UDim2.new(0, 140, 0, 24), Vector3.new(0, 2.4, 0), true, head
						local lbl = Instance.new("TextLabel")
						lbl.Size, lbl.BackgroundTransparency, lbl.Font, lbl.TextSize, lbl.TextStrokeTransparency, lbl.Parent = UDim2.new(1, 0, 1, 0), 1, Enum.Font.GothamBold, 12, 0.2, bb
						data = { highlight = hl, billboard = bb, label = lbl }
						TM.espObjects[plr] = data
					end
					data.highlight.FillColor, data.highlight.OutlineColor, data.label.TextColor3 = rainbowColor, rainbowColor, rainbowColor
					local distStuds = 0
					if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
						distStuds = math.floor((head.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude)
					end
					data.label.Text = plr.Name .. " [" .. tostring(distStuds) .. "m]"
				else
					TM.clearEspForPlayer(plr)
				end
			end
		end
	end
end)

local rejoinTriggered = false
pcall(function()
	if TeleportService.TeleportInitFailed then
		TeleportService.TeleportInitFailed:Connect(function() rejoinTriggered = false end)
	end
end)
task.spawn(function()
	while task.wait(2) do
		if S.autoRejoinEnabled and not rejoinTriggered then
			local disconnected = false
			pcall(function()
				local promptGui = TM.PGui and TM.PGui:FindFirstChild("RobloxPromptGui")
				local overlay = promptGui and promptGui:FindFirstChild("promptOverlay")
				if overlay and overlay.Visible then disconnected = true end
			end)
			if disconnected then
				rejoinTriggered = true
				pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end)
				task.wait(8)
				rejoinTriggered = false
			end
		end
	end
end)

TM.selectTab("Main")
TM.setMenuOpen(false, true)

local LoaderOverlay = Instance.new("Frame")
LoaderOverlay.Name, LoaderOverlay.Size, LoaderOverlay.AnchorPoint, LoaderOverlay.Position =
	"LoaderOverlay", UDim2.new(0, 316, 0, 94), Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0.5, 0)
LoaderOverlay.BackgroundColor3, LoaderOverlay.BackgroundTransparency, LoaderOverlay.BorderSizePixel, LoaderOverlay.Parent =
	T.GlassMain, 0.54, 0, TM.ScreenGui
TM.addCorner(LoaderOverlay, 24)
TM.addStroke(LoaderOverlay, T.StrokeGlass, 1.45, 0.2)
TM.addGlassSheen(LoaderOverlay, 24)
TM.bubblePop(LoaderOverlay)

local LoaderTitle = Instance.new("TextLabel")
LoaderTitle.Size, LoaderTitle.Position, LoaderTitle.BackgroundTransparency = UDim2.new(1, -24, 0, 22), UDim2.new(0, 14, 0, 11), 1
LoaderTitle.Text, LoaderTitle.TextColor3, LoaderTitle.TextSize = "Loading THAIMION ELITE...", T.TextDark, 13
LoaderTitle.Font, LoaderTitle.TextXAlignment, LoaderTitle.Parent = Enum.Font.GothamBold, Enum.TextXAlignment.Left, LoaderOverlay

local PercentText = Instance.new("TextLabel")
PercentText.Size, PercentText.Position, PercentText.BackgroundTransparency = UDim2.new(0, 56, 0, 22), UDim2.new(1, -68, 0, 11), 1
PercentText.Text, PercentText.TextColor3, PercentText.TextSize = "0%", T.AccentBlue, 13
PercentText.Font, PercentText.TextXAlignment, PercentText.Parent = Enum.Font.GothamBold, Enum.TextXAlignment.Right, LoaderOverlay

local BarBg = Instance.new("Frame")
BarBg.Size, BarBg.Position, BarBg.BackgroundColor3, BarBg.BackgroundTransparency, BarBg.Parent =
	UDim2.new(1, -24, 0, 10), UDim2.new(0, 12, 0, 54), Color3.fromRGB(255, 255, 255), 0.45, LoaderOverlay
TM.addCorner(BarBg, 999)

local BarFill = Instance.new("Frame")
BarFill.Size, BarFill.BackgroundColor3, BarFill.Parent = UDim2.new(0, 0, 1, 0), T.AccentBlue, BarBg
TM.addCorner(BarFill, 999)

task.spawn(function()
	local tween = TweenService:Create(BarFill, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Size = UDim2.new(1, 0, 1, 0) })
	local stepConn = RunService.RenderStepped:Connect(function()
		local pct = math.clamp(math.floor(BarFill.Size.X.Scale * 100 + 0.5), 0, 100)
		PercentText.Text = tostring(pct) .. "%"
	end)
	tween:Play()
	tween.Completed:Wait()
	if stepConn then stepConn:Disconnect() end
	BarFill.Size, PercentText.Text = UDim2.new(1, 0, 1, 0), "100%"
	task.wait(0.22)
	LoaderOverlay:Destroy()
	if TM.MainFrame then TM.MainFrame.Visible = true TM.setMenuOpen(true, false) end
	if TM.TopStatsBar then TM.TopStatsBar.Visible = true TM.bubblePop(TM.TopStatsBar) end
	task.wait(0.1)
	TM.showSuccessBanner("Loaded Successfully", "THAIMION ELITE is ready")
end)
