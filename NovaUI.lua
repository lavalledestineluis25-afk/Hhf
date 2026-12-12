--[[
    NOVA UI  v1.0  -  mobile-first Roblox UI library (touch only)

    Elements : Button, Toggle, Slider (touch drag + type exact value), Input,
               Dropdown (single/multi/search), ColorPicker (HSV), Label,
               Paragraph, Divider, Section (collapsible)
    Extras   : floating bubble when minimized, draggable window, ripple feedback,
               44px+ touch targets, scroll-lock while dragging, 5 themes + live
               switching, UI scale control, notifications, config save/load,
               built-in settings tab

    USAGE
        local Nova = loadstring(game:HttpGet("YOUR_RAW_URL"))()
        local Win = Nova:CreateWindow({ Title = "My Hub", Subtitle = "v1.0", Theme = "Dark" })
        local Main = Win:AddTab("Main", "⚡")
        Main:AddToggle({ Title = "Auto Farm", Flag = "farm", Callback = function(v) print(v) end })
        Main:AddSlider({ Title = "Speed", Min = 16, Max = 120, Default = 16, Flag = "speed" })
        Win:AddSettingsTab()
        Win:Notify({ Title = "Loaded", Content = "Welcome!" })
]]

local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")

local TOUCH = Enum.UserInputType.Touch

local Nova = { Version = "1.0.0" }

Nova.Themes = {
	Dark = {
		Bg = Color3.fromRGB(14, 14, 18), Surface = Color3.fromRGB(24, 24, 31), Surface2 = Color3.fromRGB(36, 36, 46),
		Accent = Color3.fromRGB(124, 92, 255), Text = Color3.fromRGB(240, 240, 246), Sub = Color3.fromRGB(145, 145, 162),
		Stroke = Color3.fromRGB(50, 50, 64), Good = Color3.fromRGB(70, 210, 140), Bad = Color3.fromRGB(255, 90, 100),
	},
	Midnight = {
		Bg = Color3.fromRGB(5, 6, 12), Surface = Color3.fromRGB(12, 14, 24), Surface2 = Color3.fromRGB(22, 26, 42),
		Accent = Color3.fromRGB(70, 140, 255), Text = Color3.fromRGB(230, 236, 255), Sub = Color3.fromRGB(120, 132, 170),
		Stroke = Color3.fromRGB(32, 38, 62), Good = Color3.fromRGB(70, 210, 140), Bad = Color3.fromRGB(255, 90, 100),
	},
	Ocean = {
		Bg = Color3.fromRGB(8, 20, 26), Surface = Color3.fromRGB(14, 32, 40), Surface2 = Color3.fromRGB(22, 48, 60),
		Accent = Color3.fromRGB(40, 210, 200), Text = Color3.fromRGB(230, 250, 250), Sub = Color3.fromRGB(125, 165, 172),
		Stroke = Color3.fromRGB(30, 62, 74), Good = Color3.fromRGB(90, 230, 150), Bad = Color3.fromRGB(255, 100, 110),
	},
	Rose = {
		Bg = Color3.fromRGB(20, 11, 15), Surface = Color3.fromRGB(33, 18, 24), Surface2 = Color3.fromRGB(48, 27, 35),
		Accent = Color3.fromRGB(255, 92, 140), Text = Color3.fromRGB(255, 238, 243), Sub = Color3.fromRGB(176, 130, 144),
		Stroke = Color3.fromRGB(70, 40, 52), Good = Color3.fromRGB(90, 220, 150), Bad = Color3.fromRGB(255, 120, 120),
	},
	Light = {
		Bg = Color3.fromRGB(240, 241, 246), Surface = Color3.fromRGB(255, 255, 255), Surface2 = Color3.fromRGB(230, 232, 240),
		Accent = Color3.fromRGB(95, 70, 240), Text = Color3.fromRGB(24, 24, 32), Sub = Color3.fromRGB(110, 112, 130),
		Stroke = Color3.fromRGB(214, 216, 228), Good = Color3.fromRGB(30, 170, 100), Bad = Color3.fromRGB(220, 60, 70),
	},
}

---------------------------------------------------------------------- helpers
local DEFAULTS = {
	Frame = { BorderSizePixel = 0 },
	CanvasGroup = { BorderSizePixel = 0 },
	TextButton = { BorderSizePixel = 0, AutoButtonColor = false, Font = Enum.Font.GothamMedium, TextSize = 14, Text = "" },
	TextLabel = { BorderSizePixel = 0, BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left },
	TextBox = { BorderSizePixel = 0, Font = Enum.Font.GothamMedium, TextSize = 14, ClearTextOnFocus = false, Text = "" },
	ScrollingFrame = { BorderSizePixel = 0, BackgroundTransparency = 1, ScrollBarImageTransparency = 0.4, CanvasSize = UDim2.new() },
}

