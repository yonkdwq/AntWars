-- Pastora: se escurre invisible un momento, y cuida un solo pulgón que da gotas de melaza. Las enemigas se lo pueden matar.
-- El pulgón es una cría de esta misma especie: el modelo trae escondidos los grupos Pulgon y Gota1. Junta una sola gota: con cada casta es más grande y cura más.
local OSCURO, CAFE, SEDA, SEDA_CLARA = 0x211B18, 0x382C25, 0x51463D, 0x6B5E52
local PATA, PATA_CLARA, AMBAR, MANDIBULA = 0x5C3E29, 0x7A573A, 0xC98B33, 0x3B2519
local MIEL = Color3.fromRGB(240, 172, 52)
-- por forma: Soldado, Major, Supermajor
local CADA, CURA = 5, { 0.2, 0.22, 0.25 } -- segundos que tarda cada gota, y parte de su vida completa que le da a quien la toma
local AGUANTA, GOTA = { 2, 3, 4 }, { 1, 1.3, 1.6 } -- mordidas que aguanta el pulgón y tamaño de su gota
-- escurrirse: segundos que dura y lo que alcanza a recorrer
local OCULTA, RECORRE = 1.3, { 46, 50, 54 }
local TAMANO, BEBE = { 1, 1.4, 1.8 }, 15 -- tamaño del pulgón, y a cuántos studs alcanza su gota una aliada
local PULGONES = 2 -- número de la habilidad del pulgón
local MUDAR, MUERTO = 3, 30 -- espera después de ponerlo o recogerlo, y si te lo matan
local CALMA, SANA = 20, 5 -- segundos puesto en el suelo sin que lo ataquen para empezar a curarse, y lo que tarda en recuperar cada mordida
local VERDE = Color3.fromRGB(147, 197, 73)
local HUMO = { Color3.fromRGB(205, 200, 190), Color3.fromRGB(168, 161, 150), Color3.fromRGB(122, 115, 106) }
local HOJA = { VERDE, Color3.fromRGB(92, 143, 52) }
local RECOGE = 8 -- studs por escala: más cerca que eso, el botón lo recoge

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
local PULGON = { Pulgon = true, Gota1 = true }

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
-- suma el tiempo en paz del pulgón puesto. Si perdió vida desde la última vez, empieza de cero
local function contarCalma(x)
	local m = x.mem
	if x.hum.Health < m.sangre then m.calma = 0 else m.calma += os.clock() - m.visto end
	m.sangre, m.visto = x.hum.Health, os.clock()
end
-- quita el pulgón del piso sin matarlo. Regresa su gota, las mordidas que ya le dieron y su tiempo en paz: ni mudarlo ni recogerlo lo cura
local function levantar(x)
	contarCalma(x)
	local g = { gotas = x.mem.gotas, mordidas = x.hum.MaxHealth - x.hum.Health, calma = x.mem.calma }
	x.retirado, x.muerta = true, true
	x.modelo:Destroy()
	return g
end
local function cerca(A, u, x, margen)
	return (A.plano(A.pos(x) - A.pos(u))).Magnitude < RECOGE * A.escala(u) + (margen or 0)
end
local function ponerGotas(A, x, n)
	x.mem.gotas = n
	A.mostrar(x, "Gota1", n > 0)
	-- la rayita de miel que se le llena arriba (la dibuja LabCliente): a qué hora sale la que sigue. 0 = ya la tiene
	x.modelo:SetAttribute("Leche", ("%.2f|%d"):format(if n >= x.mem.tope then 0 else workspace:GetServerTimeNow() + x.mem.lista - os.clock(), CADA))
	local duena = x.mem.duena
	if duena and duena.mem.mio == x then A.recurso(duena, "Melaza", n, x.mem.tope, MIEL, "gotita", "Melaza") end
