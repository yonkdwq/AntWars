-- Hormiga roja de los bosques: artillería. Se para, mete el abdomen entre las patas y tira un chorro de ácido recto.
local ROJO, ROJO2, LADRILLO, NEGRO = 0x985836, 0x78402C, 0x582F24, 0x17191A
local HUMO, PLATA, PATA = 0x303536, 0x8C8B78, 0x332821
local ACIDO = { Color3.fromRGB(233, 240, 106), Color3.fromRGB(243, 247, 160) }
-- el chorro, por forma: Soldado, Major, Supermajor. El alcance no crece: solo el daño y el grosor
local CARGA = 0.45 -- segundos antes de que salga
local ALCANCE, VELOCIDAD = 54, 95
local DANO, GROSOR = { 30, 40, 50 }, { 1.1, 1.5, 2 }
local PULSOS, ENTRE, CORRIGE = 4, 0.13, 110 -- quien la juega: el chorro sale en partes que suman DANO, y mientras puede girar estos grados por segundo
local ESPERA, FRENO = 4.2, 0.35 -- segundos entre chorros, y velocidad que pierde al disparar
local QUEMA, QUEMA_DURA = 2, { 1.5, 2, 2.5 } -- vida por segundo, y segundos según la forma

-- punta del abdomen cuando está de pie: abajo, entre las patas
local function boca(A, u, dir)
	local s = A.escala(u)
	return A.pos(u) + dir * 1.9 * s + Vector3.new(0, 0.2 * s, 0)
end

