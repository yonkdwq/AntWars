-- La de los ojos gigantes: ve venir el golpe, brinca y regresa por la que falló.
local NEGRO, CARBON, GRIS, BRILLO = 0x1B1A1D, 0x2B292E, 0x3D3A41, 0x565A66
local OJO, FACETA, REFLEJO = 0x2C3846, 0x40516A, 0xC4D6E6
local AMBAR, CUERO = 0xA8743A, 0x6B4526
local VENTANA = 0.45 -- segundos en los que esquiva
local SOMBRA = Color3.fromRGB(43, 41, 46)

-- el piso de "p", sin treparse a muros altos
local function piso(A, u, p)
	local a, b = A.suelo(p), A.pies(u)
	return if math.abs(a.Y - b.Y) > 7 then Vector3.new(p.X, b.Y, p.Z) else a
end
local function derecha(m) return Vector3.new(-m.Z, 0, m.X) end
-- lugar pegado a "v" (o a "centro"), del lado por el que ella llega, un poco de costado
local function junto(A, u, v, centro, lado)
	local d = A.plano(A.pos(u) - centro)
	d = if d.Magnitude > 0.5 then d.Unit else -A.mira(u)
	d = (d + derecha(d) * 0.7 * lado).Unit
	return piso(A, u, centro + d * (A.radio(v) + A.radio(u) * 0.9 + 1))
end
local function otroLado(u)
	u.mem.lado = -(u.mem.lado or 1)
	return u.mem.lado
end

