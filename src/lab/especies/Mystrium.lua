-- Hormiga Drácula: aprieta las puntas de las pinzas y las suelta como chasquido de dedos. Bebe de sus larvas.
local ROJO, CASTANO, OSCURO, MIEL = 0x7E3322, 0x5C2418, 0x34150F, 0xB4683A
local PINZA, PUNTA, PELO, CLARO = 0xC07A44, 0x8C4A28, 0xE6D2AC, 0x9A4A30
local LARVA, PLIEGUE, BOCA = 0xF1E8D0, 0xD9C9A4, 0x8A5A34
local HEMO = Color3.fromRGB(236, 226, 150)

return {
	nombre = "Hormiga Drácula", cientifico = "Mystrium camillae", rol = "Asesina",
	lema = "Truena las pinzas como dedos y se bebe a la que quede mareada.",
	real = "Aprieta las puntas de sus mandíbulas una contra otra hasta que resbalan, como al tronar los dedos: es uno de los movimientos más rápidos que se han medido en un animal. Las adultas se alimentan de la hemolinfa de sus propias larvas: les hacen un hoyito y beben sin matarlas.",
	stats = { vida = 0.95, dano = 1.1, velocidad = 0.95, espera = 1.05, escala = 0.9 },
	crece = { Cabeza = { 0.9, 1, 1.12, 1.24 }, Mandibula = { 0.9, 1, 1.06, 1.12 } },
	articulaciones = {
		Cabeza = { 0, 1.5, -1.1 }, Gaster = { 0, 1.35, 1.5 }, Cola = { 0, 1.4, 2.9 },
		MandibulaD = { 0.52, 1.42, -2.72 }, AntenaD = { 0.3, 1.86, -2.6 },
	},
	ocultos = { "Larva" },
	modelo = {
		-- tórax bajo y macizo
		{ "Torax", "caja", 0.96, 0.76, 1.8, 0, 1.38, 0, CASTANO },
		{ "Torax", "caja", 1.16, 0.7, 0.84, 0, 1.5, -0.6, ROJO, rx = -6 },
		{ "Torax", "caja", 0.8, 0.34, 0.8, 0, 1.74, 0.3, ROJO },
		{ "Torax", "caja", 0.5, 0.44, 0.5, 0, 1.46, -1.12, OSCURO },
		-- pecíolo ancho pegado al abdomen: cintura poco marcada, como en su familia
		{ "Torax", "caja", 0.94, 0.86, 0.5, 0, 1.44, 1.2, ROJO },
		{ "Torax", "caja", 0.6, 0.5, 0.36, 0, 1.3, 1.52, OSCURO },
		-- cabeza cuadrada, más ancha que todo el cuerpo y hendida por atrás
		{ "Cabeza", "caja", 1.7, 0.78, 1.1, 0, 1.5, -2.02, ROJO },
		{ "Cabeza", "caja", 0.78, 0.72, 0.62, 0.52, 1.52, -1.38, ROJO, esp = true, ry = -10 },
		{ "Cabeza", "caja", 1.32, 0.2, 0.9, 0, 1.95, -2.0, CLARO },
		{ "Cabeza", "caja", 0.14, 0.08, 0.86, 0, 2.05, -1.94, OSCURO },
		{ "Cabeza", "caja", 0.9, 0.5, 0.34, 0, 1.46, -2.66, CASTANO },
		-- picos en las esquinas de enfrente
		{ "Cabeza", "linea", 0.78, 1.5, -2.4, 0.98, 1.5, -2.95, 0.2, CASTANO, esp = true },
		-- dientecitos del frente
		{ "Cabeza", "caja", 0.1, 0.12, 0.14, 0.1, 1.34, -2.86, PELO, esp = true },
		{ "Cabeza", "caja", 0.1, 0.12, 0.14, 0.3, 1.34, -2.86, PELO, esp = true },
		{ "Cabeza", "caja", 0.08, 0.12, 0.14, 0.88, 1.62, -1.86, 0x0B0807, esp = true },
		-- pelos claros y tiesos
		{ "Cabeza", "linea", 0.5, 2.0, -1.7, 0.66, 2.36, -1.76, 0.06, PELO, esp = true },
		{ "Cabeza", "linea", 0.42, 2.02, -2.2, 0.56, 2.34, -2.36, 0.06, PELO, esp = true },
		-- pinzas largas y planas, con punta de espátula; las puntas se tocan
		{ "MandibulaD", "caja", 0.34, 0.36, 0.3, 0.54, 1.42, -2.8, PUNTA, esp = true },
		{ "MandibulaD", "linea", 0.54, 1.42, -2.8, 0.78, 1.46, -3.5, 0.24, PINZA, esp = true },
		{ "MandibulaD", "linea", 0.78, 1.46, -3.5, 0.62, 1.48, -4.3, 0.22, PINZA, esp = true },
		{ "MandibulaD", "linea", 0.62, 1.48, -4.3, 0.16, 1.48, -4.95, 0.2, PINZA, esp = true },
		{ "MandibulaD", "caja", 0.2, 0.3, 0.46, 0.13, 1.48, -5.02, PUNTA, esp = true, ry = 20 },
		{ "MandibulaD", "linea", 0.6, 1.46, -3.5, 0.44, 1.46, -3.52, 0.1, PUNTA, esp = true },
		{ "MandibulaD", "linea", 0.54, 1.47, -3.95, 0.38, 1.47, -3.98, 0.1, PUNTA, esp = true },
		-- antenas cortas y gruesas
		{ "AntenaD", "linea", 0.3, 1.86, -2.6, 1.0, 2.3, -2.95, 0.15, MIEL, esp = true },
		{ "AntenaD", "linea", 1.0, 2.3, -2.95, 1.3, 2.06, -3.7, 0.17, MIEL, esp = true },
		-- abdomen cilíndrico con un estrechamiento entre anillos
		{ "Gaster", "caja", 1.3, 1.12, 0.84, 0, 1.44, 2.04, ROJO },
		{ "Gaster", "caja", 1.06, 0.92, 0.2, 0, 1.42, 2.5, OSCURO },
		{ "Gaster", "caja", 1.42, 1.22, 0.7, 0, 1.46, 2.9, CASTANO },
		{ "Gaster", "caja", 0.9, 0.12, 0.6, 0, 2.05, 2.06, CLARO },
		{ "Cola", "caja", 1.24, 1.06, 0.5, 0, 1.44, 3.42, ROJO },
		{ "Cola", "caja", 0.84, 0.74, 0.44, 0, 1.4, 3.84, CASTANO },
		{ "Cola", "linea", 0, 1.36, 4.0, 0, 1.26, 4.42, 0.12, PELO },
		{ "Cola", "linea", 0.36, 1.98, 3.5, 0.48, 2.3, 3.66, 0.06, PELO, esp = true },
		-- patas cortas y fuertes: vive bajo tierra
		{ "PataD1", "linea", 0.42, 1.3, -0.55, 1.35, 1.85, -1.1, 0.28, CLARO, esp = true },
		{ "PataD1", "linea", 1.35, 1.85, -1.1, 2.0, 0.1, -1.85, 0.18, MIEL, esp = true },
		{ "PataD2", "linea", 0.42, 1.3, 0.05, 1.45, 1.9, 0.05, 0.28, CLARO, esp = true },
		{ "PataD2", "linea", 1.45, 1.9, 0.05, 2.25, 0.1, 0.1, 0.18, MIEL, esp = true },
		{ "PataD3", "linea", 0.42, 1.3, 0.6, 1.35, 1.95, 1.25, 0.28, CLARO, esp = true },
		{ "PataD3", "linea", 1.35, 1.95, 1.25, 2.05, 0.1, 2.3, 0.18, MIEL, esp = true },
		-- la larva (escondida; solo la enseña la cría que saca con la F): gordita, curva y con anillos
		{ "Larva", "caja", 1.0, 0.9, 0.7, 0, 0.5, 1.5, LARVA },
		{ "Larva", "caja", 1.4, 1.24, 0.8, 0, 0.66, 0.86, LARVA },
		{ "Larva", "caja", 1.3, 1.16, 0.16, 0, 0.64, 0.4, PLIEGUE },
		{ "Larva", "caja", 1.56, 1.4, 0.8, 0, 0.74, -0.04, LARVA },
		{ "Larva", "caja", 1.36, 1.24, 0.16, 0, 0.78, -0.5, PLIEGUE },
		{ "Larva", "caja", 1.3, 1.2, 0.7, 0, 0.9, -0.88, LARVA, rx = 14 },
		{ "Larva", "caja", 0.96, 0.9, 0.6, 0, 1.24, -1.4, LARVA, rx = 30 },
		{ "Larva", "caja", 0.6, 0.54, 0.4, 0, 1.5, -1.8, PLIEGUE, rx = 36 },
		{ "Larva", "caja", 0.12, 0.14, 0.2, 0.14, 1.42, -2.04, BOCA, esp = true },
	},
	poses = {
		-- cruza las puntas y las aprieta (tiembla), da el paso, resbalan y barren de lado
		chasquido = { { 0 }, { 0.12, Cuerpo = { 0, -0.2, 0.5, 4, 0, 0 }, Mandibulas = -3, Antenas = { 30, 30, 0 } }, { 0.2, Cuerpo = { 0, -0.25, 0.7, 5, 1.5, 0 }, Mandibulas = -6, Cabeza = { 0, 0, 3 }, Antenas = { 34, 34, 0 } }, { 0.27, Cuerpo = { 0, -0.25, 0.75, 5, -1.5, 0 }, Mandibulas = -5, Cabeza = { 0, 0, -3 }, Antenas = { 34, 34, 0 } }, { 0.34, Cuerpo = { 0, -0.25, 0.8, 5, 1.5, 0 }, Mandibulas = -7, Cabeza = { 0, 0, 4 }, Antenas = { 34, 34, 0 } }, { 0.5, Cuerpo = { 0, -0.1, -0.7, -4, 0, 0 }, Mandibulas = -8, Antenas = { 40, 34, 0 } },
			{ 0.53, Cuerpo = { 0, 0, -1.2, -4, 0, 0 }, Cabeza = { 0, -16, 0 }, MandibulaD = -58, MandibulaI = -34 }, { 0.68, Cuerpo = { 0, 0.1, -0.6, 4, 0, 0 }, Cabeza = { 4, -10, 0 }, MandibulaD = -46, MandibulaI = -24 }, { 0.95 } },
		-- se agacha sobre la larva y le da sorbos
		beber = { { 0 }, { 0.3, Cuerpo = { 0, 0.1, 0.2, -10, 0, 0 }, Cabeza = { -14, 0, 0 }, Mandibulas = 26 }, { 0.42, Cuerpo = { 0, -0.1, -0.5, -12, 0, 0 }, Cabeza = { -18, 0, 0 }, Mandibulas = 6, Gaster = { 8, 0, 0 } }, { 0.65, Cuerpo = { 0, 0.1, -0.4, -9, 0, 0 }, Cabeza = { -12, 0, 0 }, Mandibulas = 10, Gaster = { -8, 0, 0 } }, { 0.88, Cuerpo = { 0, -0.1, -0.5, -12, 0, 0 }, Cabeza = { -18, 0, 0 }, Mandibulas = 6, Gaster = { 8, 0, 0 } }, { 1.1, Cuerpo = { 0, 0.1, -0.4, -9, 0, 0 }, Cabeza = { -12, 0, 0 }, Mandibulas = 10, Gaster = { -8, 0, 0 } }, { 1.35, Cuerpo = { 0, -0.1, -0.5, -12, 0, 0 }, Cabeza = { -18, 0, 0 }, Mandibulas = 6, Gaster = { 8, 0, 0 } }, { 1.65 } },
		-- la larva se retuerce tantito cuando le beben
		meneo = { { 0 }, { 0.1, Larva = { 8, 14, 0 } }, { 0.22, Larva = { -4, -14, 0 } }, { 0.34, Larva = { 6, 8, 0 } }, { 0.5 } },
	},
	fx = {
		-- las puntas brillan y vibran mientras aprietan
		tension = function(C, p)
			local r = C.raiz(p.modelo)
			if not r then return end
			local s = p.modelo:GetAttribute("Escala") or 1
			local q = C.pieza({ Size = Vector3.one * 0.1, Color = Color3.fromRGB(255, 236, 190), Material = Enum.Material.Neon }, p.dura + 0.1)
			C.cuadros(p.dura, function(k)
				q.Size = Vector3.new(0.16, 0.5 * k, 0.5 * k) * s
				q.CFrame = r.CFrame * CFrame.new(C.azar:NextNumber(-0.1, 0.1) * s * k, (0.1 + C.azar:NextNumber(-0.1, 0.1) * k) * s, -4.6 * s)
			end, function() q:Destroy() end)
		end,
		-- una pinza barre de lado a lado: arco claro muy rápido y aire que empuja el polvo
		latigo = function(C, p)
			local r = C.raiz(p.modelo)
			if not r then return end
			local s = p.modelo:GetAttribute("Escala") or 1
			for i = 0, 10 do
				local a = math.rad(50 - i * 10)
				local q = C.pieza({ Size = Vector3.new(0.75, 0.12, 0.5) * s, Color = Color3.fromRGB(255, 244, 220), Transparency = 0.1 + i * 0.03, CFrame = r.CFrame * CFrame.new(0, 0, -1.2 * s) * CFrame.Angles(0, -a, 0) * CFrame.new(0, 0, -4.6 * s) }, 0.3)
				C.tween(q, 0.26, { Transparency = 1, Size = Vector3.new(1.1, 0.03, 0.08) * s, CFrame = q.CFrame * CFrame.new(0, 0, -1.6 * s) })
			end
			C.efectos.polvo({ pos = (r.CFrame * CFrame.new(0, -1.2 * s, -4.5 * s)).Position, n = 9, fuerza = 18, tam = 0.5 })
			C.temblar(1.2, r.Position)
		end,
		-- gotas de hemolinfa que van de una hormiga a la boca de la otra
		sorbo = function(C, p)
			for i = 1, p.n or 7 do
				task.delay(i * 0.045, function()
					local a, b = C.raiz(p.de), C.raiz(p.a)
					if not a or not b then return end
					local s = p.a:GetAttribute("Escala") or 1
					local lado = Vector3.new(C.azar:NextNumber(-1, 1), C.azar:NextNumber(0, 1), C.azar:NextNumber(-1, 1))
					local q = C.pieza({ Size = Vector3.one * C.azar:NextNumber(0.3, 0.55) * math.sqrt(s), Color = Color3.fromRGB(236, 226, 150), Material = Enum.Material.Glass, Position = a.Position }, 0.6)
					C.cuadros(0.32, function(k)
						if not a.Parent or not b.Parent then error("fin") end
						local boca = (b.CFrame * CFrame.new(0, 0, -2.8 * s)).Position
						q.Position = a.Position:Lerp(boca, k) + lado * math.sin(k * math.pi) * 1.3
					end, function() q:Destroy() end)
				end)
			end
		end,
	},
	pasiva = { nombre = "Sed de Drácula", texto = "Si muerde a una enemiga aturdida le bebe la hemolinfa: 40 % más daño y se cura la mitad de lo que quite." },
	alNacer = function(A, u)
		if u.ia ~= "larva" then return end
		-- esta cría es la larva: se esconde la hormiga y se ve solo el gusanito
		for _, g in { "Torax", "Cabeza", "Gaster", "Cola", "Mandibula", "Antena", "Pata" } do A.mostrar(u, g, false) end
		A.mostrar(u, "Larva", true)
	end,
	alPulso = function(A, u)
		local l = u.mem.larva
		if not l or not A.viva(l) or u.hum.Health >= u.hum.MaxHealth or os.clock() < (u.mem.trago or 0) then return end
		if (A.pos(l) - A.pos(u)).Magnitude > 9 * math.sqrt(A.escala(u)) then return end
		u.mem.trago = os.clock() + 0.95
		A.curar(u, u, if u.forma >= 4 then 5 else 4, "HEMOLINFA")
		A.fxPropio(u, "sorbo", { de = l.modelo, a = u.modelo, n = 3 })
		A.pose(l, "meneo")
	end,
	antesDeMorder = function(A, u, v, n, opc)
		u.mem.bebe = A.tiene(v, "aturdida") ~= nil
		return if u.mem.bebe then math.min(n * 1.4, v.hum.MaxHealth * 0.8) else n
	end,
	alMorder = function(A, u, v, n)
		if not u.mem.bebe then return end
		u.mem.bebe = false
		A.curar(u, u, n * 0.5, "HEMOLINFA")
		A.fxPropio(u, "sorbo", { de = v.modelo, a = u.modelo, n = 9 })
		A.sonido("siseo", u, 2.2)
	end,
	habilidades = {
		{ nombre = "Chasquido de Drácula", texto = "Aprieta las puntas de las pinzas, da un paso y las suelta: 24 / 34 / 46 a la de enfrente y la deja aturdida 0.6 / 0.8 / 1 s. Muérdela ya: es tu bebida.",
			espera = 8, carga = 0.4, pose = "chasquido", rango = 12,
			aviso = function(A, u)
				A.fxPropio(u, "tension", { modelo = u.modelo, dura = 0.5 })
				A.sonido("cavar", u, 1.9)
			end,
			usar = function(A, u, n)
				-- el paso llega justo a donde alcanzan las puntas: no le pasa por encima
				local paso, cerca = ({ 7, 8.5, 10 })[n], A.objetivo(u, ({ 15, 18.5, 22 })[n], 80)
				if cerca then paso = math.clamp(A.plano(A.pos(cerca) - A.pos(u)).Magnitude - A.radio(cerca) * 0.8 - 3.6 * A.escala(u), 0, paso) end
				if paso > 0.5 then A.embestir(u, paso, 0.13) end
				if not A.esperar(u, 0.13) then return end
				A.mover(u, Vector3.zero, 0.06)
				A.fxPropio(u, "latigo", { modelo = u.modelo })
				A.sonido("morder", u, 1.9)
				local v = A.objetivo(u, ({ 8, 10, 12.5 })[n], 80)
				if not v then return end
				A.sonido("golpe", v, 1.3)
				A.fx("estallido", { pos = A.pos(v), color = HEMO, n = 8, fuerza = 24, tam = 0.4 })
				A.danar(u, v, ({ 24, 34, 46 })[n], "¡TRAC!", { empuje = 0 })
				if A.viva(v) and A.estado(v, "aturdida", ({ 0.6, 0.8, 1 })[n], 1, u) then
					A.pose(v, "giro", 1.2) -- el golpe la hace dar la vuelta
				end
			end },
		{ nombre = "Despensa viva", texto = "Saca a una de sus larvas y le bebe hemolinfa: se cura 36 / 54 en tres tragos, quieta. La larva no se muere: se queda 10 s y cerca de ella te sigues curando 4 / 5 por segundo. Las enemigas la pueden matar.",
			espera = 18, carga = 0.35, pose = "beber", rango = 26,
			cuando = function(A, u) return u.hum.Health < u.hum.MaxHealth * 0.6 end,
			aviso = function(A, u, n)
				local s = A.escala(u)
				A.estado(u, "plantada", 1.5, 1, u)
				u.mem.larva = A.invocar(u, { ia = "larva", forma = 1, pos = A.frente(u, 4.4 * s), dura = 11.5, vida = ({ 0, 60, 90 })[n], escala = 0.62 * s, velocidad = 0, max = 1 })
				A.fx("polvo", { pos = A.frente(u, 4.4 * s), n = 6 })
				A.sonido("poner", u, 1.2)
			end,
			usar = function(A, u, n)
				local l = u.mem.larva
				A.ocupar(u, 1.1)
				u.usando = os.clock() + 1.1
				for _ = 1, 3 do
					if not l or not A.viva(l) then break end
					A.fxPropio(u, "sorbo", { de = l.modelo, a = u.modelo, n = 7 })
					A.pose(l, "meneo")
					A.sonido("siseo", u, 2.4)
					A.curar(u, u, ({ 0, 12, 18 })[n], "HEMOLINFA")
					if not A.esperar(u, 0.45) then break end
				end
				A.quitar(u, "plantada")
				u.mem.trago = os.clock() + 0.8
			end },
	},
}
