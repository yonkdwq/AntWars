local realos = os
local T = { now = 100 }
local os = setmetatable({ clock = function() return T.now end }, { __index = realos })
local errores = {}
local function fallo(m) if not errores[m] then errores[m] = 0 table.insert(errores, m) end errores[m] += 1 end
local function warn(...) local t = {} for _, x in { ... } do table.insert(t, tostring(x)) end fallo("WARN " .. table.concat(t, " ")) end
-- planificador
local cola = {}
local task = {}
local function correr(co, ...)
	local ok, e = coroutine.resume(co, ...)
	if not ok then fallo(tostring(e) .. "\n" .. debug.traceback(co)) end
end
function task.spawn(f, ...) local co = if type(f) == "thread" then f else coroutine.create(f) correr(co, ...) return co end
function task.delay(s, f, ...) local a = { ... } table.insert(cola, { t = T.now + (s or 0), f = function() task.spawn(f, table.unpack(a)) end }) end
task.defer = function(f, ...) task.delay(0, f, ...) end
function task.wait(s) local co = coroutine.running() local t0 = T.now table.insert(cola, { t = T.now + math.max(s or 0, 1 / 60), f = function() correr(co, T.now - t0) end }) return coroutine.yield() end
-- señales
local function senal()
	local s = { l = {} }
	function s:Connect(f) local c = { f = f } function c:Disconnect() c.f = nil local i = table.find(s.l, c) if i then table.remove(s.l, i) end end table.insert(s.l, c) return c end
	function s:Once(f) local c c = s:Connect(function(...) c:Disconnect() f(...) end) return c end
	function s:Fire(...) for _, c in table.clone(s.l) do if c.f then task.spawn(c.f, ...) end end end
	function s:Wait() local co = coroutine.running() s:Once(function(...) correr(co, ...) end) return coroutine.yield() end
	return s
