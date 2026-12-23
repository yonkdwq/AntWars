-- Pastora: pone un rebaño de pulgones que da melaza y, con esa azúcar, suelta un vuelo nupcial.
-- Los pulgones y las aladas son crías de esta misma especie: el modelo trae escondidos los grupos Pulgon, Gota y Ala.
local OSCURO, CAFE, SEDA, SEDA_CLARA = 0x211B18, 0x382C25, 0x51463D, 0x6B5E52
local PATA, PATA_CLARA, AMBAR, MANDIBULA = 0x5C3E29, 0x7A573A, 0xC98B33, 0x3B2519
local VERDE, VERDE_CLARO, VERDE_OSCURO, OJO = 0x93C549, 0xBCE07A, 0x4F7328, 0x5A1D16
local ALA, VENA = 0xDCE8EE, 0x6E5A44
local MIEL = Color3.fromRGB(240, 172, 52)
local CADA = 4 -- segundos que tarda cada gota

-- deja solo el grupo que se pide y quita las demás piezas (guarda las que llevan una articulación, que ocupa la animación)
local function disfrazar(A, r, quedan)
	local esconder = {}
	for _, p in r.modelo:GetChildren() do
		local g = p:GetAttribute("Grupo")
		if g and not quedan[g] then
			if p:FindFirstChildOfClass("Motor6D") then esconder[g] = true else p:Destroy() end
		end
	end
	for g in esconder do A.mostrar(r, g, false) end
end
local PULGON = { Pulgon = true, Gota = true }
local ALADA = { Torax = true, Cabeza = true, Gaster = true, Cola = true, MandibulaD = true, MandibulaI = true, AntenaD = true, AntenaI = true, AlaD = true, AlaI = true,
	PataD1 = true, PataD2 = true, PataD3 = true, PataI1 = true, PataI2 = true, PataI3 = true }

local function rebano(A, u)
	local vivos = {}
	for _, x in u.mem.rebano or {} do
		if A.viva(x) then table.insert(vivos, x) end
	end
	u.mem.rebano = vivos
	return vivos
end
local function cuidando(A, u)
	for _, x in rebano(A, u) do
		if (A.pos(x) - A.pos(u)).Magnitude < 14 + A.radio(u) then return true end
	end
	return false
end
local function ponerGota(A, x, si)
	x.mem.gota = si
	if not si then x.mem.lista = os.clock() + CADA end
	A.mostrar(x, "Gota", si)
end

