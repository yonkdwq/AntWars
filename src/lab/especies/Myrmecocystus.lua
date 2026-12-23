-- Mielera mexicana: su barriga es la despensa. Da miel de boca en boca y cuelga a una hermana repleta.
local PALIDO, CLARO, CAFE, OSCURO, NEGRO = 0xC98B45, 0xDDA964, 0x8A5526, 0x54301A, 0x120C08
local MIEL, MIEL2, PLACA = 0xE88C14, 0xFFA722, 0x5E3516
local AMBAR = Color3.fromRGB(245, 165, 35)
local TONOS = { Color3.fromRGB(245, 160, 28), Color3.fromRGB(255, 196, 80), Color3.fromRGB(214, 126, 20) }
local MAXIMO = 6

-- la barriga enseña cuánta miel trae: vacía, a medias o llena
local function ponerMiel(A, u, n)
	local m = u.mem
	m.miel = math.clamp(n, 0, MAXIMO)
	A.recurso(u, "Miel", m.miel, MAXIMO, AMBAR)
	local nivel = if m.miel >= 4 then 2 elseif m.miel >= 2 then 1 else 0
	if nivel ~= m.nivel then
		m.nivel = nivel
		A.mostrar(u, "Media", nivel == 1)
		A.mostrar(u, "Llena", nivel == 2)
	end
end
-- la aliada más herida que esté cerca (sin contar a las hermanas repletas)
local function masHerida(A, u, radio, tope)
	local mejor, menor
	for _, v in A.aliadas(u, A.pos(u), radio) do
		local k = v.hum.Health / v.hum.MaxHealth
		if k < tope and not v.mem.repleta and (not menor or k < menor) then mejor, menor = v, k end
	end
	return mejor
