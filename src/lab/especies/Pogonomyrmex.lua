-- Cosechadora de Maricopa: avienta la arena de su barba y pica una sola vez, con el reloj corriendo.
local ROJO, TEJA, NARANJA, OSCURO = 0xA33E1D, 0x8A3018, 0xC4592B, 0x4A1B0F
local SURCO, BARBA, GRANO, GRANO2 = 0x7A2A14, 0xE0B878, 0xD9BC84, 0xC2A067
local ARENA, ARENA2 = Color3.fromRGB(217, 188, 132), Color3.fromRGB(194, 160, 103)
local TOPE = 3 -- puños de arena que le caben en la barba
local CUENTA = 5 -- segundos que tarda el veneno
local VENENO = Color3.fromRGB(205, 60, 95)

local function arena(A, u, n)
	u.mem.arena = math.clamp(n, 0, TOPE)
	for i = 1, TOPE do A.mostrar(u, "Arena" .. i, u.mem.arena + 0.01 >= i) end
	A.recurso(u, "Arena en la barba", math.floor(u.mem.arena + 0.01), TOPE, ARENA)
end
local function sinEsperas(u) return u.jugador ~= nil and u.jugador:GetAttribute("LabSinEsperas") == true end

-- el veneno corre solo aunque la que picó se aleje o muera
local function correrVeneno(A, u, v, n)
	local mem = v.mem
	if mem.maricopa then mem.maricopa.resta -= 1 return end -- ya traía: solo se apura
	local c = { resta = CUENTA, limpia = 0 }
	mem.maricopa = c
	A.estado(v, "veneno", CUENTA + 3, 2, u)
	A.fxPropio(u, "cuenta", { modelo = v.modelo, n = c.resta })
	task.spawn(function()
		local reloj, vida, dicho = 0, v.hum.Health, c.resta
		local function curada(texto)
			mem.maricopa = nil
			A.quitar(v, "veneno")
			A.texto(v, texto, Color3.fromRGB(140, 240, 140))
			A.sonido("adn", v, 1.2)
		end
		while c.resta > 0 do
			task.wait(0.2)
			if not A.viva(v) or v.mem ~= mem then return end
			if not A.tiene(v, "veneno") or v.hum.Health > vida + 8 then curada("¡SE CURÓ!") return end
			vida = v.hum.Health
			-- las hormigas se lamen unas a otras: pegada a una compañera, le limpian la herida
			if A.aliadas(v, A.pos(v), 3)[1] then
				c.limpia += 0.2
				A.fx("aura", { modelo = v.modelo, color = Color3.fromRGB(150, 230, 150), n = 2, dura = 0.2 })
				if c.limpia >= 1.6 then curada("¡LA LIMPIARON!") return end
			end
			reloj += 0.2
			if reloj >= 0.99 then reloj -= 1 c.resta -= 1 end
			if c.resta > 0 and c.resta ~= dicho then
				dicho = c.resta
				A.fxPropio(u, "cuenta", { modelo = v.modelo, n = c.resta })
				A.sonido("golpe", v, 0.5 + (CUENTA - c.resta) * 0.12) -- latido que se acelera
			end
		end
		mem.maricopa = nil
		A.quitar(v, "veneno")
		A.fxPropio(u, "cuenta", { modelo = v.modelo, n = 0 })
		A.sonido("herida", v, 0.6)
		A.estado(v, "aturdida", 0.9, 1, u)
		A.danar(u, v, ({ 0, 46, 62 })[n], "VENENO", { empuje = 0, perfora = true })
	end)
end

