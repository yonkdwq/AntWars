-- Hormiga bulldog: caza sola y con los ojos. Fija a una presa (F), corre tras ella y le brinca encima (E).
local ROJO, LADRILLO, VINO, NEGRO, CARBON = 0xA8351C, 0xC24A26, 0x7A2214, 0x1C1614, 0x2E2522
local AMARILLO, MIEL, OJO, BRILLO = 0xE9B53A, 0xC98A28, 0x120E10, 0x8FA0B4

local AMBAR = Color3.fromRGB(255, 190, 60)

-- ¿la ve de verdad? Un muro en medio le tapa la vista
local function laVe(A, u, v)
	local p = RaycastParams.new()
	p.FilterType = Enum.RaycastFilterType.Include
	p.FilterDescendantsInstances = { workspace.Mundo }
	local de = A.pos(u) + Vector3.new(0, 0.8 * A.escala(u), 0)
	local a = A.pos(v) + Vector3.new(0, 0.8 * A.escala(v), 0)
	return workspace:Raycast(de, a - de, p) == nil
end
local function primeraQueVe(A, u, lista)
	for _, v in lista do
		if laVe(A, u, v) then return v end
	end
	return nil
end
local function presaDe(A, u)
	local v = u.mem.presa
	return if v and A.viva(v) then v else nil
end
local function recargar(u, k)
	u.esperas[k] = 0
	if u.jugador then u.jugador:SetAttribute("LabEspera" .. k, 0) end
end

-- colgada de la presa: la sigue a donde vaya y le clava un piquete tras otro, cada uno más hondo
local function prenderse(A, u, v, n, piquetes)
	local m = { v = v, golpes = 0, aguanta = u.hum.MaxHealth * 0.18 }
	u.mem.prendida = m
	local s = A.escala(u)
	local function seguir()
		local d = A.plano(A.pos(u) - A.pos(v))
		d = if d.Magnitude > 0.1 then d.Unit else -A.mira(u)
		local falta = A.plano(A.pos(v) + d * (A.radio(v) + 2.9 * s) - A.pos(u))
		if falta.Magnitude > 9 * s then return false end -- se la quitaron de encima
		local vel = falta / 0.16
		if vel.Magnitude > 55 then vel = vel.Unit * 55 end
		A.mover(u, Vector3.new(vel.X, math.min(0, u.raiz.AssemblyLinearVelocity.Y), vel.Z), 0.14)
		A.mirar(u, A.pos(v))
		return true
	end
	local suelta = false
	for i = 1, piquetes do
		A.pose(u, "piquete")
		A.ocupar(u, 0.6)
		for _ = 1, 4 do
			if not A.viva(v) or m.golpes > m.aguanta or not seguir() then suelta = true break end
			A.estado(v, "lenta", 0.3, 0.5, u)
			if not A.esperar(u, 0.1) then suelta = true break end
		end
		if suelta or not A.viva(v) then break end
		A.sonido("aguijon", u, 0.8 + i * 0.12)
		A.fxPropio(u, "pinchazo", { modelo = u.modelo, k = i })
		A.danar(u, v, ({ 5, 8, 11 })[n] * (0.7 + i * 0.3), "PIQUETE", { empuje = 0 })
		if not A.esperar(u, 0.1) then break end
	end
	if u.mem.prendida == m then u.mem.prendida = nil end
	if not A.viva(u) then return end
	A.pose(u, nil)
	if m.golpes > m.aguanta then
		A.texto(u, "¡LA SOLTÓ!", Color3.fromRGB(230, 230, 230))
		A.empujar(u, A.pos(v), 30, 16)
	end
end