end
-- Vector3
local V3 = {}
local function v3(x, y, z) return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, V3) end
local Vm = {}
function Vm:Dot(b) return self.X * b.X + self.Y * b.Y + self.Z * b.Z end
function Vm:Cross(b) return v3(self.Y * b.Z - self.Z * b.Y, self.Z * b.X - self.X * b.Z, self.X * b.Y - self.Y * b.X) end
function Vm:Abs() return v3(math.abs(self.X), math.abs(self.Y), math.abs(self.Z)) end
function Vm:Min(b) return v3(math.min(self.X, b.X), math.min(self.Y, b.Y), math.min(self.Z, b.Z)) end
function Vm:Max(b) return v3(math.max(self.X, b.X), math.max(self.Y, b.Y), math.max(self.Z, b.Z)) end
function Vm:Lerp(b, k) return self + (b - self) * k end
V3.__index = function(s, k) if k == "Magnitude" then return math.sqrt(s:Dot(s)) elseif k == "Unit" then return s / s.Magnitude end return Vm[k] end
V3.__add = function(a, b) return v3(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
V3.__sub = function(a, b) return v3(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
V3.__unm = function(a) return v3(-a.X, -a.Y, -a.Z) end
V3.__mul = function(a, b) if type(a) == "number" then a, b = b, a end if type(b) == "number" then return v3(a.X * b, a.Y * b, a.Z * b) end return v3(a.X * b.X, a.Y * b.Y, a.Z * b.Z) end
V3.__div = function(a, b) if type(b) == "number" then return v3(a.X / b, a.Y / b, a.Z / b) end return v3(a.X / b.X, a.Y / b.Y, a.Z / b.Z) end
V3.__eq = function(a, b) return a.X == b.X and a.Y == b.Y and a.Z == b.Z end
V3.__tostring = function(a) return ("(%.1f,%.1f,%.1f)"):format(a.X, a.Y, a.Z) end
local Vector3 = { new = v3, zero = v3(), one = v3(1, 1, 1), xAxis = v3(1), yAxis = v3(0, 1), zAxis = v3(0, 0, 1) }
-- CFrame: p, x, y, z (columnas)
local CF, Cm = {}, {}
local function cfr(p, x, y, z) return setmetatable({ p = p, x = x, y = y, z = z }, CF) end
CF.__index = function(s, k)
	if k == "Position" then return s.p elseif k == "X" then return s.p.X elseif k == "Y" then return s.p.Y elseif k == "Z" then return s.p.Z
	elseif k == "RightVector" then return s.x elseif k == "UpVector" then return s.y elseif k == "LookVector" then return -s.z
	elseif k == "Rotation" then return cfr(v3(), s.x, s.y, s.z) end
	return Cm[k]
end
function Cm:VectorToWorldSpace(v) return self.x * v.X + self.y * v.Y + self.z * v.Z end
function Cm:VectorToObjectSpace(v) return v3(self.x:Dot(v), self.y:Dot(v), self.z:Dot(v)) end
function Cm:PointToWorldSpace(v) return self.p + self:VectorToWorldSpace(v) end
function Cm:Inverse() local x, y, z = v3(self.x.X, self.y.X, self.z.X), v3(self.x.Y, self.y.Y, self.z.Y), v3(self.x.Z, self.y.Z, self.z.Z) local r = cfr(v3(), x, y, z) return cfr(-(r:VectorToWorldSpace(self.p)), x, y, z) end
function Cm:ToObjectSpace(b) return self:Inverse() * b end
function Cm:PointToObjectSpace(v) return self:VectorToObjectSpace(v - self.p) end
function Cm:Lerp(b, k) return b end
function Cm:ToEulerAnglesXYZ()
	local r02 = self.z.X
	return math.atan2(-self.z.Y, self.z.Z), math.asin(math.clamp(r02, -1, 1)), math.atan2(-self.y.X, self.x.X)
end
CF.__mul = function(a, b)
	if getmetatable(b) == V3 then return a:PointToWorldSpace(b) end
	return cfr(a:PointToWorldSpace(b.p), a:VectorToWorldSpace(b.x), a:VectorToWorldSpace(b.y), a:VectorToWorldSpace(b.z))
end
CF.__add = function(a, v) return cfr(a.p + v, a.x, a.y, a.z) end
CF.__sub = function(a, v) return cfr(a.p - v, a.x, a.y, a.z) end
local I = cfr(v3(), v3(1), v3(0, 1), v3(0, 0, 1))
local function eje(a, i) local c, s = math.cos(a), math.sin(a)
	if i == 1 then return cfr(v3(), v3(1), v3(0, c, s), v3(0, -s, c)) elseif i == 2 then return cfr(v3(), v3(c, 0, -s), v3(0, 1), v3(s, 0, c)) end
	return cfr(v3(), v3(c, s), v3(-s, c), v3(0, 0, 1)) end
local CFrame = { identity = I }
function CFrame.new(x, y, z) if type(x) == "table" then if y then return CFrame.lookAt(x, y) end return cfr(x, I.x, I.y, I.z) end return cfr(v3(x, y, z), I.x, I.y, I.z) end
function CFrame.Angles(x, y, z) return eje(x, 1) * eje(y, 2) * eje(z, 3) end
function CFrame.fromAxisAngle() return I end
function CFrame.lookAt(a, b, up)
	local d = b - a
	if d.Magnitude < 1e-6 then return CFrame.new(a) end
	local z = -(d.Unit)
	local x = (up or Vector3.yAxis):Cross(z)
	if x.Magnitude < 1e-5 then x = Vector3.xAxis end
	x = x.Unit
	return cfr(a, x, z:Cross(x), z)
end
local function typeof(x) local m = getmetatable(x) if m == V3 then return "Vector3" elseif m == CF then return "CFrame" end return type(x) end
-- lo demás
local Color3 = {}
local function mismoColor(a, b) return a.R == b.R and a.G == b.G and a.B == b.B end
local function col(r, g, b) return setmetatable({ R = r, G = g, B = b }, { __eq = mismoColor, __index = { ToHex = function(s) return ("%02X%02X%02X"):format(math.floor(s.R * 255), math.floor(s.G * 255), math.floor(s.B * 255)) end, Lerp = function(a, b, k) return a end, ToHSV = function() return 0.1, 0.5, 0.5 end } }) end
Color3.new = function(r, g, b) return col(r or 0, g or 0, b or 0) end
Color3.fromRGB = function(r, g, b) return col(r / 255, g / 255, b / 255) end
Color3.fromHex = function(h) assert(#h == 6, h) return col(tonumber(h:sub(1, 2), 16) / 255, tonumber(h:sub(3, 4), 16) / 255, tonumber(h:sub(5, 6), 16) / 255) end
Color3.fromHSV = function(h, s, v) return col(v, v, v) end
local Enum = setmetatable({}, { __index = function(t, k) local e = setmetatable({}, { __index = function(u, n) local v = { Name = n, Value = 100 } rawset(u, n, v) return v end }) rawset(t, k, e) return e end })
local function caja(...) return { ... } end
local NumberSequence, NumberSequenceKeypoint = { new = function() return {} end }, { new = function() return {} end }
local UDim = { new = caja } local UDim2 = { new = caja, fromScale = caja, fromOffset = caja } local Vector2 = { new = function(x, y) return { X = x, Y = y } end } local TweenInfo = { new = caja }
local PhysicalProperties = { new = caja }
local RaycastParams = { new = function() return {} end }
local Rm = {} Rm.__index = Rm
function Rm:NextNumber(a, b) return (a or 0) + math.random() * ((b or 1) - (a or 0)) end
function Rm:NextInteger(a, b) return math.random(a, math.max(a, b)) end
function Rm:Shuffle(t) for i = #t, 2, -1 do local k = math.random(1, i) t[i], t[k] = t[k], t[i] end end
local Random = { new = function() return setmetatable({}, Rm) end }
-- instancias
local Im, EVENTOS = {}, { Destroying = 1, Died = 1, OnServerEvent = 1, OnClientEvent = 1, InputBegan = 1, InputEnded = 1, Activated = 1, Triggered = 1, DescendantAdded = 1, PlayerAdded = 1, PlayerRemoving = 1, Heartbeat = 1, Stepped = 1, RenderStepped = 1 }
local tags = {}
local Inst = {}
local function nuevo(clase, nombre)
	local o = { __p = { ClassName = clase, Name = nombre or clase }, __h = {}, __a = {}, __s = {} }
	if clase == "Part" then local p = o.__p p.CFrame, p.Size, p.AssemblyLinearVelocity, p.Transparency, p.LocalTransparencyModifier, p.CanCollide, p.CanQuery, p.Anchored, p.Color = I, v3(4, 1, 2), v3(), 0, 0, true, true, false, Color3.new() end
	if clase == "Humanoid" then local p = o.__p p.Health, p.MaxHealth, p.WalkSpeed, p.MoveDirection, p.PlatformStand, p.WalkToPoint = 100, 100, 16, v3(), false, v3() end
	if clase == "Motor6D" or clase == "Weld" then o.__p.C0, o.__p.C1, o.__p.Transform = I, I, I end
	if clase == "ScreenGui" then o.__p.AbsoluteSize = { X = 1200, Y = 700 } end
	if clase == "UIListLayout" then o.__p.AbsoluteContentSize = { X = 200, Y = 400 } end
	return setmetatable(o, Inst)
end
Inst.__index = function(o, k)
	local v = rawget(o, "__p")[k]
	if v ~= nil then return v end
	if Im[k] then return Im[k] end
	if k == "Position" then return o.__p.CFrame and o.__p.CFrame.p end
	if EVENTOS[k] then o.__s[k] = o.__s[k] or senal() return o.__s[k] end
	for _, h in o.__h do if h.__p.Name == k then return h end end
	return nil
end
Inst.__newindex = function(o, k, v)
	local p = o.__p
	if k == "Parent" then
		if p.Parent then local i = table.find(p.Parent.__h, o) if i then table.remove(p.Parent.__h, i) end end
		p.Parent = v
		if v then table.insert(v.__h, o) end
	elseif k == "Position" then p.CFrame = CFrame.new(v)
	elseif k == "Health" then
		local a = p.Health p.Health = math.clamp(v, 0, p.MaxHealth)
		assert(v == v, "vida NaN")
		if a > 0 and p.Health <= 0 then o.Died:Fire() end
	else p[k] = v end
end
Inst.__tostring = function(o) return o.__p.Name end
function Im:GetChildren() return table.clone(self.__h) end
function Im:GetDescendants() local r = {} local function f(x) for _, h in x.__h do table.insert(r, h) f(h) end end f(self) return r end
function Im:FindFirstChild(n, hondo) for _, h in self.__h do if h.__p.Name == n then return h end local x = hondo and h:FindFirstChild(n, true) if x then return x end end return nil end
Im.WaitForChild = Im.FindFirstChild
function Im:FindFirstChildOfClass(n) for _, h in self.__h do if h.__p.ClassName == n then return h end end return nil end
function Im:IsA(c) local k = self.__p.ClassName return k == c or (c == "BasePart" and k == "Part") or (c == "GuiObject" and (k == "Frame" or k:find("Text") ~= nil or k == "ScrollingFrame" or k == "ViewportFrame" or k == "ImageLabel")) or (c == "LayerCollector" and k == "ScreenGui") end
function Im:FindFirstChildWhichIsA(n) for _, h in self.__h do if h:IsA(n) or (n == "JointInstance" and (h.__p.ClassName == "Motor6D" or h.__p.ClassName == "Weld")) then return h end end return nil end
function Im:IsDescendantOf(a) local p = self.__p.Parent while p do if p == a or (rawget(a, "GetService") and a:GetService(p.__p.ClassName) == p) then return true end p = p.__p.Parent end return false end
function Im:SetAttribute(k, v) local a = self.__a[k] self.__a[k] = v if a ~= v and self.__s["@" .. k] then self.__s["@" .. k]:Fire() end end
function Im:GetAttribute(k) return self.__a[k] end
function Im:GetAttributeChangedSignal(k) self.__s["@" .. k] = self.__s["@" .. k] or senal() return self.__s["@" .. k] end
function Im:GetPropertyChangedSignal(k) return self:GetAttributeChangedSignal("." .. k) end
function Im:Destroy() if self.__muerto then return end rawset(self, "__muerto", true) self.Destroying:Fire() for _, h in self:GetChildren() do h:Destroy() end self.Parent = nil end
function Im:Clone() local c = nuevo(self.__p.ClassName, self.__p.Name) for k, v in self.__p do if k ~= "Parent" then c.__p[k] = v end end for _, h in self.__h do h:Clone().Parent = c end return c end
function Im:PivotTo(cf) self.HumanoidRootPart.CFrame = cf end
function Im:GetPivot() local r = self:FindFirstChild("HumanoidRootPart") return if r then r.CFrame else I end
function Im:GetBoundingBox() return I, v3(5, 5, 5) end
function Im:SetNetworkOwner(j) assert(not self.Anchored, "SetNetworkOwner en pieza anclada") self.__p.dueno = j end
function Im:SetStateEnabled() end function Im:ChangeState(e) self.__p.estado = e end function Im:GetState() return self.__p.estado end
function Im:MoveTo(p) self.__p.meta = p self.__p.dir = nil end
function Im:Move(d) self.__p.dir = d self.__p.meta = nil self.__p.MoveDirection = d end
function Im:FireAllClients(...) self.OnClientEvent:Fire(...) end
function Im:FireClient(j, ...) if self.__p.oye then self.__p.oye(j, ...) end self.OnClientEvent:Fire(...) end
function Im:FireServer(...) self.OnServerEvent:Fire(JUG, ...) end
local Instance = { new = function(c) return nuevo(c) end }
local workspace = nuevo("Workspace", "Workspace")
local mundo = nuevo("Folder", "Mundo") mundo.Parent = workspace
workspace.Gravity = 196.2
workspace.CurrentCamera = nuevo("Camera")
workspace.CurrentCamera.CFrame = CFrame.new(0, 12, 30)
workspace.CurrentCamera.FieldOfView = 70
workspace.CurrentCamera.ViewportSize = { X = 1920, Y = 1080 }
function Im:GetServerTimeNow() return T.now end
local PISO = 200
local function cajas() return CAJAS end
function Im:Raycast(o, d)
	local mejor, punto, normal = 1, nil, nil
	if o.Y >= PISO and o.Y + d.Y < PISO then local t = (PISO - o.Y) / d.Y if t < mejor then mejor, normal = t, v3(0, 1) end end
	for _, b in CAJAS do
		local t0, t1, n = 0, 1, nil
		for _, k in { "X", "Y", "Z" } do
			local a, z = b[1][k], b[2][k]
			if math.abs(d[k]) < 1e-9 then if o[k] < a or o[k] > z then t0 = 2 end
			else local x, y = (a - o[k]) / d[k], (z - o[k]) / d[k] if x > y then x, y = y, x end if x > t0 then t0 = x n = k end t1 = math.min(t1, y) end
		end
		if n and t0 <= t1 and t0 < mejor then mejor = t0 normal = v3(if n == "X" then 1 else 0, if n == "Y" then 1 else 0, if n == "Z" then 1 else 0) end
	end
	return if normal then { Position = o + d * mejor, Normal = normal } else nil
end
CAJAS = {}
local serv = {}
local game = setmetatable({}, { __index = function(_, k) return serv[k] end })
local function servicio(n) serv[n] = serv[n] or nuevo(n, n) return serv[n] end
rawset(game, "GetService", function(_, n) return servicio(n) end)
local alCerrar = {}
rawset(game, "BindToClose", function(_, f) table.insert(alCerrar, f) end)
rawset(game, "Debris", { AddItem = function(_, o, s) task.delay(s or 10, function() o:Destroy() end) end })
servicio("ReplicatedStorage") servicio("ServerScriptService")
local guias = 0
servicio("HttpService").__p.GenerateGUID = function() guias += 1 return "guia" .. guias end
local PS = servicio("PhysicsService") PS.__p.RegisterCollisionGroup = function() end PS.__p.CollisionGroupSetCollidable = function() end
local CS = servicio("CollectionService")
CS.__p.AddTag = function(_, o, t) tags[t] = tags[t] or {} tags[t][o] = true end
CS.__p.RemoveTag = function(_, o, t) if tags[t] then tags[t][o] = nil end end
CS.__p.GetTagged = function(_, t) local r = {} for o in tags[t] or {} do if o.Parent then table.insert(r, o) end end return r end
local RunS = servicio("RunService")
function RunS:IsStudio() return false end function RunS:IsClient() return false end function RunS:IsRunning() return true end
RunS.__p.IsServer = function() return true end
local pasosRender = {}
RunS.__p.BindToRenderStep = function(_, n, _, f) pasosRender[n] = f end
servicio("TweenService").__p.Create = function(_, o, i, props) return { Play = function() end } end
local Pl = servicio("Players") Pl.__p.GetPlayers = function() return { JUG } end
local UIS = servicio("UserInputService")
UIS.__p.GamepadDisconnected = { Connect = function() end }
servicio("GuiService").__p.IsTenFootInterface = function() return false end
JUG = nuevo("Player", "yo") JUG.Parent = Pl Pl.LocalPlayer = JUG
nuevo("Folder", "PlayerGui").Parent = JUG
nuevo("Folder", "PlayerScripts").Parent = JUG
JUG.UserId = 1
Pl.__p.GetPlayerByUserId = function(_, id) for _, j in Pl:GetPlayers() do if j.UserId == id then return j end end return nil end
local fuentes, cargados = {}, {}
local function require(m)
	assert(m, "require nil")
	if cargados[m] == nil then cargados[m] = fuentes[m](m) end
	return cargados[m]
end