-- el puño cae: ciega y deja un montoncito que estorba
local function caer(A, u, n, pos)
	local p, r = A.suelo(pos), 4 + n * 0.8
	if p.Y > pos.Y + 3 then p = pos end -- pegó de lado en un muro: ahí se queda
	A.fx("estallido", { pos = p + Vector3.new(0, 1, 0), n = 20, color = { ARENA, ARENA2 }, fuerza = 20, tam = 0.45, dura = 0.6 })
	A.fx("anillo", { pos = p, radio = r, color = ARENA, neon = false, alto = 1.2, tam = 0.5 })
	A.sonido("romper", p, 1.5)
	for _, v in A.enemigos(u, p, r) do
		A.danar(u, v, ({ 14, 19, 26 })[n], "ARENA", { empuje = 0 })
		A.estado(v, "debil", 2.5, 0.4, u)
		A.estado(v, "silenciada", 1, 1, u)
		A.fxPropio(u, "ciega", { modelo = v.modelo, dura = 2.2 })
		-- arena en la herida: el reloj del veneno se adelanta
		local c = v.mem and v.mem.maricopa
		if c then
			c.resta -= 1
			A.texto(v, "¡ARENA EN LA HERIDA!", ARENA)
		end
	end
	A.charco(u, { pos = p, radio = r, dura = 3, color = ARENA2, alfa = 0.25, enemiga = function(v) A.estado(v, "lenta", 0.7, 0.3, u) end })
end

