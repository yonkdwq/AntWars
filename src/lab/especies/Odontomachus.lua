-- Mandíbula trampa: brinca con las pinzas abiertas a 180 grados y las cierra en la primera que encuentre.
local CAFE, ROJIZO, NEGRO, AMBAR = 0x4A2418, 0x6E3420, 0x24130F, 0xA8692F
local PINZA, PUNTA, BRILLO = 0x8E4A24, 0x3A1B12, 0x8A4A30
local MARFIL = Color3.fromRGB(240, 225, 195)

-- el brinco, por forma: Soldado, Major, Supermajor
local LARGO, ALTO, TARDA = { 34, 38, 42 }, 7, 0.7 -- studs hacia donde miras, studs que sube y segundos en el aire
local DANO, LANZA = { 28, 38, 50 }, { 44, 48, 52 }
local PARTE = 0.5 -- del daño, a las demás que queden dentro de la boca
local ATINA, FALLA = 9, 7 -- segundos de recarga. Altos a propósito: con un brinco tan largo servía para escapar de todo
local ESTRELLA = 25 -- extra de la Supermajor si la estrella contra un muro

-- la primera enemiga en el camino entre "antes" y las puntas de las pinzas. Mira todo el tramo: en un brinco se avanza mucho entre una revisión y otra
local function enCamino(A, u, antes, dir)
	local s, pos = A.escala(u), A.pos(u)
	local largo = math.max(0, A.plano(pos - antes):Dot(dir)) + 3.6 * s
	local mejor, cerca
	for _, v in A.enemigos(u, pos, largo + 3 * s) do
		local d = A.pos(v) - antes
		local avance = A.plano(d):Dot(dir)
		local lado = (A.plano(d) - dir * avance).Magnitude
		if avance > 0 and avance < largo + A.radio(v) and lado < 1.6 * s + A.radio(v) and math.abs(d.Y) < 6 * s and (not cerca or avance < cerca) then
			mejor, cerca = v, avance
		end
	end
	return mejor
end

-- las demás que quedaron dentro de la boca abierta cuando se cierra
local function enBoca(A, u, dir, presa)
	local s, lista = A.escala(u), {}
	for _, v in A.enemigos(u, A.pos(u), 6 * s) do
		local d = A.pos(v) - A.pos(u)
		local avance = A.plano(d):Dot(dir)
		local lado = (A.plano(d) - dir * avance).Magnitude
		if v ~= presa and avance > 0 and avance < 3.6 * s + A.radio(v) and lado < 2.6 * s + A.radio(v) and math.abs(d.Y) < 6 * s then table.insert(lista, v) end
	end
	return lista
end

-- solo la Supermajor: si la que aventó pega contra un muro, le duele otra vez
local function estrellar(A, u, v, dir)
	task.spawn(function()
		for _ = 1, 9 do
			task.wait(0.05)
			if not A.viva(v) then return end
			if A.muro(v, dir, 1.5 + 2.4 * A.escala(v)) then
				A.fx("polvo", { pos = A.pos(v) + dir * 2, n = 14, fuerza = 20 })
				A.sonido("caida", v, 0.6)
				A.danar(u, v, ESTRELLA, "ESTRELLADA", { empuje = 0 })
				return
			end
		end
	end)
end

