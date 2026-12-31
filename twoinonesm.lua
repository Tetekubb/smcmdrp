local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local function getUiParent()
	local ok, coreGui = pcall(function()
		return game:GetService("CoreGui")
	end)
	if ok and coreGui then
		local testOk = pcall(function()
			local f = Instance.new("Folder")
			f.Name = "VectraParentTest"
			f.Parent = coreGui
			f:Destroy()
		end)
		if testOk then
			return coreGui
		end
	end
	return PlayerGui
end

local UI_PARENT = getUiParent()
local GUI_NAME = "SaimaiModeSelector_Compact"
if UI_PARENT:FindFirstChild(GUI_NAME) then
	UI_PARENT[GUI_NAME]:Destroy()
end
if PlayerGui:FindFirstChild(GUI_NAME) then
	PlayerGui[GUI_NAME]:Destroy()
end

local VectraUI = {}

local THEME = {
	BgTop = Color3.fromRGB(28, 28, 33),
	BgMid = Color3.fromRGB(16, 16, 20),
	BgBot = Color3.fromRGB(10, 10, 12),
	Card = Color3.fromRGB(22, 22, 27),
	Border = Color3.fromRGB(62, 62, 72),
	BorderLight = Color3.fromRGB(125, 125, 140),
	Accent = Color3.fromRGB(240, 240, 246),
	TextMain = Color3.fromRGB(246, 246, 250),
	TextMuted = Color3.fromRGB(155, 155, 168),
}

local function tween(obj, info, props)
	local t = TweenService:Create(obj, info, props)
	t:Play()
	return t
end

local function buildImageCandidates(assetId)
	local cleanId = tostring(assetId or ""):match("%d+")
	if not cleanId then return {} end
	return {
		string.format("rbxthumb://type=Asset&id=%s&w=420&h=420", cleanId),
		"rbxassetid://" .. cleanId,
		string.format("rbxthumb://type=Asset&id=%s&w=768&h=768", cleanId),
	}
end

local function applyRobloxImage(imageLabel, assetId, fallbackTextLabel)
	local candidates = buildImageCandidates(assetId)
	if #candidates == 0 then
		if fallbackTextLabel then
			fallbackTextLabel.Text = "No ID"
			fallbackTextLabel.Visible = true
		end
		return
	end

	local index, retries, done = 1, 0, false

	local function tryNext()
		if done or not imageLabel or not imageLabel.Parent then return end
		if index > #candidates then
			if retries < 2 then
				retries += 1
				index = 1
				task.delay(1.1, tryNext)
				return
			end
			if fallbackTextLabel then
				fallbackTextLabel.Text = tostring(assetId)
				fallbackTextLabel.Visible = true
			end
			return
		end
		imageLabel.Image = candidates[index]
		index += 1
	end

	imageLabel:GetPropertyChangedSignal("IsLoaded"):Connect(function()
		if imageLabel.IsLoaded then
			done = true
			if fallbackTextLabel then fallbackTextLabel.Visible = false end
		end
	end)

	task.spawn(function()
		for _ = 1, (#candidates * 2) + 2 do
			if done or not imageLabel or not imageLabel.Parent then return end
			tryNext()
			task.wait(0.85)
			if imageLabel.IsLoaded then
				done = true
				if fallbackTextLabel then fallbackTextLabel.Visible = false end
				return
			end
		end
	end)
end

local function runRemoteUrl(url)
	assert(type(url) == "string" and url ~= "", "Missing script URL")
	local src = game:HttpGet(url)
	local fn = loadstring(src)
	assert(type(fn) == "function", "Failed to compile script")
	return fn()
end

local function makeDraggable(trigger, target)
	local dragging, moved = false, false
	local dragStart = Vector2.zero
	local startPos = target.Position
	local conns = {}

	table.insert(conns, trigger.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			moved = false
			dragStart = Vector2.new(input.Position.X, input.Position.Y)
			startPos = target.Position
		end
	end))

	table.insert(conns, UserInputService.InputChanged:Connect(function(input)
		if not dragging then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStart
			if not moved and delta.Magnitude > 5 then moved = true end
			if moved then
				target.Position = UDim2.new(
					startPos.X.Scale,
					startPos.X.Offset + delta.X,
					startPos.Y.Scale,
					startPos.Y.Offset + delta.Y
				)
			end
		end
	end))

	table.insert(conns, UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
			moved = false
		end
	end))

	return conns