return {
	nombre = "Cosechadora de Maricopa", cientifico = "Pogonomyrmex maricopa", rol = "Tiradora",
	lema = "Te ciega con arena, te pica una vez y se sienta a contar.",
	real = "Vive en los desiertos de Arizona y el norte de México. Cosecha semillas y acarrea arena con la barba de pelos que tiene bajo la cabeza. Su veneno está entre los más tóxicos que se han medido en un insecto.",
	stats = { vida = 0.92, dano = 0.85, velocidad = 0.97, espera = 1.05 },
	lejos = 22,
	crece = { Cabeza = { 0.98, 1.02, 1.08, 1.14 } },
	articulaciones = {
		Cabeza = { 0, 1.85, -1.15 }, Gaster = { 0, 1.6, 1.85 }, Cola = { 0, 1.6, 3.0 },
		MandibulaD = { 0.42, 1.55, -2.5 }, AntenaD = { 0.3, 2.05, -2.5 },
	},
	padres = { Arena1 = "Cabeza", Arena2 = "Cabeza", Arena3 = "Cabeza" },
	modelo = {
		-- tórax corto y jorobado
		{ "Torax", "caja", 0.84, 0.74, 1.6, 0, 1.7, 0, TEJA },
		{ "Torax", "caja", 1.08, 0.86, 0.86, 0, 1.92, -0.5, ROJO, rx = -8 },
		{ "Torax", "caja", 0.76, 0.2, 0.6, 0, 2.4, -0.48, NARANJA, rx = -8 },
		{ "Torax", "caja", 0.82, 0.64, 0.66, 0, 1.84, 0.46, ROJO, rx = 16 },
		{ "Torax", "caja", 0.46, 0.44, 0.44, 0, 1.84, -1.06, OSCURO },
		-- cintura de dos nudos (de las que pican)
		{ "Torax", "caja", 0.28, 0.28, 0.5, 0, 1.5, 0.98, OSCURO },
		{ "Torax", "caja", 0.48, 0.58, 0.34, 0, 1.68, 1.22, ROJO, rx = 10 },
		{ "Torax", "caja", 0.62, 0.52, 0.34, 0, 1.6, 1.62, NARANJA },
		-- cabeza cuadrada y grandota, rayada a lo largo
		{ "Cabeza", "caja", 1.56, 1.18, 1.34, 0, 1.94, -1.86, ROJO },
		{ "Cabeza", "caja", 1.66, 0.9, 1.0, 0, 1.96, -1.78, TEJA },
		{ "Cabeza", "caja", 1.3, 0.14, 1.16, 0, 2.56, -1.84, NARANJA },
		{ "Cabeza", "caja", 0.08, 0.08, 1.12, 0.18, 2.62, -1.84, SURCO, esp = true },
		{ "Cabeza", "caja", 0.08, 0.08, 1.12, 0.46, 2.62, -1.84, SURCO, esp = true },
		{ "Cabeza", "caja", 0.08, 0.62, 0.08, 0.2, 2.18, -2.54, SURCO, esp = true },
		{ "Cabeza", "caja", 0.08, 0.62, 0.08, 0.5, 2.18, -2.54, SURCO, esp = true },
		{ "Cabeza", "caja", 1.0, 0.3, 0.2, 0, 1.66, -2.56, NARANJA },
		{ "Cabeza", "caja", 0.12, 0.28, 0.32, 0.83, 2.1, -2.0, 0x140A08, esp = true },
		-- mandíbulas anchas de romper semillas
		{ "MandibulaD", "linea", 0.42, 1.55, -2.5, 0.6, 1.48, -2.86, 0.36, OSCURO, esp = true },
		{ "MandibulaD", "linea", 0.6, 1.48, -2.86, 0.16, 1.44, -3.2, 0.3, OSCURO, esp = true },
		{ "AntenaD", "linea", 0.3, 2.05, -2.5, 1.0, 2.7, -2.7, 0.14, TEJA, esp = true },
		{ "AntenaD", "linea", 1.0, 2.7, -2.7, 1.25, 2.2, -3.55, 0.13, NARANJA, esp = true },
		-- psamóforo: la barba de pelos largos, curvada hacia el frente
		{ "Cabeza", "linea", 0.12, 1.38, -1.4, 0.14, 0.7, -1.74, 0.11, BARBA, esp = true },
		{ "Cabeza", "linea", 0.14, 0.7, -1.74, 0.12, 0.66, -2.6, 0.1, BARBA, esp = true },
		{ "Cabeza", "linea", 0.4, 1.38, -1.5, 0.46, 0.76, -1.88, 0.11, BARBA, esp = true },
		{ "Cabeza", "linea", 0.46, 0.76, -1.88, 0.42, 0.74, -2.76, 0.1, BARBA, esp = true },
		{ "Cabeza", "linea", 0.7, 1.4, -1.6, 0.8, 0.88, -2.0, 0.11, BARBA, esp = true },
		{ "Cabeza", "linea", 0.8, 0.88, -2.0, 0.74, 0.88, -2.86, 0.1, BARBA, esp = true },
		-- la carga de arena: tres montoncitos que se van gastando
		{ "Arena1", "caja", 0.62, 0.5, 0.7, 0, 1.08, -2.14, GRANO, ry = 12 },
		{ "Arena2", "caja", 0.46, 0.44, 0.6, 0.48, 1.12, -2.24, GRANO2, ry = -14 },
		{ "Arena3", "caja", 0.46, 0.44, 0.6, -0.48, 1.12, -2.24, GRANO2, ry = 20 },
		-- abdomen liso y redondo, más claro que la cabeza
		{ "Gaster", "caja", 1.0, 0.84, 0.5, 0, 1.62, 2.06, ROJO },
		{ "Gaster", "caja", 1.5, 1.24, 0.94, 0, 1.7, 2.6, NARANJA },
		{ "Gaster", "caja", 1.2, 1.44, 0.7, 0, 1.7, 2.58, ROJO },
		{ "Gaster", "caja", 0.7, 0.1, 0.5, 0, 2.44, 2.54, 0xDB7A48 },
		{ "Cola", "caja", 1.24, 1.02, 0.46, 0, 1.66, 3.22, ROJO },
		{ "Cola", "caja", 0.8, 0.66, 0.36, 0, 1.6, 3.56, TEJA },
		{ "Cola", "caja", 0.36, 0.32, 0.24, 0, 1.54, 3.8, OSCURO },
		{ "Cola", "linea", 0, 1.52, 3.86, 0, 1.4, 4.3, 0.1, 0x2A0E08 },
		-- patas fuertes de caminar en arena caliente
		{ "PataD1", "linea", 0.42, 1.6, -0.55, 1.45, 2.4, -1.2, 0.26, ROJO, esp = true },
		{ "PataD1", "linea", 1.45, 2.4, -1.2, 2.2, 0.1, -2.1, 0.17, TEJA, esp = true },
		{ "PataD2", "linea", 0.42, 1.6, 0.0, 1.6, 2.45, 0.05, 0.26, ROJO, esp = true },
		{ "PataD2", "linea", 1.6, 2.45, 0.05, 2.55, 0.1, 0.2, 0.17, TEJA, esp = true },
		{ "PataD3", "linea", 0.42, 1.6, 0.5, 1.5, 2.5, 1.35, 0.26, ROJO, esp = true },
		{ "PataD3", "linea", 1.5, 2.5, 1.35, 2.4, 0.1, 2.7, 0.17, TEJA, esp = true },
	},

	pasiva = { nombre = "Barba de arena", texto = "Carga hasta 3 puños de arena en la barba y los va juntando sola: uno cada 4 s, o cada segundo y medio si se queda quieta escarbando." },
	alNacer = function(A, u) arena(A, u, TOPE) end,
	alPulso = function(A, u)
		if u.mem.arena >= TOPE then return end
		local quieta = A.plano(u.raiz.AssemblyLinearVelocity).Magnitude < 3
		if quieta then A.fx("polvo", { pos = A.frente(u, 2.5 * A.escala(u)), n = 2, fuerza = 6, tam = 0.35, color = ARENA }) end
		arena(A, u, u.mem.arena + (if quieta then 0.34 else 0.125))
	end,

	poses = {
		-- mete la cabeza, junta la arena con las patas y la avienta de un cabezazo hacia arriba
		arenazo = {
			{ 0 },
			{ 0.14, Cuerpo = { 0, -0.35, 0.3, -12, 0, 0 }, Cabeza = { -30, 0, 0 }, Patas1 = { 0, 38, 0 }, Gaster = { -14, 0, 0 } },
			{ 0.25, Cuerpo = { 0, -0.4, 0.5, -14, 0, 0 }, Cabeza = { -38, 0, 0 }, Patas1 = { 0, -30, 8 }, Gaster = { -18, 0, 0 } },
			{ 0.34, Cuerpo = { 0, 0.4, -0.7, 20, 0, 0 }, Cabeza = { 34, 0, 0 }, Patas1 = { 0, 30, 34 }, Mandibulas = 30, Gaster = { 10, 0, 0 } },
			{ 0.7 },
		},
		-- se levanta, se agarra con las mandíbulas y mete el abdomen por debajo, derecho al frente
		piquete = {
			{ 0 },
			{ 0.22, Cuerpo = { 0, 0.7, 0.7, 26, 0, 0 }, Cabeza = { 8, 0, 0 }, Mandibulas = 58, Patas1 = { 0, 25, 40 }, Gaster = { 30, 0, 0 } },
			{ 0.4, Cuerpo = { 0, 0.8, 0.5, 30, 0, 0 }, Cabeza = { 0, 0, 0 }, Mandibulas = 62, Patas1 = { 0, 25, 45 }, Gaster = { 62, 0, 0 }, Cola = { 26, 0, 0 } },
			{ 0.54, Cuerpo = { 0, 0.9, -0.9, 34, 0, 0 }, Cabeza = { -40, 0, 0 }, Mandibulas = -4, Patas1 = { 0, -20, 15 }, Gaster = { 100, 0, 0 }, Cola = { 44, 0, 0 } },
			{ 0.62, Cuerpo = { 0, 0.9, -1.1, 38, 0, 0 }, Cabeza = { -44, 0, 0 }, Mandibulas = -4, Patas1 = { 0, -20, 15 }, Gaster = { 118, 0, 0 }, Cola = { 52, 0, 0 } },
			{ 0.78, Cuerpo = { 0, 0.9, -0.9, 34, 0, 0 }, Cabeza = { -40, 0, 0 }, Mandibulas = -4, Gaster = { 104, 0, 0 }, Cola = { 46, 0, 0 } },
			{ 1.1 },
		},
	},

	habilidades = {
		{ nombre = "Puño de arena", texto = "Avienta un puño de su barba: 14 / 19 / 26 donde cae. Ciega 2.5 s (muerden 40 % más débil y no pueden usar habilidades 1 s) y deja arena que estorba.",
			espera = 1.6, carga = 0.32, pose = "arenazo", rango = 26,
			cuando = function(A, u) return u.mem.arena >= 0.99 end,
			aviso = function(A, u)
				A.sonido("cavar", u, 1.5)
				A.fx("polvo", { pos = A.frente(u, 2.4 * A.escala(u)), n = 6, fuerza = 9, tam = 0.4, color = ARENA })
			end,
			usar = function(A, u, n)
				if u.mem.arena < 0.99 and not sinEsperas(u) then
					A.texto(u, "sin arena", ARENA)
					return false
				end
				arena(A, u, u.mem.arena - 1)
				local p, ya = A.punto(u, 24 + n * 3), false
				local function cae(pos)
					if ya then return end
					ya = true
					caer(A, u, n, pos)
				end
				A.fx("cono", { pos = A.pos(u) + A.mira(u) * 2 * A.escala(u), dir = A.mira(u), largo = 8, grados = 30, n = 12, tam = 0.35, color = { ARENA, ARENA2 } })
				A.sonido("golpe", u, 1.7)
				A.tirar(u, { hacia = p + Vector3.new(0, 1, 0), vel = 62, g = 70, radio = 1.6, dura = 1.5, color = ARENA, tam = 0.7 * A.escala(u), rastro = true, alPegar = function(_, pos) cae(pos) end, alCaer = cae })
			end },
		{ nombre = "Piquete de Maricopa", texto = "Se prende y pica una sola vez. El veneno tarda 5 s: si la cuenta llega a cero, 46 / 62 de golpe y la aturde. Se salva si la curan o si se queda pegada a una compañera que la limpie. Cada puño de arena en la herida le quita un segundo.",
			espera = 14, carga = 0.4, pose = "piquete", rango = 9,
			cuando = function(A, u) return u.blanco ~= nil and not (u.blanco.mem and u.blanco.mem.maricopa) end,
			aviso = function(A, u, n)
				A.sonido("siseo", u, 1.3)
				A.fx("aviso", { pos = A.frente(u, 3.4 * A.escala(u)), radio = 4 + n, dura = 0.5, color = VENENO })
			end,
			usar = function(A, u, n)
				A.embestir(u, 5 + 2 * n, 0.14)
				if not A.esperar(u, 0.14) then return end
				local v = A.objetivo(u, 7 + 2 * n, 110)
				if not v or not v.mem then
					A.texto(u, "falló", Color3.fromRGB(190, 170, 160))
					return
				end
				A.sonido("aguijon", u, 0.8)
				A.fx("lazo", { a = u.modelo, b = v.modelo, color = VENENO, grosor = 0.25, dura = 0.25 })
				A.estado(v, "lenta", 1, 0.5, u)
				if A.danar(u, v, ({ 0, 12, 16 })[n], "PIQUETE", { empuje = 0 }) > 0 and A.viva(v) then correrVeneno(A, u, v, n) end
			end },
	},

	fx = {
		-- granos dando vueltas frente a los ojos de la cegada
		ciega = function(C, p)
			local s = p.modelo:GetAttribute("Escala") or 1
			for i = 1, 9 do
				local q = C.pieza({ Size = Vector3.one * C.azar:NextNumber(0.25, 0.5) * s, Color = if i % 2 == 0 then ARENA else ARENA2 })
				local a, alto, r = i / 9 * math.pi * 2, C.azar:NextNumber(0, 1.3), C.azar:NextNumber(0.9, 1.5)
				C.cuadros(p.dura, function(k)
					local raiz = C.raiz(p.modelo)
					if not raiz then error("ya no") end
					local g = a + k * 9
					q.CFrame = raiz.CFrame * CFrame.new(math.cos(g) * r * s, (alto + math.sin(g * 2) * 0.2) * s, (-1.9 + math.sin(g) * r * 0.8) * s) * CFrame.Angles(g, g, 0)
					q.Transparency = math.max(0, k * 4 - 3)
				end, function() q:Destroy() end)
			end
		end,
		-- el número sobre la cabeza y un latido en el piso. n = 0: llegó
		cuenta = function(C, p)
			local r = C.raiz(p.modelo)
			if not r then return end
			local s = p.modelo:GetAttribute("Escala") or 1
			local pos = r.Position
			if p.n > 0 then
				C.efectos.texto({ pos = pos + Vector3.new(0, 3 * s + 2.5, 0), texto = tostring(p.n), color = VENENO, tam = 24 + (6 - p.n) * 5 })
				C.efectos.anillo({ pos = pos - Vector3.new(0, 2 * s, 0), radio = 2.4 * s + (5 - p.n) * 0.5, color = VENENO, neon = false, dura = 0.4, alto = 0.4, tam = 0.35 })
			else
				C.efectos.estallido({ pos = pos, n = 22, color = { VENENO, Color3.fromRGB(120, 25, 50) }, fuerza = 24, tam = 0.5 * s, dura = 0.7 })
				C.temblar(1.2, pos)
			end
		end,
	},
}
