-- Ejemplo completo para las demás especies: modelo propio, poses, pasiva y habilidad.
local NEGRO, CAFE, CANELA, OSCURO = 0x2B211E, 0x4A2F24, 0x8A5230, 0x1A1413
-- por forma: Soldado, Major, Supermajor
local DANO = { 14, 20, 28 }
local APRIETA = { 2, 3, 4 } -- vida por segundo que le quita mientras la carga
local AGUANTA, CLICS = 3, 12 -- segundos que la trae cargando, y clics con los que se zafa (cuentan 5 por segundo)
local FRENO = 0.2 -- velocidad que pierde mientras carga
local ATINA, FALLA = 9, 4 -- segundos de recarga

return {
	nombre = "Hormiga carpintera gigante", cientifico = "Camponotus gigas", rol = "Tanque",
	lema = "Te muerde, te alza y te lleva a donde quiere.",
	real = "De las hormigas más grandes del mundo: la soldado pasa de 2.5 cm. No tiene aguijón. Muerde, dobla el abdomen hacia el frente y rocía ácido fórmico en la herida.",
	stats = { vida = 1.2, dano = 0.82, velocidad = 0.88, espera = 1.1 },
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
		mordisco = { { 0 }, { 0.18, Cuerpo = { 0, 0.2, 0.5, 8, 0, 0 }, Cabeza = { 8, 0, 0 }, Mandibulas = 55 }, { 0.28, Cuerpo = { 0, 0, -1, -8, 0, 0 }, Cabeza = { -10, 0, 0 }, Mandibulas = 0 }, { 0.6 } },
		alzar = { mantiene = true, { 0, Cuerpo = { 0, 0, -1, -8, 0, 0 }, Cabeza = { -10, 0, 0 }, Mandibulas = 20 }, { 0.2, Cuerpo = { 0, 0.4, 0, 14, 0, 0 }, Cabeza = { 30, 0, 0 }, Mandibulas = 22, Antenas = { 30, 0, 0 }, Gaster = { 12, 0, 0 } } },
	},
	habilidades = {
		{ nombre = "Alzar", texto = "Muerde (14 / 20 / 28), alza a la enemiga con la cabeza y se la lleva hasta 3 s, apretándola (2 / 3 / 4 de vida por segundo); tú sigues caminando, un poco más lento. La Soldado puede con obreras y soldados; la Major, también con majors; la Supermajor, con todas. Ella puede morderte, y se zafa con 12 saltos o clics.",
			espera = ATINA, carga = 0.25, ocupa = AGUANTA + 0.6, pose = "mordisco", rango = 6,
			cuando = function(A, u) return u.blanco ~= nil and u.blanco.forma <= u.forma end,
			usar = function(A, u, n)
				local v = A.objetivo(u, u.f.alcance + 1, 90)
				A.sonido("morder", u, 0.6)
				if not v then return FALLA end
				A.danar(u, v, DANO[n], "PRESA", { empuje = 0 })
				if not A.viva(v) then return ATINA end
				if v.forma > u.forma or v.fija then
					A.texto(u, "¡PESA MUCHO!", Color3.fromRGB(255, 210, 140))
					return FALLA
				end
				A.pose(u, "alzar")
				local serie = u.serie
				task.spawn(function()
					task.wait(0.5)
					while A.viva(u) and A.viva(v) and v.agarre and v.agarre.de == u do
						A.danar(u, v, APRIETA[n], nil, { tic = true, empuje = 0 })
						task.wait(1)
					end
				end)
				local cargo = A.agarrar(u, v, AGUANTA, CLICS, FRENO)
				if A.viva(u) and u.serie == serie then A.pose(u, nil) end
				return if cargo then ATINA else FALLA
			end },
	},
}
