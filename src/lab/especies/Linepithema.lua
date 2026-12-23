-- Hormiga argentina: chiquita, lisa y veloz. Sola no es nada; su fuerza son los caminos de olor y la supercolonia.
local MIEL, CLARO, CAFE, OSCURO = 0xA9713F, 0xC99559, 0x84532D, 0x5A3720
local PATA, PALIDO, OJO = 0xD3A469, 0xE6C48E, 0x1B120D
local OLOR, OLOR2 = Color3.fromRGB(196, 128, 40), Color3.fromRGB(150, 92, 30)
local PLANO = Vector3.new(1, 0, 1)
local TRAMO = 4 -- studs por tramo de carretera
local CRIA = { escala = 0.62, vida = 34, dano = 5, dura = 11, max = 6 }

local function enCarretera(A, mem, v)
	local ancho = 2.4 + A.radio(v) * 0.6
	local p = A.pos(v)
	for _, c in mem.camino or {} do
		if ((p - c.pos) * PLANO).Magnitude < ancho and math.abs(p.Y - c.pos.Y) < 12 then return true end
	end
	return false
end
-- un solo reloj por hormiga: acelera a las suyas y deja oliendo a las enemigas que pisen
local function vigilar(A, u, mem)
	if mem.vigila then return end
	mem.vigila = true
	task.spawn(function()
		while u.mem == mem and A.viva(u) and mem.camino[1] do
			while mem.camino[1] and os.clock() > mem.camino[1].hasta do table.remove(mem.camino, 1) end
			for _, v in A.aliadas(u, A.pos(u), 160, true) do
				if enCarretera(A, mem, v) then A.estado(v, "rapida", 0.6, 0.45, u) end
			end
			for _, v in A.enemigos(u, A.pos(u), 160) do
				if enCarretera(A, mem, v) then A.estado(v, "marcada", 1, 0.15, u) end
			end
			task.wait(0.2)
		end
		mem.vigila = nil
	end)
end
local function pintar(A, u, mem, de, a, dura)
	table.insert(mem.camino, { pos = (de + a) / 2, hasta = os.clock() + dura })
	while #mem.camino > 60 do table.remove(mem.camino, 1) end
	A.fxPropio(u, "tramo", { de = de, a = a, dura = dura })
end
local function llamarObrera(A, u, pos)
	A.fx("polvo", { pos = pos, n = 4, fuerza = 8 })
	return A.invocar(u, { pos = pos, escala = CRIA.escala, vida = CRIA.vida, dano = CRIA.dano, dura = CRIA.dura, max = CRIA.max })
end
local function unidas(u)
	return if u.mem.unidas and os.clock() < u.mem.hasta then u.mem.unidas else nil
end