end

local function createCornerBrackets(parent, len, thickness)
	local holder = Instance.new("Frame")
	holder.Size = UDim2.fromScale(1, 1)
	holder.BackgroundTransparency = 1
	holder.ZIndex = 12
	holder.Parent = parent

	local function bar(size, pos, anchor)
		local f = Instance.new("Frame")
		f.Size = size
		f.Position = pos
		f.AnchorPoint = anchor
		f.BackgroundColor3 = THEME.Accent
		f.BackgroundTransparency = 0.78
		f.BorderSizePixel = 0
		f.ZIndex = 12
		f.Parent = holder
		return f
	end

	local bars = {
		bar(UDim2.fromOffset(len, thickness), UDim2.fromOffset(-3, -3), Vector2.new(0, 0)),
		bar(UDim2.fromOffset(thickness, len), UDim2.fromOffset(-3, -3), Vector2.new(0, 0)),
		bar(UDim2.fromOffset(len, thickness), UDim2.new(1, 3, 0, -3), Vector2.new(1, 0)),
		bar(UDim2.fromOffset(thickness, len), UDim2.new(1, 3, 0, -3), Vector2.new(1, 0)),
		bar(UDim2.fromOffset(len, thickness), UDim2.new(0, -3, 1, 3), Vector2.new(0, 1)),
		bar(UDim2.fromOffset(thickness, len), UDim2.new(0, -3, 1, 3), Vector2.new(0, 1)),
		bar(UDim2.fromOffset(len, thickness), UDim2.new(1, 3, 1, 3), Vector2.new(1, 1)),
		bar(UDim2.fromOffset(thickness, len), UDim2.new(1, 3, 1, 3), Vector2.new(1, 1)),
	}

	return function(active)
		for _, b in ipairs(bars) do
			tween(b, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
				BackgroundTransparency = active and 0.08 or 0.78,
			})
		end
	end
end

