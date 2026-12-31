-- Cortadora de hojas: trae hojas en la espalda y las gasta en su sombrilla o en su jardín de hongo.
local OXIDO, CLARO, OSCURO, ESPINA, NEGRO = 0x8C4420, 0xA9592A, 0x66301A, 0x47200F, 0x1A0F0A
local VERDE, VERDE2, NERVIO = 0x4E9A34, 0x3F852B, 0xA9CF6B
local HOJAS = { Color3.fromRGB(78, 154, 52), Color3.fromRGB(63, 133, 43), Color3.fromRGB(150, 195, 90) }
local MAXIMO, NACE = 3, 1 -- hojas que caben en la espalda más grande, y con cuántas nace
local function tope(u) return math.clamp(u.forma - 1, 1, MAXIMO) end -- Soldado 1, Major 2, Supermajor 3
local RETONO = 9 -- segundos en salirle una hoja nueva
local CUESTA = { sombrilla = 1, jardin = 2 } -- hojas que gasta cada habilidad. La Soldado carga 1 y solo tiene la sombrilla
local RAYA = 0.8 -- segundos en llenarse cada una de las 3 rayitas
local DURA = 4.5 -- lo más que la aguanta arriba; si no la soltó, azota sola
local MULT = { [0] = 1, 1.5, 2.5, 4 } -- mordidas que pega con 0, 1, 2 o 3 rayitas. Con menos en la última no valía la pena esperar
local GRANDE = 1.3 -- cuánto crece la hoja en la boca al azotarla
local function alcance(s) return (7 + 3 * s) * 1.2 end -- studs que alcanza el hojazo, según su tamaño
local ENTRE = 4 -- segundos entre que acaba una sombrilla y puede alzar otra

-- hojas de la espalda. La que va alzando ya no se le ve atrás. La obrera no trae: no tiene en qué gastarlas
local function pintar(A, u)
	local m = u.mem
	local atras = if u.forma > 1 then m.hojas - (if m.cargando then CUESTA.sombrilla else 0) else 0
	for i = 1, MAXIMO do A.mostrar(u, "Lomo" .. i, i <= atras) end
end
local function ponerHojas(A, u, n)
	local m = u.mem
	local cabe = tope(u)
	if m.hojas == cabe and n < cabe then m.retono = os.clock() + RETONO end -- con la espalda llena no crece nada: cuenta desde que gasta
	m.hojas = math.clamp(n, 0, cabe)
	if u.forma > 1 then A.recurso(u, "Hojas", m.hojas, cabe, Color3.fromRGB(110, 190, 70)) else A.recurso(u, nil) end
	pintar(A, u)
end
local function guardarHoja(A, u)
	local m = u.mem
	m.cargando, m.hoja, m.hasta, m.enVez, m.bocaLlena = nil, nil, nil, nil, nil
	A.carga(u, nil)
	A.quitar(u, "hojaalta")
	A.mostrar(u, "Hoja", false)
	pintar(A, u)
end
local function aliadaHerida(A, u)
	for _, v in A.aliadas(u, A.pos(u), 15, true) do
		if v.hum.Health < v.hum.MaxHealth * 0.75 then return true end
	end
	return false
end

