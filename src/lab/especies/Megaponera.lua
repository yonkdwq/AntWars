-- Matabele: marcha en columna y siempre regresa por sus heridas. Ve, agarra a alguien y la trae.
local NEGRO, BRILLO, GRIS, ROJIZO, HONDO = 0x1D1A1E, 0x322E36, 0x4A4650, 0x4A2418, 0x0C0A0C
local SALIVA = { Color3.fromRGB(235, 245, 235), Color3.fromRGB(200, 230, 205), Color3.fromRGB(170, 215, 180) }
local ALERTA = Color3.fromRGB(235, 120, 60)

local function parte(v) return v.hum.Health / v.hum.MaxHealth end
-- la aliada más herida a menos de "radio" con menos de "tope" de su vida
local function herida(A, u, radio, tope)
	local mejor, menor
	for _, v in A.aliadas(u, A.pos(u), radio) do
		local k = parte(v)
		if k < tope and A.escala(v) <= A.escala(u) * 1.6 and (not menor or k < menor) then mejor, menor = v, k end
	end
	return mejor
end
local function lamer(A, u, v, n)
	A.fxPropio(u, "lamida", { a = v.modelo })
	return A.curar(u, v, n, "CUIDADA")
end

-- espera a que llegue junto a v. A la jugadora el servidor la ve con un poco de retraso: por eso da un margen
local function llegar(A, u, v, segs, cerca)
	if not A.esperar(u, segs) then return false end
	for _ = 1, 8 do
		if not A.viva(v) or (A.pos(v) - A.pos(u)).Magnitude <= cerca then break end
		if not A.esperar(u, 0.05) then return false end
	end
	return true
end

