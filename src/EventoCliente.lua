-- LocalScript en StarterPlayerScripts. Lo que se ve del evento de cada mapa: la cuenta regresiva, la presa y el río, el termitero, la tormenta de arena y las migajas.
-- Las reglas las lleva EventosMapa.lua en el servidor; aquí solo se dibuja. La niebla de la tormenta la pone Cielo.lua (atributo "Velo" de Lighting).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local L = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Config = require(RS:WaitForChild("Config"))
local QUE, B, R2 = Config.EVENTO, Config.BLOQUE, math.sqrt(2)
if not QUE then return end
local yo = Players.LocalPlayer

local function en(u, v, y) return Vector3.new((u + v) / R2 * B, y, (u - v) / R2 * B) end
local function pieza(padre, nombre, tam, color, transparente)
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = nombre, true, false, false, false, false
	p.Material, p.Size, p.Color, p.Transparency = Enum.Material.SmoothPlastic, tam, color, transparente or 0
	p.Parent = padre
	return p
end
-- segundos desde que empezó el último, o nil
local function pasa()
	local desde = RS:GetAttribute("EventoDesde")
	return if desde and RS:GetAttribute("Fase") == "jugando" then workspace:GetServerTimeNow() - desde else nil
end
-- lo mismo, pero durante el aviso cuenta hacia atrás: -20 cuando se avisa, 0 al empezar. nil si no hay evento
local anterior, vista = nil, 0
local function reloj()
	local falta = RS:GetAttribute("EventoEn")
	if not falta or RS:GetAttribute("Fase") ~= "jugando" then return pasa() end
	-- EventoEn cambia una vez por segundo: entre uno y otro se cuenta aquí
	if falta ~= anterior then anterior, vista = falta, os.clock() end
	return -falta + math.min(1, os.clock() - vista)
end
-- las piezas sueltas y las macizas de un adorno del mapa, con el lugar que les toca
local function adorno(nombre, base)
	local lista = {}
	for _, m in workspace:GetDescendants() do
		if m:IsA("Model") and m.Name == nombre then
			for _, p in m:GetChildren() do
				if p:IsA("BasePart") then table.insert(lista, { p = p, cf = p.CFrame, tr = p.Transparency, l = base:PointToObjectSpace(p.Position), macizo = p.CanCollide }) end
			end
		end
	end
	return lista
end
-- sacudidas durante el aviso, cada vez más seguidas y más fuertes. 0 = quieto
local function temblor(t)
	if t >= 0 then return 0 end
	local fuerza = 0.25 + 0.75 * ((t + 20) / 20) ^ 2
	if t > -4 then return fuerza end
	local dentro = (t + 20) % 4
	return if dentro < 1.3 then fuerza * math.sin(dentro / 1.3 * math.pi) else 0
end
local Sonidos = require(RS:WaitForChild("Sonidos"))
local carpeta = Instance.new("Folder")
carpeta.Name = "Evento"
carpeta.Parent = workspace

---------------------------------------------------------------- cuenta regresiva: chiquita, entre el reloj y los avisos
do
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn = "CuentaEvento", false
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency, l.Font, l.TextSize, l.TextStrokeTransparency = 1, Enum.Font.GothamBold, 12, 0.5
	l.AnchorPoint, l.Position, l.Size, l.Visible = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 27), UDim2.fromOffset(220, 13), false
	l.TextColor3 = Color3.fromRGB(255, 232, 170)
	l.Parent = gui
	gui.Parent = yo:WaitForChild("PlayerGui")
	local nombre = ({ rio = "CRECE EL RÍO", termitas = "SALEN LAS TERMITAS", arena = "TORMENTA DE ARENA", migajas = "CAEN MIGAJAS" })[QUE]
	local function poner()
		local falta = RS:GetAttribute("EventoEn")
		l.Visible = falta ~= nil and yo:GetAttribute("Colonia") ~= nil and not yo:GetAttribute("Pruebas") and RS:GetAttribute("Fase") == "jugando"
		if falta then l.Text = ("%s EN %d"):format(nombre, falta) end
	end
	RS:GetAttributeChangedSignal("EventoEn"):Connect(poner)
	RS:GetAttributeChangedSignal("Fase"):Connect(poner)
	poner()
end

