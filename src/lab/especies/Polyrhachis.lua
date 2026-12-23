-- Hormiga espinosa dorada: por detrás y por los lados es un puercoespín; de frente se le puede morder.
local NEGRO, CARBON, PARDO, HUESO = 0x18161A, 0x2A2629, 0x40281F, 0xCDB07A
local ORO, ORO2, ORO3, MIEL = 0xC58D2B, 0xE8BC4E, 0x8F601B, 0xF6DA86
-- la rodada, por forma: Soldado, Major, Supermajor
local DURA = 3 -- segundos
local VEL, GIRO = { 46, 44, 42 }, { 230, 195, 160 } -- studs por segundo, y grados por segundo que alcanza a girar (agarra y suelta la vuelta poco a poco)
local DANO, EMPUJE = { 16, 22, 30 }, { 36, 42, 54 }
local GRADUAL = 1.2 -- lo que tarda en agarrar vuelo con el arranque gradual (se cambia en el panel)

-- de 1 (enfrente) a -1 (atrás): de qué lado de u está "otra"
local function lado(A, u, otra)
	local d = A.plano(A.pos(otra) - A.pos(u))
	return if d.Magnitude < 0.1 then 1 else d.Unit:Dot(A.mira(u))
end

-- cuadro clave de la bola: cabeza y abdomen metidos bajo el pecho, espinas paradas, y el giro que lleva
local function bola(t, giro, alto)
	return { t, Cuerpo = { 0, alto or -0.15, 0, giro, 0, 0 }, Cabeza = { 0, -0.1, 0.75, -84, 0, 0 }, Gaster = { 0, 0.35, -1, 104, 0, 0 }, Cola = { 44, 0, 0 }, Antenas = { -60, 0, 0 }, PuaD1 = { 24, 0, 0 }, PuaI1 = { 24, 0, 0 }, PuaD2 = { 22, 0, 0 }, PuaI2 = { 22, 0, 0 }, PuaD3 = { -58, 0, 0 }, PuaI3 = { -58, 0, 0 }, Patas1 = { 0, -30, 55 }, Patas2 = { 0, 0, 62 }, Patas3 = { 0, 30, 55 } }
end
local rodar = { mantiene = true }
for i = 0, 36 do table.insert(rodar, bola(i * 0.1, -i * 100, if i % 2 == 0 then -0.15 else 0.1)) end

