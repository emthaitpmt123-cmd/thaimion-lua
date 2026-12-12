local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

local THEME = {
	GlassMain = Color3.fromRGB(246, 250, 255),
	GlassMainAlpha = 0.28,
	GlassCard = Color3.fromRGB(255, 255, 255),
	GlassCardAlpha = 0.36,
	AccentCyan = Color3.fromRGB(0, 150, 225),
	AccentBlue = Color3.fromRGB(24, 118, 232),
	AccentGreen = Color3.fromRGB(16, 175, 112),
	AccentRed = Color3.fromRGB(224, 62, 78),
	StrokeSoft = Color3.fromRGB(255, 255, 255),
	StrokeActive = Color3.fromRGB(24, 118, 232),
	StrokeAlpha = 0.16,
	TextDark = Color3.fromRGB(16, 26, 44),
	TextSub = Color3.fromRGB(54, 74, 104),
	TextWhite = Color3.fromRGB(255, 255, 255),
}

local function getGuiParent()
	local ok, res = pcall(function()
		return CoreGui
	end)
	if ok and res then
		return res
	end
	return LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 10)
end

local PGui = getGuiParent()
if not PGui then
	return
end

for _, name in ipairs({
	"ThaiMionElite_LiquidGlass",
	"ThaiMionElite_BannerGui",
	"ThaiMionElite_TPFloatingGui",
	"ThaiMionElite_StatsGui",
	"ThaiMionElite_TracerGui",
}) do
	local old = PGui:FindFirstChild(name)
	if old then
		pcall(function()
			old:Destroy()
		end)
	end
end

local function addCorner(inst, radius)
	local old = inst:FindFirstChildOfClass("UICorner")
	if old then
		old:Destroy()
	end
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 11)
	c.Parent = inst
	return c
end

local function addStroke(inst, color, thickness, transparency)
	local old = inst:FindFirstChildOfClass("UIStroke")
	if old then
		old:Destroy()
	end
	local s = Instance.new("UIStroke")
	s.Color = color or THEME.StrokeSoft
	s.Thickness = thickness or 1.25
	s.Transparency = transparency or THEME.StrokeAlpha
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
	return s
end

local function isPointerStart(input)
	local t = input.UserInputType
	return t == Enum.UserInputType.Touch or t == Enum.UserInputType.MouseButton1
end

local function clampPositionToScreen(target, xOffset, yOffset)
	local cam = Workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	local w = math.max(40, target.AbsoluteSize.X)
	local h = math.max(24, target.AbsoluteSize.Y)
	local maxX = math.max(0, vp.X - math.min(w, 60))
	local maxY = math.max(0, vp.Y - math.min(h, 36))
	local cx = math.clamp(xOffset, 0, maxX)
	local cy = math.clamp(yOffset, 0, maxY)
	return UDim2.new(0, math.floor(cx + 0.5), 0, math.floor(cy + 0.5))
end

local function attachFreeDrag(handle, target, onTapCallback)
	local activeInput = nil
	local startPos = nil
	local baseTargetX = 0
	local baseTargetY = 0
	local changedConn = nil
	local endedConn = nil
	local dragged = false

	local function cleanup()
		if changedConn then
			changedConn:Disconnect()
			changedConn = nil
		end
		if endedConn then
			endedConn:Disconnect()
			endedConn = nil
		end
		activeInput = nil
		startPos = nil
	end

	handle.InputBegan:Connect(function(input)
		if activeInput ~= nil or not isPointerStart(input) then
			return
		end
		activeInput = input
		startPos = Vector2.new(input.Position.X, input.Position.Y)
		if target.Position.X.Scale == 0 and target.Position.Y.Scale == 0 then
			baseTargetX = target.Position.X.Offset
			baseTargetY = target.Position.Y.Offset
		else
			baseTargetX = target.AbsolutePosition.X
			baseTargetY = target.AbsolutePosition.Y
		end
		dragged = false

		changedConn = input.Changed:Connect(function()
			if input ~= activeInput or not startPos then
				return
			end
			if input.UserInputState == Enum.UserInputState.Change then
				local cur = Vector2.new(input.Position.X, input.Position.Y)
				local dx = cur.X - startPos.X
				local dy = cur.Y - startPos.Y
				if math.abs(dx) > 4 or math.abs(dy) > 4 then
					dragged = true
				end
				if dragged then
					target.Position = clampPositionToScreen(
						target,
						baseTargetX + dx,
						baseTargetY + dy
					)
				end
			elseif input.UserInputState == Enum.UserInputState.End or input.UserInputState == Enum.UserInputState.Cancel then
				local wasTap = not dragged
				cleanup()
				if wasTap and onTapCallback then
					onTapCallback()
				end
			end
		end)

		endedConn = input.Ended:Connect(function()
			local wasTap = not dragged
			cleanup()
			if wasTap and onTapCallback then
				onTapCallback()
			end
		end)
	end)
end
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ThaiMionElite_LiquidGlass"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PGui

local BannerGui = Instance.new("ScreenGui")
BannerGui.Name = "ThaiMionElite_BannerGui"
BannerGui.ResetOnSpawn = false
BannerGui.IgnoreGuiInset = true
BannerGui.DisplayOrder = 50
BannerGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
BannerGui.Parent = PGui

local StatsGui = Instance.new("ScreenGui")
StatsGui.Name = "ThaiMionElite_StatsGui"
StatsGui.ResetOnSpawn = false
StatsGui.IgnoreGuiInset = true
StatsGui.DisplayOrder = 45
StatsGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
StatsGui.Parent = PGui

local TopStatsBar = Instance.new("Frame")
TopStatsBar.Name = "TopStatsBar"
TopStatsBar.Size = UDim2.new(0, 276, 0, 28)
TopStatsBar.Position = UDim2.new(0, 210, 0, 10)
TopStatsBar.BackgroundColor3 = THEME.GlassMain
TopStatsBar.BackgroundTransparency = 0.24
TopStatsBar.BorderSizePixel = 0
TopStatsBar.Active = true
TopStatsBar.Visible = false
TopStatsBar.Parent = StatsGui
addCorner(TopStatsBar, 10)
addStroke(TopStatsBar, THEME.StrokeSoft, 1.3, 0.16)
attachFreeDrag(TopStatsBar, TopStatsBar)

local StatsLabel = Instance.new("TextLabel")
StatsLabel.Size = UDim2.new(1, -12, 1, 0)
StatsLabel.Position = UDim2.new(0, 6, 0, 0)
StatsLabel.BackgroundTransparency = 1
StatsLabel.Text = "FPS: 60  |  Ping: 35ms  |  Mem: 512MB"
StatsLabel.TextColor3 = THEME.TextDark
StatsLabel.TextSize = 11
StatsLabel.Font = Enum.Font.GothamBold
StatsLabel.TextXAlignment = Enum.TextXAlignment.Center
StatsLabel.TextTruncate = Enum.TextTruncate.AtEnd
StatsLabel.Parent = TopStatsBar

local function showSuccessBanner(titleText, subText)
	local banner = Instance.new("Frame")
	banner.Size = UDim2.new(0, 324, 0, 56)
	banner.Position = UDim2.new(0.5, -162, 0, -76)
	banner.BackgroundColor3 = THEME.GlassMain
	banner.BackgroundTransparency = 0.22
	banner.BorderSizePixel = 0
	banner.Parent = BannerGui
	addCorner(banner, 14)
	addStroke(banner, THEME.StrokeSoft, 1.35, 0.14)

	local accentBar = Instance.new("Frame")
	accentBar.Size = UDim2.new(0, 5, 0.68, 0)
	accentBar.Position = UDim2.new(0, 11, 0.16, 0)
	accentBar.BackgroundColor3 = THEME.AccentGreen
	accentBar.BorderSizePixel = 0
	accentBar.Parent = banner
	addCorner(accentBar, 4)

	local mainLbl = Instance.new("TextLabel")
	mainLbl.Size = UDim2.new(1, -30, 0, 22)
	mainLbl.Position = UDim2.new(0, 24, 0, 7)
	mainLbl.BackgroundTransparency = 1
	mainLbl.Text = titleText or "Loaded Successfully"
	mainLbl.TextColor3 = THEME.TextDark
	mainLbl.TextSize = 14
	mainLbl.Font = Enum.Font.GothamBold
	mainLbl.TextXAlignment = Enum.TextXAlignment.Left
	mainLbl.Parent = banner

	local subLbl = Instance.new("TextLabel")
	subLbl.Size = UDim2.new(1, -30, 0, 16)
	subLbl.Position = UDim2.new(0, 24, 0, 30)
	subLbl.BackgroundTransparency = 1
	subLbl.Text = subText or "THAIMION ELITE is ready"
	subLbl.TextColor3 = THEME.TextSub
	subLbl.TextSize = 11.5
	subLbl.Font = Enum.Font.GothamMedium
	subLbl.TextXAlignment = Enum.TextXAlignment.Left
	subLbl.Parent = banner

	local slideIn = TweenService:Create(banner, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Position = UDim2.new(0.5, -162, 0, 40)
	})
	slideIn:Play()
	slideIn.Completed:Wait()

	task.wait(1.8)

	local slideOut = TweenService:Create(banner, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
		Position = UDim2.new(0.5, -162, 0, -76)
	})
	slideOut:Play()
	slideOut.Completed:Wait()
	banner:Destroy()
end

local FULL_SIZE = UDim2.new(0, 510, 0, 352)
local MINI_SIZE = UDim2.new(0, 250, 0, 42)

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = FULL_SIZE
MainFrame.Position = UDim2.new(0, 120, 0, 46)
MainFrame.BackgroundColor3 = THEME.GlassMain
MainFrame.BackgroundTransparency = THEME.GlassMainAlpha
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Active = true
MainFrame.Visible = false
MainFrame.Parent = ScreenGui
addCorner(MainFrame, 16)
addStroke(MainFrame, THEME.StrokeSoft, 1.4, THEME.StrokeAlpha)

local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, -76, 0, 42)
TopBar.Position = UDim2.new(0, 0, 0, 0)
TopBar.BackgroundTransparency = 1
TopBar.Active = true
TopBar.Parent = MainFrame
attachFreeDrag(TopBar, MainFrame)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -14, 1, 0)
TitleLabel.Position = UDim2.new(0, 14, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "THAIMION ELITE"
TitleLabel.TextColor3 = THEME.TextDark
TitleLabel.TextSize = 14.5
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.TextTruncate = Enum.TextTruncate.AtEnd
TitleLabel.Parent = TopBar

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 30, 0, 26)
MinBtn.Position = UDim2.new(1, -70, 0, 8)
MinBtn.BackgroundColor3 = THEME.GlassCard
MinBtn.BackgroundTransparency = 0.25
MinBtn.BorderSizePixel = 0
MinBtn.AutoButtonColor = false
MinBtn.Text = "-"
MinBtn.TextColor3 = THEME.TextDark
MinBtn.TextSize = 15
MinBtn.Font = Enum.Font.GothamBold
MinBtn.Parent = MainFrame
addCorner(MinBtn, 9)
addStroke(MinBtn, THEME.StrokeSoft, 1.2, 0.2)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 30, 0, 26)
CloseBtn.Position = UDim2.new(1, -36, 0, 8)
CloseBtn.BackgroundColor3 = THEME.AccentRed
CloseBtn.BackgroundTransparency = 0.14
CloseBtn.BorderSizePixel = 0
CloseBtn.AutoButtonColor = false
CloseBtn.Text = "X"
CloseBtn.TextColor3 = THEME.TextWhite
CloseBtn.TextSize = 13
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Parent = MainFrame
addCorner(CloseBtn, 9)
addStroke(CloseBtn, THEME.StrokeSoft, 1.1, 0.25)

