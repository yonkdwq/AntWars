-- Mielera mexicana: su barriga es la despensa. Escupe gotas de miel: curan a las aliadas y embarran a las rivales.
local PALIDO, CLARO, CAFE, OSCURO, NEGRO = 0xBE7838, 0xE2A85C, 0x854222, 0x45251B, 0x120C08
local MIEL, MIEL2, PLACA = 0xC79A2B, 0xF0D26A, 0x59301D
local AMBAR = Color3.fromRGB(230, 190, 70)
local DORADO, DORADO2 = Color3.fromHex(string.format("%06X", MIEL)), Color3.fromHex(string.format("%06X", MIEL2)) -- igual que Vestidor, para reconocer la miel
-- por forma: Obrera (sin habilidad), Soldado, Major, Supermajor
local GUARDA = { 0, 1, 2, 3 } -- gotas que caben en la barriga
local CURA = { 0, 30, 36, 42 } -- vida que le da una parte entera de la barra a cada aliada que se quede en el círculo
local ELLA = 0.5 -- parte de eso que se cura ella: completo ganaba casi todos sus duelos
local RELLENA = 9 -- segundos en llenarse una parte de la barra (una gota)
local RADIO, GOTA = 14, 4 -- el círculo: studs, y segundos abierto que dura una parte de la barra (cura una vez por segundo)
local PARA = 2 -- alcanza completa para tantas aliadas; si hay más heridas adentro, se reparte
local MINIMO = 0.25 -- lo menos que debe haber en la barra para abrirla (1 s)

