-- Una habilidad: un piquete por recarga. Si repites sobre la misma enemiga, cada uno duele más.
local DANO = { { 22, 30, 40 }, { 30, 42, 54 }, { 42, 58, 72 } } -- [piquete de la cadena][Soldado, Major, Supermajor]
local ESPERA, VENTANA = 4, 6 -- segundos entre piquetes, y los que tienes para seguir la cadena
local ARDOR, ARDE = 3, 2 -- vida por segundo y cuántos segundos
local FILO = { 1, 1.16, 1.34 } -- tono de la espada en cada piquete: más aguda mientras más llevas
local ROJO = Color3.fromRGB(255, 110, 60)

local function contar(A, u, n)
	u.mem.cadena = n
	A.recurso(u, "Piquetes", n, 3, ROJO)
end

-- Solenopsis. El pecíolo y el postpecíolo forman dos nudos entre el tórax y el gáster.
local LACA, COBRE, TEJA = 0xB4381B, 0xBC5030, 0x80251B
local OSCURO, PATA, NEGRO = 0x39191A, 0x6B2B1C, 0x180F10
local function variante(i)
	local h = ({0.8,1,1.16,1.34})[i]
	local w = ({0.83,1,1.18,1.34})[i]
	local g = ({0.75,0.96,1.09,1.22})[i]
	local t = ({0.81,1,1.14,1.29})[i]
	local m = {}
	local function caja(grupo,x,y,z,u,v,l,c,par)
		table.insert(m,{grupo,"caja",x,y,z,u,v,l,c,esp=par})
	end
	local function linea(grupo,x,y,z,u,v,l,d,c)
		table.insert(m,{grupo,"linea",x,y,z,u,v,l,d,c,esp=true})
	end
	caja("Torax",0.83*w,0.72*t,1.52,0,1.62,-0.06,LACA)
	caja("Torax",1.01*w,0.73*t,0.67,0,1.77,-0.55,COBRE)
	caja("Torax",0.56*w,0.44,0.46,0,1.55,-0.99,TEJA)

	local H="Cabeza"
	local z=-1.63-(h-1)*0.26
	caja(H,1.29*h,0.95*h,1.16,0,1.64,z,LACA)
	caja(H,1.02*h,0.22,0.84,0,1.64+0.49*h,z+0.01,COBRE)
	caja(H,0.97*h,0.56*h,0.32,0,1.53,z-0.62,TEJA)
	if i>=3 then
		caja(H,0.56*h,0.28,0.65,0.36*h,1.64+0.49*h,z+0.21,LACA,true)
	end
	caja(H,0.16,0.28,0.31,0.646*h,1.77,z-0.15,NEGRO,true)
	local x=0.34*h
	linea("AntenaD",x,1.88,z-0.48,0.91*h,2.56,-2.49,0.105*t,PATA)
	linea("AntenaD",0.91*h,2.56,-2.49,1.09*h,2.01,-3.61,0.117*t,OSCURO)

	local punta=-2.71-(i-1)*0.105
	linea("MandibulaD",x,1.47,z-0.63,0.46*h,1.42,punta+0.19,0.215*t,OSCURO)
	linea("MandibulaD",0.46*h,1.42,punta+0.19,0.08,1.4,punta,0.168*t,NEGRO)
	for j,p in {{-0.56,1.36,2.25,-1.18,2.21,-2.03},{0,1.65,2.28,0,2.66,0.22},{0.47,1.45,2.47,1.41,2.46,2.65}} do
		local grupo="PataD"..j
		local y=0.048*t
		linea(grupo,0.31*w,1.56,p[1],p[2],p[3],p[4],0.19*t,PATA)
		linea(grupo,p[2],p[3],p[4],p[5],y,p[6],0.14*t,TEJA)

	end
	caja("Cintura",0.32,0.31,0.96,0,1.57,1.11,TEJA)
	caja("Cintura",0.42,0.38,0.31,0,1.76,0.94,LACA)
	caja("Cintura",0.53,0.43,0.33,0,1.73,1.36,TEJA)
	caja("Gaster",1.42*g,1.11*g,1.07,0,1.63,2.26,OSCURO)
	caja("Gaster",1.03*g,0.91*g,0.54,0,1.62,1.75,TEJA)
	caja("Gaster",1.17*g,0.23,0.82,0,1.63+0.56*g,2.28,0x542124)
	caja("Cola",1.08*g,0.87*g,0.61,0,1.59,3.02,OSCURO)
	caja("Cola",0.66*g,0.58*g,0.38,0,1.55,3.42,NEGRO)
	caja(H,0.088,0.11,0.13,0.646*h+0.077,1.83,z-0.19,0x86604B,true)
	caja("Gaster",0.63*g,0.14,0.53,0,1.73+0.56*g,2.26,0x46201B)
	caja("Torax",0.46*w,0.17,0.39,0,1.81+0.35*t,-0.54,TEJA)
	if i>1 then -- el aguijón asoma también en reposo y sale más al picar (ASOMA). Curvo, oscuro y cada vez más delgado: recto y claro parecía una vela
		local e = ({0,1,1.2,1.4})[i]
		local atras, alto = 2.5, 1.54 -- empieza adentro del abdomen, para que al salir no se despegue
		for _, p in { { 3.66, 1.53, 0.2, 0x5A2219 }, { 3.66+0.24*e, 1.53-0.05*e, 0.16, 0x4A1C16 }, { 3.66+0.44*e, 1.53-0.15*e, 0.115, 0x361512 }, { 3.66+0.58*e, 1.53-0.27*e, 0.07, 0x261010 } } do
			table.insert(m,{"Pua","linea",0,alto,atras,0,p[2],p[1],p[3]*e,p[4]})
			atras, alto = p[1], p[2]
		end
	end
	return m
