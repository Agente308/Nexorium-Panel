-- Heaven-Hook: tema (Library) para Nexorium Panel
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer

local TITULO = "Heaven-Hook"
local ANCHO, ALTO = 1426, 933

local function gris(v) return Color3.fromRGB(v, v, v) end

local Theme = {
	Accent = gris(235), AccentSoft = gris(245), AccentDim = gris(148),
	Window = gris(7), Section = gris(10), Group = gris(20), Field = gris(30), FieldHover = gris(48),
	SectionBorder = gris(30), Border = gris(35), BorderSoft = gris(28),
	TextBright = gris(235), Text = gris(215), TextDim = gris(170),
	Danger = Color3.fromRGB(202, 51, 51),
	Font = Enum.Font.SourceSans, FontMedium = Enum.Font.SourceSans,
}

local F = { Theme = Theme, Open = true }
local conexiones, pintores = {}, {}
local gui, fondo, main, escala, capa, avisos, abierto, arrastre, deslizando, scrollActivo, escuchando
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

-- aplica colores que dependen del acento; se vuelven a aplicar con F:Repaint()
local function pintor(obj, fn)
	pintores[obj] = fn
	fn()
end

local function round(o, r) new("UICorner", {CornerRadius = UDim.new(0, r or 4)}, o) end

local function box(p, x, y, w, h, c)
	return new("Frame", {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = gris(c)}, p)
end

local function boton(p, x, y, w, h, c)
	return new("TextButton", {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
		BackgroundColor3 = gris(c), AutoButtonColor = false, Text = "", Font = Theme.Font,
		TextSize = 18, TextColor3 = gris(225)}, p)
end

local function texto(p, str, x, y, w, h, izq)
	return new("TextLabel", {Text = tostring(str or ""), Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
		BackgroundTransparency = 1, TextColor3 = gris(215), Font = Theme.Font, TextSize = 18,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = izq and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center}, p)
end

local function trazo(p, cx, cy, largo, grosor, angulo)
	local f = box(p, cx, cy, largo, grosor, 235)
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Rotation = angulo
	return f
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