end
-- pone en el piso el pulgón de la casta "n". g: lo que ya traía (gotas, mordidas, calma y, si solo creció, cuándo toca su gota)
local function plantar(A, u, n, lugar, g)
	local x = A.invocar(u, { forma = 1, pos = lugar, escala = TAMANO[n], vida = AGUANTA[n], dano = 0, dura = 3600, max = 1, ia = "pasta" })
	x.fija = true
	x.modelo:SetAttribute("SinMarca", true) -- es pulgón, no hormiga
	x.modelo:SetAttribute("Pastora", if u.jugador then u.jugador.UserId else 0) -- de quién es. Su círculo verde lo ve todo su equipo (LabCliente)
	x.hum.Health = math.max(0.5, x.hum.MaxHealth - g.mordidas)
	local m = x.mem
	m.pulgon, m.duena, m.tope, m.cura, m.lista = true, u, 1, CURA[n], g.lista or os.clock() + CADA
	m.calma, m.visto, m.sangre = g.calma, os.clock(), x.hum.Health
	disfrazar(A, x, PULGON)
	for _, p in x.modelo:GetChildren() do if p:GetAttribute("Grupo") == "Gota1" then p.Size *= GOTA[n] end end
	A.mostrar(x, "Pulgon", true)
	u.mem.mio = x
	ponerGotas(A, x, g.gotas)
	return x
end