---------------------------------------------------------------- río: la presa cruje, se rompe, baja la ola y el agua se queda
if QUE == "rio" then
	local RIO = Config.EVENTOS.rio
	local tiras, cauce = Config.RIO_CRECE.tiras()
	local giro = CFrame.Angles(0, math.pi / 4, 0)
	local base = CFrame.new(en(3.4, 27.6, -4)) * CFrame.Angles(0, math.rad(135), 0) -- la "Presa" de RioSeco.lua: su frente ve al cauce
	local FONDO, HUECO = Config.RIO_CRECE.abajo, 20 -- studs a cada lado del centro que se lleva el agua
	-- Todo macizo: con piezas transparentes encimadas Roblox cambia cuál va adelante según la cámara, y parpadeaban
	local AGUA, AGUA2, HONDA, BLANCA, CLARA = Color3.fromRGB(50, 139, 149), Color3.fromRGB(70, 163, 164), Color3.fromRGB(58, 118, 130), Color3.fromRGB(205, 232, 228), Color3.fromRGB(126, 200, 191)
	local presa, tablas, espuma, chorros, ola, gotas, caida, azar

	local function alCauce(v) -- hacia dónde corre el agua ahí
		return giro * CFrame.Angles(0, -math.atan(cauce(v + 0.5) - cauce(v - 0.5)), 0)
	end
	local function armar()
		azar = Random.new(4)
		tablas, espuma, chorros, ola, gotas = {}, {}, {}, {}, {}
		presa = {}
		for _, q in adorno("Presa", base) do
			if math.abs(q.l.X) < (if q.macizo then HUECO - 4 else HUECO) then
				q.sale = Vector3.new(azar:NextNumber(-16, 16) + q.l.X * 0.5, azar:NextNumber(14, 36), azar:NextNumber(-85, -38))
				q.gira = Vector3.new(azar:NextNumber(-5, 5), azar:NextNumber(-3, 3), azar:NextNumber(-5, 5))
				q.lado = azar:NextNumber(-3.4, 3.4)
				q.fase, q.tarda = azar:NextNumber(0, 6), azar:NextNumber(0, 0.25)
				q.agua = q.p.Size.Z < 0.75 -- los hilitos que ya se colaban: al romperse solo se quitan
				table.insert(presa, q)
			end
		end
		for n, q in { { -12, 9, -17 }, { 14, 15, -12 }, { 2, 6, -7 }, { -4, 18, -4 } } do -- x, altura y segundo del aviso en que se abre cada fuga
			chorros[n] = { p = pieza(carpeta, "Chorro", Vector3.new(1.6, 0.9, 1), AGUA2, 1), pie = pieza(carpeta, "Chorro", Vector3.new(4, 1, 3), BLANCA, 1), x = q[1], y = q[2], abre = q[3] }
		end
	end
	local function romper()
		for n, q in tiras do
			tablas[n] = pieza(carpeta, "Agua", Vector3.new(q[4] * B + 0.1, 0.5, q[3] * B), AGUA:Lerp(AGUA2, 0.24 + math.sin(q[2]*0.67)*0.22), 0)
		end
		for n = 1, 16 do
			local largo = azar:NextNumber(3, 8)
			local e = {v = 24 - (n-1)*3.85, lado = (n%2*2-1)*azar:NextNumber(0.2, 4.1), corre = azar:NextNumber(1.2, 2.1), fase = n*2.4}
			e.p = pieza(carpeta, "Espuma", Vector3.new(largo, 0.34, 1.3), CLARA, 0)
			e.cresta = pieza(carpeta, "Espuma", Vector3.new(largo*0.58, 0.42, 0.84), BLANCA, 0)
			e.isla = pieza(carpeta, "Espuma", Vector3.new(1.1, 0.32, 0.96), BLANCA, 0)
			table.insert(espuma, e)
		end
		-- la ola: cuatro filas de siete bloques, la de adelante de pura espuma, y encima una cresta blanca
		for f, q in { { 0, -4.2, 6, BLANCA, 0 }, { 0.9, 0, 8, HONDA, 0 }, { 2.2, -1.6, 9, AGUA, 0 }, { 3.6, -3.4, 10, AGUA2, 0 }, { 0.6, 0.9, 5, BLANCA, 0 } } do
			for j = -3, 3 do
				table.insert(ola, { p = pieza(carpeta, "Ola", Vector3.new(q[3], if f == 5 then 1.6 else 14, 12.8), q[4], q[5]), atras = q[1], baja = q[2] - (j / 3) ^ 2 * 3.5, j = j * 2.05, mitad = if f == 5 then 0.8 else 7, fase = azar:NextNumber(0, 6) })
			end
		end
		for n = 1, 16 do
			local t = azar:NextNumber(1, 2.6)
			table.insert(gotas, { p = pieza(carpeta, "Gota", Vector3.new(t, t, t), if n % 3 == 0 then AGUA2 else BLANCA, 0), j = azar:NextNumber(-6, 6), fase = azar:NextNumber(0, 1), alto = azar:NextNumber(3, 9), lejos = azar:NextNumber(-1.6, 1) })
		end
		-- por el hueco sigue bajando agua toda la partida
		caida = { rayas = {} }
		-- Cada corriente se despeña en un punto distinto y llega más lejos en el centro.
		local borde = -(HUECO*2-5)/2
		for n, largo in { 23, 26, 25, 31, 29, 28, 24 } do
			local ancho = ({ 3, 6, 4, 8, 3, 7, 4 })[n]
			borde += ancho
			local tono = AGUA:Lerp(AGUA2, (n*0.38)%1)
			caida.rayas[n] = {
				largo = largo, labio = 4 + (n*3)%5, ancho = ancho,
				arriba = pieza(carpeta, "Labio", Vector3.one, tono),
				abajo = pieza(carpeta, "Caida", Vector3.one, tono:Lerp(CLARA,0.12)),
				borde = pieza(carpeta, "Rompiente", Vector3.new(ancho+0.3, 1.3+n%3*0.25, 3+n%3), if n%2==0 then BLANCA else CLARA),
				salto = pieza(carpeta, "Salpique", Vector3.one*(0.55+n%3*0.3), BLANCA), p = pieza(carpeta, "Espuma", Vector3.new(azar:NextNumber(1, 2.4), 0.3, azar:NextNumber(3, 8)), if n%3==0 then CLARA else BLANCA, 0), x = borde - ancho/2, fase = n * 0.37 % 1 }
		end
	end
	-- al terminar la partida la presa vuelve a estar entera
	local function quitar()
		for _, q in presa do if q.p.Parent then q.p.CFrame, q.p.Transparency = q.cf, q.tr end end
		carpeta:ClearAllChildren()
		L:SetAttribute("Rugido", nil)
		presa, caida = nil, nil
	end

	local quieta, rota, idos, ultima, crujio = false, false, false, 0, nil
	RunService.Heartbeat:Connect(function()
		local t = reloj()
		if not t then
			if presa then quitar() end
			quieta, rota, idos = false, false, false
			return
		end
		if os.clock() - ultima < 1 / 30 then return end
		local dt = math.min(os.clock() - ultima, 0.2)
		ultima = os.clock()
		if not presa then armar() end
		local partes, cf = {}, {}
		local function va(p, c) table.insert(partes, p) table.insert(cf, c) end
		if t < 0 then
			-- cruje, tiembla y se le abren fugas
			local fuerza = temblor(t)
			local cual = if t > -4 then -math.floor(-t / 1.3) else (t + 20) // 4 + 10
			if fuerza > 0 and cual ~= crujio then
				crujio = cual
				Sonidos.tocar("cruje", nil, 0.36 + 0.1 * (t + 20) / 20)
			end
			for _, q in presa do
				if q.macizo then continue end
				local a = os.clock() * 34 + q.fase
				va(q.p, q.cf * CFrame.Angles(math.sin(a * 0.9) * 0.02 * fuerza, 0, math.sin(a) * 0.03 * fuerza) + Vector3.new(math.sin(a) * 0.35, math.sin(a * 1.3) * 0.25, math.cos(a) * 0.35) * fuerza)
			end
			for _, q in chorros do
				local k = math.clamp((t - q.abre) / 0.7, 0, 1)
				q.p.Transparency, q.pie.Transparency = if k > 0 then 0 else 1, if k == 1 then 0 else 1
				if k > 0 then
					local crece = 1 + 1.2 * math.clamp((t - q.abre) / 12, 0, 1)
					local a, z = Vector3.new(q.x, q.y, -16), Vector3.new(q.x, -4, -20 - q.y * 0.75)
					local punta = a:Lerp(z, k)
					q.p.Size = Vector3.new(1.6 * crece, 0.9 * crece, (punta - a).Magnitude)
					va(q.p, base * CFrame.lookAt(a:Lerp(punta, 0.5), punta))
					va(q.pie, base * CFrame.new(q.x, -3.4 + math.sin(t * 11 + q.x) * 0.5, z.Z) * CFrame.Angles(0, t * 3, 0))
				end
			end
			workspace:BulkMoveTo(partes, cf, Enum.BulkMoveMode.FireCFrameChanged)
			return
		end
		local nivel, frente = Config.crecida(t) - 0.35, Config.ola(t) -- un poco abajo del piso de las orillas (1.5): a la misma altura parpadeaban
		if not rota then
			rota = true
			romper()
			for _, q in chorros do q.p:Destroy() q.pie:Destroy() end
			if t < 3 then
				Sonidos.tocar("cruje", nil, 0.3)
				Sonidos.tocar("desplome", nil, 0.6)
			end
		end
		-- los troncos salen volando; el lodo de adentro se hunde
		if t < 4.5 or not idos then
			idos = t >= 4.5
			for _, q in presa do
				local s = math.max(0, t - q.tarda)
				if q.macizo then
					q.p.Transparency = if s > 0.6 then 1 else q.tr
					va(q.p, q.cf - Vector3.new(0, 30 * math.min(1, s / 0.6), 0))
				else
					q.p.Transparency = if q.agua or s > 3.6 then 1 else q.tr
					local lugar = base:PointToWorldSpace(q.l + q.sale * s - Vector3.new(0, 36 * s * s, 0))
					if not q.cae and lugar.Y < nivel + 0.5 and s > 0.4 then -- tocó el agua: ahí deja de dar vueltas
						q.cae, q.v = s, (lugar.X - lugar.Z) / math.sqrt(2) / B
						q.lado = math.clamp((lugar.X + lugar.Z) / math.sqrt(2) / B - cauce(q.v), -3.6, 3.6)
					end
					local gira = q.cf.Rotation * CFrame.Angles(q.gira.X * (q.cae or s), q.gira.Y * (q.cae or s), q.gira.Z * (q.cae or s))
					if q.cae then -- flota acostado, se lo lleva la corriente por el cauce y se hunde
						local d = s - q.cae
						local v = q.v - d * 5
						local acostado = alCauce(v) * CFrame.Angles(math.sin(s * 2 + q.fase) * 0.06, q.fase + d * 0.3, 0) * (if q.p.Size.Y > math.max(q.p.Size.X, q.p.Size.Z) then CFrame.Angles(0, 0, math.pi / 2) else CFrame.identity)
						lugar = lugar:Lerp(en(cauce(v) + q.lado, v, nivel + math.sin(s * 3 + q.fase) * 0.3 - math.max(0, s - 2.4) ^ 2 * 9), math.min(1, d / 0.35))
						gira = gira:Lerp(acostado, math.min(1, d / 0.5))
					end
					va(q.p, CFrame.new(lugar) * gira)
				end
			end
		end
		L:SetAttribute("Rugido", if t < 9 then math.round(20 * math.min(1, t / 0.4, (9 - t) / 4)) / 20 else 0)
		if not quieta then -- al llegar arriba ya no se tocan
			for n, q in tiras do -- detrás de la ola, a su altura; delante, seco
				local k = math.clamp((q[2] - frente) / 3, 0, 1)
				va(tablas[n], CFrame.new(en(q[1], q[2], FONDO + (nivel - FONDO) * k - 0.25)) * giro)
			end
			quieta = t > RIO.sube
		end
		if #ola > 0 then
			if t > RIO.ola + 0.3 then
				for _, q in ola do q.p:Destroy() end
				for _, q in gotas do q.p:Destroy() end
				table.clear(ola)
				table.clear(gotas)
			else
				local cresta = math.min(nivel + 9, 5) - math.max(0, t - RIO.ola + 0.5) * 12
				local rumbo = alCauce(frente)
				local cerca = CFrame.new(en(cauce(frente), frente, 0)) * rumbo -- X = río arriba, Z = de orilla a orilla
				for _, q in ola do
					local v = frente + q.atras
					local alto = cresta + q.baja + math.sin(t * 5 + q.j * 0.5 + q.atras) * 0.5
					va(q.p, CFrame.new(en(cauce(v), v, alto - q.mitad)) * alCauce(v) * CFrame.new(math.cos(t * 4 + q.j * 0.6) * 0.6, 0, q.j * B))
				end
				for _, q in gotas do
					local s = (t * 1.6 + q.fase) % 1
					va(q.p, cerca * CFrame.new(q.lejos * B - s * 7, cresta - 1 + q.alto * 4 * s * (1 - s), q.j * B) * CFrame.Angles(s * 5, q.fase * 6, s * 4))
				end
			end
		end
		if workspace.CurrentCamera.CFrame.Position.Y >= -12 then -- desde abajo no se ve
			local abre = math.clamp(t / 0.5, 0.01, 1)
			for _, q in caida.rayas do
				local x = q.x*abre
				local a = Vector3.new(x, 18.1, 14)
				local b = Vector3.new(x, 16.9-q.fase*0.7, -q.labio)
				local z = Vector3.new(x, nivel+3.6, -q.largo)
				local largo = (z-b).Magnitude
				local tabla = base*CFrame.lookAt(b:Lerp(z,0.5),z)
				local ancho = q.ancho*abre + 0.09
				local tam = Vector3.new(ancho, 2.6, largo+1.4)
				if q.apertura ~= abre or q.largoActual ~= largo then
					q.apertura, q.largoActual = abre, largo
					q.arriba.Size = Vector3.new(ancho,2.6,(b-a).Magnitude+1)
					q.abajo.Size = tam
				end
				va(q.arriba, base*CFrame.lookAt(a:Lerp(b,0.5),b))
				va(q.abajo, tabla)
				local s = (t*1.1+q.fase)%1
				local f = (t*1.65+q.fase)%1
				local pie = base*CFrame.new(z)
				va(q.borde, pie*CFrame.new(0,0.85+0.29*math.sin(t*6+q.x),-0.6-q.fase*2))
				va(q.salto, pie*CFrame.new(0,0.4+f*(1-f)*14,-2-f*5)*CFrame.Angles(f*4,q.x,0))
				va(q.p, tabla*CFrame.new((q.fase-0.5)*(q.ancho-2),1.3,(largo-q.p.Size.Z)*(0.5-s)))
			end
			for _, e in espuma do
				e.v -= e.corre * dt * (if quieta then 1 else 2)
				if e.v < -38 then e.v = 24 end
				local pulso = math.sin(t*2+e.fase)
				local altura = if e.v > frente + 3 then nivel + 0.05*pulso else FONDO - 1
				local c = CFrame.new(en(cauce(e.v)+e.lado, e.v, altura))*alCauce(e.v)
				va(e.p, c)
				va(e.cresta, c*CFrame.new(0.9*pulso,0.04,if e.lado > 0 then 0.91 else -0.91))
				va(e.isla, c*CFrame.new(e.p.Size.X/2+1.4+pulso*0.6,0,-0.44))
			end
		end
		workspace:BulkMoveTo(partes, cf, Enum.BulkMoveMode.FireCFrameChanged)
	end)
