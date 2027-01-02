-- Carebara diversa: la gigante con sus hermanitas montadas. Las lanza, las llama de regreso y aplana el camino.
local CAOBA, VINO, NEGRO, BRILLO, PATA, OSCURO = 0x6A2B17, 0x4A1C10, 0x24100B, 0x8A4024, 0x7A3A20, 0x1A0C09
local MIEL, MIELC, MIELO = 0xCA9958, 0xE5C58B, 0x925C32
local C_CHICA, C_TIERRA = Color3.fromRGB(227, 154, 60), Color3.fromRGB(112, 82, 54)
-- AJUSTE: cuántas obreras la acompañan en total (montadas + abajo) por forma: obrera, soldado, major, supermajor. De 0 a 6, que son las del modelo
local CUPO = { 0, 1, 2, 3 }

local function afuera(A, u)
	local r = {}
	for _, x in u.crias or {} do if A.viva(x) then table.insert(r, x) end end
	return r
end
-- enseña en el lomo las que hay arriba
local function acomodar(A, u)
	for i = 1, 6 do A.mostrar(u, "Montada" .. i, i <= u.mem.arriba) end
	A.recurso(u, "Montadas", u.mem.arriba, CUPO[u.forma], C_CHICA)
end
local function bajar(A, u, pos)
	return A.invocar(u, { pos = pos, escala = 0.52, vida = 26, dano = 5, velocidad = 27, dura = 15, max = CUPO[u.forma] })
end

