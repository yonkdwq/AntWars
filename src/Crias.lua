-- Script en ServerScriptService. Pone huevos, larvas y capullos en los dos nidos.
local Config = require(game.ReplicatedStorage:WaitForChild("Config"))
-- El mapa se arma en varias etapas. Aparicion2 se añade después de los dos nidos.
-- Modelos de bloques en studs, con el piso en y = 0.
local moldes = {
	Huevo = {
		{ "Centro", "efddb8", Vector3.new(1.34, 1.2, 1.47), Vector3.new(0, 0.6, 0), 0 },
		{ "Punta", "e7d2ac", Vector3.new(1.01, 0.84, 0.28), Vector3.new(0, 0.58, -0.875), 0 },
		{ "Base", "debf96", Vector3.new(1.13, 0.96, 0.25), Vector3.new(0, 0.56, 0.86), 0 },
		{ "Brillo", "fff0cc", Vector3.new(0.99, 0.19, 1.14), Vector3.new(0, 1.295, -0.04), 0 },
	},
	Larva = {
		{ "Pliegue1", "e0c99f", Vector3.new(0.72, 0.6264, 0.57), Vector3.new(0.385629, 0.3132, -1.271495), -1.0955 },
		{ "Pliegue2", "f1deb5", Vector3.new(0.96, 0.8352, 0.57), Vector3.new(0.025911, 0.4176, -1.008228), -0.7825 },
		{ "Dorso2", "fff0ca", Vector3.new(0.6816, 0.17, 0.45), Vector3.new(0.025911, 0.9202, -1.008228), -0.7825 },
		{ "Pliegue3", "e0c99f", Vector3.new(1.18, 1.0266, 0.57), Vector3.new(-0.235266, 0.5133, -0.64699), -0.4695 },
		{ "Dorso3", "f6e4bf", Vector3.new(0.8378, 0.17, 0.45), Vector3.new(-0.235266, 1.1116, -0.64699), -0.4695 },
		{ "Pliegue4", "f1deb5", Vector3.new(1.32, 1.1484, 0.57), Vector3.new(-0.372524, 0.5742, -0.222883), -0.1565 },
		{ "Dorso4", "fff0ca", Vector3.new(0.9372, 0.17, 0.45), Vector3.new(-0.372524, 1.2334, -0.222883), -0.1565 },
		{ "Pliegue5", "e0c99f", Vector3.new(1.36, 1.1832, 0.57), Vector3.new(-0.372524, 0.5916, 0.222883), 0.1565 },
		{ "Dorso5", "f6e4bf", Vector3.new(0.9656, 0.17, 0.45), Vector3.new(-0.372524, 1.2682, 0.222883), 0.1565 },
		{ "Pliegue6", "f1deb5", Vector3.new(1.26, 1.0962, 0.57), Vector3.new(-0.235266, 0.5481, 0.64699), 0.4695 },
		{ "Dorso6", "fff0ca", Vector3.new(0.8946, 0.17, 0.45), Vector3.new(-0.235266, 1.1812, 0.64699), 0.4695 },
		{ "Pliegue7", "e0c99f", Vector3.new(1.08, 0.9396, 0.57), Vector3.new(0.025911, 0.4698, 1.008228), 0.7825 },
		{ "Dorso7", "f6e4bf", Vector3.new(0.7668, 0.17, 0.45), Vector3.new(0.025911, 1.0246, 1.008228), 0.7825 },
		{ "Pliegue8", "f1deb5", Vector3.new(0.78, 0.6786, 0.57), Vector3.new(0.385629, 0.3393, 1.271495), 1.0955 },
		{ "Cabeza", "b58252", Vector3.new(0.55, 0.54, 0.55), Vector3.new(0.83, 0.29, -1.49), 0 },
		{ "Boca", "825136", Vector3.new(0.16, 0.2, 0.3), Vector3.new(1.12, 0.23, -1.53), 0 },
	},
	Capullo = {
		{ "Seda", "dcb67c", Vector3.new(1.52, 1.36, 2.7), Vector3.new(0, 0.68, 0), 0 },
		{ "Polo", "d0a36c", Vector3.new(1.24, 1.11, 0.42), Vector3.new(0, 0.67, -1.56), 0 },
		{ "Extremo", "bb8d54", Vector3.new(0.92, 0.8, 0.22), Vector3.new(0, 0.64, -1.88), 0 },
		{ "Polo", "d0a36c", Vector3.new(1.24, 1.11, 0.42), Vector3.new(0, 0.67, 1.56), 0 },
		{ "Extremo", "bb8d54", Vector3.new(0.92, 0.8, 0.22), Vector3.new(0, 0.64, 1.88), 0 },
		{ "Lomo", "f2d6a1", Vector3.new(1.12, 0.2, 2.45), Vector3.new(0, 1.46, 0), 0 },
		{ "Cierre", "855237", Vector3.new(0.49, 0.48, 0.11), Vector3.new(0, 0.62, -2.045), 0 },
		{ "Hebra", "ffe7b8", Vector3.new(0.19, 0.06, 1.45), Vector3.new(-0.33, 1.59, 0.28), 0 },
	},
}

