-- Todos los números de balance viven aquí. Cambia esto para probar.
local Config = {}

Config.DURACION_PARTIDA = 600 -- segundos
Config.BOTS_POR_COLONIA = 5
Config.BICHOS = 14 -- pulgones y escarabajos que dan ADN; 0 los apaga
Config.BICHOS_CUEVA = 4 -- cuántos de ellos salen en la cueva del centro
Config.COMIDA_ACTIVA = false -- apagada; se guarda para la especie que la use
Config.COMIDAS = 22
Config.VIDA_REINA = 1500
Config.REINA_VISTA = 45 -- studs en los que nota enemigas y voltea hacia donde hay más
Config.REINA_GIRO = 75 -- grados por segundo
Config.MODELOS_NUEVOS = true -- false regresa las hormigas de piezas simples

Config.EMPUJE = 40 -- qué tanto avienta una mordida
Config.MARGEN_MORDIDA = 2 -- studs extra de hitbox para las mordidas de jugadores
Config.CONO_MORDIDA = 0.35 -- qué tan de frente hay que estar: 0 = media vuelta, 0.35 = 70 grados a cada lado, 1 = exacto

Config.ADN_COMIDA = 2
Config.DANO_REINA_POR_ADN = 60 -- cada tanto daño a la reina = 1 ADN
Config.ADN_ASISTENCIA = 2
Config.ADN_JUGADOR = 3 -- más la mitad de lo que costó la forma de la víctima
Config.ADN_BOT = 3
Config.DANO_POR_ADN = 50 -- pelear también da: cada tanto daño a hormigas = 1 ADN, aunque otro remate
Config.ADN_DEFENSA = 2 -- extra por matar cerca de tu reina
Config.COLINA_RADIO = 24 -- studs
Config.COLINA_SEGUNDOS = 5 -- cada tanto da 1 ADN a quien la tiene sin enemigos encima; 0 la apaga

-- para que una obrera pueda contra una grande
Config.BONO_CHICA = 0.2 -- daño extra por cada forma que te lleve de ventaja la víctima
Config.ESPALDA = 1.5 -- morder por atrás
Config.DANO_AREA = 0.5 -- daño de la Supermajor a los que no son su blanco principal

-- costo = ADN para llegar a esa forma desde la anterior. cava = fuerza contra bloques
Config.FORMAS = {
	{ nombre = "Obrera", costo = 0, vida = 90, dano = 11, velocidad = 28, espera = 0.45, escala = 1.0, alcance = 6, cava = 2 },
	{ nombre = "Soldado", costo = 6, vida = 140, dano = 18, velocidad = 25, espera = 0.55, escala = 1.4, alcance = 8, cava = 1 },
	{ nombre = "Major", costo = 16, vida = 250, dano = 30, velocidad = 22, espera = 0.75, escala = 2.0, alcance = 11, cava = 1 },
	{ nombre = "Supermajor", costo = 32, vida = 430, dano = 46, velocidad = 19, espera = 1.05, escala = 2.8, alcance = 15, area = true, cava = 1 },
}

Config.COLONIAS = {
	{ nombre = "Colonia Roja", color = Color3.fromRGB(165, 48, 32), brillo = Color3.fromRGB(255, 120, 70) },
	{ nombre = "Colonia Negra", color = Color3.fromRGB(72, 76, 118), brillo = Color3.fromRGB(110, 170, 255) },
}

---------------------------------------------------------------- bloques
Config.BLOQUE = 6 -- studs por lado
Config.ANCHO = 64 -- bloques por lado del mapa
Config.PROFUNDO = 13 -- capas bajo tierra (la última es irrompible)
Config.ALTO = 9 -- capas sobre el suelo, para los cerros
Config.TERRENO = "mixto" -- "mixto" = cubos de tres tamaños, "suave" = terreno de Roblox, "parejo" = cubos iguales
Config.EXCAVAR = false -- decidido: no se cava ni se pone tierra
Config.TIERRA_MAXIMA = 30
Config.ESPERA_CAVAR = 0.25

Config.TIPOS = {
	{ nombre = "Pasto", dureza = 3, color = Color3.fromRGB(96, 150, 62) },
	{ nombre = "Tierra", dureza = 4, color = Color3.fromRGB(134, 94, 60) },
	{ nombre = "Tierra profunda", dureza = 4, color = Color3.fromRGB(104, 76, 56) },
	{ nombre = "Piedra", dureza = 9, color = Color3.fromRGB(92, 84, 78) },
	{ nombre = "Barro real", dureza = 16, color = Color3.fromRGB(150, 116, 84) },
	{ nombre = "Roca madre", dureza = math.huge, color = Color3.fromRGB(48, 46, 48) },
}