local CLARO_MIA, CLARO_ALIADA = 0.75, 0.55 -- qué tan transparentes ve las hojas de la espalda quien la controla, y sus compañeras de colonia (las aplica LabCliente)
local vistas = {} -- en cada cliente: bolitas del jardín por número
local vezBola = 0
local base = {
		-- tórax angosto y alto, con tres pares de espinas (el rasgo de Atta)
		{ "Torax", "caja", 0.72, 0.7, 1.7, 0, 1.8, 0, OXIDO },
		{ "Torax", "caja", 0.9, 0.66, 0.72, 0, 2.04, -0.5, CLARO },
		{ "Torax", "caja", 0.62, 0.4, 0.7, 0, 2.14, 0.12, OXIDO },
		{ "Torax", "caja", 0.66, 0.6, 0.6, 0, 1.92, 0.62, CLARO, rx = 14 },
		{ "Torax", "caja", 0.36, 0.36, 0.5, 0, 1.88, -1.05, OSCURO },
		{ "Torax", "linea", 0.34, 2.25, -0.55, 0.92, 3.25, -0.72, 0.17, ESPINA, esp = true },
		{ "Torax", "linea", 0.24, 2.25, 0.1, 0.5, 3.15, 0.12, 0.16, ESPINA, esp = true },
		{ "Torax", "linea", 0.24, 2.1, 0.75, 0.6, 3.0, 1.5, 0.17, ESPINA, esp = true },
		-- cintura de dos nudos
		{ "Torax", "caja", 0.36, 0.5, 0.3, 0, 1.76, 1.1, OXIDO },
		{ "Torax", "caja", 0.54, 0.5, 0.34, 0, 1.78, 1.48, CLARO },
		{ "Torax", "caja", 0.24, 0.24, 0.9, 0, 1.64, 1.3, OSCURO },
		-- cabeza en corazón: dos lóbulos altos atrás, hundida en medio
		{ "Cabeza", "caja", 1.24, 0.8, 0.84, 0, 1.85, -2.0, OXIDO },
		{ "Cabeza", "caja", 0.72, 0.96, 1.15, 0.45, 2.0, -1.62, CLARO, ry = 14, esp = true },
		{ "Cabeza", "caja", 0.52, 0.3, 0.62, 0.54, 2.5, -1.42, OXIDO, ry = 14, esp = true },
		{ "Cabeza", "linea", 0.62, 2.45, -1.2, 0.86, 3.05, -0.85, 0.14, ESPINA, esp = true },
		{ "Cabeza", "caja", 0.6, 0.72, 0.56, 0, 1.9, -1.46, CLARO }, -- entre los dos lóbulos de la nuca: deja la hendidura, pero más chica
		{ "Cabeza", "caja", 0.9, 0.52, 0.4, 0, 1.66, -2.48, OSCURO },
		{ "Cabeza", "caja", 0.12, 0.24, 0.24, 0.72, 1.92, -2.2, NEGRO, esp = true },
		-- mandíbulas de tijera, con dientes
		{ "MandibulaD", "linea", 0.36, 1.55, -2.4, 0.66, 1.5, -2.95, 0.26, OSCURO, esp = true },
		{ "MandibulaD", "linea", 0.66, 1.5, -2.95, 0.12, 1.48, -3.3, 0.2, ESPINA, esp = true },
		{ "MandibulaD", "caja", 0.12, 0.14, 0.2, 0.34, 1.49, -2.98, NEGRO, ry = 30, esp = true },
		{ "AntenaD", "linea", 0.28, 2.1, -2.35, 0.95, 2.8, -2.7, 0.12, OSCURO, esp = true },
		{ "AntenaD", "linea", 0.95, 2.8, -2.7, 1.15, 2.35, -3.6, 0.1, CLARO, esp = true },
		-- abdomen chico y redondo
		{ "Gaster", "caja", 0.9, 0.8, 0.4, 0, 1.76, 1.85, OXIDO },
		{ "Gaster", "caja", 1.3, 1.1, 0.9, 0, 1.8, 2.3, OSCURO },
		{ "Gaster", "caja", 0.96, 0.2, 0.8, 0, 2.38, 2.28, OXIDO },
		{ "Cola", "caja", 1.08, 0.92, 0.5, 0, 1.78, 2.92, OXIDO },
		{ "Cola", "caja", 0.6, 0.52, 0.34, 0, 1.74, 3.26, OSCURO },
		-- patas larguísimas
		-- patas de grande: muslo gordo, pantorrilla fuerte y pie ancho. Sin espinas: a yona no le gustaron
		{ "PataD1", "linea", 0.36, 1.7, -0.5, 1.5, 2.85, -1.25, 0.4, CLARO, esp = true },
		{ "PataD1", "linea", 1.5, 2.85, -1.25, 2.1, 0.72, -1.84, 0.24, OSCURO, esp = true },
		{ "PataD1", "linea", 2.1, 0.72, -1.84, 2.55, 0.1, -2.32, 0.17, ESPINA, esp = true },
		{ "PataD2", "linea", 0.36, 1.7, 0.05, 1.68, 2.9, 0.1, 0.4, CLARO, esp = true },
		{ "PataD2", "linea", 1.68, 2.9, 0.1, 2.42, 0.72, 0.16, 0.24, OSCURO, esp = true },
		{ "PataD2", "linea", 2.42, 0.72, 0.16, 2.94, 0.1, 0.22, 0.17, ESPINA, esp = true },
		{ "PataD3", "linea", 0.36, 1.7, 0.6, 1.56, 2.95, 1.5, 0.4, CLARO, esp = true },
		{ "PataD3", "linea", 1.56, 2.95, 1.5, 2.16, 0.72, 2.4, 0.24, OSCURO, esp = true },
		{ "PataD3", "linea", 2.16, 0.72, 2.4, 2.6, 0.1, 2.92, 0.17, ESPINA, esp = true },
		}
-- Un tallo entre cada par de espinas. Se abre suavemente al llegar a la pinza.
local abierta = 2.33
local sitios = { {0, 2.17, 0.74, 1.64, -5}, {0, 2.30, 0.1, 1.64, 0}, {0, 2.32, -0.55, 1.64, 5} }
local recorte = {
	{0.12, 0.78, 0.12, 0, 0.39, NERVIO},
	{0.98, 1.82, 0.14, 0, 1.46, VERDE},
	{1.56, 1.23, 0.105, 0, 1.46, VERDE2},
	{1.88, 0.65, 0.08, 0, 1.4, VERDE},
	{0.53, 0.27, 0.11, 0, 2.48, VERDE2},
	{0.083, 1.73, 0.17, 0, 1.39, NERVIO},
}
local function hoja(lista, grupo, x, y, z, k, giro, inclinacion)
	local a = math.rad(inclinacion)
	for _, d in recorte do
		local h = k * d[5]
		table.insert(lista, {grupo, "caja", d[1]*k, d[2]*k, d[3]*k, x, y + h*math.cos(a), z + h*math.sin(a), d[6], ry=giro, rx=inclinacion})
	end
