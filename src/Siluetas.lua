-- Hormigas, reina y araña de pocas piezas: bloques grandes, dos tonos y una silueta por casta.
-- Mismo formato que Moldes: { grupo, nombre, tamaño, CFrame, color, forma }, con el piso en y = 0 y escala 1.
-- Lo que distingue a cada casta es la cabeza y las pinzas, no los adornos.
local V, F = Vector3.new, CFrame.new
local CLARO, OSCURO, NEGRO, OJO = 0xB5382A, 0x7E2822, 0x2A2022, 0x141012
local Y = 1.5 -- altura del centro del cuerpo

local function armador()
	local lista = {}
	local function caja(grupo, nombre, tam, pos, color)
		table.insert(lista, { grupo, nombre, tam, F(pos), color, 1 })
	end
	local function vara(grupo, nombre, a, b, grosor, color)
		table.insert(lista, { grupo, nombre, V(grosor, grosor, (b - a).Magnitude + grosor * 0.5), CFrame.lookAt((a + b) / 2, b), color, 1 })
	end
	return lista, caja, vara
end

local function patas(vara, cuantas, ancho, rodilla, pie, abre, grosor, tono)
	for _, x in { -1, 1 } do
		for i = 1, cuantas do
			local z = i - (cuantas + 1) / 2
			local grupo = "Pata" .. (if x < 0 then "I" else "D") .. i
			local r = V(x * rodilla.X, rodilla.Y, z * abre * 0.6)
			vara(grupo, "Femur", V(x * (ancho / 2 - 0.05), Y - 0.1, z * 0.45), r, grosor, tono)
			vara(grupo, "Tibia", r, V(x * pie, grosor * 0.4, z * abre), grosor * 0.75, NEGRO)
		end
	end
end

-- o: torax, gaster y cabeza = tamaños; lobulos = cabeza en forma de corazón; pinza = { largo, grosor }; pata = grosor
local function hormiga(o)
	local lista, caja, vara = armador()
	local t, g, c = o.torax, o.gaster, o.cabeza
	caja("Torax", "Torax", t, V(0, Y, 0), CLARO)
	caja("Torax", "Peciolo", V(0.45, 0.55, 0.6), V(0, Y - 0.05, t.Z / 2 + 0.2), OSCURO)
	local z = t.Z / 2 + 0.4
	caja("Gaster", "Gaster", g, V(0, Y + 0.1, z + g.Z / 2), OSCURO)
	caja("Gaster", "Banda", V(g.X + 0.06, g.Y + 0.06, g.Z * 0.2), V(0, Y + 0.1, z + g.Z * 0.42), CLARO)
	caja("Gaster", "Punta", V(g.X * 0.62, g.Y * 0.62, 0.45), V(0, Y, z + g.Z + 0.15), OSCURO)
	local y, cz = Y + 0.12, -(t.Z / 2 + c.Z / 2 - 0.05)
	local frente = cz - c.Z / 2
	caja("Cabeza", "Cabeza", c, V(0, y, cz), CLARO)
	for _, x in { -1, 1 } do
		local l = if x < 0 then "I" else "D"
		if o.lobulos then caja("Cabeza", "Lobulo", V(c.X * 0.42, c.Y * 0.9, o.lobulos), V(x * c.X * 0.29, y + c.Y * 0.08, cz + c.Z / 2 + o.lobulos * 0.35), CLARO) end
		caja("Ojo" .. l, "Ojo", V(0.26, 0.42, 0.44), V(x * c.X / 2, y + c.Y * 0.14, cz - c.Z * 0.2), OJO)
		local base = V(x * c.X * 0.2, y + c.Y * 0.42, frente + 0.15)
		local codo = base + V(x * 0.55, 0.6, -0.7)
		vara("Antena" .. l, "Base", base, codo, 0.15, NEGRO)
		vara("Antena" .. l, "Punta", codo, codo + V(x * 0.15, -0.35, -0.95), 0.15, NEGRO)
		local largo, grosor = o.pinza[1], o.pinza[2]
		local p0 = V(x * c.X * 0.3, y - c.Y * 0.28, frente + 0.1)
		local p1 = p0 + V(x * largo * 0.22, 0, -largo * 0.6)
		vara("Mandibula" .. l, "Base", p0, p1, grosor, NEGRO)
		vara("Mandibula" .. l, "Pinza", p1, p1 + V(-x * largo * 0.34, 0, -largo * 0.42), grosor * 0.8, NEGRO)
	end
	patas(vara, 3, t.X, V(1.4 + (o.abre or 0), 2.1), 2.2 + (o.abre or 0), 1.7, o.pata, OSCURO)
	return lista
end