local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, -24, 0, 35)
TabBar.Position = UDim2.new(0, 12, 0, 46)
TabBar.BackgroundTransparency = 1
TabBar.Parent = MainFrame

local TabLayout = Instance.new("UIListLayout")
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
TabLayout.VerticalAlignment = Enum.VerticalAlignment.Center
TabLayout.SortOrder = Enum.SortOrder.LayoutOrder
TabLayout.Padding = UDim.new(0, 6)
TabLayout.Parent = TabBar

local ContentArea = Instance.new("Frame")
ContentArea.Size = UDim2.new(1, -24, 1, -94)
ContentArea.Position = UDim2.new(0, 12, 0, 87)
ContentArea.BackgroundTransparency = 1
ContentArea.ClipsDescendants = true
ContentArea.Parent = MainFrame

local pages = {}
local tabButtons = {}

local function createPage(name)
	local page = Instance.new("ScrollingFrame")
	page.Name = name .. "Page"
	page.Size = UDim2.new(1, 0, 1, 0)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 3
	page.ScrollBarImageColor3 = THEME.AccentBlue
	page.CanvasSize = UDim2.new(0, 0, 0, 0)
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.ScrollingEnabled = true
	page.ClipsDescendants = true
	page.Visible = false
	page.Parent = ContentArea

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 2)
	pad.PaddingBottom = UDim.new(0, 10)
	pad.PaddingLeft = UDim.new(0, 2)
	pad.PaddingRight = UDim.new(0, 8)
	pad.Parent = page

	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 8)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = page

	pages[name] = page
	return page
end

local function createTabButton(name, order)
	local btn = Instance.new("TextButton")
	btn.Name = name .. "Tab"
	btn.LayoutOrder = order
	btn.Size = UDim2.new(0.188, 0, 1, 0)
	btn.BackgroundColor3 = THEME.GlassCard
	btn.BackgroundTransparency = THEME.GlassCardAlpha
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = false
	btn.Text = name
	btn.TextColor3 = THEME.TextDark
	btn.TextSize = 11
	btn.Font = Enum.Font.GothamBold
	btn.TextTruncate = Enum.TextTruncate.AtEnd
	btn.Parent = TabBar
	addCorner(btn, 10)
	local st = addStroke(btn, THEME.StrokeSoft, 1.2, 0.2)
	tabButtons[name] = { button = btn, stroke = st }
	return btn
end

local function selectTab(name)
	for k, p in pairs(pages) do
		p.Visible = (k == name)
	end
	for k, item in pairs(tabButtons) do
		local active = (k == name)
		item.button.BackgroundColor3 = active and THEME.AccentBlue or THEME.GlassCard
		item.button.BackgroundTransparency = active and 0.14 or THEME.GlassCardAlpha
		item.button.TextColor3 = active and THEME.TextWhite or THEME.TextDark
		if item.stroke then
			item.stroke.Color = THEME.StrokeSoft
			item.stroke.Transparency = active and 0.14 or 0.24
		end
	end
end

for idx, tabName in ipairs({ "Aim", "Teleport", "Main", "Tool TM", "Theme" }) do
	createPage(tabName)
	local b = createTabButton(tabName, idx)
	b.Activated:Connect(function()
		selectTab(tabName)
	end)
end

local function makeToggleRow(parent, labelPrefix, initialState, onToggle)
	local state = initialState and true or false
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -2, 0, 36)
	btn.BackgroundColor3 = state and THEME.AccentBlue or THEME.GlassCard
	btn.BackgroundTransparency = state and 0.14 or THEME.GlassCardAlpha
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = false
	btn.TextColor3 = state and THEME.TextWhite or THEME.TextDark
	btn.TextSize = 12
	btn.Font = Enum.Font.GothamBold
	btn.Parent = parent
	addCorner(btn, 11)
	local st = addStroke(btn, THEME.StrokeSoft, 1.25, state and 0.14 or 0.22)

	local function refresh()
		btn.Text = labelPrefix .. "   •   " .. (state and "ON" or "OFF")
		btn.BackgroundColor3 = state and THEME.AccentBlue or THEME.GlassCard
		btn.BackgroundTransparency = state and 0.14 or THEME.GlassCardAlpha
		btn.TextColor3 = state and THEME.TextWhite or THEME.TextDark
		st.Transparency = state and 0.14 or 0.22
	end
	refresh()

	btn.Activated:Connect(function()
		state = not state
		refresh()
		if onToggle then
			onToggle(state)
		end
	end)

	return btn, function(val)
		state = val and true or false
		refresh()
		if onToggle then
			onToggle(state)
		end
	end
end

local function getParentScrollPage(inst)
	local cur = inst.Parent
	while cur do
		if cur:IsA("ScrollingFrame") then
			return cur
		end
		cur = cur.Parent
	end
	return nil
end

