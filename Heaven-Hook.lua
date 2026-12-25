local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer

local TITULO = "Heaven-Hook"
local ANCHO, ALTO = 1426, 933

local function gris(v) return Color3.fromRGB(v, v, v) end

local function new(class, props, parent)
	local o = Instance.new(class)
	if o:IsA("GuiObject") then o.BorderSizePixel = 0 end
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end

local function round(o, r) new("UICorner", {CornerRadius = UDim.new(0, r or 4)}, o) end

local function box(p, x, y, w, h, c)
	return new("Frame", {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = gris(c)}, p)
end

local function boton(p, x, y, w, h, c)
	local b = new("TextButton", {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
		BackgroundColor3 = gris(c), AutoButtonColor = false, Text = "", Font = Enum.Font.SourceSans,
		TextSize = 18, TextColor3 = gris(175)}, p)
	return b
end

local function texto(p, str, x, y, w, h, izq)
	return new("TextLabel", {Text = str, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
		BackgroundTransparency = 1, TextColor3 = gris(215), Font = Enum.Font.SourceSans, TextSize = 18,
		TextXAlignment = izq and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center}, p)
end

local function trazo(p, cx, cy, largo, grosor, angulo)
	local f = box(p, cx, cy, largo, grosor, 235)
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Rotation = angulo
	return f
end

local gui = new("ScreenGui", {Name = TITULO, ResetOnSpawn = false}, player:WaitForChild("PlayerGui"))
local main = box(gui, 0, 0, ANCHO, ALTO, 7)
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.Position = UDim2.fromScale(0.5, 0.5)

local escala = new("UIScale", {}, main)
local function ajustar()
	local v = gui.AbsoluteSize
	escala.Scale = math.min(1, v.X / (ANCHO + 10), v.Y / (ALTO + 10))
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(ajustar)
ajustar()

local bar = box(main, 0, 0, ANCHO, 24, 20)
bar.Active = true
texto(bar, TITULO, 10, 0, 300, 22, true)
local cerrar = boton(bar, ANCHO - 30, 0, 24, 22, 20)
trazo(cerrar, 12, 11, 17, 1, 45)
trazo(cerrar, 12, 11, 17, 1, -45)
cerrar.Activated:Connect(function() main.Visible = false end)

local arrastre, deslizando
local function esClick(i)
	return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end
bar.InputBegan:Connect(function(i)
	if esClick(i) then arrastre = {inicio = i.Position, pos = main.Position} end
end)
UIS.InputChanged:Connect(function(i)
	if i.UserInputType ~= Enum.UserInputType.MouseMovement and i.UserInputType ~= Enum.UserInputType.Touch then return end
	if arrastre then
		local d = i.Position - arrastre.inicio
		main.Position = arrastre.pos + UDim2.fromOffset(d.X, d.Y)
	elseif deslizando then
		deslizando(i.Position.X, i.Position.Y)
	end
end)
UIS.InputEnded:Connect(function(i)
	if esClick(i) then arrastre, deslizando = nil, nil end
end)
UIS.InputBegan:Connect(function(i, gp)
	if not gp and i.KeyCode == Enum.KeyCode.RightShift then main.Visible = not main.Visible end
end)

local function panel(x, w)
	local p = box(main, x, 24, w, 880, 7)
	new("UIStroke", {Color = gris(30)}, p)
end
panel(12, 221)
panel(244, 1153)

local paginas, laterales, marcas = {}, {}, {}
local function elegir(n)
	for k, b in ipairs(laterales) do
		b.BackgroundColor3 = gris(k == n and 48 or 20)
		b.TextColor3 = gris(k == n and 235 or 170)
		marcas[k].Visible = k == n
		paginas[k].Visible = k == n
	end
end
for n, nombre in ipairs({"Aimbot", "Visuals", "Chams", "World", "Exploits", "Misc", "Configs", "Lua", "About"}) do
	local b = boton(main, 23, 37 + (n - 1) * 61, 205, 43, 20)
	b.Text = nombre
	round(b)
	laterales[n] = b
	marcas[n] = box(b, 0, 0, 3, 43, 235)
	paginas[n] = box(main, 0, 0, ANCHO, ALTO, 7)
	paginas[n].BackgroundTransparency = 1
	b.Activated:Connect(function() elegir(n) end)
end
texto(main, TITULO, 23, 800, 205, 20)

local pag = paginas[1]
local subpaginas, tabs = {}, {}
local function elegirSub(n)
	for k, b in ipairs(tabs) do
		b.BackgroundColor3 = gris(k == n and 90 or 14)
		subpaginas[k].Visible = k == n
	end
