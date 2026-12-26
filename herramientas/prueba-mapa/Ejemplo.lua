-- Mapa de muestra para probar la conexión: no es un diseño para jugar. Sirve de plantilla para src/mapas/.
return function(Config, P)
	local NIDO = { 4, 2 }
	local function solo(p) p.solo = true return p end
	local despensa = { NIDO[1] + 19.6, NIDO[2] + 8.6 }
	return {
		ANCHO = 90,
		NIDO = NIDO,
		CONTORNO = { { -46, 6 }, { -30, 17 }, { -12, 32 }, { 0, 25 }, { 14, 31 }, { 34, 14 } }, -- la otra mitad sale sola
		altura = function(i, k)
			local u, v = (i + k - 89) / math.sqrt(2), (i - k) / math.sqrt(2)
			return math.clamp(0.4 + math.noise(u * 0.1, v * 0.1, 3) + math.noise(-u * 0.1, -v * 0.1, 3), 0, 1.4)
		end,
		CAMINOS = { { puntos = { { -28, 0 }, { -12, 3 }, { 0, 0 } }, medio = 3.4 }, { puntos = { { -24, 6 }, { -10, 20 }, { 0, 19 } }, medio = 2 } },
		FRENTE_NIDO = P(-22, 1),
		RAMPA_CUEVA = { a = P(-2, -6.9, 6), b = P(-12.6, -8, 0), medio = 2, alto = 3.8, hondo = 3, loma = 3.7 },
		TIERRA_TUNEL = {
			camino = { P(-6.4, 5.7), P(-14, 9.5), P(-24, 10), P(-29, 9.4) }, estrecho = P(-25.5, 9.8), sale = { despensa[1], despensa[2] },
		},
		TUNELES_MAPA = { { P(-5, 5, 4.8), P(-14, 9.5, 4.8), P(-24, 10, 4.8), { despensa[1], despensa[2], 4.8 }, radio = 1.5 } },
		ENTRADAS = { { P(-12.3, -8)[1], P(-12.3, -8)[2], 7.8, 6.4, cueva = true } },
		VEREDAS = { { P(-20, -2), P(-13.6, -8), cueva = true } },
		PLANOS = { P(-22, 0, 5), P(-14, -8.1, 3) },
		PIEZAS = { { "PastoAlto", P(-10, 24)[1], P(-10, 24)[2], 0 } },
		PULGONES = { P(-17, 10.5, 0), P(-20, -12, 0), P(-8, 24, 0), P(-14, -20, 0) }, PULGON_TRONCO = P(0, -19, 0),
		ESCARABAJOS = { solo(P(-2.5, 19, 0)), solo(P(2.5, 19, 0)) }, ACORAZADOS = { solo(P(-3, -19, 0)), solo(P(3, -19, 0)) },
		LUCES_NEUTRALES = { P(-4.5, 3, 5), P(2, 5.5, 5) },
		PASOS = { { P(-12, 3), P(0, 0), P(12, -3), peso = 5 }, { P(-10, 20), P(0, 19), P(10, 20), peso = 1 }, { P(-10, -20), P(0, -19), P(10, -20), peso = 1 } },
		LIBRES = { { 0, 0, 8 }, { 0, 19, 5 } },
	}
end