-- Cuatro variantes de juego. La bisagra permanece fija al cambiar la longitud.
local function variante(i)
	local ancho = ({0.78,1,1.19,1.43})[i]
	local largo = ({1.17,1.86,2.40,2.96})[i]
	local g = ({0.16,0.215,0.26,0.31})[i]
	local patas = ({0.83,1,1.12,1.29})[i]
	local lista = {}
	local function caja(grupo,w,h,d,x,y,z,color,par,rx)
		table.insert(lista,{grupo,"caja",w,h,d,x,y,z,color,esp=par,rx=rx})
	end
	local function vara(grupo,x,y,z,u,v,w,t,color)
		table.insert(lista,{grupo,"linea",x,y,z,u,v,w,t,color,esp=true})
	end
	local T,H,J = "Torax","Cabeza","MandibulaD"
	local cobre, sombra, ojo = 0xAE592E, 0x24191C, 0x100E10
	caja(T,.77*ancho,.68,2,0,1.62,0,CAFE)
	caja(T,1.02*ancho,.76,.88,0,1.78,-.58,ROJIZO,false,-9)
	caja(T,.71*ancho,.36,.79,0,1.96,.14,0x803C25,false,6)
	caja(T,.64*ancho,.53,.59,0,1.72,.81,CAFE,false,12)
	caja(T,.48,.44,.68,0,1.73,-1.17,NEGRO)
	caja(T,.29,.31,.95,0,1.49,1.35,NEGRO)
	caja(T,.46*ancho,.73,.43,0,1.74,1.43,ROJIZO)
	caja(T,.26,.38,.26,0,2.22,1.43,CAFE,false,9)
	if i>=3 then caja(T,.78*ancho,.16,.57,0,2.17,-.55,BRILLO,false,-9) end
	-- Cabeza excavada entre dos lóbulos sobre los ojos.
	caja(H,1.01*ancho,.72,1.38,0,1.76,-1.94,CAFE)
	caja(H,.47*ancho,.72,1.08,.323*ancho,1.86,-1.85,ROJIZO,true)
	caja(H,1.37*ancho,.83,.85,0,1.77,-2.55,ROJIZO)
	caja(H,.49*ancho,.16,1.36,.298*ancho,2.17,-2.21,0x984827,true)
	caja(H,.94*ancho,.6,.44,0,1.7,-3.04,CAFE)
	caja(H,.235,.35,.43,.672*ancho,1.91,-2.64,ojo,true)
	caja(H,.059,.09,.12,.672*ancho+.106,2,-2.73,0xD6A466,true)
	if i==4 then caja(H,.25,.43,.72,.6*ancho,1.7,-2.1,0x572617,true) end
	-- Dos ejes paralelos, dientes terminales y cerdas finas bajo el plano del golpe.
	local z=-3.2-largo
	caja(J,g*1.34,g*1.38,.35,.22,1.62,-3.26,PUNTA,true)
	vara(J,.22,1.62,-3.28,.36,1.62,-3.69,g*1.12,cobre)
	caja(J,g,g*.96,largo-.42,.36,1.62,(-3.69+z)/2,PINZA,true)
	caja(J,g*1.06,g,.26,.36,1.62,z+.05,PUNTA,true)
	vara(J,.36,1.62,z,.077,1.58,z-.14,.136,PUNTA)
	vara(J,.35,1.62,z+.32,.154,1.62,z+.24,.107,PUNTA)
	if i>=3 then
		local d = if i==4 then 0.31 else 0.18
		vara(J,.36,1.62,z+.13,.30,1.62+d,z-.08,g*.62,PUNTA)
	end
	if i>1 then vara(J,.35,1.62,z+.6,.212,1.63,z+.56,.081,PUNTA) end
	vara("Gatillo",.084,1.43,-3.16,.114,1.31,-3.2-largo*.52,.042,0xC99455)
	vara("AntenaD",.31,2.03,-2.82,1.2,2.88,-3.22,.117,CAFE)
	vara("AntenaD",1.2,2.88,-3.22,1.72,2.37,-4.48,.105,0x8E4E2C)
	vara("AntenaD",1.72,2.37,-4.48,1.8,2.24,-4.78,.123,0xC48842)
	local a=.55+.45*ancho
	caja("Gaster",.98*a,.84,.55,0,1.62,1.95,CAFE)
	caja("Gaster",1.39*a,1.03,1.03,0,1.69,2.62,sombra)
	caja("Gaster",1.08*a,.25,.84,0,2.21,2.59,0x442421)
	caja("Gaster",1.24*a,1.01,.18,0,1.68,3.17,0x75371F)
	caja("Cola",1.13*a,.94,.65,0,1.65,3.54,sombra)
	caja("Cola",.76*a,.66,.38,0,1.61,3.99,NEGRO)
	caja("Cola",.32,.28,.25,0,1.56,4.22,CAFE)
	for n,p in {{-.6,1.52,2.37,-1.53,2.36,-2.53},{.04,1.86,2.49,.08,2.76,.14},{.64,1.68,2.59,1.69,2.48,3.13}} do
		local grupo="PataD"..n
		local k=.82+.18*ancho
		local x,y,u=p[2]*k,p[3],p[5]*k
		-- el tobillo queda alzado y el pie es más largo: antes la pantorrilla llegaba recta hasta el piso
		local tx,tz=x+(u-x)*.78,p[4]+(p[6]-p[4])*.78
		vara(grupo,.31*ancho,1.54,p[1],x,y,p[4],.275*patas,CAFE)
		vara(grupo,x,y,p[4],tx,.66,tz,.15*patas,0x804329)
		vara(grupo,tx,.66,tz,u+.24,.08,p[6]+(n-2)*.34,.11*patas,0x3C2420)
	end
	return lista
