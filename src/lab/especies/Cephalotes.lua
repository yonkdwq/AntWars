-- Hormiga tortuga: la soldado tapa la entrada del nido con el plato de la cabeza. Aquí, la puerta camina.
-- ¿"otra" está del lado de la cara de u?
local function deFrente(A, u, otra)
	local d = A.plano(A.pos(otra) - A.pos(u))
	return d.Magnitude < 0.1 or d.Unit:Dot(A.mira(u)) > 0.3
end
-- por forma: Soldado, Major, Supermajor
local DURA, ESPERA = { 6, 8, 10 }, 12 -- lo más que dura cerrada con el escudo entero y sin golpes, y segundos que tarda en volver si se le acaba
local SUELTA = 2.5 -- si la abre antes de que se acabe: segundos para poder cerrarla otra vez, con lo que lleve recargado
local AGUANTA = { 180, 290, 400 } -- lo que le cabe al escudo. Lo gastan los golpes de frente y también el tiempo: es una sola barra
local GRIETAS = { 0.75, 0.5, 0.25 } -- a qué parte de lo que aguanta sale cada tanda de grietas
local SEGURO = 0.4 -- recién cerrada no hace caso al botón: si no, picarlo dos veces seguidas la abría
local FRENO = 0.75 -- velocidad que pierde con la puerta cerrada
local DESTAPADA = 1.25 -- daño que recibe por atrás y por los lados mientras tanto
local CUIDA, PROTEGE = 18, 0.3 -- con la puerta cerrada: studs del círculo, y parte del daño que se les quita a sus aliadas
local PLACA = Color3.fromRGB(120, 175, 235) -- el círculo
local TOPE = 2 / 3 -- parte de su mordida que hace el empujón con la puerta cerrada
local EMPUJA, PASO, EN = 2.5, 1.5, 0.2 -- por escala: studs que recorre a la rival (5.5 la Supermajor) y los que avanza ella al pegar; y en cuántos segundos

-- la barrita de abajo de ella: sale mientras está cerrada o le falta escudo; entero y abierta, no estorba
local function pintarBarra(A, u)
	local tope = AGUANTA[u.forma - 1]
	local queda = u.mem.plato / tope
	if queda >= 1 and not A.tiene(u, "puerta") then A.barrita(u, nil) return end
	A.barrita(u, "escudito", u.mem.plato, tope, Color3.fromRGB(215, 65, 45):Lerp(Color3.fromRGB(230, 170, 80), queda))
end

-- enseña las grietas que tocan según lo que le queda al plato (de 1 a 0)
local function agrietar(A, u, queda)
	local van = 0
	for i, k in GRIETAS do if queda <= k then van = i end end
	if van == u.mem.cuarteada then return end
	u.mem.cuarteada = van
	for i = 1, #GRIETAS do A.mostrar(u, "Grieta" .. i, i <= van) end
end