local molde = {
	-- tórax con talle: lomo, hueco y giba, cubierto de vello sedoso
	{ "Torax", "caja", 0.86, 0.72, 1.6, 0, 1.55, 0, CAFE },
	{ "Torax", "caja", 1.02, 0.7, 0.72, 0, 1.78, -0.52, OSCURO },
	{ "Torax", "caja", 0.76, 0.1, 0.56, 0, 2.16, -0.52, SEDA_CLARA },
	{ "Torax", "caja", 0.72, 0.42, 0.44, 0, 1.84, 0.06, CAFE },
	{ "Torax", "caja", 0.8, 0.62, 0.5, 0, 1.74, 0.62, OSCURO },
	{ "Torax", "caja", 0.5, 0.08, 0.36, 0, 2.08, 0.62, SEDA },
	{ "Torax", "caja", 0.42, 0.4, 0.4, 0, 1.68, -1.0, CAFE },
	{ "Torax", "caja", .075, .15, .34, .51, 1.91, -.57, AMBAR, esp = true },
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
	{ "Cabeza", "caja", .16, .115, .095, .25, 1.99, -2.21, AMBAR, esp = true },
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
	-- patas compactas: muslo redondo, pantorrilla corta y pie
	{ "PataD1", "linea", 0.42, 1.45, -0.5, 1.28, 2.12, -1.08, 0.28, PATA, esp = true },
	{ "PataD1", "linea", 1.28, 2.12, -1.08, 1.82, 0.45, -1.72, 0.16, PATA_CLARA, esp = true },
	{ "PataD1", "linea", 1.82, 0.45, -1.72, 2.22, 0.09, -2.2, 0.115, MANDIBULA, esp = true },
	{ "PataD2", "linea", 0.42, 1.45, 0.05, 1.42, 2.16, 0.05, 0.28, PATA, esp = true },
	{ "PataD2", "linea", 1.42, 2.16, 0.05, 2.04, 0.45, 0.08, 0.16, PATA_CLARA, esp = true },
	{ "PataD2", "linea", 2.04, 0.45, 0.08, 2.52, 0.09, 0.12, 0.115, MANDIBULA, esp = true },
	{ "PataD3", "linea", 0.42, 1.45, 0.55, 1.3, 2.24, 1.22, 0.28, PATA, esp = true },
	{ "PataD3", "linea", 1.3, 2.24, 1.22, 1.92, 0.45, 2.08, 0.16, PATA_CLARA, esp = true },
	{ "PataD3", "linea", 1.92, 0.45, 2.08, 2.36, 0.09, 2.62, 0.115, MANDIBULA, esp = true },
	-- Pulgón del mapa en dos tamaños y gotas de la mielera.
	{ "Bebe", "caja", 0.469, 0.3474, 0.5732, 0, 1.4711, -3.24, 0x80B443 },
	{ "Pulgon", "caja", 1.215, 0.9, 1.485, 0, 1.35, 0, 0x80B443 },
	{ "Bebe", "caja", 0.6809, 0.4829, 0.6357, 0, 1.5128, -2.9621, 0x93C549 },
	{ "Pulgon", "caja", 1.764, 1.251, 1.647, 0, 1.458, 0.72, 0x93C549 },
	{ "Bebe", "caja", 0.5246, 0.1598, 0.4759, 0, 1.7629, -2.9412, 0xBCE07A },
	{ "Pulgon", "caja", 1.359, 0.414, 1.233, 0, 2.106, 0.774, 0xBCE07A },
	{ "Bebe", "caja", 0.462, 0.3474, 0.1841, 0, 1.5267, -2.5973, 0x77AC39 },
	{ "Pulgon", "caja", 1.197, 0.9, 0.477, 0, 1.494, 1.665, 0x77AC39 },
	{ "Bebe", "linea", 0.2015, 1.6969, -2.7502, 0.264, 1.9262, -2.5695, 0.065, 0x39582D, esp = true },
	{ "Pulgon", "linea", 0.522, 1.935, 1.269, 0.684, 2.529, 1.737, 0.162, 0x39582D, esp = true },
	{ "Bebe", "caja", 0.4655, 0.3057, 0.3196, 0, 1.478, -3.5943, 0xAADD63 },
	{ "Pulgon", "caja", 1.206, 0.792, 0.828, 0, 1.368, -0.918, 0xAADD63 },
	{ "Bebe", "caja", 0.1007, 0.1251, 0.1112, 0.2154, 1.5232, -3.702, 0x341725, esp = true },
	{ "Pulgon", "caja", 0.261, 0.324, 0.288, 0.558, 1.485, -1.197, 0x341725, esp = true },
	{ "Pulgon", "caja", 0.046, 0.094, 0.092, 0.691, 1.56, -1.25, 0xFFF5CB, esp = true },
	{ "Bebe", "linea", 0.132, 1.5823, -3.702, 0.3787, 1.8428, -4.0078, 0.065, 0x425830, esp = true },
	{ "Pulgon", "linea", 0.342, 1.638, -1.197, 0.981, 2.313, -1.989, 0.108, 0x425830, esp = true },
	{ "Pulgon", "caja", 0.159, 0.154, 0.168, 1.008, 2.31, -1.987, 0x323E21, esp = true },
	{ "Pulgon", "linea", 0.459, 1.197, -0.585, 1.386, 1.233, -1.026, 0.1755, 0x5A792E, esp = true },
	{ "Bebe", "linea", 0.18, 1.412, -3.46, 0.6774, 0.9639, -3.8514, 0.065, 0x384C28, esp = true },
	{ "Pulgon", "linea", 1.386, 1.1969, -1.026, 1.755, 0.0359, -1.584, 0.144, 0x384C28, esp = true },
	{ "Pulgon", "linea", 0.459, 1.197, 0, 1.602, 1.233, 0, 0.1755, 0x5A792E, esp = true },
	{ "Bebe", "linea", 0.18, 1.412, -3.24, 0.7886, 0.9599, -3.24, 0.065, 0x384C28, esp = true },
	{ "Pulgon", "linea", 1.602, 1.1866, 0, 2.043, 0.0256, 0, 0.144, 0x384C28, esp = true },
	{ "Pulgon", "linea", 0.459, 1.197, 0.585, 1.386, 1.233, 1.026, 0.1755, 0x5A792E, esp = true },
	{ "Bebe", "linea", 0.18, 1.412, -3.02, 0.6774, 0.9639, -2.6286, 0.065, 0x384C28, esp = true },
	{ "Pulgon", "linea", 1.386, 1.1969, 1.026, 1.755, 0.0359, 1.584, 0.144, 0x384C28, esp = true },
	{ "Gota1", "caja", 0.82, 0.5986, 0.82, 0, 1.58, 2.22, 0xF49211 },
	{ "Gota1", "caja", 0.6396, 0.8298, 0.6396, 0, 1.5964, 2.22, 0xFFC02F },
	{ "Gota1", "caja", 0.4723, 0.2526, 0.4723, 0, 1.2356, 2.22, 0xBD5409 },
	{ "Gota1", "caja", 0.8495, 0.1574, 0.2198, 0, 1.7768, 2.22, 0xFFE99F },
	{ "Gota2", "caja", 0.82, 0.5986, 0.82, 0.8, 2.76, 1.92, 0xF49211 },
	{ "Gota2", "caja", 0.6396, 0.8298, 0.6396, 0.8, 2.7764, 1.92, 0xFFC02F },
	{ "Gota2", "caja", 0.4723, 0.2526, 0.4723, 0.8, 2.4156, 1.92, 0xBD5409 },
	{ "Gota2", "caja", 0.8495, 0.1574, 0.2198, 0.8, 2.9568, 1.92, 0xFFE99F },
	{ "Gota3", "caja", 0.82, 0.5986, 0.82, -0.8, 2.76, 1.92, 0xF49211 },
	{ "Gota3", "caja", 0.6396, 0.8298, 0.6396, -0.8, 2.7764, 1.92, 0xFFC02F },
	{ "Gota3", "caja", 0.4723, 0.2526, 0.4723, -0.8, 2.4156, 1.92, 0xBD5409 },
	{ "Gota3", "caja", 0.8495, 0.1574, 0.2198, -0.8, 2.9568, 1.92, 0xFFE99F },
}

