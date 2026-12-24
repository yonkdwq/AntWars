-- Pastora: cuida un solo pulgón que da gotas de melaza. Las enemigas se lo pueden matar.
-- El pulgón es una cría de esta misma especie: el modelo trae escondidos los grupos Pulgon y Gota1 a Gota3.
local OSCURO, CAFE, SEDA, SEDA_CLARA = 0x211B18, 0x382C25, 0x51463D, 0x6B5E52
local PATA, PATA_CLARA, AMBAR, MANDIBULA = 0x5C3E29, 0x7A573A, 0xC98B33, 0x3B2519
local VERDE, VERDE_CLARO, VERDE_OSCURO, OJO = 0x93C549, 0xBCE07A, 0x4F7328, 0x5A1D16
local MIEL = Color3.fromRGB(240, 172, 52)
-- por forma: Soldado, Major, Supermajor
local CADA, CURA = 5, { 16, 20, 26 } -- segundos que tarda cada gota, y vida que da
local AGUANTA, GUARDA = { 2, 3, 4 }, { 1, 2, 3 } -- mordidas que aguanta el pulgón y gotas que junta
local MUDAR, MUERTO = 3, 15 -- espera después de ponerlo, y si te lo matan

-- deja solo el grupo que se pide y quita las demás piezas (guarda las que llevan una articulación, que ocupa la animación)
local function disfrazar(A, r, quedan)
	local esconder = {}
	for _, p in r.modelo:GetChildren() do
		local g = p:GetAttribute("Grupo")
		if g and not quedan[g] then
			if p:FindFirstChildOfClass("Motor6D") then esconder[g] = true else p:Destroy() end
		end
	end
	for g in esconder do A.mostrar(r, g, false) end
end
local PULGON = { Pulgon = true, Gota1 = true, Gota2 = true, Gota3 = true }

local function pulgon(A, u)
	local x = u.mem.mio
	return if x and A.viva(x) then x else nil
end
-- trae la cría en la boca, o la suelta. Con la boca llena no muerde: bloqueo y pieza van siempre juntos
local function cargar(A, u, si)
	u.mem.lleva = si
	u.mem.bocaLlena = si or nil
	u.modelo:SetAttribute("BocaLlena", si or nil)
	A.mostrar(u, "Bebe", si)
end
local function ponerGotas(A, x, n)
	x.mem.gotas = n
	for i = 1, 3 do A.mostrar(x, "Gota" .. i, i <= n) end
	local duena = x.mem.duena
	if duena and duena.mem.mio == x then A.recurso(duena, "Melaza", n, x.mem.tope, MIEL) end
end