local base = {
		-- tórax rojo con cintura marcada: joroba, hundido y joroba
		{ "Torax", "caja", 0.86, 0.7, 1.0, 0, 1.64, -0.35, ROJO2 },
		{ "Torax", "caja", 1.04, 0.6, 0.76, 0, 1.86, -0.6, ROJO, rx = -10 },
		{ "Torax", "caja", 0.8, 0.22, 0.5, 0, 2.16, -0.62, ROJO, rx = -10 },
		{ "Torax", "caja", 0.42, 0.1, 0.44, 0, 2.27, -0.6, NEGRO, rx = -10 },
		{ "Torax", "caja", 0.6, 0.5, 0.44, 0, 1.66, 0.2, LADRILLO },
		{ "Torax", "caja", 0.8, 0.66, 0.7, 0, 1.68, 0.64, ROJO, rx = 14 },
		{ "Torax", "caja", 0.56, 0.2, 0.44, 0, 2.02, 0.56, ROJO, rx = 14 },
		{ "Torax", "caja", 0.38, 0.38, 0.42, 0, 1.74, -1.1, LADRILLO },
		-- cintura: una sola escama parada
		{ "Torax", "caja", 0.28, 0.26, 0.56, 0, 1.44, 1.2, LADRILLO },
		{ "Torax", "caja", 0.64, 0.7, 0.2, 0, 1.76, 1.2, ROJO, rx = -6 },
		{ "Torax", "caja", 0.36, 0.2, 0.18, 0, 2.16, 1.22, ROJO2, rx = -6 },
		-- cabeza: mejillas rojas y frente oscura
		{ "Cabeza", "caja", 1.2, 0.7, 1.08, 0, 1.68, -1.84, HUMO },
		{ "Cabeza", "caja", 0.92, 0.66, 0.4, 0, 1.78, -1.28, LADRILLO },
		{ "Cabeza", "caja", 1.0, 0.4, 0.94, 0, 2.02, -1.76, NEGRO },
		{ "Cabeza", "caja", 0.7, 0.16, 0.66, 0, 2.27, -1.7, HUMO },
		{ "Cabeza", "caja", 0.34, 0.3, 0.1, 0, 1.9, -2.36, NEGRO },
		{ "Cabeza", "caja", 0.74, 0.4, 0.3, 0, 1.56, -2.44, ROJO2 },
		{ "Cabeza", "caja", 0.14, 0.34, 0.42, 0.56, 1.98, -1.8, 0x070606, esp = true },
		{ "MandibulaD", "linea", 0.32, 1.48, -2.45, 0.46, 1.42, -2.9, 0.22, LADRILLO, esp = true },
		{ "MandibulaD", "linea", 0.46, 1.42, -2.9, 0.1, 1.4, -3.16, 0.17, NEGRO, esp = true },
		{ "AntenaD", "linea", 0.26, 2.05, -2.25, 0.9, 2.75, -2.6, 0.12, ROJO2, esp = true },
		{ "AntenaD", "linea", 0.9, 2.75, -2.6, 1.05, 2.35, -3.6, 0.1, PATA, esp = true },
		-- abdomen redondo y ahumado, con brillo plateado de pelitos
		{ "Gaster", "caja", 0.9, 0.8, 0.3, 0, 1.68, 1.5, LADRILLO },
		{ "Gaster", "caja", 1.4, 1.16, 0.5, 0, 1.74, 1.78, NEGRO },
		{ "Gaster", "caja", 1.86, 1.36, 0.94, 0, 1.76, 2.4, NEGRO },
		{ "Gaster", "caja", 1.44, 1.72, 0.9, 0, 1.76, 2.38, HUMO },
		{ "Gaster", "caja", 1.9, 1.4, 0.09, 0, 1.76, 2.06, PLATA },
		{ "Gaster", "caja", 1.9, 1.4, 0.09, 0, 1.76, 2.56, PLATA },
		{ "Gaster", "caja", 0.8, 0.12, 0.6, 0, 2.66, 2.34, PLATA },
		{ "Cola", "caja", 1.56, 1.26, 0.5, 0, 1.74, 3.05, NEGRO },
		{ "Cola", "caja", 1.6, 1.3, 0.09, 0, 1.74, 3.06, PLATA },
		{ "Cola", "caja", 1.1, 0.9, 0.42, 0, 1.72, 3.45, HUMO },
		{ "Cola", "caja", 0.58, 0.5, 0.3, 0, 1.68, 3.78, NEGRO },
		-- boquilla del ácido: del color del abdomen y en dos escalones. La corona clara en cruz se veía chistosa
		-- (que no queden cuadradas: `cebar` reconoce el poro por ser la pieza cuadrada y delgada)
		{ "Cola", "caja", 0.4, 0.35, 0.2, 0, 1.67, 3.98, HUMO },
		{ "Cola", "caja", 0.27, 0.23, 0.18, 0, 1.66, 4.05, 0x24282A },
		{ "Cola", "caja", 0.145, 0.145, 0.08, 0, 1.66, 4.105, NEGRO },
		{ "Cabeza", "caja", 0.047, 0.088, 0.095, 0.63, 2.055, -1.91, 0x887367, esp = true },
		-- patas largas y delgadas
		-- muslo más lleno, rodilla marcada y pie largo
		{ "PataD1", "linea", 0.4, 1.5, -0.55, 1.42, 2.55, -1.32, 0.29, ROJO2, esp = true },
		{ "PataD1", "linea", 1.42, 2.55, -1.32, 2.06, 0.68, -2.1, 0.155, PATA, esp = true },
		{ "PataD1", "linea", 2.06, 0.68, -2.1, 2.46, 0.09, -2.78, 0.11, NEGRO, esp = true },
		{ "PataD2", "linea", 0.4, 1.5, 0.05, 1.58, 2.6, 0.05, 0.29, ROJO2, esp = true },
		{ "PataD2", "linea", 1.58, 2.6, 0.05, 2.4, 0.68, 0.16, 0.155, PATA, esp = true },
		{ "PataD2", "linea", 2.4, 0.68, 0.16, 2.98, 0.09, 0.3, 0.11, NEGRO, esp = true },
		{ "PataD3", "linea", 0.4, 1.5, 0.6, 1.46, 2.66, 1.46, 0.29, ROJO2, esp = true },
		{ "PataD3", "linea", 1.46, 2.66, 1.46, 2.18, 0.68, 2.6, 0.155, PATA, esp = true },
		{ "PataD3", "linea", 2.18, 0.68, 2.6, 2.64, 0.09, 3.28, 0.11, NEGRO, esp = true },
	}
-- Conserva el largo del abdomen para que las cuatro tallas compartan la salida del ácido.
local modelos = {}
for forma, ancho in {0.78, 0.93, 1.06, 1.17} do
	local lista = {}
	for _, original in base do
		local p = table.clone(original)
		if p[1] == "Gaster" or (p[1] == "Cola" and p[8] <= 4.05) then -- el poro se mantiene cuadrado
			p[3] *= ancho
			-- Crece el depósito, sin alargar la salida del ácido.
			if p[8] < 3.6 then
				local alto = ({0.75,0.87,1.12,1.22})[forma]
				p[3] *= ({0.84,0.95,1.06,1.1})[forma]
				p[4] *= alto
				p[7] = 1.72+(p[7]-1.72)*alto
			end
		elseif p[1]=="Torax" and p[8]<0 then
			local arco = ({0.85,0.97,1.21,1.32})[forma]
			p[3] *= arco
			p[4] *= arco
			p[7] = 1.6+(p[7]-1.6)*arco
		elseif p[1]:match("^Pata") then
			p[9] *= ({0.83, 1, 1.14, 1.29})[forma]
		elseif p[1]=="MandibulaD" then
			p[9] *= ({0.80, 1, 1.12, 1.24})[forma]
		end
		table.insert(lista,p)
	end
	modelos[forma]=lista
