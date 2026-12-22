-- Script en ServerScriptService. Usa los bloques de cría de Mundo como referencias.
-- El mapa se arma en varias etapas. Aparicion2 se añade después de los dos nidos.
local function ovalo(modelo, nombre, base, escala, tam, centro, giro, tono)
	local p = Instance.new("Part")
	p.Name = nombre
	p.Size = tam * escala
	p.CFrame = base * CFrame.new(centro * escala) * CFrame.Angles(0, giro, 0)
	p.Anchored = true
	p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
	p.Material = Enum.Material.SmoothPlastic
	p.Color = Color3.fromHex(tono)
	local malla = Instance.new("SpecialMesh")
	malla.MeshType = Enum.MeshType.Sphere
	malla.Parent = p
	p.Parent = modelo
end

local formas = {}

function formas.Huevo(m, base, s, tono)
	ovalo(m, "Cascaron", base, s, Vector3.new(0.91, 0.86, 1.36), Vector3.new(0, 0.43, 0), 0, tono)
end

function formas.Larva(m, base, s)
	-- La curva y los extremos más finos permiten distinguirla desde arriba.
	local anchos = { 0.62, 0.85, 1.02, 1.12, 1.15, 1.08, 0.91, 0.67 }
	for i, ancho in anchos do
		local a = (i - 4.5) * 0.335
		local x, z = 1.17 * (1 - math.cos(a)) - 0.31, 1.17 * math.sin(a)
		local alto = ancho * 0.95
		ovalo(m, "Pliegue" .. i, base, s, Vector3.new(ancho, alto, 0.78),
			Vector3.new(x, alto / 2, z), a, if i % 2 == 0 then "F3E7C9" else "EADBBC")
	end
	ovalo(m, "Cabeza", base, s, Vector3.new(0.45, 0.45, 0.51), Vector3.new(0.71, 0.23, -1.19), -1.36, "CFA471")
end

function formas.Capullo(m, base, s)
	-- Seda opaca, con un extremo ligeramente más oscuro.
	ovalo(m, "Seda", base, s, Vector3.new(1.25, 1.16, 3.04), Vector3.new(0, 0.58, 0), 0, "E1CA9F")
	ovalo(m, "Polo", base, s, Vector3.new(0.87, 0.82, 1.14), Vector3.new(0, 0.56, -1.01), 0, "D5B987")
	ovalo(m, "Cierre", base, s, Vector3.new(0.32, 0.30, 0.26), Vector3.new(0, 0.56, -1.51), 0, "987046")
end

local function decorar(mapa)
	if not mapa.Parent or mapa:FindFirstChild("Crias") then return end
	local grupos = { {}, {} }
	for _, p in mapa:GetChildren() do
		if p.Name == "Huevo" and p:IsA("Part") then
			table.insert(grupos[if p.Position.X < 0 then 1 else 2], p)
		end
	end
	-- Si cambia la distribución original, conservar la decoración de Mundo.
	if #grupos[1] ~= 12 or #grupos[2] ~= 12 then return end

	local crias = Instance.new("Folder")
	crias.Name = "Crias"
	local suelo = RaycastParams.new()
	suelo.FilterType = Enum.RaycastFilterType.Include
	suelo.FilterDescendantsInstances = { workspace.Terrain, workspace:FindFirstChild("Mundo") }

	for c, marcas in grupos do
		local nido = Instance.new("Folder")
		nido.Name = "Nido" .. c
		nido.Parent = crias
		local vuelta = if c == 1 then 0 else math.pi
		table.sort(marcas, function(a, b)
			local x, y = a.Position, b.Position
			if x.X ~= y.X then return math.abs(x.X) > math.abs(y.X) end
			return math.abs(x.Z) > math.abs(y.Z)
		end)
		local function colocar(tipo, indice, dx, dz, grados, escala, tono)
			local punto = marcas[indice]
			local piso = punto.Position - Vector3.yAxis * (punto.Size.Y / 2)
			local origen = CFrame.new(piso) * CFrame.Angles(0, vuelta, 0)
			local pos = origen:PointToWorldSpace(Vector3.new(dx, 0, dz))
			local golpe = workspace:Raycast(pos + Vector3.yAxis * 2, -Vector3.yAxis * 4, suelo)
			if golpe then pos = golpe.Position end
			local base = CFrame.new(pos) * CFrame.Angles(0, vuelta + math.rad(grados), 0)
			local m = Instance.new("Model")
			m.Name = tipo
			formas[tipo](m, base, escala, tono)
			m.Parent = nido
		end

		colocar("Huevo", 5, -0.52, -0.51, 24, 1, "FFF4DC")
		colocar("Huevo", 5, 0.52, -0.43, -12, 0.93, "F4E8D1")
		colocar("Huevo", 5, 0.01, 0.56, 68, 0.9, "FFF6E6")
		colocar("Huevo", 2, 0.41, 0.19, 52, 0.86, "F9EDD4")
		colocar("Huevo", 2, -0.37, -0.47, 29, 1, "F6E7C8")
		colocar("Larva", 8, 0.14, 0.36, -37, 1)
		colocar("Larva", 9, -0.52, -0.54, 129, 0.83)
		colocar("Capullo", 11, -0.42, 0.48, 17, 0.96)
		colocar("Capullo", 12, -0.32, -0.33, 57, 0.86)
	end
	for _, marcas in grupos do
		for _, p in marcas do p.Transparency = 1 end
	end
	crias.Parent = mapa
end

local function observar(mapa)
	if mapa.Name ~= "Mapa" or not mapa:IsA("Folder") then return end
	if mapa:FindFirstChild("Aparicion2") then
		decorar(mapa)
	else
		local conexion
		conexion = mapa.ChildAdded:Connect(function(hijo)
			if hijo.Name == "Aparicion2" then
				conexion:Disconnect()
				decorar(mapa)
			end
		end)
	end
end

workspace.ChildAdded:Connect(observar)
local actual = workspace:FindFirstChild("Mapa")
if actual then observar(actual) end
