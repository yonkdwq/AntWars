-- Cabezona: la soldado es casi pura cabeza. Muele semillas y enemigas, y pega con la cabezota.
local MIEL, CANELA, ROJIZO, OSCURO = 0xB16A33, 0x7C3B20, 0xAC4D22, 0x452319
local BRILLO, NOCHE = 0xAD5127, 0x1E1211
-- la embestida, por forma: Soldado, Major, Supermajor
local DANO, EMPUJE = { 28, 38, 49 }, { 30, 36, 42 }
local AVANCE, TARDA = 45, 1.2 -- studs que corre derecho (lo mismo que la Aplanadora) y en cuántos segundos
local TOMA, FIJA = 0.6, 0.4 -- lo que se agacha antes de salir (es el aviso para quitarse), y desde cuándo ya no puede girar
local APUNTA, LENTA = 2, 0.7 -- si deja apretado sigue apuntando: segundos en total, contando FIJA, y velocidad que pierde mientras. Al soltar ya no gira y sale a los TOMA - FIJA
local FRANJA = Color3.fromRGB(60, 225, 255) -- color de la franja del piso: que se lea en los seis mapas
local LADO = math.cos(math.rad(30)) -- a qué tan de lado le puede pegar a una que tiene pegada (antes hasta 50 grados)
local MAREA = 0.8 -- segundos que aturde a la que tope, sea del tamaño que sea
local ESPERA = 10
local IMPULSO, RAPIDEZ = 1, 0.2 -- si atina: segundos y cuánto más rápido corre
local ATURDE = 1.5 -- segundos clavada de cabeza si no le da a nadie
local CAE, LEVANTA = 0.14, 0.42 -- de esos: lo que tarda en irse de boca, y en volver a caer de patas

-- true si lo más cercano de la otra queda hacia donde va
local function deFrente(u, v, rumbo)
	local casco, desde = v.modelo:FindFirstChild("Casco"), u.raiz.Position
	local p = v.raiz.Position
	if casco then
		local q, t = casco.CFrame:PointToObjectSpace(desde), casco.Size / 2
		p = casco.CFrame:PointToWorldSpace(Vector3.new(math.clamp(q.X, -t.X, t.X), math.clamp(q.Y, -t.Y, t.Y), math.clamp(q.Z, -t.Z, t.Z)))
	end
	local d = (p - desde) * Vector3.new(1, 0, 1)
	return d.Magnitude < 0.5 or d.Unit:Dot(rumbo) > LADO
end
local CABEZA = { 0.72, 1.15, 1.47, 1.76 } -- tamaño de la cabeza por forma

-- cuánto hay que subir el cuerpo para que la cabeza (de tamaño c) no atraviese el piso.
-- baja = grados que el cuerpo apunta hacia abajo; nuca = grados que la cabeza dobla además del cuerpo
local PUNTAS = { {1.765,-0.425}, {1.525,-0.5}, {0.175,-0.5}, {0.005,0.68} } -- silueta sin las pinzas, que se entierran
local function alza(c, baja, nuca)
	local a, b = math.rad(baja), math.rad(baja + nuca)
	local cuello, menor = 1.45 - 0.95 * math.sin(a) + 0.15 * math.cos(a), math.huge
	for _, q in PUNTAS do menor = math.min(menor, cuello + c * (q[2] * math.cos(b) - q[1] * math.sin(b))) end
	return math.max(0, -menor)
end
-- un cuadro: el cuerpo y la cabeza por ángulos, y las demás partes en "o"
local function cuadro(c, t, baja, nuca, y, z, o)
	local k = o or {}
	k[1] = t
	k.Cuerpo = { 0, alza(c, baja, nuca) + y, z, -baja, k.lado or 0, k.tuerce or 0 }
	k.Cabeza = { -nuca, k.sacude or 0, 0 }
	k.lado, k.tuerce, k.sacude = nil, nil, nil
	return k
end
-- dobla las antenas hacia atrás lo necesario para que ninguna punta toque el piso en ese cuadro.
-- Medidas desde el cuello (adelante, arriba): dónde nacen, y de ahí el codo y la punta
local NACE, CODO, PUNTA = { 1.45, 0.32 }, { 0.34, 0.52 }, { 1.09, 0.16 }
local DOBLEZ = 112 -- más que esto y se encajan en la nuca
local function libra(c, k, holgura) -- holgura: por el ladeo del cuerpo y el paso de una pose a otra
	if not k.Cuerpo then return end
	local baja, nuca = -k.Cuerpo[4], -k.Cabeza[1]
	-- de cabeza, la cara se apoya en el piso: si se hunde, se lleva la base de las antenas
	if baja > 80 then k.Cuerpo[2] = math.max(k.Cuerpo[2], alza(c, baja, nuca) + 0.08) end
	local a, b = math.rad(baja), math.rad(baja + nuca)
	local cuello = 1.45 + k.Cuerpo[2] - 0.95 * math.sin(a) + 0.15 * math.cos(a)
	local v = k.Antenas or { 0, 0, 0 }
	local dobla = v[1]
	while dobla < DOBLEZ do
		local g, menor = math.rad(dobla), math.huge
		for _, q in { CODO, PUNTA } do
			local frente = NACE[1] + q[1] * math.cos(g) - q[2] * math.sin(g)
			local arriba = NACE[2] + q[2] * math.cos(g) + q[1] * math.sin(g)
			menor = math.min(menor, cuello + c * (arriba * math.cos(b) - frente * math.sin(b)))
		end
		if menor >= holgura then break end
		dobla += 2
	end
	k.Antenas = { dobla, v[2], v[3] }
end
-- Hay tres animaciones guardadas para el mismo modelo. Para cambiarla basta esta línea:
-- "nuestra", "chat" (la del PR 25) o "mezcla" (los movimientos de la nuestra con las antenas de Chat)
local ANIMACION = "mezcla"