end
for n, d in ipairs({{"Rage", 274, 51}, {"Legit", 332, 50}, {"Triggerbot", 389, 85}}) do
	local b = boton(pag, d[2], 44, d[3], 26, 14)
	b.Text, b.TextColor3 = d[1], gris(225)
	tabs[n] = b
	subpaginas[n] = box(pag, 0, 0, ANCHO, ALTO, 7)
	subpaginas[n].BackgroundTransparency = 1
	subpaginas[n].ZIndex = 0
	b.Activated:Connect(function() elegirSub(n) end)
end
box(pag, 268, 70, 1124, 1, 90)

local rage = subpaginas[1]
texto(rage, "Aimbot Configuration", 274, 85, 400, 20, true)
box(rage, 250, 110, 1142, 1, 35)
texto(rage, "Aimbot Method:", 274, 124, 400, 20, true)

local combo = boton(rage, 274, 149, 750, 28, 30)
round(combo)
texto(combo, "Storm Aimbot (Method 1)", 9, 0, 600, 28, true)
texto(combo, "▼", 724, 0, 24, 28)
box(rage, 250, 191, 1142, 1, 35)

local function casilla(y, nombre, activo)
	local b = boton(rage, 274, y, 28, 28, 30)
	round(b)
	local a = trazo(b, 9, 17, 9, 3, 45)
	local c = trazo(b, 17, 14, 17, 3, -50)
	local function pintar() a.Visible, c.Visible = activo, activo end
	b.Activated:Connect(function() activo = not activo; pintar() end)
	pintar()
	texto(rage, nombre, 309, y, 300, 28, true)
end
for n, d in ipairs({{"EnableAim"}, {"EnableNoSpread"}, {"EnableAutoShove"}, {"Enable AutoShoot"},
	{"Ignore Commons"}, {"Shotgun Shove", true}, {"Riot Deprioritize", true}, {"Penetrate Teammates"}}) do
	casilla(212 + (n - 1) * 35, d[1], d[2] == true)
end

local function deslizador(y, nombre, max, valor, anchoPomo, inicio)
	texto(rage, nombre, 274, y - 25, 400, 20, true)
	local riel = boton(rage, 274, y, 750, 28, 30)
	round(riel)
	local pomo = box(riel, inicio, 2, anchoPomo, 24, 255)
	round(pomo)
	local num = texto(riel, tostring(valor), 0, 0, 750, 28)
	num.ZIndex = 2
	num.TextStrokeTransparency = 0.4
	local function mover(x)
		local a = math.clamp((x - riel.AbsolutePosition.X) / riel.AbsoluteSize.X, 0, 1)
		pomo.Position = UDim2.new(a, -anchoPomo * a, 0, 2)
		num.Text = tostring(math.floor(a * max + 0.5))
	end
	riel.InputBegan:Connect(function(i)
		if esClick(i) then deslizando = mover; mover(i.Position.X) end
	end)
end
deslizador(517, "Penetration Damage", 100, 12, 13, 90)
deslizador(577, "Aim Intersection", 10, 1, 36, 37)
deslizador(637, "Aim Target on Simulation", 10, 0, 36, 2)

gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local capa = boton(main, 0, 24, ANCHO, ALTO - 24, 0)
capa.BackgroundTransparency, capa.ZIndex, capa.Visible = 1, 20, false
local abierto

local function cerrarPopup()
	if abierto then abierto:Destroy(); abierto = nil end
	capa.Visible = false
end
capa.Activated:Connect(cerrarPopup)

local function posEn(o)
	local p = (o.AbsolutePosition - main.AbsolutePosition) / escala.Scale
	return p.X, p.Y
end

