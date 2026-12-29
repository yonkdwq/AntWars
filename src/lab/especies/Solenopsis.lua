-- Una habilidad: un solo piquete fuerte que siempre arde.
local DANO = { 34, 52, 76 } -- Soldado, Major, Supermajor
local ESPERA = 4 -- segundos entre piquetes
local ARDOR, ARDE = 4, 3 -- vida por segundo y cuántos segundos
local ROJO = Color3.fromRGB(255, 110, 60)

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
	-- Patas compactas: muslo lleno, pantorrilla corta y pie. cadera z | rodilla x y z | tobillo x y z | punta x z
	for j,p in {{-0.56,1.32,2.2,-1.14,1.88,0.5,-1.7,2.32,-2.16},{0,1.55,2.24,0,2.24,0.5,0.14,2.78,0.24},{0.47,1.38,2.36,1.34,2.06,0.5,2.22,2.54,2.78}} do
		local grupo="PataD"..j
		local y=0.048*t
		linea(grupo,0.31*w,1.56,p[1],p[2],p[3],p[4],0.26*t,PATA)
		linea(grupo,p[2],p[3],p[4],p[5],p[6],p[7],0.15*t,TEJA)
		linea(grupo,p[5],p[6],p[7],p[8],y,p[9],0.105*t,OSCURO)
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
	{0.08, -10.32, -4, -3, 0, 0, 0, -5, 13, -14},
	{0.19, 28.64, 26, 18, 0, 0.08, 0.13, -3, 19, 16},
	{0.27, 55.72, 50, 36, 5, 0.36, 0.36, 2, 8, 34},
	{0.31, 60.6, 55, 41, 4, 0.85, 0.42, 3, 4, 40},
	{0.35, 62.04, 57, 44, 3, 1.78, 0.29, 4, 0, 42},
	{0.39, 62.04, 57, 44, 3, 1.78, 0.29, 4, 0, 42},
	{0.46, 54.28, 48, 34, 6, 0.34, 0.36, 1, 5, 34},
	{0.58, 20.2, 21, 10, 0, 0.04, 0.16, -3, 9, 14},
	{0.69, -5.44, -3, -2, 0, 0, 0, 1, 1, -6},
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
	lema = "Un piquete y ya andas ardiendo.",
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
	-- el servidor avisa a quién alcanzó el aguijón
	alPicar = function(A, u, v)
		local n = u.forma - 1
		if n < 1 then return end -- se cambió a obrera a medio piquete
		if A.danar(u, v, DANO[n], "¡PIQUETE!", { empuje = 0 }) <= 0 then return end -- se lo taparon
		A.sonido("golpe", v, 0.8)
		A.fx("estallido", { pos = A.pos(v), color = { ROJO, Color3.fromRGB(255, 190, 80) }, n = 14, tam = 0.5, fuerza = 22, neon = true })
		if A.viva(v) then A.estado(v, "ardor", ARDE, ARDOR, u) end
	end,
	habilidades = {
		{ nombre = "Piquete ardiente", texto = "Gira el cuerpo y clava el aguijón: 34 / 52 / 76. La picada arde 3 s.",
			espera = ESPERA, carga = 0, rango = 8,
			usar = function(A, u)
				u.proxima = 0
				A.pose(u, "picar")
				A.sonido("espada", u, 1) -- desde que saca el aguijón, pegue o no
				A.picar(u)
			end },
	},
}