end

---------------------------------------------------------------- termitas: antes de salir, el termitero tiembla un poco y le sale poquito polvo por las bocas
if QUE == "termitas" then
	local base = CFrame.new(en(0, 28.2, 0)) * CFrame.Angles(0, math.rad(135), 0) -- el "Termitero" de Sabana.lua: sus bocas ven al centro
	local cuerpo, polvos, sono, movido
	local function armar()
		cuerpo = {}
		for _, q in adorno("Termitero", base) do if not q.macizo then table.insert(cuerpo, q) end end
		polvos = {}
		for boca = -1, 1 do
			for i = 1, 7 do
				local fino = i % 2 == 0
				local tam = if fino then 0.46 else 1.2 + i * 0.17
				local color = if fino then Color3.fromRGB(150,83,46) else Color3.fromRGB(229,177,109)
				local p = pieza(carpeta, "Terron", Vector3.new(tam,tam*0.75,tam), color, 1)
				table.insert(polvos, {p=p, x=boca*20, fino=fino, fase=(i*0.43+boca*0.27)%1, lado=(i-4)*1.4})
			end
		end
	end
	local function quieto()
		for _, q in cuerpo do if q.p.Parent then q.p.CFrame = q.cf end end
		movido = false
	end
	local function quitar()
		if movido then quieto() end
		carpeta:ClearAllChildren()
		cuerpo = nil
	end
	local ultima = 0
	RunService.Heartbeat:Connect(function()
		local t = reloj()
		if not t or t > 3 then
			if cuerpo then quitar() end
			return
		end
		if os.clock() - ultima < 1 / 30 then return end
		ultima = os.clock()
		if not cuerpo then armar() end
		local fuerza = if t < 0 then temblor(t) else math.max(0, 1 - t / 1.2)
		for _, e in polvos do
			local f = (t * (if e.fino then 1.65 else 0.95) + e.fase) % 1
			e.p.Transparency = 1 - fuerza * math.sin(f*math.pi) * (if e.fino then 1 else 0.56)
			if fuerza > 0 then
				local y = if e.fino then 2 + 17*f*(1-f) else 1.4 + 4*f
				e.p.CFrame = base * CFrame.new(e.x+e.lado*(0.7+f), y, -43-f*9)
					* CFrame.Angles(if e.fino then f*5 else 0, e.lado+f, 0)
			end
		end
		local cual = if t >= 0 then 0 else (t + 20) // 4 + 1
		if fuerza > 0 and cual ~= sono then
			sono = cual
			Sonidos.tocar(if t >= 0 then "desplome" else "romper", nil, if t >= 0 then 0.6 else 0.62)
		end
		if fuerza > 0 then
			local partes, cf = {}, {}
			movido = true
			-- todo junto, como un solo cerro: se ladea desde el pie
			local a = os.clock() * 31
			local mueve = base * CFrame.new(math.sin(a) * 0.22 * fuerza, 0, math.cos(a * 0.8) * 0.16 * fuerza) * CFrame.Angles(math.sin(a * 0.7) * 0.0025 * fuerza, 0, math.sin(a) * 0.0037 * fuerza) * base:Inverse()
			for _, q in cuerpo do
				table.insert(partes, q.p)
				table.insert(cf, mueve * q.cf)
			end
			workspace:BulkMoveTo(partes, cf, Enum.BulkMoveMode.FireCFrameChanged)
		elseif movido then quieto() end
	end)