return {
	nombre = "Hormiga bulldog", cientifico = "Myrmecia gulosa", rol = "Cazadora",
	lema = "Si te clavó los ojos, ya viene por ti.",
	real = "Vive en el este de Australia y es de las hormigas que mejor ven: voltea a mirar a quien se acerca y lo persigue. Caza sola, guiada por la vista. Se prende con sus mandíbulas largas y dentadas, y dobla el abdomen para picar.",
	stats = { vida = 0.98, dano = 1.24, velocidad = 1.1, espera = 1.05, alcance = 1.05 },
	salto = 1.3,
	crece = { Cabeza = { 0.94, 1, 1.05, 1.1 } }, -- casi todas las obreras son del mismo tipo: grandes
	articulaciones = {
		Cabeza = { 0, 1.8, -1.25 }, Gaster = { 0, 1.55, 1.95 }, Cola = { 0, 1.65, 3.2 },
		MandibulaD = { 0.46, 1.66, -2.6 }, AntenaD = { 0.26, 2.1, -2.5 },
	},
	modelo = {
		-- tórax largo y flaco, con el cuello alto
		{ "Torax", "caja", 0.78, 0.7, 1.7, 0, 1.68, 0, ROJO },
		{ "Torax", "caja", 0.92, 0.74, 0.8, 0, 1.84, -0.55, LADRILLO, rx = 10 },
		{ "Torax", "caja", 0.62, 0.34, 0.5, 0, 2.12, 0.05, ROJO },
		{ "Torax", "caja", 0.7, 0.6, 0.66, 0, 1.76, 0.66, LADRILLO, rx = 14 },
		{ "Torax", "caja", 0.4, 0.42, 0.46, 0, 1.86, -1.08, VINO, rx = 14 },
		-- cintura de dos nudos bien separados
		{ "Torax", "caja", 0.24, 0.26, 0.5, 0, 1.52, 1.08, VINO },
		{ "Torax", "caja", 0.46, 0.56, 0.36, 0, 1.68, 1.32, LADRILLO },
		{ "Torax", "caja", 0.24, 0.24, 0.3, 0, 1.52, 1.6, VINO },
		{ "Torax", "caja", 0.62, 0.6, 0.4, 0, 1.64, 1.82, ROJO },
		-- cabeza cuadrada: casi toda es ojos y mandíbulas
		{ "Cabeza", "caja", 1.2, 0.86, 1.2, 0, 1.86, -1.95, ROJO },
		{ "Cabeza", "caja", 1.02, 0.7, 0.4, 0, 1.86, -1.35, VINO },
		{ "Cabeza", "caja", 0.8, 0.2, 0.9, 0, 2.32, -1.9, LADRILLO },
		{ "Cabeza", "caja", 0.7, 0.36, 0.26, 0, 1.62, -2.62, MIEL },
		{ "Cabeza", "caja", 0.36, 0.62, 0.78, 0.6, 2.06, -2.2, OJO, esp = true },
		{ "Cabeza", "caja", 0.3, 0.46, 0.6, 0.68, 2.1, -2.2, CARBON, esp = true },
		{ "Cabeza", "caja", 0.08, 0.18, 0.2, 0.82, 2.24, -2.38, BRILLO, esp = true },
		-- tres ojitos simples en la frente
		{ "Cabeza", "caja", 0.12, 0.1, 0.12, 0, 2.45, -2.0, OJO },
		{ "Cabeza", "caja", 0.12, 0.1, 0.12, 0.17, 2.44, -1.8, OJO, esp = true },
		-- mandíbulas de serrucho, largas y amarillas
		{ "MandibulaD", "linea", 0.46, 1.66, -2.6, 0.7, 1.6, -3.3, 0.3, AMARILLO, esp = true },
		{ "MandibulaD", "linea", 0.7, 1.6, -3.3, 0.6, 1.56, -4.05, 0.24, AMARILLO, esp = true },
		{ "MandibulaD", "linea", 0.6, 1.56, -4.05, 0.14, 1.54, -4.5, 0.17, MIEL, esp = true },
		{ "MandibulaD", "caja", 0.3, 0.1, 0.12, 0.48, 1.6, -3.05, MIEL, ry = -20, esp = true },
		{ "MandibulaD", "caja", 0.36, 0.1, 0.12, 0.48, 1.58, -3.38, MIEL, ry = -20, esp = true },
		{ "MandibulaD", "caja", 0.32, 0.1, 0.12, 0.45, 1.57, -3.7, MIEL, ry = -20, esp = true },
		{ "AntenaD", "linea", 0.26, 2.1, -2.5, 0.85, 2.95, -3.0, 0.12, LADRILLO, esp = true },
		{ "AntenaD", "linea", 0.85, 2.95, -3.0, 1.15, 2.35, -4.1, 0.1, MIEL, esp = true },
		-- abdomen negro y liso, con aguijón
		{ "Gaster", "caja", 0.9, 0.86, 0.44, 0, 1.66, 2.2, NEGRO },
		{ "Gaster", "caja", 1.24, 1.14, 0.9, 0, 1.72, 2.75, NEGRO },
		{ "Gaster", "caja", 0.9, 0.2, 0.8, 0, 2.3, 2.72, CARBON },
		{ "Gaster", "caja", 1.28, 1.18, 0.08, 0, 1.72, 2.42, CARBON },
		{ "Cola", "caja", 1.12, 1.02, 0.6, 0, 1.7, 3.4, NEGRO },
		{ "Cola", "caja", 1.16, 1.06, 0.08, 0, 1.7, 3.22, CARBON },
		{ "Cola", "caja", 0.76, 0.7, 0.5, 0, 1.64, 3.85, CARBON },
		{ "Cola", "caja", 0.36, 0.34, 0.3, 0, 1.58, 4.18, MIEL },
		{ "Cola", "linea", 0, 1.56, 4.25, 0, 1.36, 4.85, 0.1, OJO },
		-- patas muy largas de corredora
		{ "PataD1", "linea", 0.36, 1.55, -0.6, 1.5, 2.6, -1.35, 0.23, LADRILLO, esp = true },
		{ "PataD1", "linea", 1.5, 2.6, -1.35, 2.25, 0.75, -2.3, 0.16, ROJO, esp = true },
		{ "PataD1", "linea", 2.25, 0.75, -2.3, 2.6, 0.08, -2.75, 0.12, MIEL, esp = true },
		{ "PataD2", "linea", 0.36, 1.55, 0.05, 1.7, 2.65, 0.1, 0.23, LADRILLO, esp = true },
		{ "PataD2", "linea", 1.7, 2.65, 0.1, 2.65, 0.75, 0.25, 0.16, ROJO, esp = true },
		{ "PataD2", "linea", 2.65, 0.75, 0.25, 3.05, 0.08, 0.35, 0.12, MIEL, esp = true },
		{ "PataD3", "linea", 0.36, 1.55, 0.62, 1.55, 2.8, 1.6, 0.23, LADRILLO, esp = true },
		{ "PataD3", "linea", 1.55, 2.8, 1.6, 2.4, 0.75, 2.95, 0.16, ROJO, esp = true },
		{ "PataD3", "linea", 2.4, 0.75, 2.95, 2.7, 0.08, 3.5, 0.12, MIEL, esp = true },
	},

	pasiva = { nombre = "Ojos que no parpadean", texto = "Su cabeza sigue sola a la enemiga más cercana. Descubre a las invisibles a 30 pasos y morderla por la espalda no pega extra." },
	alPulso = function(A, u)
		for _, v in A.enemigos(u, A.pos(u), 30) do
			if A.tiene(v, "invisible") and laVe(A, u, v) then
				A.quitar(v, "invisible")
				A.texto(v, "¡TE VI!", AMBAR)
			end
		end
		local v = presaDe(A, u) or A.enemigos(u, A.pos(u), 38)[1]
		if v and not u.mem.prendida then A.fxPropio(u, "mirar", { modelo = u.modelo, a = v.modelo }) end
	end,
	alRecibir = function(A, u, atacante, n, opc)
		if opc.porAtras then n /= 1.25 end -- lo mismo que Config.ESPALDA
		local m = u.mem.prendida
		if m then m.golpes += n end
		return n
	end,

	poses = {
		-- se encoge mirando fijo, sale con las patas atrás y las pinzas abiertas
		brinco = {
			{ 0 },
			{ 0.28, Cuerpo = { 0, -0.75, 0.9, 7, 0, 0 }, Cabeza = { 8, 0, 0 }, Mandibulas = 42, Antenas = { 35, 0, 0 }, Gaster = { -12, 0, 0 }, Patas3 = { 0, 18, 0 } },
			{ 0.42, Cuerpo = { 0, 0.3, -0.5, 24, 0, 0 }, Cabeza = { 6, 0, 0 }, Mandibulas = 50, Antenas = { 50, 0, 0 }, Patas1 = { 40, 0, 20 }, Patas3 = { -35, 0, 0 }, Gaster = { 20, 0, 0 } },
			{ 0.72, Cuerpo = { 0, 0.2, -0.3, -8, 0, 0 }, Cabeza = { -8, 0, 0 }, Mandibulas = 46, Patas1 = { 30, 0, 10 }, Gaster = { 40, 0, 0 }, Cola = { 20, 0, 0 } },
			{ 1.0 },
		},
		-- prendida: las pinzas no sueltan; el abdomen se dobla por debajo y se clava
		piquete = {
			{ 0, Cuerpo = { 0, 0.5, -0.2, 12, 0, 0 }, Cabeza = { -26, 0, 0 }, Mandibulas = 6, Gaster = { 45, 0, 0 }, Cola = { 25, 0, 0 } },
			{ 0.26, Cuerpo = { 0, 1.0, 0.2, 20, 0, 0 }, Cabeza = { -36, 0, 0 }, Mandibulas = 6, Gaster = { 30, 0, 0 }, Cola = { 10, 0, 0 }, Patas1 = { 25, 0, 0 }, Antenas = { 40, 0, 0 } },
			{ 0.4, Cuerpo = { 0, 0.8, -0.9, 32, 0, 0 }, Cabeza = { -48, 0, 0 }, Mandibulas = 0, Gaster = { 92, 0, 0 }, Cola = { 62, 0, 0 }, Patas1 = { 25, 0, 0 }, Antenas = { 40, 0, 0 } },
			{ 0.56, Cuerpo = { 0, 0.5, -0.2, 12, 0, 0 }, Cabeza = { -26, 0, 0 }, Mandibulas = 6, Gaster = { 45, 0, 0 }, Cola = { 25, 0, 0 } },
			{ 0.8 },
		},
		-- se queda tiesa y alta, con la cabeza clavada en la presa
		clavar = {
			{ 0 },
			{ 0.14, Cuerpo = { 0, -0.35, 0.3, -6, 0, 0 }, Cabeza = { -10, 0, 0 }, Antenas = { -30, 0, 0 } },
			{ 0.3, Cuerpo = { 0, 0.8, 0.1, 15, 0, 0 }, Cabeza = { -4, 0, 0 }, Antenas = { 45, 0, 0 }, Mandibulas = 30 },
			{ 0.55, Cuerpo = { 0, 0.8, 0.1, 15, 0, 0 }, Cabeza = { -4, 0, 0 }, Antenas = { 45, 0, 0 }, Mandibulas = 30 },
			{ 0.62, Cuerpo = { 0, 0.6, -0.2, 10, 0, 0 }, Antenas = { 45, 0, 0 }, Mandibulas = 0 },
			{ 0.8 },
		},
	},

	fx = {
		-- la cabeza voltea hacia la enemiga; se suma a la pose porque usa Transform y no C0
		mirar = function(C, p)
			local union
			for _, x in p.modelo:GetDescendants() do
				if x:IsA("Motor6D") and x.Name == "Lab_Cabeza" then union = x break end
			end
			if not union then return end
			local vez = (union:GetAttribute("Vez") or 0) + 1
			union:SetAttribute("Vez", vez)
			C.cuadros(0.7, function(_, dt)
				local otra, base = C.raiz(p.a), union.Part0
				if union:GetAttribute("Vez") ~= vez or not otra or not base then error("ya no") end
				local d = base.CFrame:VectorToObjectSpace(otra.Position - (base.CFrame * union.C0).Position)
				local meta = CFrame.identity
				if d.Z < d.Magnitude * 0.5 then -- atrás de ella no alcanza a voltear
					meta = CFrame.Angles(0, math.clamp(math.atan2(-d.X, -d.Z), -0.95, 0.95), 0) * CFrame.Angles(math.clamp(math.asin(d.Y / d.Magnitude), -0.35, 0.35), 0, 0)
				end
				union.Transform = union.Transform:Lerp(meta, 1 - math.exp(-dt * 9))
			end, function()
				if union:GetAttribute("Vez") ~= vez then return end
				C.cuadros(0.3, function(k)
					if union:GetAttribute("Vez") ~= vez then error("ya no") end
					union.Transform = union.Transform:Lerp(CFrame.identity, k)
				end)
			end)
		end,
		-- destello en los dos ojos y contorno en la presa, que se tapa tras los muros
		presa = function(C, p)
			local viejo = p.a and p.a:FindFirstChild("PresaMyrmecia")
			if viejo then viejo:Destroy() end
			if not p.dura then return end
			local h = Instance.new("Highlight")
			h.Name, h.DepthMode = "PresaMyrmecia", Enum.HighlightDepthMode.Occluded
			h.FillColor, h.OutlineColor, h.FillTransparency, h.OutlineTransparency = Color3.fromRGB(255, 120, 40), Color3.fromRGB(255, 200, 80), 0.8, 0.1
			h.Parent = p.a
			game.Debris:AddItem(h, p.dura)
			local r = C.raiz(p.modelo)
			if not r then return end
			local s = p.modelo:GetAttribute("Escala") or 1
			for _, lado in { -1, 1 } do
				local q = C.pieza({ Size = Vector3.one * 0.15 * s, Color = Color3.fromRGB(255, 225, 150), Material = Enum.Material.Neon, CFrame = r.CFrame * CFrame.new(lado * 0.95 * s, 1.1 * s, -2.4 * s) }, 0.4)
				C.tween(q, 0.18, { Size = Vector3.new(0.1, 1.1, 0.1) * s })
				C.tween(q, 0.38, { Transparency = 1 }, "Quad", "In")
			end
		end,
		-- el piquete entra por debajo, donde llega la punta del abdomen
		pinchazo = function(C, p)
			local r = C.raiz(p.modelo)
			if not r then return end
			local s = p.modelo:GetAttribute("Escala") or 1
			C.efectos.estallido({ pos = (r.CFrame * CFrame.new(0, -0.4 * s, -3.2 * s)).Position, color = { Color3.fromRGB(235, 225, 190), Color3.fromRGB(150, 25, 20) }, n = 4 + p.k * 3, tam = 0.3 * s, fuerza = 10 + p.k * 4, dura = 0.4 })
		end,
	},

	habilidades = {
		{ nombre = "Brinco y mordida", texto = "Brinca hasta 14 / 16 / 18 pasos y se prende: 7 / 10 / 14 de daño y 3 piquetes, cada uno más hondo. Si le pegan fuerte mientras está colgada, se suelta.",
			espera = 8, carga = 0.32, pose = "brinco", rango = 14,
			cuando = function(A, u) return u.mem.prendida == nil end,
			aviso = function(A, u) A.sonido("morder", u, 0.6) end,
			usar = function(A, u, n)
				if u.mem.prendida then return false end
				local largo = ({ 14, 16, 18 })[n]
				local presa, v = presaDe(A, u), nil
				if presa and laVe(A, u, presa) and (A.pos(presa) - A.pos(u)).Magnitude - A.radio(presa) < largo + 12 then v = presa else v = A.objetivo(u, largo, 80) end
				local s, t, destino = A.escala(u), 0.4, nil
				if v then
					local d = A.plano(A.pos(v) - A.pos(u))
					t = 0.28 + d.Magnitude / 110
					d += A.plano(v.raiz.AssemblyLinearVelocity) * t * (if v == presa then 0.9 else 0.45) -- a la que tiene fija le calcula la carrera
					local lejos = math.max(0, d.Magnitude - A.radio(v) - 2.9 * s)
					destino = A.suelo(A.pos(u) + (if d.Magnitude > 0.1 then d.Unit else A.mira(u)) * lejos)
					A.mirar(u, A.pos(v))
				else
					destino = A.frente(u, largo * 0.8)
				end
				A.ocupar(u, t + 0.2)
				A.fx("polvo", { pos = A.pies(u), n = 7 })
				A.saltar(u, destino, t, function()
					local cerca = 3.4 * s + 2.5
					local b = if v and A.viva(v) and A.plano(A.pos(v) - A.pos(u)).Magnitude - A.radio(v) < cerca then v else A.enCono(u, cerca, 100)[1]
					A.fx("polvo", { pos = A.pies(u), n = 6 })
					if not b then return end
					A.sonido("morder", u, 0.8)
					A.danar(u, b, ({ 7, 10, 14 })[n], "PRENDIDA", { empuje = 0 })
					if A.viva(b) then prenderse(A, u, b, n, if b == presa then 4 else 3) end
				end)
				return true
			end },
		{ nombre = "Te tengo en la mira", texto = "Clava los ojos en una presa a 45 pasos por 5 / 7 s. Mientras la vea corre 35 % más tras ella, el brinco se recarga, llega 12 pasos más lejos y da un piquete extra. Si cae, fija a otra. Escóndete tras un muro para perderla.",
			espera = 18, carga = 0.45, pose = "clavar", rango = 42,
			cuando = function(A, u)
				return presaDe(A, u) == nil and u.blanco ~= nil and (A.pos(u.blanco) - A.pos(u)).Magnitude > 9 and laVe(A, u, u.blanco)
			end,
			aviso = function(A, u) A.sonido("alerta", u, 1.7) end,
			usar = function(A, u, n)
				local v = primeraQueVe(A, u, A.enCono(u, 45, 50)) or primeraQueVe(A, u, A.enCono(u, 25, 110))
				if u.blanco and A.viva(u.blanco) and laVe(A, u, u.blanco) then v = u.blanco end
				if not v then
					A.texto(u, "No ve a nadie", Color3.fromRGB(220, 220, 220))
					return false
				end
				local dura = ({ 0, 5, 7 })[n]
				local fin, sinVerla, mem = os.clock() + dura, 0, u.mem
				local function fijar(x)
					v = x
					mem.presa = x
					recargar(u, 1)
					A.fxPropio(u, "presa", { modelo = u.modelo, a = x.modelo, dura = fin - os.clock() })
					A.texto(x, "¡TE VIO!", AMBAR)
				end
				fijar(v)
				A.durante(u, dura, 0.15, function()
					if not A.viva(v) then
						local otra = primeraQueVe(A, u, A.enemigos(u, A.pos(u), 32))
						if not otra then return true end
						fijar(otra)
					end
					if laVe(A, u, v) then
						sinVerla = 0
						A.estado(v, "marcada", 0.35, 0.1, u)
						local vel, d = A.plano(u.raiz.AssemblyLinearVelocity), A.plano(A.pos(v) - A.pos(u))
						if vel.Magnitude < 2 or (d.Magnitude > 0.1 and vel.Unit:Dot(d.Unit) > 0.35) then A.estado(u, "rapida", 0.4, 0.35, u) end
					else
						sinVerla += 0.15
						if sinVerla > 0.8 then
							A.texto(u, "La perdió de vista", Color3.fromRGB(220, 220, 220))
							return true
						end
					end
					return false
				end)
				if mem.presa == v then mem.presa = nil end
				A.fxPropio(u, "presa", { modelo = u.modelo, a = v.modelo })
				return true
			end },
	},
}
