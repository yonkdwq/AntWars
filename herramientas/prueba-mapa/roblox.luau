-- Imitación mínima de Roblox para armar el mapa fuera de Studio. No es exacta: sirve para comparar dos versiones
-- del código con las mismas reglas y para ver que un mapa nuevo se arma sin errores.
local function tipo(n) return { __type = n } end
local V, C3, CF, I = tipo("Vector3"), tipo("Color3"), tipo("CFrame"), tipo("Instance")
local real = typeof
typeof = function(x)
	local m = if real(x) == "table" then getmetatable(x) else nil
	return if m and m.__type then m.__type else real(x)
end
local sm, fl, ab = setmetatable, math.floor, math.abs
local function v3(x, y, z) return sm({ X = x or 0, Y = y or 0, Z = z or 0 }, V) end
local metV = {}
function metV.Dot(a, b) return a.X * b.X + a.Y * b.Y + a.Z * b.Z end
function metV.Cross(a, b) return v3(a.Y * b.Z - a.Z * b.Y, a.Z * b.X - a.X * b.Z, a.X * b.Y - a.Y * b.X) end
function metV.Lerp(a, b, t) return a + (b - a) * t end
V.__index = function(a, k)
	if k == "Magnitude" then return math.sqrt(a.X * a.X + a.Y * a.Y + a.Z * a.Z) end
	if k == "Unit" then return a / a.Magnitude end
	return metV[k]
