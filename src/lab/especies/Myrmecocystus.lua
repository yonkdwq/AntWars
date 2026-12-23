-- Mielera mexicana: su barriga es la despensa. Saca una gota en la boca y otra aliada la pica para curarse.
local PALIDO, CLARO, CAFE, OSCURO, NEGRO = 0xC98B45, 0xDDA964, 0x8A5526, 0x54301A, 0x120C08
local MIEL, MIEL2, PLACA = 0xE88C14, 0xFFA722, 0x5E3516
local AMBAR = Color3.fromRGB(245, 165, 35)
local TONOS = { Color3.fromRGB(245, 160, 28), Color3.fromRGB(255, 196, 80), Color3.fromRGB(214, 126, 20) }
-- por forma: Obrera (sin habilidad), Soldado, Major, Supermajor
local GUARDA = { 1, 1, 2, 3 } -- gotas que caben en la barriga
local CURA = { 0, 38, 46, 58 } -- vida que da cada gota
local RELLENA = 9 -- segundos en volver a hacer una gota
local OFRECE = 6 -- segundos que sostiene la gota en la boca; si nadie la pica, se la vuelve a tragar

-- la barriga enseña cuántas gotas trae: vacía, a medias o llena
local function ponerMiel(A, u, n)
	local m, tope = u.mem, GUARDA[u.forma]
	m.miel = math.clamp(n, 0, tope)
	if u.forma > 1 then A.recurso(u, "Miel", m.miel, tope, AMBAR) end
	A.mostrar(u, "Media", m.miel > 0 and m.miel < tope)
	A.mostrar(u, "Llena", m.miel >= tope)
end
local function guardarBolita(A, u, regresa)
	u.mem.bolita = nil
	A.mostrar(u, "Bolita", false)
	A.pose(u, nil)
	if regresa then ponerMiel(A, u, u.mem.miel + 1) end
end

return {
	nombre = "Hormiga mielera", cientifico = "Myrmecocystus mexicanus", rol = "Apoyo",
	lema = "Tiene miel en la boca. Pícale.",
	real = "Vive en zonas secas de México y Estados Unidos. Algunas obreras, las repletas, cuelgan del techo del nido con el abdomen hinchado de líquido dulce y lo devuelven boca a boca cuando falta comida. En México se comen desde hace siglos.",
	stats = { vida = 1.02, dano = 0.7, velocidad = 1.05, espera = 0.95, escala = 0.95 },
	crece = { Cabeza = { 0.95, 1, 1.05, 1.08 } },
	padres = { Media = "Gaster", Llena = "Gaster", Bolita = "Cabeza" },
	ocultos = { "Media", "Llena", "Bolita" },
	articulaciones = {
		Cabeza = { 0, 1.75, -1.1 }, Gaster = { 0, 1.75, 1.4 }, Cola = { 0, 1.8, 2.7 },
		MandibulaD = { 0.24, 1.55, -2.2 }, AntenaD = { 0.24, 2.0, -2.05 },
		Media = { 0, 1.75, 1.5 }, Llena = { 0, 1.75, 1.5 }, Bolita = { 0, 1.5, -3.2 },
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
		-- la gota que ofrece entre las mandíbulas
		{ "Bolita", "bola", 1.15, 1.15, 1.15, 0, 1.5, -3.35, MIEL2, alfa = 0.25, neon = true },
		{ "Bolita", "bola", 0.62, 0.62, 0.62, 0, 1.5, -3.35, MIEL },
	},
	alNacer = function(A, u)
		u.mem.lista = os.clock() + RELLENA
		ponerMiel(A, u, GUARDA[u.forma])
	end,
	alPulso = function(A, u)
		local m = u.mem
		local caben = GUARDA[u.forma] - (if m.bolita then 1 else 0)
		if m.miel >= caben then m.lista = os.clock() + RELLENA
		elseif os.clock() >= m.lista then
			m.lista = os.clock() + RELLENA
			ponerMiel(A, u, m.miel + 1)
		end
		if m.bolita and os.clock() > m.bolita then guardarBolita(A, u, true) end
	end,
	-- una aliada picó la gota
	alProbar = function(A, u, v)
		if not u.mem.bolita then return end
		guardarBolita(A, u, false)
		A.fxPropio(u, "gota", { a = u.modelo, b = v.modelo, n = 3 })
		A.fx("aura", { modelo = v.modelo, color = AMBAR, n = 8, dura = 0.5 })
		A.sonido("poner", v, 1.7)
		A.curar(u, v, CURA[u.forma], "MIEL")
	end,
	poses = {
		buche = { { 0 }, { 0.14, Cuerpo = { 0, 0.1, 0.3, 8, 0, 0 }, Gaster = { -18, 0, 0 }, Cabeza = { 16, 0, 0 } }, { 0.26, Cuerpo = { 0, 0, -0.3, -6, 0, 0 }, Gaster = { 14, 0, 0 }, Cabeza = { 8, 0, 0 }, Mandibulas = 30 }, { 0.5 } },
		-- cabeza en alto con la gota entre las mandíbulas
		ofrece = { mantiene = true, { 0 }, { 0.25, Cuerpo = { 0, 0.3, -0.2, 10, 0, 0 }, Cabeza = { 8, 0, 0 }, Mandibulas = 34, Antenas = { 20, 0, 0 } } },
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
		-- la barriga se exprime: una bola de miel que se achica y corre hacia la boca
		encoge = function(C, p)
			local r = C.raiz(p.modelo)
			if not r then return end
			local s = p.modelo:GetAttribute("Escala") or 1
			local q = C.pieza({ Shape = Enum.PartType.Ball, Size = Vector3.one * 2.9 * s, Color = TONOS[1], Transparency = 0.35, Position = r.Position })
			C.cuadros(0.4, function(k)
				q.Size = Vector3.one * (2.9 - 2.1 * k) * s
				q.CFrame = r.CFrame * CFrame.new(0, 0.5 * s, (2.8 - 6 * k * k) * s)
			end, function() q:Destroy() end)
		end,
	},
	habilidades = {
		{ nombre = "Gota de miel", texto = "Se le encoge la barriga y saca una gota de miel en la boca. Otra aliada tiene que picarla (morder junto a ella) para curarse 38 / 46 / 58. Guarda 1 / 2 / 3 gotas y hace una cada 9 s. Si nadie la pica en 6 s, o si vuelves a usarla, se la traga y no la pierde.",
			espera = 1, carga = 0.3, pose = "buche", rango = 30,
			puede = function(A, u)
				if u.mem.miel >= 1 or u.mem.bolita then return true end
				A.texto(u, "SIN MIEL", AMBAR)
				return false
			end,
			cuando = function(A, u)
				if u.mem.miel < 1 or u.mem.bolita then return false end
				for _, v in A.aliadas(u, A.pos(u), 16) do
					if not v.fija and v.hum.Health < v.hum.MaxHealth * 0.8 then return true end
				end
				return false
			end,
			aviso = function(A, u)
				if not u.mem.bolita then A.fxPropio(u, "encoge", { modelo = u.modelo }) end
			end,
			usar = function(A, u)
				local m = u.mem
				if m.bolita then
					guardarBolita(A, u, true)
					return
				end
				if m.miel < 1 then return false end
				ponerMiel(A, u, m.miel - 1)
				m.bolita = os.clock() + OFRECE
				A.mostrar(u, "Bolita", true)
				A.pose(u, "ofrece")
				A.sonido("poner", u, 1.4)
			end },
	},
}
