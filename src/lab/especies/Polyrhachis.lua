-- Hormiga espinosa dorada: por detrás y por los lados es un puercoespín; de frente se le puede morder.
local NEGRO, CARBON, PARDO, HUESO = 0x18161A, 0x2A2629, 0x40281F, 0xCDB07A
local ORO, ORO2, ORO3, MIEL = 0xB0802B, 0xC39741, 0x805321, 0xF6DA86
-- la rodada, por forma: Soldado, Major, Supermajor
local DURA = 4.5 -- segundos
local VEL, GIRO = { 46, 44, 42 }, { 230, 195, 160 } -- studs por segundo, y grados por segundo que alcanza a girar a toda velocidad (más lenta gira más cerrado; lo lleva LabCliente)
local DANO, EMPUJE = { 16, 22, 30 }, { 28, 32, 40 }
local VECES, OTRA = 2, 1.2 -- golpes que le caben a cada enemiga en una rodada, y segundos entre uno y otro
local DURA_BOLA = 0.5 -- parte del daño que recibe mientras rueda
local GRADUAL = 0.8 -- lo que tarda en agarrar vuelo; arranca a 35 % de su velocidad

-- de 1 (enfrente) a -1 (atrás): de qué lado de u está "otra"
local function lado(A, u, otra)
	local d = A.plano(A.pos(otra) - A.pos(u))
	return if d.Magnitude < 0.1 then 1 else d.Unit:Dot(A.mira(u))
end

-- Perfil negro, reflejos de oro viejo y espinas cortas dirigidas hacia atrás.
local function variante(i)
	local m={}
	local function caja(g,x,y,z,u,v,w,c,par)
		table.insert(m,{g,"caja",x,y,z,u,v,w,c,esp=par})
	end
	local function par(g,x,y,z,u,v,w,d,c)
		table.insert(m,{g,"linea",x,y,z,u,v,w,d,c,esp=true})
	end
	local a=({0.8,0.98,1.1,1.22})[i]
	local h=({0.83,1,1.13,1.25})[i]
	local p=({0.36,0.61,0.83,1.04})[i]
	local f=({0.82,0.96,1.06,1.15})[i]
	local T,H="Torax","Cabeza"
	caja(T,1.02*a,0.78,1.72,0,1.85,0,NEGRO)
	caja(T,1.26*a,0.54,1.34,0,2.15,-0.06,CARBON)
	caja(T,0.94*a,0.18,1.06,0,2.48,-0.08,CARBON)
	caja(T,0.7*a,0.12,0.82,0,2.6,-0.1,ORO3)
	caja(T,0.51,0.44,0.58,0,1.83,-0.98,CARBON)
	caja(T,0.33,0.32,0.85,0,1.68,1.16,NEGRO)
	caja(T,0.58*a,0.56,0.27,0,1.84,1.19,PARDO)
	-- Cada par conserva la curva de la casta grande.
	for j,v in {
		{0.46,2.15,-0.5, 0.41,0.46,-0.27, 0.6,0.58,-0.8},
		{0.36,2.15,0.54, 0.49,1.04,0.43, 0.76,1.4,1.28},
		{0.23,1.95,1.2, 0.88,0.51,0.32, 1.06,0.54,1.32}
	} do
		local x,y,z=v[1]*a,v[2],v[3]
		local u,b,w=x+p*v[4],y+p*v[5],z+p*v[6]
		local g="PuaD"..j
		par(g,x,y,z,u,b,w,(j==1 and 0.22 or 0.32)*a,NEGRO)
		local r,t,l=x+p*v[7],y+p*v[8],z+p*v[9]
		local k=0.62
		local X,Y,Z=u+(r-u)*k,b+(t-b)*k,w+(l-w)*k
		par(g,u,b,w,X,Y,Z,(j==1 and 0.14 or 0.19)*a,CARBON)
		par(g,X,Y,Z,r,t,l,0.092*a,HUESO)
	end
	caja(H,1.2*h,0.96*h,1.23,0,1.84,-1.69,0x332C30)
	caja(H,0.92*h,0.21,0.88,0,1.84+0.48*h,-1.6,CARBON)
	caja(H,0.83*h,0.49*h,0.38,0,1.7,-2.32,PARDO)
	caja(H,0.21,0.37,0.39,0.60*h,1.96,-1.94,0x070608,true)
	caja(H,0.064,0.12,0.13,0.60*h+0.102,2.035,-2.01,0xD5BE91,true)
	par("MandibulaD",0.28*h,1.65,-2.3,0.43*h,1.57,-2.75,0.216*h,PARDO)
	par("MandibulaD",0.43*h,1.57,-2.75,0.09,1.56,-2.96,0.157*h,NEGRO)
	par("AntenaD",0.28*h,2.12,-2.1,0.93*h,2.68,-2.51,0.111,CARBON)
	par("AntenaD",0.93*h,2.68,-2.51,1.09*h,2.31,-3.41,0.098,0x895021)
	caja("Gaster",1.26*f,1.01*f,0.55,0,1.76,1.77,ORO3)
	caja("Gaster",1.82*f,1.32*f,1.04,0,1.79,2.36,ORO)
	caja("Gaster",1.39*f,0.25,0.88,0,1.79+0.66*f,2.34,ORO2)
	caja("Cola",1.49*f,1.08*f,0.52,0,1.75,3.07,ORO3)
	caja("Cola",0.94*f,0.69*f,0.35,0,1.72,3.47,NEGRO)
	-- Patas compactas: muslo lleno, pantorrilla y pie. El pie va con la pantorrilla, que se dobla sola al hacerse bola.
	-- cadera z | rodilla x z | tobillo x z | punta x z
	for j,l in {{-0.52,1.3,-1,1.86,-1.58,2.3,-2.04},{0,1.48,0.06,2.16,0.14,2.68,0.22},{0.53,1.36,1.34,1.94,2.14,2.4,2.68}} do
		local x,y,z=l[2],2.2,l[3]
		par("PataD"..j,0.38*a,1.72,l[1],x,y,z,0.25*a,CARBON)
		par("TibiaD"..j,x,y,z,l[4],0.5,l[5],0.15*a,PARDO)
		par("TibiaD"..j,l[4],0.5,l[5],l[6],0.05*a,l[7],0.105*a,NEGRO)
	end
	return m