local function new(class, props, kids)
	local o = Instance.new(class)
	local d = DEFAULTS[class]
	if d then for k, v in pairs(d) do o[k] = v end end
	local parent
	for k, v in pairs(props or {}) do
		if k == "Parent" then parent = v else o[k] = v end
	end
	for _, c in ipairs(kids or {}) do c.Parent = o end
	o.Parent = parent
	return o
end

local function tween(o, props, t, style, dir)
	local tw = TweenService:Create(o, TweenInfo.new(t or 0.2, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

local function corner(r) return new("UICorner", { CornerRadius = UDim.new(0, r) }) end
local function pad(l, r, t, b)
	return new("UIPadding", { PaddingLeft = UDim.new(0, l), PaddingRight = UDim.new(0, r), PaddingTop = UDim.new(0, t), PaddingBottom = UDim.new(0, b) })
end
local function list(p) return new("UIListLayout", { Padding = UDim.new(0, p or 8), SortOrder = Enum.SortOrder.LayoutOrder }) end

local function safe(cb, ...)
	if type(cb) ~= "function" then return end
	local ok, err = pcall(cb, ...)
	if not ok then warn("[Nova] callback error: " .. tostring(err)) end
end

local function encode(v) if typeof(v) == "Color3" then return { __c = { v.R, v.G, v.B } } end return v end
local function decode(v) if type(v) == "table" and v.__c then return Color3.new(v.__c[1], v.__c[2], v.__c[3]) end return v end

---------------------------------------------------------------------- window
function Nova:CreateWindow(cfg)
	cfg = cfg or {}
	if not UIS.TouchEnabled and not cfg.AllowDesktop then
		warn("[Nova] Mobile-only library: no touch input detected. Pass AllowDesktop = true to override.")
		return nil
	end

	local Window = { Tabs = {}, Elements = {}, Nova = Nova }
	local theme, themeName = {}, cfg.Theme or "Dark"
	for k, v in pairs(Nova.Themes[themeName] or Nova.Themes.Dark) do theme[k] = v end

	local themed, hooks, conns = {}, {}, {}
	local userScale, visible = 1, true
	local function conn(c) conns[#conns + 1] = c return c end
	local function hook(fn) hooks[#hooks + 1] = fn fn(true) end

	local function bind(o, map)
		themed[#themed + 1] = { o, map }
		for p, k in pairs(map) do o[p] = theme[k] end
		return o
	end
	local function stroke(o)
		return bind(new("UIStroke", { Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = o }), { Color = "Stroke" })
	end

	-- gui root
	local gui = new("ScreenGui", {
		Name = "Nova_" .. HttpService:GenerateGUID(false):sub(1, 6), ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true, DisplayOrder = 1000,
	})
	local ok = pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
	if not ok or not gui.Parent then gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui") end

	local uiScale = new("UIScale", { Scale = 1 })

	-- generic touch drag
	local function dragArea(frame, onMove, onEnd, onBegin)
		local active = false
		frame.InputBegan:Connect(function(i)
			if i.UserInputType == TOUCH and not active then
				active = true
				if onBegin then onBegin(i.Position) end
				onMove(i.Position)
			end
		end)
		conn(UIS.InputChanged:Connect(function(i)
			if active and i.UserInputType == TOUCH then onMove(i.Position) end
		end))
		conn(UIS.InputEnded:Connect(function(i)
			if active and i.UserInputType == TOUCH then
				active = false
				if onEnd then onEnd() end
			end
		end))
	end

	-- drag a target by a handle; taps (no movement) call onTap
	local function makeDraggable(handle, target, onTap)
		local start, startPos, moved
		dragArea(handle, function(p)
			if not start then start, startPos, moved = p, target.Position, false return end
			local d = p - start
			if d.Magnitude > 8 then moved = true end
			if moved then
				target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X / uiScale.Scale, startPos.Y.Scale, startPos.Y.Offset + d.Y / uiScale.Scale)
			end
		end, function()
			if not moved and onTap then onTap() end
			start = nil
		end)
	end

	local function ripple(btn, pos)
		local s = uiScale.Scale
		local x = (pos.X - btn.AbsolutePosition.X) / s
		local y = (pos.Y - btn.AbsolutePosition.Y) / s
		local size = math.max(btn.AbsoluteSize.X, btn.AbsoluteSize.Y) / s * 2
		local r = new("Frame", {
			BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.88, AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(0, 0), ZIndex = 5, Parent = btn,
		}, { corner(999) })
		tween(r, { Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1 }, 0.5)
		task.delay(0.5, function() r:Destroy() end)
	end
	local function pressable(btn)
		btn.InputBegan:Connect(function(i) if i.UserInputType == TOUCH then ripple(btn, i.Position) end end)
	end

	-- main frame
	local main = bind(new("Frame", {
		Name = "Main", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.9, 0.86), ClipsDescendants = true, Parent = gui,
	}, { corner(14), new("UISizeConstraint", { MaxSize = Vector2.new(620, 400), MinSize = Vector2.new(280, 180) }), uiScale }), { BackgroundColor3 = "Bg" })
	stroke(main)

	-- header
	local header = bind(new("Frame", { Size = UDim2.new(1, 0, 0, 46), Parent = main }), { BackgroundColor3 = "Surface" })
	bind(new("TextLabel", {
		Text = cfg.Title or "Nova UI", Font = Enum.Font.GothamBold, TextSize = 16,
		Position = UDim2.fromOffset(14, cfg.Subtitle and 6 or 0), Size = UDim2.new(1, -100, 0, cfg.Subtitle and 20 or 46),
		TextTruncate = Enum.TextTruncate.AtEnd, Parent = header,
	}), { TextColor3 = "Text" })
	if cfg.Subtitle then
		bind(new("TextLabel", {
			Text = cfg.Subtitle, TextSize = 12, Position = UDim2.fromOffset(14, 25), Size = UDim2.new(1, -100, 0, 16), Parent = header,
		}), { TextColor3 = "Sub" })
	end

	local function headerBtn(txt, xOff)
		local b = new("TextButton", {
			Text = txt, TextSize = 20, Font = Enum.Font.GothamBold, BackgroundTransparency = 1, ClipsDescendants = true,
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, xOff, 0.5, 0), Size = UDim2.fromOffset(38, 38), Parent = header,
		}, { corner(19) })
		bind(b, { TextColor3 = "Sub" })
		pressable(b)
		return b
	end
	local closeBtn, minBtn = headerBtn("×", -6), headerBtn("–", -46)

	-- bubble (shown while minimized)
	local bubble = bind(new("TextButton", {
		Text = cfg.Icon or (cfg.Title or "N"):sub(1, 1), Font = Enum.Font.GothamBold, TextSize = 20, TextColor3 = Color3.new(1, 1, 1),
		Size = UDim2.fromOffset(52, 52), Position = UDim2.new(0, 16, 0.5, -26), Visible = false, ZIndex = 50, Parent = gui,
	}, { corner(26) }), { BackgroundColor3 = "Accent" })
	new("UIStroke", { Color = Color3.new(1, 1, 1), Transparency = 0.7, Thickness = 1.5, Parent = bubble })

	function Window:SetVisible(v)
		visible = v
		if v then
			bubble.Visible = false
			main.Visible = true
			uiScale.Scale = userScale * 0.9
			tween(uiScale, { Scale = userScale }, 0.3, Enum.EasingStyle.Back)
		else
			tween(uiScale, { Scale = userScale * 0.9 }, 0.15)
			task.delay(0.15, function()
				if not visible then main.Visible = false bubble.Visible = true end
			end)
		end
	end
	function Window:Toggle() self:SetVisible(not visible) end

	makeDraggable(header, main)
	makeDraggable(bubble, bubble, function() Window:SetVisible(true) end)
	minBtn.Activated:Connect(function() Window:SetVisible(false) end)
	closeBtn.Activated:Connect(function() Window:Destroy() end)

	-- tab bar + pages
	local tabBar = new("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 50), Size = UDim2.new(1, 0, 0, 36), ScrollingDirection = Enum.ScrollingDirection.X,
		AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollBarThickness = 0, Parent = main,
	}, { pad(10, 10, 2, 2), new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }) })
	local pages = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 90), Size = UDim2.new(1, 0, 1, -90), ClipsDescendants = true, Parent = main })

	local currentTab
	local function paintTabs()
		for _, t in ipairs(Window.Tabs) do
			local on = t == currentTab
			tween(t.Button, { BackgroundColor3 = on and theme.Accent or theme.Surface2, TextColor3 = on and Color3.new(1, 1, 1) or theme.Sub }, 0.2)
		end
	end
	hook(paintTabs)

	function Window:SelectTab(tab)
		if currentTab == tab then return end
		if currentTab then currentTab.Page.Visible = false end
		currentTab = tab
		tab.Page.Position = UDim2.fromOffset(0, 14)
		tab.Page.Visible = true
		tween(tab.Page, { Position = UDim2.fromOffset(0, 0) }, 0.25)
		paintTabs()
	end

	------------------------------------------------------------------ elements
	local function mixin(obj, holder, page)
		local order = 0
		local function nextOrder() order += 1 return order end
		local function lock(b) page.ScrollingEnabled = not b end
		local function dragLocked(frame, onMove) dragArea(frame, onMove, function() lock(false) end, function() lock(true) end) end

		local function register(el, o)
			if o.Flag then Window.Elements[o.Flag] = el end
			function el:Destroy() self.Frame:Destroy() end
			function el:SetVisible(v) self.Frame.Visible = v end
			return el
		end

		-- card: fixed height h, or auto-sized when h == nil
		local function card(class, h)
			local f = bind(new(class, {
				Size = UDim2.new(1, 0, 0, h or 0), AutomaticSize = h and Enum.AutomaticSize.None or Enum.AutomaticSize.Y,
				LayoutOrder = nextOrder(), ClipsDescendants = true, Parent = holder,
			}, { corner(10), pad(12, 12, 8, 8) }), { BackgroundColor3 = "Surface" })
			stroke(f)
			return f
		end

		local function titleLabel(parent, text, w)
			return bind(new("TextLabel", {
				Text = text or "", Size = UDim2.new(w or 1, w and 0 or 0, 0, 32), TextTruncate = Enum.TextTruncate.AtEnd, Parent = parent,
			}), { TextColor3 = "Text" })
		end

		local function textStack(parent, title, desc, rightPad)
			local s = new("Frame", { BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, -rightPad, 0, 0), Parent = parent }, {
				new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }),
			})
			local t = bind(new("TextLabel", {
				Text = title or "", Size = UDim2.new(1, 0, 0, desc and 20 or 32), TextWrapped = true, LayoutOrder = 1, Parent = s,
			}), { TextColor3 = "Text" })
			if desc then
				bind(new("TextLabel", {
					Text = desc, TextSize = 12, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true,
					TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 2, Parent = s,
				}), { TextColor3 = "Sub" })
			end
			return t
		end

		---------------------------------------------------------------- Button
		function obj:AddButton(o)
			local f = card("TextButton")
			pressable(f)
			textStack(f, o.Title, o.Description, 30)
			bind(new("TextLabel", {
				Text = "›", TextSize = 22, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Right,
				AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(24, 28), Parent = f,
			}), { TextColor3 = "Accent" })
			f.Activated:Connect(function() safe(o.Callback) end)
			local el = { Frame = f, Type = "Button" }
			return register(el, o)
		end

		---------------------------------------------------------------- Toggle
		function obj:AddToggle(o)
			local f = card("TextButton")
			pressable(f)
			textStack(f, o.Title, o.Description, 56)
			local track = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(46, 26), Parent = f }, { corner(13) })
			local knob = new("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0), Size = UDim2.fromOffset(20, 20), Parent = track }, { corner(10) })
			local el = { Frame = f, Type = "Toggle", Value = o.Default == true }
			local function paint(instant)
				local info = instant and 0 or 0.2
				tween(track, { BackgroundColor3 = el.Value and theme.Accent or theme.Surface2 }, info)
				tween(knob, { Position = el.Value and UDim2.new(1, -23, 0.5, 0) or UDim2.new(0, 3, 0.5, 0) }, info, Enum.EasingStyle.Back)
			end
			hook(paint)
			function el:Set(v, silent)
				self.Value = v and true or false
				paint()
				if not silent then safe(o.Callback, self.Value) end
			end
			function el:Get() return self.Value end
			f.Activated:Connect(function() el:Set(not el.Value) end)
			if el.Value then safe(o.Callback, true) end
			return register(el, o)
		end

		---------------------------------------------------------------- Slider
		function obj:AddSlider(o)
			local min, max, inc = o.Min or 0, o.Max or 100, o.Increment or 1
			local f = card("Frame", 66)
			titleLabel(f, o.Title, 0.6).Size = UDim2.new(0.6, 0, 0, 24)
			local box = bind(new("TextBox", {
				AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(72, 24),
				TextSize = 13, ClearTextOnFocus = true, Parent = f,
			}, { corner(6) }), { BackgroundColor3 = "Surface2", TextColor3 = "Text" })
			local hit = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 28), Size = UDim2.new(1, 0, 0, 22), Parent = f })
			local bar = bind(new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.new(1, 0, 0, 6), Parent = hit }, { corner(3) }), { BackgroundColor3 = "Surface2" })
			local fill = bind(new("Frame", { Size = UDim2.fromScale(0, 1), Parent = bar }, { corner(3) }), { BackgroundColor3 = "Accent" })
			local knob = new("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(18, 18), ZIndex = 2, Parent = bar }, { corner(9) })
			new("UIStroke", { Color = Color3.new(0, 0, 0), Transparency = 0.7, Parent = knob })

			local dec = tostring(inc):match("%.(%d+)")
			local function fmt(v) return (dec and string.format("%." .. #dec .. "f", v) or tostring(math.floor(v + 0.5))) .. (o.Suffix or "") end
			local el = { Frame = f, Type = "Slider", Value = min }
			function el:Set(v, silent)
				v = math.clamp(math.floor((v - min) / inc + 0.5) * inc + min, min, max)
				self.Value = v
				local a = (max == min) and 0 or (v - min) / (max - min)
				tween(fill, { Size = UDim2.fromScale(a, 1) }, 0.08)
				tween(knob, { Position = UDim2.fromScale(a, 0.5) }, 0.08)
				box.Text = fmt(v)
				if not silent then safe(o.Callback, v) end
			end
			function el:Get() return self.Value end
			dragLocked(hit, function(p)
				el:Set(min + math.clamp((p.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1) * (max - min))
			end)
			box.FocusLost:Connect(function()
				local n = tonumber((box.Text:gsub("[^%d%.%-]", "")))
				if n then el:Set(n) else box.Text = fmt(el.Value) end
			end)
			el:Set(o.Default or min, true)
			if o.Default then safe(o.Callback, el.Value) end
			return register(el, o)
		end

		---------------------------------------------------------------- Input
		function obj:AddInput(o)
			local f = card("Frame", 48)
			titleLabel(f, o.Title, 0.42)
			local box = bind(new("TextBox", {
				AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.new(0.55, 0, 0, 32),
				PlaceholderText = o.Placeholder or "Type here...", Text = o.Default or "", TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd, Parent = f,
			}, { corner(8), pad(10, 10, 0, 0) }), { BackgroundColor3 = "Surface2", TextColor3 = "Text", PlaceholderColor3 = "Sub" })
			local el = { Frame = f, Type = "Input", Value = box.Text }
			function el:Set(v, silent)
				self.Value = tostring(v)
				box.Text = self.Value
				if not silent then safe(o.Callback, self.Value) end
			end
			function el:Get() return self.Value end
			box.FocusLost:Connect(function()
				local t = box.Text
				if o.Numeric then
					local n = tonumber(t)
					if not n then box.Text = el.Value return end
					t = n
				end
				el.Value = t
				safe(o.Callback, t)
			end)
			return register(el, o)
		end

		---------------------------------------------------------------- Dropdown
		function obj:AddDropdown(o)
			local multi = o.Multi
			local opts = o.Options or {}
			local searchable = o.Search or #opts > 7
			local f = card("Frame", 48)
			local head = new("TextButton", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 32), Parent = f })
			titleLabel(head, o.Title, 0.45)
			local valLbl = bind(new("TextLabel", {
				AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20, 0, 0), Size = UDim2.new(0.55, -20, 1, 0),
				TextXAlignment = Enum.TextXAlignment.Right, TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd, Parent = head,
			}), { TextColor3 = "Sub" })
			local chev = bind(new("TextLabel", {
				Text = "▾", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(18, 32),
				TextXAlignment = Enum.TextXAlignment.Center, Parent = head,
			}), { TextColor3 = "Accent" })

			local search
			local searchH = searchable and 36 or 0
			if searchable then
				search = bind(new("TextBox", {
					Position = UDim2.fromOffset(0, 38), Size = UDim2.new(1, 0, 0, 30), PlaceholderText = "Search...", TextSize = 13, Parent = f,
				}, { corner(8), pad(10, 10, 0, 0) }), { BackgroundColor3 = "Surface2", TextColor3 = "Text", PlaceholderColor3 = "Sub" })
			end
			local lst = new("ScrollingFrame", {
				Position = UDim2.fromOffset(0, 38 + searchH), Size = UDim2.new(1, 0, 0, 0), ScrollBarThickness = 3,
				AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = f,
			}, { list(2) })

			local el = { Frame = f, Type = "Dropdown", Value = multi and {} or nil }
			local buttons, open = {}, false
			local function isSel(v)
				if multi then return table.find(el.Value, v) ~= nil end
				return el.Value == v
			end
			local function label()
				if multi then valLbl.Text = #el.Value > 0 and table.concat(el.Value, ", ") or "None"
				else valLbl.Text = el.Value ~= nil and tostring(el.Value) or "Select..." end
			end
			local function paint()
				for v, b in pairs(buttons) do
					local on = isSel(v)
					tween(b, { BackgroundColor3 = on and theme.Surface2 or theme.Surface }, 0.15)
					b.TextColor3 = on and theme.Accent or theme.Text
				end
			end
			local function relayout()
				if not open then return end
				local n = 0
				for _, b in pairs(buttons) do if b.Visible then n += 1 end end
				local lh = math.min(n * 36, 150)
				lst.Size = UDim2.new(1, 0, 0, lh)
				tween(f, { Size = UDim2.new(1, 0, 0, 16 + 38 + searchH + lh) }, 0.25)
			end
			local function rebuild()
				for _, b in pairs(buttons) do b:Destroy() end
				buttons = {}
				for i, v in ipairs(opts) do
					local b = new("TextButton", {
						Text = "  " .. tostring(v), TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, -4, 0, 34),
						LayoutOrder = i, ClipsDescendants = true, Parent = lst,
					}, { corner(8) })
					bind(b, { BackgroundColor3 = "Surface" })
					pressable(b)
					b.Activated:Connect(function() el:Pick(v) end)
					buttons[v] = b
				end
				paint()
				relayout()
			end
			function el:Pick(v)
				if multi then
					local i = table.find(self.Value, v)
					if i then table.remove(self.Value, i) else table.insert(self.Value, v) end
					safe(o.Callback, self.Value)
				else
					self.Value = v
					safe(o.Callback, v)
					self:Close()
				end
				label() paint()
			end
			function el:Set(v, silent)
				self.Value = multi and (type(v) == "table" and v or {}) or v
				label() paint()
				if not silent then safe(o.Callback, self.Value) end
			end
			function el:Get() return self.Value end
			function el:SetOptions(newOpts) opts = newOpts rebuild() end
			function el:Open()
				open = true
				tween(chev, { Rotation = 180 }, 0.2)
				relayout()
			end
			function el:Close()
				open = false
				tween(chev, { Rotation = 0 }, 0.2)
				tween(f, { Size = UDim2.new(1, 0, 0, 48) }, 0.25)
			end
			head.Activated:Connect(function() if open then el:Close() else el:Open() end end)
			if search then
				search:GetPropertyChangedSignal("Text"):Connect(function()
					local q = search.Text:lower()
					for v, b in pairs(buttons) do b.Visible = q == "" or tostring(v):lower():find(q, 1, true) ~= nil end
					relayout()
				end)
			end
			hook(function() paint() end)
			rebuild()
			if o.Default ~= nil then el:Set(o.Default, true) else label() end
			return register(el, o)
		end

		---------------------------------------------------------------- ColorPicker
		function obj:AddColorPicker(o)
			local f = card("Frame", 48)
			local head = new("TextButton", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 32), Parent = f })
			titleLabel(head, o.Title, 0.7)
			local sw = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(44, 22), Parent = head }, { corner(6) })
			new("UIStroke", { Color = Color3.new(1, 1, 1), Transparency = 0.7, Parent = sw })

			local sv = new("Frame", { Position = UDim2.fromOffset(0, 40), Size = UDim2.new(1, -34, 0, 110), Parent = f }, { corner(6) })
			local white = new("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.fromScale(1, 1), Parent = sv }, {
				corner(6), new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }) }),
			})
			new("Frame", { BackgroundColor3 = Color3.new(0, 0, 0), Size = UDim2.fromScale(1, 1), Parent = sv }, {
				corner(6), new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) }) }),
			})
			local svKnob = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(14, 14), ZIndex = 3, Parent = sv }, {
				corner(7), new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2 }),
			})
			local keys = {}
			for i = 0, 6 do keys[#keys + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6 == 1 and 0.999 or i / 6, 1, 1)) end
			local hue = new("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 40), Size = UDim2.new(0, 24, 0, 110), Parent = f }, {
				corner(6), new("UIGradient", { Rotation = 90, Color = ColorSequence.new(keys) }),
			})
			local hKnob = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(1, 4, 0, 8), ZIndex = 3, Parent = hue }, {
				corner(4), new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2 }),
			})

			local h, s, v = Color3.toHSV(o.Default or theme.Accent)
			local el = { Frame = f, Type = "ColorPicker" }
			local function apply(silent)
				local c = Color3.fromHSV(h, s, v)
				el.Value = c
				sw.BackgroundColor3 = c
				sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
				svKnob.Position = UDim2.fromScale(s, 1 - v)
				hKnob.Position = UDim2.fromScale(0.5, h)
				if not silent then safe(o.Callback, c) end
			end
			function el:Set(c, silent) h, s, v = Color3.toHSV(c) apply(silent) end
			function el:Get() return self.Value end
			dragLocked(sv, function(p)
				s = math.clamp((p.X - sv.AbsolutePosition.X) / sv.AbsoluteSize.X, 0, 1)
				v = 1 - math.clamp((p.Y - sv.AbsolutePosition.Y) / sv.AbsoluteSize.Y, 0, 1)
				apply()
			end)
			dragLocked(hue, function(p)
				h = math.clamp((p.Y - hue.AbsolutePosition.Y) / hue.AbsoluteSize.Y, 0, 1)
				apply()
			end)
			local open = false
			head.Activated:Connect(function()
				open = not open
				tween(f, { Size = UDim2.new(1, 0, 0, open and 166 or 48) }, 0.25)
			end)
			apply(true)
			return register(el, o)
		end

		---------------------------------------------------------------- Text elements
		function obj:AddLabel(text)
			local f = card("Frame")
			local l = bind(new("TextLabel", { Text = text, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, Parent = f }), { TextColor3 = "Sub" })
			local el = { Frame = f, Type = "Label" }
			function el:Set(t) l.Text = t end
			return register(el, {})
		end

		function obj:AddParagraph(o)
			local f = card("Frame")
			textStack(f, o.Title, o.Content or "", 0)
			return register({ Frame = f, Type = "Paragraph" }, {})
		end

		function obj:AddDivider()
			local d = bind(new("Frame", { Size = UDim2.new(1, 0, 0, 1), LayoutOrder = nextOrder(), Parent = holder }), { BackgroundColor3 = "Stroke" })
			return { Frame = d, Destroy = function() d:Destroy() end }
		end

		---------------------------------------------------------------- Section
		function obj:AddSection(title, collapsed)
			local sec = { Type = "Section" }
			local f = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nextOrder(), Parent = holder }, { list(8) })
			local head = new("TextButton", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30), LayoutOrder = 0, Parent = f })
			bind(new("TextLabel", { Text = string.upper(title or ""), Font = Enum.Font.GothamBold, TextSize = 12, Size = UDim2.new(1, -24, 1, 0), Position = UDim2.fromOffset(4, 0), Parent = head }), { TextColor3 = "Accent" })
			local arrow = bind(new("TextLabel", { Text = "▾", Size = UDim2.fromOffset(20, 30), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), TextXAlignment = Enum.TextXAlignment.Center, Parent = head }), { TextColor3 = "Sub" })
			local body = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1, Visible = not collapsed, Parent = f }, { list(8) })
			arrow.Rotation = collapsed and -90 or 0
			head.Activated:Connect(function()
				body.Visible = not body.Visible
				tween(arrow, { Rotation = body.Visible and 0 or -90 }, 0.2)
			end)
			sec.Frame = f
			mixin(sec, body, page)
			return sec
		end

		return obj
	end

	------------------------------------------------------------------ tabs
	function Window:AddTab(name, icon)
		local tab = { Type = "Tab" }
		local btn = new("TextButton", {
			Text = (icon and (icon .. " ") or "") .. name, TextSize = 13, Font = Enum.Font.GothamBold, AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 32), LayoutOrder = #Window.Tabs + 1, ClipsDescendants = true, Parent = tabBar,
		}, { corner(16), pad(14, 14, 0, 0) })
		pressable(btn)
		local page = new("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1), Visible = false, ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = pages,
		}, { pad(10, 10, 6, 14), list(8) })
		tab.Button, tab.Page = btn, page
		Window.Tabs[#Window.Tabs + 1] = tab
		btn.Activated:Connect(function() Window:SelectTab(tab) end)
		mixin(tab, page, page)
		if #Window.Tabs == 1 then Window:SelectTab(tab) end
		return tab
	end

	------------------------------------------------------------------ theme / scale
	function Window:SetTheme(nameOrTable)
		local src = type(nameOrTable) == "table" and nameOrTable or Nova.Themes[nameOrTable]
		if not src then return end
		for k, v in pairs(src) do theme[k] = v end
		for i = #themed, 1, -1 do
			local o, map = themed[i][1], themed[i][2]
			if not o:IsDescendantOf(gui) then
				table.remove(themed, i)
			else
				local props = {}
				for p, k in pairs(map) do props[p] = theme[k] end
				tween(o, props, 0.3)
			end
		end
		for _, fn in ipairs(hooks) do fn() end
	end

	function Window:SetScale(n)
		userScale = math.clamp(n, 0.7, 1.3)
		tween(uiScale, { Scale = userScale }, 0.2)
	end

	------------------------------------------------------------------ notifications
	local notifHolder = new("Frame", {
		BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 12),
		Size = UDim2.new(0.9, 0, 1, -24), ZIndex = 100, Parent = gui,
	}, { new("UIListLayout", { Padding = UDim.new(0, 8), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }),
		new("UISizeConstraint", { MaxSize = Vector2.new(340, math.huge) }) })

	function Window:Notify(o)
		local kind = o.Type or "Info"
		local color = kind == "Success" and theme.Good or kind == "Error" and theme.Bad or theme.Accent
		local dur = o.Duration or 4
		local wrap = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = notifHolder })
		local c = new("CanvasGroup", {
			BackgroundColor3 = theme.Surface, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, GroupTransparency = 1, Parent = wrap,
		}, { corner(12), new("UIScale", { Scale = 0.85 }), new("UIStroke", { Color = theme.Stroke, Thickness = 1 }) })
		new("Frame", { BackgroundColor3 = color, Size = UDim2.new(0, 4, 1, 0), Parent = c })
		local body = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = c }, {
			pad(16, 12, 10, 14), new("UIListLayout", { Padding = UDim.new(0, 2) }),
		})
		new("TextLabel", { Text = o.Title or "Notice", Font = Enum.Font.GothamBold, TextColor3 = theme.Text, Size = UDim2.new(1, 0, 0, 20), Parent = body })
		if o.Content then
			new("TextLabel", {
				Text = o.Content, TextSize = 13, TextColor3 = theme.Sub, TextWrapped = true, Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y, TextYAlignment = Enum.TextYAlignment.Top, Parent = body,
			})
		end
		local prog = new("Frame", { BackgroundColor3 = color, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 3), Parent = c })
		tween(c, { GroupTransparency = 0 }, 0.3)
		tween(c:FindFirstChildOfClass("UIScale"), { Scale = 1 }, 0.35, Enum.EasingStyle.Back)
		tween(prog, { Size = UDim2.new(0, 0, 0, 3) }, dur, Enum.EasingStyle.Linear)
		task.delay(dur, function()
			if not wrap.Parent then return end
			tween(c, { GroupTransparency = 1 }, 0.25)
			task.wait(0.28)
			wrap:Destroy()
		end)
	end

	------------------------------------------------------------------ config
	local folder = cfg.ConfigFolder or "NovaUI"
	local fsOK = typeof(writefile) == "function" and typeof(readfile) == "function" and typeof(isfile) == "function"

	function Window:SaveConfig(name)
		if not fsOK then return false, "File system unavailable" end
		local data = {}
		for flag, el in pairs(self.Elements) do
			if el.Get then data[flag] = encode(el:Get()) end
		end
		pcall(function() if makefolder and not isfolder(folder) then makefolder(folder) end end)
		local ok2, err = pcall(writefile, folder .. "/" .. name .. ".json", HttpService:JSONEncode(data))
		return ok2, err
	end

	function Window:LoadConfig(name)
		if not fsOK then return false, "File system unavailable" end
		local path = folder .. "/" .. name .. ".json"
		if not isfile(path) then return false, "Config not found" end
		local ok2, data = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
		if not ok2 then return false, "Corrupt config" end
		for flag, v in pairs(data) do
			local el = self.Elements[flag]
			if el and el.Set then pcall(el.Set, el, decode(v)) end
		end
		return true
	end

	------------------------------------------------------------------ settings tab
	function Window:AddSettingsTab()
		local t = self:AddTab("Settings", "⚙")
		local ui = t:AddSection("Interface")
		local names = {}
		for n in pairs(Nova.Themes) do names[#names + 1] = n end
		table.sort(names)
		ui:AddDropdown({ Title = "Theme", Options = names, Default = themeName, Callback = function(v) Window:SetTheme(v) end })
		ui:AddSlider({ Title = "UI Scale", Min = 0.7, Max = 1.3, Increment = 0.05, Default = 1, Callback = function(v) Window:SetScale(v) end })
		local cf = t:AddSection("Config")
		local cname = "default"
		cf:AddInput({ Title = "Name", Default = cname, Callback = function(v) cname = v end })
		cf:AddButton({ Title = "Save config", Callback = function()
			local ok2, err = Window:SaveConfig(cname)
			Window:Notify({ Title = ok2 and "Saved" or "Save failed", Content = ok2 and cname or tostring(err), Type = ok2 and "Success" or "Error" })
		end })
		cf:AddButton({ Title = "Load config", Callback = function()
			local ok2, err = Window:LoadConfig(cname)
			Window:Notify({ Title = ok2 and "Loaded" or "Load failed", Content = ok2 and cname or tostring(err), Type = ok2 and "Success" or "Error" })
		end })
		local dg = t:AddSection("Danger")
		dg:AddButton({ Title = "Unload UI", Description = "Destroys the interface", Callback = function() Window:Destroy() end })
		return t
	end

	function Window:Destroy()
		for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
		gui:Destroy()
	end

	-- intro
	uiScale.Scale = 0.8
	tween(uiScale, { Scale = 1 }, 0.4, Enum.EasingStyle.Back)

	return Window
end

return Nova