local molde = {
	-- tórax jorobado con dos espinitas atrás
	{ "Torax", "caja", 1.06, 0.82, 1.7, 0, 1.58, 0, VINO },
	{ "Torax", "caja", 1.26, 0.86, 0.92, 0, 1.86, -0.5, CAOBA, rx = -8 },
	{ "Torax", "caja", 0.8, 0.2, 0.7, 0, 2.3, -0.48, BRILLO },
	{ "Torax", "caja", 0.84, 0.6, 0.66, 0, 1.62, 0.66, VINO, rx = 16 },
	{ "Torax", "linea", 0.24, 1.86, 0.8, 0.34, 2.2, 1.12, 0.12, NEGRO, esp = true },
	{ "Torax", "caja", 0.5, 0.5, 0.5, 0, 1.72, -1.12, NEGRO },
	{ "Torax", "caja", 0.5, 0.74, 0.28, 0, 1.62, 1.14, CAOBA },
	{ "Torax", "caja", 0.56, 0.5, 0.3, 0, 1.5, 1.44, NEGRO },
	-- cabezota cuadrada partida por un surco
	{ "Cabeza", "caja", 1.9, 1.12, 1.32, 0, 1.76, -1.95, CAOBA },
	{ "Cabeza", "caja", 0.92, 1.1, 0.72, 0.52, 1.92, -1.42, CAOBA, rx = 8, esp = true },
	{ "Cabeza", "caja", 0.74, 0.2, 1.24, 0.5, 2.4, -1.9, BRILLO, esp = true },
	{ "Cabeza", "caja", 0.2, 0.1, 1.4, 0, 2.38, -1.9, NEGRO },
	{ "Cabeza", "caja", 1.52, 0.72, 0.42, 0, 1.54, -2.63, VINO },
	{ "Cabeza", "caja", 0.13, 0.205, 0.215, 0.95, 1.9, -2.3, 0x080504, esp = true }, -- ojito
	-- pinzas cortas y gruesas, romas
	{ "MandibulaD", "linea", 0.42, 1.3, -2.75, 0.76, 1.24, -3.2, 0.44, OSCURO, esp = true },
	{ "MandibulaD", "linea", 0.76, 1.24, -3.2, 0.24, 1.2, -3.55, 0.34, OSCURO, esp = true },
	{ "AntenaD", "linea", 0.42, 2.0, -2.75, 1.3, 2.3, -3.0, 0.14, PATA, esp = true },
	{ "AntenaD", "linea", 1.3, 2.3, -3.0, 1.45, 1.6, -3.9, 0.15, PATA, esp = true },
	-- abdomen grande y brilloso
	{ "Gaster", "caja", 1.5, 1.2, 0.7, 0, 1.62, 1.86, VINO },
	{ "Gaster", "caja", 1.96, 1.52, 1.05, 0, 1.72, 2.56, NEGRO },
	{ "Gaster", "caja", 2.0, 1.56, 0.12, 0, 1.72, 2.2, CAOBA },
	{ "Cola", "caja", 1.66, 1.3, 0.66, 0, 1.7, 3.36, NEGRO },
	{ "Cola", "caja", 1.7, 1.34, 0.1, 0, 1.7, 3.1, CAOBA },
	{ "Cola", "caja", 1.0, 0.8, 0.42, 0, 1.66, 3.84, VINO },
	-- patas gruesas de cargadora
	-- patas de tanque: muslo muy gordo, rodilla baja y un pie ancho
	{ "PataD1", "linea", 0.48, 1.5, -0.55, 1.5, 2.05, -1.12, 0.44, PATA, esp = true },
	{ "PataD1", "linea", 1.5, 2.05, -1.12, 2.02, 0.5, -1.68, 0.27, VINO, esp = true },
	{ "PataD1", "linea", 2.02, 0.5, -1.68, 2.48, 0.09, -2.14, 0.2, OSCURO, esp = true },
	{ "PataD2", "linea", 0.48, 1.5, 0.05, 1.62, 2.05, 0.05, 0.44, PATA, esp = true },
	{ "PataD2", "linea", 1.62, 2.05, 0.05, 2.24, 0.5, 0.12, 0.27, VINO, esp = true },
	{ "PataD2", "linea", 2.24, 0.5, 0.12, 2.78, 0.09, 0.18, 0.2, OSCURO, esp = true },
	{ "PataD3", "linea", 0.48, 1.5, 0.6, 1.5, 2.1, 1.28, 0.44, PATA, esp = true },
	{ "PataD3", "linea", 1.5, 2.1, 1.28, 2.06, 0.5, 2.14, 0.27, VINO, esp = true },
	{ "PataD3", "linea", 2.06, 0.5, 2.14, 2.52, 0.09, 2.7, 0.2, OSCURO, esp = true },
	-- hermanitas montadas: cabeza, tórax, panza y dos cruces de patas
	{ "Montada1", "caja", 0.3, 0.26, 0.3, 0.5, 2.74, -2.14, MIELC, ry = 15 },
	{ "Montada1", "caja", 0.2, 0.2, 0.34, 0.42, 2.72, -1.84, MIEL, ry = 15 },
	{ "Montada1", "caja", 0.32, 0.28, 0.38, 0.34, 2.74, -1.5, MIELO, ry = 15 },
	{ "Montada1", "caja", 0.78, 0.07, 0.08, 0.42, 2.63, -1.84, MIELO, ry = 40 },
	{ "Montada1", "caja", 0.78, 0.06, 0.08, 0.42, 2.64, -1.84, MIELO, ry = -12 },
	{ "Montada2", "caja", 0.3, 0.26, 0.3, -0.82, 2.74, -2.08, MIELC, ry = 75 },
	{ "Montada2", "caja", 0.2, 0.2, 0.34, -0.53, 2.72, -2.02, MIEL, ry = 75 },
	{ "Montada2", "caja", 0.32, 0.28, 0.38, -0.2, 2.74, -1.94, MIELO, ry = 75 },
	{ "Montada2", "caja", 0.78, 0.07, 0.08, -0.53, 2.63, -2.02, MIELO, ry = 100 },
	{ "Montada2", "caja", 0.78, 0.06, 0.08, -0.53, 2.64, -2.02, MIELO, ry = 48 },
	{ "Montada3", "caja", 0.3, 0.26, 0.3, 0, 2.6, -0.72, MIELC },
	{ "Montada3", "caja", 0.2, 0.2, 0.34, 0, 2.56, -0.42, MIEL },
	{ "Montada3", "caja", 0.32, 0.28, 0.38, 0, 2.58, -0.06, MIELO },
	{ "Montada3", "caja", 0.8, 0.07, 0.08, 0, 2.46, -0.42, MIELO, ry = 26 },
	{ "Montada3", "caja", 0.8, 0.06, 0.08, 0, 2.47, -0.42, MIELO, ry = -26 },
	{ "Montada4", "caja", 0.3, 0.26, 0.3, 0.6, 2.68, 2.04, MIELC, ry = -20 },
	{ "Montada4", "caja", 0.2, 0.2, 0.34, 0.48, 2.65, 2.34, MIEL, ry = -20 },
	{ "Montada4", "caja", 0.32, 0.28, 0.38, 0.36, 2.67, 2.68, MIELO, ry = -20 },
	{ "Montada4", "caja", 0.8, 0.07, 0.08, 0.48, 2.55, 2.34, MIELO, ry = 6 },
	{ "Montada4", "caja", 0.8, 0.06, 0.08, 0.48, 2.56, 2.34, MIELO, ry = -46 },
	{ "Montada5", "caja", 0.3, 0.26, 0.3, -0.78, 2.68, 2.5, MIELC, ry = 50 },
	{ "Montada5", "caja", 0.2, 0.2, 0.34, -0.55, 2.65, 2.7, MIEL, ry = 50 },
	{ "Montada5", "caja", 0.32, 0.28, 0.38, -0.28, 2.67, 2.92, MIELO, ry = 50 },
	{ "Montada5", "caja", 0.8, 0.07, 0.08, -0.55, 2.55, 2.7, MIELO, ry = 76 },
	{ "Montada5", "caja", 0.8, 0.06, 0.08, -0.55, 2.56, 2.7, MIELO, ry = 24 },
	{ "Montada6", "caja", 0.3, 0.26, 0.3, 0.3, 2.56, 3.2, MIELC, ry = -60 },
	{ "Montada6", "caja", 0.2, 0.2, 0.34, 0.04, 2.53, 3.36, MIEL, ry = -60 },
	{ "Montada6", "caja", 0.32, 0.28, 0.38, -0.26, 2.55, 3.52, MIELO, ry = -60 },
	{ "Montada6", "caja", 0.8, 0.07, 0.08, 0.04, 2.43, 3.36, MIELO, ry = -34 },
}