return {
	nombre = "Hormiga de ojos gigantes", cientifico = "Gigantiops destructor", rol = "Cazadora",
	lema = "Ya vio tu mordida antes de que la dieras.",
	real = "Vive en la Amazonia y tiene los ojos más grandes de todas las hormigas. Caza sola y de día, guiándose con la vista. Es de las pocas hormigas que brincan, y mece el abdomen para llegar más lejos.",
	stats = { vida = 0.92, dano = 1.15, velocidad = 1.18, espera = 0.95 },
	salto = 1.7,
	crece = { Cabeza = { 1, 1.02, 1.05, 1.08 } },
	articulaciones = {
		Cabeza = { 0, 2.1, -1.2 }, Gaster = { 0, 1.75, 1.4 }, Cola = { 0, 1.85, 2.65 },
		MandibulaD = { 0.24, 1.62, -2.45 }, AntenaD = { 0.16, 2.0, -2.5 },
	},
	modelo = {
		-- tórax delgado, con cintura a la mitad
		{ "Torax", "caja", 0.62, 0.6, 1.8, 0, 1.8, 0, NEGRO },
		{ "Torax", "caja", 0.86, 0.72, 0.74, 0, 1.96, -0.6, CARBON, rx = -10 },
		{ "Torax", "caja", 0.6, 0.2, 0.56, 0, 2.36, -0.58, GRIS, rx = -10 },
		{ "Torax", "caja", 0.7, 0.66, 0.66, 0, 1.9, 0.56, CARBON, rx = 14 },
		{ "Torax", "caja", 0.44, 0.16, 0.44, 0, 2.24, 0.48, GRIS, rx = 14 },
		{ "Torax", "caja", 0.3, 0.34, 0.5, 0, 2.02, -1.12, NEGRO },
		{ "Torax", "caja", 0.46, 0.62, 0.18, 0, 1.86, 1.1, GRIS, rx = -8 },
		{ "Torax", "caja", 0.24, 0.24, 0.46, 0, 1.62, 1.24, NEGRO },
		-- cabeza: casi puro ojo
		{ "Cabeza", "caja", 0.92, 0.98, 1.16, 0, 2.08, -1.82, NEGRO },
		{ "Cabeza", "caja", 0.5, 0.2, 0.96, 0, 2.62, -1.8, CARBON },
		{ "Cabeza", "caja", 0.6, 0.44, 0.34, 0, 1.76, -2.42, CARBON, rx = -10 },
		{ "Cabeza", "caja", 0.28, 0.12, 0.3, 0, 2.02, -2.46, GRIS },
		{ "Cabeza", "caja", 0.56, 1.04, 1.2, 0.62, 2.18, -1.9, OJO, esp = true, ry = -8 },
		{ "Cabeza", "caja", 0.5, 0.8, 1.42, 0.62, 2.18, -1.9, OJO, esp = true, ry = -8 },
		{ "Cabeza", "caja", 0.7, 0.8, 0.96, 0.62, 2.18, -1.9, FACETA, esp = true, ry = -8 },
		{ "Cabeza", "caja", 0.44, 1.18, 0.86, 0.62, 2.18, -1.9, FACETA, esp = true, ry = -8 },
		{ "Cabeza", "caja", 0.1, 0.26, 0.3, 0.98, 2.42, -2.14, REFLEJO, esp = true, ry = -8 },
		{ "Cabeza", "caja", 0.1, 0.12, 0.14, 0.95, 2.1, -1.72, REFLEJO, esp = true, ry = -8 },
		{ "Cabeza", "caja", 0.24, 0.24, 0.1, 0.62, 2.42, -2.62, REFLEJO, esp = true, ry = -8 },
		{ "MandibulaD", "linea", 0.24, 1.62, -2.45, 0.36, 1.5, -2.8, 0.18, CUERO, esp = true },
		{ "MandibulaD", "linea", 0.36, 1.5, -2.8, 0.06, 1.44, -3.12, 0.14, AMBAR, esp = true },
		{ "AntenaD", "linea", 0.16, 2.0, -2.5, 0.42, 2.5, -3.16, 0.11, CARBON, esp = true },
		{ "AntenaD", "linea", 0.42, 2.5, -3.16, 0.7, 2.0, -4.0, 0.1, CUERO, esp = true },
		{ "AntenaD", "linea", 0.7, 2.0, -4.0, 0.76, 1.86, -4.22, 0.12, AMBAR, esp = true },
		-- abdomen chico en gota, levantado, con pelitos claros
		{ "Gaster", "caja", 0.82, 0.76, 0.5, 0, 1.76, 1.74, NEGRO },
		{ "Gaster", "caja", 1.16, 1.02, 0.78, 0, 1.86, 2.26, CARBON },
		{ "Gaster", "caja", 0.8, 0.18, 0.66, 0, 2.42, 2.24, BRILLO },
		{ "Gaster", "caja", 1.18, 1.04, 0.08, 0, 1.86, 2.5, GRIS },
		{ "Cola", "caja", 0.96, 0.84, 0.44, 0, 1.88, 2.84, NEGRO },
		{ "Cola", "caja", 0.98, 0.86, 0.08, 0, 1.88, 2.92, GRIS },
		{ "Cola", "caja", 0.6, 0.54, 0.36, 0, 1.88, 3.2, CARBON },
		{ "Cola", "caja", 0.22, 0.22, 0.24, 0, 1.86, 3.46, AMBAR },
		-- patas de zanco; las de atrás larguísimas, de brincadora
		{ "PataD1", "linea", 0.34, 1.75, -0.6, 1.35, 2.7, -1.25, 0.2, CARBON, esp = true },
		{ "PataD1", "linea", 1.35, 2.7, -1.25, 2.0, 0.9, -2.0, 0.13, NEGRO, esp = true },
		{ "PataD1", "linea", 2.0, 0.9, -2.0, 2.35, 0.1, -2.5, 0.09, CUERO, esp = true },
		{ "PataD2", "linea", 0.34, 1.75, 0.0, 1.6, 2.75, 0.05, 0.2, CARBON, esp = true },
		{ "PataD2", "linea", 1.6, 2.75, 0.05, 2.4, 0.9, 0.2, 0.13, NEGRO, esp = true },
		{ "PataD2", "linea", 2.4, 0.9, 0.2, 2.85, 0.1, 0.3, 0.09, CUERO, esp = true },
		{ "PataD3", "linea", 0.34, 1.75, 0.55, 1.45, 3.2, 1.65, 0.26, CARBON, esp = true },
		{ "PataD3", "linea", 1.45, 3.2, 1.65, 2.2, 0.95, 3.1, 0.15, NEGRO, esp = true },
		{ "PataD3", "linea", 2.2, 0.95, 3.1, 2.6, 0.1, 3.75, 0.1, CUERO, esp = true },
	},

	pasiva = { nombre = "Todo lo ve", texto = "Sus ojos miran hasta para atrás: morderla por la espalda no hace daño extra. A menos de 18 studs descubre a las que se esconden." },
	alPulso = function(A, u)
		for _, v in A.enemigos(u, A.pos(u), 18) do
			if A.tiene(v, "invisible") then
				A.quitar(v, "invisible")
				A.fxPropio(u, "ojos", { modelo = u.modelo })
				A.texto(v, "¡TE VEO!", Color3.fromRGB(196, 214, 230))
			end
		end
	end,
	alRecibir = function(A, u, atacante, n, opc)
		if os.clock() < (u.mem.esquiva or 0) then
			if not u.mem.contra then
				A.texto(u, "¡LO VIO VENIR!", Color3.fromRGB(196, 214, 230))
				A.sonido("alas", u, 1.8)
				A.fxPropio(u, "ojos", { modelo = u.modelo })
			end
			u.mem.contra = atacante
			return 0
		end
		return if opc.porAtras then n / 1.25 else n -- lo mismo que Config.ESPALDA
	end,

	poses = {
		-- se encoge, estira las patas de atrás y mece el abdomen hacia el frente, como la de verdad
		brinco = {
			{ 0, Cuerpo = { 0, -0.6, 0.1, 4, 0, 0 }, Patas3 = { 0, 20, 14 } },
			{ 0.07, Cuerpo = { 0, 0.1, 0, 20, 0, 0 }, Patas3 = { 0, 45, -30 }, Patas1 = { 0, -20, 30 }, Gaster = { -30, 0, 0 } },
			{ 0.2, Cuerpo = { 0, 0.3, 0, 8, 0, 0 }, Patas = { 0, 0, -28 }, Gaster = { 62, 0, 0 }, Cola = { 26, 0, 0 }, Antenas = { 30, 0, 0 } },
			{ 0.34, Cuerpo = { 0, -0.6, 0, -4, 0, 0 }, Patas = { 0, 0, 18 }, Gaster = { 10, 0, 0 } },
			{ 0.55 },
		},
		-- cae con la cara por delante y pellizca
		clavada = {
			{ 0, Cuerpo = { 0, -0.5, 0.2, 6, 0, 0 }, Patas3 = { 0, 20, 14 } },
			{ 0.08, Cuerpo = { 0, 0.4, 0, 16, 0, 0 }, Patas3 = { 0, 45, -30 }, Gaster = { 60, 0, 0 }, Cola = { 25, 0, 0 }, Mandibulas = 55 },
			{ 0.24, Cuerpo = { 0, 0.5, -0.4, -26, 0, 0 }, Cabeza = { 18, 0, 0 }, Gaster = { -35, 0, 0 }, Mandibulas = 60, Patas = { 0, 0, 22 } },
			{ 0.32, Cuerpo = { 0, -0.3, -1, -12, 0, 0 }, Cabeza = { -20, 0, 0 }, Mandibulas = -5 },
			{ 0.55 },
		},
		-- se alza sobre las patas y voltea a todos lados
		mirada = {
			{ 0 },
			{ 0.1, Cuerpo = { 0, 0.5, 0.2, 14, 0, 0 }, Cabeza = { 0, 32, 8 }, Antenas = { 35, 0, 0 } },
			{ 0.24, Cuerpo = { 0, 0.6, 0.2, 14, 0, 0 }, Cabeza = { 0, -32, -8 }, Antenas = { 35, 0, 0 } },
			{ 0.36, Cuerpo = { 0, 0.5, 0.2, 10, 0, 0 }, Cabeza = { 6, 0, 0 }, Antenas = { 35, 0, 0 } },
			{ 0.45, Cuerpo = { 0, -0.6, 0.3, 4, 0, 0 }, Cabeza = { 0, 0, 0 }, Patas3 = { 0, 20, 14 } },
			{ 0.6 },
		},
	},

	habilidades = {
		{ nombre = "Lo vi venir", texto = "Brinca a un lado o hacia atrás. Si le tiran un golpe en ese instante, lo esquiva y regresa volando por la que falló: 30 / 42 / 56 de daño, la marca, y puede volver a brincar casi de inmediato.",
			espera = 6.5, carga = 0, rango = 14,
			-- la bot también "ve": brinca cuando la otra está cargando algo o ya le toca morder
			cuando = function(A, u)
				local b = u.blanco
				if not b then return false end
				if os.clock() < (b.usando or 0) then return true end
				return (b.proxima or 0) - os.clock() < 0.3 and A.azar:NextNumber() < 0.3
			end,
			usar = function(A, u, n)
				local m, vel = A.mira(u), A.plano(u.raiz.AssemblyLinearVelocity)
				local der = derecha(m)
				local costado, avance = vel:Dot(der), vel:Dot(m)
				local dir
				if math.abs(costado) > 6 and math.abs(costado) > math.abs(avance) then dir = der * math.sign(costado)
				elseif avance < -6 then dir = -m
				else dir = (der * otroLado(u) - m * 0.45).Unit end
				local t = 0.36
				u.mem.contra, u.mem.esquiva = nil, os.clock() + VENTANA
				A.estado(u, "firme", VENTANA, 1, u)
				A.pose(u, "brinco")
				A.sonido("alas", u, 2)
				A.fxPropio(u, "hoja", { pos = A.pies(u), s = A.escala(u) })
				A.saltar(u, piso(A, u, A.pos(u) + dir * (9 + 2 * n)), t)
				if not A.esperar(u, VENTANA) then return end
				local v = u.mem.contra
				u.mem.contra = nil
				if not v or not A.viva(v) or (A.pos(v) - A.pos(u)).Magnitude > 45 then return end
				-- la que falló quedó abierta: regresa por ella
				local centro, tt = A.pos(v), 0.32
				A.mirar(u, centro)
				A.fx("aviso", { pos = A.suelo(centro), radio = 4 + A.radio(v), dura = tt, color = Color3.fromRGB(196, 214, 230) })
				A.pose(u, "clavada")
				A.fx("estela", { modelo = u.modelo, color = SOMBRA, dura = tt })
				A.ocupar(u, tt)
				A.saltar(u, junto(A, u, v, centro, otroLado(u)), tt)
				if not A.esperar(u, tt) or not A.viva(v) then return end
				if A.plano(A.pos(v) - centro).Magnitude < 5 + A.radio(v) then
					A.danar(u, v, ({ 30, 42, 56 })[n], "CONTRAGOLPE")
					A.estado(v, "marcada", 4, 0.2, u)
					A.fx("tajo", { modelo = u.modelo, color = Color3.fromRGB(196, 214, 230) })
					A.sonido("morder", u, 1.4)
					-- acertar premia: el brinco regresa pronto
					local pronto = os.clock() + 1.2
					if (u.esperas[1] or 0) > pronto then
						u.esperas[1] = pronto
						if u.jugador then u.jugador:SetAttribute("LabEspera1", workspace:GetServerTimeNow() + 1.2) end
					end
				end
			end },
		{ nombre = "De hoja en hoja", texto = "Clava la vista, ve a dónde va cada enemiga y brinca a donde VA a estar: 3 / 4 brincos de 24 / 32 (repetir en la misma pega menos). Quien frene o cambie de rumbo, se salva.",
			espera = 15, carga = 0.45, pose = "mirada", rango = 24,
			aviso = function(A, u, n)
				A.sonido("aviso", u, 1.7)
				A.fxPropio(u, "ojos", { modelo = u.modelo })
				local lista = A.enemigos(u, A.pos(u), 24 + n * 3)
				for i = 1, math.min(n + 1, #lista) do
					local v = lista[i]
					A.fxPropio(u, "rumbo", { de = A.pies(v), a = A.suelo(A.pos(v) + A.plano(v.raiz.AssemblyLinearVelocity) * 0.7), r = A.radio(v) })
				end
			end,
			usar = function(A, u, n)
				local brincos, dano = n + 1, ({ 0, 24, 32 })[n]
				local lista = A.enemigos(u, A.pos(u), 24 + n * 3)
				if #lista == 0 then return false end
				-- primero la que tenga marcada por el contragolpe
				table.sort(lista, function(a, b)
					local x, y = A.tiene(a, "marcada") ~= nil, A.tiene(b, "marcada") ~= nil
					if x ~= y then return x end
					return (A.pos(a) - A.pos(u)).Magnitude < (A.pos(b) - A.pos(u)).Magnitude
				end)
				while #lista > brincos do table.remove(lista) end
				local veces = {}
				for i = 1, brincos do
					local v = lista[(i - 1) % #lista + 1]
					if not A.viva(v) then continue end
					local lejos = (A.pos(v) - A.pos(u)).Magnitude
					if lejos > 45 then continue end
					local t = math.clamp(lejos / 70, 0.28, 0.45)
					local rumbo = A.plano(v.raiz.AssemblyLinearVelocity)
					if rumbo.Magnitude > 40 then rumbo = rumbo.Unit * 40 end
					local centro = A.pos(v) + rumbo * t
					A.mirar(u, centro)
					A.ocupar(u, t + 0.2)
					A.estado(u, "firme", t + 0.1, 1, u)
					A.fx("aviso", { pos = A.suelo(centro), radio = 3 + A.radio(v), dura = t, color = Color3.fromRGB(196, 214, 230) })
					A.pose(u, "clavada", 0.32 / t)
					A.fx("estela", { modelo = u.modelo, color = SOMBRA, dura = t })
					local cae = junto(A, u, v, centro, otroLado(u))
					A.saltar(u, cae, t)
					if not A.esperar(u, t) then return end
					A.fxPropio(u, "hoja", { pos = cae, s = A.escala(u) })
					A.sonido("caida", u, 1.6)
					if A.viva(v) and A.plano(A.pos(v) - centro).Magnitude < 3 + A.radio(v) then
						A.danar(u, v, dano * (if veces[v] then 0.4 else 1), "BRINCO", { empuje = 0 })
						A.sonido("morder", u, 1.5)
						veces[v] = true
					else
						A.texto(u, "falló", Color3.fromRGB(170, 170, 175))
					end
					if not A.esperar(u, 0.1) then return end
				end
			end },
	},

	fx = {
		-- un destello en cada ojo
		ojos = function(C, p)
			local r = C.raiz(p.modelo)
			if not r then return end
			local s = p.modelo:GetAttribute("Escala") or 1
			for _, l in { -1, 1 } do
				for i = 0, 1 do
					local q = C.pieza({ Size = Vector3.new(0.12, 0.12, 0.12) * s, Color = Color3.fromRGB(226, 238, 248), Material = Enum.Material.Neon })
					C.cuadros(0.35, function(k)
						local f = math.sin(k * math.pi)
						q.Size = Vector3.new(0.12, 0.12 + 1.5 * f, 0.12) * s
						q.CFrame = r.CFrame * CFrame.new(1.12 * l * s, 0.95 * s, -2.3 * s) * CFrame.Angles(i * math.pi / 2 + k * 0.8, 0, 0)
					end, function() q:Destroy() end)
				end
			end
		end,
		-- huellitas hacia donde va la enemiga, como si las leyera antes de que las pise
		rumbo = function(C, p)
			local d = p.a - p.de
			local n = math.clamp(math.floor(d.Magnitude / 1.6), 0, 14)
			for i = 1, n do
				task.delay(i * 0.02, function()
					local lado = if i % 2 == 0 then 0.6 else -0.6
					local cf = CFrame.lookAt(p.de, p.a) * CFrame.new(lado, 0.12, -d.Magnitude * i / n)
					local q = C.pieza({ Size = Vector3.new(0.35, 0.1, 0.8), CFrame = cf, Color = Color3.fromRGB(226, 238, 248) }, 0.8)
					C.tween(q, 0.75, { Transparency = 1 }, "Quad", "In")
				end)
			end
			for i = 1, 4 do -- cuatro esquinas que se cierran sobre la presa
				local a = i * math.pi / 2 + math.pi / 4
				local lejos = Vector3.new(math.cos(a), 0, math.sin(a)) * (p.r + 5)
				local q = C.pieza({ Size = Vector3.new(1.4, 0.12, 0.3), CFrame = CFrame.new(p.a + lejos + Vector3.new(0, 0.15, 0)) * CFrame.Angles(0, -a + math.pi / 2, 0), Color = Color3.fromRGB(226, 238, 248) }, 0.8)
				C.tween(q, 0.35, { CFrame = CFrame.new(p.a + lejos.Unit * (p.r + 0.8) + Vector3.new(0, 0.15, 0)) * CFrame.Angles(0, -a + math.pi / 2, 0) }, "Back", "Out")
				C.tween(q, 0.75, { Transparency = 1 }, "Quad", "In")
			end
		end,
		-- la hoja seca que pisa: se hunde, rebota y se va
		hoja = function(C, p)
			local s = p.s
			local giro = CFrame.Angles(0, C.azar:NextNumber(0, 6.28), 0)
			local verde = C.azar:NextNumber() < 0.5
			local color = if verde then Color3.fromRGB(46, 70, 18) else Color3.fromRGB(92, 52, 14)
			local partes = { { Vector3.new(1.5, 0.1, 1.7), 0, color }, { Vector3.new(1.1, 0.11, 2.5), 0.01, color }, { Vector3.new(0.6, 0.12, 3.2), 0.02, color }, { Vector3.new(0.13, 0.13, 3.9), 0.05, Color3.fromRGB(58, 40, 20) } }
			for _, x in partes do
				local q = C.pieza({ Size = x[1] * s, Color = x[3] })
				C.cuadros(0.9, function(k)
					local baja = math.sin(math.min(1, k * 3) * math.pi) * 0.25
					q.CFrame = CFrame.new(p.pos + Vector3.new(0, 0.35 + x[2] - baja, 0)) * giro * CFrame.Angles(math.sin(k * 14) * 0.16 * (1 - k), 0, math.cos(k * 11) * 0.1 * (1 - k))
					q.Transparency = math.max(0, k * 3 - 2)
				end, function() q:Destroy() end)
			end
		end,
	},
}