end
local formas={variante(1),variante(2),variante(3),variante(4)}

local ASOMA = 0.53 -- cuánto se estira el aguijón al picar (1 = 1.78 studs, como era antes)
local picadura = { suave = true }
-- Tiempo, giros sucesivos, extensión, descenso, inclinación de la cabeza, pinzas y giro del tórax.
for _, f in {
	{0, 0, 0, 0, 0, 0, 0, 0, 0, 0},
	{0.08, -10.32, -4, -3, 0, 0, 0, -5, 13, -3},
	{0.19, 38.64, 26, 18, 0, 0.08, 0.13, -3, 19, 6},
	{0.27, 76.72, 50, 36, 5, 0.36, 0.36, 2, 8, 13},
	{0.31, 85.6, 55, 41, 4, 0.85, 0.42, 3, 4, 15},
	{0.35, 88.03999999999999, 57, 44, 3, 1.78, 0.29, 4, 0, 16},
	{0.39, 88.03999999999999, 57, 44, 3, 1.78, 0.29, 4, 0, 16},
	{0.46, 76.28, 48, 34, 6, 0.34, 0.36, 1, 5, 12},
	{0.58, 29.2, 21, 10, 0, 0.04, 0.16, -3, 9, 5},
	{0.69, -5.4399999999999995, -3, -2, 0, 0, 0, 1, 1, -1},
	{0.8, 0, 0, 0, 0, 0, 0, 0, 0, 0},
} do
	local a = math.rad(f[5])
	local k = f[7]
	-- El tórax gira alrededor del cuello mientras la cabeza sigue mirando al blanco.
	local giro = math.rad(f[10])
	table.insert(picadura, {
		f[1], Cuerpo = {1.1*math.sin(giro),0,1.1*(math.cos(giro)-1),0,f[10],0},
		Cintura = {0,-k*0.32,0,0,f[2],0}, Gaster = {0,-k*0.42,0,0,f[3],0}, Cola = {0,-k*0.26,0,0,f[4],0},
		Pua = {math.sin(a)*f[6]*ASOMA,0,math.cos(a)*f[6]*ASOMA,0,f[5],0},
		Cabeza = {f[8],-f[10],0}, Mandibulas = f[9], Antenas = {f[9],-f[9]*0.65,0},
		PataD3 = {0,-56*k,0}, PataD2 = {0,-91*k,0}, PataD1 = {0,42*k,0},
	})
end

return {
	nombre = "Hormiga de fuego", cientifico = "Solenopsis invicta", rol = "Cazadora",
	lema = "Un piquete arde. Tres seguidos, ni te cuento.",
	real = "Se prende con las mandíbulas y pica varias veces girando el cuerpo. Su veneno arde como quemadura. En las inundaciones, toda la colonia se abraza y forma una balsa viva que flota.",
	modelo = formas[2],
	modelosPorForma = formas,
	padres = { Gaster = "Cintura", Cola = "Gaster", Pua = "Cola" },
	articulaciones = {
		Cabeza = {0,1.6,-1.1}, Cintura = {0,1.57,0.65}, Gaster = {0,1.57,1.55},
		Cola = {0,1.57,2.8}, Pua = {0,1.54,3.51},
	},
	poses = { picar = picadura },
	stats = { vida = 0.88, dano = 0.85 },
	alNacer = function(A, u) contar(A, u, 0) end,
	alPulso = function(A, u)
		if u.mem.cadena > 0 and os.clock() > u.mem.hasta then contar(A, u, 0) end
	end,
	-- el servidor avisa a quién alcanzó el aguijón
	alPicar = function(A, u, v)
		local m, n = u.mem, u.forma - 1
		if n < 1 then return end -- se cambió a obrera a medio piquete
		local sigue = m.presa == v and os.clock() < (m.hasta or 0)
		local van = if sigue then m.cadena + 1 else 1
		if A.danar(u, v, DANO[van][n], "PIQUETE " .. van, { empuje = 0 }) <= 0 then return end -- se lo taparon
		m.presa, m.hasta = v, os.clock() + VENTANA
		A.sonido("golpe", v, 0.7 + 0.1 * van)
		contar(A, u, van)
		if A.viva(v) then
			A.estado(v, "ardor", ARDE, ARDOR, u)
			if van == 3 and n == 3 then A.estado(v, "paralizada", 0.5, nil, u) end
		end
		if van == 3 then -- cadena completa: la siguiente empieza de cero
			A.fx("estallido", { pos = A.pos(v), color = { ROJO, Color3.fromRGB(255, 190, 80) }, n = 14, tam = 0.5, fuerza = 22, neon = true })
			m.presa, m.hasta = nil, os.clock() + 1
		end
	end,
	habilidades = {
		{ nombre = "Piquete ardiente", texto = "Un piquete por recarga: 22 / 30 / 40. Si vuelves a picar a la misma antes de 6 s, el segundo hace 30 / 42 / 54 y el tercero 42 / 58 / 72; luego empieza de cero. Arde 2 s. El tercero de la Supermajor paraliza medio segundo.",
			espera = ESPERA, carga = 0, rango = 8,
			usar = function(A, u)
				u.proxima = 0
				A.pose(u, "picar")
				local m = u.mem
				local sigue = m.cadena > 0 and m.presa and A.viva(m.presa) and (A.pos(m.presa) - A.pos(u)).Magnitude < 25 -- la de antes ya no está cerca: suena a primer piquete
				A.sonido("espada", u, FILO[if sigue then math.min(m.cadena + 1, 3) else 1]) -- desde que saca el aguijón, pegue o no
				A.picar(u)
			end },
	},
}
