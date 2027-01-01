-- ModuleScript en ReplicatedStorage. La muerte de una reina vista por todos: se congela, suenan los tambores, se oscurece la pantalla,
-- y al aclararse la cámara se acerca de corrido y cae en cámara lenta. Los tiempos están en Config.CINE_REINA. Lo llama Final; Cliente mueve el cuerpo con "reloj".
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Coleccion = game:GetService("CollectionService")
local Config = require(RS:WaitForChild("Config"))
local Sonidos = require(RS:WaitForChild("Sonidos"))
local C = Config.CINE_REINA

local Cine = { activa = false }
local azar = Random.new()
local reina, segundo -- a quién se ve caer, y en qué segundo de su muerte va
local PISO = 0.99 -- segundo de su muerte en que el cuerpo empieza a cargar el golpe
local CAE = 1.36 -- y en el que toca el piso (R.muerte, en AnimacionesReina)

-- Tomas en studs desde el centro de la reina: x = lado hacia el que cae, y = desde el piso, z = hacia atrás. La última es la de la caída
local FOV = 46
local TOMAS = {
	{ ojo = Vector3.new(23, 13, -27), mira = Vector3.new(1, 4, 4) },
	{ ojo = Vector3.new(14, 9, -21), mira = Vector3.new(0.5, 4.6, -1) },
	{ ojo = Vector3.new(7.5, 6, -17.5), mira = Vector3.new(0, 4.9, -5) },
	{ ojo = Vector3.new(24, 7.5, -21), mira = Vector3.new(3, 3, 3) },
}

local function suave(x)
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