local function reina()
	local lista, caja, vara = armador()
	caja("Torax", "Torax", V(1.4, 1.35, 1.9), V(0, Y + 0.15, 0), CLARO)
	caja("Torax", "Peciolo", V(0.6, 0.75, 0.6), V(0, Y, 1.15), OSCURO)
	-- abdomen de tres bloques grandes: es lo que la hace reina
	local z = 1.4
	for _, s in { { 1.9, 1.6, 1.3, OSCURO }, { 2.4, 2.1, 1.9, CLARO }, { 2.1, 1.8, 1.5, OSCURO }, { 1.2, 1, 0.6, CLARO } } do
		caja("Gaster", "Gaster", V(s[1], s[2], s[3]), V(0, Y + 0.2, z + s[3] / 2), s[4])
		z += s[3]
	end
	local c, y, cz = V(1.35, 1.1, 1.15), Y + 0.3, -1.45
	caja("Cabeza", "Cabeza", c, V(0, y, cz), CLARO)
	for _, x in { -1, 1 } do
		local l = if x < 0 then "I" else "D"
		caja("Ojo" .. l, "Ojo", V(0.24, 0.42, 0.42), V(x * c.X / 2, y + 0.15, cz - 0.2), OJO)
		local base = V(x * 0.3, y + 0.45, cz - 0.45)
		local codo = base + V(x * 0.5, 0.55, -0.6)
		vara("Antena" .. l, "Base", base, codo, 0.13, NEGRO)
		vara("Antena" .. l, "Punta", codo, codo + V(x * 0.15, -0.3, -0.85), 0.13, NEGRO)
		local p0 = V(x * 0.38, y - 0.32, cz - 0.5)
		local p1 = p0 + V(x * 0.14, 0, -0.42)
		vara("Mandibula" .. l, "Base", p0, p1, 0.24, NEGRO)
		vara("Mandibula" .. l, "Pinza", p1, p1 + V(-x * 0.24, 0, -0.3), 0.2, NEGRO)
	end
	patas(vara, 3, 1.4, V(1.6, 2.1), 2.4, 1.7, 0.26, OSCURO)
	return lista
end

local function arana()
	local lista, caja, vara = armador()
	local PELO, LOMO, MARCA = 0x4A3A36, 0x342826, 0xC2552F
	caja("Torax", "Torax", V(1.5, 0.95, 1.7), V(0, Y, 0), PELO)
	caja("Gaster", "Cintura", V(0.6, 0.5, 0.5), V(0, Y, 1), LOMO)
	caja("Gaster", "Gaster", V(2.3, 1.9, 2.5), V(0, Y + 0.5, 2.3), LOMO)
	caja("Gaster", "Marca", V(0.8, 0.12, 1.6), V(0, Y + 1.48, 2.3), MARCA)
	caja("Gaster", "Punta", V(1.2, 1, 0.5), V(0, Y + 0.4, 3.7), LOMO)
	caja("Cabeza", "Cabeza", V(1.15, 0.8, 0.7), V(0, Y + 0.02, -1.1), PELO)
	for _, x in { -1, 1 } do
		local l = if x < 0 then "I" else "D"
		caja("Ojo" .. l, "Ojo", V(0.28, 0.28, 0.12), V(x * 0.2, Y + 0.2, -1.47), 0xE8D9B0)
		caja("Ojo" .. l, "Ojito", V(0.16, 0.16, 0.12), V(x * 0.45, Y + 0.28, -1.47), 0xE8D9B0)
		local p0 = V(x * 0.28, Y - 0.25, -1.4)
		vara("Mandibula" .. l, "Base", p0, p0 + V(x * 0.05, -0.15, -0.35), 0.34, PELO)
		vara("Mandibula" .. l, "Pinza", p0 + V(x * 0.05, -0.2, -0.4), p0 + V(-x * 0.05, -0.75, -0.45), 0.2, NEGRO)
	end
	patas(vara, 4, 1.5, V(2, 2.9), 3.5, 1.9, 0.3, PELO)
	return lista
end

return {
	Obrera = hormiga({ torax = V(0.9, 0.85, 1.45), gaster = V(1.35, 1.2, 1.8), cabeza = V(1.35, 1.05, 1.2), pinza = { 0.75, 0.22 }, pata = 0.22 }),
	Soldado = hormiga({ torax = V(1, 0.9, 1.45), gaster = V(1.35, 1.2, 1.7), cabeza = V(1.85, 1.2, 1.45), pinza = { 1.25, 0.28 }, pata = 0.24 }),
	Major = hormiga({ torax = V(1.1, 1, 1.45), gaster = V(1.4, 1.25, 1.6), cabeza = V(2.3, 1.4, 1.5), lobulos = 0.55, pinza = { 1.2, 0.42 }, pata = 0.28, abre = 0.1 }),
	Supermajor = hormiga({ torax = V(1.25, 1.15, 1.5), gaster = V(1.45, 1.3, 1.6), cabeza = V(2.8, 1.65, 1.7), lobulos = 0.75, pinza = { 1.55, 0.54 }, pata = 0.34, abre = 0.2 }),
	Reina = reina(),
	Arana = arana(),
}