return {
	nombre = "Hormiga argentina", cientifico = "Linepithema humile", rol = "Apoyo",
	lema = "Traza carreteras de olor y pelea como si todas fueran una.",
	real = "Es chiquita y no tiene aguijón. Nació en Sudamérica y viajó con la gente a muchos países. Sus nidos no pelean entre sí: se unen en supercolonias enormes, conectadas por caminos de olor muy transitados, y así sacan a hormigas más grandes que ellas.",
	stats = { vida = 0.78, dano = 0.68, velocidad = 1.2, espera = 0.8, escala = 0.82 },
	crece = { Gaster = { 1, 1.02, 1.04, 1.07 } },
	articulaciones = {
		Cabeza = { 0, 1.42, -1.2 }, Gaster = { 0, 1.2, 1.35 }, Cola = { 0, 1.35, 2.5 },
		MandibulaD = { 0.24, 1.22, -2.5 }, AntenaD = { 0.2, 1.68, -2.35 },
	},
	modelo = {
		-- tórax bajo y liso, con un escalón antes de la cintura
		{ "Torax", "caja", 0.72, 0.6, 0.9, 0, 1.42, -0.5, MIEL },
		{ "Torax", "caja", 0.54, 0.18, 0.78, 0, 1.75, -0.46, CLARO },
		{ "Torax", "caja", 0.36, 0.34, 0.4, 0, 1.4, -1.08, CAFE },
		{ "Torax", "caja", 0.52, 0.46, 0.4, 0, 1.34, 0.12, CAFE },
		{ "Torax", "caja", 0.58, 0.58, 0.54, 0, 1.4, 0.5, MIEL },
		{ "Torax", "caja", 0.42, 0.16, 0.4, 0, 1.72, 0.48, CLARO, rx = 14 },
		-- una sola escama parada en la cintura
		{ "Torax", "caja", 0.2, 0.22, 0.6, 0, 1.12, 1.02, OSCURO },
		{ "Torax", "caja", 0.44, 0.66, 0.2, 0, 1.44, 1.04, CLARO, rx = -12 },
		-- cabeza en forma de gota: ancha atrás, fina adelante
		{ "Cabeza", "caja", 1.02, 0.66, 0.56, 0, 1.5, -1.6, MIEL },
		{ "Cabeza", "caja", 0.9, 0.62, 0.62, 0, 1.46, -2.02, MIEL },
		{ "Cabeza", "caja", 0.64, 0.5, 0.36, 0, 1.36, -2.42, CLARO },
		{ "Cabeza", "caja", 0.7, 0.16, 0.8, 0, 1.84, -1.78, CLARO },
		{ "Cabeza", "caja", 0.34, 0.4, 0.22, 0.3, 1.5, -1.3, CAFE, esp = true },
		{ "Cabeza", "caja", 0.14, 0.26, 0.3, 0.42, 1.62, -2.16, OJO, esp = true },
		{ "MandibulaD", "linea", 0.24, 1.22, -2.5, 0.36, 1.16, -2.82, 0.18, CAFE, esp = true },
		{ "MandibulaD", "linea", 0.36, 1.16, -2.82, 0.08, 1.12, -3.06, 0.14, OSCURO, esp = true },
		-- antenas largas, siempre leyendo el piso
		{ "AntenaD", "linea", 0.2, 1.68, -2.35, 0.95, 2.45, -2.5, 0.11, CAFE, esp = true },
		{ "AntenaD", "linea", 0.95, 2.45, -2.5, 1.15, 1.45, -3.5, 0.1, CLARO, esp = true },
		{ "AntenaD", "linea", 1.15, 1.45, -3.5, 0.95, 0.75, -4.05, 0.11, PALIDO, esp = true },
		-- abdomen en gota, lustroso, con orillas claras que dejan ver el buche lleno
		{ "Gaster", "caja", 0.62, 0.52, 0.4, 0, 1.24, 1.55, CAFE },
		{ "Gaster", "caja", 0.94, 0.82, 0.74, 0, 1.32, 2.04, MIEL },
		{ "Gaster", "caja", 0.97, 0.85, 0.1, 0, 1.32, 1.76, CLARO },
		{ "Gaster", "caja", 0.6, 0.16, 0.72, 0, 1.75, 2.08, CLARO },
		{ "Cola", "caja", 1.0, 0.88, 0.62, 0, 1.33, 2.72, MIEL },
		{ "Cola", "caja", 1.03, 0.91, 0.1, 0, 1.33, 2.42, CLARO },
		{ "Cola", "caja", 0.8, 0.7, 0.44, 0, 1.28, 3.22, CAFE },
		{ "Cola", "caja", 0.83, 0.73, 0.1, 0, 1.28, 3.04, CLARO },
		{ "Cola", "caja", 0.54, 0.46, 0.36, 0, 1.2, 3.58, CAFE },
		{ "Cola", "caja", 0.26, 0.22, 0.24, 0, 1.13, 3.84, PALIDO },
		-- patas claras y delgadas, cuerpo pegado al piso
		{ "PataD1", "linea", 0.3, 1.25, -0.65, 1.25, 1.95, -1.3, 0.18, CLARO, esp = true },
		{ "PataD1", "linea", 1.25, 1.95, -1.3, 2.05, 0.1, -2.3, 0.12, PATA, esp = true },
		{ "PataD2", "linea", 0.3, 1.25, 0.0, 1.4, 2.0, 0.05, 0.18, CLARO, esp = true },
		{ "PataD2", "linea", 1.4, 2.0, 0.05, 2.4, 0.1, 0.2, 0.12, PATA, esp = true },
		{ "PataD3", "linea", 0.3, 1.25, 0.5, 1.35, 2.1, 1.3, 0.18, CLARO, esp = true },
		{ "PataD3", "linea", 1.35, 2.1, 1.3, 2.25, 0.1, 2.6, 0.12, PATA, esp = true },
	},
	pasiva = { nombre = "Reclutamiento", texto = "Tu mordida deja olor 3 s: esa enemiga recibe 6 % más daño por cada aliada que tenga cerca, hasta 30 %." },
	alMorder = function(A, u, v)
		if u.cria then return end
		local cerca = #A.aliadas(u, A.pos(v), 12)
		if cerca > 0 then A.estado(v, "marcada", 3, math.min(0.3, cerca * 0.06), u) end
		local lista = unidas(u)
		if not lista then return end
		-- ataque en grupo: las enlazadas que estén junto a la víctima muerden al mismo tiempo
		local cuantas = 0
		for _, w in lista do
			if w ~= u and cuantas < 4 and A.viva(w) and A.viva(v) and ((A.pos(w) - A.pos(v)) * PLANO).Magnitude < 6 + A.radio(v) + A.radio(w) then
				cuantas += 1
				if w.cria then
					A.mirar(w, A.pos(v))
					A.pose(w, "montonazo", 1.3)
				end
			end
		end
		if cuantas > 0 then A.danar(u, v, cuantas * (if u.forma >= 4 then 6 else 4), "TODAS x" .. cuantas, { empuje = 0 }) end
	end,
	poses = {
		-- arrastra la punta del abdomen pintando el piso mientras corre
		rastrear = { { 0 }, { 0.15, Gaster = { 24, 14, 0 }, Cola = { 26, 8, 0 }, Cabeza = { -14, 0, 0 }, Antenas = { -20, 0, 0 } },
			{ 0.4, Gaster = { 26, -14, 0 }, Cola = { 28, -8, 0 }, Cabeza = { -14, 8, 0 }, Antenas = { -28, 0, 0 } },
			{ 0.7, Gaster = { 24, 14, 0 }, Cola = { 26, 8, 0 }, Cabeza = { -14, -8, 0 }, Antenas = { -20, 0, 0 } },
			{ 1.0, Gaster = { 26, -14, 0 }, Cola = { 28, -8, 0 }, Cabeza = { -14, 8, 0 }, Antenas = { -28, 0, 0 } },
			{ 1.4, Gaster = { 24, 14, 0 }, Cola = { 26, 8, 0 }, Cabeza = { -14, -8, 0 }, Antenas = { -20, 0, 0 } },
			{ 1.8, Gaster = { 26, -14, 0 }, Cola = { 28, -8, 0 }, Cabeza = { -14, 8, 0 }, Antenas = { -28, 0, 0 } },
			{ 2.2, Gaster = { 24, 14, 0 }, Cola = { 26, 8, 0 }, Cabeza = { -14, -8, 0 }, Antenas = { -20, 0, 0 } },
			{ 2.6, Gaster = { 24, 0, 0 }, Cola = { 26, 0, 0 }, Cabeza = { -10, 0, 0 } }, { 2.9 } },
		-- levanta el abdomen y tamborilea con las antenas para llamar a todas
		llamar = { { 0 }, { 0.18, Gaster = { 15, 0, 0 }, Cuerpo = { 0, -0.45, 0, 0, 0, 0 }, Cabeza = { -14, 0, 0 } },
			{ 0.36, Gaster = { -60, 0, 0 }, Cola = { -25, 0, 0 }, Cuerpo = { 0, 0.5, 0, -10, 0, 0 }, Cabeza = { 22, 0, 0 }, Antenas = { 35, -20, 0 }, Mandibulas = 25 },
			{ 0.5, Gaster = { -74, 0, 0 }, Cola = { -32, 0, 0 }, Cuerpo = { 0, 0.6, 0, -12, 0, 0 }, Cabeza = { 26, 0, 0 }, Antenas = { -10, 15, 0 }, Mandibulas = 30 },
			{ 0.62, Gaster = { -68, 8, 0 }, Cola = { -30, 0, 0 }, Cuerpo = { 0, 0.6, 0, -12, 0, 0 }, Cabeza = { 24, 0, 0 }, Antenas = { 35, -20, 0 }, Mandibulas = 30 },
			{ 0.76, Gaster = { -74, -8, 0 }, Cola = { -32, 0, 0 }, Cuerpo = { 0, 0.6, 0, -12, 0, 0 }, Cabeza = { 26, 0, 0 }, Antenas = { -10, 15, 0 }, Mandibulas = 30 }, { 1.15 } },
		montonazo = { { 0 }, { 0.08, Cuerpo = { 0, 0.3, 0.5, 14, 0, 0 }, Mandibulas = 40 }, { 0.17, Cuerpo = { 0, 0, -1.6, -8, 0, 0 }, Cabeza = { -10, 0, 0 }, Mandibulas = 0 }, { 0.4 } },
	},
	habilidades = {
		{ nombre = "Carretera de olor", texto = "Pinta 12 studs al frente y luego por donde corras 2.6 s. Dura 9 s: tú y las tuyas van 45 % más rápido encima, y la enemiga que la pise recibe 15 % más daño. Por ella llegan 2 / 3 / 4 obreras.",
			espera = 10, carga = 0.2, pose = "rastrear", rango = 30,
			usar = function(A, u, n)
				local mem, dura = u.mem, 9
				mem.camino = mem.camino or {}
				A.sonido("siseo", u, 2.2)
				local m, p = A.mira(u), A.pies(u)
				for i = 1, 3 do
					pintar(A, u, mem, p + m * TRAMO * (i - 1), p + m * TRAMO * i, dura)
				end
				vigilar(A, u, mem)
				local ultimo, faltan, sigue = p, n + 1, os.clock() + 0.15
				A.durante(u, 2.6, 0.06, function()
					if u.mem ~= mem then return true end
					local q = A.pies(u)
					local d = (q - ultimo) * PLANO
					local t = ((q - p) * PLANO):Dot(m)
					if t > 0 and t < TRAMO * 3 and ((q - p) * PLANO - m * t).Magnitude < 3 then ultimo = q -- sigue sobre lo que ya pintó al frente
					elseif d.Magnitude > TRAMO * 3 then ultimo = q -- la movieron de golpe: empieza otro pedazo
					elseif d.Magnitude >= TRAMO then
						pintar(A, u, mem, ultimo, q, dura)
						ultimo = q
						vigilar(A, u, mem)
					end
					if faltan > 0 and os.clock() > sigue then
						faltan -= 1
						sigue += 0.3
						llamarObrera(A, u, p - m * 4 * A.escala(u) + Vector3.new(m.Z, 0, -m.X) * (if faltan % 2 == 0 then 2 else -2))
					end
				end)
			end },
		{ nombre = "Somos una", texto = "Supercolonia: une a tus aliadas a 18 / 22 studs, o donde sea si pisan tu carretera, por 8 s. La mitad de cada golpe se reparte entre todas, comparten comida (cura 8 / 12 cada 2 s) y las que rodean a tu víctima muerden contigo. Si faltan, llegan obreras.",
			espera = 20, carga = 0.45, pose = "llamar", rango = 14,
			aviso = function(A, u, n)
				A.fx("aviso", { pos = A.pies(u), radio = ({ 0, 18, 22 })[n], dura = 0.45, color = OLOR })
				A.sonido("alerta", u, 2)
			end,
			usar = function(A, u, n)
				local mem, r, dura = u.mem, ({ 0, 18, 22 })[n], 8
				local lista = { u }
				for _, v in A.aliadas(u, A.pos(u), 160) do
					if #lista < 8 and (((A.pos(v) - A.pos(u)) * PLANO).Magnitude < r or enCarretera(A, mem, v)) then table.insert(lista, v) end
				end
				for i = #lista, 3 do
					local a = i / 3 * math.pi * 2
					table.insert(lista, llamarObrera(A, u, A.pies(u) + Vector3.new(math.cos(a), 0, math.sin(a)) * (4 + 2 * A.escala(u))))
				end
				mem.unidas, mem.hasta = lista, os.clock() + dura
				A.fx("anillo", { pos = A.pies(u), radio = r, color = OLOR, neon = false, alto = 1.5 })
				A.texto(u, "¡SOMOS UNA! x" .. #lista, OLOR)
				A.sonido("alerta", u, 1.5)
				for i, v in lista do
					if v ~= u and v.especie.id == u.especie.id then A.pose(v, "llamar") end
					if #lista > 1 then A.fxPropio(u, "enlace", { a = v.modelo, b = lista[i % #lista + 1].modelo, dura = dura }) end
				end
				-- reparte los golpes: la que lo recibe recupera la mitad y las demás pagan un poco cada una
				local vida, brillo, comida = {}, 0, os.clock() + 0.5
				while os.clock() < mem.hasta and mem.unidas == lista and u.mem == mem and A.viva(u) do
					local toca = os.clock() > comida
					if toca then comida += 2 end
					for _, v in lista do
						if not A.viva(v) then continue end
						local perdio = (vida[v] or v.hum.Health) - v.hum.Health
						if perdio > 2 then
							local otras = {}
							for _, w in lista do if w ~= v and A.viva(w) then table.insert(otras, w) end end
							local pagado, quienes = 0, {}
							for _, w in otras do
								local cuota = math.min(perdio * 0.35 / #otras, w.hum.Health - 5)
								if cuota > 0 then
									w.hum.Health -= cuota
									pagado += cuota
									if vida[w] then vida[w] -= cuota end
									table.insert(quienes, w.modelo)
								end
							end
							if pagado > 0 then
								v.hum.Health = math.min(v.hum.MaxHealth, v.hum.Health + pagado / 0.7)
								if os.clock() > brillo then
									brillo = os.clock() + 0.3
									A.fxPropio(u, "reparto", { a = v.modelo, b = quienes })
								end
							end
						end
						if toca then A.curar(u, v, ({ 0, 8, 12 })[n]) end
						vida[v] = v.hum.Health
					end
					task.wait(0.1)
				end
			end },
	},
	fx = {
		-- mancha de olor en el piso con tráfico de hormiguitas encima
		tramo = function(C, p)
			local d = p.a - p.de
			local largo = d.Magnitude
			if largo < 0.5 then return end
			local base = CFrame.lookAt(p.de, p.a)
			local suelo = {}
			for i = 1, 2 do
				table.insert(suelo, C.pieza({ Size = Vector3.new(0.1, 0.08, largo * 0.56), Color = if i == 1 then OLOR else OLOR2, Transparency = 0.4, CFrame = base * CFrame.new(C.azar:NextNumber(-0.25, 0.25), 0.07 + i * 0.02, -largo * (i * 0.5 - 0.25)) }, p.dura + 0.6))
				C.tween(suelo[i], 0.25, { Size = Vector3.new(C.azar:NextNumber(1.1, 2.1), 0.08, largo * 0.56) })
			end
			for i = 1, 2 do
				table.insert(suelo, C.pieza({ Size = Vector3.new(0.5, 0.1, 0.5), Color = OLOR, Transparency = 0.3, CFrame = base * CFrame.new((i * 2 - 3) * C.azar:NextNumber(1.3, 1.8), 0.08, -largo * C.azar:NextNumber()) * CFrame.Angles(0, i, 0) }, p.dura + 0.6))
			end
			local bicho = {}
			for i, t in { Vector3.new(0.38, 0.34, 0.42), Vector3.new(0.26, 0.26, 0.46), Vector3.new(0.48, 0.42, 0.64) } do
				bicho[i] = C.pieza({ Size = t, Color = Color3.fromHex(string.format("%06X", if i == 2 then CLARO else CAFE)), CFrame = base })
			end
			local lado = C.azar:NextNumber(-0.7, 0.7)
			C.cuadros(p.dura, function(k)
				-- todos los tramos llevan el mismo reloj: se ve una sola fila que no se corta
				local z = (os.clock() * 2.2) % 1 * largo
				local c = base * CFrame.new(lado + math.sin(z * 2) * 0.12, 0.3, -z)
				bicho[1].CFrame, bicho[2].CFrame, bicho[3].CFrame = c * CFrame.new(0, 0, -0.46), c, c * CFrame.new(0, 0.03, 0.56)
			end, function()
				for _, q in bicho do q:Destroy() end
				for _, q in suelo do C.tween(q, 0.5, { Transparency = 1 }) end
			end)
		end,
		-- gotitas de olor que van de una a otra por el piso
		enlace = function(C, p)
			for i = 1, 3 do
				local q = C.pieza({ Size = Vector3.one * 0.38, Color = if i == 2 then OLOR2 else OLOR, Transparency = 0.15 })
				C.cuadros(p.dura, function(k)
					local a, b = C.raiz(p.a), C.raiz(p.b)
					if not a or not b then error("ya no") end
					local s = (k * p.dura * 0.9 + i / 3) % 1
					local de, al = a.Position, b.Position
					q.CFrame = CFrame.new(de:Lerp(al, s) + Vector3.new(0, math.sin(s * math.pi) * 1.6, 0)) * CFrame.Angles(s * 6, s * 4, 0)
					q.Size = Vector3.one * (0.2 + 0.35 * math.sin(s * math.pi))
				end, function() q:Destroy() end)
			end
		end,
		reparto = function(C, p)
			local a = C.raiz(p.a)
			if not a then return end
			local de = a.Position
			for _, m in p.b do
				local q = C.pieza({ Size = Vector3.one * 0.7, Color = Color3.fromRGB(226, 96, 58), Position = de }, 0.4)
				C.cuadros(0.32, function(k)
					local b = C.raiz(m)
					if not b then error("ya no") end
					q.Position = de:Lerp(b.Position, k) + Vector3.new(0, math.sin(k * math.pi) * 2.5, 0)
					q.Size = Vector3.one * (0.7 - 0.4 * k)
				end)
			end
		end,
	},
}