return {
	nombre = "Hormiga espinosa dorada", cientifico = "Polyrhachis ammon", rol = "Tanque",
	lema = "Se hace bola y arrolla todo lo que se atraviesa.",
	real = "Es de Australia y su abdomen brilla por un vello dorado. Del tórax y de la cintura le salen espinas largas y curvas que estorban a quien quiera morderla. No tiene aguijón: dobla el abdomen por debajo del cuerpo y rocía ácido fórmico hacia el frente.",
	stats = { vida = 1.06, dano = 0.84, velocidad = 1.04 },
	crece = { Pua = { 0.8, 1, 1.18, 1.35 }, Cabeza = { 1, 1, 1.05, 1.08 } },
	articulaciones = {
		Cabeza = { 0, 1.95, -1.0 }, Gaster = { 0, 1.75, 1.5 }, Cola = { 0, 1.75, 2.8 },
		MandibulaD = { 0.28, 1.65, -2.3 }, AntenaD = { 0.28, 2.25, -2.1 },
		PuaD1 = { 0.45, 2.15, -0.5 }, PuaD2 = { 0.35, 2.15, 0.6 }, PuaD3 = { 0.28, 1.95, 1.2 },
	},
	modelo = {
		-- tórax alto y arqueado, con vello dorado en el lomo
		{ "Torax", "caja", 1.0, 0.8, 1.6, 0, 1.85, 0, NEGRO },
		{ "Torax", "caja", 1.16, 0.66, 0.74, 0, 2.02, -0.52, CARBON, rx = -10 },
		{ "Torax", "caja", 0.96, 0.44, 0.86, 0, 2.26, 0.0, CARBON },
		{ "Torax", "caja", 0.84, 0.6, 0.62, 0, 2.02, 0.62, NEGRO, rx = 24 },
		{ "Torax", "caja", 0.62, 0.1, 0.8, 0, 2.5, 0.0, ORO3 },
		{ "Torax", "caja", 0.7, 0.1, 0.5, 0, 2.4, -0.58, ORO3, rx = -10 },
		{ "Torax", "caja", 0.44, 0.4, 0.5, 0, 1.92, -1.05, NEGRO },
		-- nudo de la cintura, de donde salen las espinas que abrazan el abdomen
		{ "Torax", "caja", 0.66, 0.8, 0.32, 0, 1.86, 1.16, CARBON },
		{ "Torax", "caja", 0.34, 0.32, 0.5, 0, 1.6, 1.25, NEGRO },
		-- espinas: hombro, lomo y cintura; negras con la punta clara
		{ "PuaD1", "linea", 0.45, 2.15, -0.5, 0.8, 2.52, -0.7, 0.27, NEGRO, esp = true },
		{ "PuaD1", "linea", 0.8, 2.52, -0.7, 0.98, 2.68, -1.0, 0.17, PARDO, esp = true },
		{ "PuaD1", "linea", 0.98, 2.68, -1.0, 1.04, 2.72, -1.28, 0.08, HUESO, esp = true },
		{ "PuaD2", "linea", 0.35, 2.15, 0.6, 0.64, 2.78, 0.74, 0.38, NEGRO, esp = true },
		{ "PuaD2", "linea", 0.64, 2.78, 0.74, 0.88, 3.2, 1.0, 0.29, NEGRO, esp = true },
		{ "PuaD2", "linea", 0.88, 3.2, 1.0, 1.06, 3.48, 1.36, 0.2, PARDO, esp = true },
		{ "PuaD2", "linea", 1.06, 3.48, 1.36, 1.14, 3.6, 1.84, 0.09, HUESO, esp = true },
		{ "PuaD3", "linea", 0.28, 1.95, 1.2, 0.8, 2.3, 1.3, 0.34, NEGRO, esp = true },
		{ "PuaD3", "linea", 0.8, 2.3, 1.3, 1.18, 2.5, 1.6, 0.26, NEGRO, esp = true },
		{ "PuaD3", "linea", 1.18, 2.5, 1.6, 1.34, 2.54, 2.06, 0.18, PARDO, esp = true },
		{ "PuaD3", "linea", 1.34, 2.54, 2.06, 1.32, 2.46, 2.56, 0.09, HUESO, esp = true },
		-- cabeza redondeada con ojos saltones
		{ "Cabeza", "caja", 1.04, 0.92, 1.1, 0, 1.98, -1.7, NEGRO },
		{ "Cabeza", "caja", 1.16, 0.62, 0.74, 0, 2.0, -1.62, CARBON },
		{ "Cabeza", "caja", 0.76, 0.24, 0.8, 0, 2.44, -1.68, CARBON },
		{ "Cabeza", "caja", 0.72, 0.5, 0.3, 0, 1.78, -2.3, CARBON },
		{ "Cabeza", "caja", 0.24, 0.34, 0.36, 0.6, 2.18, -1.52, 0x5A3A22, esp = true },
		{ "Cabeza", "caja", 0.1, 0.14, 0.14, 0.7, 2.27, -1.6, HUESO, esp = true },
		{ "MandibulaD", "linea", 0.28, 1.65, -2.3, 0.44, 1.56, -2.72, 0.22, PARDO, esp = true },
		{ "MandibulaD", "linea", 0.44, 1.56, -2.72, 0.1, 1.52, -3.0, 0.17, NEGRO, esp = true },
		{ "AntenaD", "linea", 0.28, 2.25, -2.1, 0.95, 2.95, -2.35, 0.13, NEGRO, esp = true },
		{ "AntenaD", "linea", 0.95, 2.95, -2.35, 1.2, 2.6, -3.35, 0.11, PARDO, esp = true },
		-- abdomen: globo dorado con brillo arriba
		{ "Gaster", "caja", 1.36, 1.24, 0.5, 0, 1.75, 1.72, ORO3 },
		{ "Gaster", "caja", 1.84, 1.36, 1.1, 0, 1.78, 2.3, ORO },
		{ "Gaster", "caja", 1.5, 1.7, 0.96, 0, 1.8, 2.3, ORO },
		{ "Gaster", "caja", 1.1, 0.2, 0.92, 0, 2.66, 2.26, ORO2 },
		{ "Gaster", "caja", 1.88, 0.42, 1.14, 0, 2.3, 2.3, ORO2 },
		{ "Gaster", "caja", 0.44, 0.08, 0.36, -0.2, 2.79, 2.12, MIEL },
		{ "Cola", "caja", 1.6, 1.3, 0.46, 0, 1.75, 2.98, ORO },
		{ "Cola", "caja", 1.66, 0.38, 0.48, 0, 2.24, 2.98, ORO2 },
		{ "Cola", "caja", 1.62, 1.34, 0.1, 0, 1.75, 2.86, ORO3 },
		{ "Cola", "caja", 1.06, 0.86, 0.36, 0, 1.7, 3.34, ORO3 },
		{ "Cola", "caja", 0.4, 0.36, 0.24, 0, 1.62, 3.6, NEGRO },
		-- patas largas y negras
		{ "PataD1", "linea", 0.45, 1.7, -0.5, 1.5, 2.45, -1.2, 0.24, NEGRO, esp = true },
		{ "PataD1", "linea", 1.5, 2.45, -1.2, 2.3, 0.1, -2.3, 0.16, PARDO, esp = true },
		{ "PataD2", "linea", 0.45, 1.7, 0.05, 1.7, 2.5, 0.05, 0.24, NEGRO, esp = true },
		{ "PataD2", "linea", 1.7, 2.5, 0.05, 2.75, 0.1, 0.1, 0.16, PARDO, esp = true },
		{ "PataD3", "linea", 0.45, 1.7, 0.55, 1.6, 2.45, 1.3, 0.24, NEGRO, esp = true },
		{ "PataD3", "linea", 1.6, 2.45, 1.3, 2.6, 0.1, 2.6, 0.16, PARDO, esp = true },
	},
	pasiva = { nombre = "Espinas curvas", texto = "Por la espalda o por los lados está cubierta: no recibe daño extra y quien la muerde se clava 35 % del golpe. Su punto débil es la cara." },
	alRecibir = function(A, u, atacante, n, opc)
		if not opc.mordida then return n end
		if lado(A, u, atacante) > 0.4 and not u.mem.bola then return n end
		if opc.porAtras then n /= 1.5 end
		A.fxPropio(u, "pinchazo", { modelo = u.modelo, otra = atacante.modelo })
		if not u.mem.bola and os.clock() > (u.usando or 0) + 0.7 then A.pose(u, "erizar") end
		A.danar(u, atacante, n * 0.35, "ESPINAS", { empuje = 0, fijo = true })
		return n
	end,
	poses = {
		rodar = rodar,
		hacerseBola = { { 0 }, { 0.14, Cuerpo = { 0, 0.35, 0.6, 16, 0, 0 }, Cabeza = { 0, 0, 0, 14, 0, 0 } }, bola(0.34, 0, -0.4), bola(0.5, 0, -0.4), { 0.7 } },
		-- se abre de golpe y frena con las espinas y las patas clavadas
		desenrollar = { bola(0, 0, 0), { 0.16, Cuerpo = { 0, -0.6, -0.5, 10, 0, 0 }, Cabeza = { 0, 0, 0, 14, 0, 0 }, Gaster = { 0, 0, 0, -22, 0, 0 }, Mandibulas = 35, Puas = { -26, 0, -16 }, Patas = { 0, 0, 16 } }, { 0.32, Cuerpo = { 0, -0.35, 0, 4, 0, 0 }, Puas = { -10, 0, -8 } }, { 0.6 } },
		erizar = { { 0 }, { 0.07, Cuerpo = { 0, -0.2, 0, 0, 0, 0 }, Puas = { -20, 0, -22 } }, { 0.35 } },
	},
	fx = {
		-- las puntas que se le clavaron a quien mordió
		pinchazo = function(C, p)
			local a, b = C.raiz(p.modelo), C.raiz(p.otra)
			if not a or not b then return end
			local s = p.modelo:GetAttribute("Escala") or 1
			local d = (b.Position - a.Position) * Vector3.new(1, 0, 1)
			if d.Magnitude < 0.1 then return end
			C.sonido("aguijon", a.Position, 1.3)
			for _ = 1, 5 do
				local desde = a.Position + Vector3.new(C.azar:NextNumber(-0.8, 0.8), C.azar:NextNumber(0.3, 1.8), C.azar:NextNumber(-0.8, 0.8)) * s
				local rumbo = CFrame.lookAt(desde, b.Position + Vector3.new(C.azar:NextNumber(-1, 1), C.azar:NextNumber(0, 1.4), C.azar:NextNumber(-1, 1)))
				local q = C.pieza({ Size = Vector3.new(0.14, 0.14, 1.5) * s, Color = Color3.fromRGB(205, 176, 122), CFrame = rumbo * CFrame.new(0, 0, -0.6 * s) }, 0.24)
				C.tween(q, 0.22, { CFrame = rumbo * CFrame.new(0, 0, -math.min(3 * s, d.Magnitude * 0.8)), Transparency = 1 }, "Back", "Out")
			end
		end,
	},
	dosArranques = true, -- el panel enseña el botón para comparar arranque rápido y gradual
	-- las patas se esconden dentro de la bola: que nunca se queden así
	alMorir = function(A, u) A.mostrar(u, "Pata", true) end,
	habilidades = {
		{ nombre = "Bola de espinas", texto = "Se hace bola y rueda 3 s; tú la guías. Arrolla enemigas sin frenarse (16 / 22 / 30, una vez a cada una), atraviesa aliadas y solo la paran los muros. No muerde mientras rueda. La Supermajor empuja más, pero gira peor.",
			espera = 8, carga = 0.35, ocupa = DURA + 0.5, mueve = true, pose = "hacerseBola", rango = 26,
			cuando = function(A, u) return u.blanco ~= nil and (A.pos(u.blanco) - A.pos(u)).Magnitude > 6 end,
			aviso = function(A, u)
				A.sonido("cavar", u, 0.8)
				A.fx("polvo", { pos = A.pies(u), n = 6 })
			end,
			usar = function(A, u, n)
				local s, vel, serie = A.escala(u), VEL[n], u.serie
				local gradual = u.jugador ~= nil and u.jugador:GetAttribute("LabGradual") == true
				local t0, ya, polvo = os.clock(), {}, 0
				local rumbo = A.mira(u)
				local antes, trabada = A.pos(u), 0
				u.mem.bola = true
				A.ocupar(u, DURA + 0.3)
				A.colar(u, true)
				A.mostrar(u, "Pata", false)
				A.pose(u, "rodar")
				A.sonido("romper", u, 0.8)
				A.estado(u, "rodando", DURA + 0.2, if gradual then vel * 0.35 else vel, u)
				u.modelo:SetAttribute("Rodando", GIRO[n]) -- desde aquí la dirige LabCliente
				while os.clock() - t0 < DURA do
					local t = os.clock() - t0
					if gradual then A.estado(u, "rodando", DURA + 0.2 - t, vel * math.min(1, 0.35 + 0.65 * t / GRADUAL), u) end
					if u.jugador then rumbo = A.mira(u) else
						-- la bot apunta al salir y se sigue derecho
						if u.blanco and A.viva(u.blanco) and t < 0.35 then rumbo = A.plano(A.pos(u.blanco) - A.pos(u)).Unit end
						u.movidaHasta = os.clock() + 0.2
						u.hum:MoveTo(A.pos(u) + rumbo * 30)
					end
					for _, v in A.enemigos(u, A.pos(u) + rumbo * 1.2 * s, 2.2 * s + 1) do
						if not ya[v] then
							ya[v] = true
							local derecha = Vector3.new(-rumbo.Z, 0, rumbo.X)
							local costado = if A.plano(A.pos(v) - A.pos(u)):Dot(derecha) < 0 then -1 else 1
							A.danar(u, v, DANO[n], "RODADA", { empuje = 0 })
							A.aventar(u, v, (rumbo + derecha * costado * 1.4).Unit, EMPUJE[n], 18)
							A.sonido("aguijon", v, 0.8)
						end
					end
					if t >= polvo then
						polvo = t + 0.22
						A.fx("polvo", { pos = A.pies(u), n = 4 })
					end
					if not A.esperar(u, 0.05) or A.presa(u) then break end
					-- un muro: enfrente y ya sin avanzar
					local paso = A.plano(A.pos(u) - antes).Magnitude
					antes = A.pos(u)
					trabada = if t > 0.3 and paso < 0.4 and A.muro(u, rumbo, 3 * s) then trabada + 1 else 0
					if trabada >= 4 then break end
				end
				if u.serie ~= serie then return end
				u.mem.bola = nil
				u.modelo:SetAttribute("Rodando", nil)
				A.quitar(u, "rodando")
				A.mostrar(u, "Pata", true)
				if not A.viva(u) then return end
				if not u.agarre then A.separar(u) end
				A.pose(u, "desenrollar")
				A.fx("polvo", { pos = A.frente(u, 2 * s), n = 12, fuerza = 18 })
				A.sonido("caida", u, 0.8)
				u.proxima = os.clock() + 0.2
			end },
	},
}
