-- Hormiga bala: mantienes el botón para cargar la mandíbula; a carga máxima además pica, y el dolor regresa en punzadas.
local TINTO, RUBI, NEGRO, CARBON, CAFE = 0x252327, 0x39363B, 0x101015, 0x1C1C23, 0x27232A
local OJO, BRILLO = 0x080709, 0x7E7470
local CLARO = 0x4A3532 -- espinitas de las patas

local DOLOR = Color3.fromRGB(235, 70, 45)
-- por forma: Soldado, Major, Supermajor
local CARGA, AGUANTA = 1, 4 -- segundos para llenar la carga, y los que la puede sostener llena
local FRENO = 0.35 -- velocidad que pierde mientras carga
local MORDIDA = { { 14, 34 }, { 19, 46 }, { 26, 62 } } -- soltando luego luego, y casi llena
local PIQUETE, PUNZADA, CADA = { 40, 53, 70 }, { 10, 12, 13 }, 1.1 -- golpe a carga máxima; cada punzada y segundos entre ellas
local ESPERA = 7

-- n punzadas de dolor después del piquete: 1 / 2 / 3. Se acaban si la limpian ("bala" es un estado malo)
local function clavar(A, u, v, n)
	A.MALOS.bala = true
	if not A.estado(v, "bala", CADA * n + 0.3, 1, u) then return end
	local d = {}
	v.mem.bala = d
	task.spawn(function()
		for i = 1, n do
			task.wait(CADA - 0.6)
			if v.mem.bala ~= d or not A.viva(v) or not A.tiene(v, "bala") then return end
			A.fxPropio(u, "punzada", { modelo = v.modelo })
			task.wait(0.6)
			if v.mem.bala ~= d or not A.viva(v) then return end
			A.fxPropio(u, "espasmo", { modelo = v.modelo, k = i })
			A.sonido("herida", v, 0.8 + i * 0.15)
			A.danar(u, v, PUNZADA[n], "PUNZADA " .. i, { empuje = 0, tic = true })
			A.estado(v, "lenta", 0.6, 0.3, u)
		end
	end)
end