end
for i, sitio in sitios do
	hoja(base, "Lomo"..i, sitio[1], sitio[2], sitio[3], sitio[4], sitio[5], 0)
end
hoja(base, "Hoja", 0, 1.51, -3.09, abierta, 0, 19)
local modelos = {}
for forma, tonos in {
	{0xAC662F,0xD08C48,0x73401E,0x492713},
	{0xAA5021,0xB85F33,0x743619,0x462115},
	{0xA5351D,0xCB5128,0x692718,0x3D1C12},
	{0x841D17,0xB83222,0x491716,0x2C1512},
} do
	local mapa = {[OXIDO]=tonos[1],[CLARO]=tonos[2],[OSCURO]=tonos[3],[ESPINA]=tonos[4]}
	local lista = {}
	for _, pieza in base do
		local p = table.clone(pieza)
		local i = if p[2]=="linea" then 10 else 9
		p[i] = mapa[p[i]] or p[i]
		if p[1]=="Torax" and p[2]=="linea" then
			local f = 0.45 + forma*0.1
			for j=3,5 do p[j+3] = p[j]+(p[j+3]-p[j])*f end
		end
		if p[1]:match("^Pata") then p[9] *= ({0.72,0.92,1.04,1.14})[forma] end
		if p[1]=="MandibulaD" and i==10 then p[9] *= 0.8+forma*0.085 end
		table.insert(lista,p)
	end
	modelos[forma]=lista
end