local function vestir(m, base, escala, tono)
	for _, pieza in moldes[m.Name] do
		local p = Instance.new("Part")
		p.Name = pieza[1]
		p.Size = pieza[3] * escala
		p.CFrame = base * CFrame.new(pieza[4] * escala) * CFrame.Angles(0, pieza[5], 0)
		p.Anchored = true
		p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
		p.Material = Enum.Material.SmoothPlastic
		p.Color = Color3.fromHex(if tono and pieza[1] == "Centro" then tono else pieza[2])
		p.Parent = m
	end
end

-- Dónde va cada montón: { cuarto, grados, distancia al centro en bloques, tipo }. Van contra las paredes;
-- el paso de la rampa a la sala queda libre. Nada choca.
local MONTONES = {
	{ "cria", 35, 2.7, "Huevo" }, { "cria", 62, 2.9, "Larva" }, { "cria", 88, 2.8, "Huevo" }, { "cria", 114, 2.9, "Capullo" },
	{ "cria", 140, 2.9, "Larva" }, { "cria", 166, 2.9, "Huevo" }, { "cria", 192, 2.8, "Capullo" }, { "cria", 100, 1.5, "Larva" },
	-- recién puestos, en la orilla de la sala de la reina. Entre 205 y 262 grados va libre: ahí se nace
	{ "reina", 262, 5.6, "Huevo" }, { "reina", 283, 5.9, "Huevo" }, { "reina", 205, 5.9, "Larva" },
}

local function decorar(mapa)
	if not mapa.Parent or mapa:FindFirstChild("Crias") then return end
	local crias = Instance.new("Folder")
	crias.Name = "Crias"
	local suelo = RaycastParams.new()
	suelo.FilterType = Enum.RaycastFilterType.Include
	suelo.FilterDescendantsInstances = { workspace.Terrain, workspace:FindFirstChild("Mundo") }

	for c = 1, 2 do
		local azar = Random.new(77) -- la misma semilla: los dos nidos quedan iguales
		local nido = Instance.new("Folder")
		nido.Name = "Nido" .. c
		nido.Parent = crias
		local vuelta = if c == 1 then 0 else math.pi
		local function colocar(tipo, centro, x, z, y, grados, escala, tono)
			local pos = (CFrame.new(centro) * CFrame.Angles(0, vuelta, 0)):PointToWorldSpace(Vector3.new(x, 0, z))
			local golpe = workspace:Raycast(pos, Vector3.new(0, -18, 0), suelo)
			if not golpe then return end
			local m = Instance.new("Model")
			m.Name = tipo
			vestir(m, CFrame.new(golpe.Position + Vector3.new(0, y, 0)) * CFrame.Angles(0, vuelta + math.rad(grados), 0), escala, tono)
			m.Parent = nido
		end
		for _, q in MONTONES do
			local cam, ang = Config.CAMARAS[q[1]], math.rad(q[2])
			local centro = Config.punto(c, cam.i + math.cos(ang) * q[3], cam.k + math.sin(ang) * q[3], cam.capa)
			if q[4] == "Huevo" then
				-- montoncito: una capa abajo, otra encima y uno en la punta
				for capa, cuantos in { 7, 3, 1 } do
					local radio = ({ 2, 0.95, 0 })[capa]
					for n = 1, cuantos do
						local a = n / cuantos * 2 * math.pi + capa
						colocar("Huevo", centro, math.cos(a) * radio, math.sin(a) * radio, (capa - 1) * 1.05, azar:NextNumber(0, 360), azar:NextNumber(0.92, 1.12), if n % 2 == 0 then "FFF6E6" else "F4E8D1")
					end
				end
				colocar("Huevo", centro, 0.1, 0.1, 0, 20, 1, "F9EDD4")
			elseif q[4] == "Larva" then
				for n = 1, 4 do
					local a = n * 1.7 + azar:NextNumber(-0.3, 0.3)
					colocar("Larva", centro, math.cos(a) * 2.2, math.sin(a) * 2.2, 0, azar:NextNumber(0, 360), azar:NextNumber(0.75, 1.2))
				end
			else
				for n = 1, 5 do
					colocar("Capullo", centro, (n - 3) * 1.75, azar:NextNumber(-0.5, 0.5), 0, azar:NextNumber(-16, 16), azar:NextNumber(0.95, 1.15))
				end
				colocar("Capullo", centro, -0.8, 0, 1.45, 12, 1)
			end
		end
	end
	for _, p in mapa:GetChildren() do
		if p.Name == "Huevo" and p:IsA("Part") then p.Transparency = 1 end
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
