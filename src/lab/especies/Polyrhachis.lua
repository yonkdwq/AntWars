-- Hormiga espinosa dorada: por detrás y por los lados es un puercoespín; de frente se le puede morder.
local NEGRO, CARBON, PARDO, HUESO = 0x18161A, 0x2A2629, 0x40281F, 0xCDB07A
local ORO, ORO2, ORO3, MIEL = 0xC58D2B, 0xE8BC4E, 0x8F601B, 0xF6DA86
local ACIDO, ACIDO2 = Color3.fromRGB(235, 215, 90), Color3.fromRGB(205, 175, 60)

-- de 1 (enfrente) a -1 (atrás): de qué lado de u está "otra"
local function lado(A, u, otra)
	local d = A.plano(A.pos(otra) - A.pos(u))
	return if d.Magnitude < 0.1 then 1 else d.Unit:Dot(A.mira(u))
end
local function banada(u) return os.clock() < (u.mem.bano or 0) end

-- cuadro clave de la bola: cabeza y abdomen metidos bajo el pecho, espinas paradas, y el giro que lleva
local function bola(t, giro, alto)
	return { t, Cuerpo = { 0, alto or -0.15, 0, giro, 0, 0 }, Cabeza = { 0, -0.1, 0.75, -84, 0, 0 }, Gaster = { 0, 0.35, -1, 104, 0, 0 }, Cola = { 44, 0, 0 }, Antenas = { -60, 0, 0 }, PuaD1 = { 24, 0, 0 }, PuaI1 = { 24, 0, 0 }, PuaD2 = { 22, 0, 0 }, PuaI2 = { 22, 0, 0 }, PuaD3 = { -58, 0, 0 }, PuaI3 = { -58, 0, 0 }, Patas1 = { 0, -30, 55 }, Patas2 = { 0, 0, 62 }, Patas3 = { 0, 30, 55 } }
end
local rodar = { mantiene = true }
for i = 0, 18 do table.insert(rodar, bola(i * 0.1, -i * 100, if i % 2 == 0 then -0.15 else 0.1)) end