-- Cada placa conserva su largo. El tejido entre placas se distiende.
local tweens = game:GetService("TweenService")
local cambio = TweenInfo.new(0.19, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local function volumen(forma, gotas)
	local f = if forma == 1 then 0 else math.clamp(gotas / GUARDA[forma], 0, 1)
	local k = ({0, 0.92, 1.18, 1.47})[forma] * f
	return 1 + k, 1 + 0.64*k, 0.19*k
end

local function ajustar(u, nivel)
	local m = u.mem
	if m.nivel == nivel then return end
	local inicio = m.nivel == nil
	m.nivel = nivel
	if not m.bandas then
		m.bandas = {}
		for _, p in u.modelo:GetChildren() do
			if p:GetAttribute("Grupo") ~= "Reserva" then continue end
			local w = p:FindFirstChildOfClass("Weld")
			if w then
				local miel = p.Color == DORADO or p.Color == DORADO2
				table.insert(m.bandas, {p=p, w=w, pos=w.C0.Position, tam=p.Size, color=p.Color, miel=miel})
			end
		end
	end
	local ancho, largo, subida = volumen(u.forma, nivel)
	local s = u.modelo:GetAttribute("Talla") or 1
	local function mover(obj, props)
		if inicio then
			for k, v in props do obj[k] = v end
		else
			tweens:Create(obj, cambio, props):Play()
		end
	end
	for _, b in m.bandas do
		local pos = b.pos * Vector3.new(ancho, ancho, largo) + Vector3.new(0, subida*s, 0)
		local tam = b.tam * Vector3.new(ancho, ancho, if b.miel then largo else 1)
		local tono = if b.miel and nivel == 0 then Color3.fromHex("744026") else b.color
		mover(b.w, {C0=CFrame.new(pos)})
		mover(b.p, {Size=tam, Color=tono})
	end
end

local function ponerMiel(A, u, n)
	local m, tope = u.mem, GUARDA[u.forma]
	if n - math.floor(n) > 0.999 then n = math.ceil(n) end
	m.miel = math.clamp(n, 0, tope)
	if u.forma > 1 then A.recurso(u, "Miel", math.floor(m.miel * 20) / 20, tope, AMBAR, tope) end -- barra partida: una parte por gota
	ajustar(u, math.ceil(m.miel - 0.05)) -- la barriga se vacía por etapas, una por parte
end
-- ella o una aliada que valga la pena curar, dentro del círculo
local function herida(A, u, abierta) -- abierta: ya está curando, no importa cuánta miel quede
	if not abierta and u.mem.miel < 1 then return false end
	for _, v in A.aliadas(u, A.pos(u), RADIO, true) do
		if not v.fija and not v.cria and v.hum.Health < v.hum.MaxHealth * 0.75 then return true end
	end
	return false
end

local molde = {
	-- cuerpo delgado, claro
	{ "Torax", "caja", 0.7, 0.62, 1.6, 0, 1.7, 0, PALIDO },
	{ "Torax", "caja", 0.8, 0.62, 0.74, 0, 1.92, -0.5, CLARO, rx = -6 },
	{ "Torax", "caja", 0.54, 0.34, 0.6, 0, 1.98, 0.12, PALIDO },
	{ "Torax", "caja", 0.62, 0.66, 0.6, 0, 1.88, 0.6, CLARO, rx = 16 },
	{ "Torax", "caja", 0.32, 0.32, 0.5, 0, 1.72, -1.05, CAFE },
	{ "Torax", "caja", 0.4, 0.7, 0.2, 0, 1.82, 1.08, CLARO },
	{ "Torax", "caja", 0.24, 0.24, 0.5, 0, 1.56, 1.2, CAFE },
	-- cabeza ovalada, ojos grandes y negros (es nocturna)
	{ "Torax", "caja", 0.36, 0.10, 0.34, 0, 2.237, -0.46, 0xEBD090, rx = -6 },
	{ "Cabeza", "caja", 0.98, 0.78, 1.1, 0, 1.78, -1.72, CLARO },
	{ "Cabeza", "caja", 0.76, 0.92, 0.8, 0, 1.82, -1.6, PALIDO },
	{ "Cabeza", "caja", 0.7, 0.44, 0.3, 0, 1.62, -2.34, CAFE },
	{ "Cabeza", "caja", 0.2, 0.36, 0.42, 0.46, 1.96, -1.8, NEGRO, esp = true },
	{ "Cabeza", "caja", 0.06, 0.1, 0.12, 0.57, 2.05, -1.88, 0xF4EBDD, esp = true },
	{ "MandibulaD", "linea", 0.24, 1.55, -2.2, 0.4, 1.5, -2.66, 0.18, CAFE, esp = true },
	{ "MandibulaD", "linea", 0.4, 1.5, -2.66, 0.1, 1.48, -2.88, 0.14, OSCURO, esp = true },
	{ "AntenaD", "linea", 0.24, 2.0, -2.05, 0.85, 2.85, -2.45, 0.11, PALIDO, esp = true },
	{ "AntenaD", "linea", 0.85, 2.85, -2.45, 1.05, 2.45, -3.45, 0.1, CAFE, esp = true },
	-- El pecíolo y la primera pieza quedan fijos. La reserva crece hacia atrás.
	{ "Gaster", "caja", 0.55, 0.51, 0.4, 0, 1.7, 1.51, OSCURO },
	{ "Reserva", "caja", 0.46, 0.42, 0.27, 0, 1.75, 1.54, PLACA },
	{ "Reserva", "caja", 0.54, 0.52, 0.28, 0, 1.75, 1.71, MIEL },
	{ "Reserva", "caja", 0.8, 0.76, 0.29, 0, 1.75, 1.97, MIEL },
	{ "Reserva", "caja", 1.01, 0.98, 0.77, 0, 1.75, 2.35, MIEL },
	{ "Reserva", "caja", 0.81, 1.12, 0.53, 0, 1.75, 2.35, MIEL2 },
	{ "Reserva", "caja", 1.14, 0.72, 0.51, 0, 1.75, 2.33, MIEL2 },
	{ "Reserva", "caja", 1.19, 0.4, 0.32, 0, 1.81, 2.3, MIEL2 },
	{ "Reserva", "caja", 0.78, 0.75, 0.29, 0, 1.75, 2.84, MIEL },
	{ "Reserva", "caja", 0.51, 0.48, 0.24, 0, 1.75, 3.07, MIEL },
	{ "Reserva", "caja", 0.69, 0.15, 0.25, 0, 2.1, 1.89, CAFE },
	{ "Reserva", "caja", 0.78, 0.13, 0.31, 0, 2.29, 2.17, PLACA },
	{ "Reserva", "caja", 0.76, 0.14, 0.31, 0, 2.28, 2.5, PLACA },
	{ "Reserva", "caja", 0.67, 0.17, 0.27, 0, 2.08, 2.84, PLACA },
	{ "Reserva", "caja", 0.35, 0.35, 0.21, 0, 1.78, 3.18, OSCURO },
	-- patas larguísimas y delgadas: rodilla muy alta, pantorrilla casi parada y un pie largo que se abre hasta el piso
	{ "PataD1", "linea", 0.34, 1.6, -0.5, 1.4, 3.0, -1.35, 0.19, CLARO, esp = true },
	{ "PataD1", "linea", 1.4, 3.0, -1.35, 1.98, 0.95, -1.95, 0.12, PALIDO, esp = true },
	{ "PataD1", "linea", 1.98, 0.95, -1.95, 2.5, 0.08, -2.6, 0.085, CAFE, esp = true },
	{ "PataD2", "linea", 0.34, 1.6, 0.05, 1.62, 3.1, 0.05, 0.19, CLARO, esp = true },
	{ "PataD2", "linea", 1.62, 3.1, 0.05, 2.32, 0.95, 0.08, 0.12, PALIDO, esp = true },
	{ "PataD2", "linea", 2.32, 0.95, 0.08, 2.98, 0.08, 0.12, 0.085, CAFE, esp = true },
	{ "PataD3", "linea", 0.34, 1.6, 0.6, 1.5, 3.15, 1.4, 0.19, CLARO, esp = true },
	{ "PataD3", "linea", 1.5, 3.15, 1.4, 2.2, 0.95, 2.3, 0.12, PALIDO, esp = true },
	{ "PataD3", "linea", 2.2, 0.95, 2.3, 2.8, 0.08, 3.1, 0.085, CAFE, esp = true },
	{ "Bolita", "caja", 0.5, 0.365, 0.5, 0, 1.36, -2.81, MIEL },
	{ "Bolita", "caja", 0.39, 0.506, 0.39, 0, 1.37, -2.81, MIEL2 },
	{ "Bolita", "caja", 0.288, 0.154, 0.288, 0, 1.15, -2.81, 0x94701C },
	{ "Bolita", "caja", 0.518, 0.096, 0.134, 0, 1.48, -2.81, 0xFFE99F },
}

local modelos = {}
for i = 1, 4 do
	local lista = {}
	-- El abdomen mantiene el molde original en todos los estados de carga.
	local grosor = ({0.90,1,1.06,1.12})[i]
	for _, pieza in molde do
		local p = table.clone(pieza)
		local g = p[1]
		if g:match("^Pata") or g=="MandibulaD" then
			p[9] *= grosor
		end
		table.insert(lista, p)
	end
	modelos[i] = lista
end

return {
	nombre = "Hormiga mielera", cientifico = "Myrmecocystus mexicanus", rol = "Apoyo",
	lema = "Tiene miel para todas. Quédate cerca.",
	real = "Vive en zonas secas de México y Estados Unidos. Algunas obreras, las repletas, cuelgan del techo del nido con el abdomen hinchado de líquido dulce y lo devuelven boca a boca cuando falta comida. En México se comen desde hace siglos.",
	stats = { vida = 1.04, dano = 0.84, velocidad = 1.05, espera = 0.95, escala = 0.95 },
	crece = { Cabeza = { 0.95, 1, 1.05, 1.08 } },
	padres = { Reserva = "Gaster", Bolita = "Cabeza" },
	ocultos = { "Bolita" },
	articulaciones = {
		Cabeza = { 0, 1.75, -1.1 }, Gaster = { 0, 1.75, 1.4 }, Cola = { 0, 1.8, 2.7 },
		MandibulaD = { 0.24, 1.55, -2.2 }, AntenaD = { 0.24, 2.0, -2.05 },
		Reserva = { 0, 1.75, 1.44 },
	},
	modelo = modelos[2],
	modelosPorForma = modelos,
	alNacer = function(A, u)
		u.mem.antes = os.clock()
		ponerMiel(A, u, GUARDA[u.forma])
	end,
	alPulso = function(A, u)
		local m = u.mem
		local ahora = os.clock()
		local paso = ahora - (m.antes or ahora)
		m.antes = ahora
		if m.abierta then return end -- abierta no se rellena
		if m.miel < GUARDA[u.forma] then ponerMiel(A, u, m.miel + paso / RELLENA) end
	end,
	poses = {
		buche = { { 0 }, { 0.14, Cuerpo = { 0, 0.1, 0.3, 8, 0, 0 }, Gaster = { -18, 0, 0 }, Cabeza = { 16, 0, 0 } }, { 0.26, Cuerpo = { 0, 0, -0.3, -6, 0, 0 }, Gaster = { 14, 0, 0 }, Cabeza = { 8, 0, 0 }, Mandibulas = 30 }, { 0.5 } },
	},
	habilidades = {
		{ nombre = "Gota dorada", texto = "Abre un círculo (14 pasos) que la sigue mientras quede miel; pícale otra vez para cerrarlo y guardar el resto. Cura 7.5 / 9 / 10.5 por segundo a cada aliada herida que esté adentro; si hay más de 2, se reparte. Ella se cura la mitad. Barra llena: 4 / 8 / 12 s. Cerrada se rellena sola, 9 s por cada 4 s de miel.",
			espera = 1, carga = 0.3, pose = "buche", rango = 14, repite = { estado = "mielando", texto = "CERRAR" },
			puede = function(A, u)
				if u.mem.miel >= MINIMO then return true end
				A.texto(u, "SIN MIEL", AMBAR)
				return false
			end,
			cuando = herida, apoyo = herida, -- la bot no la abre si nadie la necesita
			usar = function(A, u)
				local m, porSegundo, dio, junto, antes = u.mem, CURA[u.forma] / GOTA, 0, 0, 0
				if m.miel < MINIMO then return false end
				local function cura(segs)
					local heridas, crias = {}, {}
					for _, v in A.aliadas(u, A.pos(u), RADIO, true) do
						if v == u or v.fija or v.hum.Health >= v.hum.MaxHealth then continue end
						table.insert(if v.cria then crias else heridas, v)
					end
					local cada = porSegundo * segs * math.min(1, PARA / math.max(1, #heridas))
					for _, v in heridas do
						dio += A.curar(u, v, cada, "MIEL")
						A.fx("aura", { modelo = v.modelo, color = AMBAR, n = 5, dura = 0.5 })
					end
					for _, v in crias do dio += A.curar(u, v, cada, "MIEL") end -- las crías no le quitan su parte a nadie
					if u.hum.Health < u.hum.MaxHealth then dio += A.curar(u, u, porSegundo * segs * ELLA, "MIEL") end
				end
				m.abierta = true
				A.estado(u, "mielando", 0.6, 1, u)
				A.sonido("poner", u, 1.4)
				local circulo = A.charco(u, { pos = A.pies(u), sigue = u, radio = RADIO, dura = m.miel * GOTA + 0.5, color = AMBAR, tipo = "anillo", alfa = 0.1 })
				A.durante(u, 30, 0.25, function(t)
					local segs = math.min(t - antes, m.miel * GOTA)
					antes = t
					ponerMiel(A, u, m.miel - segs / GOTA)
					junto += segs
					if junto >= 0.999 then cura(junto) junto = 0 end
					A.estado(u, "mielando", 0.6, 1, u)
					-- la bot la cierra en cuanto ya nadie la necesita
					return u.repetida or m.miel <= 0.001 or (u.tipo == "bot" and junto == 0 and not herida(A, u, true))
				end)
				circulo.fin()
				if u.mem ~= m then return end -- creció o reapareció: ese cuerpo ya no está
				if junto > 0.05 and A.viva(u) then cura(junto) end -- lo que ya gastó desde la última curación
				m.abierta = nil
				A.quitar(u, "mielando")
				if dio >= 1 then A.textoSolo(u, "Curaste +" .. math.floor(dio + 0.5), Color3.fromRGB(120, 255, 130)) end -- lo que de verdad les entró
				return 1
			end },
	},
}