local function makeSliderCard(parent, titlePrefix, minVal, maxVal, defaultVal, unitSuffix, onChanged)
	local currentVal = math.clamp(defaultVal, minVal, maxVal)
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, -2, 0, 50)
	card.BackgroundColor3 = THEME.GlassCard
	card.BackgroundTransparency = THEME.GlassCardAlpha
	card.BorderSizePixel = 0
	card.Active = true
	card.Parent = parent
	addCorner(card, 11)
	addStroke(card, THEME.StrokeSoft, 1.2, 0.22)

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1, -18, 0, 18)
	titleLbl.Position = UDim2.new(0, 10, 0, 4)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = titlePrefix .. ": " .. tostring(currentVal) .. (unitSuffix or "")
	titleLbl.TextColor3 = THEME.TextDark
	titleLbl.TextSize = 11.5
	titleLbl.Font = Enum.Font.GothamBold
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.Parent = card

	local hitBox = Instance.new("TextButton")
	hitBox.Size = UDim2.new(1, -20, 0, 26)
	hitBox.Position = UDim2.new(0, 10, 0, 20)
	hitBox.BackgroundTransparency = 1
	hitBox.BorderSizePixel = 0
	hitBox.Text = ""
	hitBox.AutoButtonColor = false
	hitBox.Active = true
	hitBox.Parent = card

	local track = Instance.new("Frame")
	track.Size = UDim2.new(1, 0, 0, 8)
	track.Position = UDim2.new(0, 0, 0.5, -4)
	track.BackgroundColor3 = Color3.fromRGB(214, 226, 244)
	track.BackgroundTransparency = 0.25
	track.BorderSizePixel = 0
	track.Parent = hitBox
	addCorner(track, 4)

	local ratio = (currentVal - minVal) / math.max(1, (maxVal - minVal))
	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(ratio, 0, 1, 0)
	fill.BackgroundColor3 = THEME.AccentCyan
	fill.BorderSizePixel = 0
	fill.Parent = track
	addCorner(fill, 4)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 16, 0, 16)
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Position = UDim2.new(ratio, 0, 0.5, 0)
	knob.BackgroundColor3 = THEME.TextWhite
	knob.BorderSizePixel = 0
	knob.Parent = track
	addCorner(knob, 8)
	addStroke(knob, THEME.AccentBlue, 2, 0.1)

	local activeInput = nil
	local changedConn = nil
	local endedConn = nil
	local parentScroll = getParentScrollPage(card)

	local function setSliderByX(posX)
		local absPos = track.AbsolutePosition.X
		local absSize = math.max(1, track.AbsoluteSize.X)
		local r = math.clamp((posX - absPos) / absSize, 0, 1)
		local nextVal = math.floor(minVal + r * (maxVal - minVal) + 0.5)
		local newRatio = (nextVal - minVal) / math.max(1, (maxVal - minVal))
		fill.Size = UDim2.new(newRatio, 0, 1, 0)
		knob.Position = UDim2.new(newRatio, 0, 0.5, 0)
		titleLbl.Text = titlePrefix .. ": " .. tostring(nextVal) .. (unitSuffix or "")
		if nextVal ~= currentVal then
			currentVal = nextVal
			if onChanged then
				onChanged(currentVal)
			end
		end
	end

	local function finishSlide()
		if changedConn then
			changedConn:Disconnect()
			changedConn = nil
		end
		if endedConn then
			endedConn:Disconnect()
			endedConn = nil
		end
		activeInput = nil
		if parentScroll then
			parentScroll.ScrollingEnabled = true
		end
	end

	hitBox.InputBegan:Connect(function(input)
		if activeInput ~= nil or not isPointerStart(input) then
			return
		end
		activeInput = input
		if parentScroll then
			parentScroll.ScrollingEnabled = false
		end
		setSliderByX(input.Position.X)

		changedConn = input.Changed:Connect(function()
			if input ~= activeInput then
				return
			end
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

local function makeNumberInputCard(parent, titlePrefix, minVal, maxVal, defaultVal, suffixText, onChanged)
	local currentVal = math.clamp(defaultVal, minVal, maxVal)
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, -2, 0, 40)
	card.BackgroundColor3 = THEME.GlassCard
	card.BackgroundTransparency = THEME.GlassCardAlpha
	card.BorderSizePixel = 0
	card.Active = true
	card.Parent = parent
	addCorner(card, 11)
	addStroke(card, THEME.StrokeSoft, 1.2, 0.22)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.56, -10, 1, 0)
	lbl.Position = UDim2.new(0, 10, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = titlePrefix .. " (" .. tostring(minVal) .. "-" .. tostring(maxVal) .. ")"
	lbl.TextColor3 = THEME.TextDark
	lbl.TextSize = 11.5
	lbl.Font = Enum.Font.GothamBold
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.Parent = card

	local box = Instance.new("TextBox")
	box.Size = UDim2.new(0.41, -8, 0, 26)
	box.Position = UDim2.new(0.58, 0, 0.5, -13)
	box.BackgroundColor3 = THEME.GlassMain
	box.BackgroundTransparency = 0.15
	box.BorderSizePixel = 0
	box.ClearTextOnFocus = false
	box.Text = tostring(currentVal) .. (suffixText or "")
	box.TextColor3 = THEME.TextDark
	box.TextSize = 12
	box.Font = Enum.Font.GothamBold
	box.Parent = card
	addCorner(box, 9)
	addStroke(box, THEME.AccentBlue, 1.2, 0.25)

	local function commitValue()
		local rawDigits = string.match(box.Text or "", "%d+")
		local num = tonumber(rawDigits) or currentVal
		num = math.clamp(math.floor(num + 0.5), minVal, maxVal)
		currentVal = num
		box.Text = tostring(currentVal) .. (suffixText or "")
		if onChanged then
			onChanged(currentVal)
		end
	end

	box.FocusLost:Connect(commitValue)
	return box, function(val)
		currentVal = math.clamp(math.floor(tonumber(val) or defaultVal), minVal, maxVal)
		box.Text = tostring(currentVal) .. (suffixText or "")
		if onChanged then
			onChanged(currentVal)
		end
	end
end

local function makeTextInputCard(parent, titlePrefix, defaultText, placeholderText, onChanged)
	local currentStr = tostring(defaultText or "")
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, -2, 0, 40)
	card.BackgroundColor3 = THEME.GlassCard
	card.BackgroundTransparency = THEME.GlassCardAlpha
	card.BorderSizePixel = 0
	card.Active = true
	card.Parent = parent
	addCorner(card, 11)
	addStroke(card, THEME.StrokeSoft, 1.2, 0.22)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.42, -10, 1, 0)
	lbl.Position = UDim2.new(0, 10, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = titlePrefix
	lbl.TextColor3 = THEME.TextDark
	lbl.TextSize = 11.5
	lbl.Font = Enum.Font.GothamBold
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.Parent = card

	local box = Instance.new("TextBox")
	box.Size = UDim2.new(0.55, -8, 0, 26)
	box.Position = UDim2.new(0.44, 0, 0.5, -13)
	box.BackgroundColor3 = THEME.GlassMain
	box.BackgroundTransparency = 0.15
	box.BorderSizePixel = 0
	box.ClearTextOnFocus = false
	box.Text = currentStr
	box.PlaceholderText = placeholderText or "Please enter the music ID"
	box.TextColor3 = THEME.TextDark
	box.PlaceholderColor3 = THEME.TextSub
	box.TextSize = 11.5
	box.Font = Enum.Font.GothamBold
	box.Parent = card
	addCorner(box, 9)
	addStroke(box, THEME.AccentBlue, 1.2, 0.25)

	box.FocusLost:Connect(function()
		currentStr = tostring(box.Text or "")
		if onChanged then
			onChanged(currentStr)
		end
	end)

	return box
end
local speedEnabled = false
local speedValue = 80
local jumpEnabled = false
local jumpValue = 120
local infJumpEnabled = false
local antiFallEnabled = false

local fixLagEnabled = false
local brightMapEnabled = false
local increaseFpsEnabled = false
local fakeFpsEnabled = false
local fakeFpsValue = 1000

local noclipEnabled = false
local aimHeadEnabled = false
local aimFov = 140
local cameraFovEnabled = false
local cameraFovDegrees = 70
local defaultCameraFov = 70
local wallbangEnabled = false
local espEnabled = false

local selectedTarget = nil
local tpButtonActive = false
local stickFrontEnabled = false
local flingTargetEnabled = false

local spamHeavyEnabled = false
local pullRange = 700
local pullOrbitEnabled = false

local soundBoxEnabled = false
local soundIdInput = ""
local fakeBoxSound = nil
local fakeBoxAttachment = nil
local fakeAudioPlayer = nil
local fakeAudioEmitter = nil
local lastAppliedSoundId = ""
local lastRetryClock = 0

local activeThemePreset = nil
local lockedClockTime = nil
local lockedLatitude = nil
local groundReflectionCache = {}
local groundBounceLight = nil
local groundBounceAttachment = nil

local setters = {}
local themeSetters = {}
local espObjects = {}
local flingSpinAngle = 0
local savedLighting = nil
local setFakeFpsInput = nil
local plasticRunning = false

local function extractNumericAssetId(raw)
	local text = tostring(raw or "")
	local bestDigits = nil
	for digits in string.gmatch(text, "%d+") do
		if not bestDigits or #digits > #bestDigits then
			bestDigits = digits
		end
	end
	return bestDigits
end

local function formatSoundAssetId(raw)
	local digits = extractNumericAssetId(raw)
	if digits and digits ~= "" then
		return "rbxassetid://" .. digits
	end
	local trimmed = tostring(raw or ""):match("^%s*(.-)%s*$")
	if trimmed == "" then
		return ""
	end
	if string.find(trimmed, "rbxassetid://", 1, true) == 1 then
		return trimmed
	end
	return trimmed
end

local function destroyFakeBoxSound()
	lastAppliedSoundId = ""
	if fakeBoxSound then
		pcall(function()
			fakeBoxSound:Stop()
			fakeBoxSound:Destroy()
		end)
		fakeBoxSound = nil
	end
	if fakeAudioPlayer then
		pcall(function()
			if fakeAudioPlayer.Stop then
				fakeAudioPlayer:Stop()
			end
			fakeAudioPlayer:Destroy()
		end)
		fakeAudioPlayer = nil
	end
	if fakeAudioEmitter then
		pcall(function()
			fakeAudioEmitter:Destroy()
		end)
		fakeAudioEmitter = nil
	end
	if fakeBoxAttachment then
		pcall(function()
			fakeBoxAttachment:Destroy()
		end)
		fakeBoxAttachment = nil
	end
end

local function ensureFakeBoxSound()
	local char = LocalPlayer.Character
	local anchor = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso"))
	if not anchor then
		return nil, nil
	end

	if not fakeBoxAttachment or not fakeBoxAttachment.Parent or not fakeBoxAttachment:IsDescendantOf(anchor) then
		if fakeBoxAttachment then
			pcall(function() fakeBoxAttachment:Destroy() end)
		end
		local att = Instance.new("Attachment")
		att.Name = "TM_FakeBox_Attachment"
		att.Position = Vector3.new(0, 1.4, 0)
		att.Parent = anchor
		fakeBoxAttachment = att
	end

	if not fakeBoxSound or not fakeBoxSound.Parent or not fakeBoxSound:IsDescendantOf(fakeBoxAttachment) then
		if fakeBoxSound then
			pcall(function() fakeBoxSound:Destroy() end)
		end
		local snd = Instance.new("Sound")
		snd.Name = "TM_FakeBox_Sound"
		snd.Looped = true
		snd.Volume = 2.0
		snd.RollOffMode = Enum.RollOffMode.InverseTapered
		snd.RollOffMinDistance = 12
		snd.RollOffMaxDistance = 95
		snd.Parent = fakeBoxAttachment
		fakeBoxSound = snd
	end

	pcall(function()
		if not fakeAudioPlayer or not fakeAudioPlayer.Parent or not fakeAudioPlayer:IsDescendantOf(fakeBoxAttachment) then
			if fakeAudioPlayer then
				fakeAudioPlayer:Destroy()
			end
			local playerObj = Instance.new("AudioPlayer")
			playerObj.Name = "TM_FakeBox_AudioPlayer"
			playerObj.Looping = true
			playerObj.Volume = 2.0
			playerObj.Parent = fakeBoxAttachment
			fakeAudioPlayer = playerObj
		end
		if not fakeAudioEmitter or not fakeAudioEmitter.Parent or not fakeAudioEmitter:IsDescendantOf(fakeBoxAttachment) then
			if fakeAudioEmitter then
				fakeAudioEmitter:Destroy()
			end
			local emitterObj = Instance.new("AudioEmitter")
			emitterObj.Name = "TM_FakeBox_AudioEmitter"
			emitterObj.Parent = fakeBoxAttachment
			fakeAudioEmitter = emitterObj
		end
		if fakeAudioPlayer and fakeAudioEmitter then
			local wire = fakeAudioPlayer:FindFirstChild("TM_BoxWire") or Instance.new("Wire")
			wire.Name = "TM_BoxWire"
			wire.SourceInstance = fakeAudioPlayer
			wire.TargetInstance = fakeAudioEmitter
			wire.Parent = fakeAudioPlayer
		end
	end)

	return fakeBoxSound, fakeAudioPlayer
end

local function syncProximitySoundBox()
	if not soundBoxEnabled then
		destroyFakeBoxSound()
		return
	end

	local assetId = formatSoundAssetId(soundIdInput)
	if assetId == "" then
		return
	end

	local snd, audioPlayerObj = ensureFakeBoxSound()
	if not snd then
		return
	end

	local idChanged = (lastAppliedSoundId ~= assetId) or (snd.SoundId ~= assetId)
	lastAppliedSoundId = assetId

	pcall(function()
		if snd.SoundId ~= assetId then
			snd.SoundId = assetId
		end
		snd.Looped = true
		snd.Volume = 2.0
		snd.RollOffMode = Enum.RollOffMode.InverseTapered
		snd.RollOffMinDistance = 12
		snd.RollOffMaxDistance = 95
		if idChanged then
			snd:Stop()
			snd.TimePosition = 0
			snd:Play()
		elseif not snd.IsPlaying then
			snd:Play()
		end
	end)

	pcall(function()
		if audioPlayerObj then
			if audioPlayerObj.AssetId ~= assetId then
				audioPlayerObj.AssetId = assetId
			end
			audioPlayerObj.Looping = true
			audioPlayerObj.Volume = 2.0
			if idChanged then
				if audioPlayerObj.Stop then
					audioPlayerObj:Stop()
				end
				if audioPlayerObj.Play then
					audioPlayerObj:Play()
				end
			elseif audioPlayerObj.IsPlaying == false and audioPlayerObj.Play then
				audioPlayerObj:Play()
			end
		end
	end)

	local now = tick()
	if now - lastRetryClock >= 2.0 then
		lastRetryClock = now
		pcall(function()
			if snd.TimeLength == 0 and snd.SoundId ~= "" then
				snd:Stop()
				snd:Play()
			end
		end)
	end
end

local function stopProximitySoundBox()
	destroyFakeBoxSound()
end
local function applyJumpToHumanoid(hum, val)
	if not hum then
		return
	end
	pcall(function()
		hum.UseJumpPower = true
		hum.JumpPower = val
	end)
	pcall(function()
		if not hum.UseJumpPower then
			hum.JumpHeight = math.clamp(val * 0.25, 7.2, 250)
		end
	end)
end

local function captureLightingOnce()
	if savedLighting then
		return
	end
	savedLighting = {
		ClockTime = Lighting.ClockTime,
		GeographicLatitude = Lighting.GeographicLatitude,
		Brightness = Lighting.Brightness,
		GlobalShadows = Lighting.GlobalShadows,
		ShadowSoftness = Lighting.ShadowSoftness,
		FogStart = Lighting.FogStart,
		FogEnd = Lighting.FogEnd,
		FogColor = Lighting.FogColor,
		Ambient = Lighting.Ambient,
		OutdoorAmbient = Lighting.OutdoorAmbient,
		ColorShift_Top = Lighting.ColorShift_Top,
		ColorShift_Bottom = Lighting.ColorShift_Bottom,
		EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
		EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
		ExposureCompensation = Lighting.ExposureCompensation,
	}
end

local function getOrCreateShaderInstance(className, name)
	local existing = Lighting:FindFirstChild(name)
	if existing and existing:IsA(className) then
		return existing
	end
	local inst = Instance.new(className)
	inst.Name = name
	inst.Parent = Lighting
	return inst
end

local function clearGroundReflectionEffects()
	if groundBounceLight then
		pcall(function()
			groundBounceLight:Destroy()
		end)
		groundBounceLight = nil
	end
	if groundBounceAttachment then
		pcall(function()
			groundBounceAttachment:Destroy()
		end)
		groundBounceAttachment = nil
	end
	for part, prevReflectance in pairs(groundReflectionCache) do
		if part and part.Parent then
			pcall(function()
				part.Reflectance = prevReflectance
			end)
		end
	end
	groundReflectionCache = {}
end

local function applyGroundReflectionAndBounce(bounceColor, bounceBrightness)
	local char = LocalPlayer.Character
	local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso"))
	if root then
		if not groundBounceAttachment or not groundBounceAttachment.Parent or not groundBounceAttachment:IsDescendantOf(root) then
			if groundBounceAttachment then
				pcall(function() groundBounceAttachment:Destroy() end)
			end
			local att = Instance.new("Attachment")
			att.Name = "TM_GroundBounce_Att"
			att.Position = Vector3.new(0, -2.2, 0)
			att.Parent = root
			groundBounceAttachment = att
		end
		if not groundBounceLight or not groundBounceLight.Parent or not groundBounceLight:IsDescendantOf(groundBounceAttachment) then
			if groundBounceLight then
				pcall(function() groundBounceLight:Destroy() end)
			end
			local pt = Instance.new("PointLight")
			pt.Name = "TM_GroundBounce_Light"
			pt.Range = 22
			pt.Shadows = false
			pt.Parent = groundBounceAttachment
			groundBounceLight = pt
		end
		pcall(function()
			groundBounceLight.Color = bounceColor
			groundBounceLight.Brightness = bounceBrightness
			groundBounceLight.Enabled = true
		end)
	end

	task.spawn(function()
		local okList, all = pcall(function()
			return Workspace:GetDescendants()
		end)
		if not okList or not all then
			return
		end
		local maxScan = math.min(#all, 2500)
		local count = 0
		for i = 1, maxScan do
			if not activeThemePreset then
				break
			end
			local inst = all[i]
			if inst and inst.Parent and inst:IsA("BasePart") and inst.Anchored and inst.Transparency < 0.5 then
				local isFlatGround = inst.Size.X >= 12 and inst.Size.Z >= 12 and inst.Size.Y <= 18
				if isFlatGround and groundReflectionCache[inst] == nil then
					groundReflectionCache[inst] = inst.Reflectance
					local targetRef = 0.08
					if inst.Material == Enum.Material.SmoothPlastic or inst.Material == Enum.Material.Concrete or inst.Material == Enum.Material.Slate or inst.Material == Enum.Material.Cobblestone or inst.Material == Enum.Material.Brick or inst.Material == Enum.Material.Pavement then
						targetRef = 0.14
					elseif inst.Material == Enum.Material.Metal or inst.Material == Enum.Material.DiamondPlate or inst.Material == Enum.Material.Marble or inst.Material == Enum.Material.Granite then
						targetRef = 0.2
					end
					pcall(function()
						inst.Reflectance = math.max(inst.Reflectance, targetRef)
					end)
				end
			end
			count += 1
			if count % 250 == 0 then
				task.wait()
			end
		end
	end)
end

local function updateGroundBounceFollow()
	if not activeThemePreset then
		return
	end
	local char = LocalPlayer.Character
	local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso"))
	if root and (not groundBounceAttachment or not groundBounceAttachment.Parent or not groundBounceAttachment:IsDescendantOf(root)) then
		local col = Lighting.ColorShift_Bottom
		local br = (activeThemePreset == "Night") and 0.35 or 0.52
		applyGroundReflectionAndBounce(col, br)
	end
end

local function removeCustomShaders()
	clearGroundReflectionEffects()
	for _, n in ipairs({
		"TM_Shader_Sky",
		"TM_Shader_Atmosphere",
		"TM_Shader_ColorCorrection",
		"TM_Shader_Bloom",
		"TM_Shader_SunRays",
		"TM_Shader_DOF",
	}) do
		local obj = Lighting:FindFirstChild(n)
		if obj then
			pcall(function()
				obj:Destroy()
			end)
		end
	end
end

local function restoreOriginalLighting()
	lockedClockTime = nil
	lockedLatitude = nil
	removeCustomShaders()
	if not savedLighting then
		return
	end
	pcall(function()
		Lighting.ClockTime = savedLighting.ClockTime
		Lighting.GeographicLatitude = savedLighting.GeographicLatitude
		Lighting.Brightness = savedLighting.Brightness
		Lighting.GlobalShadows = savedLighting.GlobalShadows
		Lighting.ShadowSoftness = savedLighting.ShadowSoftness
		Lighting.FogStart = savedLighting.FogStart
		Lighting.FogEnd = savedLighting.FogEnd
		Lighting.FogColor = savedLighting.FogColor
		Lighting.Ambient = savedLighting.Ambient
		Lighting.OutdoorAmbient = savedLighting.OutdoorAmbient
		Lighting.ColorShift_Top = savedLighting.ColorShift_Top
		Lighting.ColorShift_Bottom = savedLighting.ColorShift_Bottom
		Lighting.EnvironmentSpecularScale = savedLighting.EnvironmentSpecularScale
		Lighting.EnvironmentDiffuseScale = savedLighting.EnvironmentDiffuseScale
		Lighting.ExposureCompensation = savedLighting.ExposureCompensation
	end)
end

local function applyShaderTimePreset(presetName)
	captureLightingOnce()
	activeThemePreset = presetName
	if not presetName then
		restoreOriginalLighting()
		return
	end

	if brightMapEnabled and setters.brightMap then
		brightMapEnabled = false
		setters.brightMap(false)
	end

	for _, child in ipairs(Lighting:GetChildren()) do
		if child:IsA("Sky") and child.Name ~= "TM_Shader_Sky" then
			pcall(function() child:Destroy() end)
		end
	end

	local sky = getOrCreateShaderInstance("Sky", "TM_Shader_Sky")
	local atmo = getOrCreateShaderInstance("Atmosphere", "TM_Shader_Atmosphere")
	local cc = getOrCreateShaderInstance("ColorCorrectionEffect", "TM_Shader_ColorCorrection")
	local bloom = getOrCreateShaderInstance("BloomEffect", "TM_Shader_Bloom")
	local sunRays = getOrCreateShaderInstance("SunRaysEffect", "TM_Shader_SunRays")
	local dof = getOrCreateShaderInstance("DepthOfFieldEffect", "TM_Shader_DOF")

	sky.CelestialBodiesShown = true
	cc.Enabled = true
	bloom.Enabled = true
	sunRays.Enabled = true
	dof.Enabled = true

	pcall(function()
		Lighting.GlobalShadows = true
		Lighting.EnvironmentSpecularScale = 1.0
		Lighting.EnvironmentDiffuseScale = 1.0

		if presetName == "Daytime" then
			lockedClockTime = 10.2
			lockedLatitude = 16
			Lighting.ClockTime = lockedClockTime
			Lighting.GeographicLatitude = lockedLatitude
			Lighting.Brightness = 2.45
			Lighting.ExposureCompensation = 0.04
			Lighting.ShadowSoftness = 0.22
			Lighting.Ambient = Color3.fromRGB(118, 132, 152)
			Lighting.OutdoorAmbient = Color3.fromRGB(168, 192, 222)
			Lighting.ColorShift_Top = Color3.fromRGB(255, 248, 236)
			Lighting.ColorShift_Bottom = Color3.fromRGB(178, 206, 238)
			Lighting.FogColor = Color3.fromRGB(186, 214, 244)
			Lighting.FogStart = 320
			Lighting.FogEnd = 12000

			sky.SunAngularSize = 22
			sky.MoonAngularSize = 11
			sky.StarCount = 0

			atmo.Density = 0.21
			atmo.Offset = 0.25
			atmo.Color = Color3.fromRGB(194, 222, 248)
			atmo.Decay = Color3.fromRGB(112, 166, 228)
			atmo.Glare = 0.28
			atmo.Haze = 0.65

			cc.Brightness = 0.0
			cc.Contrast = 0.14
			cc.Saturation = 0.12
			cc.TintColor = Color3.fromRGB(255, 253, 249)

			bloom.Intensity = 0.42
			bloom.Size = 24
			bloom.Threshold = 1.65

			sunRays.Intensity = 0.16
			sunRays.Spread = 0.78

			dof.FarIntensity = 0.06
			dof.FocusDistance = 180
			dof.InFocusRadius = 110
			dof.NearIntensity = 0

			applyGroundReflectionAndBounce(Color3.fromRGB(190, 216, 245), 0.52)

		elseif presetName == "Sunset" then
			lockedClockTime = 17.75
			lockedLatitude = 22
			Lighting.ClockTime = lockedClockTime
			Lighting.GeographicLatitude = lockedLatitude
			Lighting.Brightness = 2.2
			Lighting.ExposureCompensation = 0.02
			Lighting.ShadowSoftness = 0.34
			Lighting.Ambient = Color3.fromRGB(114, 82, 74)
			Lighting.OutdoorAmbient = Color3.fromRGB(196, 128, 86)
			Lighting.ColorShift_Top = Color3.fromRGB(252, 174, 108)
			Lighting.ColorShift_Bottom = Color3.fromRGB(182, 118, 88)
			Lighting.FogColor = Color3.fromRGB(224, 146, 98)
			Lighting.FogStart = 140
			Lighting.FogEnd = 6500

			sky.SunAngularSize = 26
			sky.MoonAngularSize = 11
			sky.StarCount = 400

			atmo.Density = 0.27
			atmo.Offset = 0.3
			atmo.Color = Color3.fromRGB(238, 162, 108)
			atmo.Decay = Color3.fromRGB(188, 92, 62)
			atmo.Glare = 0.35
			atmo.Haze = 1.1

			cc.Brightness = 0.0
			cc.Contrast = 0.16
			cc.Saturation = 0.18
			cc.TintColor = Color3.fromRGB(255, 228, 204)

			bloom.Intensity = 0.46
			bloom.Size = 26
			bloom.Threshold = 1.6

			sunRays.Intensity = 0.22
			sunRays.Spread = 0.82

			dof.FarIntensity = 0.08
			dof.FocusDistance = 160
			dof.InFocusRadius = 95
			dof.NearIntensity = 0

			applyGroundReflectionAndBounce(Color3.fromRGB(218, 146, 98), 0.55)

		elseif presetName == "Night" then
			lockedClockTime = 0.5
			lockedLatitude = 26
			Lighting.ClockTime = lockedClockTime
			Lighting.GeographicLatitude = lockedLatitude
			Lighting.Brightness = 1.15
			Lighting.ExposureCompensation = 0.04
			Lighting.ShadowSoftness = 0.4
			Lighting.Ambient = Color3.fromRGB(46, 62, 94)
			Lighting.OutdoorAmbient = Color3.fromRGB(68, 92, 134)
			Lighting.ColorShift_Top = Color3.fromRGB(116, 152, 212)
			Lighting.ColorShift_Bottom = Color3.fromRGB(72, 98, 142)
			Lighting.FogColor = Color3.fromRGB(18, 26, 46)
			Lighting.FogStart = 90
			Lighting.FogEnd = 4200

			sky.SunAngularSize = 14
			sky.MoonAngularSize = 18
			sky.StarCount = 4500

			atmo.Density = 0.28
			atmo.Offset = 0.2
			atmo.Color = Color3.fromRGB(42, 66, 114)
			atmo.Decay = Color3.fromRGB(16, 26, 52)
			atmo.Glare = 0.18
			atmo.Haze = 0.95

			cc.Brightness = 0.01
			cc.Contrast = 0.15
			cc.Saturation = 0.1
			cc.TintColor = Color3.fromRGB(224, 236, 255)

			bloom.Intensity = 0.55
			bloom.Size = 28
			bloom.Threshold = 1.35

			sunRays.Intensity = 0.1
			sunRays.Spread = 0.7

			dof.FarIntensity = 0.08
			dof.FocusDistance = 160
			dof.InFocusRadius = 95
			dof.NearIntensity = 0

			applyGroundReflectionAndBounce(Color3.fromRGB(88, 118, 168), 0.36)

		elseif presetName == "Cloudy" then
			lockedClockTime = 14.8
			lockedLatitude = 30
			Lighting.ClockTime = lockedClockTime
			Lighting.GeographicLatitude = lockedLatitude
			Lighting.Brightness = 1.85
			Lighting.ExposureCompensation = 0.02
			Lighting.ShadowSoftness = 0.65
			Lighting.Ambient = Color3.fromRGB(116, 126, 140)
			Lighting.OutdoorAmbient = Color3.fromRGB(156, 170, 188)
			Lighting.ColorShift_Top = Color3.fromRGB(214, 224, 238)
			Lighting.ColorShift_Bottom = Color3.fromRGB(164, 178, 196)
			Lighting.FogColor = Color3.fromRGB(176, 190, 208)
			Lighting.FogStart = 110
			Lighting.FogEnd = 4800

			sky.SunAngularSize = 18
			sky.MoonAngularSize = 11
			sky.StarCount = 0

			atmo.Density = 0.32
			atmo.Offset = 0.3
			atmo.Color = Color3.fromRGB(186, 202, 222)
			atmo.Decay = Color3.fromRGB(122, 140, 164)
			atmo.Glare = 0.15
			atmo.Haze = 1.45

			cc.Brightness = 0.0
			cc.Contrast = 0.12
			cc.Saturation = 0.06
			cc.TintColor = Color3.fromRGB(242, 246, 252)

			bloom.Intensity = 0.38
			bloom.Size = 24
			bloom.Threshold = 1.6

			sunRays.Intensity = 0.08
			sunRays.Spread = 0.72

			dof.FarIntensity = 0.08
			dof.FocusDistance = 150
			dof.InFocusRadius = 90
			dof.NearIntensity = 0

			applyGroundReflectionAndBounce(Color3.fromRGB(174, 188, 206), 0.45)

		elseif presetName == "Shore" then
			lockedClockTime = 8.8
			lockedLatitude = 15
			Lighting.ClockTime = lockedClockTime
			Lighting.GeographicLatitude = lockedLatitude
			Lighting.Brightness = 2.3
			Lighting.ExposureCompensation = 0.04
			Lighting.ShadowSoftness = 0.24
			Lighting.Ambient = Color3.fromRGB(112, 142, 162)
			Lighting.OutdoorAmbient = Color3.fromRGB(158, 202, 224)
			Lighting.ColorShift_Top = Color3.fromRGB(244, 250, 255)
			Lighting.ColorShift_Bottom = Color3.fromRGB(148, 204, 228)
			Lighting.FogColor = Color3.fromRGB(172, 218, 238)
			Lighting.FogStart = 240
			Lighting.FogEnd = 10000

			sky.SunAngularSize = 22
			sky.MoonAngularSize = 11
			sky.StarCount = 0

			atmo.Density = 0.2
			atmo.Offset = 0.22
			atmo.Color = Color3.fromRGB(180, 224, 246)
			atmo.Decay = Color3.fromRGB(98, 170, 212)
			atmo.Glare = 0.26
			atmo.Haze = 0.72

			cc.Brightness = 0.0
			cc.Contrast = 0.14
			cc.Saturation = 0.16
			cc.TintColor = Color3.fromRGB(248, 253, 255)

			bloom.Intensity = 0.42
			bloom.Size = 24
			bloom.Threshold = 1.65

			sunRays.Intensity = 0.15
			sunRays.Spread = 0.76

			dof.FarIntensity = 0.06
			dof.FocusDistance = 180
			dof.InFocusRadius = 110
			dof.NearIntensity = 0

			applyGroundReflectionAndBounce(Color3.fromRGB(156, 212, 236), 0.52)
		end
	end)
end

local function applyBrightMap(on)
	captureLightingOnce()
	if on then
		activeThemePreset = nil
		lockedClockTime = nil
		lockedLatitude = nil
		for _, fn in pairs(themeSetters) do
			fn(false)
		end
		removeCustomShaders()
		pcall(function()
			Lighting.ClockTime = 14
			Lighting.Brightness = 2.6
			Lighting.GlobalShadows = false
			Lighting.FogStart = 0
			Lighting.FogEnd = 100000
			Lighting.Ambient = Color3.fromRGB(190, 195, 205)
			Lighting.OutdoorAmbient = Color3.fromRGB(215, 220, 230)
			for _, eff in ipairs(Lighting:GetChildren()) do
				if eff:IsA("Atmosphere") then
					eff.Density = 0
					eff.Haze = 0
				elseif eff:IsA("ColorCorrectionEffect") or eff:IsA("BloomEffect") or eff:IsA("BlurEffect") or eff:IsA("SunRaysEffect") or eff:IsA("DepthOfFieldEffect") then
					eff.Enabled = false
				end
			end
		end)
	else
		restoreOriginalLighting()
	end
end

local function isAnyPlayerCharacterDescendant(obj)
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Character and obj:IsDescendantOf(plr.Character) then
			return true
		end
	end
	return false
end

local function startSmoothPlasticStrip()
	if plasticRunning then
		return
	end
	plasticRunning = true
	task.spawn(function()
		pcall(function()
			if settings and settings().Rendering then
				settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
			end
		end)
		pcall(function()
			local terrain = Workspace:FindFirstChildOfClass("Terrain")
			if terrain then
				terrain.WaterWaveSize = 0
				terrain.WaterWaveSpeed = 0
				terrain.WaterReflectance = 0
				terrain.WaterTransparency = 0.95
			end
		end)

		local okList, all = pcall(function()
			return Workspace:GetDescendants()
		end)
		if okList and all then
			local step = 0
			for _, obj in ipairs(all) do
				if not fixLagEnabled then
					break
				end
				if not isAnyPlayerCharacterDescendant(obj) then
					if obj:IsA("SurfaceAppearance") then
						pcall(function()
							obj:Destroy()
						end)
					elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") or obj:IsA("PointLight") or obj:IsA("SpotLight") or obj:IsA("SurfaceLight") then
						pcall(function()
							obj.Enabled = false
						end)
					elseif obj:IsA("Decal") or obj:IsA("Texture") then
						pcall(function()
							obj.Transparency = 1
						end)
					elseif obj:IsA("BasePart") then
						pcall(function()
							obj.Material = Enum.Material.SmoothPlastic
							obj.CastShadow = false
							if obj:IsA("MeshPart") then
								obj.TextureID = ""
							end
						end)
					elseif obj:IsA("SpecialMesh") then
						pcall(function()
							obj.TextureId = ""
						end)
					end
				end
				step += 1
				if step % 180 == 0 then
					task.wait()
				end
			end
		end
		plasticRunning = false
	end)
end

local function applyIncreaseFps(on)
	if not on then
		return
	end
	pcall(function()
		if setfpscap then
			setfpscap(240)
		end
	end)
	pcall(function()
		if settings and settings().Rendering then
			settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
			settings().Rendering.MeshPartDetailLevel = Enum.MeshPartDetailLevel.DistanceBased
		end
	end)
	pcall(function()
		Lighting.GlobalShadows = false
		Lighting.EnvironmentSpecularScale = 0
		Lighting.EnvironmentDiffuseScale = 0
	end)
end

local function isFpsTextObject(inst)
	if not (inst:IsA("TextLabel") or inst:IsA("TextBox")) then
		return false
	end
	if inst.Name == "StatsLabel" then
		return false
	end
	local guiAncestor = inst:FindFirstAncestorWhichIsA("BillboardGui") or inst:FindFirstAncestorWhichIsA("SurfaceGui")
	local char = LocalPlayer.Character
	local onMyCharacter = guiAncestor and char and guiAncestor:IsDescendantOf(char)
	local lowerName = string.lower(inst.Name)
	local lowerText = string.lower(inst.Text or "")
	local looksLikeFps = string.find(lowerName, "fps", 1, true) ~= nil or string.find(lowerText, "fps", 1, true) ~= nil
	return (onMyCharacter or looksLikeFps) and looksLikeFps
end

local function formatFpsText(oldText, val)
	local numStr = tostring(val)
	if string.find(oldText, "%d+") then
		return string.gsub(oldText, "%d+", numStr, 1)
	end
	return "FPS: " .. numStr
end

local function applyFakeFpsToSupportedHeadUi()
	if not fakeFpsEnabled then
		return
	end
	local char = LocalPlayer.Character
	if not char then
		return
	end
	for _, desc in ipairs(char:GetDescendants()) do
		if isFpsTextObject(desc) then
			pcall(function()
				desc.Text = formatFpsText(desc.Text, fakeFpsValue)
			end)
		end
	end
end
local function clearEspForPlayer(plr)
	local data = espObjects[plr]
	if data then
		if data.highlight then pcall(function() data.highlight:Destroy() end) end
		if data.billboard then pcall(function() data.billboard:Destroy() end) end
		espObjects[plr] = nil
	end
end

local function clearAllEsp()
	for plr in pairs(espObjects) do
		clearEspForPlayer(plr)
	end
end

local TracerGui = Instance.new("ScreenGui")
TracerGui.Name = "ThaiMionElite_TracerGui"
TracerGui.ResetOnSpawn = false
TracerGui.IgnoreGuiInset = true
TracerGui.DisplayOrder = 30
TracerGui.Parent = PGui

local fovRingFrame = Instance.new("Frame")
fovRingFrame.Name = "FovRing"
fovRingFrame.AnchorPoint = Vector2.new(0.5, 0.5)
fovRingFrame.Size = UDim2.new(0, aimFov * 2, 0, aimFov * 2)
fovRingFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
fovRingFrame.BackgroundTransparency = 1
fovRingFrame.Visible = false
fovRingFrame.Parent = TracerGui
addCorner(fovRingFrame, 999)
addStroke(fovRingFrame, THEME.AccentGreen, 1.8, 0.15)

local FloatingTPGui = Instance.new("ScreenGui")
FloatingTPGui.Name = "ThaiMionElite_TPFloatingGui"
FloatingTPGui.ResetOnSpawn = false
FloatingTPGui.IgnoreGuiInset = true
FloatingTPGui.DisplayOrder = 60
FloatingTPGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
FloatingTPGui.Parent = PGui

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
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { myChar }

	local farDist = 1000
	local result = Workspace:Raycast(unitRay.Origin, unitRay.Direction * farDist, params)
	local destPos = result and (result.Position + Vector3.new(0, 2.2, 0)) or (unitRay.Origin + unitRay.Direction * farDist)

	local flatLook = Vector3.new(unitRay.Direction.X, 0, unitRay.Direction.Z)
	local finalCFrame = (flatLook.Magnitude > 0.001)
		and CFrame.lookAt(destPos, destPos + flatLook)
		or CFrame.new(destPos)

	if myHum then
		myHum.Sit = false
		myHum.PlatformStand = false
	end
	myRoot.AssemblyLinearVelocity = Vector3.zero
	myRoot.AssemblyAngularVelocity = Vector3.zero
	myRoot.CFrame = finalCFrame
	pcall(function()
		myChar:PivotTo(finalCFrame)
	end)
end

local QuickTPBtn = Instance.new("TextButton")
QuickTPBtn.Name = "QuickTPButton"
QuickTPBtn.Size = UDim2.new(0, 134, 0, 42)
QuickTPBtn.Position = UDim2.new(0, 260, 0, 250)
QuickTPBtn.BackgroundColor3 = THEME.GlassMain
QuickTPBtn.BackgroundTransparency = 0.22
QuickTPBtn.BorderSizePixel = 0
QuickTPBtn.Text = "TP TM"
QuickTPBtn.TextColor3 = THEME.TextDark
QuickTPBtn.TextSize = 13.5
QuickTPBtn.Font = Enum.Font.GothamBold
QuickTPBtn.AutoButtonColor = false
QuickTPBtn.Active = true
QuickTPBtn.ZIndex = 25
QuickTPBtn.Visible = false
QuickTPBtn.Parent = FloatingTPGui
addCorner(QuickTPBtn, 12)
addStroke(QuickTPBtn, THEME.AccentCyan, 1.5, 0.15)
attachFreeDrag(QuickTPBtn, QuickTPBtn, teleportAlongScreenCenter)

local function getTargetHeadOrRoot(plr)
	if not plr or not plr.Parent then
		return nil, nil
	end
	local char = plr.Character
	if not char then
		return nil, nil
	end
	local head = char:FindFirstChild("Head")
	local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso") or char:FindFirstChildWhichIsA("BasePart")
	return head, root
end

-- MAIN TAB
local _, setSpeed = makeToggleRow(pages.Main, "Speed", false, function(on)
	speedEnabled = on
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed = on and speedValue or 16
	end
end)
setters.speed = setSpeed

makeSliderCard(pages.Main, "WalkSpeed Value", 16, 1000, speedValue, "", function(v)
	speedValue = v
	if speedEnabled then
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.WalkSpeed = speedValue
		end
	end
end)

local _, setJump = makeToggleRow(pages.Main, "High Jump", false, function(on)
	jumpEnabled = on
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		applyJumpToHumanoid(hum, on and jumpValue or 50)
	end
end)
setters.jump = setJump

makeSliderCard(pages.Main, "JumpPower Value", 50, 450, jumpValue, "", function(v)
	jumpValue = v
	if jumpEnabled then
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then
			applyJumpToHumanoid(hum, jumpValue)
		end
	end
end)

local _, setInfJump = makeToggleRow(pages.Main, "Infinite Jump", false, function(on)
	infJumpEnabled = on
end)
setters.infJump = setInfJump

UserInputService.JumpRequest:Connect(function()
	if not infJumpEnabled then
		return
	end
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso"))
	if hum and root then
		pcall(function()
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end)
		local boostY = jumpEnabled and math.clamp(jumpValue * 0.75, 42, 180) or 52
		root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, boostY, root.AssemblyLinearVelocity.Z)
	end
end)

local _, setAntiFall = makeToggleRow(pages.Main, "Anti-Fall", false, function(on)
	antiFallEnabled = on
end)
setters.antiFall = setAntiFall

local _, setFixLag = makeToggleRow(pages.Main, "Fix Lag (Smooth Plastic)", false, function(on)
	fixLagEnabled = on
	if on then
		startSmoothPlasticStrip()
	end
end)
setters.fixLag = setFixLag

local _, setBrightMap = makeToggleRow(pages.Main, "Bright Map", false, function(on)
	brightMapEnabled = on
	applyBrightMap(on)
end)
setters.brightMap = setBrightMap

local _, setIncreaseFps = makeToggleRow(pages.Main, "Increase FPS", false, function(on)
	increaseFpsEnabled = on
	if on then
		applyIncreaseFps(true)
	end
end)
setters.increaseFps = setIncreaseFps

_, setFakeFpsInput = makeNumberInputCard(pages.Main, "Fake FPS", 1, 10000, fakeFpsValue, " FPS", function(v)
	fakeFpsValue = v
	applyFakeFpsToSupportedHeadUi()
end)

local _, setFakeFps = makeToggleRow(pages.Main, "Fake FPS (Head Map)", false, function(on)
	fakeFpsEnabled = on
	if on then
		applyFakeFpsToSupportedHeadUi()
	end
end)
setters.fakeFps = setFakeFps

-- TELEPORT TAB
local _, setTpBtn = makeToggleRow(pages.Teleport, "Activate TP Button", false, function(on)
	tpButtonActive = on
	QuickTPBtn.Visible = on
	if on then
		QuickTPBtn.Position = clampPositionToScreen(QuickTPBtn, QuickTPBtn.AbsolutePosition.X, QuickTPBtn.AbsolutePosition.Y)
	end
end)
setters.tpBtn = setTpBtn

local playerListFrame = Instance.new("ScrollingFrame")
playerListFrame.Size = UDim2.new(1, -2, 0, 115)
playerListFrame.BackgroundColor3 = THEME.GlassCard
playerListFrame.BackgroundTransparency = THEME.GlassCardAlpha
playerListFrame.BorderSizePixel = 0
playerListFrame.ScrollBarThickness = 3
playerListFrame.ScrollBarImageColor3 = THEME.AccentBlue
playerListFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
playerListFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
playerListFrame.Parent = pages.Teleport
addCorner(playerListFrame, 11)
addStroke(playerListFrame, THEME.StrokeSoft, 1.2, 0.22)

local playerListPad = Instance.new("UIPadding")
playerListPad.PaddingTop = UDim.new(0, 6)
playerListPad.PaddingBottom = UDim.new(0, 6)
playerListPad.PaddingLeft = UDim.new(0, 6)
playerListPad.PaddingRight = UDim.new(0, 6)
playerListPad.Parent = playerListFrame

local playerListLayout = Instance.new("UIListLayout")
playerListLayout.Padding = UDim.new(0, 5)
playerListLayout.Parent = playerListFrame

local playerRowButtons = {}

local function updatePlayerRowVisuals()
	for plr, row in pairs(playerRowButtons) do
		if plr and plr.Parent and row and row.Parent then
			local isSel = (selectedTarget == plr)
			row.BackgroundColor3 = isSel and THEME.AccentGreen or THEME.GlassMain
			row.BackgroundTransparency = isSel and 0.16 or 0.3
			row.TextColor3 = isSel and THEME.TextWhite or THEME.TextDark
			row.Text = (isSel and "✓ " or "• ") .. plr.Name
		end
	end
end

local function rebuildPlayerList()
	for plr, row in pairs(playerRowButtons) do
		if row then
			pcall(function() row:Destroy() end)
		end
		playerRowButtons[plr] = nil
	end

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local row = Instance.new("TextButton")
			row.Size = UDim2.new(1, -4, 0, 28)
			row.BackgroundColor3 = THEME.GlassMain
			row.BackgroundTransparency = 0.3
			row.BorderSizePixel = 0
			row.AutoButtonColor = false
			row.Text = "• " .. plr.Name
			row.TextColor3 = THEME.TextDark
			row.TextSize = 11.5
			row.Font = Enum.Font.GothamBold
			row.TextXAlignment = Enum.TextXAlignment.Left
			row.Active = true
			row.Parent = playerListFrame
			addCorner(row, 9)
			addStroke(row, THEME.StrokeSoft, 1, 0.25)

			row.MouseButton1Click:Connect(function()
				selectedTarget = plr
				updatePlayerRowVisuals()
			end)
			playerRowButtons[plr] = row
		end
	end
	updatePlayerRowVisuals()
end

rebuildPlayerList()
Players.PlayerAdded:Connect(rebuildPlayerList)
Players.PlayerRemoving:Connect(function(plr)
	clearEspForPlayer(plr)
	if selectedTarget == plr then
		selectedTarget = nil
	end
	rebuildPlayerList()
end)

local _, setStickFront = makeToggleRow(pages.Teleport, "Stick Front", false, function(on)
	stickFrontEnabled = on
end)
setters.stickFront = setStickFront

local _, setFlingTarget = makeToggleRow(pages.Teleport, "Fling Target", false, function(on)
	flingTargetEnabled = on
end)
setters.flingTarget = setFlingTarget

-- AIM TAB
local _, setAimHead = makeToggleRow(pages.Aim, "Aim Head (FOV)", false, function(on)
	aimHeadEnabled = on
	fovRingFrame.Visible = on
end)
setters.aimHead = setAimHead

makeSliderCard(pages.Aim, "Aim FOV Radius", 40, 350, aimFov, " px", function(v)
	aimFov = v
	fovRingFrame.Size = UDim2.new(0, aimFov * 2, 0, aimFov * 2)
end)

local _, setCameraFov = makeToggleRow(pages.Aim, "Custom Camera FOV", false, function(on)
	cameraFovEnabled = on
	local cam = Workspace.CurrentCamera
	if cam then
		if on then
			cam.FieldOfView = cameraFovDegrees
		else
			cam.FieldOfView = defaultCameraFov
		end
	end
end)
setters.cameraFov = setCameraFov

makeSliderCard(pages.Aim, "Camera FOV (View Angle)", 30, 120, cameraFovDegrees, "°", function(v)
	cameraFovDegrees = v
	if cameraFovEnabled then
		local cam = Workspace.CurrentCamera
		if cam then
			cam.FieldOfView = cameraFovDegrees
		end
	end
end)

local _, setWallbang = makeToggleRow(pages.Aim, "Wallbang", false, function(on)
	wallbangEnabled = on
end)
setters.wallbang = setWallbang

local _, setNoclip = makeToggleRow(pages.Aim, "Noclip", false, function(on)
	noclipEnabled = on
end)
setters.noclip = setNoclip

local _, setEsp = makeToggleRow(pages.Aim, "ESP Rainbow & Name", false, function(on)
	espEnabled = on
	if not on then
		clearAllEsp()
	end
end)
setters.esp = setEsp

-- TOOL TM TAB
makeTextInputCard(pages["Tool TM"], "Sound Box ID", "", "Please enter the music ID", function(txt)
	soundIdInput = txt
	if soundBoxEnabled then
		syncProximitySoundBox()
	end
end)

local _, setSoundBox = makeToggleRow(pages["Tool TM"], "My Sound Box", false, function(on)
	soundBoxEnabled = on
	if on then
		syncProximitySoundBox()
	else
		stopProximitySoundBox()
	end
end)
setters.soundBox = setSoundBox

local _, setSpam = makeToggleRow(pages["Tool TM"], "Spam Heavy Remz", false, function(on)
	spamHeavyEnabled = on
end)
setters.spam = setSpam

makeSliderCard(pages["Tool TM"], "Pull Range (700m Max)", 25, 700, pullRange, " m", function(v)
	pullRange = v
end)

local _, setOrbit = makeToggleRow(pages["Tool TM"], "Pull Orbit (Gravity Items)", false, function(on)
	pullOrbitEnabled = on
end)
setters.orbit = setOrbit

local resetBtn = Instance.new("TextButton")
resetBtn.Size = UDim2.new(1, -2, 0, 36)
resetBtn.BackgroundColor3 = THEME.GlassCard
resetBtn.BackgroundTransparency = THEME.GlassCardAlpha
resetBtn.BorderSizePixel = 0
resetBtn.AutoButtonColor = false
resetBtn.Text = "Restore / Reset All"
resetBtn.TextColor3 = THEME.AccentRed
resetBtn.TextSize = 12
resetBtn.Font = Enum.Font.GothamBold
resetBtn.Parent = pages["Tool TM"]
addCorner(resetBtn, 11)
addStroke(resetBtn, THEME.StrokeSoft, 1.2, 0.22)

resetBtn.Activated:Connect(function()
	for _, fn in pairs(setters) do
		fn(false)
	end
	for _, fn in pairs(themeSetters) do
		fn(false)
	end
	stopProximitySoundBox()
	applyShaderTimePreset(nil)
	local cam = Workspace.CurrentCamera
	if cam then
		cam.FieldOfView = defaultCameraFov
	end
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed = 16
		applyJumpToHumanoid(hum, 50)
	end
end)

-- THEME TAB
local themeLock = false
local function selectTimeTheme(presetKey, enabledState)
	if themeLock then
		return
	end
	themeLock = true
	for k, fn in pairs(themeSetters) do
		if k ~= presetKey then
			fn(false)
		end
	end
	themeLock = false

	if enabledState then
		applyShaderTimePreset(presetKey)
	else
		applyShaderTimePreset(nil)
	end
end

local _, setDaytime = makeToggleRow(pages.Theme, "Daytime", false, function(on)
	selectTimeTheme("Daytime", on)
end)
themeSetters.Daytime = setDaytime

local _, setSunset = makeToggleRow(pages.Theme, "Sunset", false, function(on)
	selectTimeTheme("Sunset", on)
end)
themeSetters.Sunset = setSunset

local _, setNight = makeToggleRow(pages.Theme, "Night", false, function(on)
	selectTimeTheme("Night", on)
end)
themeSetters.Night = setNight

local _, setCloudy = makeToggleRow(pages.Theme, "Cloudy", false, function(on)
	selectTimeTheme("Cloudy", on)
end)
themeSetters.Cloudy = setCloudy

local _, setShore = makeToggleRow(pages.Theme, "Shore", false, function(on)
	selectTimeTheme("Shore", on)
end)
themeSetters.Shore = setShore

local resetThemeBtn = Instance.new("TextButton")
resetThemeBtn.Size = UDim2.new(1, -2, 0, 36)
resetThemeBtn.BackgroundColor3 = THEME.GlassCard
resetThemeBtn.BackgroundTransparency = THEME.GlassCardAlpha
resetThemeBtn.BorderSizePixel = 0
resetThemeBtn.AutoButtonColor = false
resetThemeBtn.Text = "Reset Default Theme"
resetThemeBtn.TextColor3 = THEME.AccentBlue
resetThemeBtn.TextSize = 12
resetThemeBtn.Font = Enum.Font.GothamBold
resetThemeBtn.Parent = pages.Theme
addCorner(resetThemeBtn, 11)
addStroke(resetThemeBtn, THEME.StrokeSoft, 1.2, 0.22)

resetThemeBtn.Activated:Connect(function()
	for _, fn in pairs(themeSetters) do
		fn(false)
	end
	applyShaderTimePreset(nil)
end)
local function getBestTargetInFov()
	local cam = Workspace.CurrentCamera
	if not cam then return nil end
	local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
	local bestHead = nil
	local bestDist = aimFov

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			local head = plr.Character:FindFirstChild("Head")
			local hum = plr.Character:FindFirstChildOfClass("Humanoid")
			if head and hum and hum.Health > 0 then
				local screenPos, onScreen = cam:WorldToViewportPoint(head.Position)
				if onScreen and screenPos.Z > 0 then
					local pt = Vector2.new(screenPos.X, screenPos.Y)
					local d = (pt - center).Magnitude
					if d <= bestDist then
						local clearLine = true
						if not wallbangEnabled then
							local params = RaycastParams.new()
							params.FilterType = Enum.RaycastFilterType.Exclude
							params.FilterDescendantsInstances = { LocalPlayer.Character, plr.Character }
							local hit = Workspace:Raycast(cam.CFrame.Position, head.Position - cam.CFrame.Position, params)
							if hit then
								clearLine = false
							end
						end
						if clearLine then
							bestDist = d
							bestHead = head
						end
					end
				end
			end
		end
	end
	return bestHead
end

local unanchoredParts = {}
local unanchoredLookup = {}
local pulledCollisionCache = {}

local function isCharacterPart(part)
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Character and part:IsDescendantOf(plr.Character) then
			return true
		end
	end
	return false
end

local function isVehicleSeatPart(part)
	return part:IsA("VehicleSeat") or part:IsA("Seat")
end

local function trackPotentialGravityPart(inst)
	if not inst or not inst:IsA("BasePart") then
		return
	end
	if inst.Name == "Terrain" or inst:IsDescendantOf(Workspace.Terrain) then
		return
	end
	if inst.Anchored or unanchoredLookup[inst] then
		return
	end
	unanchoredLookup[inst] = true
	table.insert(unanchoredParts, inst)
end

local function untrackGravityPart(inst)
	if not unanchoredLookup[inst] then
		return
	end
	unanchoredLookup[inst] = nil
	pulledCollisionCache[inst] = nil
	for i = #unanchoredParts, 1, -1 do
		if unanchoredParts[i] == inst then
			table.remove(unanchoredParts, i)
			break
		end
	end
end

local function restorePulledParts()
	for part, prevCollide in pairs(pulledCollisionCache) do
		if part and part.Parent then
			pcall(function()
				part.CanCollide = prevCollide
				local bv = part:FindFirstChild("TM_Pull_BV")
				if bv then
					bv:Destroy()
				end
			end)
		end
	end
	pulledCollisionCache = {}
end

task.spawn(function()
	local okList, all = pcall(function()
		return Workspace:GetDescendants()
	end)
	if not okList or not all then
		return
	end
	local maxInit = math.min(#all, 3500)
	for i = 1, maxInit do
		trackPotentialGravityPart(all[i])
		if i % 350 == 0 then
			task.wait()
		end
	end
end)

Workspace.DescendantAdded:Connect(function(inst)
	if inst:IsA("BasePart") then
		trackPotentialGravityPart(inst)
	end
end)

Workspace.DescendantRemoving:Connect(function(inst)
	if unanchoredLookup[inst] then
		untrackGravityPart(inst)
	end
end)

local lastRemoteScan = 0
local lastFakeFpsBroadcast = 0
local lastFullPartRefresh = 0
local cachedRemotes = {}
local spamPulseTimer = 0
local orbitAngle = 0
local fpsCounter = 0
local fpsTimer = 0

local function refreshAllUnanchoredParts()
	local okList, all = pcall(function()
		return Workspace:GetDescendants()
	end)
	if not okList or not all then
		return
	end
	local maxScan = math.min(#all, 3500)
	for i = 1, maxScan do
		local inst = all[i]
		if inst and inst:IsA("BasePart") and not inst.Anchored and not unanchoredLookup[inst] and inst.Name ~= "Terrain" then
			unanchoredLookup[inst] = true
			table.insert(unanchoredParts, inst)
		end
	end
end

local function refreshSpamRemotes()
	local list = {}
	local keywords = {
		"heavy", "remz", "skill", "atk", "attack", "hit", "damage",
		"swing", "punch", "shoot", "fire", "use", "item", "tool",
		"drop", "spawn", "throw", "equip", "action", "ability", "cast"
	}
	for _, desc in ipairs(game:GetDescendants()) do
		if desc:IsA("RemoteEvent") or desc:IsA("RemoteFunction") then
			local lowerName = string.lower(desc.Name)
			for _, kw in ipairs(keywords) do
				if string.find(lowerName, kw, 1, true) then
					table.insert(list, desc)
					break
				end
			end
			if #list >= 65 then
				break
			end
		end
	end
	cachedRemotes = list
end

local function broadcastFakeFpsRemotes(val)
	for _, desc in ipairs(game:GetDescendants()) do
		if desc:IsA("RemoteEvent") and string.find(string.lower(desc.Name), "fps", 1, true) then
			pcall(function()
				desc:FireServer(val)
			end)
		end
	end
end

local function getPingMs()
	local pingVal = 0
	pcall(function()
		local net = Stats and Stats:FindFirstChild("Network")
		local item = net and net:FindFirstChild("ServerStatsItem") and net.ServerStatsItem:FindFirstChild("Data Ping")
		if item then
			pingVal = math.max(0, math.floor(item:GetValue() + 0.5))
		end
	end)
	return pingVal
end

local function getMemoryMb()
	local memMb = 0
	pcall(function()
		if Stats and Stats.GetTotalMemoryUsageMb then
			memMb = math.max(0, math.floor(Stats:GetTotalMemoryUsageMb() + 0.5))
		end
	end)
	return memMb
end

RunService.Stepped:Connect(function()
	if (noclipEnabled or flingTargetEnabled) and LocalPlayer.Character then
		for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanCollide = false
			end
		end
	end
end)

RunService.Heartbeat:Connect(function(dt)
	local now = tick()
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso"))

	if lockedClockTime ~= nil and Lighting.ClockTime ~= lockedClockTime then
		pcall(function()
			Lighting.ClockTime = lockedClockTime
			if lockedLatitude ~= nil then
				Lighting.GeographicLatitude = lockedLatitude
			end
		end)
	end

	if activeThemePreset then
		updateGroundBounceFollow()
	end

	if soundBoxEnabled then
		syncProximitySoundBox()
	end

	if hum and speedEnabled and hum.WalkSpeed ~= speedValue then
		hum.WalkSpeed = speedValue
	end

	if hum and jumpEnabled then
		applyJumpToHumanoid(hum, jumpValue)
	end

	if fakeFpsEnabled then
		applyFakeFpsToSupportedHeadUi()
		if now - lastFakeFpsBroadcast >= 0.75 then
			lastFakeFpsBroadcast = now
			broadcastFakeFpsRemotes(fakeFpsValue)
		end
	end

	if brightMapEnabled and Lighting.ClockTime ~= 14 then
		pcall(function()
			Lighting.ClockTime = 14
			Lighting.Brightness = 2.6
			Lighting.GlobalShadows = false
		end)
	end

	if antiFallEnabled and root and root.AssemblyLinearVelocity.Y < -85 then
		root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, -35, root.AssemblyLinearVelocity.Z)
	end

	if stickFrontEnabled and selectedTarget and char and root then
		local tHead, tRoot = getTargetHeadOrRoot(selectedTarget)
		local anchorPart = tHead or tRoot
		if anchorPart then
			local facePos = anchorPart.Position + anchorPart.CFrame.LookVector * 3.0
			local stickCF = CFrame.lookAt(facePos, Vector3.new(anchorPart.Position.X, facePos.Y, anchorPart.Position.Z))
			if hum then
				hum.Sit = false
				hum.PlatformStand = false
			end
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
			root.CFrame = stickCF
			pcall(function()
				char:PivotTo(stickCF)
			end)
		end
	end

	if flingTargetEnabled and selectedTarget and char and root then
		local _, tRoot = getTargetHeadOrRoot(selectedTarget)
		if tRoot then
			flingSpinAngle += dt * 85
			local wave = math.sin(flingSpinAngle * 0.7)
			local offset = Vector3.new(
				math.cos(flingSpinAngle) * 1.1,
				wave * 1.1,
				math.sin(flingSpinAngle) * 1.1
			)
			local slamPos = tRoot.Position + offset + (tRoot.AssemblyLinearVelocity * 0.045)
			local slamCF = CFrame.new(slamPos)
				* CFrame.Angles(flingSpinAngle * 2.2, flingSpinAngle * 3.1, math.rad(75 * wave))

			if hum then
				hum.Sit = false
			end
			root.CFrame = slamCF
			pcall(function()
				char:PivotTo(slamCF)
			end)

			local flingDir = Vector3.new(
				math.cos(flingSpinAngle) * 0.95,
				1.85,
				math.sin(flingSpinAngle) * 0.95
			).Unit
			root.AssemblyLinearVelocity = flingDir * 380
			root.AssemblyAngularVelocity = Vector3.new(1100, 1400, 1100)
		end
	end

	if pullOrbitEnabled and root and char then
		pcall(function()
			LocalPlayer.SimulationRadius = 10000
			LocalPlayer.MaximumSimulationRadius = 10000
		end)
		pcall(function()
			if sethiddenproperty then
				sethiddenproperty(LocalPlayer, "SimulationRadius", 10000)
				sethiddenproperty(LocalPlayer, "MaximumSimulationRadius", 10000)
			end
		end)

		if now - lastFullPartRefresh >= 3.0 then
			lastFullPartRefresh = now
			refreshAllUnanchoredParts()
		end

		orbitAngle += dt * 7.5
		local rootPos = root.Position
		local pulledCount = 0

		for i = #unanchoredParts, 1, -1 do
			local obj = unanchoredParts[i]
			if not obj or not obj.Parent or obj.Anchored then
				unanchoredLookup[obj] = nil
				pulledCollisionCache[obj] = nil
				table.remove(unanchoredParts, i)
			elseif not obj:IsDescendantOf(char) and not isCharacterPart(obj) and not isVehicleSeatPart(obj) then
				local dist = (rootPos - obj.Position).Magnitude
				if dist <= pullRange then
					pulledCount += 1
					if pulledCollisionCache[obj] == nil then
						pulledCollisionCache[obj] = obj.CanCollide
					end
					pcall(function()
						obj.CanCollide = false
						obj.Massless = true
					end)

					local ringIdx = pulledCount % 6
					local ringRadius = 6.5 + (ringIdx * 3.2)
					local heightOffset = 1.5 + ((pulledCount % 7) * 1.8)
					local theta = orbitAngle + (pulledCount * 0.38)

					local desiredPos = rootPos + Vector3.new(
						math.cos(theta) * ringRadius,
						heightOffset,
						math.sin(theta) * ringRadius
					)
					local toOrbit = desiredPos - obj.Position
					local vel = toOrbit * 24
					if vel.Magnitude > 260 then
						vel = vel.Unit * 260
					end

					pcall(function()
						obj.AssemblyLinearVelocity = vel
						obj.AssemblyAngularVelocity = Vector3.new(20, 34, 20)
						local bv = obj:FindFirstChild("TM_Pull_BV")
						if not bv then
							bv = Instance.new("BodyVelocity")
							bv.Name = "TM_Pull_BV"
							bv.MaxForce = Vector3.new(1e7, 1e7, 1e7)
							bv.P = 12000
							bv.Parent = obj
						end
						bv.Velocity = vel
					end)
				end
			end
		end
	elseif next(pulledCollisionCache) ~= nil then
		restorePulledParts()
	end

	if spamHeavyEnabled then
		if now - lastRemoteScan >= 1.5 then
			lastRemoteScan = now
			refreshSpamRemotes()
		end
		spamPulseTimer += dt
		if spamPulseTimer >= 0.06 then
			spamPulseTimer = 0
			if char then
				for _, child in ipairs(char:GetChildren()) do
					if child:IsA("Tool") then
						pcall(function()
							child:Activate()
						end)
					end
				end
			end
			for _, remote in ipairs(cachedRemotes) do
				if remote and remote.Parent then
					if remote:IsA("RemoteEvent") then
						pcall(function()
							remote:FireServer()
						end)
					elseif remote:IsA("RemoteFunction") then
						task.spawn(function()
							pcall(function()
								remote:InvokeServer()
							end)
						end)
					end
				end
			end
		end
	end
end)

RunService.RenderStepped:Connect(function(dt)
	fpsCounter += 1
	fpsTimer += dt
	if fpsTimer >= 0.5 then
		local fpsNow = math.max(1, math.floor(fpsCounter / fpsTimer + 0.5))
		local pingNow = getPingMs()
		local memNow = getMemoryMb()
		StatsLabel.Text = string.format("FPS: %d  |  Ping: %dms  |  Mem: %dMB", fpsNow, pingNow, memNow)
		fpsCounter = 0
		fpsTimer = 0
	end

	local cam = Workspace.CurrentCamera
	if cam then
		if cameraFovEnabled then
			if math.abs(cam.FieldOfView - cameraFovDegrees) > 0.05 then
				cam.FieldOfView = cameraFovDegrees
			end
		else
			defaultCameraFov = cam.FieldOfView
		end
	end

	local center = cam and Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5) or Vector2.zero

	fovRingFrame.Visible = aimHeadEnabled
	fovRingFrame.Size = UDim2.new(0, aimFov * 2, 0, aimFov * 2)
	fovRingFrame.Position = UDim2.new(0, center.X, 0, center.Y)

	if aimHeadEnabled and cam then
		local head = getBestTargetInFov()
		if head then
			cam.CFrame = CFrame.lookAt(cam.CFrame.Position, head.Position)
		end
	end

	if espEnabled then
		local hue = (tick() * 0.25) % 1
		local rainbowColor = Color3.fromHSV(hue, 0.85, 1)

		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and plr.Character then
				local head = plr.Character:FindFirstChild("Head")
				local hum = plr.Character:FindFirstChildOfClass("Humanoid")
				if head and hum and hum.Health > 0 then
					local data = espObjects[plr]
					if not data then
						local hl = Instance.new("Highlight")
						hl.FillTransparency = 0.7
						hl.OutlineTransparency = 0
						hl.Parent = plr.Character

						local bb = Instance.new("BillboardGui")
						bb.Size = UDim2.new(0, 140, 0, 24)
						bb.StudsOffset = Vector3.new(0, 2.4, 0)
						bb.AlwaysOnTop = true
						bb.Parent = head

						local lbl = Instance.new("TextLabel")
						lbl.Size = UDim2.new(1, 0, 1, 0)
						lbl.BackgroundTransparency = 1
						lbl.Font = Enum.Font.GothamBold
						lbl.TextSize = 12
						lbl.TextStrokeTransparency = 0.2
						lbl.Parent = bb

						data = { highlight = hl, billboard = bb, label = lbl }
						espObjects[plr] = data
					end

					data.highlight.FillColor = rainbowColor
					data.highlight.OutlineColor = rainbowColor
					data.label.TextColor3 = rainbowColor
					local distStuds = 0
					if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
						distStuds = math.floor((head.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude)
					end
					data.label.Text = plr.Name .. " [" .. tostring(distStuds) .. "m]"
				else
					clearEspForPlayer(plr)
				end
			end
		end
	end
end)

local minimized = false
MinBtn.Activated:Connect(function()
	minimized = not minimized
	TabBar.Visible = not minimized
	ContentArea.Visible = not minimized
	MainFrame.ClipsDescendants = minimized
	MainFrame.Size = minimized and MINI_SIZE or FULL_SIZE
	MinBtn.Text = minimized and "+" or "-"
end)

CloseBtn.Activated:Connect(function()
	clearAllEsp()
	stopProximitySoundBox()
	restorePulledParts()
	restoreOriginalLighting()
	local cam = Workspace.CurrentCamera
	if cam then
		cam.FieldOfView = defaultCameraFov
	end
	if FloatingTPGui then
		pcall(function() FloatingTPGui:Destroy() end)
	end
	if StatsGui then
		pcall(function() StatsGui:Destroy() end)
	end
	if TracerGui then
		pcall(function() TracerGui:Destroy() end)
	end
	ScreenGui:Destroy()
end)

selectTab("Main")

local LoaderOverlay = Instance.new("Frame")
LoaderOverlay.Name = "LoaderOverlay"
LoaderOverlay.Size = UDim2.new(0, 330, 0, 100)
LoaderOverlay.Position = UDim2.new(0.5, -165, 0.5, -50)
LoaderOverlay.BackgroundColor3 = THEME.GlassMain
LoaderOverlay.BackgroundTransparency = 0.22
LoaderOverlay.BorderSizePixel = 0
LoaderOverlay.Parent = ScreenGui
addCorner(LoaderOverlay, 14)
addStroke(LoaderOverlay, THEME.StrokeSoft, 1.4, 0.16)

local LoaderTitle = Instance.new("TextLabel")
LoaderTitle.Size = UDim2.new(1, -24, 0, 22)
LoaderTitle.Position = UDim2.new(0, 12, 0, 12)
LoaderTitle.BackgroundTransparency = 1
LoaderTitle.Text = "Loading THAIMION ELITE..."
LoaderTitle.TextColor3 = THEME.TextDark
LoaderTitle.TextSize = 13.5
LoaderTitle.Font = Enum.Font.GothamBold
LoaderTitle.TextXAlignment = Enum.TextXAlignment.Left
LoaderTitle.Parent = LoaderOverlay

local PercentText = Instance.new("TextLabel")
PercentText.Size = UDim2.new(0, 58, 0, 22)
PercentText.Position = UDim2.new(1, -70, 0, 12)
PercentText.BackgroundTransparency = 1
PercentText.Text = "0%"
PercentText.TextColor3 = THEME.AccentBlue
PercentText.TextSize = 13.5
PercentText.Font = Enum.Font.GothamBold
PercentText.TextXAlignment = Enum.TextXAlignment.Right
PercentText.Parent = LoaderOverlay

local BarBg = Instance.new("Frame")
BarBg.Size = UDim2.new(1, -24, 0, 11)
BarBg.Position = UDim2.new(0, 12, 0, 56)
BarBg.BackgroundColor3 = Color3.fromRGB(214, 226, 244)
BarBg.BackgroundTransparency = 0.25
BarBg.Parent = LoaderOverlay
addCorner(BarBg, 6)

local BarFill = Instance.new("Frame")
BarFill.Size = UDim2.new(0, 0, 1, 0)
BarFill.BackgroundColor3 = THEME.AccentBlue
BarFill.Parent = BarBg
addCorner(BarFill, 6)

task.spawn(function()
	local tween = TweenService:Create(
		BarFill,
		TweenInfo.new(1.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
		{ Size = UDim2.new(1, 0, 1, 0) }
	)

	local stepConn = RunService.RenderStepped:Connect(function()
		local pct = math.clamp(math.floor(BarFill.Size.X.Scale * 100 + 0.5), 0, 100)
		PercentText.Text = tostring(pct) .. "%"
	end)

	tween:Play()
	tween.Completed:Wait()

	if stepConn then
		stepConn:Disconnect()
	end

	BarFill.Size = UDim2.new(1, 0, 1, 0)
	PercentText.Text = "100%"
	task.wait(0.25)

	LoaderOverlay:Destroy()
	MainFrame.Visible = true
	TopStatsBar.Visible = true
	task.wait(0.1)
	showSuccessBanner("Loaded Successfully", "THAIMION ELITE is ready")
end)