local function abrir(x, y, w, h, c)
	cerrarPopup()
	capa.Visible = true
	abierto = boton(main, math.min(x, ANCHO - w - 4), math.clamp(y, 28, ALTO - h - 4), w, h, c)
	abierto.ZIndex = 30
	new("UIStroke", {Color = gris(35), ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, abierto)
	round(abierto)
	return abierto
end

local function scroll(p, x, y, w, h, altoTotal)
	return new("ScrollingFrame", {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
		BackgroundTransparency = 1, CanvasSize = UDim2.fromOffset(0, altoTotal),
		ScrollBarThickness = 12, ScrollBarImageColor3 = gris(90)}, p)
end

local function desplegable(padre, x, y, w, opciones, indice, etiqueta, alCambiar)
	local b = boton(padre, x, y, w, 28, 30)
	round(b)
	local valor = texto(b, opciones[indice], 9, 0, w - 40, 28, true)
	texto(b, "▼", w - 26, 0, 24, 28)
	if etiqueta then texto(padre, etiqueta, x + w + 8, y, 300, 28, true) end
	b.Activated:Connect(function()
		local px, py = posEn(b)
		local alto = math.min(#opciones, 5) * 25 + 10
		local lista = scroll(abrir(px, py + 29, w, alto, 10), 0, 5, w - 3, alto - 10, #opciones * 25)
		for n, op in ipairs(opciones) do
			local item = boton(lista, 8, (n - 1) * 25, w - 28, 25, n == indice and 38 or 10)
			texto(item, op, 8, 0, w - 50, 25, true)
			item.Activated:Connect(function()
				indice, valor.Text = n, op
				cerrarPopup()
				if alCambiar then alCambiar(n, op) end
			end)
		end
	end)
end

local function selector(x, y, color, alfa, alCambiar)
	local h, s, v = color:ToHSV()
	local oh, os_, ov, oa = h, s, v, alfa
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
	for i = 0, 7 do
		local f = box(p, 11 + (i % 4) * 85, 319 + (i // 4) * 35, 78, 28, 30)
		round(f, 12)
		campos[i + 1] = texto(f, "", 0, 0, 78, 28)
	end
	local hex = new("TextBox", {Position = UDim2.fromOffset(11, 389), Size = UDim2.fromOffset(335, 28),
		BackgroundColor3 = gris(30), TextColor3 = gris(215), Font = Enum.Font.SourceSans, TextSize = 18,
		TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false}, p)
	round(hex, 12)
	new("UIPadding", {PaddingLeft = UDim.new(0, 9)}, hex)

	local function pintar()
		local c = Color3.fromHSV(h, s, v)
		local r, g, b = math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255)
		sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
		punto.Position = UDim2.fromScale(s, 1 - v)
		punto.BackgroundColor3, actual.BackgroundColor3 = c, c
		izq.Position = UDim2.fromOffset(308, 6 + h * 299)
		der.Position = UDim2.fromOffset(343, 6 + h * 299)
		for i, t in ipairs({"R:" .. r, "G:" .. g, "B: " .. b, "A:" .. alfa,
			"H: " .. math.round(h * 255), "S:" .. math.round(s * 255), "V:" .. math.round(v * 255), "A:" .. alfa}) do
			campos[i].Text = t
		end
		hex.Text = string.format("#%02X%02X%02X%02X", r, g, b, alfa)
		alCambiar(c, alfa)
	end

	local function arrastrable(o, mover)
		o.InputBegan:Connect(function(i)
			if esClick(i) then deslizando = mover; mover(i.Position.X, i.Position.Y) end
		end)
	end
	arrastrable(sv, function(px, py)
		s = math.clamp((px - sv.AbsolutePosition.X) / sv.AbsoluteSize.X, 0, 1)
		v = 1 - math.clamp((py - sv.AbsolutePosition.Y) / sv.AbsoluteSize.Y, 0, 1)
		pintar()
	end)
	arrastrable(barra, function(_, py)
		h = math.clamp((py - barra.AbsolutePosition.Y) / barra.AbsoluteSize.Y, 0, 1)
		pintar()
	end)
	original.Activated:Connect(function() h, s, v, alfa = oh, os_, ov, oa; pintar() end)
	hex.FocusLost:Connect(function()
		local limpio = hex.Text:gsub("#", "")
		local r, g, b, a = limpio:match("^(%x%x)(%x%x)(%x%x)(%x?%x?)$")
		if r then
			h, s, v = Color3.fromRGB(tonumber(r, 16), tonumber(g, 16), tonumber(b, 16)):ToHSV()
			alfa = tonumber(a, 16) or alfa
		end
		pintar()
	end)
	pintar()
end

local hoja = scroll(subpaginas[2], 262, 82, 1128, 810, 0)
hoja.ScrollBarThickness = 6
hoja.AutomaticCanvasSize = Enum.AutomaticSize.Y
new("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, hoja)
local orden = 0

local function seccion(titulo, alto)
	orden += 1
	local cab = boton(hoja, 0, 0, 1108, 28, 50)
	cab.LayoutOrder = orden
	round(cab)
	local flecha = texto(cab, "▼", 12, 0, 24, 28)
	texto(cab, titulo, 52, 0, 600, 28, true)
	orden += 1
	local cont = box(hoja, 0, 0, 1108, alto, 7)
	cont.BackgroundTransparency, cont.LayoutOrder = 1, orden
	cab.Activated:Connect(function()
		cont.Visible = not cont.Visible
		flecha.Text = cont.Visible and "▼" or "▶"
	end)
	return cont
end

local function marca(padre, y, nombre)
	local b = boton(padre, 29, y, 28, 28, 30)
	round(b)
	local a, c = trazo(b, 9, 17, 9, 3, 45), trazo(b, 17, 14, 17, 3, -50)
	local activo = false
	a.Visible, c.Visible = false, false
	b.Activated:Connect(function()
		activo = not activo
		a.Visible, c.Visible = activo, activo
	end)
	texto(padre, nombre, 65, y, 300, 28, true)
end

local legit = seccion("Aim Legit", 280)
for n, nombre in ipairs({"Enabled", "AutoShoot", "Auto Pistol", "", "PSilent", "Circle FOV", "Glow FOV"}) do
	if nombre ~= "" then marca(legit, (n - 1) * 35, nombre) end
end

local tecla = boton(legit, 29, 105, 42, 28, 30)
tecla.Text = "ALT"
round(tecla)
texto(legit, "Aimbot key", 78, 105, 300, 28, true)
local escucha
tecla.Activated:Connect(function()
	if escucha then return end
	tecla.Text = "..."
	escucha = UIS.InputBegan:Connect(function(i)
		if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
		tecla.Text = i.KeyCode.Name:gsub("Left", "L"):gsub("Right", "R"):upper()
		escucha:Disconnect()
		escucha = nil
	end)
end)

local colorFov, alfaFov = Color3.new(1, 1, 1), 255
local muestra = boton(legit, 29, 245, 28, 28, 255)
round(muestra)
texto(legit, "Circle FOV Color", 65, 245, 300, 28, true)
muestra.Activated:Connect(function()
	local px, py = posEn(muestra)
	selector(px + 35, py - 200, colorFov, alfaFov, function(c, a)
		colorFov, alfaFov, muestra.BackgroundColor3 = c, a, c
	end)
end)

combo:Destroy()
desplegable(rage, 274, 149, 750, {"Storm Aimbot (Method 1)", "Method 2", "Method 3"}, 1)

local misc = paginas[6]
texto(misc, "Misc", 274, 40, 300, 20, true)
box(misc, 250, 70, 1142, 1, 35)
desplegable(misc, 274, 85, 747, {"OFF", "BHOP", "STRAFER", "BHOP+STRAFER", "STORM", "Normal"}, 1, "Movement Mode")

local cfg = box(paginas[7], 240, 40, 1153, 750, 7)
cfg.BackgroundTransparency = 1

local function marco(x, y, w, h)
	local f = box(cfg, x, y, w, h, 8)
	new("UIStroke", {Color = gris(28)}, f)
	round(f)
end
local function btn(str, x, y, w, h)
	local b = boton(cfg, x, y, w, h, 30)
	b.Text, b.TextColor3 = str, gris(225)
	round(b)
	return b
end

marco(34, 8, 1111, 80)
texto(cfg, "Create New Config:", 46, 20, 300, 20, true)
local entrada = new("TextBox", {Position = UDim2.fromOffset(46, 45), Size = UDim2.fromOffset(250, 28),
	BackgroundColor3 = gris(30), Text = "", PlaceholderText = "Enter config name...",
	PlaceholderColor3 = gris(110), TextColor3 = gris(215), Font = Enum.Font.SourceSans, TextSize = 18,
	TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false}, cfg)
round(entrada)
new("UIPadding", {PaddingLeft = UDim.new(0, 9)}, entrada)
local crear = btn("Create", 306, 45, 80, 28)

marco(34, 102, 1111, 639)
marco(46, 114, 531, 579)
marco(597, 114, 531, 614)
box(cfg, 587, 114, 1, 614, 28)
texto(cfg, "Available Configs:", 58, 126, 300, 20, true)
box(cfg, 52, 151, 519, 1, 28)
local listaCfg = scroll(cfg, 52, 162, 519, 525, 0)
listaCfg.ScrollBarThickness = 6
local refrescarBtn = btn("Refresh List", 46, 700, 531, 25)

texto(cfg, "Quick Actions:", 609, 126, 300, 20, true)
local estado = texto(cfg, "", 609, 165, 500, 20, true)
estado.TextColor3 = gris(160)
for _, y in ipairs({151, 197, 319, 387}) do box(cfg, 603, y, 519, 1, 28) end
local cargar = btn("Load Selected Config", 609, 211, 506, 40)
local guardar = btn("Save to Selected Config", 609, 265, 506, 40)
local eliminar = btn("Delete Selected Config", 609, 333, 506, 40)
eliminar.BackgroundColor3 = Color3.fromRGB(202, 51, 51)

texto(cfg, "Tips:", 609, 401, 100, 20, true).TextColor3 = Color3.fromRGB(170, 170, 255)
for n, t in ipairs({"Right-click configs for more options", "Configs are saved in ./configs/ folder",
	"Config files use .cfg extension"}) do
	local y = 401 + n * 25
	round(box(cfg, 624, y + 7, 7, 7, 230), 4)
	texto(cfg, t, 646, y, 460, 20, true)
end

local nombres, elegido = {"1"}, nil

local function accion(verbo)
	if elegido then estado.Text = verbo .. ": " .. elegido end
end

local refrescar
local function borrar()
	local i = table.find(nombres, elegido)
	if i then table.remove(nombres, i); elegido = nil; refrescar() end
end

function refrescar()
	listaCfg:ClearAllChildren()
	listaCfg.CanvasSize = UDim2.fromOffset(0, #nombres * 25)
	estado.Text = elegido and ("Selected: " .. elegido) or "No config selected"
	for n, nombre in ipairs(nombres) do
		local item = boton(listaCfg, 0, (n - 1) * 25, 510, 25, nombre == elegido and 38 or 8)
		texto(item, nombre, 6, 0, 490, 25, true)
		item.Activated:Connect(function() elegido = nombre; refrescar() end)
		item.MouseButton2Click:Connect(function()
			local px, py = posEn(item)
			elegido = nombre
			refrescar()
			local menu = abrir(px + 60, py + 20, 140, 84, 14)
			for k, op in ipairs({{"Load", function() accion("Loaded") end},
				{"Save", function() accion("Saved") end}, {"Delete", borrar}}) do
				local b = boton(menu, 4, 3 + (k - 1) * 26, 132, 26, 14)
				b.Text = op[1]
				b.Activated:Connect(function() cerrarPopup(); op[2]() end)
			end
		end)
	end
end

crear.Activated:Connect(function()
	local nombre = entrada.Text:match("^%s*(.-)%s*$")
	if nombre ~= "" and not table.find(nombres, nombre) then
		table.insert(nombres, nombre)
		entrada.Text = ""
		refrescar()
	end
end)
refrescarBtn.Activated:Connect(function() refrescar() end)
cargar.Activated:Connect(function() accion("Loaded") end)
guardar.Activated:Connect(function() accion("Saved") end)
eliminar.Activated:Connect(borrar)
refrescar()

local RunService = game:GetService("RunService")
local PUNTOS = 80
local VELOCIDAD = 30
local ENLACE = 170
local ALCANCE = 220
local OSCURECER = 0.5

gui.DisplayOrder = 10
local fondo = new("ScreenGui", {Name = TITULO .. "_Red", ResetOnSpawn = false, IgnoreGuiInset = true,
	DisplayOrder = 9, ZIndexBehavior = Enum.ZIndexBehavior.Sibling}, gui.Parent)
local lienzo = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = gris(0),
	BackgroundTransparency = OSCURECER}, fondo)

main.BackgroundTransparency = 0.06
for _, hijo in ipairs(main:GetChildren()) do
	if hijo:IsA("Frame") and hijo:FindFirstChildOfClass("UIStroke") then hijo.BackgroundTransparency = 1 end
end

local vista = workspace.CurrentCamera.ViewportSize
local nodos = {}
for i = 1, PUNTOS do
	local punto = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(5, 5),
		BackgroundColor3 = gris(255), BackgroundTransparency = 0.2, ZIndex = 3}, lienzo)
	round(punto, 3)
	local ang = math.random() * math.pi * 2
	nodos[i] = {
		pos = Vector2.new(math.random() * vista.X, math.random() * vista.Y),
		vel = Vector2.new(math.cos(ang), math.sin(ang)) * VELOCIDAD * (0.4 + math.random() * 0.6),
		punto = punto,
	}
end

local lineas, usadas = {}, 0
local function enlazar(a, b, limite)
	local d = b - a
	local largo = d.Magnitude
	if largo >= limite then return end
	usadas += 1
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

RunService.RenderStepped:Connect(function(dt)
	if not fondo.Enabled then return end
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
	for i = 1, PUNTOS do
		local a = nodos[i].pos
		for j = i + 1, PUNTOS do enlazar(a, nodos[j].pos, ENLACE) end
		enlazar(cursor, a, ALCANCE)
	end
	for i = usadas + 1, #lineas do lineas[i].Visible = false end
end)

main:GetPropertyChangedSignal("Visible"):Connect(function() fondo.Enabled = main.Visible end)

elegirSub(1)
elegir(1)