end
-- charco pegajoso: cura a las suyas y pega a las enemigas al piso
local function derramar(A, u, pos, radio, dura, cura)
	local pasos = {}
	A.charco(u, { pos = pos, radio = radio, dura = dura, cada = 0.5, color = AMBAR, alfa = 0.25,
		enemiga = function(v)
			pasos[v] = (pasos[v] or 0) + 1
			A.estado(v, "lenta", 0.7, 0.5, u)
			if pasos[v] >= 3 and A.estado(v, "enredada", 0.9, true, u) then
				pasos[v] = 0
				A.texto(v, "¡PEGADA!", AMBAR)
			end
		end,
		aliada = function(v) if not v.mem.repleta then A.curar(u, v, cura, "MIEL") end end })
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
	nombre = "Hormiga mielera", cientifico = "Myrmecocystus mexicanus", rol = "Apoyo",
	lema = "Guarda miel en la barriga y la reparte de boca en boca.",
	real = "Vive en zonas secas de México y Estados Unidos. Algunas obreras, las repletas, cuelgan del techo del nido con el abdomen hinchado de líquido dulce y lo devuelven boca a boca cuando falta comida. En México se comen desde hace siglos.",
	stats = { vida = 0.95, dano = 0.65, velocidad = 1.05, espera = 0.95, escala = 0.95 },
	crece = { Cabeza = { 0.95, 1, 1.05, 1.08 } },
	padres = { Media = "Gaster", Llena = "Gaster", Repleta = "Gaster" },
	ocultos = { "Media", "Llena", "Repleta" },
	articulaciones = {
		Cabeza = { 0, 1.75, -1.1 }, Gaster = { 0, 1.75, 1.4 }, Cola = { 0, 1.8, 2.7 },
		MandibulaD = { 0.24, 1.55, -2.2 }, AntenaD = { 0.24, 2.0, -2.05 },
		Media = { 0, 1.75, 1.5 }, Llena = { 0, 1.75, 1.5 }, Repleta = { 0, 1.75, 1.5 },
	},
	modelo = {
		-- cuerpo delgado, claro
		{ "Torax", "caja", 0.7, 0.62, 1.6, 0, 1.7, 0, PALIDO },
		{ "Torax", "caja", 0.8, 0.62, 0.74, 0, 1.92, -0.5, CLARO, rx = -6 },
		{ "Torax", "caja", 0.54, 0.34, 0.6, 0, 1.98, 0.12, PALIDO },
		{ "Torax", "caja", 0.62, 0.66, 0.6, 0, 1.88, 0.6, CLARO, rx = 16 },
		{ "Torax", "caja", 0.32, 0.32, 0.5, 0, 1.72, -1.05, CAFE },
		{ "Torax", "caja", 0.4, 0.7, 0.2, 0, 1.82, 1.08, CLARO },
		{ "Torax", "caja", 0.24, 0.24, 0.5, 0, 1.56, 1.2, CAFE },
		-- cabeza ovalada, ojos grandes y negros (es nocturna)
		{ "Cabeza", "caja", 0.98, 0.78, 1.1, 0, 1.78, -1.72, CLARO },
		{ "Cabeza", "caja", 0.76, 0.92, 0.8, 0, 1.82, -1.6, PALIDO },
		{ "Cabeza", "caja", 0.7, 0.44, 0.3, 0, 1.62, -2.34, CAFE },
		{ "Cabeza", "caja", 0.2, 0.36, 0.42, 0.46, 1.96, -1.8, NEGRO, esp = true },
		{ "Cabeza", "caja", 0.06, 0.1, 0.12, 0.57, 2.05, -1.88, 0xF4EBDD, esp = true },
		{ "MandibulaD", "linea", 0.24, 1.55, -2.2, 0.4, 1.5, -2.66, 0.18, CAFE, esp = true },
		{ "MandibulaD", "linea", 0.4, 1.5, -2.66, 0.1, 1.48, -2.88, 0.14, OSCURO, esp = true },
		{ "AntenaD", "linea", 0.24, 2.0, -2.05, 0.85, 2.85, -2.45, 0.11, PALIDO, esp = true },
		{ "AntenaD", "linea", 0.85, 2.85, -2.45, 1.05, 2.45, -3.45, 0.1, CAFE, esp = true },
		-- barriga vacía: chica, con sus placas oscuras
		{ "Gaster", "caja", 0.7, 0.6, 0.36, 0, 1.78, 1.55, CAFE },
		{ "Gaster", "caja", 1.02, 0.9, 0.9, 0, 1.82, 2.1, MIEL },
		{ "Gaster", "caja", 1.06, 0.3, 0.34, 0, 2.16, 1.9, PLACA },
		{ "Gaster", "caja", 1.06, 0.3, 0.26, 0, 2.16, 2.36, PLACA },
		{ "Cola", "caja", 0.8, 0.7, 0.4, 0, 1.8, 2.72, MIEL },
		{ "Cola", "caja", 0.44, 0.4, 0.3, 0, 1.78, 3.0, PLACA },
		-- patas larguísimas y delgadas
		{ "PataD1", "linea", 0.34, 1.6, -0.5, 1.35, 2.7, -1.25, 0.18, PALIDO, esp = true },
		{ "PataD1", "linea", 1.35, 2.7, -1.25, 2.3, 0.1, -2.35, 0.12, CAFE, esp = true },
		{ "PataD2", "linea", 0.34, 1.6, 0.05, 1.6, 2.8, 0.05, 0.18, PALIDO, esp = true },
		{ "PataD2", "linea", 1.6, 2.8, 0.05, 2.8, 0.1, 0.1, 0.12, CAFE, esp = true },
		{ "PataD3", "linea", 0.34, 1.6, 0.6, 1.55, 2.85, 1.35, 0.18, PALIDO, esp = true },
		{ "PataD3", "linea", 1.55, 2.85, 1.35, 2.75, 0.1, 2.9, 0.12, CAFE, esp = true },
		-- a medias: una bola de miel que se transparenta
		{ "Media", "bola", 1.96, 1.96, 1.96, 0, 1.86, 2.4, MIEL2, alfa = 0.4 },
		{ "Media", "caja", 1.12, 1.12, 1.12, 0, 1.86, 2.42, MIEL },
		{ "Media", "caja", 0.8, 0.14, 0.26, 0, 2.78, 2.1, PLACA, rx = -18 },
		{ "Media", "caja", 0.8, 0.14, 0.26, 0, 2.76, 2.74, PLACA, rx = 20 },
		{ "Media", "caja", 0.4, 0.4, 0.14, 0, 1.86, 3.38, PLACA },
		-- llena: una uva de ámbar
		{ "Llena", "bola", 2.9, 2.9, 2.9, 0, 2.0, 2.8, MIEL2, alfa = 0.4 },
		{ "Llena", "caja", 1.8, 1.3, 1.32, 0, 2.0, 2.8, MIEL },
		{ "Llena", "caja", 1.3, 1.8, 1.3, 0, 2.0, 2.8, MIEL },
		{ "Llena", "caja", 1.32, 1.32, 1.8, 0, 2.0, 2.8, MIEL },
		{ "Llena", "caja", 1.0, 0.16, 0.3, 0, 3.15, 1.98, PLACA, rx = -35 },
		{ "Llena", "caja", 1.2, 0.16, 0.32, 0, 3.44, 2.8, PLACA },
		{ "Llena", "caja", 1.0, 0.16, 0.3, 0, 3.15, 3.62, PLACA, rx = 35 },
		{ "Llena", "caja", 0.7, 0.16, 0.26, 0, 2.5, 4.13, PLACA, rx = 70 },
		{ "Llena", "caja", 0.16, 0.5, 0.26, 1.42, 2.2, 2.8, PLACA, esp = true },
		-- la repleta que se cuelga (solo la hermana de la F)
		{ "Repleta", "bola", 4.4, 4.4, 4.4, 0, 2.4, 3.3, MIEL2, alfa = 0.4 },
		{ "Repleta", "caja", 2.8, 2.0, 2.02, 0, 2.4, 3.3, MIEL },
		{ "Repleta", "caja", 2.0, 2.8, 2.0, 0, 2.4, 3.3, MIEL },
		{ "Repleta", "caja", 2.02, 2.02, 2.8, 0, 2.4, 3.3, MIEL },
		{ "Repleta", "caja", 1.4, 0.2, 0.42, 0, 4.18, 2.04, PLACA, rx = -35 },
		{ "Repleta", "caja", 1.7, 0.2, 0.46, 0, 4.6, 3.3, PLACA },
		{ "Repleta", "caja", 1.4, 0.2, 0.42, 0, 4.18, 4.56, PLACA, rx = 35 },
		{ "Repleta", "caja", 1.0, 0.2, 0.36, 0, 3.15, 5.36, PLACA, rx = 70 },
		{ "Repleta", "caja", 0.2, 0.7, 0.36, 2.18, 2.7, 3.3, PLACA, esp = true },
	},
	pasiva = { nombre = "Barriga de reserva", texto = "Guarda hasta 6 gotas de miel: gana al morder, con el tiempo y mucho más rápido junto a su repleta. Se le ve en la barriga. Casi vacía corre 20 % más. Si muere, la miel que traía queda en el piso." },
	alNacer = function(A, u) ponerMiel(A, u, 4) end,
	alPulso = function(A, u)
		local m = u.mem
		if m.repleta then return end
		local suma = 0.1
		for _, x in u.crias or {} do
			if A.viva(x) and x.mem.repleta and (A.pos(x) - A.pos(u)).Magnitude < 9 * A.escala(x) then suma = 0.6 end
		end
		if m.miel < MAXIMO then ponerMiel(A, u, m.miel + suma) end
		if m.miel < 2 then A.estado(u, "rapida", 0.8, 0.2, u) end
	end,
	alMorder = function(A, u) if not u.mem.repleta then ponerMiel(A, u, u.mem.miel + 0.5) end end,
	alMorir = function(A, u)
		local m = u.mem
		local pos = A.pies(u)
		if m.repleta then
			local n, radio = m.n, ({ 0, 10, 12 })[m.n]
			A.fxPropio(u, "revienta", { pos = pos, radio = radio })
			A.sonido("desplome", u, 1.7)
			for _, v in A.enemigos(u, pos, radio) do A.danar(m.duena, v, ({ 0, 14, 22 })[n], "MIEL", { empuje = 0 }) end
			derramar(A, m.duena, pos, radio, 6, ({ 0, 2.5, 3.5 })[n])
		elseif (m.miel or 0) >= 2 then
			A.fxPropio(u, "revienta", { pos = pos, radio = 4 + m.miel * 0.5 })
			derramar(A, u, pos, 4 + m.miel * 0.5, 5, 2)
		end
	end,
	poses = {
		buche = { { 0 }, { 0.14, Cuerpo = { 0, 0.1, 0.3, 8, 0, 0 }, Gaster = { -18, 0, 0 }, Cabeza = { 16, 0, 0 } }, { 0.26, Cuerpo = { 0, 0, -0.3, -6, 0, 0 }, Gaster = { 14, 0, 0 }, Cabeza = { 8, 0, 0 }, Mandibulas = 30 }, { 0.5 } },
		-- frente a frente, bombeando la barriga en cada sorbo
		trofalaxis = { { 0 }, { 0.1, Cuerpo = { 0, 0.4, -0.4, 14, 0, 0 }, Cabeza = { 14, 0, 0 }, Mandibulas = 32, Antenas = { 25, -20, 0 }, Gaster = { -14, 0, 0 } },
			{ 0.22, Cuerpo = { 0, 0.4, -0.6, 12, 0, 0 }, Cabeza = { 20, 0, 0 }, Mandibulas = 32, Antenas = { 5, 15, 0 }, Gaster = { 16, 0, 0 } },
			{ 0.34, Cuerpo = { 0, 0.4, -0.4, 14, 0, 0 }, Cabeza = { 14, 0, 0 }, Mandibulas = 32, Antenas = { 25, -20, 0 }, Gaster = { -14, 0, 0 } },
			{ 0.46, Cuerpo = { 0, 0.4, -0.6, 12, 0, 0 }, Cabeza = { 20, 0, 0 }, Mandibulas = 32, Antenas = { 5, 15, 0 }, Gaster = { 16, 0, 0 } },
			{ 0.58, Cuerpo = { 0, 0.4, -0.4, 14, 0, 0 }, Cabeza = { 14, 0, 0 }, Mandibulas = 32, Antenas = { 25, -20, 0 }, Gaster = { -14, 0, 0 } },
			{ 0.7, Cuerpo = { 0, 0.4, -0.6, 12, 0, 0 }, Cabeza = { 20, 0, 0 }, Mandibulas = 32, Antenas = { 5, 15, 0 }, Gaster = { 16, 0, 0 } }, { 1.0 } },
		llamar = { { 0 }, { 0.2, Cuerpo = { 0, 0.5, 0.3, 24, 0, 0 }, Patas1 = { 30, 0, 0 }, Antenas = { 30, 0, 0 } }, { 0.35, Cuerpo = { 0, 0.5, 0.3, 24, 0, 0 }, Patas1 = { 10, 0, 0 }, Antenas = { -20, 0, 0 } },
			{ 0.5, Cuerpo = { 0, -0.2, -0.4, -8, 0, 0 }, Cabeza = { -14, 0, 0 }, Gaster = { -16, 0, 0 } }, { 0.85 } },
		-- la repleta descansa sobre su barriga, con el cuerpo en alto
		repleta = { mantiene = true, { 0 }, { 0.5, Cuerpo = { 0, 0.5, 0, 26, 0, 0 }, Gaster = { 26, 0, 0 }, Cabeza = { -10, 0, 0 }, Patas1 = { 30, 0, 0 }, Patas2 = { 0, 0, 14 } } },
	},
	fx = {
		-- gotas que pasan de una boca a la otra
		gota = function(C, p)
			for i = 1, p.n or 3 do
				task.delay((i - 1) * 0.05, function()
					local a, b = C.raiz(p.a), C.raiz(p.b)
					if not a or not b then return end
					local t = 0.55 * math.sqrt(p.a:GetAttribute("Escala") or 1)
					local q = C.pieza({ Size = Vector3.one * t, Color = TONOS[(i - 1) % 3 + 1], Transparency = 0.1, Position = a.Position }, 0.6)
					C.cuadros(0.3, function(k)
						local d = b.Position - a.Position
						local de = a.Position + (if d.Magnitude > 4 then d.Unit * 1.5 else Vector3.zero)
						q.CFrame = CFrame.new(de:Lerp(b.Position, k) + Vector3.new(0, 0.6 + math.sin(k * math.pi) * d.Magnitude * 0.12, 0)) * CFrame.Angles(k * 3, k * 2, 0)
					end, function() q:Destroy() end)
				end)
			end
		end,
		-- la barriga revienta y la miel escurre
		revienta = function(C, p)
			C.efectos.estallido({ pos = p.pos + Vector3.new(0, 2, 0), color = TONOS, n = math.floor(p.radio * 2.4), fuerza = p.radio * 2.2, tam = 0.95, dura = 0.8 })
			for i = 1, 10 do
				local a = i / 10 * 6.28
				local fin = p.pos + Vector3.new(math.cos(a), 0, math.sin(a)) * p.radio * C.azar:NextNumber(0.45, 0.95)
				local t = C.azar:NextNumber(1, 2)
				local q = C.pieza({ Size = Vector3.one * 0.7, Color = TONOS[i % 3 + 1], Position = p.pos + Vector3.new(0, 1.5, 0), Transparency = 0.1 }, 2.4)
				C.cuadros(0.4, function(k) q.Position = (p.pos + Vector3.new(0, 1.5, 0)):Lerp(fin, k) + Vector3.new(0, math.sin(k * math.pi) * 3, 0) end, function()
					q.Size = Vector3.new(t, 0.36, t)
					q.Position = fin + Vector3.new(0, 0.18, 0)
					C.tween(q, 1.6, { Size = Vector3.new(t * 1.6, 0.3, t * 1.6), Transparency = 1 }, "Quad", "In")
				end)
			end
			C.temblar(0.5, p.pos)
		end,
	},
	habilidades = {
		{ nombre = "Boca a boca", texto = "Corre con la aliada más herida que esté cerca y le da 3 tragos de miel: 12 / 17 / 24 cada uno (gasta una gota por trago). Lo que sobra se vuelve una capa que aguanta golpes. Si no hay nadie herida, se la toma ella.",
			espera = 5, carga = 0.25, pose = "buche", rango = 45,
			cuando = function(A, u)
				return u.mem.miel >= 2 and (masHerida(A, u, 22, 0.8) ~= nil or u.hum.Health < u.hum.MaxHealth * 0.6)
			end,
			usar = function(A, u, n)
				local m, trago = u.mem, ({ 12, 17, 24 })[n]
				if m.miel < 1 then A.texto(u, "SIN MIEL", AMBAR) return false end
				local v = masHerida(A, u, 24, 0.97)
				if not v and u.hum.Health < u.hum.MaxHealth * 0.97 then v = u end
				v = v or A.aliadas(u, A.pos(u), 14)[1]
				if not v or v.mem.repleta then return false end
				local juntas = A.radio(u) + A.radio(v) + 1.5
				if v ~= u then
					local d = A.plano(A.pos(v) - A.pos(u))
					local falta = d.Magnitude - juntas
					if falta > 1 then
						local t = math.clamp(falta / 60, 0.12, 0.4)
						A.mover(u, d.Unit * falta / t, t)
						A.fx("polvo", { pos = A.pies(u), n = 5 })
						if not llegar(A, u, v, t, juntas + 2) then return end
					end
					if not A.viva(v) then return end
					A.mirar(u, A.pos(v))
				end
				A.pose(u, "trofalaxis")
				A.ocupar(u, 0.75)
				for _ = 1, 3 do
					if not A.viva(v) or m.miel < 1 or (A.pos(v) - A.pos(u)).Magnitude > juntas + 7 then break end
					ponerMiel(A, u, m.miel - 1)
					if v ~= u then A.fxPropio(u, "gota", { a = u.modelo, b = v.modelo, n = 3 }) end
					A.sonido("poner", v, 1.7)
					local sobra = trago - A.curar(u, v, trago, "MIEL")
					if sobra >= 1 then
						A.estado(v, "escudo", 5, math.min((A.tiene(v, "escudo") or 0) + sobra, trago * 2), u)
						A.fx("aura", { modelo = v.modelo, color = AMBAR, n = 5, dura = 0.4 })
					end
					if not A.esperar(u, 0.24) then break end
				end
			end },
		{ nombre = "Hermana repleta", texto = "Trae a una hermana hinchada de miel (90 / 140 de vida, 10 s). Cura 6 / 8 por segundo a las suyas y a ti te rellena la barriga. Al acabarse, o si la matan, revienta: 14 / 22 de daño y un charco que cura a las tuyas y pega al piso a las enemigas.",
			espera = 22, carga = 0.5, pose = "llamar", rango = 16,
			aviso = function(A, u, n)
				A.fx("aviso", { pos = A.frente(u, 4.5 * A.escala(u)), radio = ({ 0, 10, 12 })[n], dura = 0.5, color = AMBAR })
				A.sonido("cavar", u, 0.9)
			end,
			usar = function(A, u, n)
				local pos = A.frente(u, 4.5 * A.escala(u))
				local r = A.invocar(u, { especie = "Myrmecocystus", forma = 1, ia = "quieta", pos = pos, dura = 11.5, vida = ({ 0, 90, 140 })[n], dano = 0, escala = ({ 0, 1.3, 1.55 })[n], velocidad = 0, max = 1 })
				local m = r.mem
				ponerMiel(A, r, 0)
				m.repleta, m.duena, m.n = true, u, n
				A.mostrar(r, "Repleta", true)
				A.estado(r, "firme", 12, true, u)
				A.pose(r, "repleta")
				A.fx("polvo", { pos = pos, n = 12, fuerza = 16 })
				A.sonido("caida", r, 0.8)
				local radio = ({ 0, 11, 13 })[n]
				task.spawn(function()
					for _ = 1, 10 do
						task.wait(1)
						if not A.viva(r) or not r.mem.repleta then return end
						local van = 0
						for _, v in A.aliadas(r, A.pos(r), radio) do
							if v.hum.Health < v.hum.MaxHealth * 0.99 and van < 5 then
								van += 1
								A.fxPropio(r, "gota", { a = r.modelo, b = v.modelo, n = 2 })
								A.curar(u, v, ({ 0, 6, 8 })[n], "MIEL")
							end
						end
					end
					if A.viva(r) then r.hum.Health = 0 end -- ya dio todo: revienta igual que si la matan
				end)
			end },
	},
}