return {
	nombre = "Hormiga negra de jardín", cientifico = "Lasius niger", rol = "Invocadora",
	lema = "Cuida su rebaño, lo ordeña y suelta un cielo de aladas.",
	real = "Pastorea pulgones: los toca con las antenas para que suelten melaza, un jugo dulce que la colonia bebe, y los defiende de las catarinas. En verano, muchos hormigueros sueltan a sus reinas y machos con alas el mismo día. Después del vuelo, la reina se arranca las alas y funda su colonia.",
	stats = { vida = 0.74, dano = 0.72, velocidad = 1.1, espera = 0.9, escala = 0.9 },
	articulaciones = {
		Cabeza = { 0, 1.7, -1.05 }, Gaster = { 0, 1.5, 1.35 }, Cola = { 0, 1.7, 2.95 },
		MandibulaD = { 0.3, 1.45, -2.3 }, AntenaD = { 0.26, 2.05, -2.1 }, AlaD = { 0.32, 2.2, -0.2 },
		Bebe = { 0, 1.5, -2.6 }, Pulgon = { 0, 0.5, 0 }, Gota = { 0, 1.0, 1.5 },
	},
	padres = { Bebe = "Cabeza", Gota = "Pulgon" },
	ocultos = { "Pulgon", "Gota", "Ala" },
	modelo = {
		-- tórax con talle: lomo, hueco y giba, cubierto de vello sedoso
		{ "Torax", "caja", 0.86, 0.72, 1.6, 0, 1.55, 0, CAFE },
		{ "Torax", "caja", 1.02, 0.7, 0.72, 0, 1.78, -0.52, OSCURO },
		{ "Torax", "caja", 0.76, 0.1, 0.56, 0, 2.16, -0.52, SEDA_CLARA },
		{ "Torax", "caja", 0.72, 0.42, 0.44, 0, 1.84, 0.06, CAFE },
		{ "Torax", "caja", 0.8, 0.62, 0.5, 0, 1.74, 0.62, OSCURO },
		{ "Torax", "caja", 0.5, 0.08, 0.36, 0, 2.08, 0.62, SEDA },
		{ "Torax", "caja", 0.42, 0.4, 0.4, 0, 1.68, -1.0, CAFE },
		-- una sola escama parada en la cintura
		{ "Torax", "caja", 0.28, 0.28, 0.6, 0, 1.42, 1.15, CAFE },
		{ "Torax", "caja", 0.6, 0.72, 0.16, 0, 1.76, 1.12, SEDA, rx = 8 },
		-- cabeza redonda de ojos grandes
		{ "Cabeza", "caja", 1.14, 0.86, 1.0, 0, 1.74, -1.7, OSCURO },
		{ "Cabeza", "caja", 0.94, 0.72, 0.3, 0, 1.76, -1.18, CAFE },
		{ "Cabeza", "caja", 0.86, 0.12, 0.82, 0, 2.2, -1.66, SEDA },
		{ "Cabeza", "caja", 0.14, 0.4, 0.42, 0.56, 1.9, -1.78, 0x0C0A0A, esp = true },
		{ "Cabeza", "caja", 0.06, 0.12, 0.12, 0.63, 2.0, -1.88, 0xD8D2C8, esp = true },
		{ "Cabeza", "caja", 0.62, 0.38, 0.3, 0, 1.56, -2.24, SEDA },
		{ "MandibulaD", "linea", 0.3, 1.45, -2.3, 0.46, 1.42, -2.66, 0.2, MANDIBULA, esp = true },
		{ "MandibulaD", "linea", 0.46, 1.42, -2.66, 0.2, 1.4, -2.95, 0.16, MANDIBULA, esp = true },
		-- antenas largas de ordeñadora
		{ "AntenaD", "linea", 0.26, 2.05, -2.1, 0.95, 2.8, -2.35, 0.12, PATA, esp = true },
		{ "AntenaD", "linea", 0.95, 2.8, -2.35, 1.0, 2.35, -3.2, 0.11, PATA_CLARA, esp = true },
		{ "AntenaD", "linea", 1.0, 2.35, -3.2, 0.8, 1.95, -3.55, 0.14, AMBAR, esp = true },
		-- buche lleno de melaza: el abdomen se estira y se ven franjas de ámbar
		{ "Gaster", "caja", 1.2, 1.05, 0.44, 0, 1.6, 1.62, OSCURO },
		{ "Gaster", "caja", 1.5, 1.28, 0.22, 0, 1.68, 1.92, AMBAR },
		{ "Gaster", "caja", 1.84, 1.54, 0.6, 0, 1.76, 2.3, OSCURO },
		{ "Gaster", "caja", 1.24, 0.1, 0.5, 0, 2.55, 2.3, SEDA_CLARA },
		{ "Gaster", "caja", 1.72, 1.44, 0.24, 0, 1.75, 2.7, AMBAR },
		{ "Cola", "caja", 1.62, 1.36, 0.46, 0, 1.73, 3.02, OSCURO },
		{ "Cola", "caja", 1.04, 0.1, 0.36, 0, 2.43, 3.02, SEDA },
		{ "Cola", "caja", 1.32, 1.1, 0.16, 0, 1.7, 3.32, AMBAR },
		{ "Cola", "caja", 1.08, 0.9, 0.36, 0, 1.68, 3.54, CAFE },
		{ "Cola", "caja", 0.36, 0.34, 0.2, 0, 1.62, 3.8, SEDA_CLARA },
		{ "PataD1", "linea", 0.42, 1.45, -0.5, 1.35, 2.2, -1.15, 0.22, PATA, esp = true },
		{ "PataD1", "linea", 1.35, 2.2, -1.15, 2.1, 0.1, -2.1, 0.15, PATA_CLARA, esp = true },
		{ "PataD2", "linea", 0.42, 1.45, 0.05, 1.5, 2.25, 0.05, 0.22, PATA, esp = true },
		{ "PataD2", "linea", 1.5, 2.25, 0.05, 2.4, 0.1, 0.1, 0.15, PATA_CLARA, esp = true },
		{ "PataD3", "linea", 0.42, 1.45, 0.55, 1.4, 2.35, 1.3, 0.22, PATA, esp = true },
		{ "PataD3", "linea", 1.4, 2.35, 1.3, 2.25, 0.1, 2.5, 0.15, PATA_CLARA, esp = true },
		-- la cría de pulgón que lleva en la boca, lista para poner
		{ "Bebe", "caja", 0.72, 0.62, 0.86, 0, 1.5, -3.2, VERDE },
		{ "Bebe", "caja", 0.86, 0.72, 0.42, 0, 1.54, -3.05, VERDE_CLARO },
		{ "Bebe", "caja", 0.46, 0.4, 0.3, 0, 1.46, -3.74, VERDE },
		{ "Bebe", "caja", 0.08, 0.12, 0.12, 0.23, 1.54, -3.78, OJO, esp = true },
		{ "Bebe", "linea", 0.24, 1.84, -2.98, 0.32, 2.12, -2.84, 0.09, VERDE_OSCURO, esp = true },
		-- pulgón grande (escondido): cuerpo de pera, dos tubitos atrás y patas flacas
		{ "Pulgon", "caja", 1.5, 1.15, 1.5, 0, 1.0, -0.1, VERDE },
		{ "Pulgon", "caja", 1.86, 1.42, 1.05, 0, 1.12, 0.6, VERDE },
		{ "Pulgon", "caja", 1.2, 0.14, 1.5, 0, 1.86, 0.36, VERDE_CLARO },
		{ "Pulgon", "caja", 1.0, 0.82, 0.55, 0, 0.94, -1.05, VERDE_CLARO },
		{ "Pulgon", "caja", 0.14, 0.24, 0.24, 0.5, 1.1, -1.15, OJO, esp = true },
		{ "Pulgon", "caja", 0.34, 0.26, 0.34, 0, 1.0, 1.28, VERDE_OSCURO },
		{ "Pulgon", "linea", 0.55, 1.75, 0.8, 0.75, 2.35, 1.2, 0.18, VERDE_OSCURO, esp = true },
		{ "Pulgon", "linea", 0.28, 1.35, -1.25, 0.7, 1.75, -2.1, 0.09, VERDE_OSCURO, esp = true },
		{ "Pulgon", "linea", 0.65, 0.8, -0.6, 1.4, 0.06, -1.1, 0.13, VERDE_OSCURO, esp = true },
		{ "Pulgon", "linea", 0.75, 0.8, 0.1, 1.6, 0.06, 0.15, 0.13, VERDE_OSCURO, esp = true },
		{ "Pulgon", "linea", 0.8, 0.8, 0.7, 1.55, 0.06, 1.35, 0.13, VERDE_OSCURO, esp = true },
		{ "Gota", "bola", 0.95, 0.95, 0.95, 0, 1.15, 1.75, 0xF0AC34, alfa = 0.15 },
		{ "Gota", "caja", 0.2, 0.2, 0.2, 0.2, 1.45, 1.95, 0xFFF3CF },
		-- alas de princesa (escondidas), abiertas
		{ "AlaD", "caja", 3.5, 0.05, 1.05, 2.05, 2.3, -0.15, ALA, ry = 10, alfa = 0.45, esp = true },
		{ "AlaD", "caja", 2.2, 0.05, 0.75, 1.45, 2.25, 0.75, ALA, ry = -8, alfa = 0.5, esp = true },
		{ "AlaD", "linea", 0.32, 2.34, -0.3, 3.7, 2.34, -0.9, 0.09, VENA, esp = true },
	},
	pasiva = { nombre = "Buena pastora", texto = "Cerca de sus pulgones corre 15 % más y muerde 25 % más fuerte. Quien ataque a un pulgón queda señalada 3 segundos y recibe 25 % más daño." },
	alPulso = function(A, u)
		if u.mem.pulgon then
			if not u.mem.gota then
				if os.clock() >= u.mem.lista then ponerGota(A, u, true) end
				return
			end
			-- la primera aliada herida que se acerque se bebe la gota
			for _, x in A.aliadas(u, A.pos(u), 5.5) do
				if not x.mem.pulgon and x.hum.Health < x.hum.MaxHealth - 1 then
					ponerGota(A, u, false)
					A.curar(u.amo or u, x, u.mem.melaza, "MELAZA")
					A.estado(x, "rapida", 2, 0.15, u)
					A.fx("estallido", { pos = A.pos(u) + Vector3.new(0, 0.5, 0), color = MIEL, n = 6, tam = 0.4, fuerza = 12, dura = 0.45 })
					A.sonido("adn", u, 1.5)
					return
				end
			end
			return
		end
		if u.cria then return end
		if cuidando(A, u) then A.estado(u, "rapida", 0.8, 0.15, u) end
		local gotas = 0
		for _, x in u.mem.rebano do
			if x.mem.gota then gotas += 1 end
		end
		if u.mem.gotas ~= gotas then
			u.mem.gotas = gotas
			A.recurso(u, "Melaza", gotas, ({ 2, 2, 3, 4 })[u.forma], MIEL)
		end
		local lleva = os.clock() >= (u.esperas[1] or 0) -- trae otra cría en la boca en cuanto puede ponerla
		if u.mem.lleva ~= lleva then
			u.mem.lleva = lleva
			A.mostrar(u, "Bebe", lleva)
		end
	end,
	antesDeMorder = function(A, u, v, n) return if not u.cria and cuidando(A, u) then n * 1.25 else n end,
	alRecibir = function(A, u, atacante, n)
		if u.mem.pulgon and atacante ~= u and atacante.estados and os.clock() > (u.mem.alarma or 0) then
			u.mem.alarma = os.clock() + 1
			A.estado(atacante, "marcada", 3, 0.25, u)
			A.texto(u, "¡ALARMA!", Color3.fromRGB(255, 120, 90))
			A.sonido("siseo", u, 2)
		end
		return n
	end,
	alMorir = function(A, u)
		if u.mem.pulgon then A.fx("estallido", { pos = u.raiz.Position, color = { Color3.fromRGB(147, 197, 73), MIEL }, n = 14, tam = 0.6, fuerza = 18 }) end
	end,
	poses = {
		-- agacha la cabeza, abre la boca y luego acaricia con las antenas
		posar = {
			{ 0 },
			{ 0.2, Cabeza = { 22, 0, 0 }, Cuerpo = { 0, 0.3, 0.4, 10, 0, 0 } },
			{ 0.32, Cabeza = { -30, 0, 0 }, Cuerpo = { 0, -0.3, -0.7, -12, 0, 0 }, Mandibulas = 45 },
			{ 0.45, Cabeza = { -24, 0, 0 }, Cuerpo = { 0, -0.3, -0.5, -10, 0, 0 }, Antenas = { -38, 0, 0 } },
			{ 0.55, Cabeza = { -24, 0, 0 }, Cuerpo = { 0, -0.3, -0.5, -10, 0, 0 }, Antenas = { -8, 0, 0 } },
			{ 0.65, Cabeza = { -24, 0, 0 }, Cuerpo = { 0, -0.3, -0.5, -10, 0, 0 }, Antenas = { -38, 0, 0 } },
			{ 0.75, Cabeza = { -24, 0, 0 }, Cuerpo = { 0, -0.3, -0.5, -10, 0, 0 }, Antenas = { -8, 0, 0 } },
			{ 1.05 },
		},
		-- se encoge y se estira al cielo con las antenas y el abdomen arriba
		llamado = {
			{ 0 },
			{ 0.2, Cuerpo = { 0, -0.6, 0.2, -6, 0, 0 }, Cabeza = { -18, 0, 0 }, Antenas = { -35, 0, 0 } },
			{ 0.45, Cuerpo = { 0, 1.0, 0.2, 32, 0, 0 }, Cabeza = { 24, 0, 0 }, Antenas = { 45, 0, 0 }, Patas1 = { 45, 0, 0 }, Gaster = { -22, 0, 0 } },
			{ 0.95, Cuerpo = { 0, 1.0, 0.2, 34, 0, 0 }, Cabeza = { 28, 0, 0 }, Antenas = { 30, 0, 0 }, Patas1 = { 50, 0, 0 }, Gaster = { -26, 0, 0 } },
			{ 1.3 },
		},
		aleteo = {
			{ 0, Alas = { 0, 0, -10 } },
			{ 0.06, Alas = { 0, 0, 55 } }, { 0.12, Alas = { 0, 0, -30 } }, { 0.18, Alas = { 0, 0, 55 } }, { 0.24, Alas = { 0, 0, -30 } },
			{ 0.3, Alas = { 0, 0, 55 } }, { 0.36, Alas = { 0, 0, -30 }, Cuerpo = { 0, 0, 0, 24, 0, 0 } }, { 0.42, Alas = { 0, 0, 55 }, Cuerpo = { 0, 0, 0, 26, 0, 0 } }, { 0.48, Alas = { 0, 0, -30 } },
			{ 0.54, Alas = { 0, 0, 55 } }, { 0.6, Alas = { 0, 0, -30 } }, { 0.66, Alas = { 0, 0, 55 } }, { 0.72, Alas = { 0, 0, -30 } },
			{ 0.78, Alas = { 0, 0, 55 } }, { 0.84, Alas = { 0, 0, -30 } }, { 0.9, Alas = { 0, 0, 55 } }, { 0.96, Alas = { 0, 0, -30 } },
			{ 1.02, Alas = { 0, 0, 60 }, Cuerpo = { 0, 0, 0, -24, 0, 0 } }, { 1.35, Alas = { 0, 0, 70 }, Cuerpo = { 0, 0, 0, -34, 0, 0 } }, { 1.5 },
		},
	},
	fx = {
		-- las alas sueltas caen meciéndose como hojas
		alas = function(C, p)
			for i = 1, 4 do
				local lado, f = if i % 2 == 0 then 1 else -1, C.azar:NextNumber(0, 6)
				local base = p.pos + Vector3.new(lado * C.azar:NextNumber(0.6, 1.6), 2.2, C.azar:NextNumber(-1, 1))
				local q = C.pieza({ Size = Vector3.new(if i > 2 then 1.7 else 2.6, 0.06, 0.8), Color = Color3.fromRGB(220, 232, 238), Transparency = 0.4, Position = base }, 1.7)
				C.cuadros(1.5, function(k)
					q.CFrame = CFrame.new(base + Vector3.new(lado * k * 2 + math.sin(k * 9 + f) * 0.8, -2.1 * k, 0)) * CFrame.Angles(math.sin(k * 8 + f) * 0.4, f + k * 3, math.cos(k * 9 + f) * 0.5)
					q.Transparency = 0.4 + 0.6 * k ^ 4
				end, function() q:Destroy() end)
			end
		end,
	},
	habilidades = {
		{ nombre = "Pastorear", texto = "Pone un pulgón (hasta 2 / 3 / 4; si ya no caben, muda al más viejo). Cada 4 segundos da una gota de melaza que cura 10 / 14 / 18 a la aliada herida que se acerque. Cuídalos: se los pueden comer.",
			espera = 6, carga = 0.32, pose = "posar", rango = 70,
			cuando = function(A, u) return #rebano(A, u) < ({ 2, 2, 3, 4 })[u.forma] end,
			usar = function(A, u, n)
				local lista = rebano(A, u)
				while #lista >= n + 1 do
					local viejo = table.remove(lista, 1)
					A.fx("polvo", { pos = A.pos(viejo), n = 5 })
					viejo.retirado, viejo.muerta = true, true
					viejo.modelo:Destroy()
				end
				local lugar = A.frente(u, 4.2 * A.escala(u))
				local x = A.invocar(u, { forma = 1, pos = lugar, escala = 1 + 0.12 * n, vida = 30 + 15 * n, dano = 0, dura = 40, max = 14, ia = "pasta" })
				x.mem.pulgon, x.mem.melaza = true, ({ 10, 14, 18 })[n]
				disfrazar(A, x, PULGON)
				A.mostrar(x, "Pulgon", true)
				ponerGota(A, x, false)
				x.mem.lista = os.clock() + 2
				table.insert(lista, x)
				u.mem.lleva = false
				A.mostrar(u, "Bebe", false)
				A.fx("polvo", { pos = lugar, n = 6, fuerza = 9 })
				A.sonido("poner", lugar, 1.4)
			end },
		{ nombre = "Vuelo nupcial", texto = "Despegan 3 / 4 princesas aladas, y una más por cada pulgón con gota lista (se la gasta). Caen sobre la zona de enfrente: 10 / 13 cada una, se arrancan las alas y pelean 8 segundos.",
			espera = 18, carga = 0.5, pose = "llamado", rango = 26,
			aviso = function(A, u, n)
				u.mem.meta = A.punto(u, 24 + 2 * n, 80)
				A.sonido("alas", u, 0.8)
				A.fx("aviso", { pos = u.mem.meta, radio = 8, dura = 1.9, color = Color3.fromRGB(255, 160, 60) })
			end,
			usar = function(A, u, n)
				local meta, salen = u.mem.meta or A.punto(u, 26, 80), {}
				for i = 1, n + 1 do
					local a = i / (n + 1) * math.pi * 2
					table.insert(salen, A.pos(u) + Vector3.new(math.cos(a), 0, math.sin(a)) * (4 * A.escala(u)))
				end
				for _, x in rebano(A, u) do
					if x.mem.gota then
						ponerGota(A, x, false)
						A.fx("estallido", { pos = A.pos(x), color = MIEL, n = 8, tam = 0.4, fuerza = 14 })
						table.insert(salen, A.pos(x) + Vector3.new(0, 0, 3))
					end
				end
				local dano = ({ 0, 10, 13 })[n]
				for i, sale in salen do
					if not A.viva(u) then return end
					local giro, lejos = i * 2.4, if i == 1 then 0 else 3 + (i % 3) * 1.6
					local cae = A.suelo(meta + Vector3.new(math.cos(giro), 0, math.sin(giro)) * lejos)
					local x = A.invocar(u, { forma = 1, pos = sale, escala = 0.85, vida = 30, dano = 6, dura = 9.5, max = 14, ia = "vuela" })
					disfrazar(A, x, ALADA)
					A.mostrar(x, "Ala", true)
					A.pose(x, "aleteo")
					A.sonido("alas", x, 1.3 + i * 0.05)
					local d = (cae - sale) * Vector3.new(1, 0, 1)
					if d.Magnitude > 1 then x.raiz.CFrame = CFrame.lookAt(x.raiz.Position, x.raiz.Position + d) end
					task.delay(0.3, function()
						if not A.viva(x) then return end
						A.saltar(x, cae, 1.05, function()
							A.mostrar(x, "Ala", false)
							A.fxPropio(x, "alas", { pos = A.pos(x) })
							A.fx("polvo", { pos = cae, n = 6 })
							A.sonido("golpe", x, 1.5)
							for _, v in A.enemigos(x, cae, 3.6) do A.danar(x, v, dano, "CAÍDA") end
							x.ia = "pelea"
						end)
					end)
					if not A.esperar(u, 0.09) then return end
				end
			end },
	},
}
