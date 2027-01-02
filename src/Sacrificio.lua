-- Sacrificio de la Cephalotes Supermajor. ModuleScript de ServerScriptService.
-- Se planta en el paso estrecho del túnel de la araña de su nido, cierra el escudo y ahí se queda.
-- El tapón es una unidad más (tipo "tapon"): nadie la controla, no se mueve y se rompe a mordidas.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("Config"))
local Cuerpos = require(script.Parent.Cuerpos)
local Tierra = require(script.Parent.Tierra)
local Vestidor = require(script.Parent.Vestidor)
local S = Config.SACRIFICIO
local V = Vector3.new

local Sacrificio = {}
local P, A
local tapones = {} -- [colonia] = la que está puesta

local function avisar(colonia, texto, color)
	for _, j in Players:GetPlayers() do
		if P.coloniaDe(j) == colonia then P.Aviso:FireClient(j, texto, color) end
	end
end
local function puesto(c)
	local e = tapones[c]
	return e ~= nil and not e.muerta and e.modelo.Parent ~= nil
end

function Sacrificio.puede(u)
	local m = Tierra.paso(u.colonia)
	local motivo
	if not m then return false end
	local p = m:PointToObjectSpace(u.raiz.Position)
	if (p - V(0, p.Y, -12)).Magnitude > S.cerca or math.abs(p.Y) > 14 or p.Z > 0 then motivo = "Hazlo en tu despensa, en la salida del túnel de la araña"
	elseif puesto(u.colonia) then motivo = "Ese túnel ya lo tapó otra"
	elseif Tierra.viva("tunel" .. u.colonia) then motivo = "Todavía está tapado con tierra: no hace falta" end
	if motivo and u.jugador then P.Aviso:FireClient(u.jugador, motivo, Color3.fromRGB(255, 200, 130)) end
	return motivo == nil
end

-- dónde queda parada, viendo hacia el túnel. Metida, el escudo cerrado queda en la orilla de las rocas y el cuerpo atrás, en la despensa
local function sitio(m, s, metida)
	local p = m * V(0, 1.5 * s, if metida then -3.8 * s else -(4 * s + 3))
	return CFrame.lookAt(p, p - m.LookVector)
end

-- se planta en el hueco con el escudo cerrado. true si aguantó todo el tiempo: ni la mataron, ni la aturdieron, ni canceló, ni acabó la partida
local function plantar(u, m)
	local s = A.escala(u)
	u.raiz.Anchored = true
	u.modelo:PivotTo(sitio(m, s, true))
	A.pose(u, "cerrar")
	A.sonido("cavar", u, 0.7)
	local cerrada, t0 = false, os.clock()
	A.durante(u, S.tarda, 0.1, function(t)
		if t < 0.4 then u.repetida = false end
		if t >= 0.3 and not cerrada then
			cerrada = true
			A.pose(u, "puerta")
		end
		return u.repetida
	end)
	return not u.repetida and A.viva(u) and A.tiene(u, "plantada") and os.clock() - t0 >= S.tarda
end

-- la que se queda: el mismo cuerpo, con sus colores y su tamaño
local function tapon(u, m)
	local s = A.escala(u)
	local base = Cuerpos.base("Tapon")
	base:PivotTo(sitio(m, s, true))
	Vestidor.vestir(base, u.especie, u.forma, s, Config.COLONIAS[u.colonia].color)
	base:SetAttribute("Especie", u.especie.id)
	base:SetAttribute("SinMarca", true)
	base.HumanoidRootPart.Anchored = true
	-- entre el escudo y las rocas quedan rendijas: esta pared invisible, del tamaño del hueco, no deja pasar a nadie, ni a las suyas
	local tapa = Instance.new("Part")
	tapa.Name, tapa.Anchored, tapa.CanQuery, tapa.CastShadow, tapa.Transparency, tapa.Size, tapa.CFrame = "Tapa", true, false, false, 1, V(10, 9, 2), m * CFrame.new(0, 3.5, -2)
	tapa.Parent = base
	base.Parent = P.vivos
	local e = P.registrar(base, { tipo = "tapon", colonia = u.colonia, nombre = "la tortuga que tapaba", valor = 0.5, fija = true })
	e.hum.MaxHealth, e.hum.Health = S.vida, S.vida
	A.pose(e, "puerta")
	tapones[u.colonia] = e
	e.hum.Died:Once(function()
		tapa:Destroy()
		P.alMorir(e) -- cae como cualquier hormiga
		game.Debris:AddItem(base, Config.CUERPO)
		avisar(e.colonia, "¡Mataron a la tortuga que tapaba!\nEl túnel a tu despensa quedó abierto", Color3.fromRGB(255, 110, 80))
	end)
end

function Sacrificio.hacer(u)
	local m = Tierra.paso(u.colonia)
	A.estado(u, "plantada", S.tarda + 1, 1, u)
	A.ocupar(u, S.tarda + 1)
	if not plantar(u, m) or puesto(u.colonia) then
		if A.viva(u) then
			u.modelo:PivotTo(sitio(m, A.escala(u), false)) -- afuera del hueco: ahí no cabe suelta
			u.raiz.Anchored = RS:GetAttribute("ReinaCaida") ~= nil -- si cayó una reina, todas siguen quietas
			A.pose(u, "abrir")
			A.quitar(u, "plantada")
		end
		return false
	end
	-- nadie la mató: quien la jugaba la suelta y en su lugar queda el tapón
	u.sacrificio, u.ultimo = true, nil
	table.clear(u.golpes)
	for _, p in u.modelo:GetDescendants() do
		if p:IsA("BasePart") then p.Transparency = 1 end
	end
	A.sonido("caida", u, 0.6)
	tapon(u, m)
	avisar(u.colonia, ("%s se quedó tapando el túnel de tu nido"):format(u.nombre), Color3.fromRGB(190, 235, 180))
	avisar(3 - u.colonia, "Una tortuga tapó el túnel: se rompe a mordidas", Color3.fromRGB(255, 190, 120))
	u.hum.Health = 0
	return nil
end

function Sacrificio.iniciar(puente)
	P = puente
	A = P.A
end

return Sacrificio