function VectraUI:CreateCompactSelector(opts)
	opts = opts or {}
	local titleText = opts.Title or "Vectra Hub"
	local logoId = opts.LogoId or "87284333971105"
	local modes = opts.Modes or {}
	local connections = {}

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = GUI_NAME
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Parent = UI_PARENT

	-- แจ้งเตือนเล็ก ๆ มุมขวาล่าง
	local notifHolder = Instance.new("Frame")
	notifHolder.Size = UDim2.fromOffset(220, 120)
	notifHolder.Position = UDim2.new(1, -12, 1, -12)
	notifHolder.AnchorPoint = Vector2.new(1, 1)
	notifHolder.BackgroundTransparency = 1
	notifHolder.ZIndex = 50
	notifHolder.Parent = screenGui

	local nLayout = Instance.new("UIListLayout", notifHolder)
	nLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	nLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	nLayout.Padding = UDim.new(0, 6)

	function VectraUI:Notify(title, text, dur)
		if not screenGui or not screenGui.Parent then return end
		local card = Instance.new("Frame")
		card.Size = UDim2.fromOffset(215, 42)
		card.BackgroundColor3 = THEME.Card
		card.BackgroundTransparency = 1
		card.ZIndex = 51
		card.Parent = notifHolder
		Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
		local st = Instance.new("UIStroke", card)
		st.Color = THEME.BorderLight
		st.Transparency = 1

		local tLbl = Instance.new("TextLabel")
		tLbl.Size = UDim2.new(1, -14, 0, 15)
		tLbl.Position = UDim2.fromOffset(8, 5)
		tLbl.BackgroundTransparency = 1
		tLbl.Font = Enum.Font.GothamBold
		tLbl.Text = tostring(title)
		tLbl.TextColor3 = THEME.TextMain
		tLbl.TextSize = 11
		tLbl.TextXAlignment = Enum.TextXAlignment.Left
		tLbl.ZIndex = 52
		tLbl.Parent = card

		local cLbl = Instance.new("TextLabel")
		cLbl.Size = UDim2.new(1, -14, 0, 15)
		cLbl.Position = UDim2.fromOffset(8, 21)
		cLbl.BackgroundTransparency = 1
		cLbl.Font = Enum.Font.Gotham
		cLbl.Text = tostring(text)
		cLbl.TextColor3 = THEME.TextMuted
		cLbl.TextSize = 10
		cLbl.TextXAlignment = Enum.TextXAlignment.Left
		cLbl.TextTruncate = Enum.TextTruncate.AtEnd
		cLbl.ZIndex = 52
		cLbl.Parent = card

		tween(card, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { BackgroundTransparency = 0.1 })
		tween(st, TweenInfo.new(0.2), { Transparency = 0.35 })

		task.delay(dur or 2, function()
			if not card or not card.Parent then return end
			local out = tween(card, TweenInfo.new(0.18), { BackgroundTransparency = 1 })
			tween(st, TweenInfo.new(0.18), { Transparency = 1 })
			out.Completed:Connect(function()
				if card and card.Parent then card:Destroy() end
			end)
		end)
	end

	-- หน้าต่างขนาดเล็ก (430 x 225)
	local main = Instance.new("CanvasGroup")
	main.Size = UDim2.fromOffset(430, 225)
	main.Position = UDim2.fromScale(0.5, 0.5)
	main.AnchorPoint = Vector2.new(0.5, 0.5)
	main.GroupTransparency = 1
	main.Active = true
	main.Parent = screenGui
	Instance.new("UICorner", main).CornerRadius = UDim.new(0, 13)

	local mainStroke = Instance.new("UIStroke", main)
	mainStroke.Color = THEME.Border
	mainStroke.Thickness = 1.15

	local uiScale = Instance.new("UIScale", main)
	local targetScale = 1

	local function updateScale()
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local s = math.min((vp.X - 24) / 430, (vp.Y - 36) / 225)
		targetScale = math.clamp(s, 0.65, 1.05)
		uiScale.Scale = targetScale
	end
	updateScale()
	if workspace.CurrentCamera then
		table.insert(connections, workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale))
	end

	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.new(1, 1, 1)
	bg.BorderSizePixel = 0
	bg.ZIndex = 1
	bg.Parent = main
	Instance.new("UICorner", bg).CornerRadius = UDim.new(0, 13)

	local grad = Instance.new("UIGradient", bg)
	grad.Rotation = 135
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, THEME.BgTop),
		ColorSequenceKeypoint.new(0.55, THEME.BgMid),
		ColorSequenceKeypoint.new(1, THEME.BgBot),
	})

	-- ฝนตกเบา ๆ
	local rainLayer = Instance.new("Frame")
	rainLayer.Size = UDim2.fromScale(1, 1)
	rainLayer.BackgroundTransparency = 1
	rainLayer.ClipsDescendants = true
	rainLayer.ZIndex = 2
	rainLayer.Parent = main

	local drops = {}
	local rng = Random.new()
	for i = 1, 22 do
		local d = Instance.new("Frame")
		d.BorderSizePixel = 0
		d.Rotation = 14
		d.BackgroundColor3 = Color3.fromRGB(220, 220, 232)
		d.BackgroundTransparency = rng:NextNumber(0.62, 0.84)
		d.Size = UDim2.fromOffset(1, rng:NextInteger(12, 22))
		d.ZIndex = 2
		d.Parent = rainLayer
		local sx, sy = rng:NextNumber(0, 1.1), rng:NextNumber(-0.2, 1)
		d.Position = UDim2.fromScale(sx, sy)
		drops[i] = { obj = d, x = sx, y = sy, sy = rng:NextNumber(0.6, 1.15), sx = -0.18 }
	end

	table.insert(connections, RunService.RenderStepped:Connect(function(dt)
		if not main.Visible then return end
		local step = math.min(dt or 0.016, 0.05)
		for _, d in ipairs(drops) do
			d.y += d.sy * step
			d.x += d.sx * step
			if d.y > 1.15 or d.x < -0.1 then
				d.y = rng:NextNumber(-0.25, -0.05)
				d.x = rng:NextNumber(0.1, 1.15)
			end
			d.obj.Position = UDim2.fromScale(d.x, d.y)
		end
	end))

	-- Top Bar
	local topBar = Instance.new("Frame")
	topBar.Size = UDim2.new(1, 0, 0, 38)
	topBar.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
	topBar.BackgroundTransparency = 0.35
	topBar.BorderSizePixel = 0
	topBar.ZIndex = 4
	topBar.Parent = main

	local logoCircle = Instance.new("Frame")
	logoCircle.Size = UDim2.fromOffset(24, 24)
	logoCircle.Position = UDim2.new(0, 12, 0.5, 0)
	logoCircle.AnchorPoint = Vector2.new(0, 0.5)
	logoCircle.BackgroundColor3 = Color3.fromRGB(26, 26, 32)
	logoCircle.ZIndex = 5
	logoCircle.Parent = topBar
	Instance.new("UICorner", logoCircle).CornerRadius = UDim.new(1, 0)
	Instance.new("UIStroke", logoCircle).Color = THEME.BorderLight

	local logoImg = Instance.new("ImageLabel")
	logoImg.Size = UDim2.fromScale(1, 1)
	logoImg.BackgroundTransparency = 1
	logoImg.ScaleType = Enum.ScaleType.Crop
	logoImg.ZIndex = 6
	logoImg.Parent = logoCircle
	Instance.new("UICorner", logoImg).CornerRadius = UDim.new(1, 0)
	applyRobloxImage(logoImg, logoId)

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1, -60, 1, 0)
	titleLbl.Position = UDim2.fromOffset(44, 0)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Font = Enum.Font.GothamBold
	titleLbl.Text = titleText
	titleLbl.TextColor3 = THEME.TextMain
	titleLbl.TextSize = 13
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.ZIndex = 5
	titleLbl.Parent = topBar

	for _, c in ipairs(makeDraggable(topBar, main)) do
		table.insert(connections, c)
	end

	-- การ์ด 2 ฝั่ง
	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(1, -28, 1, -54)
	holder.Position = UDim2.new(0.5, 0, 0, 45)
	holder.AnchorPoint = Vector2.new(0.5, 0)
	holder.BackgroundTransparency = 1
	holder.ZIndex = 4
	holder.Parent = main

	local row = Instance.new("UIListLayout", holder)
	row.FillDirection = Enum.FillDirection.Horizontal
	row.HorizontalAlignment = Enum.HorizontalAlignment.Center
	row.VerticalAlignment = Enum.VerticalAlignment.Center
	row.Padding = UDim.new(0, 14)

	local launching = false

	local function destroyUi()
		for _, c in ipairs(connections) do
			pcall(function() c:Disconnect() end)
		end
		table.clear(connections)
		if screenGui and screenGui.Parent then screenGui:Destroy() end
	end

	for i = 1, 2 do
		local m = modes[i] or {}
		local wrap = Instance.new("Frame")
		wrap.Size = UDim2.new(0.5, -10, 1, -8)
		wrap.BackgroundTransparency = 1
		wrap.ZIndex = 5
		wrap.Parent = holder

		local wrapScale = Instance.new("UIScale", wrap)

		local card = Instance.new("TextButton")
		card.Size = UDim2.fromScale(1, 1)
		card.BackgroundColor3 = THEME.Card
		card.AutoButtonColor = false
		card.Text = ""
		card.ClipsDescendants = true
		card.ZIndex = 6
		card.Parent = wrap
		Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)

		local st = Instance.new("UIStroke", card)
		st.Color = THEME.Border
		st.Thickness = 1.2

		local art = Instance.new("ImageLabel")
		art.Size = UDim2.fromScale(1, 1)
		art.Position = UDim2.fromScale(0.5, 0.5)
		art.AnchorPoint = Vector2.new(0.5, 0.5)
		art.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
		art.ScaleType = Enum.ScaleType.Crop
		art.ZIndex = 7
		art.Parent = card

		local artScale = Instance.new("UIScale", art)

		local fb = Instance.new("TextLabel")
		fb.Size = UDim2.new(1, -12, 0, 24)
		fb.Position = UDim2.new(0.5, 0, 0.42, 0)
		fb.AnchorPoint = Vector2.new(0.5, 0.5)
		fb.BackgroundTransparency = 1
		fb.Font = Enum.Font.GothamMedium
		fb.TextColor3 = THEME.TextMuted
		fb.TextSize = 10
		fb.Visible = false
		fb.ZIndex = 8
		fb.Parent = card
		applyRobloxImage(art, m.ImageId, fb)

		local shade = Instance.new("Frame")
		shade.Size = UDim2.new(1, 0, 0.52, 0)
		shade.Position = UDim2.new(0, 0, 1, 0)
		shade.AnchorPoint = Vector2.new(0, 1)
		shade.BackgroundColor3 = Color3.fromRGB(10, 10, 13)
		shade.BorderSizePixel = 0
		shade.ZIndex = 8
		shade.Parent = card
		local sGrad = Instance.new("UIGradient", shade)
		sGrad.Rotation = 90
		sGrad.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(1, 0.1),
		})

		local nameLbl = Instance.new("TextLabel")
		nameLbl.Size = UDim2.new(1, -14, 0, 22)
		nameLbl.Position = UDim2.new(0, 7, 1, -27)
		nameLbl.BackgroundTransparency = 1
		nameLbl.Font = Enum.Font.GothamBold
		nameLbl.Text = tostring(m.Title or ("Mode " .. i))
		nameLbl.TextColor3 = THEME.TextMain
		nameLbl.TextSize = 13
		nameLbl.TextXAlignment = Enum.TextXAlignment.Left
		nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
		nameLbl.ZIndex = 9
		nameLbl.Parent = card

		local setBrackets = createCornerBrackets(wrap, 12, 2)

		card.MouseEnter:Connect(function()
			if launching then return end
			tween(wrapScale, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Scale = 1.035 })
			tween(artScale, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Scale = 1.08 })
			tween(st, TweenInfo.new(0.16), { Color = THEME.Accent })
			setBrackets(true)
		end)

		card.MouseLeave:Connect(function()
			if launching then return end
			tween(wrapScale, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Scale = 1 })
			tween(artScale, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Scale = 1 })
			tween(st, TweenInfo.new(0.16), { Color = THEME.Border })
			setBrackets(false)
		end)

		card.MouseButton1Click:Connect(function()
			if launching then return end
			launching = true
			setBrackets(true)
			VectraUI:Notify(tostring(m.Title or "Mode"), "กำลังโหลด...", 1.5)

			local hide = tween(main, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { GroupTransparency = 1 })
			tween(uiScale, TweenInfo.new(0.18), { Scale = targetScale * 0.9 })
			hide.Completed:Connect(function()
				main.Visible = false
				local ok, err = pcall(function()
					runRemoteUrl(m.Url)
				end)
				if not ok then
					launching = false
					main.Visible = true
					uiScale.Scale = targetScale * 0.9
					tween(main, TweenInfo.new(0.22), { GroupTransparency = 0 })
					tween(uiScale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = targetScale })
					VectraUI:Notify("Error", tostring(err), 3)
				else
					task.delay(0.4, destroyUi)
				end
			end)
		end)
	end

	uiScale.Scale = targetScale * 0.9
	tween(main, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { GroupTransparency = 0 })
	tween(uiScale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = targetScale })
end

VectraUI:CreateCompactSelector({
	Title = "Vectra Hub",
	LogoId = "87284333971105",
	Modes = {
		{
			Title = "Saimai CMD",
			ImageId = "121109951184592",
			Url = "https://raw.githubusercontent.com/Tetekubb/saimaivectra/refs/heads/main/saimai.lua",
		},
		{
			Title = "Saimai RolePlay",
			ImageId = "118677112949343",
			Url = "https://raw.githubusercontent.com/Tetekubb/rpsm/refs/heads/main/roleplay.lua",
		},
	},
})