end
local formas={variante(1),variante(2),variante(3),variante(4)}
return {
	nombre = "Hormiga de mandíbula trampa", cientifico = "Odontomachus bauri", rol = "Cazadora",
	lema = "Brinca, chasquea y te manda a volar.",
	real = "Abre las mandíbulas 180 grados y las deja trabadas; unos pelitos largos son el gatillo. Se cierran a más de 100 km/h, en menos de un milisegundo. Si las cierra contra el piso o contra una intrusa, sale disparada por los aires y así escapa.",
	stats = { vida = 0.92, dano = 1, velocidad = 1.15, alcance = 1.1 },
	area = true, -- con la boca tan abierta, su mordida agarra a varias: completo a la primera y Config.DANO_AREA a las demás
	padres = { Gatillo = "Cabeza" },
	articulaciones = {
		Cabeza = { 0, 1.75, -1.2 }, Gaster = { 0, 1.55, 1.75 }, Cola = { 0, 1.62, 3.1 },
		MandibulaD = { 0.22, 1.62, -3.2 }, AntenaD = { 0.31, 2.03, -2.82 },
	},
	modelo = formas[2],
	modelosPorForma = formas,
	poses = {
		-- se agacha, abre todo y así vuela
		-- se agacha, sale de nariz para arriba, se estira a medio vuelo y baja de nariz (en el aire de 0.12 a 0.82)
		brinco = {
			mantiene = true, suave = true,
			{ 0 },
			{ 0.12, Cuerpo = { 0, -0.45, 0.6, 5, 0, 0 }, Mandibulas = 90, Antenas = { 12, 0, 0 }, Patas1 = { 0, 0, 8 }, Patas2 = { 0, 0, 12 }, Patas3 = { -5, 0, 14 } },
			{ 0.26, Cuerpo = { 0, 0, 0, 15, 0, 0 }, Cabeza = { 6, 0, 0 }, Mandibulas = 90, Antenas = { 34, 0, 0 }, Patas1 = { 0, 10, 10 }, Patas2 = { 0, -10, 4 }, Patas3 = { -14, -24, 4 } },
			{ 0.52, Cuerpo = { 0, 0, 0, 4, 0, 0 }, Cabeza = { 4, 0, 0 }, Gaster = { 6, 0, 0 }, Mandibulas = 90, Antenas = { 50, 0, 0 }, Patas1 = { 0, 16, 16 }, Patas2 = { 0, -16, 8 }, Patas3 = { -12, -32, 2 } },
			{ 0.82, Cuerpo = { 0, 0, 0, -10, 0, 0 }, Cabeza = { 9, 0, 0 }, Gaster = { -6, 0, 0 }, Mandibulas = 90, Antenas = { 40, 0, 0 }, Patas1 = { 0, 12, 4 }, Patas2 = { 0, 0, 0 }, Patas3 = { -6, -12, 0 } },
		},
		-- cayó sin atinar: amortigua y cierra las pinzas
		cae = {
			suave = true, entra = 0.07,
			{ 0, Cuerpo = { 0, -0.35, 0, -4, 0, 0 }, Mandibulas = 90, Antenas = { 20, 0, 0 }, Patas = { 0, 0, 10 } },
			{ 0.1, Cuerpo = { 0, -0.5, -0.2, -2, 0, 0 }, Cabeza = { 5, 0, 0 }, Gaster = { -8, 0, 0 }, Mandibulas = 70, Patas = { 0, 0, 14 } },
			{ 0.24, Cuerpo = { 0, 0.08, 0, 1, 0, 0 }, Mandibulas = 12 },
			{ 0.38 },
		},
		cerron = { { 0, Mandibulas = 90 }, { 0.04, Mandibulas = 0, Cuerpo = { 0, 0.1, -0.9, -8, 0, 0 }, Cabeza = { -8, 0, 0 }, Patas1 = { 9, 0, 4 } }, { 0.15, Mandibulas = 6, Cuerpo = { 0, 0.5, 0.8, 16, 0, 0 }, Cabeza = { 16, 0, 0 }, Antenas = { 40, 0, 0 }, Patas1 = { 20, 0, 0 }, Patas3 = { -14, 0, 6 } }, { 0.5 } },
	},
	fx = {
		-- las dos pinzas barren el aire y chocan en medio
		chasquido = function(C, p)
			local r = C.raiz(p.modelo)
			if not r then return end
			local s = p.modelo:GetAttribute("Escala") or 1
			local base = r.CFrame * CFrame.new(0, 0.15 * s, -3.2 * s)
			for lado = -1, 1, 2 do
				for i = 1, 7 do
					local a = lado * math.rad(88 - i * 12)
					local q = C.pieza({ Size = Vector3.new(0.5, 0.1, 0.9) * s, Color = Color3.fromRGB(240, 225, 195), Transparency = 0.75 - i * 0.07, CFrame = base * CFrame.Angles(0, -a, 0) * CFrame.new(0, 0, -2.3 * s) }, 0.24)
					C.tween(q, 0.22, { Transparency = 1, Size = Vector3.new(0.7, 0.03, 0.2) * s })
				end
			end
			local punta = (base * CFrame.new(0, 0, -2.6 * s)).Position
			for i = 1, 8 do
				local a = i / 8 * math.pi * 2
				local d = r.CFrame:VectorToWorldSpace(Vector3.new(math.cos(a), math.sin(a), 0))
				local q = C.pieza({ Size = Vector3.new(0.14, 0.14, 1) * s, Color = Color3.new(1, 1, 1), CFrame = CFrame.lookAt(punta + d * 0.4 * s, punta + d * 3 * s) }, 0.2)
				C.tween(q, 0.18, { CFrame = q.CFrame * CFrame.new(0, 0, -2 * s), Size = Vector3.new(0.04, 0.04, 0.3) * s, Transparency = 0.6 })
			end
			C.temblar(p.fuerza or 1, punta)
		end,
	},
	habilidades = {
		{ nombre = "Quijada resorte", texto = "Un brinco hacia donde miras, con las pinzas abiertas. Si encuentra a una enemiga, se cierran: 28 / 38 / 50 y la avienta. A las demás que queden dentro de la boca, la mitad. Recarga 9 s si atina y 7 s si falla. La Supermajor hace 25 más si la estrella contra un muro.",
			espera = ATINA, carga = 0.12, ocupa = 1.15, mueve = true, pose = "brinco", rango = 34,
			aviso = function(A, u) A.sonido("aguijon", u, 0.6) end,
			usar = function(A, u, n)
				local presa
				local serie = u.serie
				A.ocupar(u, TARDA + 0.15)
				A.fx("polvo", { pos = A.pies(u), n = 8 })
				A.sonido("cavar", u, 1.4)
				local dir, antes = A.mira(u), A.pos(u)
				A.colar(u, true) -- no se queda parada encima de nadie; los muros sí la paran
				local cae, piso = A.frente(u, LARGO[n]), A.pies(u).Y
				cae = Vector3.new(cae.X, math.min(cae.Y, piso + 6), cae.Z) -- si enfrente hay un muro no se trepa de un brinco: ahí choca
				A.saltar(u, cae, TARDA, nil, ALTO)
				A.durante(u, TARDA + 0.15, 0.03, function()
					presa = enCamino(A, u, antes, dir)
					antes = A.pos(u)
					return presa ~= nil or A.presa(u)
				end)
				if u.serie == serie and not u.agarre then A.separar(u) end
				if not A.viva(u) or u.serie ~= serie then return end
				if not presa or A.presa(u) then
					A.pose(u, if presa or A.presa(u) then nil else "cae")
					return FALLA
				end
				A.mover(u, dir * -16 - Vector3.new(0, 12, 0), 0.2) -- el chasquido la echa para atrás, como a las de verdad
				A.pose(u, "cerron")
				A.fxPropio(u, "chasquido", { modelo = u.modelo, fuerza = 1.2 })
				A.sonido("morder", u, 0.5)
				A.sonido("golpe", presa, 0.6)
				A.fx("estallido", { pos = A.pos(presa), color = MARFIL, n = 10, fuerza = 26, tam = 0.4 })
				local otras = enBoca(A, u, dir, presa)
				A.danar(u, presa, DANO[n], "¡CHASQUIDO!", { empuje = 0 })
				for _, v in otras do A.danar(u, v, DANO[n] * PARTE, "¡CHASQUIDO!", { empuje = 0 }) end
				if A.aventar(u, presa, dir, LANZA[n], 26, 0.35) and n == 3 then estrellar(A, u, presa, dir) end
				return ATINA
			end },
	},
}