-- todo es un solo movimiento: cabezazo -> impacto (si le da) o clavada -> levanta (si no). "suave" no frena en cada
-- cuadro y "entra" son los segundos que tarda en pasar de como venía a la pose nueva
local ANIMACIONES = {}
-- la de Claude: se prepara y rebota con más vuelo
ANIMACIONES.nuestra = function(n, c)
	return {
		-- se agacha con la cabeza atrás, sale estirada, da el latigazo y, si no encuentra a nadie, la cabeza la va jalando de boca
		cabezazo = {
			suave = true, entra = 0.08,
			{ 0 },
			cuadro(c, 0.14, -9, -24, -0.2, 0.9, { Mandibulas = 34, Antenas = { 40, 0, 0 }, Gaster = { -14, 0, 0 }, Patas1 = { 0, 16, 0 }, Patas2 = { 0, 14, 0 }, Patas3 = { 0, 12, 0 } }),
			cuadro(c, 0.22, -12, -30, -0.24, 1.15, { Mandibulas = 42, Antenas = { 50, 0, 0 }, Gaster = { -18, 0, 0 }, Patas1 = { 0, 22, 0 }, Patas2 = { 0, 18, 0 }, Patas3 = { 0, 16, 0 } }),
			cuadro(c, 0.31, 3, -14, 0.35, -0.3, { Mandibulas = 30, Antenas = { 58, 0, 0 }, Gaster = { 6, 0, 0 }, Patas1 = { 0, 10, 14 }, Patas2 = { 0, -26, 6 }, Patas3 = { 0, -38, 6 } }),
			cuadro(c, 0.4, 7, 20, 0.2, -1, { Mandibulas = -4, Antenas = { 30, 0, 0 }, Gaster = { -14, 0, 0 }, Patas1 = { 0, -16, 16 }, Patas2 = { 0, -34, 12 }, Patas3 = { 0, -42, 12 } }),
			cuadro(c, 0.52, 14, 22, 0, -1.1, { Mandibulas = -4, Antenas = { 10, 0, 0 }, Gaster = { -22, 0, 0 }, Patas1 = { 0, -24, 8 }, Patas2 = { 0, -26, 16 }, Patas3 = { 0, -34, 20 } }),
			cuadro(c, 0.68, 26, 19, 0, -1.2, { Mandibulas = 2, Antenas = { 0, 0, 0 }, Gaster = { -14, 0, 0 }, Patas1 = { 0, -10, 10 }, Patas2 = { 0, -10, 26 }, Patas3 = { 0, -20, 32 } }),
			cuadro(c, 0.86, 46, 12, 0, -1.35, { Mandibulas = 6, Antenas = { -10, 0, 0 }, Gaster = { -4, 0, 0 }, Patas1 = { 0, 10, 18 }, Patas2 = { 0, 8, 34 }, Patas3 = { 0, -6, 40 } }),
			cuadro(c, 1.15, 60, 8, 0, -1.4, { Mandibulas = 8, Antenas = { -14, 0, 0 }, Gaster = { 0, 0, 0 }, Patas1 = { 0, 14, 22 }, Patas2 = { 0, 10, 36 }, Patas3 = { 0, 0, 42 } }),
			{ 1.6 }, -- por si la interrumpen a medio camino: vuelve sola a sus patas
		},
		-- le dio: se frena de golpe contra la otra, el abdomen le pega el jalón, rebota y sacude la cabeza
		impacto = {
			suave = true, entra = 0.1,
			cuadro(c, 0, 9, 14, 0, -1.1, { Mandibulas = -4, Gaster = { -34, 0, 0 }, Antenas = { -30, 0, 0 }, Patas1 = { 0, 18, 0 }, Patas2 = { 0, 12, 0 }, Patas3 = { 0, -10, 6 } }),
			cuadro(c, 0.11, 10, 12, 0, -1.05, { Mandibulas = -4, Gaster = { -38, 0, 0 }, Antenas = { -36, 0, 0 }, Patas1 = { 0, 20, 0 }, Patas2 = { 0, 14, 0 }, Patas3 = { 0, -10, 6 } }),
			cuadro(c, 0.24, -11, -16, 0.1, 0.5, { Mandibulas = 22, Gaster = { -4, 0, 0 }, Antenas = { 34, 0, 0 }, Patas1 = { 0, 14, 16 }, Patas2 = { 0, 10, 0 }, Patas3 = { 0, 8, 0 } }),
			cuadro(c, 0.4, 4, 6, -0.16, 0.2, { sacude = 14, Mandibulas = 6, Gaster = { -10, 0, 0 }, Antenas = { -10, 0, 0 } }),
			cuadro(c, 0.52, 1, 0, 0, 0.05, { sacude = -12, Gaster = { 3, 0, 0 }, Antenas = { 12, 0, 0 } }),
			cuadro(c, 0.64, 0, 0, 0, 0, { sacude = 7 }),
			{ 0.82 },
		},
		-- hace fuerza, se destapa de un jalón, cae de patas y se sacude la tierra
		levanta = {
			suave = true, entra = 0.08,
			cuadro(c, 0, 92, 0, -0.05, -1.6, { Mandibulas = 8, Gaster = { 0, 0, 0 }, Patas = { 0, 0, 24 } }),
			cuadro(c, 0.12, 98, 0, -0.16, -1.6, { Mandibulas = 0, Gaster = { 20, 0, 0 }, Patas = { 0, 24, 8 } }),
			cuadro(c, 0.24, 66, -10, 0.25, -1.1, { Mandibulas = 26, Gaster = { -16, 0, 0 }, Patas = { 0, -8, 36 } }),
			cuadro(c, 0.36, 18, -16, 0.5, -0.4, { Mandibulas = 24, Gaster = { -22, 0, 0 }, Patas = { 0, 6, 26 } }),
			cuadro(c, 0.46, -4, 6, -0.3, 0, { Mandibulas = 0, Gaster = { 4, 0, 0 }, Patas = { 0, 0, 10 } }),
			cuadro(c, 0.58, 1, -6, 0.05, 0, { sacude = 18, Antenas = { 20, 0, 0 }, Gaster = { -5, 0, 0 } }),
			cuadro(c, 0.69, 0, -4, 0, 0, { sacude = -16, Antenas = { -14, 0, 0 } }),
			cuadro(c, 0.8, 0, 0, 0, 0, { sacude = 8 }),
			{ 0.95 },
		},
		-- antenas mientras está clavada; q = segundos desde que tocó el piso
		antenas = function(q) return { -30 + 12 * math.sin(q * 11), 0, 10 * math.sin(q * 8) } end,
	}