local function abrir(x, y, w, h, c)
	cerrarPopup()
	capa.Visible = true
	abierto = boton(main, math.min(x, ANCHO - w - 4), math.max(28, math.min(y, ALTO - h - 4)), w, h, c)
	abierto.ZIndex = 30
	new("UIStroke", {Color = gris(35), ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, abierto)
	round(abierto)
	return abierto
end

local function visible(v)
	F.Open = v and true or false
	if not F.Open then cerrarPopup() end
	if main then main.Visible = F.Open end
	if fondo then fondo.Enabled = F.Open end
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
	if fondo then fondo:Destroy() end
	gui, fondo, main, capa, avisos, abierto = nil, nil, nil, nil, nil, nil
	F.Open = false
end

local function contenedorGui()
	if type(gethui) == "function" then
		local ok, h = pcall(gethui)
		if ok and h then return h end
	end
	return player:WaitForChild("PlayerGui")
end

local function crearGui()
	if gui then return end
	gui = new("ScreenGui", {Name = TITULO, ResetOnSpawn = false, DisplayOrder = 10,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling}, contenedorGui())
	avisos = new("Frame", {AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -12, 1, -12),
		Size = UDim2.fromOffset(320, 500), BackgroundTransparency = 1, ZIndex = 100}, gui)
	new("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Bottom}, avisos)
end

local ordenAviso = 0
function F:Notify(o)
	crearGui()
	o = type(o) == "table" and o or {Text = o}
	ordenAviso = ordenAviso + 1
	local n = new("Frame", {Size = UDim2.fromOffset(320, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = gris(12), LayoutOrder = ordenAviso}, avisos)
	round(n)
	new("UIStroke", {Color = gris(35)}, n)
	new("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder}, n)
	new("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
		PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 8)}, n)
	for i, t in ipairs({o.Title or TITULO, o.Text or ""}) do
		local l = texto(n, t, 0, 0, 300, 0, true)
		l.AutomaticSize, l.TextWrapped, l.LayoutOrder = Enum.AutomaticSize.Y, true, i
		l.TextTruncate = Enum.TextTruncate.None
		if i == 1 then pintor(l, function() l.TextColor3 = Theme.Accent end) end
	end
	task.delay(tonumber(o.Duration) or 4, function() n:Destroy() end)
end

-- Selector de color (mismo diseño que el menú original)
local function selector(x, y, color, alCambiar)
	local h, s, v = color:ToHSV()
	local oh, os_, ov = h, s, v
	local p = abrir(x, y, 447, 428, 12)

	local sv = boton(p, 11, 13, 299, 299, 255)
	local function velo(c, transparencia, rot)
		new("UIGradient", {Transparency = transparencia, Rotation = rot}, box(sv, 0, 0, 299, 299, c))
	end
	velo(255, NumberSequence.new(0, 1), 0)
	velo(0, NumberSequence.new(1, 0), 90)
	local punto = box(sv, 0, 0, 14, 14, 255)
	punto.AnchorPoint, punto.ZIndex = Vector2.new(0.5, 0.5), 3
	round(punto, 7)
	new("UIStroke", {Color = gris(255), Thickness = 2}, punto)

	local barra = boton(p, 317, 13, 29, 299, 255)
	local claves = {}
	for i = 0, 6 do claves[i + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1)) end
	new("UIGradient", {Color = ColorSequence.new(claves), Rotation = 90}, barra)
	local izq = texto(p, "▶", 310, 0, 12, 14)
	local der = texto(p, "◀", 341, 0, 12, 14)

	texto(p, "Current", 353, 16, 82, 20, true)
	local actual = box(p, 353, 39, 82, 54, 255)
	round(actual, 10)
	texto(p, "Original", 353, 104, 82, 20, true)
	local original = boton(p, 353, 127, 82, 54, 255)
	original.BackgroundColor3 = color
	round(original, 10)

	local campos = {}
	for i = 0, 5 do
		local f = box(p, 11 + (i % 3) * 114, 319 + math.floor(i / 3) * 35, 107, 28, 30)
		round(f, 12)
		campos[i + 1] = texto(f, "", 0, 0, 107, 28)
	end
	local hex = new("TextBox", {Position = UDim2.fromOffset(11, 389), Size = UDim2.fromOffset(335, 28),
		BackgroundColor3 = gris(30), TextColor3 = gris(215), Font = Theme.Font, TextSize = 18,
		TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false}, p)
	round(hex, 12)
	new("UIPadding", {PaddingLeft = UDim.new(0, 9)}, hex)

	local function pintar(avisar)
		local c = Color3.fromHSV(h, s, v)
		local r, g, b = math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5)
		sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
		punto.Position = UDim2.fromScale(s, 1 - v)
		punto.BackgroundColor3, actual.BackgroundColor3 = c, c
		izq.Position = UDim2.fromOffset(308, 6 + h * 299)
		der.Position = UDim2.fromOffset(343, 6 + h * 299)
		for i, t in ipairs({"R: " .. r, "G: " .. g, "B: " .. b, "H: " .. math.floor(h * 255 + 0.5),
			"S: " .. math.floor(s * 255 + 0.5), "V: " .. math.floor(v * 255 + 0.5)}) do
			campos[i].Text = t
		end
		hex.Text = string.format("#%02X%02X%02X", r, g, b)
		if avisar then alCambiar(c) end
	end
	arrastrable(sv, function(px, py)
		s = math.clamp((px - sv.AbsolutePosition.X) / sv.AbsoluteSize.X, 0, 1)
		v = 1 - math.clamp((py - sv.AbsolutePosition.Y) / sv.AbsoluteSize.Y, 0, 1)
		pintar(true)
	end)
	arrastrable(barra, function(_, py)
		h = math.clamp((py - barra.AbsolutePosition.Y) / barra.AbsoluteSize.Y, 0, 1)
		pintar(true)
	end)
	original.Activated:Connect(function() h, s, v = oh, os_, ov; pintar(true) end)
	hex.FocusLost:Connect(function()
		local r, g, b = hex.Text:gsub("#", ""):match("^(%x%x)(%x%x)(%x%x)$")
		if r then
			h, s, v = Color3.fromRGB(tonumber(r, 16), tonumber(g, 16), tonumber(b, 16)):ToHSV()
		end
		pintar(r ~= nil)
	end)
	pintar(false)
end

-- Controles de una sección
local W = 532 -- ancho útil de cada columna

