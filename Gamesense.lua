-- Gamesense: tema (Library) para Nexorium Panel
-- Diseño del Gamesense original (700x612, barra de colores, pestañas a la izquierda, acento verde)
-- con la misma API que Facility, para usarse con buildFacilityBridge.
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer

local ANCHO, ALTO = 700, 612
local COL = 290 -- ancho de cada columna
local W = 270 -- ancho útil dentro de una sección

local function rgb(r, g, b) return Color3.fromRGB(r, g or r, b or r) end

local Theme = {
	Accent = rgb(153, 196, 39), AccentSoft = rgb(178, 210, 93), AccentDim = rgb(124, 158, 32),
	Window = rgb(20), Section = rgb(23), Group = rgb(23), Field = rgb(36), FieldHover = rgb(48),
	SectionBorder = rgb(40), Border = rgb(50), BorderSoft = rgb(32),
	TextBright = rgb(205), Text = rgb(205), TextDim = rgb(120),
	Danger = rgb(165, 165, 120),
	Font = Enum.Font.SourceSans, FontMedium = Enum.Font.SourceSansBold,
}

local F = { Theme = Theme, Open = true, NexoriumAPI = true }
local conexiones, pintores = {}, {}
local gui, main, escala, capa, avisos, abierto, arrastre, deslizando, scrollActivo, escuchando
local teclaMenu = Enum.KeyCode.RightShift

local function conectar(senal, fn)
	local c = senal:Connect(fn)
	conexiones[#conexiones + 1] = c
	return c
end

local function new(class, props, parent)
	local o = Instance.new(class)
	if o:IsA("GuiObject") then o.BorderSizePixel = 0 end
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end

-- colores que dependen del acento: se vuelven a aplicar con F:Repaint()
local function pintor(obj, fn)
	pintores[obj] = fn
	fn()
end

local function round(o, r) new("UICorner", { CornerRadius = UDim.new(0, r or 4) }, o) end

local function borde(o, c)
	return new("UIStroke", { Color = c or Theme.Border, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
end

local function box(p, x, y, w, h, c)
	return new("Frame", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = c }, p)
end

local function boton(p, x, y, w, h, c)
	return new("TextButton", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
		BackgroundColor3 = c, AutoButtonColor = false, Text = "", Font = Theme.Font,
		TextSize = 14, TextColor3 = Theme.Text }, p)
end

local function texto(p, str, x, y, w, h, lado)
	return new("TextLabel", { Text = tostring(str or ""), Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
		BackgroundTransparency = 1, TextColor3 = Theme.Text, Font = Theme.Font, TextSize = 14,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment[lado or "Left"] }, p)
end

local function linea(p, x, y, w)
	local l = box(p, x, y, w, 1, Theme.Accent)
	l.ZIndex = 3
	pintor(l, function() l.BackgroundColor3 = Theme.Accent end)
	return l
end

local function esClick(i)
	return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end

local function arrastrable(o, mover, scroll)
	o.InputBegan:Connect(function(i)
		if not esClick(i) then return end
		deslizando = mover
		scrollActivo = scroll
		if scroll then scroll.ScrollingEnabled = false end
		mover(i.Position.X, i.Position.Y)
	end)
end

local function cerrarPopup()
	if abierto then abierto:Destroy(); abierto = nil end
	if capa then capa.Visible = false end
end

local function posEn(o)
	local p = (o.AbsolutePosition - main.AbsolutePosition) / escala.Scale
	return p.X, p.Y
end

local function abrir(x, y, w, h)
	cerrarPopup()
	capa.Visible = true
	abierto = boton(main, math.max(4, math.min(x, ANCHO - w - 4)), math.max(26, math.min(y, ALTO - h - 4)), w, h, Theme.Window)
	abierto.ZIndex = 30
	borde(abierto)
	round(abierto)
	return abierto
end

local function visible(v)
	F.Open = v and true or false
	if not F.Open then cerrarPopup() end
	if main then main.Visible = F.Open end
end

function F:ToggleUI(v)
	if v == nil then v = not F.Open end
	visible(v)
end

function F:SetToggleKey(kc) teclaMenu = kc end

function F:Repaint()
	for obj, fn in pairs(pintores) do
		if obj.Parent then fn() else pintores[obj] = nil end
	end
end

function F:Destroy()
	for _, c in ipairs(conexiones) do c:Disconnect() end
	conexiones, pintores = {}, {}
	if escuchando then escuchando:Disconnect(); escuchando = nil end
	if gui then gui:Destroy() end
	gui, main, capa, avisos, abierto = nil, nil, nil, nil, nil
	F.Open = false
end

local function contenedorGui()
	if type(gethui) == "function" then
		local ok, h = pcall(gethui)
		if ok and h then return h end
	end
	local ok, core = pcall(function() return game:GetService("CoreGui") end)
	if ok and core then return core end
	return player:WaitForChild("PlayerGui")
end

local function crearGui()
	if gui then return end
	gui = new("ScreenGui", { Name = "Gamesense", ResetOnSpawn = false, DisplayOrder = 10,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, contenedorGui())
	avisos = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 12, 1, -12),
		Size = UDim2.fromOffset(280, 500), BackgroundTransparency = 1, ZIndex = 100 }, gui)
	new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Bottom }, avisos)
