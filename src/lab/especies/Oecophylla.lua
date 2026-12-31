-- Hormiga tejedora: arbórea, zancuda y canela con el abdomen verde. Frena enemigas con la seda de sus larvas.
local CANELA, CLARO, QUEMADO, PUNTA = 0xA65A34, 0xC98F5E, 0x7C3D20, 0x3A170B
local VERDE, LIMA, MUSGO, OJO = 0x79B23A, 0xC3DB72, 0x4E8428, 0x140D0A
local CREMA, HUESO, AMBAR = 0xF3E8C8, 0xE2D2A4, 0xB9803F
local SEDA = Color3.fromRGB(245, 243, 230)
-- por forma: Soldado, Major, Supermajor
local DANO, LENTA = { 14, 20, 28 }, { 2, 2.5, 3 } -- y segundos que la deja lenta
local FRENO = 0.5 -- cuánto le baja la velocidad (0.5 = camina a la mitad)
local REPITE, FRENO_REPITE = 4, 0.25 -- si otra seda le cae antes de que pasen estos segundos libre, solo la frena esto
local CARGA = 0.3 -- segundos antes de que salga
local ALCANCE, VELOCIDAD = 46, 143
local GROSOR = { 2, 2.5, 3 } -- a cuántos studs del centro del tiro pega. La madeja de la punta se dibuja de ese ancho
local HEBRA = { 0.5, 0.65, 0.8 } -- lo grueso del hilo que se ve
local BOT = { vel = 85 } -- las bots apuntan solas: su tiro sigue igual de lento, para poder esquivarlo

