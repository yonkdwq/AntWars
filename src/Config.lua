-- Todos los números de balance viven aquí. Cambia esto para probar.
local Config = {}

Config.DURACION_PARTIDA = 600 -- segundos
Config.BOTS_POR_COLONIA = 5
Config.BICHOS = 0 -- apagados mientras afinamos el PvP (antes 18)
Config.COMIDA_ACTIVA = false -- apagada; se guarda para la especie que la use
Config.COMIDAS = 22
Config.VIDA_REINA = 1500
Config.MODELOS_NUEVOS = true -- false regresa las hormigas de piezas simples

Config.EMPUJE = 40 -- qué tanto avienta una mordida
Config.MARGEN_MORDIDA = 2 -- studs extra de hitbox para las mordidas de jugadores
Config.MARGEN_APUNTADO = 4 -- studs extra para marcar y acercarse al enemigo

Config.ADN_COMIDA = 2
Config.DANO_REINA_POR_ADN = 60 -- cada tanto daño a la reina = 1 ADN
Config.ADN_ASISTENCIA = 2
Config.ADN_JUGADOR = 3 -- más la mitad de lo que costó la forma de la víctima
Config.ADN_BOT = 3

-- costo = ADN para llegar a esa forma desde la anterior. cava = fuerza contra bloques
Config.FORMAS = {
	{ nombre = "Obrera", costo = 0, vida = 60, dano = 10, velocidad = 27, espera = 0.45, escala = 1.0, alcance = 6, cava = 2 },
	{ nombre = "Soldado", costo = 8, vida = 120, dano = 18, velocidad = 25, espera = 0.55, escala = 1.4, alcance = 8, cava = 1 },
	{ nombre = "Major", costo = 16, vida = 240, dano = 32, velocidad = 22, espera = 0.75, escala = 2.0, alcance = 11, cava = 1 },
	{ nombre = "Supermajor", costo = 30, vida = 450, dano = 55, velocidad = 19, espera = 0.95, escala = 2.8, alcance = 15, area = true, cava = 1 },
}

Config.COLONIAS = {
	{ nombre = "Colonia Roja", color = Color3.fromRGB(165, 48, 32), brillo = Color3.fromRGB(255, 120, 70) },
	{ nombre = "Colonia Negra", color = Color3.fromRGB(72, 76, 118), brillo = Color3.fromRGB(110, 170, 255) },
}

---------------------------------------------------------------- bloques
Config.BLOQUE = 6 -- studs por lado
Config.ANCHO = 64 -- bloques por lado del mapa
Config.PROFUNDO = 13 -- capas bajo tierra (la última es irrompible)
Config.ALTO = 6 -- capas de aire donde se puede construir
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
}
-- donde aparecen jugadores y bots
Config.APARICION = { i = 13, k = 24.5, capa = 10 }
-- por donde caminan los bots: rodean a su reina y suben
Config.RUTA_SALIDA = { { 10, 22 }, { 11, 18 }, { 12, 17 }, { 9, 14 }, { 9, 11 }, { 11, 8 }, { 14, 9 }, { 13, 12 }, { 15, 15 }, { 15, 21 } }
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

-- true si hay un cubo enfrente, mirando al centro y a los dos hombros
function Config.hayPared(raiz, dir, escala, filtro)
	local d = dir.Unit
	local lado = Vector3.new(-d.Z, 0, d.X) * 0.95 * escala
	local base = raiz.Position - Vector3.new(0, 0.9 * escala, 0)
	for n = -1, 1 do
		if workspace:Raycast(base + lado * n, d * (1.6 * escala + 1), filtro) then return true end
	end
	return false
end

return Config