local modelos = {}
for i = 1, 4 do
	local lista = {}
	local ancho = ({0.76,0.90,0.99,1.05})[i]
	local alto = ({0.80,0.95,1.04,1.12})[i]
	local lomo = ({0.72,0.87,0.98,1.09})[i]
	local grosor = ({0.69,0.90,1.06,1.24})[i]
	for _, pieza in molde do
		local p = table.clone(pieza)
		local g = p[1]
		if p[2]=="linea" and g=="Torax" then
			p[9] *= grosor
		elseif g=="Cabeza" or g=="Torax" or g=="Gaster" or g=="Cola" then
			local cabeza = g=="Cabeza"
			local piso = if cabeza then 1.75 else 1.58
			local factor = if cabeza then alto else lomo
			p[3] *= ancho
			p[6] *= ancho
			p[4] *= factor
			p[7] = piso+(p[7]-piso)*factor
		elseif g:match("^Montada") then
			-- Desplazar la pasajera completa, sin deformarla ni mover el pivote.
			local j = tonumber(g:sub(-1))
			p[8] += if j==1 then -0.18 elseif j==2 then 0.55 else 0
			p[7] += if j<=2 then 0.80*(alto-1)-0.09 else 0.88*(lomo-1)-0.035
		elseif g:match("^Pata") or g=="MandibulaD" then
			p[9] *= grosor
			if g:match('^Pata') then
				for j=3,6,3 do
					if p[j]>1 then p[j] *= 0.7+0.3*ancho end
				end
			end
		end
		if i==1 and not g:match("^Montada") then
			local color = if p[2]=="linea" then 10 else 9
			if p[color]~=0x080504 then
				p[color] = if g=="Cabeza" then MIELC elseif g=="Torax" then MIEL else MIELO
			end
		end
		table.insert(lista, p)
	end
	-- Antenas de las hermanas más visibles. Viajan dentro del mismo grupo.
	for j, centro in {{0.5,2.74,-2.14},{-0.82,2.74,-2.08},{0,2.60,-0.72}} do
		local x,y,z = table.unpack(centro)
		z += if j==1 then -0.18 elseif j==2 then 0.55 else 0
		y += if j<3 then 0.80*(alto-1)-0.09 else 0.88*(lomo-1)-0.035
		for _,lado in {-1,1} do
			local ojoX = if j==2 then x-0.05 else x+lado*0.14
			local ojoZ = if j==2 then z+lado*0.14 else z-0.05
			table.insert(lista,{"Montada"..j,"caja",0.072,0.07,0.072,ojoX,y+0.03,ojoZ,OSCURO})
			local dx = if j==2 then -0.26 else 0.2*lado
			local dz = if j==2 then 0.2*lado else -0.26
			table.insert(lista,{"Montada"..j,"linea",x,y+0.06,z,x+dx,y+0.22,z+dz,0.062,MIELO})
		end
	end
	if i>=3 then
		table.insert(lista,{"Torax","caja",1.18*ancho,0.46*lomo,0.97,0,1.52+0.41*lomo,0.28,CAOBA})
		table.insert(lista,{"Cabeza","caja",0.34*ancho,0.63*alto,0.71,0.84*ancho,1.86,-1.54,VINO,esp=true})
	end
	modelos[i] = lista