return {
	nombre = "Hormiga negra de jardín", cientifico = "Lasius niger", rol = "Apoyo",
	lema = "Cuida a su pulgón y su pulgón las cuida a todas.",
	real = "Pastorea pulgones: los toca con las antenas para que suelten melaza, un jugo dulce que la colonia bebe, y los defiende de las catarinas. En verano, muchos hormigueros sueltan a sus reinas y machos con alas el mismo día. Después del vuelo, la reina se arranca las alas y funda su colonia.",
	stats = { vida = 0.95, dano = 0.8, velocidad = 1.1, espera = 0.9, escala = 0.9 },
	articulaciones = {
		Cabeza = { 0, 1.7, -1.05 }, Gaster = { 0, 1.5, 1.35 }, Cola = { 0, 1.7, 2.95 },
		MandibulaD = { 0.3, 1.45, -2.3 }, AntenaD = { 0.26, 2.05, -2.1 },
		Bebe = { 0, 1.5, -2.6 }, Pulgon = { 0, 0.5, 0 }, Gota1 = { 0, 1.0, 1.5 }, Gota2 = { 0.6, 1.9, 0.9 }, Gota3 = { -0.6, 1.9, 0.9 },
	},
	padres = { Bebe = "Cabeza", Gota = "Pulgon" },
	ocultos = { "Pulgon", "Gota1", "Gota2", "Gota3" },
	modelo = {
		-- tórax con talle: lomo, hueco y giba, cubierto de vello sedoso
		{ "Torax", "caja", 0.86, 0.72, 1.6, 0, 1.55, 0, CAFE },
		{ "Torax", "caja", 1.02, 0.7, 0.72, 0, 1.78, -0.52, OSCURO },
		{ "Torax", "caja", 0.76, 0.1, 0.56, 0, 2.16, -0.52, SEDA_CLARA },
		{ "Torax", "caja", 0.72, 0.42, 0.44, 0, 1.84, 0.06, CAFE },
		{ "Torax", "caja", 0.8, 0.62, 0.5, 0, 1.74, 0.62, OSCURO },
		{ "Torax", "caja", 0.5, 0.08, 0.36, 0, 2.08, 0.62, SEDA },
		{ "Torax", "caja", 0.42, 0.4, 0.4, 0, 1.68, -1.0, CAFE },
		-- una sola escama parada en la cintura
		{ "Torax", "caja", 0.28, 0.28, 0.6, 0, 1.42, 1.15, CAFE },
		{ "Torax", "caja", 0.6, 0.72, 0.16, 0, 1.76, 1.12, SEDA, rx = 8 },
		-- cabeza redonda de ojos grandes
		{ "Cabeza", "caja", 1.14, 0.86, 1.0, 0, 1.74, -1.7, OSCURO },
		{ "Cabeza", "caja", 0.94, 0.72, 0.3, 0, 1.76, -1.18, CAFE },
		{ "Cabeza", "caja", 0.86, 0.12, 0.82, 0, 2.2, -1.66, SEDA },
		{ "Cabeza", "caja", 0.14, 0.4, 0.42, 0.56, 1.9, -1.78, 0x0C0A0A, esp = true },
		{ "Cabeza", "caja", 0.06, 0.12, 0.12, 0.63, 2.0, -1.88, 0xD8D2C8, esp = true },
		{ "Cabeza", "caja", 0.62, 0.38, 0.3, 0, 1.56, -2.24, SEDA },
		{ "MandibulaD", "linea", 0.3, 1.45, -2.3, 0.46, 1.42, -2.66, 0.2, MANDIBULA, esp = true },
		{ "MandibulaD", "linea", 0.46, 1.42, -2.66, 0.2, 1.4, -2.95, 0.16, MANDIBULA, esp = true },
		-- antenas largas de ordeñadora
		{ "AntenaD", "linea", 0.26, 2.05, -2.1, 0.95, 2.8, -2.35, 0.12, PATA, esp = true },
		{ "AntenaD", "linea", 0.95, 2.8, -2.35, 1.0, 2.35, -3.2, 0.11, PATA_CLARA, esp = true },
		{ "AntenaD", "linea", 1.0, 2.35, -3.2, 0.8, 1.95, -3.55, 0.14, AMBAR, esp = true },
		-- buche lleno de melaza: el abdomen se estira y se ven franjas de ámbar
		{ "Gaster", "caja", 1.2, 1.05, 0.44, 0, 1.6, 1.62, OSCURO },
		{ "Gaster", "caja", 1.5, 1.28, 0.22, 0, 1.68, 1.92, AMBAR },
		{ "Gaster", "caja", 1.84, 1.54, 0.6, 0, 1.76, 2.3, OSCURO },
		{ "Gaster", "caja", 1.24, 0.1, 0.5, 0, 2.55, 2.3, SEDA_CLARA },
		{ "Gaster", "caja", 1.72, 1.44, 0.24, 0, 1.75, 2.7, AMBAR },
		{ "Cola", "caja", 1.62, 1.36, 0.46, 0, 1.73, 3.02, OSCURO },
		{ "Cola", "caja", 1.04, 0.1, 0.36, 0, 2.43, 3.02, SEDA },
		{ "Cola", "caja", 1.32, 1.1, 0.16, 0, 1.7, 3.32, AMBAR },
		{ "Cola", "caja", 1.08, 0.9, 0.36, 0, 1.68, 3.54, CAFE },
		{ "Cola", "caja", 0.36, 0.34, 0.2, 0, 1.62, 3.8, SEDA_CLARA },
		{ "PataD1", "linea", 0.42, 1.45, -0.5, 1.35, 2.2, -1.15, 0.22, PATA, esp = true },
		{ "PataD1", "linea", 1.35, 2.2, -1.15, 2.1, 0.1, -2.1, 0.15, PATA_CLARA, esp = true },
		{ "PataD2", "linea", 0.42, 1.45, 0.05, 1.5, 2.25, 0.05, 0.22, PATA, esp = true },
		{ "PataD2", "linea", 1.5, 2.25, 0.05, 2.4, 0.1, 0.1, 0.15, PATA_CLARA, esp = true },
		{ "PataD3", "linea", 0.42, 1.45, 0.55, 1.4, 2.35, 1.3, 0.22, PATA, esp = true },
		{ "PataD3", "linea", 1.4, 2.35, 1.3, 2.25, 0.1, 2.5, 0.15, PATA_CLARA, esp = true },
		-- la cría de pulgón que lleva en la boca, lista para poner
		{ "Bebe", "caja", 0.72, 0.62, 0.86, 0, 1.5, -3.2, VERDE },
		{ "Bebe", "caja", 0.86, 0.72, 0.42, 0, 1.54, -3.05, VERDE_CLARO },
		{ "Bebe", "caja", 0.46, 0.4, 0.3, 0, 1.46, -3.74, VERDE },
		{ "Bebe", "caja", 0.08, 0.12, 0.12, 0.23, 1.54, -3.78, OJO, esp = true },
		{ "Bebe", "linea", 0.24, 1.84, -2.98, 0.32, 2.12, -2.84, 0.09, VERDE_OSCURO, esp = true },
		-- pulgón grande (escondido): cuerpo de pera, dos tubitos atrás y patas flacas
		{ "Pulgon", "caja", 1.5, 1.15, 1.5, 0, 1.0, -0.1, VERDE },
		{ "Pulgon", "caja", 1.86, 1.42, 1.05, 0, 1.12, 0.6, VERDE },
		{ "Pulgon", "caja", 1.2, 0.14, 1.5, 0, 1.86, 0.36, VERDE_CLARO },
		{ "Pulgon", "caja", 1.0, 0.82, 0.55, 0, 0.94, -1.05, VERDE_CLARO },
		{ "Pulgon", "caja", 0.14, 0.24, 0.24, 0.5, 1.1, -1.15, OJO, esp = true },
		{ "Pulgon", "caja", 0.34, 0.26, 0.34, 0, 1.0, 1.28, VERDE_OSCURO },
		{ "Pulgon", "linea", 0.55, 1.75, 0.8, 0.75, 2.35, 1.2, 0.18, VERDE_OSCURO, esp = true },
		{ "Pulgon", "linea", 0.28, 1.35, -1.25, 0.7, 1.75, -2.1, 0.09, VERDE_OSCURO, esp = true },
		{ "Pulgon", "linea", 0.65, 0.8, -0.6, 1.4, 0.06, -1.1, 0.13, VERDE_OSCURO, esp = true },
		{ "Pulgon", "linea", 0.75, 0.8, 0.1, 1.6, 0.06, 0.15, 0.13, VERDE_OSCURO, esp = true },
		{ "Pulgon", "linea", 0.8, 0.8, 0.7, 1.55, 0.06, 1.35, 0.13, VERDE_OSCURO, esp = true },
		{ "Gota1", "bola", 0.95, 0.95, 0.95, 0, 1.15, 1.75, 0xF0AC34, alfa = 0.15 },
		{ "Gota1", "caja", 0.2, 0.2, 0.2, 0.2, 1.45, 1.95, 0xFFF3CF },
		{ "Gota2", "bola", 0.85, 0.85, 0.85, 0.8, 2.45, 1.25, 0xF0AC34, alfa = 0.15 },
		{ "Gota3", "bola", 0.85, 0.85, 0.85, -0.8, 2.45, 1.25, 0xF0AC34, alfa = 0.15 },
	},
	alPulso = function(A, u)
		local m = u.mem
		if m.pulgon then
			if not A.viva(m.duena) or m.duena.mem.mio ~= u then -- se quedó sin pastora
				u.retirado, u.muerta = true, true
				u.modelo:Destroy()
				return
			end
			if m.gotas < m.tope and os.clock() >= m.lista then
				m.lista = os.clock() + CADA
				ponerGotas(A, u, m.gotas + 1)
			end
			if m.gotas < 1 then return end
			-- la primera aliada herida que se acerque se bebe una gota
			for _, x in A.aliadas(u, A.pos(u), 5.5) do
				if not x.fija and x.hum.Health < x.hum.MaxHealth - 1 then
					if m.gotas == m.tope then m.lista = os.clock() + CADA end
					ponerGotas(A, u, m.gotas - 1)
					A.curar(m.duena, x, m.cura, "MELAZA")
					A.fx("estallido", { pos = A.pos(u) + Vector3.new(0, 0.5, 0), color = MIEL, n = 6, tam = 0.4, fuerza = 12, dura = 0.45 })
					A.sonido("adn", u, 1.5)
					return
				end
			end
			return
		end
		-- trae al pulgón en la boca cuando no tiene uno puesto y ya puede ponerlo. No lo suelta hasta ponerlo,
		-- y no saca otro en la sala de una reina: ahí no se puede poner y se quedaría sin morder
		local lleva = u.forma > 1 and not pulgon(A, u) and (m.lleva or (os.clock() >= (u.esperas[1] or 0) and not A.zonaReina(A.pos(u))))
		if m.lleva ~= lleva then cargar(A, u, lleva) end
	end,
	-- al pulgón se le cuentan mordidas, no vida: quien sea que lo muerda le quita una
	alRecibir = function(A, u, _, n, opc)
		if not u.mem.pulgon then return n end
		return if opc.deLado then 0 else 1 -- la mordida ancha de la Supermajor no lo mata de pasada: hay que ir por él
	end,
	alMorir = function(A, u)
		local m = u.mem
		if not m.pulgon then return end
		A.fx("estallido", { pos = u.raiz.Position, color = { Color3.fromRGB(147, 197, 73), MIEL }, n = 14, tam = 0.6, fuerza = 18 })
		local d = m.duena
		if d.mem.mio == u and A.viva(d) then
			d.mem.mio = nil
			A.recurso(d, nil)
			A.recargar(d, 1, MUERTO)
			A.texto(d, "¡MATARON A TU PULGÓN!", Color3.fromRGB(255, 120, 90))
		end
	end,
	poses = {
		-- agacha la cabeza, abre la boca y luego acaricia con las antenas
		posar = {
			{ 0 },
			{ 0.2, Cabeza = { 22, 0, 0 }, Cuerpo = { 0, 0.3, 0.4, 10, 0, 0 } },
			{ 0.32, Cabeza = { -30, 0, 0 }, Cuerpo = { 0, -0.3, -0.7, -12, 0, 0 }, Mandibulas = 45 },
			{ 0.45, Cabeza = { -24, 0, 0 }, Cuerpo = { 0, -0.3, -0.5, -10, 0, 0 }, Antenas = { -38, 0, 0 } },
			{ 0.55, Cabeza = { -24, 0, 0 }, Cuerpo = { 0, -0.3, -0.5, -10, 0, 0 }, Antenas = { -8, 0, 0 } },
			{ 0.65, Cabeza = { -24, 0, 0 }, Cuerpo = { 0, -0.3, -0.5, -10, 0, 0 }, Antenas = { -38, 0, 0 } },
			{ 0.75, Cabeza = { -24, 0, 0 }, Cuerpo = { 0, -0.3, -0.5, -10, 0, 0 }, Antenas = { -8, 0, 0 } },
			{ 1.05 },
		},
	},
	habilidades = {
		{ nombre = "Pulgón", texto = "Pone su único pulgón; mientras lo trae en la boca no puede morder. Si ya tenía uno, lo muda con todo y gotas. Junta una gota cada 5 s (guarda 1 / 2 / 3) y cura 16 / 20 / 26 a la aliada herida que se acerque. Las enemigas lo matan con 2 / 3 / 4 mordidas, y entonces tardas 15 s en traer otro. Cerca de una reina no se puede poner.",
			espera = MUDAR, cortada = 1, carga = 0.32, pose = "posar", rango = 70,
			cuando = function(A, u) return pulgon(A, u) == nil end,
			usar = function(A, u, n)
				local lugar = A.frente(u, 4.2 * A.escala(u))
				if A.zonaReina(lugar) then
					A.texto(u, "Aquí no: es la sala de la reina", MIEL)
					return false
				end
				local viejo, gotas, mordidas = pulgon(A, u), 0, 0
				if viejo then
					gotas = viejo.mem.gotas
					mordidas = viejo.hum.MaxHealth - viejo.hum.Health -- mudarlo no lo cura
					A.fx("polvo", { pos = A.pos(viejo), n = 5 })
					viejo.retirado, viejo.muerta = true, true
					viejo.modelo:Destroy()
				end
				local x = A.invocar(u, { forma = 1, pos = lugar, escala = 1 + 0.12 * n, vida = AGUANTA[n], dano = 0, dura = 3600, max = 1, ia = "pasta" })
				x.fija = true
				x.modelo:SetAttribute("SinMarca", true) -- es pulgón, no hormiga
				x.hum.Health = math.max(0.5, x.hum.MaxHealth - mordidas)
				local m = x.mem
				m.pulgon, m.duena, m.tope, m.cura, m.lista = true, u, GUARDA[n], CURA[n], os.clock() + CADA
				disfrazar(A, x, PULGON)
				A.mostrar(x, "Pulgon", true)
				u.mem.mio = x
				ponerGotas(A, x, gotas)
				cargar(A, u, false)
				A.fx("polvo", { pos = lugar, n = 6, fuerza = 9 })
				A.sonido("poner", lugar, 1.4)
			end },
	},
}