local modelos = {}
for i = 1, 4 do
	local lista = {}
	local buche = ({0.73,0.91,1.01,1.14})[i]
	local pecho = ({0.83,1,1.13,1.26})[i]
	local paso = ({1.12,1,0.88,0.81})[i]
	for _, pieza in molde do
		local p = table.clone(pieza)
		local g = p[1]
		if g=="Gaster" or g=="Cola" or g=="Torax" or g=="Cabeza" then
			local f = if g=="Gaster" or g=="Cola" then buche else pecho
			p[3] *= f
			p[6] *= f
			p[4] *= f
			p[7] = 1.7+(p[7]-1.7)*f
			if g=="Torax" and p[8]<0.9 and p[8]>-0.95 then
				local arco = ({0.93,1,1.13,1.32})[i]
				p[4] *= arco
				p[7] = 1.46+(p[7]-1.46)*arco
			elseif g=="Gaster" or g=="Cola" then
				p[7] += ({0,0,0.06,0.21})[i]*(p[8]-1.45)
			end
		elseif g:match("^Pata") then
			p[9] *= pecho
			for j=3,6,3 do
				if p[j]>0.5 then p[j+2] *= paso end
			end
		elseif g=="MandibulaD" then
			p[9] *= pecho
		end
		table.insert(lista, p)
	end
	if i>=3 then
		table.insert(lista, {"Torax","caja",if i==4 then 1.17 else 0.91,if i==4 then 0.65 else 0.38,0.83,0,if i==4 then 2.12 else 2.02,0.04,CAFE})
	end
	modelos[i] = lista
end