-- en qué segundo de la muerte se va cuando han pasado "t" segundos de verdad
local function pelicula(t)
	local P = C.pelicula
	for n = 2, #P do
		local a, b = P[n - 1], P[n]
		if t < b[1] then return a[2] + (b[2] - a[2]) * math.max(0, t - a[1]) / (b[1] - a[1]) end
	end
	return P[#P][2]
end

-- Cliente: segundo de la muerte en que va esta reina, o nil si no se está viendo su cinemática
function Cine.reloj(modelo) return if modelo == reina then segundo else nil end

local function buscar(colonia)
	for _, m in Coleccion:GetTagged("Hormiga") do
		if m:GetAttribute("Tipo") == "reina" and m:GetAttribute("Colonia") == colonia and m:IsDescendantOf(workspace) and m:FindFirstChild("HumanoidRootPart") then return m end
	end
	return nil
end

-- terrones que saltan de donde cayó, como los de la araña
local function polvo(centro)
	for n = 1, 16 do
		local a, lado = n / 16 * math.pi * 2, azar:NextNumber(0.6, 1.5)
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = "Polvo", true, false, false, false, false
		p.Material, p.Size = Enum.Material.SmoothPlastic, Vector3.one * lado
		p.Color = Color3.fromRGB(150, 112, 78):Lerp(Color3.fromRGB(96, 68, 48), azar:NextNumber())
		p.CFrame = CFrame.new(centro + dir * 5)
		p.Parent = workspace
		TweenService:Create(p, TweenInfo.new(1.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { CFrame = CFrame.new(centro + dir * azar:NextNumber(9, 14) + Vector3.new(0, azar:NextNumber(0.5, 3.5), 0)) * CFrame.Angles(a, a, 0), Size = Vector3.one * 0.05 }):Play()
		game.Debris:AddItem(p, 1.35)
	end
end

-- Espera hasta que toca cerrar la pantalla, o hasta que vivo() diga que no. La cámara se queda ahí hasta llamar Cine.soltar
function Cine.ver(colonia, vivo)
	Cine.soltar()
	reina = buscar(colonia)
	if not reina then return end
	Cine.activa, segundo = true, 0
	Sonidos.cortarMusica()
	Sonidos.tocar("reina")
	local noche = Instance.new("ScreenGui")
	noche.Name, noche.ScreenInsets, noche.ResetOnSpawn, noche.DisplayOrder = "Noche", Enum.ScreenInsets.None, false, 39 -- debajo de la pantalla final: "Saltar" se sigue viendo
	local negro = Instance.new("Frame")
	negro.Size, negro.BackgroundColor3, negro.BackgroundTransparency, negro.BorderSizePixel = UDim2.fromScale(1, 1), Color3.new(), 1, 0
	negro.Parent = noche
	noche.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
	local raiz = reina.HumanoidRootPart
	local s = (reina:GetAttribute("Escala") or 3) / 3
	local base = raiz.CFrame * CFrame.new(0, -4.5 * s, 0)
	local camara = workspace.CurrentCamera
	local quieta, fovAntes = camara.CFrame, camara.FieldOfView

	-- letreros flotantes fuera: tamaño cero, porque Cliente los prende y apaga a cada rato
	local letreros = {} -- [letrero] = su tamaño
	local function callar(g)
		if Cine.activa and g:IsA("BillboardGui") and not letreros[g] then
			letreros[g] = g.Size
			g.Size = UDim2.new()
		end
	end
	for _, g in workspace:GetDescendants() do callar(g) end
	local nuevos = workspace.DescendantAdded:Connect(function(g) if g:IsA("BillboardGui") then task.defer(callar, g) end end)

	-- cada toma se acerca si hay una pared en medio
	local paredes = RaycastParams.new()
	paredes.FilterType = Enum.RaycastFilterType.Include
	paredes.FilterDescendantsInstances = { workspace.Mundo, workspace.Terrain }
	local tomas = {}
	for n, t in TOMAS do
		local mira, ojo = base * (t.mira * s), base * (t.ojo * s)
		local d = ojo - mira
		local choca = workspace:Raycast(mira, d.Unit * (d.Magnitude + 2), paredes)
		if choca then ojo = mira + d.Unit * math.max(9 * s, (choca.Position - mira).Magnitude - 2) end
		tomas[n] = { ojo = ojo, mira = mira }
	end

	-- las demás hormigas se ven medio transparentes, y casi nada las que quedan entre la cámara y la reina
	local veladas = {}
	local function velar(toma)
		local d = toma.mira - toma.ojo
		for _, m in Coleccion:GetTagged("Hormiga") do
			local r = m:FindFirstChild("HumanoidRootPart")
			if m == reina or not r or not m:IsDescendantOf(workspace) then continue end
			local v = veladas[m]
			if not v then
				v = { partes = {}, alfa = C.velo, contorno = m:FindFirstChild("Rival") }
				for _, p in m:GetDescendants() do if p:IsA("BasePart") then table.insert(v.partes, p) end end
				if v.contorno then v.contorno.Parent = nil end
				veladas[m] = v
			end
			local k = math.clamp((r.Position - toma.ojo):Dot(d) / d:Dot(d), 0, 0.8)
			if (r.Position - toma.ojo - d * k).Magnitude < 4 + 2 * (m:GetAttribute("Escala") or 1) then v.alfa = C.tapa end
		end
	end

	local repaso = 0 -- alguna puede nacer a media escena
	local inicio, entro, tiembla, cayo, crujio = os.clock(), false, 0, false, false
	local vuelta = RunService.RenderStepped:Connect(function(dt)
		local t = os.clock() - inicio
		segundo = pelicula(t)
		negro.BackgroundTransparency = if t < C.entra then 1 - suave((t - C.oscurece) / (C.negra - C.oscurece)) else suave((t - C.entra) / C.aclara)
		if t >= C.entra and t >= repaso then
			entro, repaso = true, t + 0.2
			for _, q in tomas do velar(q) end
		end
		if not crujio and segundo >= PISO then
			crujio = true
			Sonidos.tocar("muerte", nil, 0.55)
		end
		if not cayo and segundo >= CAE then
			cayo, tiembla = true, 0.6
			Sonidos.tocar("caida", nil, 0.4)
			Sonidos.tocar("desplome", nil, 0.7)
			polvo(base * (Vector3.new(3, 0.5, 2) * s))
		end
		for _, v in veladas do for _, p in v.partes do p.LocalTransparencyModifier = v.alfa end end
		tiembla *= math.exp(-dt * 8)
		camara.CameraType = Enum.CameraType.Scriptable
		if not entro then -- congelada: cada quien ve lo que estaba viendo
			camara.CFrame, camara.FieldOfView = quieta, fovAntes
			return
		end
		-- un solo acercamiento que pasa por las tres primeras tomas, y luego se abre para ver caer el cuerpo completo
		local cerca, abre = suave((t - C.entra) / (C.llega - C.entra)), suave((t - C.llega - 0.1) / C.abre)
		local function por(que)
			local a, b, c = tomas[1][que], tomas[2][que], tomas[3][que]
			return a:Lerp(b, cerca):Lerp(b:Lerp(c, cerca), cerca):Lerp(tomas[4][que], abre)
		end
		local ojo, mira = por("ojo"), por("mira")
		local brinco = Vector3.new(azar:NextNumber(-1, 1), azar:NextNumber(-1, 1), azar:NextNumber(-1, 1)) * tiembla
		camara.FieldOfView = FOV
		camara.CFrame = CFrame.lookAt(ojo + brinco, mira + brinco)
	end)
	function Cine.soltar()
		Cine.soltar = function() end
		vuelta:Disconnect()
		noche:Destroy()
		Cine.activa, segundo = false, C.pelicula[#C.pelicula][2] -- el cuerpo se queda como cayó
		nuevos:Disconnect()
		for g, tam in letreros do g.Size = tam end
		for m, v in veladas do
			for _, p in v.partes do p.LocalTransparencyModifier = 0 end
			if v.contorno and m.Parent then v.contorno.Parent = m end
		end
	end
	while vivo() and os.clock() - inicio < C.cierra do task.wait() end
end
function Cine.soltar() end

return Cine