function Config.alcanceBloque(escala) return 15 + 3 * escala end

-- Plano del hormiguero en bloques: { i, k, capa }. Capa 1 = superficie, crece hacia abajo.
-- Se escribe para la colonia 1; la 2 es el mismo girado 180 grados (justo para ambos).
Config.TUNELES = {
	{ { 15, 20, -1.5 }, { 15.5, 17, 0.5 }, { 15, 15, 2 }, { 13, 12, 4 }, { 14, 9, 5.5 }, { 13, 6.5, 6 }, radio = 2.1 }, -- entrada
	{ { 11, 8, 6.5 }, { 9, 11, 7.5 }, { 9, 14, 9 }, { 12, 17, 10 }, radio = 2.1 }, -- hacia la reina
	{ { 9, 7, 6.2 }, { 7, 8.5, 6.8 }, { 5, 9, 7 } }, -- hacia la cría
	{ { 17, 6.5, 6 }, { 19.5, 8, 5.6 }, { 22, 7, 5.6 } }, -- hacia la despensa
	{ { 6, 32, -1 }, { 6, 29, 2.5 }, { 5.5, 25, 6 }, { 7, 21.5, 9.3 }, { 9, 21, 10 }, radio = 2.1, trasera = true }, -- entrada trasera, directo a la reina
	{ { 37.9, 12.4, -1 }, { 45.2, 17.8, -1 }, { 50.6, 25.1, -1 }, radio = 1.9, piso = 0 }, -- cruza la cresta a nivel del suelo
	{ { 19.5, 30.8, -1 }, { 22, 31, 2 }, { 26, 31, 4.5 }, { 31.5, 31.5, 5.6 }, radio = 1.9 }, -- baja a la cueva del centro
}
Config.ENTRADA_TRASERA = false -- true abre la segunda entrada y los bots la usan
Config.BOCA_TRASERA = { i = 6, k = 31 }
Config.RADIO_TUNEL = 1.55
-- centro y radios de cada cámara (ovaladas, con piso parejo)
Config.CAMARAS = {
	sala = { i = 13, k = 6.5, capa = 5.8, ri = 5, rk = 4, rc = 2.3 },
	reina = { i = 13, k = 20, capa = 9.8, ri = 5.6, rk = 4.8, rc = 2.6 },
	nacimiento = { i = 13, k = 24.5, capa = 9.8, ri = 4.5, rk = 3, rc = 2.6 }, -- detrás de la reina
	cria = { i = 4.5, k = 9, capa = 6.8, ri = 3, rk = 3.2, rc = 1.9 },
	despensa = { i = 22.5, k = 7, capa = 5.6, ri = 3.2, rk = 3, rc = 1.9 },
	cueva = { i = 31.5, k = 31.5, capa = 5.7, ri = 5, rk = 5, rc = 1.7 }, -- neutral, debajo de la colina
}
-- superficie. Todo se escribe para un lado y se repite girado en el otro
Config.PLANOS = { { 15, 15, 8 }, { 31.5, 31.5, 5 }, { 53.4, 9.6, 5 } } -- zonas parejas: { i, k, radio }
Config.PIEZAS = { -- { modelo, i, k, giro en grados }
	{ "TroncoHueco", 53.4, 9.6, 45 },
	{ "PiedraEscalable", 29, 19.5, 20 }, { "PiedraEscalable", 5, 30, 75 },
	{ "PastoAlto", 25, 14, 0 }, { "PastoAlto", 13, 31, 40 }, { "PastoAlto", 34, 6, 80 }, { "PastoAlto", 5, 38, 10 }, { "PastoAlto", 26.5, 23.5, 60 },
}
Config.LUCES_NEUTRALES = { { 28.5, 34, 6 }, { 29, 29, 6 }, { 24, 31, 3 }, { 42, 16.5, 0 }, { 46.5, 21, 0 } }
Config.RADIO_PASTO = 15 -- studs desde el centro de cada mata donde una hormiga queda escondida
-- donde aparecen jugadores y bots
Config.APARICION = { i = 13, k = 24.5, capa = 10 }
-- por donde caminan los bots: rodean a su reina y suben
-- (el tercer número es la capa: lo usa el tutorial para poner las luces guía)
Config.RUTA_SALIDA = { { 10, 22, 10 }, { 11, 18, 10 }, { 12, 17, 10 }, { 9, 14, 9 }, { 9, 11, 7.5 }, { 11, 8, 6.5 }, { 14, 9, 5.5 }, { 13, 12, 4 }, { 15, 15, 2 }, { 15, 21, -2 } }
-- formas de cruzar la cresta, vistas desde la colonia 1
Config.PASOS = {
	{ { 31.5, 31.5 }, peso = 2 },
	{ { 37.9, 12.4 }, { 45.2, 17.8 }, { 50.6, 25.1 }, peso = 1 },
	{ { 12.4, 37.9 }, { 17.8, 45.2 }, { 25.1, 50.6 }, peso = 1 },
}
Config.RUTA_ATAQUE = { { 15, 21 }, { 15, 15 }, { 13, 12 }, { 14, 9 }, { 11, 8 }, { 9, 11 }, { 9, 14 }, { 12, 17 }, { 13, 18 } }
-- por la entrada trasera
Config.RUTA_SALIDA_TRASERA = { { 9, 22 }, { 7, 21.5 }, { 5.5, 25 }, { 6, 29 }, { 6, 33 } }
Config.RUTA_ATAQUE_TRASERA = { { 6, 33 }, { 6, 29 }, { 5.5, 25 }, { 7, 21.5 }, { 10, 19 }, { 13, 18 } }
Config.BOTS_POR_ATRAS = 0.4 -- qué parte de los bots usa esa entrada
-- centro de una columna, con Y = piso debajo de "capa"
function Config.punto(colonia, i, k, capa)
	if colonia == 2 then i, k = Config.ANCHO - 1 - i, Config.ANCHO - 1 - k end
	local B, m = Config.BLOQUE, Config.ANCHO / 2
	return Vector3.new((i - m + 0.5) * B, -capa * B, (k - m + 0.5) * B)
