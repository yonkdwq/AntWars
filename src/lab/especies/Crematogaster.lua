-- Hormiga acróbata: pelea con el abdomen, no con las pinzas. Lo dobla sobre la cabeza y embarra espuma en capas.
local NEGRO, CAFE, VINO, PANZA = 0x211917, 0x4A2B20, 0x6B3024, 0x5E3A2C
local ROJO, ROJIZO, MIEL, ESPUMA = 0xB23A22, 0x8C2F1E, 0xD9A860, 0xF4F1DE
local BLANCA = { Color3.fromRGB(246, 243, 224), Color3.fromRGB(226, 226, 196), Color3.fromRGB(255, 255, 250) }
local OLOR = Color3.fromRGB(235, 205, 120)
local ESPALDA = 1.5 -- lo que multiplica Config.ESPALDA: la pasiva lo deshace

-- una capa de espuma. A la tercera cuaja y la deja pegada
local function untar(A, u, v, n)
	local capas = u.mem.capas or {}
	u.mem.capas = capas
	local c = capas[v]
	local van = if c and os.clock() < c.hasta then c.van + 1 else 1
	A.estado(v, "veneno", 4, 3 + n, u)
	A.estado(v, "lenta", 3.5, 0.13 * van, u)
	A.fxPropio(u, "espuma", { modelo = v.modelo, n = 3 + van * 3, dura = 8 })
	if van < 3 then
		capas[v] = { van = van, hasta = os.clock() + 8 }
		return
	end
	capas[v] = nil
	if A.estado(v, "enredada", 1.1, nil, u) then
		A.texto(v, "¡CUAJÓ!", BLANCA[1])
		A.sonido("poner", v, 0.7)
		A.fx("estallido", { pos = A.pos(v), color = BLANCA, n = 14, fuerza = 16, tam = 0.6 * A.escala(v) })
	end
	A.danar(u, v, 9 + n * 3, "ESPUMA", { empuje = 0 })
end