end
-- la de Chat: más contenida, y recoge las antenas al quedar clavada
ANIMACIONES.chat = function(n, c)
	return {
		-- se agacha con la cabeza atrás, sale estirada, da el latigazo y, si no encuentra a nadie, la cabeza la va jalando de boca
		cabezazo = {
			suave = true, entra = 0.08,
			{ 0 },
			cuadro(c, 0.14, -6, -15, -0.16, 0.68, { Mandibulas = 34, Antenas = { 40, 0, 0 }, Gaster = { -14, 0, 0 }, Patas1 = { 0, 16, 0 }, Patas2 = { 0, 14, 0 }, Patas3 = { 0, 12, 0 } }),
			cuadro(c, 0.22, -8, -19, -0.19, 0.83 + 0.06*n, { Mandibulas = 42, Antenas = { 50, 0, 0 }, Gaster = { -18, 0, 0 }, Patas1 = { 0, 22, 0 }, Patas2 = { 0, 18, 0 }, Patas3 = { 0, 16, 0 } }),
			cuadro(c, 0.31, 2, -8, 0.18, -0.39, { Mandibulas = 30, Antenas = { 58, 0, 0 }, Gaster = { 6, 0, 0 }, Patas1 = { 0, 10, 14 }, Patas2 = { 0, -26, 6 }, Patas3 = { 0, -38, 6 } }),
			cuadro(c, 0.4, 6, 12, 0.1, -1, { Mandibulas = 0, Antenas = { 30, 0, 0 }, Gaster = { -14, 0, 0 }, Patas1 = { 0, -16, 16 }, Patas2 = { 0, -34, 12 }, Patas3 = { 0, -42, 12 } }),
			cuadro(c, 0.52, 12, 18, 0, -1.1, { Mandibulas = 0, Antenas = { 10, 0, 0 }, Gaster = { -22, 0, 0 }, Patas1 = { 0, -24, 8 }, Patas2 = { 0, -26, 16 }, Patas3 = { 0, -34, 20 } }),
			cuadro(c, 0.68, 26, 19, 0, -1.2, { Mandibulas = 2, Antenas = { 0, 0, 0 }, Gaster = { -14, 0, 0 }, Patas1 = { 0, -10, 10 }, Patas2 = { 0, -10, 26 }, Patas3 = { 0, -20, 32 } }),
			cuadro(c, 0.86, 46, 12, 0, -1.35, { Mandibulas = 6, Antenas = { 40, 0, 0 }, Gaster = { -4, 0, 0 }, Patas1 = { 0, 10, 18 }, Patas2 = { 0, 8, 34 }, Patas3 = { 0, -6, 40 } }),
			cuadro(c, 1.15, 60, 8, 0, -1.4, { Mandibulas = 8, Antenas = { -14, 0, 0 }, Gaster = { 0, 0, 0 }, Patas1 = { 0, 14, 22 }, Patas2 = { 0, 10, 36 }, Patas3 = { 0, 0, 42 } }),
			{ 1.6 }, -- por si la interrumpen a medio camino: vuelve sola a sus patas
		},
		-- le dio: se frena de golpe contra la otra, el abdomen le pega el jalón, rebota y sacude la cabeza
		impacto = {
			suave = true, entra = 0.1,
			cuadro(c, 0, 9, 14, 0, -1.1, { Mandibulas = 0, Gaster = { -34, 0, 0 }, Antenas = { -30, 0, 0 }, Patas1 = { 0, 18, 0 }, Patas2 = { 0, 12, 0 }, Patas3 = { 0, -10, 6 } }),
			cuadro(c, 0.11, 10, 12, 0, -1.05, { Mandibulas = 0, Gaster = { -38, 0, 0 }, Antenas = { -36, 0, 0 }, Patas1 = { 0, 20, 0 }, Patas2 = { 0, 14, 0 }, Patas3 = { 0, -10, 6 } }),
			cuadro(c, 0.24, -8, -11, 0.09, 0.36, { Mandibulas = 22, Gaster = { -4, 0, 0 }, Antenas = { 34, 0, 0 }, Patas1 = { 0, 14, 16 }, Patas2 = { 0, 10, 0 }, Patas3 = { 0, 8, 0 } }),
			cuadro(c, 0.4, 4, 6, -0.16, 0.2, { sacude = 14, Mandibulas = 6, Gaster = { -10, 0, 0 }, Antenas = { -10, 0, 0 } }),
			cuadro(c, 0.52, 1, 0, 0, 0.05, { sacude = -12, Gaster = { 3, 0, 0 }, Antenas = { 12, 0, 0 } }),
			cuadro(c, 0.64, 0, 0, 0, 0, { sacude = 7 }),
			{ 0.82 },
		},
		-- hace fuerza, se destapa de un jalón, cae de patas y se sacude la tierra
		levanta = {
			suave = true, entra = 0.08,
			cuadro(c, 0, 92, 0, -0.05, -1.6, { Mandibulas = 8, Antenas = { 82, 0, 0 }, Gaster = { 0, 0, 0 }, Patas = { 0, 0, 24 } }),
			cuadro(c, 0.12, 98, 0, -0.16, -1.6, { Mandibulas = 0, Antenas = { 88, 0, 0 }, Gaster = { 20, 0, 0 }, Patas = { 0, 24, 8 } }),
			cuadro(c, 0.24, 66, -10, 0.25, -1.1, { Mandibulas = 26, Antenas = { 44, 0, 0 }, Gaster = { -16, 0, 0 }, Patas = { 0, -8, 36 } }),
			cuadro(c, 0.36, 18, -16, 0.5, -0.4, { Mandibulas = 24, Gaster = { -22, 0, 0 }, Patas = { 0, 6, 26 } }),
			cuadro(c, 0.46, -4, 6, -0.3, 0, { Mandibulas = 0, Gaster = { 4, 0, 0 }, Patas = { 0, 0, 10 } }),
			cuadro(c, 0.58, 1, -6, 0.05, 0, { sacude = 18, Antenas = { 20, 0, 0 }, Gaster = { -5, 0, 0 } }),
			cuadro(c, 0.69, 0, -4, 0, 0, { sacude = -16, Antenas = { -14, 0, 0 } }),
			cuadro(c, 0.8, 0, 0, 0, 0, { sacude = 8 }),
			{ 0.95 },
		},
		-- antenas mientras está clavada; q = segundos desde que tocó el piso
		antenas = function(q) return { 82 + 7 * math.sin(q * 11), 0, 10 * math.sin(q * 8) } end,
	}