end

---------------------------------------------------------------- arena
-- Se arma con pocas piezas: un frente de 27 cubos que se acerca, 6 tablas alrededor de la cámara que tapan el cielo,
-- 44 rachas de arena que pasan volando, una pared en la boca de los nidos para verla desde adentro,
-- y tres emisores de polvo (oscuro, medio y claro) que entre todos rondan las 65 partículas, siempre detrás de tu hormiga
if QUE == "arena" then
	local A, AVISO = Config.EVENTOS.arena, Config.EVENTOS.aviso
	local DURA = A.entra + A.densa + A.sale
	local CLARO, MEDIO, OSCURO = Color3.fromRGB(226, 188, 134), Color3.fromRGB(205, 162, 108), Color3.fromRGB(178, 134, 88)
	local frente, caja, cortinas, rachas, polvo, azar = nil, nil, nil, nil, nil, Random.new(7)
	local VIENTO = en(0.35, -1, 0).Unit
	-- color, cuántas por segundo, tamaño al nacer y al irse, transparencia y velocidad
	local POLVO = {
		{ Color3.fromRGB(62, 38, 20), 14, 18, 34, 0, 60 },
		{ Color3.fromRGB(158, 102, 48), 11, 22, 40, 0.1, 50 },
		{ Color3.fromRGB(250, 205, 138), 18, 12, 28, 0.1, 72 },
	}
	local function armar()
		frente, caja, cortinas = {}, {}, {}
		for capa = 1, 3 do
			for c = -4, 4 do
				local tam = Vector3.new(azar:NextNumber(100, 135), azar:NextNumber(150, 215) + capa * 22, 34)
				table.insert(frente, { p = pieza(carpeta, "Frente", tam, ({ MEDIO, OSCURO, OSCURO:Lerp(Color3.new(), 0.16) })[capa], ({ 0.4, 0.2, 0.05 })[capa]), alfa = ({ 0.4, 0.2, 0.05 })[capa], u = c * 14.5 + azar:NextNumber(-2, 2), atras = (capa - 1) * 5.5 + azar:NextNumber(0, 2.5), alto = tam.Y / 2 - 22, fase = azar:NextNumber(0, 6) })
			end
		end
		for _, d in { Vector3.xAxis, -Vector3.xAxis, Vector3.yAxis, -Vector3.yAxis, Vector3.zAxis, -Vector3.zAxis } do
			local a = Vector3.new(math.abs(d.X), math.abs(d.Y), math.abs(d.Z))
			table.insert(caja, { p = pieza(carpeta, "Cielo", Vector3.one * 324 - a * 320, CLARO, 1), d = d * 160 })
		end
		for _, r in Config.RAMPAS do
			for c = 1, 2 do
				local abajo, arriba = Config.punto(c, r.a[1], r.a[2], 0), Config.punto(c, r.b[1], r.b[2], 0)
				local dir = (arriba - abajo).Unit
				local pos = arriba + dir * 34 + Vector3.new(0, 54, 0)
				table.insert(cortinas, { p = pieza(carpeta, "Cortina", Vector3.new(170, 190, 2), Color3.fromRGB(196, 146, 92), 1), cf = CFrame.lookAt(pos, pos + dir), boca = arriba, dir = dir })
			end
		end
		rachas = {}
		for n = 1, 44 do
			local grueso = azar:NextNumber(0.06, 0.15)
			table.insert(rachas, { p = pieza(carpeta, "Racha", Vector3.new(grueso, grueso, azar:NextNumber(7, 18)), if n % 2 == 0 then Color3.fromRGB(239, 206, 154) else Color3.fromRGB(207, 172, 125), 1), x = azar:NextNumber(-50, 50), y = azar:NextNumber(0, 1) ^ 1.4 * 30 - 1, z = azar:NextNumber(0, 120), vel = azar:NextNumber(120, 190), fase = azar:NextNumber(0, 6) })
		end
		polvo = pieza(carpeta, "Polvo", Vector3.new(150, 30, 10), POLVO[2][1], 1)
		for n, q in POLVO do
			local e = Instance.new("ParticleEmitter")
			e.Name, e.Texture = "Polvo" .. n, "rbxasset://textures/particles/smoke_main.dds"
			e.Color, e.LightEmission, e.LightInfluence = ColorSequence.new(q[1]), 0, 0.6
			e.Rate, e.Lifetime, e.Size = q[2], NumberRange.new(1.3, 1.7), NumberSequence.new(q[3], q[4])
			e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, q[5]), NumberSequenceKeypoint.new(0.65, q[5]), NumberSequenceKeypoint.new(1, 1) })
			e.Squash = NumberSequence.new(-0.8) -- alargadas a lo ancho, como las arrastra el viento
			e.Rotation, e.RotSpeed = NumberRange.new(-14, 14), NumberRange.new(-10, 10)
			e.EmissionDirection, e.SpreadAngle, e.Speed = Enum.NormalId.Right, Vector2.new(4, 4), NumberRange.new(q[6] * 0.8, q[6] * 1.2)
			e.Enabled = false
			e.Parent = polvo
		end
	end
	local function quitar()
		carpeta:ClearAllChildren()
		frente, caja, cortinas, rachas, polvo = nil, nil, nil, nil, nil
		L:SetAttribute("Viento", nil)
	end
	local vivas = false
	RunService:BindToRenderStep("TormentaDeArena", Enum.RenderPriority.Camera.Value + 1, function()
		local t = reloj()
		if not t or t > DURA then
			if frente then quitar() end
			return
		end
		if not frente then armar() end
		local camara, k = workspace.CurrentCamera, Config.tormenta(t)
		local ojo, velo, adentro = camara.CFrame.Position, L:GetAttribute("Velo") or 0, 1 - (L:GetAttribute("Afuera") or 1)
		-- el frente viene de un costado: las dos colonias lo ven llegar a la misma distancia
		local partes, cf = {}, {}
		if frente[1].p.Parent then
			if t > A.entra + 0.5 then
				for _, f in frente do f.p:Destroy() end
			else
				local v = if t < 0 then 36 - t / AVISO * 62 else 36 - t / A.entra * 70
				local a, b = camara.Focus.Position, ojo
				local cerca = math.max(a.X - a.Z, b.X - b.Z) / math.sqrt(2) / Config.BLOQUE
				for n, f in frente do
					partes[n] = f.p
					-- se deshace antes de llegar a tu hormiga o a la cámara: si no, un cubo le pasaba por encima
					f.p.Transparency = 1 - (1 - f.alfa) * math.clamp(((v + f.atras - cerca) * Config.BLOQUE - 24) / 50, 0, 1)
					cf[n] = CFrame.new(en(f.u, v + f.atras, f.alto + math.sin(t * 1.3 + f.fase) * 5)) * CFrame.Angles(0, -math.pi / 4 + math.sin(t * 0.7 + f.fase) * 0.09, math.sin(t + f.fase) * 0.05)
				end
			end
		end
		local tapa = math.clamp((velo - 0.3) / 0.45, 0, 1)
		for _, q in caja do
			q.p.Transparency = 1 - tapa
			if tapa > 0 then
				q.p.Color = L.FogColor
				table.insert(partes, q.p)
				table.insert(cf, CFrame.new(ojo + q.d))
			end
		end
		local yo, mira = camara.Focus.Position, camara.CFrame.LookVector * Vector3.new(1, 0, 1)
		mira = if mira.Magnitude > 0.05 then mira.Unit else Vector3.zAxis
		local dentro, boca = k * math.clamp(adentro * 1.6 - 0.3, 0, 1), nil
		for _, q in cortinas do
			q.p.Transparency = 1 - dentro
			if dentro > 0 then
				table.insert(partes, q.p)
				table.insert(cf, q.cf)
				if not boca or (q.boca - ojo).Magnitude < (boca.boca - ojo).Magnitude then boca = q end
			end
		end
		if tapa > 0 or vivas then
			vivas = tapa > 0 -- un cuadro más después de apagarse, para que ninguna se quede a medias
			-- arena que pasa volando con el viento
			local lado = VIENTO:Cross(Vector3.yAxis)
			for _, q in rachas do
				local z = (q.z + t * q.vel) % 120
				q.p.Transparency = 1 - 0.45 * tapa * math.min(1, z / 20, (120 - z) / 20)
				local pos = yo + VIENTO * (z - 60) + lado * (q.x + math.sin(t * 3 + q.fase) * 1.5) + Vector3.new(0, q.y + math.sin(t * 5 + q.fase) * 0.8, 0)
				table.insert(partes, q.p)
				table.insert(cf, CFrame.lookAt(pos, pos + VIENTO + Vector3.new(0, math.cos(t * 5 + q.fase) * 0.08, 0)))
			end
		end
		-- el polvo cruza la pantalla con el viento, detrás de tu hormiga y nunca entre ella y la cámara. Adentro, frente a la boca más cercana
		local frenteA, desde = mira, yo + mira * 12
		if dentro > 0.3 and boca then frenteA, desde = (boca.dir * Vector3.new(1, 0, 1)).Unit, boca.boca + boca.dir * 17 end
		local lado = frenteA:Cross(Vector3.yAxis)
		if lado:Dot(VIENTO) < 0 then lado = -lado end
		table.insert(partes, polvo)
		table.insert(cf, CFrame.fromMatrix(desde - lado * 35 + Vector3.new(0, 11, 0), lado, Vector3.yAxis))
		workspace:BulkMoveTo(partes, cf, Enum.BulkMoveMode.FireCFrameChanged)
		-- el viento se oye desde que el frente se acerca; adentro llega apagado. Lo toca Sonidos.ambiente
		L:SetAttribute("Viento", math.round(40 * math.max(k, if t < 0 then 0.3 * ((t + AVISO) / AVISO) ^ 2 elseif t < A.entra then 0.3 else 0) * (1 - 0.65 * adentro)) / 40)
		for _, e in polvo:GetChildren() do e.Enabled = velo > 0.2 or dentro > 0.3 end
	end)