return {
	nombre = "Hormiga acróbata", cientifico = "Crematogaster scutellaris", rol = "Control",
	lema = "Pega con la cola, y su cola llega a todos lados.",
	real = "Tiene el abdomen en forma de corazón y lo levanta sobre la cabeza cuando se alarma. Su cintura se une por arriba del abdomen, así que puede apuntarlo casi a cualquier lado. Su aguijón termina en espátula: más que picar, embarra veneno espumoso.",
	stats = { vida = 0.94, dano = 0.88, velocidad = 1.1, espera = 0.9, escala = 0.95 },
	salto = 1.35,
	crece = { Cabeza = { 0.95, 1, 1.08, 1.16 }, Gaster = { 0.92, 0.98, 1.04, 1.1 } },
	articulaciones = {
		Cabeza = { 0, 1.7, -1.05 }, Gaster = { 0, 1.86, 1.42 }, Cola = { 0, 2.35, 3.25 },
		MandibulaD = { 0.3, 1.42, -2.2 }, AntenaD = { 0.24, 1.95, -2.1 }, Espuma = { 0, 3.05, 4.5 },
	},
	padres = { Espuma = "Cola" },
	ocultos = { "Espuma" },
	modelo = {
		-- tórax corto y jorobado, con dos espinas atrás
		{ "Torax", "caja", 0.86, 0.66, 1.0, 0, 1.6, -0.3, CAFE },
		{ "Torax", "caja", 1.0, 0.56, 0.72, 0, 1.8, -0.5, ROJIZO, rx = -8 },
		{ "Torax", "caja", 0.74, 0.3, 0.5, 0, 2.02, -0.42, ROJO, rx = -8 },
		{ "Torax", "caja", 0.8, 0.6, 0.6, 0, 1.66, 0.4, CAFE, rx = 16 },
		{ "Torax", "caja", 0.36, 0.36, 0.4, 0, 1.68, -0.98, NEGRO },
		{ "Torax", "linea", 0.26, 1.86, 0.6, 0.42, 2.2, 1.12, 0.13, MIEL, esp = true },
		-- cintura de dos nudos que se une a la parte de arriba del abdomen
		{ "Torax", "caja", 0.44, 0.3, 0.34, 0, 1.6, 0.86, ROJIZO },
		{ "Torax", "caja", 0.4, 0.42, 0.28, 0, 1.76, 1.18, CAFE },
		-- cabeza roja, redonda y brillante
		{ "Cabeza", "caja", 1.24, 0.86, 1.04, 0, 1.72, -1.72, ROJO },
		{ "Cabeza", "caja", 1.02, 0.98, 0.84, 0, 1.75, -1.7, ROJO },
		{ "Cabeza", "caja", 0.8, 0.12, 0.6, 0, 2.26, -1.68, 0xD0553A },
		{ "Cabeza", "caja", 0.76, 0.46, 0.24, 0, 1.56, -2.28, ROJIZO },
		{ "Cabeza", "caja", 0.12, 0.28, 0.3, 0.63, 1.88, -1.8, 0x0D0908, esp = true },
		{ "MandibulaD", "linea", 0.3, 1.42, -2.25, 0.4, 1.38, -2.6, 0.2, NEGRO, esp = true },
		{ "MandibulaD", "linea", 0.4, 1.38, -2.6, 0.1, 1.36, -2.82, 0.16, NEGRO, esp = true },
		{ "AntenaD", "linea", 0.24, 1.95, -2.1, 0.8, 2.5, -2.35, 0.12, ROJIZO, esp = true },
		{ "AntenaD", "linea", 0.8, 2.5, -2.35, 0.86, 2.2, -3.05, 0.11, CAFE, esp = true },
		{ "AntenaD", "linea", 0.86, 2.2, -3.05, 0.84, 2.1, -3.35, 0.18, ROJIZO, esp = true },
		-- abdomen: un corazón de cubos, siempre un poco levantado
		{ "Gaster", "caja", 0.5, 0.4, 0.5, 0, 1.94, 1.60, CAFE, rx = -24 },
		{ "Gaster", "caja", 1.6, 0.86, 1.6, 0, 2.24, 3.00, NEGRO, rx = -24, ry = 45 },
		{ "Gaster", "caja", 0.66, 0.84, 1.24, 0.8, 1.93, 2.29, NEGRO, rx = -24, ry = 45, esp = true },
		{ "Gaster", "caja", 1.1, 0.06, 1.1, 0, 2.67, 2.83, VINO, rx = -24, ry = 45 },
		{ "Gaster", "caja", 0.44, 0.06, 0.86, 0.62, 2.41, 2.27, VINO, rx = -24, ry = 45, esp = true },
		{ "Gaster", "caja", 1, 0.5, 1, 0, 1.63, 3.00, PANZA, rx = -24, ry = 45 },
		{ "Gaster", "caja", 0.8, 0.09, 0.12, 0.36, 2.84, 3.20, MIEL, rx = -24, ry = 45, esp = true },
		{ "Cola", "caja", 1, 0.74, 1, 0, 2.56, 3.76, NEGRO, rx = -24, ry = 45 },
		{ "Cola", "caja", 0.66, 0.06, 0.66, 0, 2.93, 3.61, VINO, rx = -24, ry = 45 },
		{ "Cola", "caja", 0.44, 0.48, 0.5, 0, 2.84, 4.38, CAFE, rx = -24 },
		{ "Cola", "caja", 0.14, 0.14, 0.3, 0, 2.97, 4.67, MIEL, rx = -24 },
		{ "Cola", "caja", 0.3, 0.08, 0.34, 0, 3.07, 4.89, MIEL, rx = -24 },
		{ "Espuma", "caja", 0.5, 0.46, 0.5, 0, 3.14, 5.06, ESPUMA, rx = -24, ry = 30 },
		{ "Espuma", "caja", 0.32, 0.3, 0.32, 0.24, 3.28, 4.89, ESPUMA, rx = -24, ry = 20, esp = true },
		{ "Espuma", "caja", 0.26, 0.26, 0.26, 0, 3.51, 5.01, ESPUMA, rx = -24, ry = 50 },

		-- patas cortas y firmes, de trepadora
		{ "PataD1", "linea", 0.4, 1.45, -0.55, 1.3, 2.1, -1.1, 0.24, ROJIZO, esp = true },
		{ "PataD1", "linea", 1.3, 2.1, -1.1, 2.0, 0.1, -1.9, 0.15, CAFE, esp = true },
		{ "PataD2", "linea", 0.4, 1.45, -0.05, 1.45, 2.15, 0, 0.24, ROJIZO, esp = true },
		{ "PataD2", "linea", 1.45, 2.15, 0, 2.3, 0.1, 0.1, 0.15, CAFE, esp = true },
		{ "PataD3", "linea", 0.4, 1.45, 0.4, 1.35, 2.15, 1.1, 0.24, ROJIZO, esp = true },
		{ "PataD3", "linea", 1.35, 2.15, 1.1, 2.1, 0.1, 2.1, 0.15, CAFE, esp = true },
	},
	pasiva = { nombre = "Sin espalda", texto = "Morderte por atrás no pega extra, y quien lo intenta se lleva una capa de espuma." },
	alNacer = function(A, u) u.mem.capas = {} end,
	alRecibir = function(A, u, atacante, n, opc)
		if not opc.mordida or not A.viva(atacante) then return n end
		local d = A.plano(A.pos(atacante) - A.pos(u))
		if d.Magnitude < 0.1 or d.Unit:Dot(A.mira(u)) > -0.35 then return n end
		if os.clock() > (u.mem.coz or 0) and not A.tiene(u, "aturdida") then
			u.mem.coz = os.clock() + 1.5
			A.pose(u, "atras", 1.6)
			A.sonido("poner", u, 1.5)
			untar(A, u, atacante, math.max(1, u.forma - 1))
		end
		return if opc.porAtras then n / ESPALDA else n
	end,
	poses = {
		-- como alacrán: el corazón pasa por encima de la cabeza y unta adelante
		alacran = {
			{ 0 },
			{ 0.2, Cuerpo = { 0, 0.1, 0.5, 8, 0, 0 }, Gaster = { -62, 0, 0 }, Cola = { -10, 0, 0 }, Antenas = { -30, 0, 0 } },
			{ 0.32, Cuerpo = { 0, 0.35, -1.0, -22, 0, 0 }, Patas1 = { 20, 0, 0 }, Patas2 = { 18, 0, 0 }, Patas3 = { 12, 0, 0 }, Gaster = { -132, 0, 0 }, Cola = { -16, 0, 0 }, Cabeza = { -20, 0, 0 }, Antenas = { -50, 0, 0 } },
			{ 0.42, Cuerpo = { 0, 0.35, -0.8, -20, 0, 0 }, Patas1 = { 18, 0, 0 }, Patas2 = { 16, 0, 0 }, Patas3 = { 10, 0, 0 }, Gaster = { -126, 14, 0 }, Cola = { -12, 0, 0 }, Cabeza = { -20, 0, 0 }, Antenas = { -50, 0, 0 } },
			{ 0.85 },
		},
		atras = {
			{ 0 },
			{ 0.2, Cuerpo = { 0, 0, -0.4, -10, 0, 0 }, Gaster = { -75, 0, 0 }, Cola = { -20, 0, 0 } },
			{ 0.32, Cuerpo = { 0, 0.2, 1.1, 8, 0, 0 }, Gaster = { 22, 0, 0 }, Cola = { 12, 0, 0 }, Patas3 = { 0, 0, 12 } },
			{ 0.8 },
		},
		derecha = {
			{ 0 },
			{ 0.2, Gaster = { -25, -40, 0 }, Cola = { -10, 0, 0 }, Cuerpo = { -0.3, 0, 0, 0, 0, 6 } },
			{ 0.32, Gaster = { 0, 98, 0 }, Cola = { 0, 30, 0 }, Cuerpo = { 0.7, 0, 0, 0, 12, -8 } },
			{ 0.8 },
		},
		izquierda = {
			{ 0 },
			{ 0.2, Gaster = { -25, 40, 0 }, Cola = { -10, 0, 0 }, Cuerpo = { 0.3, 0, 0, 0, 0, -6 } },
			{ 0.32, Gaster = { 0, -98, 0 }, Cola = { 0, -30, 0 }, Cuerpo = { -0.7, 0, 0, 0, -12, 8 } },
			{ 0.8 },
		},
		-- baile de alarma: abdomen a plomo y vaivén; al final lo azota
		baile = {
			{ 0 },
			{ 0.35, Cuerpo = { 0, -0.3, 0, -12, 0, 0 }, Gaster = { -84, 0, 0 }, Cola = { -14, 0, 0 }, Mandibulas = 30 },
			{ 0.6, Cuerpo = { 0.35, -0.2, 0, -12, 10, 6 }, Gaster = { -84, 0, 32 }, Cola = { -14, 0, 14 }, Mandibulas = 30 },
			{ 1.1, Cuerpo = { -0.35, -0.2, 0, -12, -10, -6 }, Gaster = { -84, 0, -32 }, Cola = { -14, 0, -14 }, Mandibulas = 30 },
			{ 1.6, Cuerpo = { 0.35, -0.2, 0, -12, 10, 6 }, Gaster = { -84, 0, 32 }, Cola = { -14, 0, 14 }, Mandibulas = 30 },
			{ 2.1, Cuerpo = { -0.35, -0.2, 0, -12, -10, -6 }, Gaster = { -84, 0, -32 }, Cola = { -14, 0, -14 }, Mandibulas = 30 },
			{ 2.28, Cuerpo = { 0, 0.5, 0, 10, 0, 0 }, Gaster = { -100, 0, 0 }, Cola = { -30, 0, 0 }, Mandibulas = 45 },
			{ 2.45, Cuerpo = { 0, -0.6, 0, -4, 130, 0 }, Gaster = { -8, 0, 0 }, Cola = { 0, 0, 0 } },
			{ 2.6, Cuerpo = { 0, -0.4, 0, 0, 300, 0 }, Gaster = { -8, 0, 0 }, Cola = { 0, 0, 0 } },
			{ 2.72, Cuerpo = { 0, 0, 0, 0, 360, 0 } },
			{ 2.73 },
		},
	},
	fx = {
		-- plastas de espuma que se quedan pegadas al cuerpo
		espuma = function(C, p)
			local r = C.raiz(p.modelo)
			if not r then return end
			local s = p.modelo:GetAttribute("Escala") or 1
			local plastas = {}
			for i = 1, p.n do
				local tam = C.azar:NextNumber(0.45, 0.95) * s
				local lugar = CFrame.new(C.azar:NextNumber(-0.8, 0.8) * s, C.azar:NextNumber(0.1, 0.9) * s, C.azar:NextNumber(-2, 2.4) * s) * CFrame.Angles(0, C.azar:NextNumber(0, 3), 0)
				plastas[i] = { q = C.pieza({ Size = Vector3.one * 0.1, Color = BLANCA[i % 3 + 1], CFrame = r.CFrame * lugar }), l = lugar, t = tam }
			end
			C.cuadros(p.dura, function(k)
				if not r.Parent then error("ya no") end
				local crece = math.min(1, k * 25) * (if k > 0.85 then (1 - k) / 0.15 else 1)
				for _, x in plastas do
					x.q.CFrame = r.CFrame * x.l
					x.q.Size = Vector3.one * math.max(0.05, x.t * crece)
				end
			end, function() for _, x in plastas do x.q:Destroy() end end)
		end,
		-- el olor de alarma: volutas que salen de la punta del abdomen y se abren
		olor = function(C, p)
			for i = 1, 14 do
				local a = i / 14 * math.pi * 2 + C.azar:NextNumber(0, 0.3)
				local fuera = Vector3.new(math.cos(a), 0, math.sin(a)) * p.radio
				local q = C.pieza({ Size = Vector3.one * 0.5, Position = p.pos, Color = OLOR, Transparency = 0.35 })
				C.cuadros(0.7, function(k)
					local e = 1 - (1 - k) ^ 2
					q.Position = p.pos + fuera * e - Vector3.new(0, (p.pos.Y - p.piso - 0.8) * k, 0)
					q.Size = Vector3.one * (0.5 + 1.5 * k)
					q.Transparency = 0.35 + 0.65 * k
				end, function() q:Destroy() end)
			end
		end,
	},
	habilidades = {
		{ nombre = "Toque de alacrán", texto = "Dobla el abdomen y unta a la más cercana, aunque esté atrás o a un lado: 20 / 28 / 38 y una capa de espuma (veneno y lentitud). A la tercera capa cuaja y la deja pegada 1.1 s.",
			espera = 5, carga = 0.32, rango = 7,
			aviso = function(A, u, n)
				local alcance = 7 + n * 2
				local v = A.objetivo(u, alcance, 90) or A.enemigos(u, A.pos(u), alcance)[1]
				u.mem.toque = v
				local pose = "alacran"
				if v then
					local m, d = A.mira(u), A.plano(A.pos(v) - A.pos(u))
					local al, lado = d:Dot(m), d:Dot(Vector3.new(-m.Z, 0, m.X))
					if math.abs(lado) > math.abs(al) then pose = if lado > 0 then "derecha" else "izquierda"
					elseif al < 0 then pose = "atras" end
				end
				u.mem.lado = pose
				A.pose(u, pose)
				A.mostrar(u, "Espuma", true)
				A.sonido("siseo", u, 1.4)
			end,
			usar = function(A, u, n)
				local serie = u.serie
				task.delay(0.25, function() if A.viva(u) and u.serie == serie then A.mostrar(u, "Espuma", false) end end)
				local v, alcance = u.mem.toque, 7 + n * 2
				if not A.viva(v) or (A.pos(v) - A.pos(u)).Magnitude - A.radio(v) > alcance + 2.5 then
					local m = A.mira(u)
					A.fx("cono", { pos = A.pos(u) + m * 2 * A.escala(u), dir = m, largo = alcance * 0.7, grados = 40, color = BLANCA, n = 8, tam = 0.5 * A.escala(u) })
					return A.viva(v)
				end
				A.sonido("poner", v, 1.2)
				A.fx("estallido", { pos = A.pos(v) + Vector3.new(0, A.escala(v), 0), color = BLANCA, n = 10, fuerza = 14, tam = 0.5 * A.escala(u) })
				A.danar(u, v, ({ 20, 28, 38 })[n], if u.mem.lado == "alacran" then "UNTADA" else "¡ACROBACIA!", { empuje = 0 })
				if A.viva(v) then untar(A, u, v, n) end
			end },
		{ nombre = "Baile de alarma", texto = "Levanta el corazón y baila 2 s: el olor ahuyenta a las enemigas (5 / 7 por vaivén, debilitadas) y apura a tus aliadas. Al final gira y salpica espuma más lejos: 12 / 18 y una capa.",
			espera = 17, carga = 0.35, pose = "baile", rango = 8,
			aviso = function(A, u, n)
				A.sonido("alerta", u, 1.5)
				A.charco(u, { pos = A.pies(u), radio = 10 + n, dura = 2.2, sigue = u, tipo = "anillo", color = OLOR, alfa = 0.35 })
			end,
			usar = function(A, u, n)
				local r = 10 + n
				A.ocupar(u, 2.4)
				A.estado(u, "lenta", 2.2, 0.45, u) -- baila caminando despacito
				A.mostrar(u, "Espuma", true)
				local sigue = true
				for i = 1, 4 do
					local s = A.escala(u)
					local pies = A.pies(u)
					A.fxPropio(u, "olor", { pos = A.pos(u) + Vector3.new(0, 3.2 * s, 0) - A.mira(u) * 0.5 * s, piso = pies.Y, radio = r })
					A.sonido("aguijon", u, 0.7 + i * 0.12)
					for _, v in A.enemigos(u, A.pos(u), r) do
						A.danar(u, v, ({ 0, 5, 7 })[n], "ALARMA", { empuje = 0 })
						A.estado(v, "debil", 2.5, 0.25, u)
						if A.viva(v) and not A.tiene(v, "firme") and not A.tiene(v, "inmune") and not A.tiene(v, "enredada") then
							-- da media vuelta y huye
							local d = A.plano(A.pos(v) - A.pos(u))
							d = if d.Magnitude > 0.1 then d.Unit else A.mira(u)
							A.mirar(v, A.pos(v) + d * 5)
							A.mover(v, d * 17, 0.42)
						end
					end
					for _, v in A.aliadas(u, A.pos(u), r + 6) do A.estado(v, "rapida", 2.5, 0.3, u) end
					if i == 4 then A.fx("aviso", { pos = pies, radio = r + 5, dura = 0.6, color = BLANCA[2] }) end
					sigue = A.esperar(u, if i == 4 then 0.6 else 0.5)
					if not sigue then break end
				end
				if A.viva(u) then A.mostrar(u, "Espuma", false) end
				if not sigue then
					if A.viva(u) then A.pose(u, nil) end
					return
				end
				local s = A.escala(u)
				A.sonido("romper", u, 1.7)
				A.fx("temblor", { fuerza = 0.7, pos = A.pos(u) })
				A.fx("cono", { pos = A.pos(u) + Vector3.new(0, s, 0), dir = A.mira(u), largo = r + 5, grados = 360, color = BLANCA, n = 40, tam = 0.6 * s, alto = 1.8 })
				for _, v in A.enemigos(u, A.pos(u), r + 5) do
					A.danar(u, v, ({ 0, 12, 18 })[n], "SALPICADA", { empuje = 0 })
					if A.viva(v) then untar(A, u, v, n) end
				end
			end },
	},
}