end
-- la nuestra, sin enterrar las antenas ni encimar las pinzas
ANIMACIONES.mezcla = function(n, c)
	local a, b = ANIMACIONES.nuestra(n, c), ANIMACIONES.chat(n, c)
	for _, parte in { "cabezazo", "impacto", "levanta" } do
		for i, k in a[parte] do
			if type(k) ~= "table" then continue end -- suave y entra
			k.Antenas = b[parte][i].Antenas
			if k.Mandibulas then k.Mandibulas = math.max(0, k.Mandibulas) end
			libra(c, k, if parte == "cabezazo" and k[1] >= 0.4 then 1.1 else 0.45)
		end
	end
	a.antenas = b.antenas
	return a
end

local poses = {}
for n = 1, 3 do
	local c = CABEZA[n + 1]
	-- se echa para atrás rascando la tierra y sale corriendo con la cabeza agachada hasta que tope o se le acabe
	local embiste = {
		suave = true, entra = 0.08,
		{ 0 },
		cuadro(c, 0.2, -6, 14, -0.2, 0.7, { Mandibulas = 20, Antenas = { 40, 0, 0 }, Gaster = { -10, 0, 0 }, PataD1 = { 0, 26, 14 }, PataI1 = { 0, -10, 0 }, Patas2 = { 0, 14, 0 }, Patas3 = { 0, 12, 0 } }),
		cuadro(c, 0.4, -8, 18, -0.24, 0.95, { Mandibulas = 26, Antenas = { 50, 0, 0 }, Gaster = { -14, 0, 0 }, PataD1 = { 0, -24, 2 }, PataI1 = { 0, -14, 0 }, Patas2 = { 0, 18, 0 }, Patas3 = { 0, 16, 0 } }),
		cuadro(c, TOMA, -8, 20, -0.26, 1.05, { Mandibulas = 20, Antenas = { 54, 0, 0 }, Gaster = { -16, 0, 0 }, PataD1 = { 0, 20, 8 }, PataI1 = { 0, -16, 0 }, Patas2 = { 0, 20, 0 }, Patas3 = { 0, 18, 0 } }),
	}
	-- cuanto más pesa la cabeza, menos la agacha: si no, el cuerpo sube para que quepa y corre sin tocar el piso
	local agacha = ({ 20, 14, 9 })[n]
	for i = 1, 21 do
		local q = i * 0.06
		local paso = q * 19
		local k = { Mandibulas = 4, Antenas = { 40, 0, 0 }, Gaster = { -10 + 5 * math.sin(paso * 2), 0, 0 }, tuerce = 3 * math.sin(paso) }
		for p = 1, 3 do
			for l = -1, 1, 2 do
				local fase = paso + (if (p % 2 == 0) == (l == 1) then 0 else math.pi) -- tres patas en el piso y tres en el aire
				k["Pata" .. (if l == 1 then "D" else "I") .. p] = { 0, l * 30 * math.sin(fase), l * 18 * math.max(0, math.cos(fase)) }
			end
		end
		table.insert(embiste, cuadro(c, TOMA + q, 4, agacha, 0.05 * math.abs(math.sin(paso)), -0.6, k))
	end
	-- se acabó la carrera y no topó: se va de boca desde aquí, mientras llega el aviso del servidor de que quedó clavada
	for _, q in { { 0.12, 9, 4 }, { 0.26, 18, 10 }, { 0.42, 28, 16 } } do
		table.insert(embiste, cuadro(c, TOMA + 1.26 + q[1], q[2], agacha, 0, -0.6 - q[2] / 45, { Mandibulas = 4, Antenas = { 40, 0, 0 }, Gaster = { -10, 0, 0 }, Patas1 = { 0, 10, q[3] }, Patas2 = { 0, 0, q[3] }, Patas3 = { 0, -10, q[3] } }))
	end
	for _, k in embiste do
		if type(k) ~= "table" then continue end -- suave y entra
		libra(c, k, 0.45)
		for p = 1, 3 do -- pata por pata, igual que al correr: así no brincan al salir
			local v = k["Patas" .. p]
			if v then k["PataD" .. p], k["PataI" .. p], k["Patas" .. p] = v, { v[1], -v[2], -v[3] }, nil end
		end
	end
	table.insert(embiste, { TOMA + 1.8 }) -- por si la interrumpen a medio camino: vuelve sola a sus patas
	poses["embiste" .. n] = embiste
	-- deja apretado: sigue rascando agachada (rasca), y al soltar arranca desde ahí (suelta)
	local rasca, suelta = { suave = true, mantiene = true, entra = 0.08 }, { suave = true, entra = 0.08 }
	for i = 0, 8 do
		local k = table.clone(embiste[if i % 2 == 0 then 3 else 2])
		k[1] = i * 0.22
		table.insert(rasca, k)
	end
	for _, k in ipairs(embiste) do
		if k[1] >= FIJA then
			k = table.clone(k)
			k[1] -= FIJA
			table.insert(suelta, k)
		end
	end
	poses["rasca" .. n], poses["suelta" .. n] = rasca, suelta
	local a = ANIMACIONES[ANIMACION](n, c)
	poses["cabezazo" .. n], poses["impacto" .. n], poses["levanta" .. n] = a.cabezazo, a.impacto, a.levanta
	-- no le dio: termina de caer cada vez más rápido, se entierra, rebota y se queda pataleando de cabeza
	local clavada = { suave = true, mantiene = true, entra = CAE, acelera = true }
	for i = 0, 26 do
		local t = i * 0.07
		local q = math.max(0, t - CAE)
		local golpe, cansa = math.exp(-5 * q), 0.45 + 0.55 * math.exp(-0.9 * q)
		local baja = 90 + 9 * golpe * math.cos(q * 19)
		local mece = 9 * (1 - math.exp(-6 * q)) * cansa * math.sin(q * 7)
		local k = { lado = mece, tuerce = 7 * (1 - golpe) * math.sin(q * 4.6), Mandibulas = 10 + 5 * math.sin(q * 9) }
		k.Gaster = { -6 - 30 * golpe * math.cos(q * 17 - 0.9), -1.3 * mece, 0 } -- el abdomen llega tarde a todo
		k.Antenas = a.antenas(q)
		for p = 1, 3 do
			for l = -1, 1, 2 do
				local fase = p * 2.1 + (if l == 1 then 0 else math.pi)
				-- las patas se abren con el golpe y luego patalean, cada una a su tiempo
				k["Pata" .. (if l == 1 then "D" else "I") .. p] = { 24 * cansa * math.sin(q * 15 + fase), l * 26 * cansa * math.cos(q * 15 + fase) * (1 - golpe), l * (24 + 24 * golpe + 9 * math.sin(q * 15 + fase + 1)) }
			end
		end
		k = cuadro(c, t, baja, 0, -0.05 - 0.22 * golpe, -1.6, k)
		if ANIMACION == "mezcla" then libra(c, k, 0.8) end
		table.insert(clavada, k)
	end
	poses["clavada" .. n] = clavada