end
V.__add = function(a, b) return v3(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
V.__sub = function(a, b) return v3(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
V.__unm = function(a) return v3(-a.X, -a.Y, -a.Z) end
V.__mul = function(a, b)
	if type(a) == "number" then return v3(a * b.X, a * b.Y, a * b.Z) end
	if type(b) == "number" then return v3(a.X * b, a.Y * b, a.Z * b) end
	return v3(a.X * b.X, a.Y * b.Y, a.Z * b.Z)
end
V.__div = function(a, b) return v3(a.X / b, a.Y / b, a.Z / b) end
V.__eq = function(a, b) return a.X == b.X and a.Y == b.Y and a.Z == b.Z end
Vector3 = { new = v3, one = v3(1, 1, 1), zero = v3(), xAxis = v3(1), yAxis = v3(0, 1), zAxis = v3(0, 0, 1) }
Vector2 = { new = function(x, y)
	local M = tipo("Vector2")
	M.__sub = function(a, b) return Vector2.new(a.X - b.X, a.Y - b.Y) end
	M.__add = function(a, b) return Vector2.new(a.X + b.X, a.Y + b.Y) end
	M.__mul = function(a, b) return Vector2.new(a.X * b, a.Y * b) end
	M.__index = function(a, k)
		local m = math.sqrt(a.X * a.X + a.Y * a.Y)
		return if k == "Magnitude" then m elseif k == "Unit" then Vector2.new(a.X / m, a.Y / m) elseif k == "Dot" then function(p, q) return p.X * q.X + p.Y * q.Y end else nil
	end
	return sm({ X = x or 0, Y = y or 0 }, M)
end }
local function col(r, g, b) return sm({ R = r or 0, G = g or 0, B = b or 0 }, C3) end
C3.__index = { Lerp = function(a, b, t) return col(a.R + (b.R - a.R) * t, a.G + (b.G - a.G) * t, a.B + (b.B - a.B) * t) end,
	ToHSV = function(c)
		local a, b = math.max(c.R, c.G, c.B), math.min(c.R, c.G, c.B)
		local d = a - b
		local h = if d == 0 then 0 elseif a == c.R then (c.G - c.B) / d % 6 elseif a == c.G then (c.B - c.R) / d + 2 else (c.R - c.G) / d + 4
		return h / 6, if a == 0 then 0 else d / a, a
	end }
C3.__eq = function(a, b) return a.R == b.R and a.G == b.G and a.B == b.B end
C3.__tostring = function(a) return a.R .. "," .. a.G .. "," .. a.B end
Color3 = { new = col, fromRGB = function(r, g, b) return col(r / 255, g / 255, b / 255) end,
	fromHex = function(s) s = s:gsub("#", "") local n = tonumber(s, 16) :: number return col(fl(n / 65536) / 255, fl(n / 256) % 256 / 255, n % 256 / 255) end,
	fromHSV = function(h, s, v)
		local function f(n) local k = (n + h * 6) % 6 return v - v * s * math.max(0, math.min(k, 4 - k, 1)) end
		return col(f(5), f(3), f(1))
	end }
local function cf(p, x, y, z) return sm({ p = p, x = x, y = y, z = z }, CF) end -- x, y, z: columnas
local EX, EY, EZ = v3(1), v3(0, 1), v3(0, 0, 1)
local function gira(c, v) return v3(c.x.X * v.X + c.y.X * v.Y + c.z.X * v.Z, c.x.Y * v.X + c.y.Y * v.Y + c.z.Y * v.Z, c.x.Z * v.X + c.y.Z * v.Y + c.z.Z * v.Z) end
local function contra(c, v) return v3(c.x:Dot(v), c.y:Dot(v), c.z:Dot(v)) end
local metCF = { PointToWorldSpace = function(c, v) return gira(c, v) + c.p end, VectorToWorldSpace = gira, PointToObjectSpace = function(c, v) return contra(c, v - c.p) end }
CF.__index = function(c, k)
	if k == "Position" then return c.p elseif k == "RightVector" then return c.x elseif k == "UpVector" then return c.y elseif k == "LookVector" then return -c.z
	elseif k == "Rotation" then return cf(v3(), c.x, c.y, c.z) elseif k == "X" or k == "Y" or k == "Z" then return c.p[k] end
	return metCF[k]
end
CF.__mul = function(a, b)
	if getmetatable(b) == V then return gira(a, b) + a.p end
	return cf(gira(a, b.p) + a.p, gira(a, b.x), gira(a, b.y), gira(a, b.z))
end
CF.__add = function(a, b) return cf(a.p + b, a.x, a.y, a.z) end
CF.__sub = function(a, b) return cf(a.p - b, a.x, a.y, a.z) end
CFrame = {}
function CFrame.new(a, b, c, ...)
	if select("#", ...) > 0 then
		local r = { ... }
		if #r == 9 then return cf(v3(a, b, c), v3(r[1], r[4], r[7]), v3(r[2], r[5], r[8]), v3(r[3], r[6], r[9])) end
		error("CFrame.new con " .. #r + 3)
	end
	return cf(if type(a) == "table" then a else v3(a, b, c), EX, EY, EZ)
end
function CFrame.fromMatrix(p, x, y, z) return cf(p, x, y, z or x:Cross(y).Unit) end
function CFrame.lookAt(a, b, arriba)
	local z = (a - b).Unit
	local x = (arriba or EY):Cross(z)
	x = if x.Magnitude < 1e-6 then EX else x.Unit
	return cf(a, x, z:Cross(x), z)
end
function CFrame.Angles(a, b, c)
	local ca, sa, cb, sb, cc, sc = math.cos(a), math.sin(a), math.cos(b), math.sin(b), math.cos(c), math.sin(c)
	return cf(v3(), EX, v3(0, ca, sa), v3(0, -sa, ca)) * cf(v3(), v3(cb, 0, -sb), EY, v3(sb, 0, cb)) * cf(v3(), v3(cc, sc), v3(-sc, cc), EZ)
end
CFrame.identity = CFrame.new()
-- azar propio, siempre igual para la misma semilla
Random = { new = function(s)
	local n = (s or 1) * 7919 % 2147483647 + 1
	local function sig() n = n * 48271 % 2147483647 return n / 2147483647 end
	return { NextNumber = function(_, a, b) local x = sig() return if a then a + (b - a) * x else x end,
		NextInteger = function(_, a, b) return a + math.min(b - a, fl(sig() * (b - a + 1))) end }
end }
local function bolsa(n) return sm({}, { __index = function(t, k) t[k] = bolsa(n .. "." .. k) return t[k] end, __tostring = function() return n end, __type = "EnumItem" }) end
Enum = bolsa("Enum")
local function suelta(n) return { new = function(...) return sm({ ... }, { __type = n }) end } end
UDim2 = { new = function() return tipo("UDim2") end, fromScale = function() return tipo("UDim2") end }
NumberSequence, NumberSequenceKeypoint, ColorSequence, NumberRange, Region3 = suelta("NS"), suelta("NK"), suelta("CS"), suelta("NR"), suelta("R3")
RaycastParams, OverlapParams = suelta("RP"), suelta("OP")
PhysicalProperties = suelta("PP")
task = { wait = function() return 0 end, defer = function(f, ...) f(...) end, spawn = function(f, ...) f(...) end, delay = function() end }

---------------------------------------------------------------- piezas
local G = 12
local rejilla = {}
local function clave(x, y, z) return (x + 512) + (y + 512) * 1024 + (z + 512) * 1048576 end
local function anotar(p)
	local q, s, c = p.d, p.d.Size / 2, p.d.CFrame
	local r = v3(ab(c.x.X) * s.X + ab(c.y.X) * s.Y + ab(c.z.X) * s.Z, ab(c.x.Y) * s.X + ab(c.y.Y) * s.Y + ab(c.z.Y) * s.Z, ab(c.x.Z) * s.X + ab(c.y.Z) * s.Y + ab(c.z.Z) * s.Z)
	if p.celdas then for _, t in p.celdas do t[p] = nil end end
	p.celdas = {}
	if q.Name == "Borde" then return end -- nada les tira rayos y ocupan muchísimas celdas
	for x = fl((c.p.X - r.X) / G), fl((c.p.X + r.X) / G) do for y = fl((c.p.Y - r.Y) / G), fl((c.p.Y + r.Y) / G) do for z = fl((c.p.Z - r.Z) / G), fl((c.p.Z + r.Z) / G) do
		local k = clave(x, y, z)
		rejilla[k] = rejilla[k] or {}
		rejilla[k][p] = true
		table.insert(p.celdas, rejilla[k])
	end end end
end
local orden = 0
local met = {}
local function bajo(p, r) while p do if p == r then return true end p = p.padre end return false end
function met.IsA(p, n) return p.clase == n or n == "Instance" or n == "BasePart" and p.d.CFrame ~= nil end
function met.GetChildren(p) return table.clone(p.hijos) end
function met.GetDescendants(p)
	local r = {}
	local function f(q) for _, h in q.hijos do table.insert(r, h) f(h) end end
	f(p)
	return r
end
function met.FindFirstChild(p, n) for _, h in p.hijos do if h.d.Name == n then return h end end return nil end
met.WaitForChild = function(p, n) return met.FindFirstChild(p, n) or error("no existe " .. n) end
function met.FindFirstChildOfClass(p, n) for _, h in p.hijos do if h.clase == n then return h end end return nil end
function met.GetAttribute(p, n) return p.atr[n] end
function met.SetAttribute(p, n, v) p.atr[n] = v end
function met.IsDescendantOf(p, r) return bajo(p.padre, r) end
function met.ClearAllChildren(p) for _, h in table.clone(p.hijos) do met.Destroy(h) end end
function met.Destroy(p)
	for _, h in table.clone(p.hijos) do met.Destroy(h) end
	if p.celdas then for _, t in p.celdas do t[p] = nil end end
	p.Parent = nil
end
I.__index = function(p, k)
	if k == "Parent" then return p.padre elseif k == "Position" then return p.d.CFrame.p elseif met[k] then return met[k] end
	local v = p.d[k]
	if v ~= nil then return v end
	return met.FindFirstChild(p, k)
end
I.__newindex = function(p, k, v)
	if k == "Parent" then
		local a = p.padre
		if a == v then return end
		if a then table.remove(a.hijos, table.find(a.hijos, p)) end
		rawset(p, "padre", v)
		if v then
			table.insert(v.hijos, p)
			if p.d.CFrame and p.d.Size and not p.celdas then anotar(p) end
		end
		return
	end
	if k == "Position" and p.d.CFrame then -- los Attachment no traen CFrame
		local c = p.d.CFrame
		k, v = "CFrame", cf(v, c.x, c.y, c.z)
	end
	p.d[k] = v
	if p.celdas and (k == "CFrame" or k == "Size") then anotar(p) end
end
local EVENTO = { Connect = function() return { Disconnect = function() end } end }
Instance = { new = function(clase, padre)
	orden += 1
	local p = sm({ clase = clase, hijos = {}, atr = {}, orden = orden, d = { Name = clase, ChildAdded = EVENTO, DescendantAdded = EVENTO, Destroying = EVENTO }, padre = false, celdas = false }, I)
	rawset(p, "padre", nil)
	if clase == "Part" or clase == "SpawnLocation" then
		p.d.Size, p.d.CFrame, p.d.Color, p.d.Transparency, p.d.CanCollide, p.d.CanQuery = v3(4, 1, 2), CFrame.new(), col(0.6, 0.6, 0.6), 0, true, true
	end
	if clase == "PointLight" then p.d.Range, p.d.Brightness, p.d.Color = 8, 1, col(1, 1, 1) end
	if padre then p.Parent = padre end
	return p
end }
workspace = Instance.new("Workspace")
local terreno = Instance.new("Terrain", workspace)
terreno.d.Clear = function() end
local function sirve(p, filtro)
	if not p.d.CanQuery then return false end
	for _, r in filtro do if bajo(p, r) then return true end end
	return false
end
workspace.d.Raycast = function(_, o, dir, prm)
	local largo = dir.Magnitude
	local u = dir / largo
	local mejor, gana, normal = largo, nil, nil
	local x, y, z = fl(o.X / G), fl(o.Y / G), fl(o.Z / G)
	local function eje(p, d, c)
		if ab(d) < 1e-9 then return 0, math.huge, math.huge end
		return math.sign(d), ((if d > 0 then c + 1 else c) * G - p) / d, G / ab(d)
	end
	local sx, tx, dx = eje(o.X, u.X, x)
	local sy, ty, dy = eje(o.Y, u.Y, y)
	local sz, tz, dz = eje(o.Z, u.Z, z)
	local t, visto = 0, {}
	while t <= mejor do
		local lista = rejilla[clave(x, y, z)]
		if lista then
			for p in lista do
				if visto[p] then continue end
				visto[p] = true
				local c, s = p.d.CFrame, p.d.Size
				local q, e = contra(c, o - c.p), contra(c, u)
				local t0, t1, n = -math.huge, math.huge, nil
				for _, k in { "X", "Y", "Z" } do
					local m = s[k] / 2
					if ab(e[k]) < 1e-9 then
						if ab(q[k]) > m then t0 = math.huge break end
					else
						local a, b = (-m - q[k]) / e[k], (m - q[k]) / e[k]
						if a > b then a, b = b, a end
						if a > t0 then t0 = a n = k end
						t1 = math.min(t1, b)
					end
				end
				if n and t0 >= 0 and t0 <= t1 and (t0 < mejor or t0 == mejor and (not gana or p.orden < gana.orden)) and sirve(p, prm.FilterDescendantsInstances) then
					mejor, gana = t0, p
					normal = c[n:lower()] * -math.sign(e[n])
				end
			end
		end
		if tx <= ty and tx <= tz then x += sx t = tx tx += dx elseif ty <= tz then y += sy t = ty ty += dy else z += sz t = tz tz += dz end
	end
	if not gana then return nil end
	return { Instance = gana, Position = o + u * mejor, Normal = normal, Distance = mejor }
end
workspace.d.GetPartBoundsInBox = function(_, c, tam, prm)
	local r = {}
	for p in rejilla[clave(fl(c.p.X / G), fl(c.p.Y / G), fl(c.p.Z / G))] or {} do
		local q, s = contra(p.d.CFrame, c.p - p.d.CFrame.p), (p.d.Size + tam) / 2
		if ab(q.X) < s.X and ab(q.Y) < s.Y and ab(q.Z) < s.Z and sirve(p, prm.FilterDescendantsInstances) then table.insert(r, p) end
	end
	return r
end

---------------------------------------------------------------- módulos: "correr.py" llena MODULOS
MODULOS, CARGADOS = {}, {}
local function lugar(nombre) return sm({ modulo = nombre }, { __index = function(_, k)
	if k == "WaitForChild" then return function(_, n) return lugar(n) end end
	if k == "SetAttribute" then return function() end end
	if k == "GetAttribute" then return function() return nil end end
	if k == "FindFirstChild" then return function() return nil end end
	return lugar(k)
end }) end
game = { PrivateServerId = "", PrivateServerOwnerId = 0, ReplicatedStorage = lugar("RS"), ServerScriptService = lugar("SSS"), GetService = function(_, n)
	return if n == "RunService" then { IsStudio = function() return false end, IsServer = function() return true end } elseif n == "ReplicatedStorage" then lugar("RS") else lugar(n)
end }
require = function(m)
	local n = m.modulo
	if CARGADOS[n] == nil then CARGADOS[n] = MODULOS[n]() end
	return CARGADOS[n]
end