end

return {
	nombre = "Hormiga merodeadora", cientifico = "Carebara diversa", rol = "Invocadora",
	lema = "Un tanque con tripulación.",
	real = "Es de las hormigas con mayor diferencia de tamaño entre hermanas: la gigante carga en el lomo a obreras diminutas que viajan montadas. Las chiquitas detienen a la presa entre muchas y las grandes la rematan. Las gigantes también limpian y aplanan los caminos por donde pasa la colonia.",
	stats = { vida = 1.12, dano = 0.88, velocidad = 0.8, espera = 1.25, alcance = 1.25 },
	formas = { { escala = 0.72, vida = 54, velocidad = 29 }, { escala = 1.35 }, { escala = 1.85 }, { escala = 2.6 } },
	crece = {
		Cabeza = { 0.72, 1.05, 1.22, 1.42 }, Gaster = { 1, 1, 1.03, 1.06 },
		Montada1 = { 1, 0.95, 0.82, 0.7 }, Montada2 = { 1, 0.95, 0.82, 0.7 },
	},
	articulaciones = {
		Cabeza = { 0, 1.75, -1.1 }, Gaster = { 0, 1.55, 1.45 }, Cola = { 0, 1.7, 3.15 },
		MandibulaD = { 0.42, 1.3, -2.75 }, AntenaD = { 0.42, 2.0, -2.75 },
		Montada1 = { 0.42, 2.62, -1.8 }, Montada2 = { -0.53, 2.62, -2.0 }, Montada3 = { 0, 2.4, -0.2 },
		Montada4 = { 0.5, 2.7, 2.2 }, Montada5 = { -0.55, 2.7, 2.6 }, Montada6 = { 0.1, 2.5, 3.3 },
	},
	padres = { Montada1 = "Cabeza", Montada2 = "Cabeza", Montada4 = "Gaster", Montada5 = "Gaster", Montada6 = "Cola" },
	modelo = modelos[2],
	modelosPorForma = modelos,
	pasiva = { nombre = "Vigías del lomo", texto = `Te acompañan {CUPO[2]} / {CUPO[3]} / {CUPO[4]} hermanitas. Si alguien te pega por atrás, una se le avienta: ese golpe te duele 35 % menos y la atacante sangra y va lenta 3 s. Si te falta alguna, cada 4 s se sube otra.` },
	alNacer = function(A, u)
		u.mem.arriba = if u.cria then 0 else CUPO[u.forma]
		u.mem.sube = 0
		-- las piezas que no se usan estorban: fuera, para no cargar el juego con cada chiquita
		for _, p in u.modelo:GetChildren() do
			local k = p:GetAttribute("Grupo")
			k = k and tonumber(k:match("^Montada(%d)$"))
			if k and k > (if u.cria then 0 else CUPO[u.forma]) then
				p:Destroy()
			elseif u.forma == 1 and p:GetAttribute("Grupo") then
				p.Color = p.Color:Lerp(C_CHICA, 0.68) -- las obreras son más claras: así se ve que son las mismas del lomo
			end
		end
		if u.mem.arriba > 0 then A.recurso(u, "Montadas", u.mem.arriba, u.mem.arriba, C_CHICA) end
	end,
	alPulso = function(A, u)
		if u.cria and u.amo and not A.viva(u.amo) then -- se van con ella: si no, al renacer se juntaban con las nuevas
			u.retirado, u.muerta = true, true
			u.modelo:Destroy()
			return
		end
		if u.cria or CUPO[u.forma] == 0 then return end
		if u.mem.arriba + #afuera(A, u) >= CUPO[u.forma] then u.mem.sube = 0 return end
		u.mem.sube += 0.5
		if u.mem.sube >= 4 then
			u.mem.sube = 0
			u.mem.arriba += 1
			acomodar(A, u)
		end
	end,
	alRecibir = function(A, u, atacante, n, opc)
		-- un chorro llega en partes: la vigía que ya brincó protege de todas
		if opc and opc.sigue and u.mem.deQuien == atacante and os.clock() < (u.mem.vigia or 0) then return n * 0.65 end
		if u.cria or (u.mem.arriba or 0) <= 0 or atacante == u or os.clock() < (u.mem.vigia or 0) then return n end
		local d = A.plano(A.pos(atacante) - A.pos(u))
		if d.Magnitude < 0.1 or d.Magnitude > 26 or d.Unit:Dot(A.mira(u)) > -0.25 then return n end
		u.mem.vigia, u.mem.deQuien = os.clock() + 1.2, atacante
		u.mem.arriba -= 1
		acomodar(A, u)
		A.fxPropio(u, "brinca", { de = A.pos(u) + Vector3.new(0, 1.2 * A.escala(u), 0), a = atacante.modelo })
		A.estado(atacante, "sangrado", 3, 5, u)
		A.estado(atacante, "lenta", 3, 0.25, u)
		return n * 0.65
	end,
	poses = {
		sacudida = { { 0 }, { 0.24, Cuerpo = { 0, -0.65, 0.5, -7, 0, 0 }, Cabeza = { -14, 0, 0 }, Gaster = { 14, 0, 0 } }, { 0.38, Cuerpo = { 0, 0.8, -0.6, 22, 0, 0 }, Cabeza = { 20, 0, 0 }, Gaster = { -26, 0, 0 }, Cola = { -16, 0, 0 }, Patas1 = { 28, 0, 0 } }, { 0.52, Cuerpo = { 0, -0.3, -0.3, -4, 0, 0 } }, { 0.8 } },
		aplanar = { mantiene = true, { 0 }, { 0.38, Cuerpo = { 0, 0.8, 0.7, 24, 0, 0 }, Cabeza = { 16, 0, 0 }, Mandibulas = 30, Patas1 = { 32, 0, 0 } }, { 0.52, Cuerpo = { 0, -0.35, -0.4, -9, 0, 0 }, Cabeza = { -15, 0, 0 }, Gaster = { -12, 0, 0 }, Mandibulas = 14, Antenas = { 35, 0, 0 } }, { 0.8, Cuerpo = { 0, -0.2, -0.3, -7, 0, 5 }, Cabeza = { -17, 6, 0 }, Gaster = { -10, 0, 0 }, Mandibulas = 14, Antenas = { 35, 0, 0 } }, { 1.1, Cuerpo = { 0, -0.35, -0.3, -8, 0, -5 }, Cabeza = { -15, -6, 0 }, Gaster = { -12, 0, 0 }, Mandibulas = 14, Antenas = { 35, 0, 0 } }, { 1.4, Cuerpo = { 0, -0.2, -0.3, -7, 0, 5 }, Cabeza = { -17, 6, 0 }, Gaster = { -10, 0, 0 }, Mandibulas = 14, Antenas = { 35, 0, 0 } }, { 1.8, Cuerpo = { 0, -0.35, -0.3, -8, 0, -4 }, Cabeza = { -15, -6, 0 }, Gaster = { -12, 0, 0 }, Mandibulas = 14, Antenas = { 35, 0, 0 } } },
		frena = { { 0, Cuerpo = { 0, -0.35, -0.4, -9, 0, 0 }, Cabeza = { -15, 0, 0 } }, { 0.15, Cuerpo = { 0, 0.4, 0.7, 14, 0, 0 }, Cabeza = { 14, 0, 0 }, Mandibulas = 35 }, { 0.5 } },
	},
	habilidades = {
		{ nombre = "¡Abajo todas!", texto = "Da un reparo y avienta a las montadas a donde miras: cada una muerde al caer (7 / 8 / 9), hace lenta y se queda peleando. Si ya andan abajo, las llama: brincan de regreso al lomo y cada una te da 14 / 18 / 22 de escudo.",
			espera = 6, carga = 0.38, pose = "sacudida", rango = 20,
			cuando = function(A, u)
				return u.mem.arriba >= math.clamp(CUPO[u.forma], 1, 2) or (u.mem.arriba == 0 and #afuera(A, u) > 0 and u.hum.Health < u.hum.MaxHealth * 0.6)
			end,
			aviso = function(A, u) A.sonido("alerta", u, if u.mem.arriba > 0 then 1.7 else 2.1) end,
			usar = function(A, u, n)
				local s = u.serie
				if u.mem.arriba > 0 then
					local meta = A.punto(u, ({ 18, 21, 25 })[n], 80)
					local cuantas = u.mem.arriba
					local e = A.escala(u)
					u.mem.arriba = 0
					u.mem.sube = 0
					acomodar(A, u)
					A.sonido("alas", u, 1.8)
					for i = 1, cuantas do
						local a = i / cuantas * math.pi * 2
						local cae = meta + Vector3.new(math.cos(a) * 3.2, 0, math.sin(a) * 3.2) * (if cuantas > 1 then 1 else 0)
						A.tirar(u, { desde = A.pos(u) + Vector3.new(math.cos(a) * e * 0.7, 1.7 * e, math.sin(a) * e * 0.7), hacia = cae, vel = 46, g = 95, radio = 1.4, dura = 2, color = C_CHICA, tam = Vector3.new(0.9, 0.8, 1.9), rastro = false,
							alPegar = function(v, p)
								A.danar(u, v, ({ 7, 8, 9 })[n], "MORDIDITA", { empuje = 0 })
								A.estado(v, "lenta", 2.5, 0.3, u)
								A.sonido("morder", p, 1.9)
								if A.viva(u) and u.serie == s then bajar(A, u, p) end
							end,
							alCaer = function(p) if A.viva(u) and u.serie == s then bajar(A, u, p) end end })
						if not A.esperar(u, 0.05) then return end
					end
					return
				end
				local lejos = afuera(A, u)
				if #lejos == 0 then
					A.texto(u, "¡NO HAY NADIE ARRIBA!", C_CHICA)
					return false
				end
				A.fx("anillo", { pos = A.pies(u), radio = 9, color = C_CHICA, neon = false, alto = 1.5 })
				for i, x in lejos do
					local escudo = ({ 14, 18, 22 })[n]
					task.delay((i - 1) * 0.08, function()
						if not A.viva(x) or not A.viva(u) or u.serie ~= s then return end
						A.fxPropio(u, "brinca", { de = A.pos(x), a = u.modelo })
						x.retirado, x.muerta = true, true
						x.modelo:Destroy()
						task.wait(0.4)
						if not A.viva(u) or u.serie ~= s then return end
						u.mem.arriba = math.min(CUPO[u.forma], u.mem.arriba + 1)
						acomodar(A, u)
						A.estado(u, "escudo", 6, (A.tiene(u, "escudo") or 0) + escudo, u)
						A.sonido("poner", u, 1.6)
					end)
				end
			end },
		{ nombre = "Aplanadora", texto = "Baja la cabezota y avanza 1.8 s aplastando: 30 / 42 una vez a cada una y las avienta a los lados; a las de menos forma que tú las aturde 0.8 s. Se puede dirigir. Deja un camino liso 7 s donde tú y tus hermanas corren 40 % más.",
			espera = 17, carga = 0.52, pose = "aplanar", rango = 17,
			aviso = function(A, u)
				A.sonido("desplome", u, 0.8)
				for i = 1, 3 do A.fx("aviso", { pos = A.frente(u, i * 9), radio = 3 + A.escala(u), dura = 0.52, color = Color3.fromRGB(190, 130, 70) }) end
			end,
			usar = function(A, u, n)
				local s, e = u.serie, A.escala(u)
				local ancho, vel = 3.4 * e, ({ 0, 25, 27 })[n]
				local DURA, ya, tramos = 1.8, {}, {}
				A.estado(u, "firme", DURA + 0.2, nil, u)
				A.ocupar(u, DURA + 0.2)
				-- el camino corre aparte: dura más que la embestida
				task.spawn(function()
					local t1 = os.clock()
					while os.clock() - t1 < DURA + 6 and u.raiz.Parent do
						for _, p in tramos do
							if os.clock() - p.t < 7 then
								for _, x in A.aliadas(u, p.pos, ancho / 2 + 2, true) do A.estado(x, "rapida", 0.8, 0.4, u) end
							end
						end
						task.wait(0.3)
					end
				end)
				local antes, golpeTierra = A.pies(u), 0
				A.durante(u, DURA, 0.1, function(t)
					if u.blanco and A.viva(u.blanco) then A.mirar(u, A.pos(u.blanco)) end
					local m = A.mira(u)
					A.mover(u, m * vel, 0.16)
					local pie = A.pies(u)
					if (pie - antes).Magnitude > 3 then
						table.insert(tramos, { pos = pie + Vector3.new(0, 2, 0), t = os.clock() })
						A.fxPropio(u, "tramo", { a = antes, b = pie, ancho = ancho, dura = 7 })
						antes = pie
					end
					if t >= golpeTierra then
						golpeTierra += 0.3
						A.sonido("caida", u, 0.6)
						A.fx("temblor", { fuerza = 0.9, pos = pie })
						A.fx("polvo", { pos = pie + m * 2.5 * e, n = 6, fuerza = 18 })
					end
					local lado = Vector3.new(-m.Z, 0, m.X)
					for _, v in A.enemigos(u, A.pos(u) + m * 2.6 * e, 2 * e) do
						if not ya[v] then
							ya[v] = true
							A.danar(u, v, ({ 0, 30, 42 })[n], "APLASTADA", { empuje = 0 })
							A.fx("estallido", { pos = A.pos(v), color = C_TIERRA, n = 10, tam = 0.7 })
							A.sonido("golpe", v, 0.7)
							if A.viva(v) then
								local k = if (A.pos(v) - A.pos(u)):Dot(lado) >= 0 then 1 else -1
								A.empujar(v, A.pos(v) - (lado * k + m * 0.4), 42, 12)
								if v.forma and v.forma < u.forma then A.estado(v, "aturdida", 0.8, nil, u) end
							end
						end
					end
				end)
				if A.viva(u) and u.serie == s then A.pose(u, "frena") end
			end },
	},
	fx = {
		-- una chiquita que brinca de un lado a otro
		brinca = function(C, p)
			local a = C.pieza({ Size = Vector3.new(0.6, 0.6, 1.2), Color = C_CHICA, Position = p.de }, 0.6)
			local b = C.pieza({ Size = Vector3.new(0.9, 0.8, 0.9), Color = Color3.fromRGB(168, 98, 30), Position = p.de }, 0.6)
			C.cuadros(0.4, function(k)
				local r = C.raiz(p.a)
				if not r then error("fin") end
				local s = p.a:GetAttribute("Escala") or 1
				local fin = r.Position + Vector3.new(0, 1 * s, 0)
				local pos = p.de:Lerp(fin, k) + Vector3.new(0, math.sin(k * math.pi) * 4, 0)
				local cf = CFrame.lookAt(pos, fin + Vector3.new(0, 0, 0.05)) * CFrame.Angles(k * 6.28, 0, 0)
				a.CFrame, b.CFrame = cf, cf * CFrame.new(0, 0, 0.9)
			end)
		end,
		-- pedazo de camino planchado, con terrones a las orillas
		tramo = function(C, p)
			local d = (p.b - p.a) * Vector3.new(1, 0, 1)
			if d.Magnitude < 0.5 then return end
			local cf = CFrame.lookAt((p.a + p.b) / 2, (p.a + p.b) / 2 + d)
			local lisa = C.pieza({ Size = Vector3.new(p.ancho, 0.12, d.Magnitude + 1.2), CFrame = cf * CFrame.new(0, 0.05 + C.azar:NextNumber(0, 0.05), 0), Color = C_TIERRA:Lerp(Color3.new(1, 1, 1), C.azar:NextNumber(0, 0.08)), Transparency = 0.1 }, p.dura)
			local todos = { lisa }
			for _, l in { -1, 1 } do
				local t = C.azar:NextNumber(0.7, 1.2)
				table.insert(todos, C.pieza({ Size = Vector3.new(t, t * 0.7, d.Magnitude * 0.7), CFrame = cf * CFrame.new(l * (p.ancho / 2 + 0.3), t * 0.25, 0) * CFrame.Angles(0, C.azar:NextNumber(-0.3, 0.3), 0), Color = Color3.fromRGB(92, 66, 42) }, p.dura))
			end
			task.delay(p.dura - 0.6, function() for _, q in todos do C.tween(q, 0.55, { Transparency = 1 }) end end)
		end,
	},
}