end
local formas = {variante(1),variante(2),variante(3),variante(4)}
-- La bola gira con el desplazamiento que ya calcula LabCliente.
local function bola(t)
	return {t, Cuerpo={0,0.44,-0.1,0,0,0}, Cabeza={0,-0.03,0.31,-101,0,0},
		Gaster={0,0.14,-0.55,112,0,0}, Cola={66,0,0}, Antenas={-76,0,0},
		Puas={-12,0,-42}, Patas1={0,-21,-76}, Patas2={0,0,-72}, Patas3={0,31,-78},
		Tibias={0,0,-111}}
end
local rodar = { mantiene=true, bola(0) }
local function recoger(t)
	return {t,Cuerpo={0,0.48,0,0,0,0},Cabeza={0,0.02,0.17,-56,0,0},
		Gaster={0,0.25,-0.25,59,0,0},Cola={44,0,0},Antenas={-49,0,0},
		Patas1={0,-11,-29},Patas2={0,0,-27},Patas3={0,15,-30},Tibias={0,0,-82}}
end
local function patas(A,u,ver)
	A.mostrar(u,"Pata",ver)
	A.mostrar(u,"Tibia",ver)
end

return {
	nombre = "Hormiga espinosa dorada", cientifico = "Polyrhachis ammon", rol = "Tanque",
	lema = "Se hace bola y arrolla todo lo que se atraviesa.",
	real = "Es de Australia y su abdomen brilla por un vello dorado. Del tórax y de la cintura le salen espinas largas y curvas que estorban a quien quiera morderla. No tiene aguijón: dobla el abdomen por debajo del cuerpo y rocía ácido fórmico hacia el frente.",
	stats = { vida = 1.08, dano = 0.95, velocidad = 1.04 },
	modelo=formas[2], modelosPorForma=formas,
	padres={TibiaD1="PataD1",TibiaD2="PataD2",TibiaD3="PataD3",TibiaI1="PataI1",TibiaI2="PataI2",TibiaI3="PataI3"},
	articulaciones={Cabeza={0,1.95,-1},Gaster={0,1.75,1.5},Cola={0,1.75,2.8}},
	pasiva = { nombre = "Espinas curvas", texto = "Por la espalda o por los lados está cubierta: no recibe daño extra y quien la muerde se clava 35 % del golpe. Su punto débil es la cara." },
	alRecibir = function(A, u, atacante, n, opc)
		if u.mem.bola then n *= DURA_BOLA end
		if not opc.mordida then return n end
		if lado(A, u, atacante) > 0.4 and not u.mem.bola then return n end
		if opc.porAtras then n /= 1.25 end -- lo mismo que Config.ESPALDA
		A.fxPropio(u, "pinchazo", { modelo = u.modelo, otra = atacante.modelo })
		if not u.mem.bola and os.clock() > (u.usando or 0) + 0.7 then A.pose(u, "erizar") end
		A.danar(u, atacante, n * 0.35, "ESPINAS", { empuje = 0, fijo = true })
		return n
	end,
	poses = {
		rodar = rodar,
		hacerseBola = { suave=true,{0},{0.085,Cuerpo={0,-0.16,0.24,4,0,0},Cabeza={0,0,0,6,0,0},Antenas={-14,0,0},Patas={0,0,9}},recoger(0.21),bola(0.337),bola(0.5),{0.76} },
		-- se abre de golpe y frena con las espinas y las patas clavadas
		desenrollar = { suave=true,entra=0.09,bola(0),recoger(0.12),
			{0.23,Cuerpo={0,-0.23,-0.26,5,0,0},Cabeza={0,0,0,9,0,0},Gaster={0,0,0,-12,0,0},Patas={0,0,11},Mandibulas=18,Antenas={18,0,0}},
			{0.35,Cuerpo={0,0.07,0.07,-2,0,0},Cabeza={0,0,0,-4,0,0},Antenas={-8,0,0}},{0.51} },
		erizar = { { 0 }, { 0.07, Cuerpo = { 0, -0.2, 0, 0, 0, 0 }, Puas = { -20, 0, -22 } }, { 0.35 } },
	},
	fx = {
		-- las puntas que se le clavaron a quien mordió
		pinchazo = function(C, p)
			local a, b = C.raiz(p.modelo), C.raiz(p.otra)
			if not a or not b then return end
			local s = p.modelo:GetAttribute("Escala") or 1
			local d = (b.Position - a.Position) * Vector3.new(1, 0, 1)
			if d.Magnitude < 0.1 then return end
			C.sonido("aguijon", a.Position, 1.3)
			for _ = 1, 5 do
				local desde = a.Position + Vector3.new(C.azar:NextNumber(-0.8, 0.8), C.azar:NextNumber(0.3, 1.8), C.azar:NextNumber(-0.8, 0.8)) * s
				local rumbo = CFrame.lookAt(desde, b.Position + Vector3.new(C.azar:NextNumber(-1, 1), C.azar:NextNumber(0, 1.4), C.azar:NextNumber(-1, 1)))
				local q = C.pieza({ Size = Vector3.new(0.14, 0.14, 1.5) * s, Color = Color3.fromRGB(205, 176, 122), CFrame = rumbo * CFrame.new(0, 0, -0.6 * s) }, 0.24)
				C.tween(q, 0.22, { CFrame = rumbo * CFrame.new(0, 0, -math.min(3 * s, d.Magnitude * 0.8)), Transparency = 1 }, "Back", "Out")
			end
		end,
	},
	-- las patas se esconden dentro de la bola: que nunca se queden así
	alMorir = function(A, u) patas(A,u,true) end,
	habilidades = {
		{ nombre = "Rueda de púas", texto = "Se hace bola y rueda 4.5 s; tú la guías. Arranca despacio y agarra vuelo en 0.8 s. Arrolla enemigas sin frenarse (16 / 22 / 30, hasta 2 veces a cada una), atraviesa aliadas y solo la paran los muros. Mientras rueda no muerde y recibe la mitad del daño. La Supermajor empuja más, pero gira peor.",
			espera = 8, carga = 0.35, ocupa = DURA + 0.5, mueve = true, pose = "hacerseBola", rango = 26,
			cuando = function(A, u) return u.blanco ~= nil and (A.pos(u.blanco) - A.pos(u)).Magnitude > 6 end,
			aviso = function(A, u)
				A.sonido("cavar", u, 0.8)
				A.fx("polvo", { pos = A.pies(u), n = 6 })
			end,
			usar = function(A, u, n)
				local s, vel, serie = A.escala(u), VEL[n], u.serie
				local t0, van, desde, polvo = os.clock(), {}, {}, 0
				local rumbo = A.mira(u)
				local antes, trabada = A.pos(u), 0
				u.mem.bola = true
				A.ocupar(u, DURA + 0.3)
				A.colar(u, true)
				patas(A,u,false)
				A.pose(u, "rodar")
				A.sonido("romper", u, 0.8)
				A.estado(u, "rodando", DURA + 0.2, vel * 0.35, u)
				u.modelo:SetAttribute("Rodando", GIRO[n]) -- desde aquí la dirige LabCliente
				while os.clock() - t0 < DURA do
					local t = os.clock() - t0
					A.estado(u, "rodando", DURA + 0.2 - t, vel * math.min(1, 0.35 + 0.65 * t / GRADUAL), u)
					if u.jugador then rumbo = A.mira(u) else
						-- la bot apunta al salir y se sigue derecho
						if u.blanco and A.viva(u.blanco) and t < 0.35 then rumbo = A.plano(A.pos(u.blanco) - A.pos(u)).Unit end
						u.movidaHasta = os.clock() + 0.2
						u.hum:MoveTo(A.pos(u) + rumbo * 30)
					end
					for _, v in A.enemigos(u, A.pos(u) + rumbo * 1.2 * s, 2.2 * s + 1) do
						if (van[v] or 0) < VECES and t >= (desde[v] or 0) then
							van[v], desde[v] = (van[v] or 0) + 1, t + OTRA
							local derecha = Vector3.new(-rumbo.Z, 0, rumbo.X)
							local costado = if A.plano(A.pos(v) - A.pos(u)):Dot(derecha) < 0 then -1 else 1
							A.danar(u, v, DANO[n], "RODADA", { empuje = 0 })
							A.aventar(u, v, (rumbo + derecha * costado * 1.4).Unit, EMPUJE[n], 18)
							A.sonido("aguijon", v, 0.8)
						end
					end
					if t >= polvo then
						polvo = t + 0.22
						A.fx("polvo", { pos = A.pies(u), n = 4 })
					end
					if not A.esperar(u, 0.05) or A.presa(u) then break end
					-- un muro: enfrente y ya sin avanzar
					local paso = A.plano(A.pos(u) - antes).Magnitude
					antes = A.pos(u)
					trabada = if t > 0.3 and paso < 0.4 and A.muro(u, rumbo, 3 * s) then trabada + 1 else 0
					if trabada >= 4 then break end
				end
				if u.serie ~= serie then return end
				u.mem.bola = nil
				u.modelo:SetAttribute("Rodando", nil)
				A.quitar(u, "rodando")
				patas(A,u,true)
				if not A.viva(u) then return end
				if not u.agarre then A.separar(u) end
				A.pose(u, "desenrollar")
				A.fx("polvo", { pos = A.frente(u, 2 * s), n = 12, fuerza = 18 })
				A.sonido("caida", u, 0.8)
				u.proxima = os.clock() + 0.2
			end },
	},
}