end

local ordenAviso = 0
function F:Notify(o)
	crearGui()
	o = type(o) == "table" and o or { Text = o }
	ordenAviso = ordenAviso + 1
	local n = new("Frame", { Size = UDim2.fromOffset(280, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Theme.Window, LayoutOrder = ordenAviso }, avisos)
	local s = borde(n)
	pintor(s, function() s.Color = Theme.Accent end)
	new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, n)
	new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8),
		PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 6) }, n)
	for i, t in ipairs({ o.Title or "Nexorium", o.Text or "" }) do
		local l = texto(n, t, 0, 0, 264, 0)
		l.AutomaticSize, l.TextWrapped, l.LayoutOrder = Enum.AutomaticSize.Y, true, i
		l.TextTruncate = Enum.TextTruncate.None
		if i == 1 then pintor(l, function() l.TextColor3 = Theme.Accent end) end
	end
	task.delay(tonumber(o.Duration) or 4, function() n:Destroy() end)
end

-- Selector de color (272x150, rueda + barra de oscuridad )
local function selector(x, y, color, alCambiar)
	local h, s, v = color:ToHSV()
	local p = abrir(x, y, 272, 150)
	texto(p, "Color", 8, 2, 200, 20)
	linea(p, 0, 23, 272)

	local rueda = new("ImageButton", { Position = UDim2.fromOffset(20, 31), Size = UDim2.fromOffset(108, 108),
		BackgroundTransparency = 1, AutoButtonColor = false, Image = "rbxassetid://6020299385" }, p)
	local punto = box(rueda, 0, 0, 8, 8, rgb(255))
	punto.AnchorPoint, punto.ZIndex = Vector2.new(0.5, 0.5), 3
	round(punto, 4)
	borde(punto, rgb(0))

	local barra = boton(p, 144, 31, 14, 108, rgb(255))
	local degradado = new("UIGradient", { Rotation = 90 }, barra)
	local marca = box(barra, -3, 0, 20, 3, Theme.Danger)
	marca.AnchorPoint = Vector2.new(0, 0.5)

	local muestra = box(p, 178, 31, 78, 62, color)
	round(muestra, 6)
	local hex = new("TextBox", { Position = UDim2.fromOffset(178, 101), Size = UDim2.fromOffset(78, 22),
		BackgroundColor3 = Theme.Field, TextColor3 = Theme.Text, Font = Theme.Font, TextSize = 14,
		ClearTextOnFocus = false }, p)
	round(hex)

	local function pintar(avisar)
		local c = Color3.fromHSV(h, s, v)
		local ang = math.pi - h * math.pi * 2
		punto.Position = UDim2.fromScale(0.5 + math.cos(ang) * s / 2, 0.5 + math.sin(ang) * s / 2)
		degradado.Color = ColorSequence.new(Color3.fromHSV(h, s, 1), rgb(0))
		marca.Position = UDim2.new(0, -3, 1 - v, 0)
		muestra.BackgroundColor3 = c
		hex.Text = string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5),
			math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
		if avisar then alCambiar(c) end
	end
	arrastrable(rueda, function(px, py)
		local radio = rueda.AbsoluteSize.X / 2
		local dx = px - (rueda.AbsolutePosition.X + radio)
		local dy = py - (rueda.AbsolutePosition.Y + radio)
		h = math.clamp((math.pi - math.atan2(dy, dx)) / (math.pi * 2), 0, 1)
		s = math.clamp(math.sqrt(dx * dx + dy * dy) / radio, 0, 1)
		pintar(true)
	end)
	arrastrable(barra, function(_, py)
		v = 1 - math.clamp((py - barra.AbsolutePosition.Y) / barra.AbsoluteSize.Y, 0, 1)
		pintar(true)
	end)
	hex.FocusLost:Connect(function()
		local r, g, b = hex.Text:gsub("#", ""):match("^(%x%x)(%x%x)(%x%x)$")
		if r then
			h, s, v = Color3.fromRGB(tonumber(r, 16), tonumber(g, 16), tonumber(b, 16)):ToHSV()
		end
		pintar(r ~= nil)
	end)
	pintar(false)