return {
	nombre = "Hormiga espinosa dorada", cientifico = "Polyrhachis ammon", rol = "Tanque",
	lema = "Muérdela por atrás. Te reto.",
	real = "Es de Australia y su abdomen brilla por un vello dorado. Del tórax y de la cintura le salen espinas largas y curvas que estorban a quien quiera morderla. No tiene aguijón: dobla el abdomen por debajo del cuerpo y rocía ácido fórmico hacia el frente.",
	stats = { vida = 1.12, dano = 0.88, velocidad = 1.04 },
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
		if not opc.mordida then return if u.mem.bola then n * 0.6 else n end
		local rociada = banada(u)
		if lado(A, u, atacante) > 0.4 and not u.mem.bola and not rociada then return n end
		if opc.porAtras then n /= 1.5 end
		A.fxPropio(u, "pinchazo", { modelo = u.modelo, otra = atacante.modelo, acido = rociada })
		if not u.mem.bola and os.clock() > (u.usando or 0) + 0.7 then A.pose(u, "erizar") end
		if rociada then A.estado(atacante, "acido", 2, 6, u) end
		A.danar(u, atacante, n * (if rociada then 0.5 else 0.35), "ESPINAS", { empuje = 0, fijo = true })
		return if u.mem.bola then n * 0.6 else n
	end,
	poses = {
		rodar = rodar,
		hacerseBola = { { 0 }, { 0.14, Cuerpo = { 0, 0.35, 0.6, 16, 0, 0 }, Cabeza = { 0, 0, 0, 14, 0, 0 } }, bola(0.34, 0, -0.4), bola(0.5, 0, -0.4), { 0.7 } },
		-- se abre de golpe y frena con las espinas y las patas clavadas
		desenrollar = { bola(0, 0, 0), { 0.16, Cuerpo = { 0, -0.6, -0.5, 10, 0, 0 }, Cabeza = { 0, 0, 0, 14, 0, 0 }, Gaster = { 0, 0, 0, -22, 0, 0 }, Mandibulas = 35, Puas = { -26, 0, -16 }, Patas = { 0, 0, 16 } }, { 0.32, Cuerpo = { 0, -0.35, 0, 4, 0, 0 }, Puas = { -10, 0, -8 } }, { 0.6 } },
		erizar = { { 0 }, { 0.07, Cuerpo = { 0, -0.2, 0, 0, 0, 0 }, Puas = { -20, 0, -22 } }, { 0.35 } },
		-- se para alto en las patas, mete el abdomen entre ellas y se sacude
		banarse = { { 0 }, { 0.2, Cuerpo = { 0, -0.3, 0.3, -6, 0, 0 }, Gaster = { -14, 0, 0 } }, { 0.42, Cuerpo = { 0, 1.1, 0.4, 30, 0, 0 }, Gaster = { 104, 0, 0 }, Cola = { 40, 0, 0 }, Cabeza = { 12, 0, 0 }, Puas = { -14, 0, -10 }, Patas = { 0, 0, -12 } }, { 0.7, Cuerpo = { 0, 1.1, 0.4, 32, 0, 0 }, Gaster = { 116, 0, 0 }, Cola = { 44, 0, 0 }, Cabeza = { 12, 0, 0 }, Puas = { -14, 0, -10 }, Patas = { 0, 0, -12 } }, { 0.82, Cuerpo = { 0, 0.1, 0, 0, 0, 14 }, Puas = { -22, 0, -20 } }, { 0.92, Cuerpo = { 0, 0.1, 0, 0, 0, -14 }, Puas = { -22, 0, -20 } }, { 1.02, Cuerpo = { 0, 0, 0, 0, 0, 8 } }, { 1.2 } },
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
				local q = C.pieza({ Size = Vector3.new(0.14, 0.14, 1.5) * s, Color = if p.acido then ACIDO else Color3.fromRGB(205, 176, 122), CFrame = rumbo * CFrame.new(0, 0, -0.6 * s) }, 0.24)
				C.tween(q, 0.22, { CFrame = rumbo * CFrame.new(0, 0, -math.min(3 * s, d.Magnitude * 0.8)), Transparency = 1 }, "Back", "Out")
			end
		end,
		-- gotas que escurren de las puntas mientras dura el baño
		goteo = function(C, p)
			local puntas = {}
			for _, q in p.modelo:GetChildren() do
				local g = q:GetAttribute("Grupo")
				if g and g:match("^Pua") then table.insert(puntas, q) end
			end
			local ultimo = 0
			C.cuadros(p.dura, function()
				if not p.modelo.Parent or #puntas == 0 or not puntas[1].Parent then error("ya no") end
				if os.clock() - ultimo < 0.09 then return end
				ultimo = os.clock()
				local q = puntas[C.azar:NextInteger(1, #puntas)]
				local s = p.modelo:GetAttribute("Escala") or 1
				local g = C.pieza({ Size = Vector3.one * 0.22 * s, Color = if C.azar:NextNumber() < 0.5 then ACIDO else ACIDO2, Material = Enum.Material.Neon, Position = q.Position }, 0.6)
				C.tween(g, 0.55, { Position = q.Position - Vector3.new(0, 1.9 * s, 0), Size = Vector3.new(0.1, 0.3, 0.1) * s, Transparency = 0.6 }, "Quad", "In")
			end)
		end,
	},
	-- las patas se esconden dentro de la bola: que nunca se queden así
	alMorir = function(A, u) A.mostrar(u, "Pata", true) end,
	habilidades = {
		{ nombre = "Bola de espinas", texto = "Se enrosca y rueda hacia donde gires, 1.1 / 1.25 / 1.4 s: 20 / 28 / 40 a cada una que atropella y la deja sangrando. Bañada en ácido, deja un rastro que quema.",
			espera = 8, carga = 0.35, pose = "hacerseBola", rango = 26,
			cuando = function(A, u) return u.blanco ~= nil and (A.pos(u.blanco) - A.pos(u)).Magnitude > 6 end,
			aviso = function(A, u)
				A.sonido("cavar", u, 0.8)
				A.fx("polvo", { pos = A.pies(u), n = 6 })
			end,
			usar = function(A, u, n)
				local s, dura = A.escala(u), ({ 1.1, 1.25, 1.4 })[n]
				local vel, dano = 34 + 2 * n, ({ 20, 28, 40 })[n]
				local serie, t0, ya = u.serie, os.clock(), {}
				local gota, trabada, antes = 0, 0, A.pos(u)
				u.mem.bola = true
				u.usando = os.clock() + dura + 0.3
				A.ocupar(u, dura + 0.35)
				A.mostrar(u, "Pata", false)
				A.pose(u, "rodar")
				A.sonido("romper", u, 0.8)
				local sigue = true
				while sigue and os.clock() - t0 < dura do
					local t = os.clock() - t0
					if u.blanco and A.viva(u.blanco) and t < 0.35 then A.mirar(u, A.pos(u.blanco)) end -- la bot solo apunta al salir
					local rumbo = A.mira(u)
					A.mover(u, rumbo * vel, 0.16)
					for _, v in A.enemigos(u, A.pos(u) + rumbo * 1.6 * s, 2.3 * s + 1) do
						if not ya[v] then
							ya[v] = true
							local costado = A.plano(A.pos(v) - A.pos(u)):Dot(Vector3.new(-rumbo.Z, 0, rumbo.X))
							A.danar(u, v, dano, "RODADA", { empuje = 0 })
							A.estado(v, "sangrado", 4, 3 + n, u)
							-- la levanta y la avienta hacia el lado por donde la rozó: la bola pasa por debajo
							A.empujar(v, A.pos(v) - Vector3.new(-rumbo.Z, 0, rumbo.X) * (if costado < 0 then -3 else 3) - rumbo, 42, 46)
							A.sonido("aguijon", v, 0.8)
						end
					end
					if t >= gota then
						gota = t + 0.22
						A.fx("polvo", { pos = A.pies(u), n = 4 })
						if banada(u) then
							A.charco(u, { pos = A.pies(u), radio = 1.8 * s, dura = 3, color = ACIDO2, alfa = 0.4, enemiga = function(v) A.estado(v, "acido", 1, 4 + n * 2, u) end })
						end
					end
					sigue = A.esperar(u, 0.08)
					if u.serie ~= serie then return end
					local paso = A.plano(A.pos(u) - antes).Magnitude
					antes = A.pos(u)
					trabada = if t > 0.2 and paso < vel * 0.08 * 0.2 then trabada + 1 else 0
					if trabada >= 5 then break end -- chocó con un muro
				end
				u.mem.bola = nil
				u.usando = 0
				A.mostrar(u, "Pata", true)
				if not sigue then A.pose(u, nil) return end
				A.pose(u, "desenrollar")
				A.fx("polvo", { pos = A.frente(u, 2 * s), n = 12, fuerza = 18 })
				A.sonido("caida", u, 0.8)
			end },
		{ nombre = "Baño de ácido", texto = "Se alza, mete el abdomen entre las patas y rocía al frente: 22 / 34, y 50 % más a las que sangran. Le escurre en las espinas: por 6 / 7 s pinchan por todos lados, también de frente, y queman.",
			espera = 16, carga = 0.42, pose = "banarse", rango = 12,
			aviso = function(A, u) A.sonido("siseo", u, 1.5) end,
			usar = function(A, u, n)
				local s, largo, dura = A.escala(u), ({ 0, 13, 16 })[n], 4 + n
				A.fx("cono", { pos = A.pies(u) + A.mira(u) * 1.5 * s + Vector3.new(0, 0.8 * s, 0), dir = A.mira(u), largo = largo, grados = 110, color = { ACIDO, ACIDO2 }, neon = true, n = 34, tam = 0.45 * s, alto = 0.6 })
				u.mem.bano = os.clock() + dura
				A.fxPropio(u, "goteo", { modelo = u.modelo, dura = dura })
				A.recurso(u, "Bañada", 1, 1, ACIDO2)
				for _, v in A.enCono(u, largo, 110) do
					local herida = A.tiene(v, "sangrado")
					A.danar(u, v, ({ 0, 22, 34 })[n] * (if herida then 1.5 else 1), if herida then "ARDE" else "ÁCIDO", { empuje = 0 })
					A.estado(v, "acido", 3, 3 + n * 2, u)
				end
			end },
	},
	alPulso = function(A, u)
		if not u.mem.bano then return end
		local falta = u.mem.bano - os.clock()
		if falta <= 0 then
			u.mem.bano = nil
			A.recurso(u, nil)
		else
			A.recurso(u, "Bañada", falta, 3 + u.forma, ACIDO2)
		end
	end,
}