return {
	nombre = "Hormiga Matabele", cientifico = "Megaponera analis", rol = "Apoyo",
	lema = "Marcha en columna y nunca deja atrás a una herida.",
	real = "Vive en África y solo come termitas: sale en columna a asaltar sus nidos. Al terminar recoge a las compañeras heridas, las carga de regreso y les lame las heridas. También les pone sustancias de sus propias glándulas que frenan la infección.",
	stats = { vida = 1.1, dano = 0.9, velocidad = 1.06, espera = 1.1 },
	crece = { Cabeza = { 0.9, 1, 1.1, 1.18 }, Mandibula = { 1, 1, 1.05, 1.1 } },
	articulaciones = {
		Cabeza = { 0, 1.75, -1.15 }, Gaster = { 0, 1.65, 1.8 }, Cola = { 0, 1.65, 3.1 },
		MandibulaD = { 0.4, 1.55, -2.55 }, AntenaD = { 0.22, 2.1, -2.5 },
	},
	modelo = {
		-- tórax largo y macizo, en tres escalones
		{ "Torax", "caja", 0.92, 0.8, 1.9, 0, 1.68, 0, NEGRO },
		{ "Torax", "caja", 1.08, 0.78, 0.84, 0, 1.88, -0.6, BRILLO, rx = -5 },
		{ "Torax", "caja", 0.74, 0.5, 0.5, 0, 1.96, 0.08, NEGRO },
		{ "Torax", "caja", 0.84, 0.76, 0.72, 0, 1.84, 0.64, BRILLO },
		{ "Torax", "caja", 0.5, 0.1, 0.66, 0, 2.3, -0.62, GRIS, rx = -5 },
		{ "Torax", "caja", 0.44, 0.44, 0.5, 0, 1.72, -1.15, HONDO },
		-- cintura: un solo nudo alto y grueso (de ponerina)
		{ "Torax", "caja", 0.72, 1.3, 0.38, 0, 1.94, 1.36, BRILLO },
		{ "Torax", "caja", 0.5, 0.14, 0.28, 0, 2.62, 1.36, GRIS },
		{ "Torax", "caja", 0.3, 0.3, 0.9, 0, 1.42, 1.45, HONDO },
		-- cabeza larga y cuadrada
		{ "Cabeza", "caja", 1.12, 0.84, 1.42, 0, 1.78, -1.92, NEGRO },
		{ "Cabeza", "caja", 1.22, 0.66, 0.8, 0, 1.82, -1.72, BRILLO },
		{ "Cabeza", "caja", 0.7, 0.14, 1.0, 0, 2.23, -1.86, GRIS },
		{ "Cabeza", "caja", 0.86, 0.5, 0.3, 0, 1.64, -2.66, HONDO },
		{ "Cabeza", "linea", 0.22, 2.14, -2.62, 0.3, 2.26, -1.9, 0.14, BRILLO, esp = true },
		{ "Cabeza", "caja", 0.1, 0.2, 0.22, 0.6, 1.98, -2.3, 0x6B5A4A, esp = true },
		-- mandíbulas triangulares, anchas en la base
		{ "MandibulaD", "linea", 0.42, 1.55, -2.55, 0.66, 1.5, -3.05, 0.34, ROJIZO, esp = true },
		{ "MandibulaD", "linea", 0.64, 1.5, -3.0, 0.34, 1.48, -3.5, 0.26, ROJIZO, esp = true },
		{ "MandibulaD", "linea", 0.36, 1.48, -3.42, 0.08, 1.47, -3.72, 0.16, HONDO, esp = true },
		{ "MandibulaD", "caja", 0.14, 0.16, 0.42, 0.42, 1.5, -3.08, HONDO, ry = 18, esp = true },
		-- antenas gruesas en codo
		{ "AntenaD", "linea", 0.22, 2.1, -2.5, 0.95, 2.6, -2.75, 0.17, NEGRO, esp = true },
		{ "AntenaD", "linea", 0.95, 2.6, -2.75, 1.05, 2.0, -3.9, 0.15, ROJIZO, esp = true },
		-- abdomen largo en anillos, con cintura entre el primero y el segundo
		{ "Gaster", "caja", 1.16, 1.1, 0.8, 0, 1.68, 2.06, BRILLO },
		{ "Gaster", "caja", 0.94, 0.92, 0.2, 0, 1.66, 2.5, HONDO },
		{ "Gaster", "caja", 1.24, 1.16, 0.7, 0, 1.68, 2.9, NEGRO },
		{ "Gaster", "caja", 0.8, 0.1, 0.56, 0, 2.27, 2.06, GRIS },
		{ "Gaster", "caja", 0.84, 0.1, 0.46, 0, 2.29, 2.9, GRIS },
		{ "Cola", "caja", 1.0, 0.94, 0.56, 0, 1.64, 3.46, BRILLO },
		{ "Cola", "caja", 0.66, 0.62, 0.42, 0, 1.6, 3.88, NEGRO },
		{ "Cola", "caja", 0.3, 0.3, 0.26, 0, 1.56, 4.16, ROJIZO },
		{ "Cola", "linea", 0, 1.55, 4.2, 0, 1.46, 4.62, 0.09, 0xB07A4A },
		-- patas fuertes, no tan largas
		{ "PataD1", "linea", 0.45, 1.5, -0.6, 1.4, 2.25, -1.2, 0.3, BRILLO, esp = true },
		{ "PataD1", "linea", 1.4, 2.25, -1.2, 2.05, 0.75, -1.85, 0.2, NEGRO, esp = true },
		{ "PataD1", "linea", 2.05, 0.75, -1.85, 2.35, 0.1, -2.25, 0.13, ROJIZO, esp = true },
		{ "PataD2", "linea", 0.45, 1.5, 0.05, 1.5, 2.3, 0.1, 0.3, BRILLO, esp = true },
		{ "PataD2", "linea", 1.5, 2.3, 0.1, 2.25, 0.75, 0.2, 0.2, NEGRO, esp = true },
		{ "PataD2", "linea", 2.25, 0.75, 0.2, 2.6, 0.1, 0.3, 0.13, ROJIZO, esp = true },
		{ "PataD3", "linea", 0.45, 1.5, 0.65, 1.45, 2.35, 1.35, 0.3, BRILLO, esp = true },
		{ "PataD3", "linea", 1.45, 2.35, 1.35, 2.15, 0.75, 2.2, 0.2, NEGRO, esp = true },
		{ "PataD3", "linea", 2.15, 0.75, 2.2, 2.45, 0.1, 2.75, 0.13, ROJIZO, esp = true },
	},
	pasiva = { nombre = "Huele el auxilio", texto = "Si una aliada cercana tiene menos de la mitad de vida, corre 25 % más. Pegada a una herida la lame sola: 4 de vida por segundo, y le quita veneno y sangrado." },
	alPulso = function(A, u)
		local m = u.mem
		if herida(A, u, 32, 0.5) then A.estado(u, "rapida", 0.8, 0.25, u) end
		if m.ocupada then return end
		m.turno = (m.turno or 0) + 1
		for _, v in A.aliadas(u, A.pos(u), A.radio(u) + 3) do
			if parte(v) < 0.95 then
				A.quitar(v, "veneno")
				A.quitar(v, "sangrado")
				if m.turno % 2 == 0 then
					if u.cria then A.curar(u, v, 1) else lamer(A, u, v, 4) end -- las de la columna ayudan poquito
				end
				break
			end
		end
	end,
	poses = {
		husmear = { { 0 }, { 0.12, Cabeza = { 18, 14, 0 }, Antenas = { 30, 10, 0 }, Cuerpo = { 0, 0.1, 0.4, 6, 0, 0 } }, { 0.3, Cabeza = { -8, 0, 0 }, Antenas = { -30, 0, 0 }, Cuerpo = { 0, -0.35, 0.7, -7, 0, 0 }, Mandibulas = 40 },
			{ 0.42, Cabeza = { 6, 0, 0 }, Cuerpo = { 0, -0.1, -0.9, -4, 0, 0 }, Mandibulas = 44 }, { 0.8 } },
		-- lleva a alguien en las mandíbulas y camina de reversa
		arrastrar = { mantiene = true, { 0 }, { 0.1, Cabeza = { -20, 0, 0 }, Cuerpo = { 0, -0.2, -0.7, -10, 0, 0 }, Mandibulas = -6 }, { 0.24, Cabeza = { 16, 0, 0 }, Cuerpo = { 0, 0.15, 0.3, 12, 0, 0 }, Mandibulas = -4, Gaster = { -10, 0, 0 } } },
		lamer = { { 0 }, { 0.12, Cabeza = { -22, 10, 0 }, Cuerpo = { 0, -0.2, -0.4, -8, 0, 0 }, Antenas = { -20, 0, 0 } }, { 0.26, Cabeza = { -8, 10, 0 }, Cuerpo = { 0, -0.2, -0.3, -6, 0, 0 }, Antenas = { 15, 0, 0 } },
			{ 0.4, Cabeza = { -24, -10, 0 }, Cuerpo = { 0, -0.2, -0.4, -8, 0, 0 }, Antenas = { -20, 0, 0 } }, { 0.54, Cabeza = { -8, -10, 0 }, Cuerpo = { 0, -0.2, -0.3, -6, 0, 0 }, Antenas = { 15, 0, 0 } },
			{ 0.68, Cabeza = { -24, 0, 0 }, Cuerpo = { 0, -0.2, -0.4, -8, 0, 0 } }, { 0.95 } },
		-- llama a la columna tamborileando y se lanza
		llamada = { { 0 }, { 0.15, Cuerpo = { 0, 0.5, 0.3, 20, 0, 0 }, Patas1 = { 28, 0, 0 }, Mandibulas = 40, Gaster = { 18, 0, 0 } }, { 0.27, Cuerpo = { 0, 0.4, 0.3, 17, 0, 0 }, Patas1 = { 8, 0, 0 }, Mandibulas = 5, Gaster = { 4, 0, 0 } },
			{ 0.4, Cuerpo = { 0, 0.5, 0.4, 21, 0, 0 }, Patas1 = { 28, 0, 0 }, Mandibulas = 42, Gaster = { 18, 0, 0 } }, { 0.55, Cuerpo = { 0, -0.3, -0.4, -9, 0, 0 }, Cabeza = { 5, 0, 0 }, Mandibulas = 40 }, { 1.25, Cuerpo = { 0, -0.2, -0.3, -7, 0, 0 }, Cabeza = { 5, 0, 0 }, Mandibulas = 30 }, { 1.5 } },
	},
	fx = {
		-- gotitas claras sobre la herida
		lamida = function(C, p)
			local r = C.raiz(p.a)
			if not r then return end
			local s = p.a:GetAttribute("Escala") or 1
			for i = 1, 5 do
				local de = r.Position + Vector3.new(C.azar:NextNumber(-0.7, 0.7), 0.9, C.azar:NextNumber(-1, 1)) * s
				local q = C.pieza({ Size = Vector3.one * 0.34 * s, Color = SALIVA[i % 3 + 1], Position = de }, 0.6)
				C.tween(q, 0.55, { Size = Vector3.new(0.5, 0.05, 0.5) * s, Transparency = 1 }, "Quad", "In")
			end
		end,
		-- rastro de olor: puntitos que van apareciendo por donde pasará la columna
		rastro = function(C, p)
			local lado = Vector3.new(-p.dir.Z, 0, p.dir.X)
			local n = math.floor(p.largo / 1.6)
			for i = 1, n do
				task.delay(i / n * p.dura * 0.6, function()
					for _, k in { -1, 0, 1 } do
						local q = C.pieza({ Size = Vector3.new(if k == 0 then 0.9 else 0.5, 0.12, 0.7), Color = ALERTA, Transparency = 0.25, CFrame = CFrame.lookAt(p.pos + p.dir * i * 1.6 + lado * k * p.ancho / 2 + Vector3.new(0, 0.14, 0), p.pos + p.dir * (i * 1.6 + 5) + lado * k * p.ancho / 2 + Vector3.new(0, 0.14, 0)) }, 1.3)
						C.tween(q, 1.3, { Transparency = 1 }, "Quad", "In")
					end
				end)
			end
		end,
	},
	habilidades = {
		{ nombre = "Nadie se queda", texto = "Corre, agarra a alguien y la trae a donde estabas. Si es una aliada herida (hasta 26 de lejos), viene protegida, le limpia lo malo y la cura 36 / 54 / 75. Si no hay heridas, agarra a la enemiga de enfrente: 22 / 32 / 46 de daño y la arrastra.",
			espera = 8, carga = 0.3, pose = "husmear", rango = 32,
			cuando = function(A, u)
				return herida(A, u, 26, 0.7) ~= nil or (u.blanco ~= nil and A.viva(u.blanco) and (A.pos(u.blanco) - A.pos(u)).Magnitude - A.radio(u.blanco) < 13)
			end,
			aviso = function(A, u)
				A.sonido("siseo", u, 0.7)
				local v = herida(A, u, 26, 0.7)
				if v then A.texto(v, "¡YA VOY!", SALIVA[2]) end
			end,
			usar = function(A, u, n)
				local m, amiga = u.mem, true
				local v = herida(A, u, 26, 0.7)
				if not v then
					v, amiga = A.objetivo(u, 15, 80), false
				end
				if not v then return false end
				local origen = A.pos(u)
				local juntas = A.radio(u) + A.radio(v)
				local d = A.plano(A.pos(v) - origen)
				local falta = d.Magnitude - juntas
				m.ocupada = true
				A.fx("polvo", { pos = A.pies(u), n = 7 })
				if falta > 0.5 then
					local t = math.clamp(falta / 70, 0.1, 0.4)
					A.mover(u, d.Unit * falta / t, t)
					if not llegar(A, u, v, t, juntas + 2) then m.ocupada = nil return end
				end
				if not A.viva(v) or (A.pos(v) - A.pos(u)).Magnitude > juntas + 6 then
					A.texto(u, "¡SE FUE!", SALIVA[1])
					m.ocupada = nil
					return
				end
				A.mirar(u, A.pos(v))
				A.pose(u, "arrastrar")
				A.sonido("morder", u, if amiga then 1.3 else 0.8)
				A.ocupar(u, 1)
				if amiga then
					A.estado(v, "armadura", 1.6, 0.5, u)
				else
					A.danar(u, v, ({ 22, 32, 46 })[n], "MANDÍBULAS", { empuje = 0 })
				end
				local sigue = A.esperar(u, 0.14)
				local vuelta = A.plano(origen - A.pos(u))
				if sigue and vuelta.Magnitude > 1 then
					local largo = if amiga then vuelta.Magnitude else math.min(vuelta.Magnitude, 16 / math.sqrt(A.escala(v)))
					local t = math.clamp(largo / 42, 0.12, 0.75)
					local vel = vuelta.Unit * largo / t
					A.mover(u, vel, t)
					if A.viva(v) and not A.tiene(v, "firme") and not A.tiene(v, "inmune") then A.mover(v, vel, t) end
					sigue = llegar(A, u, v, t, juntas + 3)
				end
				m.ocupada = nil
				if not A.viva(u) or u.mem ~= m then return end
				A.pose(u, nil)
				if not sigue or not A.viva(v) then return end
				if not amiga then
					A.estado(v, "lenta", 1.5, 0.35, u)
					A.estado(v, "marcada", 3, 0.15, u)
					return
				end
				A.pose(u, "lamer")
				A.limpiar(v)
				for _ = 1, 3 do
					if not A.viva(v) or (A.pos(v) - A.pos(u)).Magnitude > juntas + 7 then return end
					lamer(A, u, v, ({ 12, 18, 25 })[n])
					A.sonido("poner", v, 2)
					if not A.esperar(u, 0.24) then return end
				end
			end },
		{ nombre = "Columna de asalto", texto = "Marca un camino con olor, llama a 3 / 5 hermanas y marchan en fila por él: ella pega 18 / 28 y cada hermana 3 / 4 a quien pisen, y las dejan lentas. Las hermanas se quedan peleando 8 s, y a ellas también las puedes rescatar.",
			espera = 20, carga = 0.55, pose = "llamada", rango = 20,
			aviso = function(A, u, n)
				local largo, s = ({ 0, 24, 28 })[n], A.escala(u)
				A.sonido("alerta", u, 1.4)
				A.fxPropio(u, "rastro", { pos = A.pies(u), dir = A.mira(u), largo = largo, ancho = 3.4 * s, dura = 0.55 })
				local fila = {}
				for i = 1, ({ 0, 3, 5 })[n] do
					local c = A.invocar(u, { forma = 1, pos = A.frente(u, -2.6 * s - (i - 1) * 4.2, if i % 2 == 0 then 0.7 else -0.7), dura = 9.5, vida = ({ 0, 35, 45 })[n], dano = ({ 0, 3, 4 })[n], escala = 0.95, max = 5, ia = "fila" })
					A.pose(c, "llamada")
					A.fx("polvo", { pos = A.pies(c), n = 4 })
					table.insert(fila, c)
				end
				u.mem.fila = fila
				task.delay(1.6, function() for _, c in fila do c.ia = "pelea" end end) -- aunque la interrumpan, no se quedan paradas
			end,
			usar = function(A, u, n)
				local largo, dura, mira, m = ({ 0, 24, 28 })[n], 0.7, A.mira(u), u.mem
				local tropa, pisadas = { u }, {}
				for _, c in m.fila or {} do table.insert(tropa, c) end
				A.ocupar(u, dura)
				for i, c in tropa do
					if A.viva(c) then
						A.mirar(c, A.pos(c) + mira)
						A.mover(c, mira * largo / dura, dura + (i - 1) * 0.03)
						pisadas[c] = {}
					end
				end
				A.fx("temblor", { fuerza = 0.8, pos = A.pos(u) })
				A.durante(u, dura + 0.25, 0.08, function(t)
					for _, c in tropa do
						if A.viva(c) and pisadas[c] then
							for _, v in A.enemigos(u, A.pos(c) + mira * 2 * A.escala(c), 2.6 * A.escala(c)) do
								if not pisadas[c][v] then
									pisadas[c][v] = true
									A.danar(u, v, if c == u then ({ 0, 18, 28 })[n] else ({ 0, 3, 4 })[n], if c == u then "ASALTO" else nil, { empuje = 0 })
									A.estado(v, "lenta", 2, 0.35, u)
									if c == u then -- la que va adelante abre paso: las avienta a los lados
										local lado = Vector3.new(-mira.Z, 0, mira.X)
										local s = if (A.pos(v) - A.pos(u)):Dot(lado) < 0 then -1 else 1
										A.empujar(v, A.pos(v) - lado * s * 3 - mira, 42, 16)
									end
								end
							end
							if t % 0.24 < 0.08 then A.fx("polvo", { pos = A.pies(c), n = 2 }) end
						end
					end
				end)
			end },
	},
}
