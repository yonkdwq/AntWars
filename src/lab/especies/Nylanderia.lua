-- Hormiga loca: chica, peluda y nerviosa. Su ácido cura a las suyas y quema a las demás.
local CAFE, CLARO, MIEL, PELO, OSCURO = 0x8C4A22, 0xB4672F, 0xD39A58, 0x35190E, 0x5C2C16
local PLANO = Vector3.new(1, 0, 1)
local GOTA = Color3.fromRGB(238, 226, 150)
local BARRA = Color3.fromRGB(190, 135, 40)

-- mientras corre como loca se cuela entre las patas de las demás (los muros sí la paran)
local function colar(A, u, segs)
	local m, serie = u.modelo, u.serie
	local hasta = os.clock() + segs
	u.mem.cuela = hasta
	local function poner(grupo, choca)
		for _, n in { "HumanoidRootPart", "UpperTorso" } do
			if m:FindFirstChild(n) then m[n].CollisionGroup = grupo end
		end
		local c = m:FindFirstChild("Casco")
		if c then c.CanCollide = choca end
	end
	poner("Cuerpo0", false)
	task.delay(segs, function()
		if A.viva(u) and u.serie == serie and u.mem.cuela == hasta then poner((if u.forma >= 4 then "Grande" else "Cuerpo") .. u.colonia, true) end
	end)
end

local function loca(u) return os.clock() < (u.mem.loca or 0) end