local modelo = {
	{ "Torax", "caja", 1.22, 0.62, 1.64, 0, 1.35, 0, 0x18191C },
	{ "Torax", "caja", 1.94, 0.38, 0.78, 0, 1.49, -0.47, 0x27282C },
	{ "Torax", "caja", 1.46, 0.12, 0.56, 0, 1.68, -0.47, 0x39393A },
	{ "Torax", "caja", 1.57, 0.33, 0.71, 0, 1.48, 0.38, 0x27282C },
	{ "Torax", "caja", 0.83, 0.48, 0.69, 0, 1.42, -1.03, 0x18191C },
	{ "Torax", "caja", 0.63, 0.36, 0.37, 0, 1.4, 0.97, 0x18191C },
	{ "Torax", "caja", 0.79, 0.39, 0.4, 0, 1.41, 1.33, 0x27282C },
	{ "Torax", "linea", 0.82, 1.57, -0.61, 1.15, 1.57, -0.78, 0.13, 0x594333, esp = true },
	{ "Torax", "linea", 0.7, 1.54, 0.51, 1, 1.55, 0.85, 0.17, 0x27282C, esp = true },
	{ "Cabeza", "caja", 1.65, 0.72, 1.35, 0, 1.45, -1.91, 0x18191C },
	{ "Cabeza", "caja", 1.32, 0.52, 0.61, 0, 1.42, -2.47, 0x27282C },
	{ "Cabeza", "caja", 1.39, 0.58, 0.48, 0, 1.52, -1.31, 0x27282C },
	{ "Cabeza", "caja", 0.23, 0.315, 0.37, 0.83, 1.54, -1.91, 0x040303, esp = true },
	{ "Cabeza", "caja", 0.045, 0.076, 0.078, 0.937, 1.61, -2, 0x696055, esp = true },
	{ "Disco", "caja", 1.53, 0.31, 2.04, 0, 1.86, -2.02, 0x27282C, rx = -22 },
	{ "Disco", "caja", 2, 0.31, 1.44, 0, 1.8489, -2.0155, 0x27282C, rx = -22 },
	{ "Disco", "caja", 1.13, 0.29, 2.31, 0, 1.8776, -2.0271, 0x18191C, rx = -22 },
	{ "Disco", "caja", 1.44, 0.042, 1.91, 0, 2.0176, -2.0837, 0x39393A, rx = -22 },
	{ "Disco", "caja", 0.29, 0.045, 1.3, 0.848, 2.0111, -2.0811, 0x39393A, esp = true, rx = -22 },
	{ "Disco", "caja", 1.16, 0.147, 0.163, 0, 1.6638, -3.1088, 0x594333, rx = -22 },
	{ "Disco", "caja", 0.27, 0.158, 0.197, 0.65, 1.71, -2.9678, 0x705039, esp = true, rx = -22 },
	{ "Disco", "caja", 0.19, 0.178, 0.239, 0.845, 1.7716, -2.7835, 0x594333, esp = true, rx = -22 },
	{ "Disco", "caja", 1.16, 0.147, 0.163, 0, 2.4752, -1.1005, 0x594333, rx = -22 },
	{ "Disco", "caja", 0.27, 0.158, 0.197, 0.65, 2.4105, -1.234, 0x705039, esp = true, rx = -22 },
	{ "Disco", "caja", 0.19, 0.178, 0.239, 0.845, 2.3267, -1.4094, 0x594333, esp = true, rx = -22 },
	{ "Disco", "caja", 0.15, 0.19, 1.31, 0.956, 2.0427, -2.0938, 0x634937, esp = true, rx = -22 },
	{ "Disco", "caja", 0.18, 0.024, 0.1584, 0.27, 2.3087, -1.4247, 0x201F20, esp = true, rx = -22 },
	{ "Disco", "caja", 0.139, 0.024, 0.1223, 0.53, 2.1963, -1.7029, 0x201F20, esp = true, rx = -22 },
	{ "Disco", "caja", 0.16, 0.024, 0.1408, 0.22, 2.1139, -1.9069, 0x201F20, esp = true, rx = -22 },
	{ "Disco", "caja", 0.2, 0.024, 0.176, 0.51, 1.979, -2.2406, 0x201F20, esp = true, rx = -22 },
	{ "Disco", "caja", 0.14, 0.024, 0.1232, 0.25, 1.8217, -2.6301, 0x201F20, esp = true, rx = -22 },
	{ "Disco", "caja", 0.119, 0.024, 0.1047, 0.82, 2.0876, -1.9718, 0x201F20, esp = true, rx = -22 },
	-- Labio posterior y dos motas visibles desde la cámara al cerrar.
	{ "Disco", "caja", 1.15, 0.107, 0.165, 0, 2.1269, -0.9803, 0x845332, rx = -22 },
	{ "Disco", "caja", 0.26, 0.095, 0.189, 0.648, 2.0661, -1.1067, 0x735036, esp = true, rx = -22 },
	{ "Disco", "caja", 0.202, 0.09, 0.205, 0.865, 1.9206, -1.4243, 0xA4703E, esp = true, rx = -22 },
	-- Grietas del plato: empiezan escondidas y salen según lo que le queda a la puerta.
	{ "Grieta1", "linea", 0.12, 2.0155, -2.1691, -0.12, 2.1353, -1.8724, 0.07, 0xF0D9A8 },
	{ "Grieta1", "linea", -0.12, 2.1353, -1.8724, 0.02, 2.2402, -1.6128, 0.07, 0xF0D9A8 },
	{ "Grieta1", "linea", 0.02, 2.2402, -1.6128, -0.26, 2.3938, -1.2326, 0.07, 0xF0D9A8 },
	{ "Grieta1", "linea", 0.12, 2.0155, -2.1691, 0.42, 1.9331, -2.3731, 0.07, 0xF0D9A8 },
	{ "Grieta1", "linea", 0.42, 1.9331, -2.3731, 0.6, 1.9555, -2.3174, 0.07, 0xF0D9A8 },
	{ "Grieta2", "linea", 0.12, 2.0155, -2.1691, -0.18, 1.9106, -2.4287, 0.07, 0xF0D9A8 },
	{ "Grieta2", "linea", -0.18, 1.9106, -2.4287, -0.1, 1.7982, -2.7069, 0.07, 0xF0D9A8 },
	{ "Grieta2", "linea", -0.1, 1.7982, -2.7069, -0.36, 1.6896, -2.9757, 0.07, 0xF0D9A8 },
	{ "Grieta2", "linea", -0.12, 2.1353, -1.8724, -0.5, 2.1054, -1.9466, 0.07, 0xF0D9A8 },
	{ "Grieta2", "linea", -0.5, 2.1054, -1.9466, -0.86, 2.1803, -1.7611, 0.07, 0xF0D9A8 },
	{ "Grieta3", "linea", 0.42, 1.9331, -2.3731, 0.36, 1.8132, -2.6698, 0.07, 0xF0D9A8 },
	{ "Grieta3", "linea", 0.36, 1.8132, -2.6698, 0.56, 1.7158, -2.9108, 0.07, 0xF0D9A8 },
	{ "Grieta3", "linea", 0.02, 2.2402, -1.6128, 0.4, 2.2702, -1.5386, 0.07, 0xF0D9A8 },
	{ "Grieta3", "linea", 0.4, 2.2702, -1.5386, 0.62, 2.3676, -1.2975, 0.07, 0xF0D9A8 },
	{ "Grieta3", "linea", -0.18, 1.9106, -2.4287, -0.56, 1.9331, -2.3731, 0.07, 0xF0D9A8 },
	{ "Grieta3", "linea", -0.56, 1.9331, -2.3731, -0.86, 1.8581, -2.5585, 0.07, 0xF0D9A8 },
	{ "MandibulaD", "linea", 0.32, 1.28, -2.61, 0.45, 1.19, -2.97, 0.19, 0x594333, esp = true },
	{ "MandibulaD", "linea", 0.45, 1.19, -2.97, 0.09, 1.17, -3.15, 0.15, 0x100F12, esp = true },
	{ "AntenaD", "linea", 0.69, 1.46, -2.29, 1.35, 1.57, -2.71, 0.125, 0x594333, esp = true },
	{ "AntenaD", "linea", 1.35, 1.57, -2.71, 1.58, 1.39, -3.54, 0.108, 0x18191C, esp = true },
	{ "AntenaD", "linea", 1.58, 1.39, -3.54, 1.61, 1.31, -3.82, 0.14, 0xAA7845, esp = true },
	{ "Gaster", "caja", 1.85, 0.79, 1.47, 0, 1.43, 2.34, 0x18191C },
	{ "Gaster", "caja", 2.09, 0.55, 1.02, 0, 1.47, 2.43, 0x27282C },
	{ "Gaster", "caja", 1.5, 0.18, 1.21, 0, 1.84, 2.36, 0x27282C },
	{ "Gaster", "caja", 1.34, 0.58, 0.38, 0, 1.43, 1.63, 0x27282C },
	{ "Gaster", "caja", 0.226, 0.14, 0.66, 0.938, 1.62, 2.25, 0x594333, esp = true },
	{ "Gaster", "caja", 0.195, 0.069, 0.258, 0.764, 1.82, 1.97, 0xAA7845, esp = true },
	{ "Cola", "caja", 1.54, 0.62, 0.48, 0, 1.43, 3.18, 0x18191C },
	{ "Cola", "caja", 1.04, 0.45, 0.29, 0, 1.43, 3.48, 0x27282C },
	{ "PataD1", "linea", 0.52, 1.26, -0.52, 1.49, 1.5, -1.15, 0.26, 0x332B29, esp = true },
	{ "PataD1", "linea", 1.49, 1.5, -1.15, 2, 0.117, -1.92, 0.185, 0x482F22, esp = true },
	{ "PataD1", "linea", 2, 0.117, -1.92, 2.27, 0.077, -2.26, 0.128, 0x292021, esp = true },
	{ "PataD2", "linea", 0.52, 1.26, 0, 1.67, 1.54, 0.02, 0.26, 0x332B29, esp = true },
	{ "PataD2", "linea", 1.67, 1.54, 0.02, 2.36, 0.117, 0.08, 0.185, 0x482F22, esp = true },
	{ "PataD2", "linea", 2.36, 0.117, 0.08, 2.63, 0.077, 0.08, 0.128, 0x292021, esp = true },
	{ "PataD3", "linea", 0.52, 1.26, 0.57, 1.51, 1.49, 1.34, 0.26, 0x332B29, esp = true },
	{ "PataD3", "linea", 1.51, 1.49, 1.34, 2, 0.117, 2.17, 0.185, 0x482F22, esp = true },
	{ "PataD3", "linea", 2, 0.117, 2.17, 2.27, 0.077, 2.51, 0.128, 0x292021, esp = true },
}