end

return {
	nombre = "Hormiga roja de los bosques", cientifico = "Formica rufa", rol = "Tiradora",
	lema = "Apunta bien y no dejes que se te acerquen.",
	real = "Hace montículos enormes de agujas de pino. Las obreras se asolean arriba y meten ese calor al nido. No tiene aguijón: si algo amenaza el montículo, muchas se paran, pasan el abdomen entre las patas y lanzan ácido fórmico al aire.",
	stats = { vida = 1, dano = 0.8, velocidad = 1.05 },
	formas = { [2] = { vida = 98 } }, -- la Soldado aguanta menos: con peleas más cortas ganaba de más
	lejos = 41,
	crece = { Cabeza = { 0.88, 1, 1.12, 1.24 } },
	articulaciones = {
		Cabeza = { 0, 1.78, -1.15 }, Gaster = { 0, 1.6, 1.4 }, Cola = { 0, 1.7, 2.95 },
		MandibulaD = { 0.32, 1.48, -2.42 }, AntenaD = { 0.26, 2.05, -2.2 },
	},
	modelo = modelos[2], modelosPorForma = modelos,
	poses = {
		-- La punta se estabiliza antes de disparar. El retroceso llega después.
		chorro = {
			{ 0 },
			{ 0.12, Cuerpo = { 0, -0.18, 0.08, -4, 0, 0 }, Gaster = { 9, 0, 0 }, Cola = { 2, 0, 0 }, Cabeza = { 3, 0, 0 }, Mandibulas = 4, Antenas = { -15, 0, 0 }, Patas1 = { 2, 0, 0 }, Patas2 = { 1, 0, 0 }, Patas3 = { 1, 0, 0 } },
			{ 0.24, Cuerpo = { 0, 1.48, 0.09, 24, 0, 0 }, Gaster = { 18, 0, 0 }, Cola = { 71, 0, 0 }, Cabeza = { -18, 0, 0 }, Mandibulas = 13, Antenas = { -12, 0, 0 }, Patas1 = { 7, 0, 0 }, Patas2 = { -9, 0, 0 }, Patas3 = { 4, 0, 0 } },
			{ 0.323, Cuerpo = { 0, 1.99, 0.04, 39, 0, 0 }, Gaster = { 62, 0, 0 }, Cola = { 66, 0, 0 }, Cabeza = { -27, 0, 0 }, Mandibulas = 21, Antenas = { -6, 0, 0 }, Patas1 = { 13, 0, 0 }, Patas2 = { -16, 0, 0 }, Patas3 = { 1, 0, 0 } },
			{ 0.414, Cuerpo = { 0, 1.515, -0.018, 46, 0, 0 }, Gaster = { 130, 0, 0 }, Cola = { 4, 0, 0 }, Cabeza = { -34, 0, 0 }, Mandibulas = 28, Antenas = { -14, 0, 0 }, Patas1 = { 20, 0, 0 }, Patas2 = { -20, 0, 0 }, Patas3 = { -24, 0, 0 } },
			{ 0.466, Cuerpo = { 0, 1.515, -0.018, 46, 0, 0 }, Gaster = { 130, 0, 0 }, Cola = { 4, 0, 0 }, Cabeza = { -34, 0, 0 }, Mandibulas = 28, Antenas = { -14, 0, 0 }, Patas1 = { 20, 0, 0 }, Patas2 = { -20, 0, 0 }, Patas3 = { -24, 0, 0 } },
			{ 0.54, Cuerpo = { 0, 1.59, 0.26, 50, 0, 0 }, Gaster = { 123, 0, 0 }, Cola = { 4, 0, 0 }, Cabeza = { -36, 0, 0 }, Mandibulas = 34, Antenas = { -24, 0, 0 }, Patas1 = { 23, 0, 0 }, Patas2 = { -21, 0, 0 }, Patas3 = { -29, 0, 0 } },
			{ 0.665, Cuerpo = { 0, 1.49, 0, 45, 0, 0 }, Gaster = { 129, 0, 0 }, Cola = { 5, 0, 0 }, Cabeza = { -32, 0, 0 }, Mandibulas = 22, Antenas = { -10, 0, 0 }, Patas1 = { 17, 0, 0 }, Patas2 = { -19, 0, 0 }, Patas3 = { -24, 0, 0 } },
			{ 0.792, Cuerpo = { 0, 1.99, 0.04, 39, 0, 0 }, Gaster = { 62, 0, 0 }, Cola = { 66, 0, 0 }, Cabeza = { -27, 0, 0 }, Mandibulas = 21, Antenas = { -6, 0, 0 }, Patas1 = { 13, 0, 0 }, Patas2 = { -16, 0, 0 }, Patas3 = { 1, 0, 0 } },
			{ 0.92, Cuerpo = { 0, 1.48, 0.09, 24, 0, 0 }, Gaster = { 18, 0, 0 }, Cola = { 71, 0, 0 }, Cabeza = { -18, 0, 0 }, Mandibulas = 13, Antenas = { -12, 0, 0 }, Patas1 = { 7, 0, 0 }, Patas2 = { -9, 0, 0 }, Patas3 = { 4, 0, 0 } },
			{ 1.04, Cuerpo = { 0, -0.08, 0, -2, 0, 0 }, Gaster = { 4, 0, 0 }, Cola = { 0, 0, 0 }, Cabeza = { 2, 0, 0 }, Mandibulas = 3, Antenas = { -9, 0, 0 }, Patas1 = { 1, 0, 0 }, Patas2 = { 0, 0, 0 }, Patas3 = { 1, 0, 0 } },
			{ 1.18 },
		},		-- quien la juega se queda así mientras le sale el chorro; al final baja igual que en "chorro"
		riega = {
			{ 0, Cuerpo = { 0, 1.515, -0.018, 46, 0, 0 }, Gaster = { 130, 0, 0 }, Cola = { 4, 0, 0 }, Cabeza = { -34, 0, 0 }, Mandibulas = 28, Antenas = { -14, 0, 0 }, Patas1 = { 20, 0, 0 }, Patas2 = { -20, 0, 0 }, Patas3 = { -24, 0, 0 } },
			{ 0.074, Cuerpo = { 0, 1.59, 0.26, 50, 0, 0 }, Gaster = { 123, 0, 0 }, Cola = { 4, 0, 0 }, Cabeza = { -36, 0, 0 }, Mandibulas = 34, Antenas = { -24, 0, 0 }, Patas1 = { 23, 0, 0 }, Patas2 = { -21, 0, 0 }, Patas3 = { -29, 0, 0 } },
			{ 0.519, Cuerpo = { 0, 1.49, 0, 45, 0, 0 }, Gaster = { 129, 0, 0 }, Cola = { 5, 0, 0 }, Cabeza = { -32, 0, 0 }, Mandibulas = 22, Antenas = { -10, 0, 0 }, Patas1 = { 17, 0, 0 }, Patas2 = { -19, 0, 0 }, Patas3 = { -24, 0, 0 } },
			{ 0.646, Cuerpo = { 0, 1.99, 0.04, 39, 0, 0 }, Gaster = { 62, 0, 0 }, Cola = { 66, 0, 0 }, Cabeza = { -27, 0, 0 }, Mandibulas = 21, Antenas = { -6, 0, 0 }, Patas1 = { 13, 0, 0 }, Patas2 = { -16, 0, 0 }, Patas3 = { 1, 0, 0 } },
			{ 0.774, Cuerpo = { 0, 1.48, 0.09, 24, 0, 0 }, Gaster = { 18, 0, 0 }, Cola = { 71, 0, 0 }, Cabeza = { -18, 0, 0 }, Mandibulas = 13, Antenas = { -12, 0, 0 }, Patas1 = { 7, 0, 0 }, Patas2 = { -9, 0, 0 }, Patas3 = { 4, 0, 0 } },
			{ 0.894, Cuerpo = { 0, -0.08, 0, -2, 0, 0 }, Gaster = { 4, 0, 0 }, Cola = { 0, 0, 0 }, Cabeza = { 2, 0, 0 }, Mandibulas = 3, Antenas = { -9, 0, 0 }, Patas1 = { 1, 0, 0 }, Patas2 = { 0, 0, 0 }, Patas3 = { 1, 0, 0 } },
			{ 1.034 },
		},

	},
	fx = {
		-- hasta dónde llega el chorro y qué tan ancho pega, solo para quien la juega
		franja = function(C, p)
			C.franja({ modelo = p.modelo, largo = ALCANCE, ancho = 2 * p.g, desde = 1.5 * (p.modelo:GetAttribute("Escala") or 1), color = Color3.fromRGB(216, 240, 60), carga = CARGA, dura = CARGA })
		end,
		-- La primera gota se forma sobre el poro mientras se termina de plegar la cola.
		cebar = function(C, p)
			if not p.a or not p.a.Parent then return end
			local poro
			for _, parte in p.a:GetChildren() do
				if parte:GetAttribute("Grupo")=="Cola" and parte.Size.Z < 0.67*parte.Size.X and math.abs(parte.Size.X-parte.Size.Y)<0.001 then
					poro = parte
					break
				end
			end
			if not poro then return end
			local gota = C.pieza({Transparency=1, Color=ACIDO[1]},0.55)
			C.cuadros(0.45,function(k)
				if not poro.Parent or k<0.74 then return end
				local tam = p.g*0.54*(k-0.74)/0.26
				gota.Size = Vector3.one*math.max(0.01,tam)
				gota.CFrame = poro.CFrame*CFrame.new(0,0,poro.Size.Z/2+tam*0.32)
				gota.Transparency = 0
			end,function() gota:Destroy() end)
		end,
	},
	habilidades = {
		{ nombre = "Rayo ácido", texto = "Se para y tira un chorro hacia donde ve tu cámara, hasta 54 pasos. Mientras sale puedes corregirlo un poco: si le das todo el tiempo hace 30 / 40 / 50 a la primera que toque, y quema 1.5 / 2 / 2.5 s. No pasa muros. Al crecer pega más, quema más tiempo y sale más grueso, pero no llega más lejos. Muerde flojo y aguanta poco: que no se te acerquen.",
			espera = ESPERA, carga = CARGA, apunta = true, pose = "chorro", rango = 44,
			aviso = function(A, u)
				A.apuntar(u, CARGA, 540)
				A.estado(u, "pesada", if u.jugador then 0.9 else 0.7, FRENO, u) -- más lenta, pero puede seguir caminando y girar para apuntar
				A.sonido("siseo", u, 1.9)
				A.fxPropio(u,"cebar",{a=u.modelo,g=GROSOR[u.forma-1]})
				A.fxSolo(u, "franja", { modelo = u.modelo, g = GROSOR[u.forma - 1] })
			end,
			usar = function(A, u, n)
				local g = GROSOR[n]
				local pulsos = if u.jugador then PULSOS else 1 -- las bots tiran todo de un jalón, como antes
				local ya = {} -- a quién ya le pegó este chorro
				A.ocupar(u, 0.3 + (pulsos - 1) * ENTRE)
				A.apuntar(u, (pulsos - 1) * ENTRE + 0.1, CORRIGE)
				if u.jugador then A.pose(u, "riega") end
				A.sonido("siseo", u, 1.2)
				local dir = A.punteria(u)
				for k = 1, pulsos do
					if k > 1 and not A.esperar(u, ENTRE) then return end
					if k > 1 then dir = A.corregir(dir, A.punteria(u), CORRIGE * ENTRE) end
					local tiro = A.alPiso(u, dir)
					A.tirar(u, { desde = boca(A, u, tiro), dir = tiro, vel = VELOCIDAD, g = 0, radio = g, dura = ALCANCE / VELOCIDAD, color = ACIDO[1], tam = Vector3.new(g * 0.84, g * 0.84, g * (if pulsos > 1 then 3 else 1.58)), rastro = true, neon = false,
						alPegar = function(v, pos)
							A.fx("estallido", { pos = pos, color = ACIDO, n = if pulsos > 1 then 4 else 8, fuerza = 14, tam = 0.37 })
							if not ya[v] then A.sonido("herida", pos, 1.6) end
							A.danar(u, v, DANO[n] / pulsos, if ya[v] then nil else "ÁCIDO", { empuje = 0, sigue = ya[v] })
							ya[v] = true
							A.estado(v, "acido", QUEMA_DURA[n], QUEMA, u) -- se renueva, no se suma
						end,
						alCaer = function(pos) A.fx("estallido", { pos = pos, color = ACIDO, n = if pulsos > 1 then 3 else 5, fuerza = 11, tam = 0.3 }) end })
				end
			end },
	},
}