local base = {
		-- tórax delgado, con cintura de silla de montar
		{ "Torax", "caja", 0.74, 0.68, 0.86, 0, 2.42, -0.72, CANELA },
		{ "Torax", "caja", 0.56, 0.22, 0.7, 0, 2.76, -0.7, CLARO },
		{ "Torax", "caja", 0.34, 0.36, 0.56, 0, 2.46, -1.3, QUEMADO },
		{ "Torax", "caja", 0.36, 0.36, 0.66, 0, 2.28, -0.05, QUEMADO },
		{ "Torax", "caja", 0.6, 0.6, 0.78, 0, 2.38, 0.55, CANELA },
		{ "Torax", "caja", 0.46, 0.2, 0.6, 0, 2.7, 0.52, CLARO, rx = 8 },
		{ "Torax", "caja", 0.33, 0.10, 0.26, 0, 2.48, 0.18, MUSGO },
		-- pecíolo larguísimo y bajo
		{ "Torax", "caja", 0.22, 0.24, 1.1, 0, 2.2, 1.35, QUEMADO },
		{ "Torax", "caja", 0.34, 0.32, 0.42, 0, 2.28, 1.5, MUSGO },
		-- cabeza ancha atrás y angosta adelante, ojos grandes
		{ "Cabeza", "caja", 1.32, 0.8, 0.62, 0, 2.6, -2.0, CANELA },
		{ "Cabeza", "caja", 1.1, 0.82, 0.7, 0, 2.58, -2.45, CANELA },
		{ "Cabeza", "caja", 0.78, 0.66, 0.4, 0, 2.5, -2.88, CLARO },
		{ "Cabeza", "caja", 0.8, 0.2, 0.86, 0, 3.0, -2.2, CLARO },
		{ "Cabeza", "caja", 0.42, 0.42, 0.26, 0.42, 2.56, -1.72, QUEMADO, esp = true },
		{ "Cabeza", "caja", 0.24, 0.46, 0.52, 0.55, 2.76, -2.46, OJO, esp = true },
		{ "Cabeza", "caja", 0.06, 0.1, 0.12, 0.666, 2.85, -2.56, 0xD5DF9C, esp = true },
		-- mandíbulas largas de cizalla que se cruzan
		{ "MandibulaD", "linea", 0.3, 2.42, -2.95, 0.58, 2.36, -3.45, 0.24, QUEMADO, esp = true },
		{ "MandibulaD", "linea", 0.58, 2.36, -3.45, 0.1, 2.32, -4.0, 0.18, PUNTA, esp = true },
		{ "MandibulaD", "linea", 0.46, 2.35, -3.5, 0.2, 2.33, -3.55, 0.13, PUNTA, esp = true },
		-- antenas larguísimas
		{ "AntenaD", "linea", 0.26, 2.85, -2.75, 1.25, 4.0, -3.2, 0.12, QUEMADO, esp = true },
		{ "AntenaD", "linea", 1.25, 4.0, -3.2, 1.7, 3.2, -5.0, 0.1, CLARO, esp = true },
		{ "AntenaD", "linea", 1.7, 3.2, -5.0, 1.72, 3.08, -5.23, 0.12, VERDE, esp = true },
		-- abdomen chico, verde manzana, levantado
		{ "Gaster", "caja", 0.7, 0.62, 0.5, 0, 2.4, 2.1, MUSGO, rx = -14 },
		{ "Gaster", "caja", 1.12, 1.0, 0.72, 0, 2.56, 2.58, VERDE, rx = -14 },
		{ "Gaster", "caja", 1.16, 1.04, 0.12, 0, 2.5, 2.3, LIMA, rx = -14 },
		{ "Gaster", "caja", 0.78, 0.2, 0.7, 0, 3.12, 2.72, LIMA, rx = -14 },
		{ "Cola", "caja", 0.74, 0.2, 0.6, 0, 3.32, 3.32, LIMA, rx = -14 },
		{ "Cola", "caja", 1.18, 1.06, 0.66, 0, 2.74, 3.2, VERDE, rx = -14 },
		{ "Cola", "caja", 1.22, 1.1, 0.12, 0, 2.66, 2.93, LIMA, rx = -14 },
		{ "Cola", "caja", 0.9, 0.8, 0.44, 0, 2.88, 3.68, MUSGO, rx = -14 },
		{ "Cola", "caja", 0.94, 0.84, 0.1, 0, 2.82, 3.52, LIMA, rx = -14 },
		{ "Cola", "caja", 0.42, 0.38, 0.3, 0, 2.96, 3.98, LIMA, rx = -14 },
		-- patas de zancuda: fémur, tibia y tarso
		{ "PataD1", "linea", 0.32, 2.25, -0.9, 1.6, 3.55, -2.0, 0.22, CANELA, esp = true },
		{ "PataD1", "linea", 1.6, 3.55, -2.0, 2.65, 1.2, -3.1, 0.15, CLARO, esp = true },
		{ "PataD1", "linea", 2.65, 1.2, -3.1, 3.05, 0.1, -3.7, 0.12, QUEMADO, esp = true },
		{ "PataD2", "linea", 0.32, 2.25, 0.0, 1.85, 3.65, -0.1, 0.22, CANELA, esp = true },
		{ "PataD2", "linea", 1.85, 3.65, -0.1, 3.1, 1.2, -0.1, 0.15, CLARO, esp = true },
		{ "PataD2", "linea", 3.1, 1.2, -0.1, 3.65, 0.1, -0.2, 0.12, QUEMADO, esp = true },
		{ "PataD3", "linea", 0.32, 2.25, 0.65, 1.65, 3.7, 1.8, 0.22, CANELA, esp = true },
		{ "PataD3", "linea", 1.65, 3.7, 1.8, 2.75, 1.2, 3.1, 0.15, CLARO, esp = true },
		{ "PataD3", "linea", 2.75, 1.2, 3.1, 3.2, 0.1, 3.8, 0.12, QUEMADO, esp = true },
		}
-- Versión de bolsillo de Crias.Larva: pliegues crema en curva y boca ámbar.
local cria = {
	{ "Larva","caja",0.34,0.22,0.31,0,2.31,-3.62,CREMA },
	{ "Larva","caja",0.46,0.21,0.42,0,2.16,-3.69,HUESO },
	{ "Larva","caja",0.57,0.23,0.48,0,1.98,-3.71,CREMA },
	{ "Larva","caja",0.62,0.24,0.54,0,1.78,-3.64,0xD9E3AB,rx=-23 },
	{ "Larva","caja",0.53,0.24,0.47,0,1.61,-3.51,CREMA,rx=-38 },
	{ "Larva","caja",0.41,0.21,0.36,0,1.47,-3.35,HUESO,rx=-48 },
	{ "Larva","caja",0.28,0.26,0.26,0,1.32,-3.24,AMBAR },
	{ "Larva","caja",0.13,0.12,0.15,0,1.17,-3.15,0x825136 },
}
-- Reposo bajo la parte delantera del tórax. El extremo posterior es el pivote.
for _, p in cria do
	local a = math.rad(-65)
	local y,z = p[7]-2.35,p[8]+3.6
	p[7],p[8] = 2.03+y*math.cos(a)-z*math.sin(a), -2.18+y*math.sin(a)+z*math.cos(a)
	p.rx = (p.rx or 0)-65