end

---------------------------------------------------------------- migajas: caen del cielo y una luz las señala mientras nadie se las lleve
if QUE == "migajas" then
	local CAE, ALTO = Config.EVENTOS.migajas.cae, 110
	local cayendo = {}
	-- ya en el piso tapa el paso, para que se entienda que hay que morderla. Cada quien la vuelve maciza en su pantalla y solo para
	-- su hormiga: así no hay retraso, y los bots, que mueve el servidor, no se quedan atorados en ella
	local cajas = {}
	RunService.Stepped:Connect(function()
		local c = yo.Character
		local raiz = c and c:FindFirstChild("HumanoidRootPart")
		for m, q in cajas do
			if not m.Parent then cajas[m] = nil continue end
			if cayendo[m] then continue end
			q.CanCollide = raiz ~= nil and Config.migajaTapa(q.CanCollide, raiz.Position, c:GetAttribute("Escala") or 1, q.CFrame, q.Size)
		end
	end)
	-- el rayo que la señala: sale cuando ya tocó el piso y se dispara hacia arriba. Tan alto que la punta mide menos de un pixel
	local ALTURA, SUBE = 1900, 0.6
	local rayos = {}
	local function rayo(m, desde, yaEstaba)
		local p = pieza(m, "Luz", Vector3.new(2.2, 0.05, 2.2), Color3.fromRGB(255, 243, 200), 0.78)
		p.Material = Enum.Material.Neon
		p.CFrame = CFrame.new(desde)
		rayos[m] = { p = p, desde = desde, t0 = if yaEstaba then -math.huge else os.clock() }
	end
	RunService.Heartbeat:Connect(function()
		for m, q in rayos do
			if not m.Parent then rayos[m] = nil continue end
			local s = math.min((os.clock() - q.t0) / SUBE, 1)
			local largo = math.max(0.05, ALTURA * s ^ 2.5)
			q.p.Size, q.p.CFrame = Vector3.new(2.2, largo, 2.2), CFrame.new(q.desde + Vector3.new(0, largo / 2, 0))
			if s == 1 then rayos[m] = nil end
		end
	end)
	local function nueva(m)
		if not m:IsA("Model") then return end
		task.wait() -- que terminen de llegar sus piezas
		local t = pasa()
		local base = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
		if not base then return end
		local cf, tam = m:GetBoundingBox() -- antes de subirla y de ponerle el rayo
		local caja = pieza(m, "Caja", tam * Vector3.new(0.88, 1, 0.88), base.Color, 1)
		caja.CFrame = cf
		local alto = base.Position + Vector3.new(0, 3, 0)
		if not t or t > CAE then
			cajas[m] = caja
			rayo(m, alto, true)
			return
		end
		local q = { partes = {}, cf = {}, desde = os.clock() - t, alto = alto }
		for _, p in m:GetChildren() do
			if p.Name == "Pan" then table.insert(q.partes, p) table.insert(q.cf, p.CFrame) end
		end
		cayendo[m] = q
		cajas[m] = caja
	end
	RunService.Heartbeat:Connect(function()
		for m, q in cayendo do
			local s = math.min((os.clock() - q.desde) / CAE, 1)
			if not m.Parent then cayendo[m] = nil continue end
			local alto = ALTO * (1 - s ^ 1.4) -- acelera poquito y ahí se queda, sin rebotar
			local cf = {}
			for n, c in q.cf do cf[n] = c + Vector3.new(0, alto, 0) end
			workspace:BulkMoveTo(q.partes, cf, Enum.BulkMoveMode.FireCFrameChanged)
			if s == 1 then
				cayendo[m] = nil
				rayo(m, q.alto)
			end
		end
	end)
	-- la sombra: crece y se oscurece hasta que la migaja toca el piso
	local sombras = {}
	local ANTES = Config.EVENTOS.migajas.sombra + CAE
	local function sombra(p)
		if not p:IsA("BasePart") then return end
		local otra = pieza(p, "Sombra", p.Size, p.Color, 1) -- la misma, girada: entre las dos se ve casi redonda
		sombras[p] = { otra = otra, cf = p.CFrame, cae = p:GetAttribute("Cae") or 0 }
	end
	RunService.Heartbeat:Connect(function()
		for p, q in sombras do
			if not p.Parent then sombras[p] = nil continue end
			local s = math.clamp(1 - (q.cae - workspace:GetServerTimeNow()) / ANTES, 0, 1)
			local ancho = 3 + 7 * s + math.sin(os.clock() * 6) * 0.35
			p.Size, p.Transparency = Vector3.new(ancho, 0.1, ancho), 0.8 - 0.4 * s
			q.otra.Size, q.otra.Transparency, q.otra.CFrame = p.Size, p.Transparency, q.cf * CFrame.Angles(0, math.pi / 4, 0)
		end
	end)
	local marcas = workspace:WaitForChild("SombrasMigajas")
	marcas.ChildAdded:Connect(sombra)
	for _, p in marcas:GetChildren() do sombra(p) end
	local todas = workspace:WaitForChild("Migajas")
	todas.ChildAdded:Connect(nueva)
	for _, m in todas:GetChildren() do task.spawn(nueva, m) end
end