local function crearSeccion(columna, titulo, orden)
	local marco = new("Frame", {Size = UDim2.fromOffset(W + 12, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1, LayoutOrder = orden}, columna)
	new("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, marco)
	local cab = boton(marco, 0, 0, W + 12, 28, 50)
	cab.LayoutOrder = 1
	round(cab)
	local flecha = texto(cab, "▼", 8, 0, 24, 28)
	texto(cab, titulo, 40, 0, W - 40, 28, true)
	local cont = new("Frame", {Size = UDim2.fromOffset(W + 12, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1, LayoutOrder = 2}, marco)
	new("UIListLayout", {Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder}, cont)
	new("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingBottom = UDim.new(0, 6)}, cont)
	cab.Activated:Connect(function()
		cont.Visible = not cont.Visible
		flecha.Text = cont.Visible and "▼" or "▶"
	end)

	local S = { Frame = marco, Container = cont }
	local n = 0
	local function fila(alto)
		n = n + 1
		return new("Frame", {Size = UDim2.fromOffset(W, alto), BackgroundTransparency = 1, LayoutOrder = n}, cont)
	end
	local function avisar(o, ...)
		if o.Callback then
			local ok, err = pcall(o.Callback, ...)
			if not ok then warn("[Heaven-Hook] " .. tostring(err)) end
		end
	end

	function S:Label(str)
		local f = fila(0)
		f.AutomaticSize = Enum.AutomaticSize.Y
		local l = texto(f, str, 0, 0, W, 0, true)
		l.AutomaticSize, l.TextWrapped, l.TextTruncate = Enum.AutomaticSize.Y, true, Enum.TextTruncate.None
		return { Instance = f, Set = function(_, t) l.Text = tostring(t) end }
	end

	function S:Button(o)
		local b = boton(fila(30), 0, 0, W, 30, 30)
		b.Text = tostring(o.Text or "")
		round(b)
		b.Activated:Connect(function() avisar(o) end)
		return { Instance = b }
	end

	function S:Toggle(o)
		local valor = o.Default == true
		local f = fila(28)
		local b = boton(f, 0, 0, 28, 28, 30)
		round(b)
		local a, c = trazo(b, 9, 17, 9, 3, 45), trazo(b, 17, 14, 17, 3, -50)
		pintor(a, function() a.BackgroundColor3 = Theme.Accent end)
		pintor(c, function() c.BackgroundColor3 = Theme.Accent end)
		texto(f, o.Text, 36, 0, W - 36, 28, true)
		local zona = boton(f, 36, 0, W - 36, 28, 0)
		zona.BackgroundTransparency = 1
		local function pintar() a.Visible, c.Visible = valor, valor end
		local api = {}
		function api:Set(v) valor = v and true or false; pintar(); avisar(o, valor) end
		b.Activated:Connect(function() api:Set(not valor) end)
		zona.Activated:Connect(function() api:Set(not valor) end)
		pintar()
		return api
	end

	function S:Slider(o)
		local min, max, dec = o.Min or 0, o.Max or 100, o.Decimals or 0
		local mult = 10 ^ dec
		local valor = o.Default or min
		local f = fila(50)
		texto(f, o.Text, 0, 0, W, 20, true)
		local riel = boton(f, 0, 22, W, 28, 30)
		round(riel)
		local pomo = box(riel, 0, 2, 16, 24, 255)
		round(pomo)
		pintor(pomo, function() pomo.BackgroundColor3 = Theme.Accent end)
		local num = texto(riel, "", 0, 0, W, 28)
		num.ZIndex, num.TextStrokeTransparency = 2, 0.4
		local function pintar()
			local a = max > min and math.clamp((valor - min) / (max - min), 0, 1) or 0
			pomo.Position = UDim2.new(a, -16 * a, 0, 2)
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
		end, columna)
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
		local f = fila(50)
		texto(f, o.Text, 0, 0, W, 20, true)
		local b = boton(f, 0, 22, W, 28, 30)
		round(b)
		local muestra = texto(b, "", 9, 0, W - 40, 28, true)
		texto(b, "▼", W - 26, 0, 24, 28)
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
			local alto = math.min(#opciones, 8) * 25 + 10
			local p = abrir(px, py + 29, W, alto, 10)
			local lista = new("ScrollingFrame", {Position = UDim2.fromOffset(0, 5), Size = UDim2.fromOffset(W - 3, alto - 10),
				BackgroundTransparency = 1, CanvasSize = UDim2.fromOffset(0, #opciones * 25),
				ScrollBarThickness = 8, ScrollBarImageColor3 = gris(90)}, p)
			for i, op in ipairs(opciones) do
				local marcado
				if multi then marcado = valor[op] else marcado = valor == op end
				local item = boton(lista, 8, (i - 1) * 25, W - 28, 25, marcado and 38 or 10)
				texto(item, op, 8, 0, W - 50, 25, true)
				item.Activated:Connect(function()
					if multi then
						valor[op] = not valor[op] or nil
						item.BackgroundColor3 = gris(valor[op] and 38 or 10)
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
		local f = fila(50)
		texto(f, o.Text, 0, 0, W, 20, true)
		local t = new("TextBox", {Position = UDim2.fromOffset(0, 22), Size = UDim2.fromOffset(W, 28),
			BackgroundColor3 = gris(30), Text = o.Default or "", PlaceholderText = o.Placeholder or "",
			PlaceholderColor3 = gris(110), TextColor3 = gris(215), Font = Theme.Font, TextSize = 18,
			TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, ClipsDescendants = true}, f)
		round(t)
		new("UIPadding", {PaddingLeft = UDim.new(0, 9)}, t)
		t.FocusLost:Connect(function(enter) avisar(o, t.Text, enter) end)
		local api = { Box = t }
		function api:Get() return t.Text end
		function api:Set(v) t.Text = tostring(v); avisar(o, t.Text) end
		return api
	end

	function S:ColorPicker(o)
		local valor = o.Default or Color3.new(1, 1, 1)
		local f = fila(28)
		local m = boton(f, 0, 0, 28, 28, 255)
		m.BackgroundColor3 = valor
		round(m)
		texto(f, o.Text, 36, 0, W - 36, 28, true)
		local api = {}
		function api:Set(c) valor = c; m.BackgroundColor3 = c; avisar(o, c) end
		m.Activated:Connect(function()
			local px, py = posEn(m)
			selector(px + 35, py - 200, valor, function(c) api:Set(c) end)
		end)
		return api
	end

	function S:Keybind(o)
		local valor = o.Default
		local f = fila(28)
		local b = boton(f, 0, 0, 100, 28, 30)
		round(b)
		texto(f, o.Text, 108, 0, W - 108, 28, true)
		local function pintar()
			b.Text = valor and valor:gsub("Left", "L"):gsub("Right", "R"):upper() or "NONE"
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

-- Fondo de puntos enlazados
local function crearRed()
	fondo = new("ScreenGui", {Name = TITULO .. "_Red", ResetOnSpawn = false, IgnoreGuiInset = true,
		DisplayOrder = 9, ZIndexBehavior = Enum.ZIndexBehavior.Sibling}, gui.Parent)
	local lienzo = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = gris(0),
		BackgroundTransparency = 0.5}, fondo)
	local vista = workspace.CurrentCamera.ViewportSize
	local nodos, lineas, usadas = {}, {}, 0
	for i = 1, 80 do
		local punto = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(5, 5),
			BackgroundColor3 = gris(255), BackgroundTransparency = 0.2, ZIndex = 3}, lienzo)
		round(punto, 3)
		local ang = math.random() * math.pi * 2
		nodos[i] = {
			pos = Vector2.new(math.random() * vista.X, math.random() * vista.Y),
			vel = Vector2.new(math.cos(ang), math.sin(ang)) * 30 * (0.4 + math.random() * 0.6),
			punto = punto,
		}
	end
	local function enlazar(a, b, limite)
		local d = b - a
		local largo = d.Magnitude
		if largo >= limite then return end
		usadas = usadas + 1
		local l = lineas[usadas]
		if not l then
			l = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = gris(200), ZIndex = 2}, lienzo)
			lineas[usadas] = l
		end
		l.Position = UDim2.fromOffset((a.X + b.X) / 2, (a.Y + b.Y) / 2)
		l.Size = UDim2.fromOffset(largo, 1)
		l.Rotation = math.deg(math.atan2(d.Y, d.X))
		l.BackgroundTransparency = 0.25 + 0.75 * (largo / limite)
		l.Visible = true
	end
	conectar(RunService.RenderStepped, function(dt)
		if not fondo or not fondo.Enabled then return end
		local tam = lienzo.AbsoluteSize
		local cursor = UIS:GetMouseLocation()
		usadas = 0
		for _, n in ipairs(nodos) do
			local p, v = n.pos + n.vel * dt, n.vel
			if p.X < 0 or p.X > tam.X then v = Vector2.new(-v.X, v.Y) end
			if p.Y < 0 or p.Y > tam.Y then v = Vector2.new(v.X, -v.Y) end
			n.vel = v
			n.pos = Vector2.new(math.clamp(p.X, 0, tam.X), math.clamp(p.Y, 0, tam.Y))
			n.punto.Position = UDim2.fromOffset(n.pos.X, n.pos.Y)
		end
		for i = 1, #nodos do
			local a = nodos[i].pos
			for j = i + 1, #nodos do enlazar(a, nodos[j].pos, 170) end
			enlazar(cursor, a, 220)
		end
		for i = usadas + 1, #lineas do lineas[i].Visible = false end
	end)