return {
	nombre = "Hormiga negra de jardín", cientifico = "Lasius niger", rol = "Apoyo",
	lema = "Cuida a su pulgón y su pulgón las cuida a todas.",
	real = "Pastorea pulgones: los toca con las antenas para que suelten melaza, un jugo dulce que la colonia bebe, y los defiende de las catarinas. En verano, muchos hormigueros sueltan a sus reinas y machos con alas el mismo día. Después del vuelo, la reina se arranca las alas y funda su colonia.",
	seBorra = true, -- invisible, las rivales no la ven nada (LabCliente)
	stats = { vida = 0.93, dano = 0.78, velocidad = 1.1, espera = 0.9, escala = 0.9 },
	articulaciones = {
		Cabeza = { 0, 1.7, -1.05 }, Gaster = { 0, 1.5, 1.35 }, Cola = { 0, 1.7, 2.95 },
		MandibulaD = { 0.3, 1.45, -2.3 }, AntenaD = { 0.26, 2.05, -2.1 },
		Bebe = { 0, 1.5, -2.6 }, Pulgon = { 0, 0.5, 0 }, Gota1 = { 0, 1.0, 1.5 }, Gota2 = { 0.6, 1.9, 0.9 }, Gota3 = { -0.6, 1.9, 0.9 },
	},
	padres = { Bebe = "Cabeza", Gota = "Pulgon" },
	ocultos = { "Pulgon", "Gota1", "Gota2", "Gota3" },
	modelo = modelos[2],
	modelosPorForma = modelos,
	alPulso = function(A, u)
		local m = u.mem
		if m.pulgon then
			if not A.viva(m.duena) or m.duena.mem.mio ~= u then -- se quedó sin pastora
				u.retirado, u.muerta = true, true
				u.modelo:Destroy()
				return
			end
			contarCalma(u)
			if u.hum.Health >= u.hum.MaxHealth then m.calma = 0
			elseif m.calma >= CALMA then -- se está curando: le suben chispitas verdes
				A.fx("aura", { modelo = u.modelo, color = VERDE, n = 2, dura = 0.5 })
				if m.calma >= CALMA + SANA then
					m.calma -= SANA
					A.curar(m.duena, u, 1)
					m.sangre = u.hum.Health
				end
			end
			if m.gotas < m.tope and os.clock() >= m.lista then
				m.lista = os.clock() + CADA
				ponerGotas(A, u, m.gotas + 1)
			end
			if m.gotas < 1 then return end
			-- la primera aliada herida que se acerque se bebe una gota
			for _, x in A.aliadas(u, A.pos(u), BEBE) do
				if not x.fija and x.hum.Health < x.hum.MaxHealth - 1 then
					if m.gotas == m.tope then m.lista = os.clock() + CADA end
					ponerGotas(A, u, m.gotas - 1)
					A.curar(m.duena, x, x.hum.MaxHealth * m.cura, "MIEL")
					A.fxPropio(u, "cura", { modelo = x.modelo })
					A.fx("estallido", { pos = A.pos(u) + Vector3.new(0, 0.5, 0), color = MIEL, n = 6, tam = 0.4, fuerza = 12, dura = 0.45 })
					A.sonido("adn", u, 1.5)
					return
				end
			end
			return
		end
		-- si la aturdieron justo cuando se lo mataban, la espera corta no perdona la larga
		if m.luto and (u.esperas[PULGONES] or 0) < m.luto and os.clock() < m.luto then A.recargar(u, PULGONES, m.luto - os.clock()) end
		-- trae al pulgón en la boca cuando no tiene uno puesto y ya puede ponerlo. No lo suelta hasta ponerlo,
		-- y no saca otro en la sala de una reina: ahí no se puede poner y se quedaría sin morder
		local lleva = u.forma > 1 and not pulgon(A, u) and (m.lleva or (os.clock() >= (u.esperas[PULGONES] or 0) and not A.zonaReina(A.pos(u))))
		if m.lleva ~= lleva then cargar(A, u, lleva) end
	end,
	-- al pulgón se le cuentan mordidas, no vida: quien sea que lo muerda le quita una
	alRecibir = function(A, u, _, n, opc)
		if not u.mem.pulgon then return n end
		return if opc.deLado or opc.sigue then 0 else 1 -- la mordida ancha de la Supermajor no lo mata de pasada: hay que ir por él
	end,
	alMorir = function(A, u)
		local m = u.mem
		if not m.pulgon then return end
		A.fx("estallido", { pos = u.raiz.Position, color = { VERDE, MIEL }, n = 14, tam = 0.6, fuerza = 18 })
		local d = m.duena
		if d.mem.mio == u and A.viva(d) then
			d.mem.mio = nil
			A.recurso(d, nil)
			A.recargar(d, PULGONES, MUERTO)
			d.mem.luto = d.esperas[PULGONES]
			A.texto(d, "¡MATARON A TU PULGÓN!", Color3.fromRGB(255, 120, 90))
		end
	end,
	-- al evolucionar, el pulgón puesto se queda en su lugar y solo crece. El que trae en la boca conserva su gota y sus mordidas
	alCrecer = function(A, u, antes)
		local m, x = u.mem, antes.mio
		m.guardado = antes.guardado
		if u.lab == "partida" then m.luto = antes.luto end -- en la zona de pruebas las esperas se borran
		if not x or not A.viva(x) then return end
		local marco, lista = x.raiz.CFrame, x.mem.lista
		local g = levantar(x)
		g.lista = lista
		x = plantar(A, u, u.forma - 1, marco.Position, g)
		x.modelo:PivotTo(CFrame.new(x.raiz.Position) * marco.Rotation)
		A.fx("aura", { modelo = x.modelo, color = VERDE, n = 8, dura = 0.6 })
	end,
	poses = {
		posar = {
			{ 0 },
			{ 0.1, Cabeza = { 5, 0, 0 }, Cuerpo = { 0, 0.06, 0.08, 2, 0, 0 }, Mandibulas = 0, Antenas = { 6, 0, 0 } },
			{ 0.24, Cabeza = { -10, 0, 0 }, Cuerpo = { 0, -0.1, -0.39, -5, 0, 0 }, Mandibulas = 2, Antenas = { -10, 0, 0 } },
			{ 0.32, Cabeza = { -16, 0, 0 }, Cuerpo = { 0, -0.14, -0.65, -6, 0, 0 }, Mandibulas = 24, Antenas = { -14, 0, 0 } },
			{ 0.42, Cabeza = { -14, 0, 0 }, Cuerpo = { 0, -0.13, -0.59, -6, 0, 0 }, Mandibulas = 32, Antenas = { -25, 0, 0 } },
			{ 0.54, Cabeza = { -9, 0, 0 }, Cuerpo = { 0, -0.08, -0.32, -4, 0, 0 }, Mandibulas = 16, Antenas = { -7, 0, 0 } },
			{ 0.66, Cabeza = { -6, 0, 0 }, Cuerpo = { 0, -0.04, -0.15, -2, 0, 0 }, Mandibulas = 6, Antenas = { -23, 0, 0 } },
			{ 0.86 },
		},
		recoger = {
			{ 0 },
			{ 0.12, Cabeza = { -5, 0, 0 }, Cuerpo = { 0, -0.05, -0.16, -2, 0, 0 }, Mandibulas = 18, Antenas = { -24, 0, 0 } },
			{ 0.23, Cabeza = { -12, 0, 0 }, Cuerpo = { 0, -0.1, -0.45, -5, 0, 0 }, Mandibulas = 32, Antenas = { -10, 0, 0 } },
			{ 0.29, Cabeza = { -16, 0, 0 }, Cuerpo = { 0, -0.14, -0.65, -6, 0, 0 }, Mandibulas = 23, Antenas = { 2, 0, 0 } },
			{ 0.32, Cabeza = { -16, 0, 0 }, Cuerpo = { 0, -0.14, -0.65, -6, 0, 0 }, Mandibulas = 2, Antenas = { 6, 0, 0 } },
			{ 0.39, Cabeza = { -13, 0, 0 }, Cuerpo = { 0, -0.12, -0.54, -5, 0, 0 }, Mandibulas = 0, Antenas = { 10, 0, 0 } },
			{ 0.61, Cabeza = { 9, 0, 0 }, Cuerpo = { 0, 0.08, 0.08, 3, 0, 0 }, Mandibulas = 0, Antenas = { 14, 0, 0 } },
			{ 0.76, Cabeza = { 3, 0, 0 }, Cuerpo = { 0, 0.03, 0.03, 1, 0, 0 }, Mandibulas = 0, Antenas = { -6, 0, 0 } },
			{ 0.92 },
		},
	},
	fx = {
		-- cruces verdes que le suben a quien se bebió la gota: así se entiende que la curó
		cura = function(C, p)
			local r = C.raiz(p.modelo)
			if not r then return end
			local s = p.modelo:GetAttribute("Escala") or 1
			for i = 1, 5 do
				local a = i * 1.257 + C.azar:NextNumber(-0.3, 0.3)
				local lugar = Vector3.new(math.cos(a) * 1.5 * s, (0.4 + i % 3 * 0.5) * s, math.sin(a) * 1.5 * s)
				local tam, palos = 0.5 + 0.25 * s, {}
				for j, t in { Vector3.new(0.9, 0.3, 0.25), Vector3.new(0.3, 0.9, 0.26) } do
					palos[j] = C.pieza({ Name = "CruzCura", Size = t * tam, Color = Color3.fromRGB(120, 235, 110), Position = r.Position + lugar })
				end
				C.cuadros(1.1 + i * 0.08, function(k)
					local cf = CFrame.new(r.Position + lugar + Vector3.new(0, (2 + s) * k, 0)) * workspace.CurrentCamera.CFrame.Rotation
					for _, q in palos do q.CFrame, q.Transparency = cf, math.max(0, k - 0.5) * 2 end
				end, function() for _, q in palos do q:Destroy() end end)
			end
		end,
		-- bomba de humo de cubitos y hojas: se queda donde se escurrió. "chica" es el puf de cuando reaparece
		humo = function(C, p)
			local s = p.s * (if p.chica then 0.6 else 1)
			local dura = if p.chica then 0.4 else 0.85
			for i = 1, if p.chica then 6 else 13 do
				local a, d = i * 2.4, (0.5 + i % 4 * 0.62) * s
				local meta = p.pos + Vector3.new(math.cos(a) * d, (0.7 + i % 5 * 0.72) * s, math.sin(a) * d)
				local tam = C.azar:NextNumber(1.1, 2) * s
				local q = C.pieza({ Size = Vector3.one * 0.1, Color = HUMO[i % 3 + 1], Transparency = 0.1, Position = p.pos })
				C.cuadros(dura, function(k)
					local sale = 1 - (1 - math.min(1, k * 4)) ^ 2
					q.Size = Vector3.one * math.max(0.05, tam * sale * (1 - math.max(0, k - 0.6) * 0.9))
					q.CFrame = CFrame.new(p.pos:Lerp(meta, sale) + Vector3.new(0, k * 0.9 * s, 0)) * CFrame.Angles(k * 0.6, a + k, 0)
					q.Transparency = 0.1 + 0.9 * math.max(0, (k - 0.6) / 0.4)
				end, function() q:Destroy() end)
			end
			for i = 1, if p.chica then 3 else 8 do
				local a, lejos, alto = i * 0.785 + 0.3, C.azar:NextNumber(2.4, 4) * s, C.azar:NextNumber(2, 3.6) * s
				local q = C.pieza({ Size = Vector3.new(0.95, 0.12, 0.5) * s, Color = HOJA[i % 2 + 1], Position = p.pos })
				C.cuadros(dura + 0.15, function(k)
					q.CFrame = CFrame.new(p.pos + Vector3.new(math.cos(a) * lejos * k, 0.15 + 4 * alto * k * (1 - k), math.sin(a) * lejos * k)) * CFrame.Angles(math.sin(k * 7) * 0.8, a + k * 4, k * 3)
					q.Transparency = math.max(0, (k - 0.8) / 0.2)
				end, function() q:Destroy() end)
			end
		end,
	},
	habilidades = {
		{ nombre = "Escurrirse", texto = "Las rivales dejan de verte y corres más rápido 1.3 s: alcanzas a moverte 46 / 50 / 54 pasos. Donde estabas queda una bomba de humo y hojas. Tú y tus aliadas te ven transparente. Si muerdes o usas el pulgón te descubres.",
			espera = 10, mueve = true, escape = true, rango = 30,
			cuando = function(A, u) -- la bot se acerca sin que la vean, o se escapa si va perdiendo
				local d = if u.blanco then (A.pos(u.blanco) - A.pos(u)).Magnitude else 0
				return u.blanco ~= nil and (d > 16 or u.hum.Health < u.hum.MaxHealth * 0.4)
			end,
			usar = function(A, u, n)
				A.fxPropio(u, "humo", { pos = A.pies(u), s = A.escala(u) })
				A.sonido("alas", u, 1.6)
				A.estado(u, "invisible", OCULTA, 1, u)
				A.estado(u, "rapida", OCULTA, RECORRE[n] / OCULTA / u.f.velocidad - 1, u)
				local serie = u.serie
				task.spawn(function() -- al reaparecer, porque se acabó o porque mordió
					while A.viva(u) and u.serie == serie and A.tiene(u, "invisible") do task.wait(0.05) end
					if A.viva(u) and u.serie == serie then A.fxPropio(u, "humo", { pos = A.pies(u), s = A.escala(u), chica = true }) end
				end)
			end },
		{ nombre = "Pulgón lechero", texto = "Pone el pulgón que trae en la boca; para recogerlo acércate a él, y vuelve con su gota y sus mordidas. Mientras lo trae en la boca no puede morder. Cada 5 s junta una gota de miel (la rayita de arriba dice cuánto le falta), una sola a la vez, que cura 20 / 22 / 25 % de su vida completa a la aliada herida que pase a 15 pasos o menos. Con cada casta el pulgón es más grande. Las enemigas lo matan con 2 / 3 / 4 mordidas, y entonces tardas 30 s en traer otro. Si pasa 20 s en el suelo sin que lo ataquen, se cura una mordida cada 5 s. Cerca de una reina no se puede poner.",
			desde = 2, espera = MUDAR, cortada = 1, carga = 0.32, rango = 70,
			puede = function(A, u)
				local x = pulgon(A, u)
				if if x then cerca(A, u, x) else u.mem.lleva then return true end
				A.texto(u, if x then "Tu pulgón está lejos" else "Todavía no traes otro", MIEL)
				return false
			end,
			cuando = function(A, u) return pulgon(A, u) == nil end, -- las bots lo ponen al empezar la pelea y ahí lo dejan
			-- lo que va a hacer se decide al picar el botón: así la animación siempre es la que toca
			aviso = function(A, u)
				local x = pulgon(A, u)
				A.quitar(u, "invisible")
				u.mem.puesto, u.mem.recoge = x, x ~= nil
				A.pose(u, if u.mem.recoge then "recoger" else "posar")
			end,
			usar = function(A, u, n)
				local mem = u.mem
				local viejo = mem.puesto -- el que va a recoger
				if viejo and not A.viva(viejo) then return end -- se lo mataron mientras se agachaba: corre la espera larga
				if mem.recoge then
					if not cerca(A, u, viejo, 5) then return false end
					mem.mio, mem.guardado = nil, levantar(viejo)
					cargar(A, u, true)
					A.sonido("poner", u, 1.7)
					return
				end
				local lugar = A.frente(u, 4.2 * A.escala(u))
				if A.zonaReina(lugar) then
					A.texto(u, "Aquí no: es la sala de la reina", MIEL)
					return false
				end
				local g = mem.guardado or { gotas = 0, mordidas = 0, calma = 0 }
				mem.guardado = nil
				plantar(A, u, n, lugar, g)
				cargar(A, u, false)
				A.fx("polvo", { pos = lugar, n = 6, fuerza = 9 })
				A.sonido("poner", lugar, 1.4)
			end },
	},
}