end
local modelos = {}
for forma, ancho in {0.76,0.94,1.12,1.30} do
	local lista = {}
	for _, original in base do
		local p = table.clone(original)
		if p[1]=="Gaster" or p[1]=="Cola" then p[3] *= ancho end
		if p[1]:match("^Pata") then
			local paso = ({0.77,0.94,1.055,1.14})[forma]
			local rodilla = ({3.03,3.51,3.97,4.41})[forma]
			-- Se abren los arcos sin mover la cadera ni los pies en vertical.
			for j=3,6,3 do
				if p[j]>0.4 then
					p[j] *= paso
					p[j+2] *= paso
					if p[j+1]>3 then
						p[j+1] = rodilla + (if p[1]=="PataD1" then 0.17 elseif p[1]=="PataD2" then -0.24 else 0.02)
						p[j] *= 1.08
					elseif p[j+1]>0.5 then
						p[j] *= 1.055
						p[j+1] = 0.86
					else
						p[j+2] *= 0.945
					end
				end
			end
			p[9] *= ancho
		elseif p[1]=="AntenaD" then
			local abanico = ({0.77,1,1.15,1.32})[forma]
			for j=3,6,3 do
				p[j+2] = -2.75 + (p[j+2]+2.75)*abanico
			end
		end
		table.insert(lista,p)
	end
	if forma>1 then
		for _, p in cria do table.insert(lista,p) end
	end
	modelos[forma]=lista
end
-- Una sola red por víctima, incluso si dos tejedoras aciertan seguidas.
local redes = setmetatable({}, {__mode="k"})
local nudos={
	{"PataI1",-1.9,-1.35},{"PataD1",1.9,-1.35},
	{"PataI2",-2.1,0},{"PataD2",2.1,0},
	{"PataI3",-1.9,1.35},{"PataD3",1.9,1.35},
}
local tiros = setmetatable({}, {__mode="k"})
local function hilo(C,dura)
	return C.pieza({Size=Vector3.one*0.05,Color=SEDA,Transparency=1},dura)
end
local function tender(q,a,b,g,alfa)
	local largo=(b-a).Magnitude
	if largo<0.02 then q.Transparency=1 return end
	q.Size=Vector3.new(g,g,largo)
	q.CFrame=CFrame.lookAt((a+b)/2,b)
	q.Transparency=alfa