-- El plato se integra en la frente y cierra a 81°.
-- Escalar en el plano del disco mantiene las grietas sobre la superficie.
local function escudo(originales, ancho, largo, centroZ)
	local partes = {}
	local a, b = math.rad(22), math.rad(17)
	local k = ancho / 2.062 -- incluye el labio exterior
	local function punto(x, y, z)
		local dy, dz = y - 1.86, z + 2.02
		local normal = dy * math.cos(a) - dz * math.sin(a)
		local eje = (dy * math.sin(a) + dz * math.cos(a)) * largo
		return x*k, 1.94 + normal*math.cos(b) + eje*math.sin(b),
			centroZ + 0.25 - normal*math.sin(b) + eje*math.cos(b)
	end
	for i, original in originales do
		local p = table.clone(original)
		if p[1] == "Cabeza" and p.esp then
			p[6] += 0.065
			p[7] -= 0.09
		elseif p[1] == "AntenaD" then
			-- La raíz queda fija, el codo se recoge bajo el borde.
			if p[3] > 1 then p[4] -= 0.17 end
			p[7] -= 0.17
		elseif p[1] == "Disco" then
			p[3] *= k
			p[5] *= largo
			p[6], p[7], p[8] = punto(p[6], p[7], p[8])
			p.rx = -17
		elseif p[1]:match("^Grieta") then
			p[3], p[4], p[5] = punto(p[3], p[4], p[5])
			p[6], p[7], p[8] = punto(p[6], p[7], p[8])
		end
		partes[i] = p
	end
	-- El borde nace de las mejillas y se estrecha hacia la nuca.
	table.insert(partes, {"Cabeza", "caja", ancho * 0.83, 0.26, 1.22, 0, 1.83, centroZ + 0.48, 0x27282C, rx = -17})
	table.insert(partes, {"Cabeza", "caja", 1.74, 0.56, 1.35, 0, 1.65, -1.94, 0x18191C})
	table.insert(partes, {"Cabeza", "caja", ancho * 0.71, 0.51, 1.13, 0, 1.69, centroZ + 0.62, 0x27282C, rx = -17})
	return partes