-- Compensa el crecimiento de la cabeza para mantener la misma hoja al sujetarla.
local escalaCabeza = {0.85,1.05,1.25,1.42}
local escalaHoja = {}
for i, k in escalaCabeza do escalaHoja[i] = 1/k end
return {
	nombre = "Cortadora de hojas", cientifico = "Atta cephalotes", rol = "Apoyo",
	lema = "Corta hojas, se cubre con ellas y cultiva la comida de todas.",
	real = "No se come las hojas: las corta, las carga sobre la cabeza y con ellas alimenta un hongo que cultiva bajo tierra. Ese hongo es la comida de la colonia. Las hermanas más chiquitas viajan montadas en la hoja y espantan a las moscas que atacan a la que carga.",
	stats = { vida = 1.1, dano = 1.02, velocidad = 1, alcance = 1.05 },
	crece = { Cabeza = escalaCabeza, Hoja = escalaHoja },
	padres = { Hoja = "Cabeza" },
	ocultos = { "Hoja" },
	claro = { grupo = "Lomo", mia = CLARO_MIA, aliada = CLARO_ALIADA },
	articulaciones = {
		Cabeza = { 0, 1.95, -1.05 }, Gaster = { 0, 1.75, 1.75 }, Cola = { 0, 1.75, 2.75 },
		MandibulaD = { 0.36, 1.55, -2.4 }, AntenaD = { 0.28, 2.1, -2.35 }, Hoja = { 0, 1.51, -3.09 },
	},
	modelo = modelos[2], modelosPorForma = modelos,
	pasiva = { nombre = "Hojas en la espalda", texto = "Desde Soldado nace con 1 hoja. Carga hasta 1 / 2 / 3 y todas se las ven. Le sale una nueva cada 9 s. La sombrilla gasta 1 y el huerto 2." },
	alNacer = function(A, u)
		u.mem.retono = os.clock() + RETONO
		ponerHojas(A, u, NACE)
	end,
	alPulso = function(A, u)
		local m = u.mem
		if m.cargando and os.clock() > (m.hasta or 0) then -- la interrumpieron al levantarla
			guardarHoja(A, u)
			A.pose(u, nil)
		end
		local rapido = u.jugador and u.jugador:GetAttribute("LabSinEsperas") -- solo para probar
		if m.hojas < tope(u) and (rapido or os.clock() >= m.retono) then
			m.retono = os.clock() + RETONO
			ponerHojas(A, u, m.hojas + 1)
			if u.forma > 1 and not m.cargando then A.fxPropio(u,"traslado",{a=u.modelo,i=m.hojas,brote=true}) end
		end
	end,
	poses = {
		sombrilla = { mantiene = true,
			{ 0 },
			{ 0.07, Cabeza = { 16, 0, 0 }, Cuerpo = { 0, 0.07, 0.08, 4, 0, 0 }, Mandibulas = 21, Antenas = { -10, 12, 0 } },
			{ 0.14, Cabeza = { 44, 0, 0 }, Cuerpo = { 0, 0.16, 0.22, 7, 0, 0 }, Mandibulas = 32, Antenas = { -27, 12, 0 } },
			{ 0.2, Cabeza = { 31, 0, 0 }, Cuerpo = { 0, 0.12, 0.15, 6, 0, 0 }, Mandibulas = 3, Antenas = { -32, 12, 0 } },
			{ 0.3, Cabeza = { 4, 0, 0 }, Cuerpo = { 0, 0.04, 0, 2, 0, 0 }, Mandibulas = 0, Antenas = { -30, 12, 0 } },
			-- con cada rayita la cabeza se va más para atrás, y llega al tope justo cuando se llena la tercera (0.3 de alzarla)
			{ 0.3 + RAYA, Cabeza = { 18, 0, 0 }, Cuerpo = { 0, 0.09, 0.07, 4, 0, 0 }, Mandibulas = 0, Antenas = { -30, 12, 0 } },
			{ 0.3 + RAYA * 2, Cabeza = { 33, 0, 0 }, Cuerpo = { 0, 0.14, 0.16, 7, 0, 0 }, Mandibulas = 0, Antenas = { -30, 12, 0 } },
			{ 0.3 + RAYA * 3, Cabeza = { 48, 0, 0 }, Cuerpo = { 0, 0.19, 0.26, 10, 0, 0 }, Mandibulas = 0, Antenas = { -30, 12, 0 } },
			{ 0.3 + DURA, Cabeza = { 48, 0, 0 }, Cuerpo = { 0, 0.19, 0.26, 10, 0, 0 }, Mandibulas = 0, Antenas = { -30, 12, 0 } },
		},
		hojazo = { entra = 0.06, -- sale de donde vaya la cabeza: también se puede azotar antes de tiempo
			{ 0, Cabeza = { 48, 0, 0 }, Cuerpo = { 0, 0.19, 0.26, 10, 0, 0 }, Mandibulas = 0, Antenas = { -30, 12, 0 } },
			{ 0.08, Cabeza = { 50, 0, 0 }, Cuerpo = { 0, 0.2, 0.28, 10, 0, 0 }, Mandibulas = 0, Antenas = { -34, 12, 0 } },
			{ 0.16, Cabeza = { 2, 0, 0 }, Cuerpo = { 0, 0.01, -0.12, -2, 0, 0 }, Hoja = { -28, 0, 0 }, Mandibulas = 0, Antenas = { -16, 12, 0 } },
			{ 0.22, Cabeza = { -23, 0, 0 }, Cuerpo = { 0, -0.12, -0.48, -6, 0, 0 }, Hoja = { -66, 0, 0 }, Mandibulas = 23, Antenas = { 8, 12, 0 } },
			{ 0.32, Cabeza = { -20, 0, 0 }, Cuerpo = { 0, -0.11, -0.42, -5, 0, 0 }, Hoja = { -66, 0, 0 }, Mandibulas = 26, Antenas = { 5, 12, 0 } },
			{ 0.54 },
		},
		sacudir = {
			{ 0, Cuerpo = { 0, 0, 0, 0, 0, 0 }, Cabeza = { 0, 0, 0 }, Gaster = { 0, 0, 0 }, Antenas = { 0, 0, 0 } },
			{ 0.1, Cuerpo = { 0, -0.1, 0, -4, 0, 5 }, Cabeza = { -6, 0, -3 }, Gaster = { -8, 5, 4 }, Antenas = { 6, 0, 0 } },
			{ 0.19, Cuerpo = { 0, 0.1, 0, 4, 0, -10 }, Cabeza = { 6, 0, 6 }, Gaster = { 8, -10, -8 }, Antenas = { -6, 0, 0 } },
			{ 0.31, Cuerpo = { 0, 0.04, 0, -2, 0, 10 }, Cabeza = { -3, 0, -6 }, Gaster = { -4, 10, 8 }, Antenas = { 3, 0, 0 } },
			{ 0.43, Cuerpo = { 0, 0.03, 0, 2, 0, -5 }, Cabeza = { 4, 0, 3 }, Gaster = { 4, -5, -4 }, Antenas = { -4, 0, 0 } },
			{ 0.55, Cuerpo = { 0, 0, 0, 0, 0, 2 }, Cabeza = { 0, 0, -1.2 }, Gaster = { 0, 2, 1.6 }, Antenas = { 0, 0, 0 } },
			{ 0.7, Cuerpo = { 0, -0.06, 0, -3, 0, 0 }, Cabeza = { -8, 0, 0 }, Gaster = { -6, 0, 0 }, Antenas = { 8, 0, 0 } },
			{ 0.94, Cuerpo = { 0, 0, 0, 0, 0, 0 }, Cabeza = { 0, 0, 0 }, Gaster = { 0, 0, 0 }, Antenas = { 0, 0, 0 } },
		},
	},
	fx = {
		-- Copia visual local: del pecíolo en el lomo a la pinza de la cabeza animada.
		traslado = function(C, p)
			if not p.a or not p.a.Parent then return end
			local torax, cabeza
			local suyas = if p.brote then C.claro(p.a) or 0 else 0
			local ocultas, piezas = {}, {}
			for _, parte in p.a:GetChildren() do
				local g = parte:GetAttribute("Grupo")
				if g == "Torax" and not torax then torax = parte end
				if g == "Cabeza" and not cabeza then cabeza = parte end
				if g == "Lomo"..p.i then table.insert(ocultas,parte) end
			end
			if not torax or not cabeza then return end
			local sitio = sitios[p.i]
			local s, k = torax.Size.X/0.72, cabeza.Size.X/1.24
			local dura = if p.brote then 0.46 elseif p.jardin then 0.7 else 0.3
			for i, d in recorte do
				piezas[i] = C.pieza({ Transparency=1, Color=Color3.fromHex(string.format("%06X",d[6])) }, dura+0.2)
			end
			local salida, destino
			local raiz = C.raiz(p.a)
			local ancla = if p.jardin and raiz then raiz.CFrame:PointToObjectSpace(p.pos) else nil
			local function cuadro(t)
				if not torax.Parent or not cabeza.Parent then return end
				local origen = torax.CFrame * CFrame.new(sitio[1]*s,(sitio[2]-1.8)*s,sitio[3]*s) * CFrame.Angles(0,math.rad(sitio[5]),0)
				local cf, escala = origen, sitio[4]*s
				if p.brote then
					escala *= 0.04+0.96*t*(2-t)
				elseif p.jardin then
					-- La primera se desprende al girar, la segunda al volver.
					local lado = if p.turno==0 then -1 else 1
					local inicio = 0.23 + 0.18*p.turno
					local f = math.clamp((t-inicio)/(0.91-inicio+0.09*p.turno),0,1)
					if f > 0 then
						salida = salida or origen
						local piso = if ancla and raiz.Parent then raiz.CFrame:PointToWorldSpace(ancla) else p.pos
						local derecha = torax.CFrame.RightVector
						local frente = torax.CFrame.LookVector
						local punto = piso + derecha*lado*0.62*s - frente*0.72*s
						local fin = CFrame.lookAt(punto,punto+Vector3.new(frente.X,0,frente.Z)) * CFrame.new(0,(0.12+0.07*p.turno)*s,0)
						fin *= CFrame.Angles(0,math.rad(-lado*12),0)*CFrame.Angles(-math.pi/2,0,0)
						if f == 1 then destino = destino or fin end
						local arco = math.sin(f*math.pi)
						cf = salida:Lerp(destino or fin,f) + (Vector3.yAxis*1.9 + derecha*lado*1.18)*arco*s
						cf *= CFrame.Angles(0,0,math.rad(lado*24*arco))
					end
				else
					local despliegue = math.clamp((t-0.32)/0.68,0,1)
					escala += (abierta*s-escala)*despliegue^2*(3-2*despliegue)
					local b = math.clamp(t/0.74,0,1)
					b = b*b*(3-2*b)
					local fin = cabeza.CFrame * CFrame.new(0,-0.34*k,-1.09*k) * CFrame.Angles(math.rad(19),0,0)
					cf = origen:Lerp(fin,b) + torax.CFrame.UpVector*(math.sin(math.pi*b)*(1-b)*1.02*s)
				end
				for i,d in recorte do
					local q = piezas[i]
					q.Size = Vector3.new(d[1],d[2],d[3])*escala
					q.CFrame = cf*CFrame.new(0,d[5]*escala,0)
					q.Transparency = suyas
				end
			end
			cuadro(0)
			for _, parte in ocultas do parte.LocalTransparencyModifier=1 end
			C.cuadros(dura,cuadro,function()
				for _, parte in ocultas do if parte.Parent then parte.LocalTransparencyModifier=0 end end
				for _, q in piezas do
					if p.jardin then C.tween(q,0.18,{Transparency=1}) else q:Destroy() end
				end
			end)
		end,
		-- al azotar, la hoja crece en la boca: una copia más grande encima de la de verdad, que se esconde mientras
		crece = function(C, p)
			local suyas, copias = {}, {}
			for _, parte in if p.a then p.a:GetChildren() else {} do
				if parte:GetAttribute("Grupo") == "Hoja" then table.insert(suyas, parte) end
			end
			if #suyas ~= #recorte then return end
			for i, parte in suyas do
				copias[i] = C.pieza({ Size = parte.Size, CFrame = parte.CFrame, Color = parte.Color }, 0.6)
				parte.LocalTransparencyModifier = 1
			end
			C.cuadros(0.24, function(t)
				local f = 1 + (GRANDE - 1) * math.min(1, t * 1.4)
				for i, parte in suyas do
					if not parte.Parent then continue end
					copias[i].Size = parte.Size * f
					copias[i].CFrame = parte.CFrame * CFrame.new(0, recorte[i][5] * abierta * p.s * (f - 1), 0) -- crece desde el tallo
				end
			end, function()
				for i, parte in suyas do
					if parte.Parent then parte.LocalTransparencyModifier = 0 end
					copias[i]:Destroy()
				end
			end)
		end,
		-- la hoja aplasta el piso y se queda un momento encima
		aplasta = function(C, p)
			local cf, s = p.cf, p.s
			for _, h in recorte do
				local q = C.pieza({ Size = Vector3.new(h[1],h[3],h[2])*abierta*s,
					Color = Color3.fromHex(string.format("%06X",h[6])),
					CFrame = cf * CFrame.new(0,0.12*s,(1.31-h[5])*abierta*s) },1.5)
				C.tween(q, 1.4, { Transparency = 1 }, "Quint", "In")
			end
			C.efectos.estallido({ pos = cf.Position + Vector3.new(0, 1, 0), color = HOJAS, n = 14, fuerza = 20, tam = 0.5 * s })
			C.efectos.cono({ pos = p.desde + Vector3.new(0, 0.5, 0), dir = cf.LookVector, largo = p.largo, grados = 95, color = HOJAS, n = 18, tam = 0.4 * s }) -- pedacitos hasta donde pega
			C.efectos.polvo({ pos = cf.Position, n = 10, fuerza = 18 })
			C.temblar(0.7, cf.Position)
		end,
		-- el hongo: una esponja crema de cubitos que brota capa por capa
		jardin = function(C, p)
			local tonos = { Color3.fromRGB(216, 209, 190), Color3.fromRGB(190, 182, 158), Color3.fromRGB(240, 236, 218), Color3.fromRGB(168, 164, 138) }
			local bando = C.bando(p.colonia) -- verde si es de tu equipo, rojo si es de las rivales
			for i, x in tonos do tonos[i] = x:Lerp(bando, 0.3) end
			for i = 1, 34 do
				local a, k = i * 2.4, math.sqrt(i / 34)
				local alto = (1 - k * k) * p.radio * 0.34 + 0.5 + (i%3-1)*0.16
				local t = p.radio * C.azar:NextNumber(0.13, 0.21)
				local pos = p.pos + Vector3.new(math.cos(a) * k * p.radio * 0.42, alto / 2, math.sin(a) * k * p.radio * 0.42)
				local q = C.pieza({ Size = Vector3.one * 0.1, Color = if i % 5 == 0 then bando else tonos[i % 4 + 1], CFrame = CFrame.new(pos.X, p.pos.Y, pos.Z) * CFrame.Angles(0, a, 0) }, p.dura + 0.6)
				task.delay(k * 0.34, function() C.tween(q, 0.45, { Size = Vector3.new(t, alto, t), CFrame = CFrame.new(pos) * CFrame.Angles(0, a, 0) }, "Back") end)
				task.delay(p.dura, function() C.tween(q, 0.5, { Size = Vector3.one * 0.1, Position = Vector3.new(pos.X, p.pos.Y, pos.Z) }) end)
			end
			-- Micelio bajo entre el cultivo y el límite. El anillo usa el radio real de la zona.
			for i = 1, 21 do
				local a = i*2.4
				local k = 0.48 + (i*7%13)*0.034
				local centro = p.pos + Vector3.new(math.cos(a),0,math.sin(a))*k*p.radio
				local ancho = 0.30 + (i%4)*0.10
				local q = C.pieza({ Size=Vector3.one*0.06, Color=bando:Lerp(tonos[i%4+1],0.3),
					Position=centro+Vector3.yAxis*0.10 },p.dura+0.4)
				task.delay(0.12+k*0.33,function()
					C.tween(q,0.25,{Size=Vector3.new(ancho,0.22,ancho)})
				end)
				task.delay(p.dura,function() C.tween(q,0.3,{Transparency=1}) end)
			end
		end,
		-- bolita de comida (los racimos blancos que el hongo hace para ellas)
		brota = function(C, p)
			local lista = {}
			for i = 1, 4 do
				local d = if i == 4 then Vector3.new(0, 0.95, 0) else Vector3.new(math.cos(i * 2.1) * 0.4, 0.45, math.sin(i * 2.1) * 0.4)
				local q = C.pieza({ Size = Vector3.one * 0.05, Position = p.pos + d, Color = if i == 4 then Color3.fromRGB(255, 252, 240) else Color3.fromRGB(240, 234, 205) }, p.dura)
				C.tween(q, 0.35, { Size = Vector3.one * 0.62 }, "Back")
				table.insert(lista, q)
			end
			vistas[p.id] = lista
			task.delay(p.dura, function() vistas[p.id] = nil end)
		end,
		-- alguien se la come (vuela a su boca) o una enemiga la aplasta
		quita = function(C, p)
			local lista = vistas[p.id]
			vistas[p.id] = nil
			if p.pisada and lista then -- la aplastó una enemiga: que no parezca que se la comió
				C.efectos.estallido({ pos = p.pisada + Vector3.new(0, 0.4, 0), color = { Color3.fromRGB(240, 234, 205), Color3.fromRGB(120, 104, 78) }, n = 9, tam = 0.4, fuerza = 15, dura = 0.45 })
				C.sonido("romper", p.pisada, 1.6)
				for _, q in lista do
					q.Color = Color3.fromRGB(120, 104, 78)
					C.tween(q, 0.12, { Size = Vector3.new(1.5, 0.08, 1.5), Position = Vector3.new(q.Position.X, p.pisada.Y + 0.1, q.Position.Z) })
					C.tween(q, 1.4, { Transparency = 1 }, "Quint", "In")
					game.Debris:AddItem(q, 1.5)
				end
				return
			end
			for i, q in lista or {} do
				local de = q.Position
				C.cuadros(if p.a then 0.3 + i * 0.03 else 0.2, function(k)
					local r = C.raiz(p.a)
					if r then
						q.Position = de:Lerp(r.Position, k) + Vector3.new(0, math.sin(k * math.pi) * 2.5, 0)
					else
						q.Size = Vector3.new(0.62 + k * 0.7, 0.62 * (1 - k * 0.85), 0.62 + k * 0.7)
					end
				end, function() q:Destroy() end)
			end
		end,

	},
	habilidades = {
		{ nombre = "Sombrilla", texto = "Gasta 1 hoja de su espalda y la alza. Se le van llenando 3 rayitas, una cada 0.8 s. Pícale otra vez (o muerde) y la azota contra todas las de enfrente: pega como 1.5 / 2.5 / 4 mordidas según las rayitas, y quedan lentas y sin habilidades un momento. Si no la sueltas, azota sola a los 4.5 s.",
			gasta = CUESTA.sombrilla, espera = DURA + 1, cortada = ENTRE, carga = 0.3, repite = { estado = "hojaalta", texto = "AZOTAR" }, pose = "sombrilla", rango = 11, -- la espera de verdad (ENTRE) empieza cuando termina
			puede = function(_, u) return u.mem.hojas >= CUESTA.sombrilla and not u.mem.hoja end,
			-- la bot con alguna herida cerca las alterna; si no, nunca juntaría 2 hojas para el jardín
			cuando = function(A, u) return not u.mem.hoja and (u.forma < 3 or u.mem.ultima ~= "sombrilla" or not aliadaHerida(A, u)) end, -- con la hoja arriba no vuelve a picar: la azotaría antes de tiempo
			aviso = function(A, u)
				u.mem.cargando, u.mem.hasta, u.mem.soltar = true, os.clock() + 0.8, nil
				A.fxPropio(u, "traslado", { a=u.modelo, i=u.mem.hojas })
				pintar(A, u)
				A.sonido("morder", u, 1.5)
			end,
			usar = function(A, u, n)
				local m = u.mem
				A.mostrar(u, "Hoja", true)
				m.cargando, m.ultima = nil, "sombrilla"
				ponerHojas(A, u, m.hojas - CUESTA.sombrilla)
				m.hoja, m.tragar, m.soltar = true, nil, nil
				A.estado(u, "hojaalta", DURA + 0.2, 1, u)
				A.carga(u, RAYA * 3, 3, HOJAS[1], "¡AZOTA!")
				-- con la hoja en la boca no muerde: la persona azota al morder; la bot espera a llenar las tres
				if u.jugador then m.enVez = function() m.soltar = true end else m.bocaLlena = true end
				local rayas, largo = 0, alcance(A.escala(u))
				A.durante(u, DURA, 0.05, function(t)
					local lleva = math.min(3, math.floor(t / RAYA))
					if lleva > rayas then
						rayas = lleva
						A.fx("aura", { modelo = u.modelo, color = HOJAS[3], n = 4 * lleva, dura = 0.4, tam = 0.5 + 0.2 * lleva })
						A.sonido("poner", u, 1 + 0.25 * lleva)
					end
					A.estado(u, "lenta", 0.3, 0.2, u)
					return m.soltar or u.repetida or m.tragar or (not u.jugador and rayas == 3 and #A.enCono(u, largo - 1, 80) > 0)
				end)
				if u.mem ~= m or not A.viva(u) then return end
				m.hoja, m.enVez, m.bocaLlena = nil, nil, nil
				A.carga(u, nil)
				A.quitar(u, "hojaalta")
				if m.tragar or A.presa(u) then
					guardarHoja(A, u)
					if not m.tragar then A.pose(u, nil) end
					return ENTRE
				end
				A.pose(u, "hojazo")
				A.ocupar(u, 0.45)
				if not u.jugador then -- la bot se queda viendo a su blanco mientras baja la hoja: si no, se abría a buscarle la espalda y azotaba al aire
					u.movidaHasta = os.clock() + 0.3
					u.hum:MoveTo(A.pos(u))
					if u.blanco and A.viva(u.blanco) then A.mirar(u, A.pos(u.blanco)) end
				end
				A.fxPropio(u, "crece", { a = u.modelo, s = A.escala(u) })
				local sigue = A.esperar(u, 0.22)
				if u.mem ~= m or not A.viva(u) then return end
				guardarHoja(A, u)
				if not sigue then return ENTRE end
				local s = A.escala(u)
				local pos = A.frente(u, largo - 1.31 * abierta * s * GRANDE) -- la punta de la hoja cae donde termina el golpe
				A.fxPropio(u, "aplasta", { cf = CFrame.lookAt(pos, pos + A.mira(u)), s = s * GRANDE, desde = A.pos(u), largo = largo })
				A.sonido("caida", u, 0.9)
				for _, v in A.enCono(u, largo, 95) do
					A.danar(u, v, u.f.dano * MULT[rayas], "HOJAZO")
					A.estado(v, "lenta", 2, 0.4, u)
					A.estado(v, "silenciada", 1.2, true, u)
				end
				return ENTRE
			end },
		{ nombre = "Huerto de hongo", texto = "Gasta 2 hojas de su espalda y siembra un hongo 14 s. Da bolitas de comida: adentro, cada aliada herida come una y se cura 11 / 14. Las enemigas se atoran, no se curan y las aplastan al pisarlas. Si te quedas adentro, salen más. Si traes la sombrilla alzada, la sueltas.",
			gasta = CUESTA.jardin, espera = 1, carga = 0.7, pose = "sacudir", rango = 22, -- lo que la frena son las hojas
			puede = function(_, u) return u.mem.hojas >= CUESTA.jardin end,
			cuando = aliadaHerida, apoyo = aliadaHerida,
			aviso = function(A, u, n)
				A.sonido("poner", u, 1.6)
				A.fx("aviso", { pos = A.frente(u, 3 * A.escala(u)), radio = ({ 0, 9, 11 })[n], dura = 0.7, color = Color3.fromRGB(150, 205, 110) })
				for i=0,CUESTA.jardin-1 do A.fxPropio(u,"traslado",{a=u.modelo,i=u.mem.hojas-i,jardin=true,turno=i, pos=A.frente(u,3*A.escala(u))}) end
			end,
			usar = function(A, u, n)
				local m, radio, dura = u.mem, ({ 0, 9, 11 })[n], 14
				m.tragar, m.ultima = m.hoja ~= nil, "jardin"
				ponerHojas(A, u, m.hojas - CUESTA.jardin)
				local pos, t0 = A.frente(u, 3 * A.escala(u)), os.clock()
				local bolas, turno, comio = {}, 0, {}
				local function brotar()
					if #bolas >= 14 then return end
					vezBola += 1
					local a, d = A.azar:NextNumber(0, 6.28), radio * A.azar:NextNumber(0.5, 0.85)
					local b = { id = vezBola, pos = A.suelo(pos + Vector3.new(math.cos(a) * d, 0, math.sin(a) * d)) }
					table.insert(bolas, b)
					A.fxPropio(u, "brota", { id = b.id, pos = b.pos, dura = math.max(0.5, dura - (os.clock() - t0)) })
				end
				A.fxPropio(u, "jardin", { pos = pos, radio = radio, dura = dura, colonia = u.colonia })

				A.sonido("cavar", u, 0.8)
				for _ = 1, ({ 0, 5, 7 })[n] do brotar() end
				A.charco(u, { pos = pos, radio = radio, dura = dura, cada = 0.5, bando = true, tipo = "anillo", alfa = 0.1,
					enemiga = function(v)
						A.estado(v, "lenta", 0.7, 0.3, u)
						for i, b in bolas do
							if A.plano(b.pos - A.pos(v)).Magnitude < A.radio(v) + 1.2 then
								table.remove(bolas, i)
								A.fxPropio(u, "quita", { id = b.id, pisada = b.pos })
								break
							end
						end
					end,
					aliada = function(v)
						if v == u then
							turno += 1
							if turno % 4 == 0 then brotar() end -- cuidado por ella, el hongo sigue dando
						end
						if v.hum.Health > v.hum.MaxHealth * 0.97 or os.clock() - (comio[v] or 0) < 0.4 then return end
						local cual, menor
						for i, b in bolas do
							local d = (b.pos - A.pos(v)).Magnitude
							if not menor or d < menor then cual, menor = i, d end
						end
						if not cual then return end
						comio[v] = os.clock()
						local b = table.remove(bolas, cual)
						A.fxPropio(u, "quita", { id = b.id, a = v.modelo })
						A.curar(u, v, ({ 0, 11, 14 })[n], "HONGO")
					end })
			end },
	},
}