end
return {
	nombre = "Hormiga tejedora", cientifico = "Oecophylla smaragdina", rol = "Control",
	lema = "Un hilo de seda en las patas y caminas a la mitad.",
	real = "Vive en los árboles, dentro de hojas vivas. Las obreras se agarran de la cintura unas a otras y hacen cadenas para doblar la hoja. Luego la cosen moviendo a sus larvas de un lado a otro, porque solo ellas sueltan seda.",
	stats = { vida = 0.96, dano = 1.04, velocidad = 1.15, alcance = 1.1, escala = 0.98 },
	salto = 1.3,
	crece = { Cabeza = { 0.79, 1, 1.07, 1.14 }, MandibulaD = { 0.95, 1, 1.08, 1.15 } },
	articulaciones = {
		Cabeza = { 0, 2.5, -1.45 }, Gaster = { 0, 2.3, 1.95 }, Cola = { 0, 2.62, 2.95 },
		MandibulaD = { 0.3, 2.42, -2.95 }, AntenaD = { 0.26, 2.85, -2.75 }, Larva = { 0, 2.03, -2.18 },
	},
	padres = { Larva = "Cabeza" },
	modelo = modelos[2], modelosPorForma = modelos,
	poses = {
		tejer = {
			-- La larva acompaña las puntadas de la cabeza. Las patas mantienen la marcha.
			{ 0 },
			{ 0.1, Cabeza={4,30,0}, Larva={0,0.3,-1.42,135,20,0}, Cuerpo={0,0.15,0.2,6,0,0}, Mandibulas=6, Gaster={0,0,0} },
			{ 0.21, Cabeza={4,-30,0}, Larva={0,0.3,-1.42,135,-20,0}, Cuerpo={0,0.2,0.3,8,0,0}, Mandibulas=6, Gaster={0,0,0} },
			{ 0.34, Cabeza={26,12,0}, Larva={0,0.3,-1.42,141,0,0}, Cuerpo={0,0.4,0.8,16,0,0}, Mandibulas=0, Gaster={-25,0,0} },
			{ 0.45, Cabeza={-14,0,0}, Larva={0,0.3,-1.42,189,0,0}, Cuerpo={0,-0.2,-1,-8,0,0}, Mandibulas=0, Gaster={12,0,0} },
			{ 0.53, Cabeza={-12.544,0,0}, Larva={0,0.3,-1.42,189,0,0}, Cuerpo={0,-0.1792,-0.896,-7.168,0,0}, Mandibulas=0, Gaster={10.752,0,0} },
			{ 0.65, Cabeza={-7,0,0}, Larva={0,0,0,0,0,0}, Cuerpo={0,-0.1,-0.5,-4,0,0}, Mandibulas=0, Gaster={6,0,0} },
			{ 0.85 },
		},
	},
	habilidades = {
		{ nombre = "Lazo de seda", texto = "Mueve la larva de lado a lado, se alza y dispara una madeja de seda recta hacia donde ve tu cámara, hasta 46 pasos: 14 / 20 / 28, y deja a la primera que toque caminando a la mitad de velocidad por 2 / 2.5 / 3 s. No la paraliza: puede moverse, morder y usar su habilidad.",
			espera = 8, carga = CARGA, cargaBot = 0.45, apunta = true, rango = 41,
			aviso = function(A, u)
				A.apuntar(u, 0.4, 720)
				A.pose(u, "tejer", if u.jugador then 1.5 else 1)
				A.sonido("alas", u, 1.4)
				A.fxSolo(u, "franja", { modelo = u.modelo, g = GROSOR[u.forma - 1] })
			end,
			usar = function(A, u, n)
				local e = A.escala(u)
				local dir = A.alPiso(u, A.punteria(u))
				local desde = A.pos(u) + dir * 3 * e + Vector3.new(0, 0.3 * e, 0)
				A.sonido("siseo", u, 2.4)
				local vel = if u.jugador then VELOCIDAD else BOT.vel
				A.fxPropio(u,"puntada",{a=u.modelo,desde=desde,dir=dir,vel=vel,n=n})
				A.tirar(u, { desde = desde, dir = dir, g = 0, vel = vel, radio = GROSOR[n], dura = ALCANCE / vel, color = SEDA, tam = 0.06, rastro = false,
					alCaer = function(pos) A.fxPropio(u,"cortar",{a=u.modelo, pos=pos}) end,
					alPegar = function(v)
						A.fxPropio(u, "hebra", { a = u.modelo, b = v.modelo })
						A.sonido("alas", v, 1.9)
						A.danar(u, v, DANO[n], "SEDA", { empuje = 0 })
						-- a la reina y a los pulgones, que no caminan, no hay qué frenarles
						local repetida = os.clock() < (v.mem.seda or 0)
						if v.fija or not A.estado(v, "lenta", LENTA[n], if repetida then FRENO_REPITE else FRENO, u) then return end
						v.mem.seda = os.clock() + LENTA[n] + REPITE
						A.fxPropio(u, "madeja", { modelo = v.modelo, dura = LENTA[n] })
					end })
			end },
	},
	fx = {
		-- hasta dónde llega la madeja y qué tan ancho pega, solo para quien la juega
		franja = function(C, p)
			C.franja({ modelo = p.modelo, largo = ALCANCE, ancho = 2 * p.g, desde = 3 * (p.modelo:GetAttribute("Escala") or 1), color = SEDA, carga = CARGA, dura = CARGA })
		end,
		puntada = function(C,p)
			if not p.a or not p.a.Parent then return end
			local boca
			for _, parte in p.a:GetChildren() do
				if parte:GetAttribute("Grupo")=="Larva" and parte.Color==Color3.fromRGB(130,81,54) then
					boca=parte
					break
				end
			end
			if not boca then return end
			local vuelo = {}
			tiros[p.a]=vuelo
			local tiempo = ALCANCE/p.vel
			local total = tiempo+0.55
			local g, radio = HEBRA[p.n] or HEBRA[1], GROSOR[p.n] or GROSOR[1]
			local q = hilo(C,total+0.1)
			local cuentas, madeja = {}, {}
			for i=1,6 do cuentas[i]=hilo(C,total+0.1) end
			for i=1,9 do -- una al centro y ocho alrededor: el ancho que de verdad pega
				local x=hilo(C,total+0.1)
				x.Color=SEDA:Lerp(Color3.fromRGB(196,190,176),i%3*0.22)
				madeja[i]=x
			end
			local plano = CFrame.lookAt(Vector3.zero,p.dir)
			local inicio = boca.Position
			C.cuadros(total,function(k)
				local t=k*total
				local punta=p.desde+p.dir*math.min(t*p.vel,ALCANCE)
				if vuelo.r and vuelo.r.Parent then
					punta=vuelo.r.Position-Vector3.yAxis*vuelo.h
				elseif vuelo.pos then punta=vuelo.pos end
				local avance=math.clamp((t-0.04)/0.21,0,1)
				local fin=math.clamp((t-(vuelo.fin or tiempo))/0.16,0,1)
				local salida=if boca.Parent and t<0.08 then boca.Position else inicio
				if t<0.08 then inicio=salida end
				local desde=salida:Lerp(punta,math.max(avance*0.68,fin))
				-- la madeja: gira en la punta y, si pegó, se embarra y se escurre
				local pego = vuelo.r or vuelo.pos
				local golpe = if pego then math.clamp((t-vuelo.fin)/0.45,0,1) else 0
				local alfa = if pego then golpe^2 else fin
				local abre = math.clamp(t/0.12,0.25,1)*(1+0.35*math.min(1,golpe*4))
				local delante = (punta-salida):Dot(p.dir)>0
				for i,x in madeja do
					local a=i/8*math.pi*2+math.min(t,vuelo.fin or t)*9
					local r=if i==9 then 0 else (radio-g*0.6)*abre*(if i%2==0 then 1 else 0.72)
					x.Size=Vector3.one*g*(if i==9 then 2.2 else 1.5)*(1-0.5*golpe)
					x.CFrame=plano*CFrame.Angles(0,0,a)+punta+plano:VectorToWorldSpace(Vector3.new(math.cos(a)*r,math.sin(a)*r,0))-Vector3.yAxis*golpe*golpe*1.4
					x.Transparency=if delante then alfa else 1
				end
				if not delante or fin>=1 then
					q.Transparency=1
					for _,x in cuentas do x.Transparency=1 end
					return
				end
				tender(q,desde,punta,g*(1-0.5*fin),fin)
				for i,x in cuentas do
					x.Size=Vector3.one*g*(if i%2==0 then 1.7 else 1.4)*(1-0.5*fin)
					x.CFrame=plano*CFrame.Angles(0,0,i*0.7)+desde:Lerp(punta,i/7)
					x.Transparency=fin
				end
			end,function()
				q:Destroy()
				for _,x in cuentas do x:Destroy() end
				for _,x in madeja do x:Destroy() end
				if tiros[p.a]==vuelo then tiros[p.a]=nil end
			end)
			vuelo.t0=os.clock()
		end,
		cortar = function(_,p)
			local v=tiros[p.a]
			if v then v.pos,v.fin=p.pos,os.clock()-v.t0 end
		end,
		hebra = function(C,p)
			local v=tiros[p.a]
			local r=C.raiz(p.b)
			if not v or not r then return end
			v.r,v.h,v.fin=r,0.54*(p.b:GetAttribute("Escala") or 1),os.clock()-v.t0
		end,
		madeja = function(C,p)
			local modelo=p.modelo
			local r=C.raiz(modelo)
			if not r then return end
			local s=modelo:GetAttribute("Escala") or 1
			local patas, cubos = {}, {}
			local anteriores=redes[modelo]
			if anteriores then anteriores() end
			-- Segundo tramo de cada pata. Su orientación sigue la zancada.
			local vistos={}
			local torax, partes = nil, {}
			for _, parte in modelo:GetChildren() do
				local g=parte:GetAttribute("Grupo")
				if g=="Torax" then
					torax=torax or parte
					table.insert(partes,parte)
				elseif g and g:match("^Pata[DI][123]$") then
					vistos[g]=(vistos[g] or 0)+1
					if vistos[g]==2 then patas[g]=parte end
				end
			end
			local function punto(i)
				local v=nudos[i]
				local pata=patas[v[1]]
				if pata and pata.Parent then
					local eje=pata.CFrame.LookVector
					if eje.Y>0 then eje=-eje end
					return pata.Position+eje*pata.Size.Z*0.30
				end
				return r.CFrame*Vector3.new(v[2]*s,-0.76*s,v[3]*s)
			end
			-- Dos vueltas de cubitos, ajustadas al tórax de la víctima.
			local marco = torax or r
			local alto, ancho, bajo = 0.39*s, 0.43*s, -0.28*s
			for _, parte in partes do
				local puntoLocal=marco.CFrame:PointToObjectSpace(parte.Position)
				if math.abs(puntoLocal.Z)<0.86*s then
					alto=math.max(alto,puntoLocal.Y+parte.Size.Y/2)
					ancho=math.max(ancho,math.abs(puntoLocal.X)+parte.Size.X/2)
					bajo=math.min(bajo,puntoLocal.Y-parte.Size.Y/2)
				end
			end
			local activa=true
			local function soltar()
				if not activa then return end
				activa=false
				if redes[modelo]==soltar then redes[modelo]=nil end
				for _,x in cubos do x.q:Destroy() end
			end
			redes[modelo]=soltar
			local centro, medio = (alto+bajo)/2, (alto-bajo)/2
			local function nuevo(x, lado)
				x.lado, x.i = lado*s*C.azar:NextNumber(0.85,1.15), #cubos
				x.q = C.pieza({Size=Vector3.one*0.05,Color=SEDA:Lerp(Color3.fromRGB(196,190,176),#cubos%3*0.22),Transparency=1},p.dura+0.2)
				table.insert(cubos,x)
			end
			for vuelta=0,1 do -- dos cinchos: uno adelante y otro atrás, un poco de lado
				for n=0,13 do nuevo({a=n/14*math.pi*2+vuelta*0.22, z=(vuelta*1.05-0.45)*s, tuerce=(if vuelta==0 then 0.2 else -0.2)*s},0.27) end
			end
			for n=1,6 do nuevo({pata=n},0.34) end
			C.cuadros(p.dura,function(k)
				if not activa then return end
				if not r.Parent or not marco.Parent or (k>0.1 and not (modelo:GetAttribute("Estados") or ""):find("lenta")) then soltar() return end
				local t, queda = k*p.dura, (1-k)*p.dura
				for _,x in cubos do
					local entra=math.clamp((t-x.i*0.011)/0.26,0,1)
					local sale=1-math.clamp((queda-x.i%5*0.03)/0.2,0,1)
					local lejos=(1-entra)^2
					local pos
					if x.pata then
						pos=punto(x.pata)+Vector3.yAxis*lejos*1.6*s
					else
						-- llega girando desde afuera y se aprieta contra el cuerpo
						local a=x.a-lejos*4.2
						local ca,sa=math.cos(a),math.sin(a)
						local orilla=1/math.max(math.abs(ca)/(ancho+0.05*s),math.abs(sa)/(medio+0.05*s))+lejos*2.2*s
						pos=marco.CFrame*Vector3.new(ca*orilla,centro+sa*orilla,x.z+ca*x.tuerce)
					end
					x.q.Size=Vector3.one*x.lado*(0.35+0.65*entra)*(1-0.6*sale)
					x.q.CFrame=marco.CFrame.Rotation+(pos-Vector3.yAxis*sale*sale*1.2*s)
					x.q.Transparency=if entra<=0 then 1 else sale*0.8
				end
			end,soltar)
		end,
	},
}