end

-- Adelantar el centro en las chicas baja el borde al cerrar sobre las pinzas.
local soldado = escudo(modelo, 2.59, 1.01, -2.62)

-- Se construyen una vez al cargar el módulo. El tamaño general lo da el laboratorio.
local function variante(obrera, hombros, abdomen, apoyo, grosor)
	local partes = {}
	for _, original in modelo do
		local g = original[1]
		local plato = g == "Disco" or g:match("^Grieta") ~= nil
		if obrera and plato then continue end
		local p = table.clone(original)
		if g == "Torax" then
			if p[2] == "linea" then
				p[3] *= hombros
				p[6] *= hombros
			elseif p[7] > -0.9 and p[7] < 0.9 then
				p[3] *= hombros
			end
		elseif g == "Gaster" or g == "Cola" then
			p[3] *= abdomen
			p[6] *= abdomen
		elseif g:match("^Pata") then
			if p[3] > 1 then p[3] *= apoyo end
			p[6] *= apoyo
			if p[4] > 0.2 then p[9] *= grosor end
		end
		table.insert(partes, p)
	end
	if obrera then
		-- Frente baja y lisa en lugar del disco de la soldado.
		table.insert(partes, { "Cabeza", "caja", 1.28, 0.19, 1.02, 0, 1.84, -1.9, 0x303035 })
		table.insert(partes, { "Cabeza", "caja", 0.96, 0.12, 0.38, 0, 1.74, -2.48, 0x39393A })
	else
		-- Apoyo ancho del pronoto y un segundo escalón en las mayores.
		table.insert(partes, { "Torax", "caja", 1.24*hombros, 0.19, 0.54, 0, 1.68, 0.31, 0x303034 })
		if grosor > 1.25 then
			table.insert(partes, { "Torax", "caja", 1.54, 0.14, 0.49, 0, 1.76, -0.45, 0x39393A })
			table.insert(partes, { "Torax", "caja", 0.94, 0.47, 0.48, 0, 1.43, -1.04, 0x222224 })
		end
	end
	return partes