return {
	nombre = "Hormiga loca", cientifico = "Nylanderia fulva", rol = "Apoyo",
	lema = "Nadie le atina, y su baño de ácido cura hasta el veneno de la hormiga de fuego.",
	real = "Le dicen loca porque corre en zigzag, sin rumbo fijo. No tiene aguijón. Cuando la hormiga de fuego la embarra de veneno, se para en las patas traseras, dobla el abdomen, toma su propio ácido fórmico con la boca y se lo unta por todo el cuerpo: así lo neutraliza. Gracias a eso le ha quitado terreno a la hormiga de fuego en el sur de Estados Unidos.",
	stats = { vida = 0.82, dano = 0.75, velocidad = 1.22, espera = 0.75, escala = 0.85 },
	salto = 1.1,
	crece = { Gaster = { 0.95, 1, 1.06, 1.12 } },
	articulaciones = {
		Cabeza = { 0, 1.65, -1.05 }, Gaster = { 0, 1.5, 1.15 }, Cola = { 0, 1.75, 2.75 },
		MandibulaD = { 0.24, 1.42, -2.2 }, AntenaD = { 0.24, 1.9, -2.1 },
	},
	modelo = {
		-- tórax corto con cintura entre el pecho y la joroba
		{ "Torax", "caja", 0.72, 0.62, 1.5, 0, 1.58, 0, CAFE },
		{ "Torax", "caja", 0.94, 0.62, 0.74, 0, 1.76, -0.5, CLARO, rx = -8 },
		{ "Torax", "caja", 0.6, 0.12, 0.5, 0, 2.08, -0.48, MIEL, rx = -8 },
		{ "Torax", "caja", 0.54, 0.3, 0.3, 0, 1.72, 0.12, OSCURO },
		{ "Torax", "caja", 0.78, 0.62, 0.56, 0, 1.76, 0.55, CLARO, rx = 14 },
		{ "Torax", "caja", 0.34, 0.34, 0.4, 0, 1.62, -1.0, OSCURO },
		{ "Torax", "caja", 0.4, 0.42, 0.22, 0, 1.62, 1.0, CAFE, rx = -20 },
		-- cerdas gruesas y oscuras del lomo: van en pares y paradas
		{ "Torax", "linea", 0.2, 2.05, -0.7, 0.36, 2.72, -0.85, 0.07, PELO, esp = true },
		{ "Torax", "linea", 0.22, 2.05, -0.36, 0.42, 2.74, -0.28, 0.07, PELO, esp = true },
		{ "Torax", "linea", 0.2, 2.0, 0.5, 0.38, 2.6, 0.72, 0.07, PELO, esp = true },
		-- cabeza de corazón, chica, con ojos al centro
		{ "Cabeza", "caja", 1.02, 0.8, 1.0, 0, 1.7, -1.65, CAFE },
		{ "Cabeza", "caja", 1.14, 0.62, 0.52, 0, 1.76, -1.42, CLARO },
		{ "Cabeza", "caja", 0.66, 0.16, 0.7, 0, 2.12, -1.6, MIEL },
		{ "Cabeza", "caja", 0.72, 0.5, 0.36, 0, 1.58, -2.2, CLARO },
		{ "Cabeza", "caja", 0.1, 0.26, 0.28, 0.54, 1.86, -1.86, 0x0E0705, esp = true },
		{ "Cabeza", "linea", 0.24, 2.14, -1.4, 0.4, 2.78, -1.3, 0.07, PELO, esp = true },
		{ "Cabeza", "linea", 0.22, 2.14, -1.8, 0.36, 2.66, -1.98, 0.06, PELO, esp = true },
		{ "MandibulaD", "linea", 0.24, 1.42, -2.25, 0.4, 1.4, -2.6, 0.18, OSCURO, esp = true },
		{ "MandibulaD", "linea", 0.4, 1.4, -2.6, 0.1, 1.38, -2.82, 0.14, PELO, esp = true },
		-- antenas larguísimas: el primer tramo solo ya pasa la cabeza
		{ "AntenaD", "linea", 0.24, 1.9, -2.1, 1.35, 3.1, -2.2, 0.12, MIEL, esp = true },
		{ "AntenaD", "linea", 1.35, 3.1, -2.2, 1.95, 2.75, -3.3, 0.1, CLARO, esp = true },
		{ "AntenaD", "linea", 1.95, 2.75, -3.3, 2.05, 2.3, -4.1, 0.12, CLARO, esp = true },
		-- abdomen gordito con rayas pálidas y pelos hacia atrás
		{ "Gaster", "caja", 1.06, 0.94, 0.5, 0, 1.62, 1.45, CAFE },
		{ "Gaster", "caja", 1.52, 1.32, 0.94, 0, 1.76, 2.1, OSCURO },
		{ "Gaster", "caja", 1.56, 1.36, 0.14, 0, 1.76, 1.74, MIEL },
		{ "Gaster", "caja", 1.58, 1.38, 0.14, 0, 1.76, 2.5, MIEL },
		{ "Gaster", "caja", 0.9, 0.14, 0.44, 0, 2.44, 2.12, CLARO },
		{ "Gaster", "linea", 0.3, 2.4, 1.95, 0.42, 3.0, 2.2, 0.07, PELO, esp = true },
		{ "Gaster", "linea", 0.7, 2.1, 2.2, 1.15, 2.5, 2.5, 0.07, PELO, esp = true },
		{ "Cola", "caja", 1.42, 1.22, 0.5, 0, 1.76, 2.82, OSCURO },
		{ "Cola", "caja", 1.2, 1.02, 0.12, 0, 1.75, 3.12, MIEL },
		{ "Cola", "caja", 1.0, 0.84, 0.4, 0, 1.74, 3.34, CAFE },
		{ "Cola", "caja", 0.46, 0.4, 0.3, 0, 1.68, 3.66, MIEL },
		{ "Cola", "linea", 0.34, 2.34, 2.85, 0.5, 2.85, 3.3, 0.07, PELO, esp = true },
		{ "Cola", "linea", 0.2, 1.8, 3.7, 0.3, 1.9, 4.1, 0.06, PELO, esp = true },
		-- patas delgadas color miel
		{ "PataD1", "linea", 0.36, 1.45, -0.45, 1.5, 2.4, -1.15, 0.2, CLARO, esp = true },
		{ "PataD1", "linea", 1.5, 2.4, -1.15, 2.4, 0.1, -2.1, 0.12, MIEL, esp = true },
		{ "PataD2", "linea", 0.36, 1.45, 0.05, 1.7, 2.45, 0.05, 0.2, CLARO, esp = true },
		{ "PataD2", "linea", 1.7, 2.45, 0.05, 2.85, 0.1, 0.15, 0.12, MIEL, esp = true },
		{ "PataD3", "linea", 0.36, 1.45, 0.5, 1.55, 2.5, 1.3, 0.2, CLARO, esp = true },
		{ "PataD3", "linea", 1.55, 2.5, 1.3, 2.55, 0.1, 2.7, 0.12, MIEL, esp = true },
	},
	pasiva = { nombre = "Nerviosa", texto = "Si la muerden mientras corre, brinca de lado y la mordida falla. Le pasa una vez cada 5 segundos." },
	alRecibir = function(A, u, atacante, n, opc)
		local m, t = u.mem, os.clock()
		if loca(u) then
			if not opc.mordida then return n * 0.6 end -- lo que cae parejo en el piso sí la alcanza
			if t > (m.dijo or 0) then
				m.dijo = t + 0.6
				A.texto(u, "¡FALLÓ!", GOTA)
			end
			return 0
		end
		if opc.mordida and t > (m.esquiva or 0) and (u.raiz.AssemblyLinearVelocity * PLANO).Magnitude > 7 then
			m.esquiva = t + 5
			local mira = A.mira(u)
			local lado = Vector3.new(-mira.Z, 0, mira.X) * (if A.azar:NextNumber() < 0.5 then -1 else 1)
			A.mover(u, lado * 48 + mira * 12, 0.14)
			A.texto(u, "¡FALLÓ!", GOTA)
			A.sonido("poner", u, 1.9)
			return 0
		end
		return n
	end,
	alPulso = function(A, u)
		A.recurso(u, "Reflejo", 5 - math.clamp((u.mem.esquiva or 0) - os.clock(), 0, 5), 5, BARRA)
	end,
	poses = {
		-- se para en las patas de atrás, mete el abdomen al frente y se talla con las manos
		bano = {
			{ 0 },
			{ 0.2, Cuerpo = { 0, 0.4, 0.4, 24, 0, 0 }, Gaster = { 60, 0, 0 }, Cola = { 20, 0, 0 }, Cabeza = { -10, 0, 0 }, Patas1 = { 20, 30, 0 } },
			{ 0.35, Cuerpo = { 0, 1.0, 0.5, 44, 0, 0 }, Gaster = { 112, 0, 0 }, Cola = { 42, 0, 0 }, Cabeza = { -38, 0, 0 }, Patas1 = { 30, 45, 0 }, Mandibulas = 30, Antenas = { 30, 0, 0 } },
			{ 0.5, Cuerpo = { 0, 1.0, 0.5, 44, 0, 5 }, Gaster = { 116, 0, 0 }, Cola = { 46, 0, 0 }, Cabeza = { -30, 14, 0 }, PataD1 = { 55, 60, 0 }, PataI1 = { 10, -20, 0 } },
			{ 0.65, Cuerpo = { 0, 1.0, 0.5, 44, 0, -5 }, Gaster = { 112, 0, 0 }, Cola = { 42, 0, 0 }, Cabeza = { -30, -14, 0 }, PataD1 = { 10, 20, 0 }, PataI1 = { 55, -60, 0 } },
			{ 0.8, Cuerpo = { 0, 1.0, 0.5, 44, 0, 5 }, Gaster = { 116, 0, 0 }, Cola = { 46, 0, 0 }, Cabeza = { -30, 14, 0 }, PataD1 = { 55, 60, 0 }, PataI1 = { 10, -20, 0 } },
			{ 0.95, Cuerpo = { 0, 0.8, 0.4, 34, 0, -5 }, Gaster = { 80, 0, 0 }, Cola = { 30, 0, 0 }, Cabeza = { -20, -14, 0 }, PataD1 = { 10, 20, 0 }, PataI1 = { 55, -60, 0 } },
			{ 1.2 },
		},
		-- tiembla y sale corriendo sacudiéndose para todos lados
		locura = {
			{ 0 },
			{ 0.06, Cuerpo = { 0, -0.4, 0.2, 0, 12, 0 }, Antenas = { 30, 25, 0 } },
			{ 0.12, Cuerpo = { 0, -0.4, 0.2, 0, -12, 0 }, Antenas = { -20, -25, 0 } },
			{ 0.18, Cuerpo = { 0, -0.5, 0.3, 0, 14, 0 }, Antenas = { 30, 25, 0 } },
			{ 0.24, Cuerpo = { 0, -0.5, 0.3, 0, -14, 0 }, Antenas = { -20, -25, 0 } },
			{ 0.3, Cuerpo = { 0, -0.5, 0.4, 4, 0, 0 }, Gaster = { -20, 0, 0 } },
			{ 0.45, Cuerpo = { 0, 0.5, 0, 6, 34, 14 }, Gaster = { -30, 30, 0 }, Cola = { 0, 15, 0 }, Antenas = { 35, 20, 0 }, Mandibulas = 25 },
			{ 0.62, Cuerpo = { 0, 0, 0, -6, -38, -14 }, Gaster = { -10, -30, 0 }, Cola = { 0, -15, 0 }, Antenas = { -20, -20, 0 } },
			{ 0.78, Cuerpo = { 0, 0.6, 0, 6, 28, 14 }, Gaster = { -36, 30, 0 }, Cola = { 0, 15, 0 }, Antenas = { 35, 20, 0 }, Mandibulas = 25 },
			{ 0.96, Cuerpo = { 0, 0, 0, -6, -42, -16 }, Gaster = { -10, -30, 0 }, Cola = { 0, -15, 0 }, Antenas = { -20, -20, 0 } },
			{ 1.12, Cuerpo = { 0, 0.5, 0, 6, 36, 14 }, Gaster = { -30, 30, 0 }, Cola = { 0, 15, 0 }, Antenas = { 35, 20, 0 }, Mandibulas = 25 },
			{ 1.3, Cuerpo = { 0, 0.6, 0, 0, -180, 0 }, Gaster = { -36, -30, 0 }, Antenas = { -20, -20, 0 } },
			{ 1.46, Cuerpo = { 0, 0, 0, -6, -330, 14 }, Gaster = { -10, 30, 0 }, Antenas = { 35, 20, 0 }, Mandibulas = 25 },
			{ 1.62, Cuerpo = { 0, 0.5, 0, 6, -395, -14 }, Gaster = { -30, -30, 0 }, Cola = { 0, -15, 0 }, Antenas = { -20, -20, 0 } },
			{ 1.8, Cuerpo = { 0, 0, 0, -6, -326, 14 }, Gaster = { -10, 30, 0 }, Cola = { 0, 15, 0 }, Antenas = { 35, 20, 0 }, Mandibulas = 25 },
			{ 1.98, Cuerpo = { 0, 0.6, 0, 6, -398, -14 }, Gaster = { -36, -30, 0 }, Cola = { 0, -15, 0 }, Antenas = { -20, -20, 0 } },
			{ 2.16, Cuerpo = { 0, 0, 0, -6, -330, 14 }, Gaster = { -10, 30, 0 }, Cola = { 0, 15, 0 }, Antenas = { 35, 20, 0 } },
			{ 2.34, Cuerpo = { 0, 0.5, 0, 6, -394, -14 }, Gaster = { -30, -30, 0 }, Cola = { 0, -15, 0 }, Antenas = { -20, -20, 0 }, Mandibulas = 25 },
			{ 2.52, Cuerpo = { 0, 0, 0, -6, -332, 14 }, Gaster = { -10, 30, 0 }, Antenas = { 35, 20, 0 } },
			{ 2.8, Cuerpo = { 0, -0.2, 0, 0, -360, 0 } },
			{ 2.801 },
		},
	},
	fx = {
		-- gotas que saltan de la punta del abdomen hacia cada aliada
		salpica = function(C, p)
			local b, r = C.raiz(p.a), C.raiz(p.de)
			if not b or not r then return end
			local s, sb = p.de:GetAttribute("Escala") or 1, p.a:GetAttribute("Escala") or 1
			local de = (r.CFrame * CFrame.new(0, 0.6 * s, -1.6 * s)).Position
			for i = 1, 5 do
				local q = C.pieza({ Size = Vector3.one * C.azar:NextNumber(0.3, 0.6) * math.sqrt(s), Color = Color3.fromRGB(238, 226, 150), Transparency = 0.15, Position = de }, 0.9)
				local d = Vector3.new(C.azar:NextNumber(-1.2, 1.2), C.azar:NextNumber(0.2, 1.2), C.azar:NextNumber(-1.8, 1.8)) * sb
				C.cuadros(0.28 + i * 0.05, function(k)
					q.Position = de:Lerp(b.Position + d, k) + Vector3.new(0, math.sin(k * math.pi) * 3.5, 0)
				end, function() q:Destroy() end)
			end
		end,
		-- capa húmeda: gotas que escurren del cuerpo mientras dura la protección
		mojada = function(C, p)
			local sig = 0
			C.cuadros(p.dura, function()
				if os.clock() < sig or #C.carpeta:GetChildren() > 380 then return end
				sig = os.clock() + 0.11
				local r = C.raiz(p.modelo)
				if not r then error("ya no") end
				local s = p.modelo:GetAttribute("Escala") or 1
				local q = C.pieza({ Size = Vector3.new(0.22, 0.34, 0.22) * s, Color = Color3.fromRGB(244, 234, 168), Transparency = 0.1, CFrame = r.CFrame * CFrame.new(C.azar:NextNumber(-0.8, 0.8) * s, 1.0 * s, C.azar:NextNumber(-2, 2.6) * s) }, 0.6)
				C.tween(q, 0.55, { Position = q.Position - Vector3.new(0, 2.2 * s, 0), Size = Vector3.new(0.12, 0.5, 0.12) * s, Transparency = 0.8 }, "Quad", "In")
			end)
		end,
		-- figuras de su propio color y gotitas de ácido que deja al correr
		borron = function(C, p)
			local sig = 0
			C.cuadros(p.dura, function()
				if os.clock() < sig then return end
				sig = os.clock() + 0.075
				if not p.modelo or not p.modelo.Parent or #C.carpeta:GetChildren() > 380 then return end
				local s = p.modelo:GetAttribute("Escala") or 1
				for _, q in p.modelo:GetChildren() do
					if q:GetAttribute("Visual") and q.Transparency < 0.5 and q.Size.Magnitude > 1.2 * s then
						local f = C.pieza({ Size = q.Size, CFrame = q.CFrame, Color = q.Color, Transparency = 0.6 }, 0.3)
						C.tween(f, 0.28, { Transparency = 1 })
					end
				end
				local r = C.raiz(p.modelo)
				if r then
					local g = C.pieza({ Size = Vector3.new(0.6, 0.1, 0.6) * s, Color = Color3.fromRGB(232, 218, 120), Transparency = 0.3, CFrame = r.CFrame * CFrame.new(C.azar:NextNumber(-0.8, 0.8) * s, -1.42 * s, 1.5 * s) }, 1.4)
					C.tween(g, 1.3, { Transparency = 1 }, "Quad", "In")
				end
			end)
		end,
	},
	habilidades = {
		{ nombre = "Baño de antídoto", texto = "Se talla con su ácido y salpica a las aliadas cercanas: cura 18 / 26 / 36, más 10 por cada mal que les quita. Durante 3 / 3.5 / 4 s todo veneno, ácido o freno se les resbala.",
			espera = 10, carga = 0.35, pose = "bano", rango = 45,
			cuando = function(A, u)
				for _, v in A.aliadas(u, A.pos(u), 13, true) do
					if v.hum.Health < v.hum.MaxHealth * 0.72 then return true end
					for malo in A.MALOS do if A.tiene(v, malo) then return true end end
				end
				return false
			end,
			aviso = function(A, u) A.sonido("siseo", u, 2) end,
			usar = function(A, u, n)
				local radio, cura, dura = ({ 11, 13, 16 })[n], ({ 18, 26, 36 })[n], ({ 3, 3.5, 4 })[n]
				local lista = A.aliadas(u, A.pos(u), radio, true)
				A.fx("anillo", { pos = A.pies(u), radio = radio, color = GOTA, neon = false, alto = 1.6, tam = 0.5 })
				A.sonido("poner", u, 1.5)
				for _, v in lista do
					A.fxPropio(u, "salpica", { de = u.modelo, a = v.modelo })
					A.fxPropio(u, "mojada", { modelo = v.modelo, dura = dura })
					A.curar(u, v, cura + A.limpiar(v) * 10, "ANTÍDOTO")
				end
				-- la capa sigue aunque la aturdan o se muera: ya la traen puesta
				task.spawn(function()
					local fin, dijo = os.clock() + dura, {}
					while os.clock() < fin do
						task.wait(0.15)
						for _, v in lista do
							if A.viva(v) and A.limpiar(v) > 0 and os.clock() > (dijo[v] or 0) then
								dijo[v] = os.clock() + 1
								A.texto(v, "¡RESBALA!", GOTA)
							end
						end
					end
				end)
			end },
		{ nombre = "Locura", texto = "Corre sin control 2.5 s hacia donde mires: las mordidas no le atinan. A cada enemiga que roza la embarra de ácido (12 / 16 y arde); a cada aliada la limpia, la cura 20 / 30 y la contagia de prisa. Solo la para que la aturdan o la atoren.",
			espera = 16, carga = 0.3, pose = "locura", rango = 13,
			aviso = function(A, u) A.sonido("alas", u, 2.2) end,
			usar = function(A, u, n)
				local dura, dano, cura = 2.5, ({ 0, 12, 16 })[n], ({ 0, 20, 30 })[n]
				local s = A.escala(u)
				u.mem.loca = os.clock() + dura
				colar(A, u, dura + 0.1)
				A.fxPropio(u, "borron", { modelo = u.modelo, dura = dura })
				local signo, vuelta, turno, ayudadas = 1, 0, {}, {}
				while loca(u) do
					if A.tiene(u, "paralizada") or A.tiene(u, "enredada") then break end
					-- la bot da la vuelta para volver a pasar entre las enemigas
					if not u.jugador and A.viva(u.blanco) and ((A.pos(u.blanco) - A.pos(u)) * PLANO).Magnitude > 9 then A.mirar(u, A.pos(u.blanco)) end
					local m = A.mira(u)
					local lado = Vector3.new(-m.Z, 0, m.X)
					local paso = A.azar:NextNumber(0.13, 0.24)
					signo = -signo
					A.mover(u, (m + lado * signo * A.azar:NextNumber(0.7, 1.7)).Unit * 46, paso + 0.08)
					vuelta += 1
					if vuelta % 3 == 1 then A.sonido("cavar", u, A.azar:NextNumber(1.7, 2.3)) end
					local fin = os.clock() + paso
					while os.clock() < fin do
						local p = A.pos(u)
						for _, v in A.enemigos(u, p, 3 * s) do
							if os.clock() > (turno[v] or 0) then
								turno[v] = os.clock() + 0.9
								A.danar(u, v, dano, "EMBARRADA", { empuje = 0 })
								A.estado(v, "acido", 2.5, ({ 0, 3, 4 })[n], u)
								A.fx("estallido", { pos = A.pos(v) + Vector3.new(0, A.escala(v), 0), color = GOTA, n = 5, tam = 0.45, fuerza = 14, dura = 0.4 })
								A.sonido("siseo", v, 1.8)
							end
						end
						for _, v in A.aliadas(u, p, 3.4 * s, false) do
							if not ayudadas[v] then
								ayudadas[v] = true
								A.limpiar(v)
								A.curar(u, v, cura, "UNTADA")
								A.estado(v, "rapida", 3, 0.3, u)
								A.fxPropio(u, "mojada", { modelo = v.modelo, dura = 1 })
							end
						end
						if not A.esperar(u, 0.05) then
							u.mem.loca = nil
							return
						end
					end
				end
				u.mem.loca = nil
			end },
	},
}