-- Caparazón oscuro, hombros rojizos y un solo nudo alto en la cintura.
local function variante(i)
	local lista={}
	local function caja(g,x,y,z,u,v,w,c,par)
		table.insert(lista,{g,"caja",x,y,z,u,v,w,c,esp=par})
	end
	local function par(g,x,y,z,u,v,w,d,c)
		table.insert(lista,{g,"linea",x,y,z,u,v,w,d,c,esp=true})
	end
	local ancho=({0.85,1.04,1.21,1.4})[i]
	local h=({0.84,1.05,1.23,1.43})[i]
	local grosor=({0.18,0.25,0.31,0.37})[i]
	local g=({0.87,1,1.09,1.19})[i]
	local T,H="Torax","Cabeza"
	caja(T,1.06*ancho,0.88,1.79,0,1.75,-0.13,CARBON)
	caja(T,1.47*ancho,0.84*ancho,0.86,0,1.96,-0.63,TINTO)
	caja(T,1.1*ancho,0.34,1.11,0,2.11+0.26*ancho,-0.32,RUBI)
	caja(T,0.6*ancho,0.55,0.6,0,1.74,-1.17,NEGRO)
	if i>1 then
		par(T,0.49*ancho,2.12,-0.74,0.95*ancho,2.12+0.48*ancho,-0.99,0.22*ancho,CARBON)
	end
	caja("Nudo",0.48*ancho,0.48,1.15,0,1.75,1.15,NEGRO)
	caja("Nudo",0.77*ancho,0.77,0.51,0,1.93,1.15,TINTO)
	caja(H,1.48*h,1.08*ancho,1.37,0,1.67,-1.93,CARBON)
	caja(H,1.12*h,0.23,1.01,0,1.67+0.54*ancho,-1.87,0x303038)
	caja(H,1.09*h,0.59*ancho,0.37,0,1.48,-2.61,TINTO)
	caja(H,0.19,0.34,0.49,0.74*h,1.82,-2.22,OJO,true)
	caja(H,0.083,0.17,0.34,0.74*h+0.103,1.84,-2.21,0xFF6A25,true)
	lista[#lista].rx=-23
	local m=0.43*h
	local z=-3.06-0.125*i
	par("MandibulaD",m,1.45,-2.59,0.69*h,1.29,z,grosor*1.27,0x332528)
	par("MandibulaD",0.69*h,1.29,z,0.49*h,1.28,z-0.48,grosor,NEGRO)
	par("MandibulaD",0.49*h,1.28,z-0.48,0.14,1.57,z-0.49,grosor*0.57,0x784036)
	par("AntenaD",0.36*h,2.1,-2.46,1.04*h,2.81,-3.06,0.128*ancho,CAFE)
	par("AntenaD",1.04*h,2.81,-3.06,1.24*h,2.12,-4.05,0.115*ancho,0x553239)
	caja("Gaster",1.46*g,1.22*g,0.96,0,1.75,2.12,NEGRO)
	caja("Gaster",1.29*g,0.2,0.73,0,1.75+0.61*g,2.12,CARBON)
	caja("Gaster",1.17*g,1.03*g,0.31,0,1.75,2.65,0x372329)
	caja("Gaster",1.55*g,1.28*g,0.57,0,1.75,2.98,CARBON)
	caja("Cola",1.39*g,1.15*g,0.69,0,1.75,3.54,NEGRO)
	caja("Cola",0.95*g,0.81*g,0.54,0,1.75,4.06,TINTO)
	caja("Cola",0.54*g,0.48*g,0.38,0,1.75,4.41,NEGRO)
	if i>1 then
		-- Oscuro, curvo y cada vez más delgado: recto y claro parecía una vela. Empieza adentro para no despegarse al picar.
		local atras, alto = 2.94, 1.75
		for _, p in {{3.9,1.75,0.24,0x5A2A22},{4.74,1.74,0.19,0x54261F},{4.95,1.68,0.135,0x401B18},{5.1,1.58,0.08,0x2A1212}} do
			table.insert(lista,{"Aguja","linea",0,alto,atras,0,p[2],p[1],p[3]*g,p[4]})
			atras, alto = p[1], p[2]
		end
	end
	-- Patas fuertes: muslo grueso, pantorrilla que se adelgaza, pie que pisa y, desde Soldado, espinitas en la rodilla y el tobillo.
	-- cadera z | rodilla x y z | tobillo x y z | punta x z
	for j,p in {{-0.69,1.7,2.72,-1.5,2.3,0.72,-2.3,2.78,-2.95},{0,1.82,2.62,0.1,2.62,0.72,0.2,3.16,0.32},{0.51,1.52,2.7,1.52,2.24,0.72,2.62,2.76,3.4}} do
		local k=0.79+0.3*ancho
		local grupo="PataD"..j
		par(grupo,0.4*ancho,1.68,p[1],p[2]*k,p[3],p[4],grosor*1.4,CAFE)
		par(grupo,p[2]*k,p[3],p[4],p[5]*k,p[6],p[7],grosor*0.76,CARBON)
		par(grupo,p[5]*k,p[6],p[7],p[8]*k,0.2*grosor,p[9],grosor*0.5,NEGRO)
		if i>1 then
			local lado=if j==1 then -1 else 1
			par(grupo,p[2]*k,p[3],p[4],(p[2]+0.34)*k,p[3]+0.56,p[4]+0.2*lado,grosor*0.4,CLARO)
			par(grupo,p[5]*k,p[6]+0.1,p[7],(p[5]+0.52)*k,p[6]+0.12,p[7]-0.1*lado,grosor*0.32,CLARO)
		end
	end
	return lista
end
local formas={variante(1),variante(2),variante(3),variante(4)}

-- El aguijón se desliza dentro de la cola. Solo sale por completo al soltar la carga.
local function cuadro(t,y,z,torax,cabeza,pinzas,nudo,abdomen,cola,aguja,salida)
	local a=math.rad(aguja)
	return {t,Cuerpo={0,y,z,torax,0,0}, Cabeza={cabeza,0,0}, Mandibulas=pinzas,
		Nudo={nudo,0,0}, Gaster={abdomen,0,0}, Cola={cola,0,0},
		Aguja={0,-math.sin(a)*salida,math.cos(a)*salida,aguja,0,0},
		Antenas={pinzas*0.48,-pinzas*0.52,0}, Patas1={y*11,0,0},
		Patas2={0,0,-y*12}, Patas3={y*9,0,-y*5}}
end
local function lista(t)
	return cuadro(t,0.58,0.62,10,5,50,2,7,8,0,0)
end

return {
	nombre = "Hormiga bala", cientifico = "Paraponera clavata", rol = "Cazadora",
	lema = "Aprieta, aguanta… y clávale la bala.",
	real = "Vive en las selvas de Centro y Sudamérica. Su piquete es de los más dolorosos que se conocen: el dolor llega en oleadas y puede durar un día. Cuando la molestan frota partes de su cuerpo y chilla, y ese aviso se alcanza a oír.",
	stats = { vida = 1.08, dano = 1.05, velocidad = 0.92, espera = 1.2, escala = 1.08 },
	modelo = formas[2],
	modelosPorForma = formas,
	padres = { Gaster="Nudo", Cola="Gaster", Aguja="Cola" },
	articulaciones = {
		Cabeza={0,1.8,-1.2}, Nudo={0,1.75,0.7}, Gaster={0,1.75,1.68},
		Cola={0,1.75,3.13}, Aguja={0,1.75,4.48},
	},
	poses = {
		cargando = {suave=true, mantiene=true, {0},
			cuadro(0.25,-0.12,0.19,-3,5,16,-4,-5,0,0,0),
			cuadro(0.79,0.29,0.45,6,4,39,0,4,6,0,0),
			lista(1), cuadro(1.5,0.64,0.56,11,6,53,2,7,9,0,0),
			lista(2.15),cuadro(2.67,0.64,0.56,11,6,53,2,7,9,0,0),lista(3.2),
			cuadro(3.72,0.64,0.56,11,6,53,2,7,9,0,0),lista(4.25),cuadro(4.77,0.64,0.56,11,6,53,2,7,9,0,0),lista(5.5)},
		bala = {suave=true, entra=0.025, lista(0),
			cuadro(0.058,2.15,0.11,18,-10,34,48,39,48,0,0),
			cuadro(0.12,1.38,-1.08,18,-32,0,84,54,31,24,1.5),
			cuadro(0.19,1.31,-1.02,17,-30,0,85,54,31,24,1.5),
			cuadro(0.32,1.58,-0.58,19,-24,7,78,57,32,12,0.24),
			cuadro(0.45,2.18,-0.2,16,-11,13,51,41,44,0,0),
			cuadro(0.61,0.59,0.16,6,-3,9,7,6,6,0,0),
			cuadro(0.72,-0.14,0,-4,2,4,-2,-4,0,0,0),{0.87}},
		-- soltó antes: puro mordisco
		tarascada = { entra=0.05, { 0, Cuerpo = { 0, 0.3, 0.5, 8, 0, 0 }, Mandibulas = 40 }, { 0.08, Cuerpo = { 0, 0, -1.2, -8, 0, 0 }, Mandibulas = -4, Cabeza = { -8, 0, 0 } }, { 0.4 } },
	},

	fx = {
		-- medio segundo antes: el dolor se junta en el cuerpo de la picada
		punzada = function(C, p)
			local s = p.modelo and p.modelo:GetAttribute("Escala") or 1
			for i = 1, 10 do
				local a = i / 10 * math.pi * 2
				local q = C.pieza({ Size = Vector3.one * 0.32 * s, Color = Color3.fromRGB(190, 45, 35), Transparency = 1 }, 0.7)
				C.cuadros(0.6, function(k)
					local r = C.raiz(p.modelo)
					if not r then error("ya no") end
					local lejos = (1 - k * k) * 4.2 * s
					q.CFrame = CFrame.new(r.Position + Vector3.new(math.cos(a) * lejos, 0.2 * s, math.sin(a) * lejos)) * CFrame.Angles(0, -a, 0)
					q.Transparency = 0.75 - k * 0.65
				end, function() q:Destroy() end)
			end
		end,
		-- y estalla: la picada se retuerce
		espasmo = function(C, p)
			local r = C.raiz(p.modelo)
			if not r then return end
			local s = p.modelo:GetAttribute("Escala") or 1
			C.efectos.estallido({ pos = r.Position, color = { Color3.fromRGB(235, 70, 45), Color3.fromRGB(140, 25, 22), Color3.fromRGB(255, 170, 90) }, n = 7 + p.k * 4, tam = 0.4 * s, fuerza = 15 + p.k * 5, dura = 0.5 })
			local union
			for _, x in p.modelo:GetDescendants() do
				if x:IsA("Motor6D") and x.Name == "Lab_Cuerpo" then union = x break end
			end
			if not union then return end
			C.cuadros(0.6, function(k)
				local f = (1 - k) * (0.14 + p.k * 0.05)
				union.Transform = CFrame.new(0, C.azar:NextNumber(-f, f) * s, 0) * CFrame.Angles(C.azar:NextNumber(-f, f), C.azar:NextNumber(-f, f) * 1.4, C.azar:NextNumber(-f, f) * 1.4)
			end, function() union.Transform = CFrame.identity end)
		end,
	},

	habilidades = {
		{ nombre = "Tiro de bala", texto = "Mantén el botón: abre la mandíbula mientras caminas lento, y al soltar muerde más fuerte (de 14 / 19 / 26 a 34 / 46 / 62). A carga máxima (1 s, brilla más y todas lo ven) también clava el aguijón: 40 / 53 / 70 y 1 / 2 / 3 punzadas de dolor. Aguanta llena 4 s; si no la sueltas, se le pasa.",
			espera = ESPERA, carga = 0, ocupa = CARGA + AGUANTA + 0.5, mantener = true, rango = 9,
			usar = function(A, u, n)
				local t0, llena, brillo = os.clock(), false, 0
				local lista = Color3.fromRGB(255, 215, 90)
				local serie = u.serie
				A.ocupar(u, CARGA + AGUANTA + 0.3)
				A.estado(u, "pesada", CARGA + AGUANTA + 0.3, FRENO, u)
				A.pose(u, "cargando")
				A.sonido("cavar", u, 1.6)
				local function terminar()
					A.recurso(u, nil)
					A.quitar(u, "pesada")
				end
				while not u.soltada do
					local t = os.clock() - t0
					A.recurso(u, if llena then "¡SUELTA!" else "Carga", math.min(t, CARGA), CARGA, if llena then lista else DOLOR)
					if not llena and t >= CARGA then
						llena, brillo = true, t + 0.4
						A.fx("aura", { modelo = u.modelo, color = lista, n = 14, dura = 0.6, tam = 1.3 })
						A.texto(u, "¡LISTA!", lista)
						A.sonido("aguijon", u, 0.7)
					end
					if t >= brillo then -- lo ven todas: tenue y cada vez más mientras carga, y mucho más desde que está lista hasta que suelta
						if llena then
							brillo = t + 0.4
							A.fx("aura", { modelo = u.modelo, color = lista, n = 9, dura = 0.6, tam = 1.3 })
						else
							brillo = t + 0.25
							local k = t / CARGA
							A.fx("aura", { modelo = u.modelo, color = lista, n = 1 + math.floor(k * 3), dura = 0.3, tam = 0.5 + 0.35 * k, alfa = 0.65 - 0.4 * k })
						end
					end
					if t > CARGA + AGUANTA then -- se cansó
						terminar()
						A.pose(u, nil)
						u.proxima = os.clock() + 0.3
						return ESPERA / 2
					end
					if not u.jugador and llena and u.blanco and A.viva(u.blanco) then -- la bot suelta cuando ya alcanza
						A.mirar(u, A.pos(u.blanco))
						if (A.pos(u.blanco) - A.pos(u)).Magnitude - A.radio(u.blanco) < u.f.alcance then break end
					end
					if not A.esperar(u, 0.05) or A.tiene(u, "agarrada") then
						if u.serie == serie then terminar() A.pose(u, nil) end
						return ESPERA / 2
					end
				end
				terminar()
				local k = math.min(1, (os.clock() - t0) / CARGA)
				A.pose(u, if llena then "bala" else "tarascada")
				u.proxima = os.clock() + 0.5
				if not A.esperar(u, 0.12) then return end
				local v = A.objetivo(u, u.f.alcance + 2, 100)
				A.sonido("morder", u, 0.6)
				if not v then return ESPERA end
				if not llena then
					local m = MORDIDA[n]
					A.danar(u, v, m[1] + (m[2] - m[1]) * k, "MORDIDA CARGADA", { empuje = 0 })
					return ESPERA
				end
				A.sonido("aguijon", u, 0.6)
				A.fx("estallido", { pos = A.pos(v), color = { DOLOR, Color3.fromRGB(240, 225, 190) }, n = 14, tam = 0.45 * A.escala(u), fuerza = 22, dura = 0.45 })
				A.danar(u, v, PIQUETE[n], "¡BALA!", { empuje = 0 })
				if A.viva(v) then clavar(A, u, v, n) end
				return ESPERA
			end },
	},
}
