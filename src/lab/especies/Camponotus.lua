-- Carpintera gigante. La nuca es común a las cuatro formas.
local NEGRO, CAOBA, COBRE, SOMBRA = 0x221D21, 0x432523, 0x633426, 0x151316
local ORO, OJO, BORDE = 0xA56232, 0x050507, 0x32292C
local function variante(i)
	local lista = {}
	local function caja(g,x,y,z,u,v,w,c,par)
		table.insert(lista,{g,"caja",x,y,z,u,v,w,c,esp=par})
	end
	local function par(g,x,y,z,u,v,w,d,c)
		table.insert(lista,{g,"linea",x,y,z,u,v,w,d,c,esp=true})
	end
	local T,H="Torax","Cabeza"
	local hombro=({0.9,1.14,1.36,1.62})[i]
	local alto=({0.89,1.12,1.33,1.56})[i]
	local ancho=({1.29,1.57,1.81,2.02})[i]
	local fondo=({1.19,1.27,1.38,1.48})[i]
	local pata=({0.18,0.224,0.266,0.31})[i]
	local g=({0.97,1.08,1.19,1.28})[i]
	-- Espalda arqueada y hombros que se ensanchan con la casta.
	caja(T,0.92*hombro,0.74*alto,1.57,0,1.6,0,CAOBA)
	caja(T,1.07*hombro,0.74*alto,0.82,0,1.78,-0.51,COBRE)
	caja(T,0.94*hombro,0.64*alto,1.33,0,1.68+0.39*alto,-0.10,CAOBA)
	caja(T,0.12,0.22*alto,0.46,0.52*hombro,1.83,-0.54,ORO,true)
	if i>=3 then
		-- Dos escalones continúan la curva de los hombros hacia la cintura.
		caja(T,0.62*hombro,0.2*alto,0.67,0,1.70+0.72*alto,-0.19,CAOBA)
		caja(T,0.72*hombro,0.47*alto,0.61,0,1.71+0.24*alto,0.52,CAOBA)
	end
	caja(T,0.8*hombro,0.35*alto,1.02,0,1.70+0.55*alto,-0.17,COBRE)
	caja(T,0.58*hombro,0.51*alto,0.68,0,1.69,-1.01,SOMBRA)
	caja(T,0.34*hombro,0.31,0.89,0,1.51,1.07,SOMBRA)
	caja(T,0.49*hombro,0.64,0.26,0,1.72,1.09,CAOBA)
	-- Mejillas compactas y una barbilla visible al levantar la cabeza.
	local z=-1.09-fondo
	-- Las mejillas se estrechan hacia las pinzas y hacia la nuca.
	caja(H,ancho*0.65,0.64*alto,fondo,0,1.73,z+fondo*0.5,NEGRO)
	caja(H,ancho*0.93,0.72*alto,fondo*0.65,0,1.78,z+fondo*0.52,NEGRO)
	caja(H,ancho*0.73,0.25*alto,fondo*0.53,0,1.78+alto*0.40,z+fondo*0.55,BORDE)
	caja(H,ancho*0.44,0.105*alto,fondo*0.37,0,1.78+alto*0.54,z+fondo*0.57,BORDE)
	caja(H,ancho*0.56,0.42*alto,0.35,0,1.65,z-0.04,CAOBA)
	caja(H,ancho*0.54,0.21*alto,fondo*0.57,0,1.75-0.39*alto,z+fondo*0.44,SOMBRA)
	caja(H,ancho*0.17,0.47*alto,fondo*0.37,ancho*0.423,1.77,z+fondo*0.58,NEGRO,true)
	caja(H,ancho*0.81,0.49*alto,fondo*0.34,0,1.69,z+fondo*0.25,NEGRO)
	caja(H,0.15,0.29,0.28,ancho*0.465,1.91,z+fondo*0.32,OJO,true)
	caja(H,0.06,0.07,0.085,ancho*0.465+0.074,1.97,z+fondo*0.32-0.065,0x988170,true)
	-- La segunda rama regresa hacia dentro para sostener a la presa.
	local base=({0.33,0.385,0.435,0.49})[i]
	local codo=({0.49,0.65,0.76,0.85})[i]
	local d=({0.195,0.27,0.34,0.42})[i]
	local fin=({-2.93,-3.22,-3.39,-3.53})[i]
	par("MandibulaD",base,1.53,z-0.14,codo,1.42,fin,d,CAOBA)
	par("MandibulaD",codo,1.42,fin,d*0.65,1.73,fin-0.41,d*0.83,SOMBRA)
	local x=ancho*0.31
	par("AntenaD",x,2.05,z+0.18,ancho*0.67,2.77,z-0.24,0.118,0x713A25)
	par("AntenaD",ancho*0.67,2.77,z-0.24,ancho*0.79,2.41,z-1.18,0.11,0x8E4F2C)
	caja("Gaster",1.31*g,1.04*g,0.68,0,1.63,1.74,CAOBA)
	caja("Gaster",1.69*g,1.34*g,1.39,0,1.7,2.59,NEGRO)
	caja("Gaster",1.72*g,1.36*g,0.12,0,1.7,2.04,ORO)
	caja("Gaster",1.27*g,0.21,1.03,0,1.7+0.66*g,2.58,BORDE)
	caja("Cola",1.4*g,1.05*g,0.62,0,1.65,3.53,SOMBRA)
	caja("Cola",0.86*g,0.67*g,0.43,0,1.61,4.0,CAOBA)
	for j,p in {{-0.55,1.45,2.36,-1.23,2.32,-2.05},{0,1.68,2.38,0.06,2.67,0.3},{0.53,1.53,2.49,1.6,2.49,2.84}} do
		local grupo="PataD"..j
		local k=0.89+0.24*hombro
		par(grupo,0.35*hombro,1.57,p[1],p[2]*k,p[3]+0.2,p[4],pata,CAOBA)
		par(grupo,p[2]*k,p[3]+0.2,p[4],p[5]*k,0.24*pata,p[6],pata*0.73,0x77402A)
	end
	return lista