end

-- grietas que tiene v (las hace cualquier cabezona al morder)
local function grietas(v)
	local g = v.mem and v.mem.grietas
	return if g and os.clock() < g.hasta then g.n else 0
end
-- Las cuatro formas comparten el cuello y los puntos de giro de las poses.
local function variante(i)
	local lista = {}
	local function caja(g,x,y,z,u,v,w,c,par)
		table.insert(lista, {g,"caja",x,y,z,u,v,w,c,esp=par})
	end
	local function par(g,x,y,z,u,v,w,d,c)
		table.insert(lista, {g,"linea",x,y,z,u,v,w,d,c,esp=true})
	end
	local peso = ({0.82,1,1.13,1.28})[i]
	local T,H = "Torax","Cabeza"
	caja(T,0.78*peso,0.67,1.53,0,1.45,0,CANELA)
	caja(T,0.97*peso,0.58,0.76,0,1.72,-0.42,MIEL)
	caja(T,0.49,0.45,0.69,0,1.54,-0.96,OSCURO)
	caja(T,0.29,0.26,1.04,0,1.42,1.16,OSCURO)
	caja(T,0.42,0.48,0.27,0,1.57,0.97,CANELA)
	caja(T,0.54,0.45,0.34,0,1.55,1.42,ROJIZO)
	-- La frente cruza el centro sin cortes. La hendidura solo llega a la nuca.
	local ancho = ({0.61,0.75,0.84,0.91})[i]
	caja(H,ancho*1.79,1.02,1.35,0,1.61,-1.8,ROJIZO)
	caja(H,1.03,0.75,0.37,0,1.55,-2.53,CANELA)
	if i == 1 then
		caja(H,1.01,0.21,1.05,0,2.09,-1.79,BRILLO)
		caja(H,0.9,0.75,0.31,0,1.63,-1.1,ROJIZO)
	else
		caja(H,ancho-0.055,1.12,1.05,ancho*0.5+0.028,1.72,-1.48,ROJIZO,true)
		caja(H,ancho-0.19,0.30,0.82,ancho*0.5+0.03,2.19,-1.26,BRILLO,true)
		caja(H,ancho*1.38,0.15,0.59,0,2.094,-2.15,BRILLO)
	end
	caja(H,0.14,if i==1 then 0.29 else 0.215,0.25,ancho*0.92,1.76,-2.18,NOCHE,true)
	local d = ({0.235,0.31,0.35,0.38})[i]
	par("MandibulaD",0.42,1.45,-2.55,0.52,1.39,-2.93,d,OSCURO)
	par("MandibulaD",0.52,1.39,-2.93,0.155,1.35,-3.16,d*0.78,NOCHE)
	local largo = if i == 1 then 1.38 else 1
	par("AntenaD",0.4,1.92,-2.4,ancho+0.25,2.44,-2.74,0.1,CANELA)
	par("AntenaD",ancho+0.25,2.44,-2.74,ancho+0.39,2.08,-2.74-0.75*largo,0.128,MIEL)
	caja("Gaster",0.97,0.82,0.61,0,1.53,1.87,CANELA)
	caja("Gaster",1.31,1.03,0.92,0,1.56,2.37,OSCURO)
	caja("Gaster",1.03,0.18,0.72,0,2.08,2.33,0x64311F)
	caja("Cola",1.03,0.8,0.48,0,1.51,2.99,OSCURO)
	caja("Cola",0.59,0.46,0.28,0,1.49,3.31,NOCHE)
	-- Patas robustas y cortas: muslo gordo, rodilla baja, pantorrilla que se adelgaza y un pie que pisa.
	-- cadera z | rodilla x y z | tobillo x y z | punta x z
	for j,p in {{-0.48,1.36,1.98,-0.88,1.97,0.42,-1.42,2.4,-1.9},{0,1.46,1.96,0.06,2.16,0.42,0.12,2.62,0.16},{0.52,1.3,1.98,1.2,1.9,0.42,1.98,2.3,2.52}} do
		local g="PataD"..j
		par(g,0.33*peso,1.4,p[1],p[2],p[3],p[4],0.36*peso,MIEL)
		par(g,p[2],p[3],p[4],p[5],p[6],p[7],0.19*peso,CANELA)
		par(g,p[5],p[6],p[7],p[8],0.09*peso,p[9],0.13*peso,OSCURO)
	end
	return lista