end

local function crearSeccion(columna, titulo, orden, scroll)
	local marco = new("Frame", { Size = UDim2.fromOffset(COL - 8, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Theme.Section, LayoutOrder = orden }, columna)
	borde(marco, Theme.SectionBorder)
	new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, marco)
	local cab = box(marco, 0, 0, COL - 8, 9, Theme.Section)
	cab.LayoutOrder = 1
	local t = texto(cab, " " .. tostring(titulo) .. " ", 10, -8, 0, 15)
	t.AutomaticSize, t.TextTruncate = Enum.AutomaticSize.X, Enum.TextTruncate.None
	t.Font, t.TextColor3 = Theme.FontMedium, Theme.TextBright
	t.BackgroundTransparency, t.BackgroundColor3, t.BorderSizePixel = 0, Theme.Section, 0
	local cont = new("Frame", { Size = UDim2.fromOffset(COL - 8, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Theme.Group, LayoutOrder = 2 }, marco)
	new("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, cont)
	new("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 7) }, cont)

	local S = { Frame = marco, Container = cont }
	local n = 0
	local function fila(alto)
		n = n + 1
		return new("Frame", { Size = UDim2.fromOffset(W, alto), BackgroundTransparency = 1, LayoutOrder = n }, cont)
	end
	local function avisar(o, ...)
		if o.Callback then
			local ok, err = pcall(o.Callback, ...)
			if not ok then warn("[Gamesense] " .. tostring(err)) end
		end
	end

	function S:Label(str)
		local f = fila(0)
		f.AutomaticSize = Enum.AutomaticSize.Y
		local l = texto(f, str, 0, 0, W, 0)
		l.AutomaticSize, l.TextWrapped, l.TextTruncate = Enum.AutomaticSize.Y, true, Enum.TextTruncate.None
		return { Instance = f, Set = function(_, nuevo) l.Text = tostring(nuevo) end }
	end

	function S:Button(o)
		local b = boton(fila(24), 0, 0, W, 24, Theme.Section)
		b.Text = tostring(o.Text or "")
		b.Font = Theme.FontMedium
		round(b)
		local s = borde(b)
		b.MouseEnter:Connect(function() s.Color = Theme.Accent end)
		b.MouseLeave:Connect(function() s.Color = Theme.Border end)
		b.Activated:Connect(function() avisar(o) end)
		return { Instance = b }
	end

	function S:Toggle(o)
		local valor = o.Default == true
		local f = fila(18)
		local cuadro = box(f, 1, 2, 14, 14, Theme.Window)
		round(cuadro, 3)
		borde(cuadro)
		local t = texto(f, o.Text, 23, 0, W - 23, 18)
		local zona = boton(f, 0, 0, W, 18, Theme.Window)
		zona.BackgroundTransparency = 1
		local function pintar()
			cuadro.BackgroundColor3 = valor and Theme.Accent or Theme.Window
			t.TextColor3 = valor and Theme.TextBright or Theme.TextDim
		end
		pintor(cuadro, pintar)
		local api = {}
		function api:Set(v) valor = v and true or false; pintar(); avisar(o, valor) end
		zona.Activated:Connect(function() api:Set(not valor) end)
		return api
	end

	function S:Slider(o)
		local min, max, dec = o.Min or 0, o.Max or 100, o.Decimals or 0
		local mult = 10 ^ dec
		local valor = o.Default or min
		local f = fila(30)
		texto(f, o.Text, 0, 0, W - 70, 17)
		local num = texto(f, "", W - 70, 0, 70, 17, "Right")
		num.TextColor3 = Theme.TextDim
		local riel = boton(f, 0, 20, W, 9, Theme.Window)
		round(riel, 3)
		borde(riel)
		local lleno = box(riel, 0, 0, 0, 9, Theme.Accent)
		round(lleno, 3)
		pintor(lleno, function() lleno.BackgroundColor3 = Theme.Accent end)
		local function pintar()
			local a = max > min and math.clamp((valor - min) / (max - min), 0, 1) or 0
			lleno.Size = UDim2.fromScale(a, 1)
			num.Text = string.format("%." .. dec .. "f", valor) .. tostring(o.Suffix or "")
		end
		local api = {}
		function api:Set(v)
			valor = math.clamp(math.floor(v * mult + 0.5) / mult, min, max)
			pintar()
			avisar(o, valor)
		end
		arrastrable(riel, function(x)
			local a = math.clamp((x - riel.AbsolutePosition.X) / riel.AbsoluteSize.X, 0, 1)
			local v = math.floor((min + a * (max - min)) * mult + 0.5) / mult
			if v ~= valor then api:Set(v) end
		end, scroll)
		pintar()
		return api
	end

	function S:Dropdown(o)
		local multi = o.Multi == true
		local opciones = o.Options or {}
		local valor
		if multi then
			valor = {}
			for _, x in ipairs(o.Default or {}) do valor[x] = true end
		else
			valor = o.Default
		end
		local f = fila(42)
		texto(f, o.Text, 0, 0, W, 17)
		local b = boton(f, 0, 19, W, 23, Theme.Field)
		round(b)
		borde(b)
		local muestra = texto(b, "", 7, 0, W - 30, 23)
		texto(b, "+", W - 20, 0, 13, 23, "Right")
		local function actual()
			if not multi then return valor end
			local l = {}
			for _, x in ipairs(opciones) do if valor[x] then l[#l + 1] = x end end
			return l
		end
		local function pintar()
			local t = multi and table.concat(actual(), ", ") or tostring(valor or "")
			muestra.Text = t ~= "" and t or "None"
		end
		local api = {}
		function api:Get() return actual() end
		function api:Set(v, silencio)
			if multi then
				valor = {}
				for _, x in ipairs(v or {}) do valor[x] = true end
			else
				valor = v
			end
			pintar()
			if not silencio then avisar(o, actual()) end
		end
		function api:SetOptions(l)
			opciones = l or {}
			if not multi and not table.find(opciones, valor) then valor = opciones[1] end
			cerrarPopup()
			pintar()
		end
		b.Activated:Connect(function()
			if #opciones == 0 then return end
			local px, py = posEn(b)
			local alto = math.min(#opciones, 7) * 23 + 6
			if py + 25 + alto > ALTO then py = py - alto - 27 end
			local p = abrir(px, py + 25, W, alto)
			local lista = new("ScrollingFrame", { Position = UDim2.fromOffset(3, 3), Size = UDim2.fromOffset(W - 6, alto - 6),
				BackgroundTransparency = 1, CanvasSize = UDim2.fromOffset(0, #opciones * 23),
				ScrollBarThickness = 5, ScrollBarImageColor3 = Theme.Border }, p)
			for i, op in ipairs(opciones) do
				local marcado
				if multi then marcado = valor[op] else marcado = valor == op end
				local item = boton(lista, 0, (i - 1) * 23, W - 12, 22, marcado and Theme.FieldHover or Theme.Field)
				round(item)
				texto(item, op, 7, 0, W - 26, 22)
				item.Activated:Connect(function()
					if multi then
						valor[op] = not valor[op] or nil
						item.BackgroundColor3 = valor[op] and Theme.FieldHover or Theme.Field
						pintar()
						avisar(o, actual())
					else
						cerrarPopup()
						api:Set(op)
					end
				end)
			end
		end)
		pintar()
		return api
	end

	function S:Input(o)
		local f = fila(42)
		texto(f, o.Text, 0, 0, W, 17)
		local t = new("TextBox", { Position = UDim2.fromOffset(0, 19), Size = UDim2.fromOffset(W, 23),
			BackgroundColor3 = Theme.Window, Text = o.Default or "", PlaceholderText = o.Placeholder or "",
			PlaceholderColor3 = Theme.TextDim, TextColor3 = Theme.TextBright, Font = Theme.Font, TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, ClipsDescendants = true }, f)
		round(t)
		borde(t)
		new("UIPadding", { PaddingLeft = UDim.new(0, 7) }, t)
		t.FocusLost:Connect(function(enter) avisar(o, t.Text, enter) end)
		local api = { Box = t }
		function api:Get() return t.Text end
		function api:Set(v) t.Text = tostring(v); avisar(o, t.Text) end
		return api
	end

	function S:ColorPicker(o)
		local valor = o.Default or Color3.new(1, 1, 1)
		local f = fila(20)
		texto(f, o.Text, 0, 0, W - 36, 20)
		local m = boton(f, W - 30, 2, 28, 16, valor)
		round(m)
		borde(m)
		local api = {}
		function api:Set(c) valor = c; m.BackgroundColor3 = c; avisar(o, c) end
		m.Activated:Connect(function()
			local px, py = posEn(m)
			selector(px - 245, py + 20, valor, function(c) api:Set(c) end)
		end)
		return api
	end

	function S:Keybind(o)
		local valor = o.Default
		local f = fila(20)
		texto(f, o.Text, 0, 0, W - 86, 20)
		local b = boton(f, W - 80, 2, 78, 16, Theme.Window)
		b.TextSize = 12
		round(b, 3)
		borde(b)
		local function pintar()
			b.Text = valor and valor:gsub("Left", "L"):gsub("Right", "R") or ". . ."
		end
		local api = {}
		function api:Set(k)
			valor = (k ~= "" and k ~= "None") and k or nil
			pintar()
			if o.OnChanged then o.OnChanged(valor) end
		end
		b.Activated:Connect(function()
			if escuchando then return end
			b.Text = "..."
			escuchando = UIS.InputBegan:Connect(function(i)
				if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
				escuchando:Disconnect()
				-- se libera un instante después para que la misma pulsación no abra/cierre el menú
				task.defer(function() escuchando = nil end)
				if i.KeyCode == Enum.KeyCode.Escape then pintar()
				elseif i.KeyCode == Enum.KeyCode.Backspace then api:Set(nil)
				else api:Set(i.KeyCode.Name) end
			end)
		end)
		pintar()
		return api
	end

	return S
end

-- Ventana principal (Width/Height se ignoran: Gamesense usa su tamaño, reducido si la pantalla es pequeña)
function F:Window(o)
	o = o or {}
	crearGui()

	main = box(gui, 0, 0, ANCHO, ALTO, rgb(60))
	main.AnchorPoint = Vector2.new(0.5, 0.5)
	main.Position = UDim2.fromScale(0.5, 0.5)
	main.Active = true
	borde(main, rgb(0))

	escala = new("UIScale", {}, main)
	local function ajustar()
		local v = gui.AbsoluteSize
		if v.X > 0 then escala.Scale = math.min(1, v.X / (ANCHO + 10), v.Y / (ALTO + 10)) end
	end
	conectar(gui:GetPropertyChangedSignal("AbsoluteSize"), ajustar)
	ajustar()

	-- marcos: 1 px gris, 3 px oscuro, 1 px gris y fondo con trama
	box(main, 1, 1, ANCHO - 2, ALTO - 2, rgb(40))
	box(main, 4, 4, ANCHO - 8, ALTO - 8, rgb(60))
	local interior = box(main, 5, 5, ANCHO - 10, ALTO - 10, Theme.Window)
	new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = "rbxassetid://8547666218",
		ImageColor3 = rgb(12), ScaleType = Enum.ScaleType.Tile, TileSize = UDim2.fromOffset(8, 8) }, interior)
	new("ImageLabel", { Position = UDim2.fromOffset(6, 6), Size = UDim2.fromOffset(ANCHO - 12, 2),
		BackgroundTransparency = 1, Image = "rbxassetid://8508019876", ZIndex = 4 }, main)

	local lateral = box(main, 5, 9, 90, ALTO - 14, rgb(12))
	box(lateral, 89, 0, 1, ALTO - 14, rgb(40))
	local arriba = box(main, 95, 9, ANCHO - 100, 12, Theme.Window)
	arriba.BackgroundTransparency = 1
	for _, barra in ipairs({ lateral, arriba }) do
		barra.Active = true
		barra.InputBegan:Connect(function(i)
			if esClick(i) then arrastre = { inicio = i.Position, pos = main.Position } end
		end)
	end
	local pestanasBarra = box(lateral, 0, 8, 89, ALTO - 30, rgb(12))
	pestanasBarra.BackgroundTransparency = 1
	new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }, pestanasBarra)

	conectar(UIS.InputChanged, function(i)
		if i.UserInputType ~= Enum.UserInputType.MouseMovement and i.UserInputType ~= Enum.UserInputType.Touch then return end
		if arrastre then
			local d = i.Position - arrastre.inicio
			main.Position = arrastre.pos + UDim2.fromOffset(d.X, d.Y)
		elseif deslizando then
			deslizando(i.Position.X, i.Position.Y)
		end
	end)
	conectar(UIS.InputEnded, function(i)
		if not esClick(i) then return end
		arrastre, deslizando = nil, nil
		if scrollActivo then scrollActivo.ScrollingEnabled = true; scrollActivo = nil end
	end)
	conectar(UIS.InputBegan, function(i, gp)
		if not gp and not escuchando and i.KeyCode == teclaMenu then visible(not F.Open) end
	end)

	capa = boton(main, 0, 25, ANCHO, ALTO - 25, Theme.Window)
	capa.BackgroundTransparency, capa.ZIndex, capa.Visible = 1, 20, false
	capa.Activated:Connect(cerrarPopup)

	local win = { Gui = gui }
	local pestanas, actual = {}, 1
	local function pintarPestanas()
		for k, t in ipairs(pestanas) do
			local si = k == actual
			t.boton.TextColor3 = si and Theme.TextBright or Theme.TextDim
			t.boton.BackgroundTransparency = si and 0 or 1
			t.pagina.Visible = si
		end
	end

	function win:Tab(nombre)
		local k = #pestanas + 1
		local b = boton(pestanasBarra, 0, 0, 89, 46, Theme.Window)
		b.BackgroundTransparency, b.LayoutOrder = 1, k
		b.Text, b.Font, b.TextSize = tostring(nombre), Theme.FontMedium, 15
		local pagina = new("ScrollingFrame", { Position = UDim2.fromOffset(96, 14), Size = UDim2.fromOffset(ANCHO - 103, ALTO - 22),
			BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.fromOffset(0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y,
			ScrollBarThickness = 5, ScrollBarImageColor3 = Theme.Border }, main)
		local columnas = {}
		for c = 1, 2 do
			local col = new("Frame", { Position = UDim2.fromOffset(8 + (c - 1) * 294, 0),
				Size = UDim2.fromOffset(COL - 6, 0), AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1 }, pagina)
			new("UIListLayout", { Padding = UDim.new(0, 14), SortOrder = Enum.SortOrder.LayoutOrder }, col)
			new("UIPadding", { PaddingTop = UDim.new(0, 9), PaddingLeft = UDim.new(0, 1), PaddingBottom = UDim.new(0, 8) }, col)
			columnas[c] = col
		end
		pagina:GetPropertyChangedSignal("CanvasPosition"):Connect(cerrarPopup)
		pestanas[k] = { boton = b, pagina = pagina }
		b.Activated:Connect(function() cerrarPopup(); actual = k; pintarPestanas() end)
		pintarPestanas()

		local tab, orden = {}, 0
		function tab:Section(titulo, col)
			orden = orden + 1
			return crearSeccion(columnas[col] or columnas[1], titulo, orden, pagina)
		end
		return tab
	end

	return win
end

return F