end
local formas = {variante(1),variante(2),variante(3),variante(4)}
-- El agarre del servidor queda a 1.3 sobre la raíz. El tórax se apoya atrás
-- y las antenas se abren hacia los lados para dejar sitio a la otra hormiga.
local poses = {
	mordisco = {suave=true,
		{0},
		{0.13, Cuerpo={0,-0.08,0.28,3,0,0}, Cabeza={7,0,0}, Mandibulas=32, Antenas={10,-16,0}},
		{0.25, Cuerpo={0,-0.06,-0.52,-4,0,0}, Cabeza={-5,0,0}, Mandibulas=6, Antenas={14,-22,0}},
		{0.48},
	},
}
for i=2,4 do
	for j,apertura in {2,12,24} do
		local angulo = ({0,28,25,24})[i]-(3-j)*2
		local avance = ({0,-0.04,0.09,0.22})[i]+(3-j)*0.18
		poses["alzar"..i.."_"..j] = {
			suave=true, mantiene=true, entra=0.06,
			{0, Cuerpo={0,-0.06,-0.52,-4,0,0}, Cabeza={-5,0,0}, Mandibulas=6, Antenas={14,-22,0}},
			{0.13, Cuerpo={0,0.1,avance-0.13,6,0,0}, Cabeza={angulo-4,0,0}, Mandibulas=apertura+3, Antenas={26,-46,0}, Gaster={10,0,0}, Patas1={0,-10,0}},
			{0.21, Cuerpo={0,0.13,avance,6,0,0}, Cabeza={angulo+3,0,0}, Mandibulas=apertura, Antenas={30,-52,0}, Gaster={9,0,0}, Patas1={0,-9,0}},
			{0.32, Cuerpo={0,0.06,avance,4,0,0}, Cabeza={angulo,0,0}, Mandibulas=apertura, Antenas={19,-48,0}, Gaster={4,0,0}, Patas1={0,-7,0}},
		}
	end
end
-- por forma: Soldado, Major, Supermajor
local DANO = { 14, 20, 28 }
local APRIETA = { 2, 3, 4 } -- vida por segundo que le quita mientras la carga
local AGUANTA, CLICS = 3, 10 -- segundos que la trae cargando, y clics con los que se zafa (cuentan 5 por segundo)
local FRENO = 0.1 -- velocidad que pierde mientras carga
local ATINA, FALLA = 9, 4 -- segundos de recarga

return {
	nombre = "Hormiga carpintera gigante", cientifico = "Camponotus gigas", rol = "Tanque",
	lema = "Te muerde, te alza y te lleva a donde quiere.",
	real = "De las hormigas más grandes del mundo: la soldado pasa de 2.5 cm. No tiene aguijón. Muerde, dobla el abdomen hacia el frente y rocía ácido fórmico en la herida.",
	stats = { vida = 1.28, dano = 0.94, velocidad = 0.88, espera = 1.1 },
	formas = { [2] = { vida = 144 } }, -- la Soldado era la que más sufría de las 15
	modelo = formas[2],
	modelosPorForma = formas,
	articulaciones = {
		Cabeza = {0,1.72,-1.05}, Gaster = {0,1.55,1.35}, Cola = {0,1.6,3.24},
	},
	pasiva = { nombre = "Coraza vieja", texto = "Con menos de 40 % de vida recibe 25 % menos daño." },
	alRecibir = function(A, u, atacante, n, opc)
		return if u.hum.Health < u.hum.MaxHealth * 0.4 then n * 0.75 else n
	end,
	poses = poses,
	habilidades = {
		{ nombre = "¡Al hombro!", texto = "Muerde (14 / 20 / 28), alza a la enemiga con la cabeza y se la lleva hasta 3 s, apretándola (2 / 3 / 4 de vida por segundo); tú sigues caminando, un poco más lento. La Soldado puede con obreras y soldados; la Major, también con majors; la Supermajor, con todas. Ella puede morderte, y se zafa con 10 saltos o clics.",
			espera = ATINA, carga = 0.25, ocupa = AGUANTA + 0.6, pose = "mordisco",
			cuando = function(A, u) return u.blanco ~= nil and not u.blanco.fija and (u.blanco.forma or 9) <= u.forma end,
			usar = function(A, u, n)
				local v = A.objetivo(u, u.f.alcance + 1, 90)
				A.sonido("morder", u, 0.6)
				if not v then return FALLA end
				A.danar(u, v, DANO[n], "PRESA", { empuje = 0 })
				if not A.viva(v) then return ATINA end
				if (v.forma or 9) > u.forma or v.fija then -- ni reinas ni bichos
					A.texto(u, "¡PESA MUCHO!", Color3.fromRGB(255, 210, 140))
					return FALLA
				end
				local proporcion = A.escala(v) / A.escala(u)
				local apertura = if proporcion < 0.55 then 1 elseif proporcion < 0.85 then 2 else 3
				A.pose(u, "alzar"..u.forma.."_"..apertura)
				local serie = u.serie
				task.spawn(function()
					task.wait(0.5)
					while A.viva(u) and A.viva(v) and v.agarre and v.agarre.de == u do
						A.danar(u, v, APRIETA[n], nil, { tic = true, empuje = 0 })
						task.wait(1)
					end
				end)
				local cargo = A.agarrar(u, v, AGUANTA, CLICS, FRENO)
				if A.viva(u) and u.serie == serie then A.pose(u, nil) end
				return if cargo then ATINA else FALLA
			end },
	},
}