end

-- Ventana principal (Width/Height se ignoran: el diseño usa su tamaño propio, escalado a la pantalla)
function F:Window()
	crearGui()
	crearRed()

	main = box(gui, 0, 0, ANCHO, ALTO, 7)
	main.AnchorPoint = Vector2.new(0.5, 0.5)
	main.Position = UDim2.fromScale(0.5, 0.5)
	main.BackgroundTransparency = 0.06

	escala = new("UIScale", {}, main)
	local function ajustar()
		local v = gui.AbsoluteSize
		if v.X > 0 then escala.Scale = math.min(1, v.X / (ANCHO + 10), v.Y / (ALTO + 10)) end
	end
	conectar(gui:GetPropertyChangedSignal("AbsoluteSize"), ajustar)
	ajustar()

	local bar = box(main, 0, 0, ANCHO, 24, 20)
	bar.Active = true
	texto(bar, TITULO, 10, 0, 300, 22, true)
	local cerrar = boton(bar, ANCHO - 30, 0, 24, 22, 20)
	trazo(cerrar, 12, 11, 17, 1, 45)
	trazo(cerrar, 12, 11, 17, 1, -45)
	cerrar.Activated:Connect(function() visible(false) end)

	bar.InputBegan:Connect(function(i)
		if esClick(i) then arrastre = {inicio = i.Position, pos = main.Position} end
	end)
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

	for _, d in ipairs({{12, 221}, {244, 1170}}) do
		local p = box(main, d[1], 24, d[2], 897, 7)
		p.BackgroundTransparency = 1
		new("UIStroke", {Color = gris(30)}, p)
	end
	texto(main, TITULO, 23, 895, 205, 20)

	capa = boton(main, 0, 24, ANCHO, ALTO - 24, 0)
	capa.BackgroundTransparency, capa.ZIndex, capa.Visible = 1, 20, false
	capa.Activated:Connect(cerrarPopup)

	local win = { Gui = gui }
	local pestanas, actual = {}, 1
	local function pintarPestanas()
		for k, t in ipairs(pestanas) do
			local si = k == actual
			t.boton.BackgroundColor3 = gris(si and 48 or 20)
			t.boton.TextColor3 = gris(si and 235 or 170)
			t.marca.Visible, t.pagina.Visible = si, si
		end
	end

	function win:Tab(nombre)
		local k = #pestanas + 1
		local b = boton(main, 23, 37 + (k - 1) * 55, 199, 43, 20)
		b.Text = tostring(nombre)
		round(b)
		local marca = box(b, 0, 0, 3, 43, 235)
		pintor(marca, function() marca.BackgroundColor3 = Theme.Accent end)
		local pagina = box(main, 244, 24, 1170, 897, 7)
		pagina.BackgroundTransparency = 1
		local columnas = {}
		for c = 1, 2 do
			local col = new("ScrollingFrame", {Position = UDim2.fromOffset(12 + (c - 1) * 578, 12),
				Size = UDim2.fromOffset(566, 873), BackgroundTransparency = 1, CanvasSize = UDim2.fromOffset(0, 0),
				AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y,
				ScrollBarThickness = 6, ScrollBarImageColor3 = gris(90)}, pagina)
			new("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}, col)
			col:GetPropertyChangedSignal("CanvasPosition"):Connect(cerrarPopup)
			columnas[c] = col
		end
		pestanas[k] = {boton = b, marca = marca, pagina = pagina}
		b.Activated:Connect(function() cerrarPopup(); actual = k; pintarPestanas() end)
		pintarPestanas()

		local tab, orden = {}, 0
		function tab:Section(titulo, col)
			orden = orden + 1
			return crearSeccion(columnas[col] or columnas[1], titulo, orden)
		end
		return tab
	end

	return win
end

return F
