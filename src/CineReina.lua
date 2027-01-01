-- ModuleScript en ReplicatedStorage. La muerte de una reina vista por todos: se congela, suenan los tambores y todo se oscurece parejo desde las orillas.
-- Al aclararse está sola bajo una luz, con copias quietas de las que la mataron atrás ("Remate", lo pone Servidor), y cae casi a su velocidad normal. Los tiempos están en Config.CINE_REINA. Lo llama Final; Cliente mueve el cuerpo con "reloj".
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Coleccion = game:GetService("CollectionService")
local Config = require(RS:WaitForChild("Config"))
local Sonidos = require(RS:WaitForChild("Sonidos"))
local Vista = require(RS:WaitForChild("Vista"))
local C = Config.CINE_REINA

local Cine = { activa = false }
local azar = Random.new()
local yo = game:GetService("Players").LocalPlayer
local reina, segundo -- a quién se ve caer, y en qué segundo de su muerte va
local PISO = 0.99 -- segundo de su muerte en que el cuerpo empieza a cargar el golpe
local CAE = 1.36 -- y en el que toca el piso (R.muerte, en AnimacionesReina)

-- Tomas en studs desde el centro de la reina: x = lado hacia el que cae, y = desde el piso, z = hacia atrás. La última es la de la caída
local FOV = 46
local TOMAS = {
	{ ojo = Vector3.new(15, 3, -31), mira = Vector3.new(0, 6, 2) },
	{ ojo = Vector3.new(10, 3, -24), mira = Vector3.new(0, 5.6, -1) },
	{ ojo = Vector3.new(5.5, 3.5, -18.5), mira = Vector3.new(0, 5.2, -4) },
	{ ojo = Vector3.new(21, 6, -25), mira = Vector3.new(3, 3.5, 3) },
	{ ojo = Vector3.new(13, 21, -30), mira = Vector3.new(1, 2, 5) }, -- desde arriba, ya en el piso
}
-- dónde se paran las que la mataron, viéndola: la última que mordió, primero
local PUESTOS = { Vector3.new(-13, 0, 7), Vector3.new(15, 0, 10), Vector3.new(-5, 0, 18), Vector3.new(8, 0, 19), Vector3.new(-17, 0, -3) }
local LUZ, FILO = Color3.fromRGB(255, 226, 176), Color3.fromRGB(255, 96, 60) -- la que le cae a la reina, y la de atrás
local FRANJA = 0.11 -- parte de la pantalla que tapa cada banda negra, arriba y abajo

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
	negro.ZIndex, negro.Parent = 2, noche
	-- sombra que entra de las cuatro orillas por igual: cuatro degradados que se recorren hacia el centro
	local orillas = {}
	for n = 0, 3 do
		local f = Instance.new("Frame")
		f.Size, f.BackgroundColor3, f.BorderSizePixel, f.Parent = UDim2.fromScale(1, 1), Color3.new(), 0, noche
		local g = Instance.new("UIGradient")
		g.Rotation = n * 90
		g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.15, 0.22), NumberSequenceKeypoint.new(0.32, 0.65), NumberSequenceKeypoint.new(0.5, 1), NumberSequenceKeypoint.new(1, 1) })
		g.Parent = f
		orillas[n + 1] = { g = g, dir = ({ Vector2.new(1, 0), Vector2.new(0, 1), Vector2.new(-1, 0), Vector2.new(0, -1) })[n + 1] }
	end
	-- k: 0 = nada, 1 = todo negro. "parejo": toda la pantalla por igual, sin sombra en las orillas
	local function oscurecer(k, parejo)
		for _, o in orillas do o.g.Offset = o.dir * (if parejo then -0.5 else k - 0.5) end
		negro.BackgroundTransparency = if parejo then 1 - k else 1 - suave((k - 0.4) / 0.6)
	end
	oscurecer(0)
	local function marco(y)
		local f = Instance.new("Frame")
		f.AnchorPoint, f.Position, f.Size, f.BackgroundColor3, f.BorderSizePixel, f.ZIndex = Vector2.new(0, y), UDim2.fromScale(0, y), UDim2.fromScale(1, 0), Color3.new(), 0, 3
		f.Parent = noche
		return f
	end
	local bandas = { marco(0), marco(1) }
	local tinte = Instance.new("ColorCorrectionEffect")
	tinte.Name, tinte.Parent = "Cine", game:GetService("Lighting")
	noche.Parent = yo:WaitForChild("PlayerGui")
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

	-- luces: se ponen poco antes de quedar en negro, porque Roblox tarda en alumbrar con ellas
	local luces = Instance.new("Folder")
	luces.Name = "CineLuces"
	local function foco(pos, clase, t)
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency, p.Size = "Foco", true, false, false, false, false, 1, Vector3.one
		p.CFrame, p.Parent = CFrame.new(base * (pos * s)), luces
		local l = Instance.new(clase)
		for k, v in t do l[k] = v end
		l.Parent = p
		return l
	end
	local function iluminar()
		foco(Vector3.new(0, 24, -3), "SpotLight", { Face = Enum.NormalId.Bottom, Angle = 62, Range = 48 * s, Brightness = 2.6, Color = LUZ })
		foco(Vector3.new(0, 7, 17), "PointLight", { Range = 26 * s, Brightness = 1.5, Color = FILO })
		luces.Parent = workspace
	end

	-- las que la mataron: atrás de ella, viéndola. Son copias sin animar, para que no muevan ni una pata; las de verdad no se ven
	local testigos = {} -- ya copiadas, esperando a que la pantalla quede en negro
	local function acomodar()
		local filas = {}
		for _, m in Coleccion:GetTagged("Hormiga") do
			local n = m:GetAttribute("Remate")
			if n and PUESTOS[n] and m ~= reina and m:IsDescendantOf(workspace) and m:FindFirstChild("HumanoidRootPart") then filas[n] = m end
		end
		for n, m in filas do
			local pecho, lugar = base * Vector3.new(0, 4 * s, 0), base * (PUESTOS[n] * s + Vector3.new(0, 4 * s, 0))
			local d = lugar - pecho
			local choca = workspace:Raycast(pecho, d.Unit * (d.Magnitude + 5), paredes)
			if choca then lugar = pecho + d.Unit * ((choca.Position - pecho).Magnitude - 5) end
			local piso = workspace:Raycast(lugar, Vector3.new(0, -16, 0), paredes)
			if not piso or (lugar - pecho).Magnitude < 10 * s then continue end -- no cabe
			local sePuede = m.Archivable -- las de las personas no se dejan copiar
			m.Archivable = true
			local copia = m:Clone()
			m.Archivable = sePuede
			if not copia then continue end
			for _, tag in copia:GetTags() do copia:RemoveTag(tag) end
			for _, x in copia:GetDescendants() do
				for _, tag in x:GetTags() do x:RemoveTag(tag) end
				if x:IsA("BasePart") then
					x.Anchored, x.CanCollide, x.CanQuery, x.CanTouch = x.Name == "HumanoidRootPart" and x.Parent == copia, false, false, false
				elseif x:IsA("Humanoid") or x:IsA("LayerCollector") or x:IsA("Highlight") or x:IsA("LuaSourceContainer") or x:IsA("Sound") or x:IsA("ParticleEmitter") then x:Destroy() end
			end
			local pos = piso.Position + Vector3.new(0, 1.5 * (m:GetAttribute("Escala") or 1), 0)
			copia.Name = "Testigo"
			copia.HumanoidRootPart.CFrame = CFrame.lookAt(pos, Vector3.new(base.X, pos.Y, base.Z))
			table.insert(testigos, copia)
			task.wait() -- una por cuadro, para que no se trabe
			if not Cine.activa then return end
		end
	end

	-- las demás hormigas no se ven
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
			if v.puesta ~= v.alfa or m == yo.Character then -- a tu hormiga la cámara de Roblox la vuelve a mostrar
				v.puesta = v.alfa
				for _, p in v.partes do p.LocalTransparencyModifier = v.alfa end
			end
		end
	end

	local repaso = 0 -- alguna puede nacer a media escena
	local preparo = false
	local inicio, entro, tiembla, cayo, crujio, sono = os.clock(), false, 0, false, false, false
	local vuelta = RunService.RenderStepped:Connect(function(dt)
		local t = os.clock() - inicio
		segundo = pelicula(t)
		if t < C.entra then oscurecer(suave((t - C.oscurece) / (C.negra - C.oscurece))) else oscurecer(1 - suave((t - C.entra) / C.aclara), true) end
		if not preparo and t >= C.prepara then
			preparo = true
			iluminar()
			task.spawn(acomodar)
		end
		local seca = suave((t - C.oscurece) / ((C.negra - C.oscurece) * 0.6)) -- se le va el color a todo
		if not entro then tinte.Saturation, tinte.Contrast = -0.85 * seca, 0.15 * seca
		else tinte.Saturation, tinte.Contrast, tinte.Brightness = -0.1, 0.15, 0 end
		if t >= C.negra and t >= repaso then -- ya en negro, pero todavía sin aclararse: que la luz y lo que carga Roblox al brincar la cámara no se vean
			if not entro then
				Vista.quietas = true
				for _, b in bandas do b.Size = UDim2.fromScale(1, FRANJA) end -- ya en negro: al aclararse ahí están
			end
			entro, repaso = true, t + 0.2
			for _, q in tomas do velar(q) end
			for _, m in testigos do if not m.Parent then m.Parent = luces end end
		end
		if not sono and t >= C.tambor then
			sono = true
			Sonidos.tocar("reina", nil, 1)
		end
		if not crujio and segundo >= PISO then
			crujio = true
			Sonidos.tocar("muerte", nil, 0.55)
		end
		if not cayo and segundo >= CAE then
			cayo, tiembla = true, 0.55
			polvo(base * (Vector3.new(0, 0.5, -3) * s))
			Sonidos.tocar("caida", nil, 0.4)
			Sonidos.tocar("desplome", nil, 0.7)
			polvo(base * (Vector3.new(3, 0.5, 2) * s))
		end
		local mia = veladas[yo.Character]
		if mia then for _, p in mia.partes do p.LocalTransparencyModifier = mia.alfa end end
		tiembla *= math.exp(-dt * 6)
		camara.CameraType = Enum.CameraType.Scriptable
		if t >= C.oscurece then camara.Focus = base end -- Roblox alumbra primero alrededor de este punto: si se queda con tu hormiga y la reina cayó lejos, sale a oscuras
		if not entro then -- congelada: cada quien ve lo que estaba viendo
			camara.CFrame, camara.FieldOfView = quieta, fovAntes - 12 * suave((t - C.oscurece) / (C.negra - C.oscurece)) -- se va cerrando
			return
		end
		-- un solo acercamiento que pasa por las tres primeras tomas, se abre para ver caer el cuerpo completo y al final se eleva
		local sube = suave((t - C.sube) / (C.cierra - C.sube))
		local cerca, abre = suave((t - C.entra) / (C.llega - C.entra)), suave((t - C.llega + 0.3) / C.abre) -- empieza a abrirse antes de terminar de acercarse: así no frena en seco
		local function por(que)
			local a, b, c = tomas[1][que], tomas[2][que], tomas[3][que]
			return a:Lerp(b, cerca):Lerp(b:Lerp(c, cerca), cerca):Lerp(tomas[4][que], abre):Lerp(tomas[5][que], sube)
		end
		local ojo, mira = por("ojo"), por("mira")
		local brinco = Vector3.new(math.sin(t * 28), math.sin(t * 35 + 1), math.sin(t * 31 + 2)) * tiembla -- vaivén, no al azar: al azar parecía que se saltaba cuadros
		camara.FieldOfView = FOV
		camara.CFrame = CFrame.lookAt(ojo + brinco, mira + brinco)
	end)
	function Cine.soltar()
		Cine.soltar = function() end
		vuelta:Disconnect()
		noche:Destroy()
		tinte:Destroy()
		luces:Destroy()
		Vista.quietas = false
		for _, m in testigos do if not m.Parent then m:Destroy() end end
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