end
local formas = {variante(1),variante(2),variante(3),variante(4)}

return {
	nombre = "Cabezona", cientifico = "Pheidole dentata", rol = "Tanque",
	lema = "Todo cabeza. Y la cabeza pega.",
	real = "Tiene dos castas muy distintas: obreras chicas y soldados con una cabeza enorme, llena de músculo para cerrar las mandíbulas. Cuando una obrera chica se topa con una hormiga de fuego, deja un rastro de olor hasta el nido y las soldados llegan a cortar en pedazos a la invasora. Muchas de sus parientes muelen semillas con esa cabeza.",
	stats = { vida = 1.14, dano = 0.76, velocidad = 0.86, espera = 1.12 },
	formas = { { vida = 62, dano = 11, velocidad = 33, escala = 0.85, espera = 0.5 } }, -- la obrera chica es otra cosa: ligera y rápida
	crece = { Cabeza = CABEZA, Gaster = { 0.95, 1, 1, 1 } },
	articulaciones = {
		Cabeza = { 0, 1.6, -0.95 }, Gaster = { 0, 1.5, 1.6 }, Cola = { 0, 1.52, 2.75 },
		MandibulaD = { 0.42, 1.45, -2.55 }, AntenaD = { 0.4, 1.92, -2.4 },
	},
	modelo = formas[2],
	modelosPorForma = formas,
	pasiva = { nombre = "Muele semillas", texto = "Cada mordida tuya le hace una grieta a la enemiga (hasta 3, duran 5 s). Muerdes 10 % más fuerte por grieta." },
	antesDeMorder = function(A, u, v, n) return n * (1 + 0.1 * grietas(v)) end,
	alMorder = function(A, u, v)
		if not A.viva(v) or not v.mem then return end
		local antes = grietas(v)
		v.mem.grietas = { n = math.min(3, antes + 1), hasta = os.clock() + 5 }
		if antes < 3 then
			A.fxPropio(u, "grieta", { modelo = v.modelo, n = antes + 1 })
			if antes == 2 then A.texto(v, "¡AGRIETADA!", Color3.fromRGB(255, 210, 140)) end
		end
	end,
	poses = poses,
	fx = {
		-- rayas oscuras sobre el lomo de la mordida: una por grieta
		grieta = function(C, p)
			local r = C.raiz(p.modelo)
			if not r then return end
			local s = p.modelo:GetAttribute("Talla") or 1
			local baja = 1.5 * (s - (p.modelo:GetAttribute("Escala") or 1)) -- la raíz no sube con lo que se ve
			C.sonido("morder", r.Position, 0.55 + 0.12 * p.n)
			C.efectos.estallido({ pos = r.Position + Vector3.new(0, s, 0), n = 5, tam = 0.28 * s, fuerza = 12, dura = 0.45, color = { Color3.fromRGB(120, 86, 58), Color3.fromRGB(60, 40, 30) } })
			local rayas = {}
			local z0 = ({ -0.5, 0.35, 1.9 })[p.n] or 0
			for i = 1, 4 do
				rayas[i] = { q = C.pieza({ Size = Vector3.new(0.13, 0.1, 0.62) * s, Color = Color3.fromRGB(34, 22, 17) }), cf = CFrame.new(((i - 2.5) * 0.42) * s, (1.05 + (i % 2) * 0.05) * s + baja, (z0 + (i % 2) * 0.24) * s) * CFrame.Angles(0, if i % 2 == 0 then 0.9 else 2.2, 0) }
			end
			C.cuadros(4.8, function(k)
				local rr = C.raiz(p.modelo)
				if not rr or p.modelo.Humanoid.Health <= 0 then error("ya no") end
				for _, x in rayas do
					x.q.CFrame = rr.CFrame * x.cf
					x.q.Transparency = math.max(0, k - 0.7) * 3.3
				end
			end, function() for _, x in rayas do x.q:Destroy() end end)
		end,
		-- Estrellas pixeladas de cuatro puntas, visibles de frente incluso desde arriba.
		mareo = function(C, p)
			local r = C.raiz(p.modelo)
			local hum = p.modelo:FindFirstChildOfClass("Humanoid")
			if not r or not hum then return end
			local s = p.modelo:GetAttribute("Escala") or 1
			-- giran alrededor de la cabeza y la siguen: clavada, la cabeza está en el piso y lo que queda arriba es el abdomen
			local cabeza
			for _, q in p.modelo:GetChildren() do
				if q:GetAttribute("Grupo") == "Cabeza" and (not cabeza or q.Size.X * q.Size.Y * q.Size.Z > cabeza.Size.X * cabeza.Size.Y * cabeza.Size.Z) then cabeza = q end
			end
			if not cabeza then return end
			local radio = cabeza.Size.X / 2 + 0.6 * s
			local estrellas = {}
			local Dibujitos = require(game:GetService("ReplicatedStorage"):WaitForChild("Dibujitos"))
			for i = 1, 3 do
				local gui = Instance.new("BillboardGui")
				gui.Name = "EstrellaMareo"
				gui.Adornee, gui.LightInfluence, gui.MaxDistance = cabeza, 0, 160
				gui.Size = UDim2.fromScale(0.01,0.01)
				Dibujitos.pintar("mareo", gui)
				gui.Parent = r
				game.Debris:AddItem(gui,p.dura+0.15)
				estrellas[i] = gui
			end
			C.cuadros(p.dura, function(k)
				if not r.Parent or not cabeza.Parent or hum.Health <= 0 then error("fin") end
				local cf, t = cabeza.CFrame, cabeza.Size / 2
				local arriba = math.abs(cf.XVector.Y) * t.X + math.abs(cf.YVector.Y) * t.Y + math.abs(cf.ZVector.Y) * t.Z + 0.45 * s -- lo que mide de alto, como esté volteada
				for i, gui in estrellas do
					local a = k * math.pi * 2 + i * math.pi * 2/3
					local tam = s * (0.88+0.09*math.sin(2*a)) * math.clamp(math.min(k*9,(1-k)*7),0.01,1)
					gui.Size = UDim2.fromScale(tam,tam)
					-- medido en Studio: aunque se llame WorldSpace, gira junto con la pieza
					gui.StudsOffsetWorldSpace = cf:VectorToObjectSpace(Vector3.new(radio*math.cos(a), arriba+0.2*s*math.sin(2*a), radio*math.sin(a)))
				end
			end, function() for _, gui in estrellas do gui:Destroy() end end)
		end,
		-- por dónde va a salir, solo para quien la juega: gira con ella y se marca más cuando ya quedó fija
		franja = function(C, p)
			local r = C.raiz(p.modelo)
			if not r then return end
			local s = p.modelo:GetAttribute("Escala") or 1
			local suelo = RaycastParams.new()
			suelo.FilterType = Enum.RaycastFilterType.Include
			suelo.FilterDescendantsInstances = { workspace.Mundo, workspace.Terrain }
			local trozos, n = {}, 15
			local largo = AVANCE / n
			for i = 1, n do
				trozos[i] = C.pieza({ Size = Vector3.new(3 * s, 0.12, largo * 0.72), Name = "Franja", Color = FRANJA, Transparency = 1, Position = r.Position })
			end
			-- mientras deja apretado ("Apuntando") el reloj se detiene en FIJA; en false, la atraparon y se quita
			local t = 0
			C.cuadros(TOMA + APUNTA, function(_, dt)
				local apunta = p.modelo:GetAttribute("Apuntando")
				if not r.Parent or apunta == false then error("fin") end
				t += dt
				if apunta then t = math.min(t, FIJA - 0.001) end
				if t >= TOMA then error("fin") end
				local dir = r.CFrame.LookVector * Vector3.new(1, 0, 1)
				if dir.Magnitude < 0.1 then return end
				dir = dir.Unit
				local y = r.Position.Y
				for i, q in trozos do
					local pos = r.Position + dir * (1.5 * s + (i - 0.5) * largo)
					local piso = workspace:Raycast(Vector3.new(pos.X, y + 2, pos.Z), Vector3.new(0, -14, 0), suelo)
					if piso then
						y = piso.Position.Y + 1.5 * s
						local frente = dir - piso.Normal * dir:Dot(piso.Normal) -- acostado sobre la rampa
						q.CFrame = CFrame.lookAt(piso.Position + piso.Normal * 0.12, piso.Position + piso.Normal * 0.12 + frente, piso.Normal)
						q.Transparency = if t < FIJA then 0.45 else 0.2
					else q.Transparency = 1 end
				end
			end, function() for _, q in trozos do q:Destroy() end end)
		end,
		-- donde cayó la cabeza: un hoyito oscuro con terrones levantados alrededor
		rajada = function(C, p)
			local r = p.radio
			for i = 1, 5 do -- fondo del hoyo, disparejo
				local a = i * 1.26
				local lado = r * C.azar:NextNumber(0.5, 0.75)
				local q = C.pieza({ Size = Vector3.new(lado, 0.1, lado), Color = Color3.fromRGB(58, 42, 30):Lerp(Color3.new(), i % 2 * 0.15), CFrame = CFrame.new(p.pos + Vector3.new(math.cos(a) * r * 0.28, 0.04 + i * 0.012, math.sin(a) * r * 0.28)) }, 2.4)
				task.delay(1.6, function() C.tween(q, 0.7, { Transparency = 1 }) end)
			end
			for i = 1, 13 do
				local a = i / 13 * math.pi * 2 + C.azar:NextNumber(-0.15, 0.15)
				local lado = r * C.azar:NextNumber(0.2, 0.36)
				local cf = CFrame.new(p.pos + Vector3.new(math.cos(a) * r * 0.78, 0, math.sin(a) * r * 0.78)) * CFrame.Angles(C.azar:NextNumber(-0.4, 0.4), a, C.azar:NextNumber(-0.4, 0.4))
				local q = C.pieza({ Size = Vector3.one * lado, Color = Color3.fromRGB(112, 84, 58):Lerp(Color3.fromRGB(78, 58, 40), C.azar:NextNumber()), CFrame = cf - Vector3.new(0, lado, 0) }, 2.4)
				C.tween(q, 0.16, { CFrame = cf + Vector3.new(0, lado * 0.15, 0) }, "Back")
				task.delay(1.7, function() C.tween(q, 0.6, { CFrame = cf - Vector3.new(0, lado, 0) }) end)
			end
		end,
	},
	habilidades = {
		{ nombre = "Cabeza ariete", texto = "Rasca la tierra 0.6 s y embiste derecho como toro, sin poder girar. Si dejas presionado, sigue apuntando hasta 2 s y sale al soltar: 28 / 38 / 49 a la primera que tope, y la avienta. La aturde 0.8 s, aunque sea más grande que tú. Si no le da a nadie, se queda clavada de cabeza y aturdida 1.5 s.",
			espera = ESPERA, carga = FIJA, ocupa = APUNTA + TARDA + 0.35 + ATURDE, mueve = true, mantener = true, rango = 30, -- la bot sale desde lejos, pero no tanto que se quede corta
			aviso = function(A, u, n)
				u.modelo:SetAttribute("Apuntando", nil)
				A.pose(u, "embiste" .. n)
				A.sonido("cavar", u, 0.6)
				A.fx("polvo", { pos = A.pies(u), n = 5, fuerza = 9 }) -- rasca la tierra
				A.fxSolo(u, "franja", { modelo = u.modelo })
				local serie = u.serie
				local function sigue() return A.viva(u) and u.serie == serie and not A.presa(u) end
				task.delay(FIJA / 2, function()
					if sigue() then A.fx("polvo", { pos = A.pies(u), n = 7, fuerza = 12 }) A.sonido("cavar", u, 0.75) end
				end)
			end,
			usar = function(A, u, n)
				local s, serie = A.escala(u), u.serie
				-- la jugadora sigue apretando: apunta hasta que suelte. La bot ya escogió a dónde (Laboratorio)
				if u.jugador and not u.soltada and not A.presa(u) then
					u.modelo:SetAttribute("Apuntando", true)
					A.pose(u, "rasca" .. n)
					A.estado(u, "pesada", APUNTA - FIJA + 0.1, LENTA, u)
					local rascada, sigue = 0, true
					A.durante(u, APUNTA - FIJA, 0.03, function(t)
						sigue = not A.presa(u)
						if t >= rascada then
							rascada = t + 0.44
							A.ocupar(u, 0.7)
							A.fx("polvo", { pos = A.pies(u), n = 5, fuerza = 9 })
							A.sonido("cavar", u, 0.65)
						end
						return u.soltada or not sigue
					end)
					if not A.viva(u) or u.serie ~= serie then return end
					A.quitar(u, "pesada")
					if not sigue or A.presa(u) then -- la atraparon mientras apuntaba
						u.modelo:SetAttribute("Apuntando", false)
						A.pose(u, nil)
						return
					end
					u.modelo:SetAttribute("Apuntando", nil)
					A.pose(u, "suelta" .. n)
				end
				-- ya escogió a dónde: se planta y no gira, para que se le puedan quitar
				if not A.presa(u) then A.plantar(u, TOMA - FIJA, TOMA - FIJA + 0.1) end
				A.ocupar(u, TOMA - FIJA + 0.25)
				if not A.esperar(u, TOMA - FIJA) then return end
				A.ocupar(u, TARDA + 0.45)
				A.embestir(u, AVANCE, TARDA, TARDA + 0.35)
				local salida, rumbo = u.fijo, A.mira(u)
				local presa
				local antes, trabada, parada, polvo = A.pos(u), 0, 0, 0
				-- espera un poco más de lo que dura: el servidor ve llegar a la jugadora con retraso
				A.durante(u, TARDA + 0.35, 0.03, function(t)
					if u.fijo ~= salida or A.presa(u) then return true end -- la aventaron o la atraparon a media carrera
					for _, v in A.topa(u, 1.5 * s) do -- a la que tiene pegada pero de lado no se la lleva: parecía que la jalaba
						if deFrente(u, v, rumbo) then presa = v break end
					end
					if presa then return true end
					if t >= polvo and t < TARDA then
						polvo = t + 0.18
						A.fx("polvo", { pos = A.frente(u, -1.4 * s), n = 5, fuerza = 12 })
					end
					-- un muro: enfrente y ya sin avanzar
					local paso = A.plano(A.pos(u) - antes).Magnitude
					antes = A.pos(u)
					trabada = if t > 0.3 and paso < 0.3 and A.muro(u, rumbo, 3 * s) then trabada + 1 else 0
					-- ya acabó y no va a llegar más lejos: que se clave de una vez, sin quedarse moviendo las patas
					parada = if t >= TARDA and paso < 0.1 then parada + 1 else 0
					return trabada >= 5 or parada >= 3 or (not u.jugador and t >= TARDA)
				end)
				if not A.viva(u) or u.serie ~= serie then return end
				if u.fijo ~= salida or A.presa(u) then
					if u.fijo == salida then A.mover(u, Vector3.zero, 0.06) end -- si no la empujó nadie más, aquí se acaba la carrera
					A.pose(u, nil)
					u.proxima = os.clock() + 0.3
					return
				end
				if presa then
					A.pose(u, "impacto" .. n)
					A.mover(u, Vector3.zero, 0.06)
					u.proxima = os.clock() + 0.3
					local dir = A.plano(A.pos(presa) - A.pos(u))
					dir = if dir.Magnitude > 0.2 then dir.Unit else rumbo
					A.fx("estallido", { pos = A.pos(presa), color = { Color3.fromRGB(230, 205, 160), Color3.fromRGB(95, 62, 40) }, n = 12, fuerza = 24, tam = 0.5 })
					A.fx("temblor", { fuerza = 0.5 + 0.3 * n, pos = A.pos(u) })
					A.sonido("golpe", u, 0.5)
					A.danar(u, presa, DANO[n], "CABEZAZO", { empuje = 0 })
					-- aturdir y aventar gastan el mismo turno de control: a la que aturde se le empuja aparte
					if presa.forma and A.estado(presa, "aturdida", MAREA, nil, u) then
						A.empujar(presa, A.pos(presa) - dir, EMPUJE[n], 14)
					else
						A.aventar(u, presa, dir, EMPUJE[n], 14)
					end
					A.estado(u, "rapida", IMPULSO, RAPIDEZ, u)
					return
				end
				A.mover(u, Vector3.zero, 0.06, false, ATURDE) -- clavada tampoco gira
				A.estado(u, "aturdida", ATURDE, nil, u)
				A.pose(u, "clavada" .. n)
				-- la tierra vuela cuando la cabeza toca el piso, no antes
				task.wait(CAE - 0.07) -- el aviso tarda un poco en llegar a las pantallas
				if not A.viva(u) or u.serie ~= serie then return end
				local pos = A.frente(u, 2.6 * s)
				A.fxPropio(u, "mareo", { modelo = u.modelo, dura = ATURDE - CAE })
				A.fx("temblor", { fuerza = 0.2 + 0.15 * n, pos = pos })
				A.fxPropio(u, "rajada", { pos = pos, radio = 1.6 * s })
				A.fx("polvo", { pos = pos, n = 12, fuerza = 16 })
				A.sonido("desplome", u, 1.3)
				A.texto(u, "¡CLAVADA!", Color3.fromRGB(255, 210, 140))
				task.wait(ATURDE - CAE + 0.07 - LEVANTA)
				if A.viva(u) and u.serie == serie then A.pose(u, "levanta" .. n) end
			end },
	},
}
