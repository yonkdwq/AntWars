-- Ejemplo completo para las demás especies: modelo propio, poses, pasiva y dos habilidades.
local NEGRO, CAFE, CANELA, OSCURO = 0x2B211E, 0x4A2F24, 0x8A5230, 0x1A1413
return {
	nombre = "Hormiga carpintera gigante", cientifico = "Camponotus gigas", rol = "Tanque",
	lema = "Aguanta todo y baña de ácido a las que se amontonan.",
	real = "De las hormigas más grandes del mundo: la soldado pasa de 2.5 cm. No tiene aguijón. Muerde, dobla el abdomen hacia el frente y rocía ácido fórmico en la herida.",
	stats = { vida = 1.3, dano = 0.85, velocidad = 0.88, espera = 1.1 },
	crece = { Cabeza = { 0.92, 1.05, 1.2, 1.38 }, Gaster = { 1, 1, 1.05, 1.08 } },
	articulaciones = {
		Cabeza = { 0, 1.75, -1.15 }, Gaster = { 0, 1.55, 1.35 }, Cola = { 0, 1.6, 3.0 },
		MandibulaD = { 0.34, 1.5, -2.35 }, AntenaD = { 0.3, 2.1, -2.1 },
	},
	modelo = {
		-- tórax arqueado (rasgo de Camponotus: lomo liso y continuo)
		{ "Torax", "caja", 1.0, 0.8, 1.7, 0, 1.6, 0, CAFE },
		{ "Torax", "caja", 1.12, 0.72, 0.8, 0, 1.78, -0.6, CANELA, rx = -8 },
		{ "Torax", "caja", 0.86, 0.5, 1.0, 0, 2.02, -0.1, CANELA },
		{ "Torax", "caja", 0.7, 0.62, 0.6, 0, 1.75, 0.68, CAFE, rx = 18 },
		{ "Torax", "caja", 0.42, 0.4, 0.5, 0, 1.72, -1.1, NEGRO },
		{ "Torax", "caja", 0.5, 0.75, 0.24, 0, 1.68, 1.12, CANELA },
		{ "Torax", "caja", 0.3, 0.3, 0.5, 0, 1.45, 1.2, NEGRO },
		-- cabeza ancha en forma de corazón
		{ "Cabeza", "caja", 1.3, 0.92, 1.2, 0, 1.78, -1.8, NEGRO },
		{ "Cabeza", "caja", 1.5, 0.7, 0.72, 0, 1.84, -1.6, NEGRO },
		{ "Cabeza", "caja", 0.96, 0.3, 0.9, 0, 2.24, -1.8, 0x3A2C28 },
		{ "Cabeza", "caja", 0.8, 0.5, 0.36, 0, 1.62, -2.42, CAFE },
		{ "Cabeza", "caja", 0.12, 0.3, 0.34, 0.68, 1.98, -1.95, 0x0A0808, esp = true },
		{ "MandibulaD", "linea", 0.34, 1.5, -2.35, 0.52, 1.46, -2.85, 0.26, OSCURO, esp = true },
		{ "MandibulaD", "linea", 0.52, 1.46, -2.85, 0.12, 1.44, -3.15, 0.2, OSCURO, esp = true },
		{ "AntenaD", "linea", 0.3, 2.1, -2.1, 0.95, 2.75, -2.55, 0.13, CAFE, esp = true },
		{ "AntenaD", "linea", 0.95, 2.75, -2.55, 1.1, 2.3, -3.5, 0.11, CANELA, esp = true },
		-- abdomen grande con bandas doradas
		{ "Gaster", "caja", 1.5, 1.2, 0.8, 0, 1.65, 1.75, CAFE },
		{ "Gaster", "caja", 1.9, 1.5, 1.0, 0, 1.75, 2.45, NEGRO },
		{ "Gaster", "caja", 1.94, 1.54, 0.14, 0, 1.75, 2.06, 0xB07A3A },
		{ "Gaster", "caja", 1.5, 0.24, 0.9, 0, 2.56, 2.42, 0x3A2C28 },
		{ "Cola", "caja", 1.6, 1.24, 0.6, 0, 1.75, 3.2, NEGRO },
		{ "Cola", "caja", 1.64, 1.28, 0.12, 0, 1.75, 2.95, 0xB07A3A },
		{ "Cola", "caja", 1.0, 0.8, 0.4, 0, 1.75, 3.65, CAFE },
		{ "Cola", "caja", 0.36, 0.36, 0.24, 0, 1.72, 3.93, 0xC9A05A },
		-- patas largas: cadera -> rodilla -> pie en el piso
		{ "PataD1", "linea", 0.45, 1.5, -0.55, 1.5, 2.35, -1.25, 0.26, CANELA, esp = true },
		{ "PataD1", "linea", 1.5, 2.35, -1.25, 2.3, 0.1, -2.2, 0.17, CAFE, esp = true },
		{ "PataD2", "linea", 0.45, 1.5, 0.05, 1.65, 2.4, 0.05, 0.26, CANELA, esp = true },
		{ "PataD2", "linea", 1.65, 2.4, 0.05, 2.65, 0.1, 0.15, 0.17, CAFE, esp = true },
		{ "PataD3", "linea", 0.45, 1.5, 0.6, 1.5, 2.45, 1.4, 0.26, CANELA, esp = true },
		{ "PataD3", "linea", 1.5, 2.45, 1.4, 2.4, 0.1, 2.7, 0.17, CAFE, esp = true },
	},
	pasiva = { nombre = "Coraza vieja", texto = "Con menos de 40 % de vida recibe 25 % menos daño." },
	alRecibir = function(A, u, atacante, n, opc)
		return if u.hum.Health < u.hum.MaxHealth * 0.4 then n * 0.75 else n
	end,
	poses = {
		pisoton = { { 0 }, { 0.35, Cuerpo = { 0, 1.1, 0.5, 34, 0, 0 }, Patas1 = { 35, 0, 0 }, Mandibulas = 35 }, { 0.47, Cuerpo = { 0, -0.5, -0.3, -9, 0, 0 }, Cabeza = { -14, 0, 0 } }, { 0.85 } },
	},
	habilidades = {
		{ nombre = "Ácido fórmico", texto = "Dobla el abdomen al frente y rocía un abanico: 22 / 30 / 42 de daño, y deja ácido que quema 3 s y baja la armadura.",
			espera = 8, carga = 0.35, pose = "rocio", rango = 13,
			aviso = function(A, u) A.sonido("siseo", u, 1.8) end,
			usar = function(A, u, n)
				local largo, dano = ({ 13, 16, 20 })[n], ({ 22, 30, 42 })[n]
				A.fx("cono", { pos = A.pos(u), dir = A.mira(u), largo = largo, grados = 70, color = { Color3.fromRGB(225, 235, 90), Color3.fromRGB(190, 215, 60) }, neon = true, n = 24 + n * 8, tam = 0.6 * A.escala(u) })
				for _, v in A.enCono(u, largo, 70) do
					A.danar(u, v, dano, "ÁCIDO", { empuje = 0 })
					A.estado(v, "acido", 3, 4 + n * 2, u)
					A.estado(v, "marcada", 3, 0.12, u)
				end
			end },
		{ nombre = "Pisotón", texto = "Se levanta y cae con todo: 30 / 45 alrededor, avienta y hace lentas a las enemigas.",
			espera = 14, carga = 0.45, pose = "pisoton", rango = 9,
			aviso = function(A, u, n) A.fx("aviso", { pos = A.pies(u), radio = 11 + n, dura = 0.45, color = Color3.fromRGB(255, 160, 60) }) end,
			usar = function(A, u, n)
				local r = 11 + n
				A.fx("anillo", { pos = A.pies(u), radio = r, color = Color3.fromRGB(170, 130, 85), neon = false, alto = 2.5 })
				A.fx("polvo", { pos = A.pies(u), n = 18, fuerza = 24 })
				A.fx("temblor", { fuerza = 1.6, pos = A.pos(u) })
				A.sonido("desplome", u, 1.2)
				for _, v in A.enemigos(u, A.pos(u), r) do
					A.danar(u, v, ({ 0, 30, 45 })[n], "PISOTÓN", { empuje = 0 })
					A.empujar(v, A.pos(u), 40, 24)
					A.estado(v, "lenta", 2.5, 0.35, u)
				end
			end },
	},
}