end

return {
	nombre = "Hormiga tortuga", cientifico = "Cephalotes varians", rol = "Tanque",
	lema = "Su cabeza es la puerta del nido, y camina hacia ti.",
	real = "La soldado tiene la cabeza en forma de plato y con ella tapa la entrada del nido, como una puerta viva que se abre solo para sus hermanas. Vive en ramas huecas. Si se cae del árbol, planea y dirige la caída, con el abdomen por delante, para regresar al tronco.",
	stats = { vida = 1.18, dano = 0.74, velocidad = 0.92 },
	crece = { Cabeza = { 0.85, 1, 1.05, 1.10 } },
	padres = { Disco = "Cabeza", Grieta1 = "Disco", Grieta2 = "Disco", Grieta3 = "Disco" },
	ocultos = { "Grieta1", "Grieta2", "Grieta3" },
	articulaciones = {
		Cabeza = { 0, 1.45, -1.91 }, Disco = { 0, 1.86, -2.02 }, Gaster = { 0, 1.38, 1.5 }, Cola = { 0, 1.4, 2.9 },
		MandibulaD = { 0.32, 1.28, -2.61 }, AntenaD = { 0.69, 1.46, -2.29 },
	},
	modelo = soldado,
	modelosPorForma = {
		variante(true, 0.81, 0.76, 0.91, 0.81),
		soldado,
		escudo(variante(false, 1.11, 1.05, 1.05, 1.16), 2.95/1.05, 1.075, -2.48),
		escudo(variante(false, 1.24, 1.12, 1.11, 1.32), 3.3/1.10, 1.135, -2.37),
	},
	pasiva = { nombre = "Da la cara", texto = "Las mordidas resbalan en el plato: de frente te hacen 25 % menos daño (obrera, sin plato: 10 %). Nunca les des la espalda." },
	-- la obrera de verdad no tiene plato: le sale a la soldado
	alNacer = function(A, u)
		A.mostrar(u, "Disco", u.forma > 1)
		u.mem.plato, u.mem.visto = AGUANTA[u.forma - 1], os.clock()
		if u.forma > 1 then pintarBarra(A, u) end
	end,
	-- abierta, el escudo se recarga solo
	alPulso = function(A, u)
		local m = u.mem
		if u.forma < 2 or A.tiene(u, "puerta") or not m.plato then return end
		local tope = AGUANTA[u.forma - 1]
		if u.jugador and u.jugador:GetAttribute("LabSinEsperas") then m.plato = tope end -- solo para probar
		m.plato = math.min(tope, m.plato + (os.clock() - m.visto) * tope / ESPERA)
		m.visto = os.clock()
		agrietar(A, u, m.plato / tope)
		pintarBarra(A, u)
	end,
	alRecibir = function(A, u, atacante, n, opc)
		-- lo que llega de frente ni entra aquí: lo detiene el estado "puerta" (Laboratorio)
		if A.tiene(u, "puerta") then return n * DESTAPADA end
		if opc.mordida and deFrente(A, u, atacante) then return n * (if u.forma > 1 then 0.75 else 0.9) end
		return n
	end,
	-- tapada pega con el plato: el mismo empujón de la mordida, con menos daño
	antesDeMorder = function(A, u, _, n) return if A.tiene(u, "puerta") then n * TOPE else n end,
	-- y la recorre un par de pasos para ir ganando terreno. A la que viene a media embestida o rodando no: la cortaría cada mordida
	alMorder = function(A, u, v, _, opc)
		if not A.tiene(u, "puerta") then return end
		if not opc.deLado then A.mover(u, A.mira(u) * PASO * A.escala(u) / EN, EN) end
		if not A.viva(v) or not v.forma or v.reina or v.agarre or A.tiene(v, "rodando") or (v.fijo and os.clock() < v.fijo.hasta) then return end
		local lejos = EMPUJA * A.escala(u) * (if v.forma > u.forma then 0.5 else 1)
		A.empujar(v, A.pos(v) - A.mira(u), lejos / EN * math.sqrt(A.escala(v)), 0, EN) -- empujar divide entre la raíz de su tamaño
	end,
	alTapar = function(A, u, atacante, n)
		local tope = AGUANTA[u.forma - 1]
		u.mem.plato = math.max(0, (u.mem.plato or tope) - n)
		agrietar(A, u, u.mem.plato / tope)
		if u.mem.plato <= 0 then
			-- desde este instante ya le entra todo y camina normal; "usar" termina de abrirla. visto: si no, el escudo se recargaba de golpe por el tiempo que estuvo cerrada y la habilidad seguía
			u.mem.rota, u.mem.visto = true, os.clock()
			A.quitar(u, "puerta")
			A.quitar(u, "pesada")
			A.fxPropio(u, "rota", { modelo = u.modelo })
			A.texto(u, "¡SE ROMPIÓ!", Color3.fromRGB(255, 120, 80))
			return
		end
		if os.clock() < (u.mem.toc or 0) then return end
		u.mem.toc = os.clock() + 0.15
		A.fxPropio(u, "toc", { modelo = u.modelo, desde = A.pos(atacante) })
	end,
	poses = {
		-- El disco sigue la cabeza. Las antenas se recogen antes de cerrar.
		cerrar = {
			{ 0, Cabeza = { 0, 0, 0, 0, 0, 0 }, Antenas = { 0, 0, 0 }, Patas1 = { 0, 0, 0 }, Patas3 = { 0, 0, 0 }, Gaster = { 0, 0, 0 } },
			{ 0.09, Cabeza = { 0, 0, 0, 7, 0, 0 }, Antenas = { 0, -12, 0 }, Patas1 = { 0, 5, 0 }, Patas3 = { 0, -5, 0 }, Gaster = { 1, 0, 0 } },
			{ 0.25, Cabeza = { 0, 0.1, 0, -59, 0, 0 }, Antenas = { 0, -65, 0 }, Patas1 = { 0, -14, 0 }, Patas3 = { 0, 14, 0 }, Gaster = { -5, 0, 0 } },
			{ 0.3, Cabeza = { 0, 0.12, 0, -64, 0, 0 }, Antenas = { 0, -72, 0 }, Patas1 = { 0, -16, 0 }, Patas3 = { 0, 17, 0 }, Gaster = { -6, 0, 0 } },
		},
		-- las mandíbulas en 0: al pegar con el plato solo se avienta hacia adelante, sin abrir las pinzas
		puerta = {
			mantiene = true,
			{ 0, Cabeza = { 0, 0.12, 0, -64, 0, 0 }, Mandibulas = 0, Antenas = { 0, -72, 0 }, Patas1 = { 0, -16, 0 }, Patas3 = { 0, 17, 0 }, Gaster = { -6, 0, 0 } },
			{ 0.08, Cabeza = { 0, 0.12, 0, -61, 0, 0 }, Mandibulas = 0, Antenas = { 0, -72, 0 }, Patas1 = { 0, -16, 0 }, Patas3 = { 0, 17, 0 }, Gaster = { -6, 0, 0 } },
			{ 0.19, Cabeza = { 0, 0.12, 0, -64, 0, 0 }, Mandibulas = 0, Antenas = { 0, -72, 0 }, Patas1 = { 0, -16, 0 }, Patas3 = { 0, 17, 0 }, Gaster = { -6, 0, 0 } },
		},
		abrir = {
			{ 0, Cabeza = { 0, 0.12, 0, -64, 0, 0 }, Antenas = { 0, -72, 0 }, Patas1 = { 0, -16, 0 }, Patas3 = { 0, 17, 0 }, Gaster = { -6, 0, 0 } },
			{ 0.105, Cabeza = { 0, 0.12, 0, -53, 0, 0 }, Antenas = { 0, -57, 0 }, Patas1 = { 0, -13, 0 }, Patas3 = { 0, 13, 0 }, Gaster = { -5, 0, 0 } },
			{ 0.29, Cabeza = { 0, 0, 0, 5, 0, 0 }, Antenas = { 0, -8, 0 }, Patas1 = { 0, 0, 0 }, Patas3 = { 0, 0, 0 }, Gaster = { 0, 0, 0 } },
			{ 0.46, Cabeza = { 0, 0, 0, 0, 0, 0 }, Antenas = { 0, 0, 0 }, Patas1 = { 0, 0, 0 }, Patas3 = { 0, 0, 0 }, Gaster = { 0, 0, 0 } },
		},
	},
	fx = {
		-- astillas y un aro que salen del plato cuando algo choca con él
		toc = function(C, p)
			local r = C.raiz(p.modelo)
			if not r then return end
			local s = p.modelo:GetAttribute("Talla") or 1
			local d = (p.desde - r.Position) * Vector3.new(1, 0, 1)
			d = if d.Magnitude > 0.1 then d.Unit else r.CFrame.LookVector
			local pos = r.Position + d * 2.9 * s
			C.sonido("poner", pos, 0.8 + C.azar:NextNumber(0, 0.25))
			C.sonido("morder", pos, 0.6)
			C.efectos.estallido({ pos = pos, n = 6, tam = 0.35 * s, fuerza = 16, dura = 0.4, color = { Color3.fromRGB(185, 128, 58), Color3.fromRGB(217, 180, 118) } })
			local mira = CFrame.lookAt(pos, pos + d)
			for i = 1, 8 do
				local a = i / 8 * math.pi * 2
				local q = C.pieza({ Size = Vector3.new(0.7, 0.12, 0.12) * s, Color = Color3.fromRGB(240, 205, 140), Transparency = 0.2, CFrame = mira * CFrame.Angles(0, 0, a) * CFrame.new(0, 0.5 * s, 0) }, 0.3)
				C.tween(q, 0.28, { CFrame = mira * CFrame.Angles(0, 0, a) * CFrame.new(0, 1.7 * s, 0), Transparency = 1 })
			end
		end,
		-- el plato truena: salen pedazos hacia el frente
		rota = function(C, p)
			local r = C.raiz(p.modelo)
			if not r then return end
			local s = p.modelo:GetAttribute("Talla") or 1
			local pos = r.Position + r.CFrame.LookVector * 2.9 * s
			C.sonido("romper", pos, 0.7)
			C.sonido("muerte", pos, 0.6)
			C.temblar(0.5, pos)
			C.efectos.estallido({ pos = pos, n = 14, tam = 0.7 * s, fuerza = 26, dura = 0.8, color = { Color3.fromRGB(39, 40, 44), Color3.fromRGB(89, 67, 51) } })
			C.efectos.estallido({ pos = pos, n = 10, tam = 0.35 * s, fuerza = 32, dura = 0.6, color = { Color3.fromRGB(240, 217, 168) } })
		end,
	},
	habilidades = {
		{ nombre = "Muro vivo", texto = "Cierra el paso con el plato de la cabeza y avanza muy lento. De frente no le entra nada. Una sola barra dice cuánto le queda: baja con el tiempo (entera dura 6 / 8 / 10 s) y con cada golpe (aguanta 180 / 290 / 400). Pica otra vez para abrir antes: la barra se recarga y puedes volver a cerrar a los 2.5 s. Si llega a 0 tarda 12 s en volver. Por atrás y por los lados le duele 25 % más. A las aliadas que estén en su círculo (18 pasos) les quita 30 % del daño. Tapada pega con el plato: dos tercios de mordida a la más cercana y un cuarto de eso a las demás de enfrente, y las recorre un par de pasos (a las más grandes, la mitad).",
			espera = ESPERA, carga = 0.3, ocupa = 10.5, repite = { estado = "puerta", texto = "ABRIR" }, pose = "cerrar", rango = 10,
			cuando = function(A, u) return not A.tiene(u, "puerta") and u.mem.plato > AGUANTA[u.forma - 1] * 0.4 and u.blanco ~= nil and (u.blanco.jugador ~= nil or u.blanco.blanco == u) end,
			aviso = function(A, u) A.sonido("cavar", u, 0.7) end,
			usar = function(A, u, n)
				local m, tope, serie = u.mem, AGUANTA[n], u.serie
				local dura = DURA[n] * m.plato / tope
				A.estado(u, "puerta", dura + 0.2, 1, u)
				A.estado(u, "pesada", dura + 0.2, FRENO, u)
				A.pose(u, "puerta")
				A.sonido("caida", u, 0.6)
				A.fx("polvo", { pos = A.frente(u, 2.5 * A.escala(u)), n = 8 })
				local circulo = A.charco(u, { pos = A.pies(u), sigue = u, radio = CUIDA, dura = dura + 0.3, cada = 0.2, color = PLACA, tipo = "anillo", alfa = 0.35,
					aliada = function(v) if v ~= u and not v.fija and A.tiene(u, "puerta") then A.estado(v, "armadura", 0.5, PROTEGE, u) end end })
				local antes = os.clock()
				m.rota = nil
				A.durante(u, dura + 0.2, 0.1, function(t)
					if m.rota then return true end
					if t < SEGURO then u.repetida = false end
					m.plato = math.max(0, m.plato - (os.clock() - antes) * tope / DURA[n])
					antes = os.clock()
					agrietar(A, u, m.plato / tope)
					pintarBarra(A, u)
					return m.plato <= 0 or u.repetida or A.presa(u) -- se le acabó, la abrió ella o la abrieron por atrás
				end)
				m.visto = os.clock()
				circulo.fin()
				if u.serie ~= serie then return end
				A.quitar(u, "puerta")
				A.quitar(u, "pesada")
				if not A.viva(u) then return end
				A.pose(u, "abrir")
				A.ocupar(u, 0.3)
				return if m.plato > 0 and not m.rota then SUELTA else ESPERA
			end },
		-- solo existe en la partida normal: el túnel está allá (ver Sacrificio.lua)
		{ nombre = "Sacrificio", texto = "Solo Supermajor, dentro de tu hormiguero y junto a la salida del túnel de la araña. En 2.5 s se planta en el paso con el escudo cerrado y ahí se queda tapando. Las rivales la pueden romper a mordidas. Te regresa la mitad del ADN que gastaste y vuelves a nacer con la hormiga que quieras.",
			desde = 4, soloPartida = true, espera = 3, ocupa = 3.5, repite = { estado = "plantada", texto = "CANCELAR" },
			puede = function(A, u) return A.sacrificio.puede(u) end,
			usar = function(A, u) return A.sacrificio.hacer(u) end },
	},
}
