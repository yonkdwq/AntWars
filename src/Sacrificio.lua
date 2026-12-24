-- Sacrificio de la Cephalotes Supermajor. ModuleScript de ServerScriptService.
-- Se planta en el paso estrecho del túnel de la araña de su nido, le crece la cabeza hasta taparlo y se hace piedra.
-- La estatua es una unidad más (tipo "estatua"): nadie la controla, no se mueve y se rompe a mordidas.
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local Config = require(game.ReplicatedStorage:WaitForChild("Config"))
local Cuerpos = require(script.Parent.Cuerpos)
local Tierra = require(script.Parent.Tierra)
local S = Config.SACRIFICIO
local V = Vector3.new

local Sacrificio = {}
local P, A
local tapones = {} -- [colonia] = la estatua que está puesta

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

local CRECEN = { Cabeza = true, Disco = true, Grieta1 = true, Grieta2 = true, Grieta3 = true, MandibulaD = true, MandibulaI = true, AntenaD = true, AntenaI = true }
local azar = Random.new()
local function piedra() return Color3.fromRGB(150, 145, 136):Lerp(Color3.fromRGB(98, 93, 88), azar:NextNumber()) end

local function copia(p, padre)
	local q = Instance.new("Part")
	q.Name, q.Anchored, q.CanCollide, q.CanQuery, q.CanTouch = "Piedra", true, false, false, false
	q.TopSurface, q.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	q.Shape, q.Size, q.CFrame, q.Color, q.Material = p.Shape, p.Size, p.CFrame, p.Color, Enum.Material.SmoothPlastic
	q.Parent = padre
	return q
end

-- la planta frente al paso y le hace crecer la cabeza. Regresa las piezas nuevas, o nil si no terminó
local function crecer(u, m, modelo)
	local s = A.escala(u)
	local cabeza, cuerpo, plato = {}, {}, nil
	-- la planta viendo hacia el túnel, a la distancia justa para que la cabeza llegue al hueco
	local sitio = m * V(0, 1.5 * s, -(4 * s + 3))
	u.raiz.Anchored = true
	u.modelo:PivotTo(CFrame.lookAt(sitio, sitio - m.LookVector))
	for _, p in u.modelo:GetChildren() do
		local g = p:GetAttribute("Grupo")
		if not g or p.Transparency >= 1 then continue end
		if g == "Disco" and not plato then plato = p.CFrame end
		if CRECEN[g] then
			table.insert(cabeza, { p = p, alfa = p.Transparency, q = copia(p, modelo) })
			p.Transparency = 1
		else
			table.insert(cuerpo, p)
		end
	end
	-- el plato queda parado, tapando el hueco: su cara de arriba ve hacia el túnel
	local hacia = -m.LookVector
	local final = CFrame.fromMatrix(m * V(0, 4.8, -1.5), hacia:Cross(Vector3.yAxis), hacia, Vector3.yAxis)
	local modo = TweenInfo.new(S.tarda, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
	for _, x in cabeza do
		local r = plato:ToObjectSpace(x.p.CFrame)
		TweenService:Create(x.q, modo, { Size = x.p.Size * S.crece, CFrame = final * (r.Rotation + r.Position * S.crece), Color = piedra() }):Play()
	end
	A.sonido("cavar", u, 0.5)
	A.durante(u, S.tarda, 0.1, function(t)
		if t < 0.4 then u.repetida = false end
		return u.repetida
	end)
	if u.repetida or not A.viva(u) or not A.tiene(u, "plantada") then
		for _, x in cabeza do x.p.Transparency = x.alfa end
		return false
	end
	for _, p in cuerpo do copia(p, modelo).Color = piedra() end
	return true
end

local function estatua(u, m, modelo)
	modelo.Name = "Estatua"
	local base = Cuerpos.base("Estatua")
	for _, h in modelo:GetChildren() do h.Parent = base end
	modelo:Destroy()
	base:SetAttribute("Escala", 3)
	base:SetAttribute("SinMarca", true)
	local raiz = base.HumanoidRootPart
	raiz.Anchored = true
	raiz.CFrame = CFrame.lookAt(m * V(0, 4, -2), m * V(0, 4, 8))
	-- lo que de verdad tapa: nadie pasa, ni las suyas
	local tapa = Instance.new("Part")
	tapa.Name, tapa.Anchored, tapa.CanQuery, tapa.Transparency, tapa.Size, tapa.CFrame = "Tapa", true, false, 1, V(30, 40, 3), m * CFrame.new(0, 12, -2)
	tapa.Parent = base
	base.Parent = P.vivos
	local e = P.registrar(base, { tipo = "estatua", colonia = u.colonia, nombre = "la estatua", valor = 0.5, fija = true })
	e.hum.MaxHealth, e.hum.Health = S.vida, S.vida
	tapones[u.colonia] = e
	e.hum.Died:Once(function()
		P.alMorir(e)
		for _ = 1, 6 do P.Rompio:FireAllClients((m * CFrame.new(azar:NextNumber(-5, 5), azar:NextNumber(1, 8), azar:NextNumber(-6, 0))).Position, piedra()) end
		base:Destroy()
		avisar(e.colonia, "¡Rompieron la estatua! El túnel quedó abierto", Color3.fromRGB(255, 110, 80))
	end)
end

function Sacrificio.hacer(u)
	local m = Tierra.paso(u.colonia)
	A.estado(u, "plantada", S.tarda + 1, 1, u)
	A.ocupar(u, S.tarda + 1)
	local modelo = Instance.new("Model")
	modelo.Name = "Creciendo"
	modelo.Parent = P.vivos
	local si = crecer(u, m, modelo) and not puesto(u.colonia)
	if not si then
		modelo:Destroy()
		if A.viva(u) then
			u.raiz.Anchored = false
			A.quitar(u, "plantada")
		end
		return false
	end
	-- nadie la mató: su cuerpo desaparece y queda la estatua
	u.sacrificio, u.ultimo = true, nil
	table.clear(u.golpes)
	for _, p in u.modelo:GetDescendants() do
		if p:IsA("BasePart") then p.Transparency = 1 end
	end
	A.fx("polvo", { pos = u.raiz.Position, n = 22, fuerza = 18, color = Color3.fromRGB(150, 145, 136) })
	A.sonido("caida", m.Position + V(0, 4, 0), 0.5)
	estatua(u, m, modelo)
	avisar(u.colonia, ("%s se hizo piedra y tapó el túnel de tu nido"):format(u.nombre), Color3.fromRGB(190, 235, 180))
	avisar(3 - u.colonia, "Taparon el túnel con una estatua: se rompe a mordidas", Color3.fromRGB(255, 190, 120))
	u.hum.Health = 0
	return nil
end

function Sacrificio.iniciar(puente)
	P = puente
	A = P.A
end

return Sacrificio