end

-- punto del cuerpo más cercano a "desde". La reina es larga: cuenta también su abdomen
function Config.puntoCercano(raiz, tipo, escala, desde)
	if tipo ~= "reina" then return raiz.Position end
	local atras = -raiz.CFrame.LookVector
	return raiz.Position + atras * math.clamp((desde - raiz.Position):Dot(atras), 0, 5.5 * escala)
end

-- true si la mordida alcanza a un enemigo que está en la dirección "d". No cuenta la altura.
-- Lo que tienes encima o debajo del cuerpo siempre cuenta; con los bichos, hasta bajo el abdomen
function Config.deFrente(raiz, d, escala, radioEl, esBicho)
	local a, m = Vector3.new(d.X, 0, d.Z), raiz.CFrame.LookVector * Vector3.new(1, 0, 1)
	if a.Magnitude < (if esBicho then 3 else 1.1) * escala + radioEl * 0.5 then return true end
	if m.Magnitude < 0.01 then return false end
	a += m.Unit * 1.2 * escala -- se mide desde la cintura, no desde el centro
	return a.Unit:Dot(m.Unit) > Config.CONO_MORDIDA
end
-- true si el punto está dentro de una mata de pasto alto
function Config.enPasto(pos)
	if pos.Y < -3 then return false end
	for _, p in Config.PIEZAS do
		if p[1] == "PastoAlto" then
			for c = 1, 2 do
				local d = pos - Config.punto(c, p[2], p[3], 0)
				if d.X * d.X + d.Z * d.Z < Config.RADIO_PASTO ^ 2 then return true end
			end
		end
	end
	return false
end

-- velocidad para subir lo que hay enfrente, o nil si el paso está libre.
-- Mira al centro y a los dos hombros. Lo que pasa bajo el cuerpo se camina solo; un escalón
-- más alto pide apenas lo que falta para librarlo; un muro, trepar.
function Config.subida(raiz, dir, escala, filtro)
	local d = dir.Unit
	local lado = Vector3.new(-d.Z, 0, d.X) * 0.95 * escala
	local alto = Vector3.new(0, escala, 0)
	local bajo = raiz.Position - alto * 0.85 -- un poco más abajo que la panza, para librarla con margen
	local largo = d * (1.6 * escala + 1)
	local r
	for n = -1, 1 do
		local t = workspace:Raycast(bajo + lado * n, largo, filtro)
		if t and t.Normal.Y < 0.75 then
			local arriba = raiz.Position + alto + lado * n
			if workspace:Raycast(arriba, largo, filtro) then return 22 end
			local tope = workspace:Raycast(Vector3.new(t.Position.X, arriba.Y, t.Position.Z) + d * 0.3, alto * -2.5, filtro)
			local falta = if tope then tope.Position.Y + 0.85 * escala - raiz.Position.Y else escala
			if falta > 0 then r = math.max(r or 0, math.clamp(falta * 14, 13, 24)) end
		end
	end
	return r
end
return Config
