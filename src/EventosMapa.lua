-- ModuleScript en ServerScriptService. El evento de cada mapa: cuándo avisa, cuándo empieza y qué hace.
-- Config.EVENTO dice cuál le toca al mapa: "rio" (crece y se queda), "termitas" (forrajean por oleadas), "arena" (tormenta) o "migajas".
-- Los números están en Config.EVENTOS. Lo que se ve lo dibuja EventoCliente.lua con los atributos EventoEn (segundos que faltan) y EventoDesde.
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS.Config)
local Mundo = require(script.Parent.Mundo)

local Eventos = {}
local E, QUE, B, R2 = Config.EVENTOS, Config.EVENTO, Config.BLOQUE, math.sqrt(2)
local D = QUE and E[QUE]
local AVISOS = {
	rio = { "El río va a crecer\nSal del cauce: solo se cruzará por los puentes y la cueva", "¡Crece el río!\nCruza por los puentes o por la cueva", Color3.fromRGB(150, 215, 255) },
	termitas = { "Las termitas van a salir\nVan por comida al centro. La cueva es buen rodeo", "¡Salen las termitas!\nDan ADN, pero se defienden", Color3.fromRGB(255, 205, 150) },
	arena = { "Se acerca una tormenta\nLa arena no entra en nidos ni cuevas", "¡Tormenta de arena!\nCasi no se ve: cuidado con quien sale de la arena", Color3.fromRGB(240, 205, 150) },
	migajas = { "Van a caer migajas\nMuérdelas para comerlas", "¡Caen migajas!\nMuérdelas: cada una da " .. E.migajas.valor .. " ADN", Color3.fromRGB(255, 240, 190) },
}
local P -- lo que presta el servidor
local va, avisado, empezo = 0, 0, 0 -- cuántos van, cuántos se han avisado y cuándo empezó el último
local encima = false -- desde el aviso hasta que se acaba: los bots cambian de camino
local rng = Random.new()

local function aUV(p) return (p.X + p.Z) / R2 / B, (p.X - p.Z) / R2 / B end
local function deUV(u, v, y) return Vector3.new((u + v) / R2 * B, y or 0, (u - v) / R2 * B) end
local function plano(v) return Vector3.new(v.X, 0, v.Z) end

-- piso parejo y sin nada encima en ese punto, o nil
local cajon
local function pisoLibre(u, v, alto)
	local t = workspace:Raycast(deUV(u, v, 60), Vector3.new(0, -80, 0), P.rayoSuelo)
	if not t or t.Normal.Y < 0.85 or t.Position.Y < -1.5 or t.Position.Y > alto then return nil end
	if not cajon then
		cajon = OverlapParams.new()
		cajon.FilterType, cajon.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Mundo }
	end
	if #workspace:GetPartBoundsInBox(CFrame.new(t.Position + Vector3.new(0, 5.5, 0)), Vector3.new(7, 7, 7), cajon) > 0 then return nil end
	return t.Position
end

---------------------------------------------------------------- río: el agua sube y se queda. No hace daño: nadas y la corriente te lleva a la orilla más cercana (Config.nadar)
local RIO = Config.RIO_CRECE
local function crecido() return QUE == "rio" and va > 0 end
-- a un bicho lo lleva hacia su casa; a las hormigas, a la que tenían más cerca al caer
local function suOrilla(u)
	if u.tipo == "bicho" then return Config.orillaCerca(u.casa) end
	return u.nada and u.orilla or Config.orillaCerca(u.raiz.Position)
end
-- el bicho que vive en el cauce se muda a la orilla más cercana, o se la pasaría regresando al agua
local function mudar(u)
	local a, b = aUV(u.casa)
	if not RIO.enAgua(a, b) then return end
	local da, db = RIO.corriente(suOrilla(u), a, b)
	for n = 1, 20 do
		local x, y = a + da * n, b + db * n
		local p = not RIO.enAgua(x, y) and pisoLibre(x + da, y + db, 9)
		if p then u.casa, u.paseo = p, 0 return end
	end
end
local function corriente(u, quiere) return Config.nadar(u.raiz, suOrilla(u), u.modelo:GetAttribute("Escala") or 1, u.hum.WalkSpeed, quiere, os.clock() - empezo, u.nada ~= nil, P.rayoSuelo) end
local function alAgua()
	local ahora = os.clock()
	for _, u in table.clone(P.unidades) do
		if u.lab ~= "partida" or u.fija or u.muerta or not u.raiz.Parent or u.hum.Health <= 0 then continue end
		if not corriente(u, Vector3.zero) then
			if u.nada and ahora - u.nada > 1 then
				u.nada, u.nadando = nil, nil
				if not u.jugador then u.raiz:SetAttribute("Nada", nil) end
			end
			continue
		end
		local entra = not u.nada
		if entra then u.orilla = suOrilla(u) end
		u.nada = ahora
		if u.tipo == "bot" then u.progreso = ahora end -- que no se crea atorada
		if not entra then continue end
		P.Lab.soltarTodo(u)
		if u.jugador then
			if ahora - (u.avisoRio or -9) > 8 then P.Aviso:FireClient(u.jugador, "La corriente te lleva a la orilla más cercana", AVISOS.rio[3]) end
			u.avisoRio = ahora
		else
			u.raiz:SetAttribute("Nada", true)
			if u.tipo == "bicho" then mudar(u) end
			if u.tipo == "bot" then
				if u.blanco then u.ignora, u.ignoraHasta = u.blanco, ahora + 8 end
				u.punto, u.mejorD = if u.orilla == u.colonia then 4 else #u.ruta - 3, nil -- sigue su camino desde el lado en que va a salir
			end
		end
	end
end
-- a las personas las mueve su propio juego (Cliente.lua); a las demás, el servidor
local function arrastrar()
	game:GetService("RunService").Heartbeat:Connect(function(dt)
		if va == 0 then return end
		for _, u in P.unidades do
			if not u.nada or u.jugador or u.muerta or not u.raiz.Parent or u.raiz.Anchored or u.hum.Health <= 0 then continue end
			local d = plano(u.hum.WalkToPoint - u.raiz.Position)
			local quiere = if d.Magnitude > 1 then d.Unit else Vector3.zero
			local vel = corriente(u, quiere)
			-- se parte de la que ya llevaba, no de la que mide la física: la gravedad de cada cuadro la hundía
			u.nadando = vel and (u.nadando or u.raiz.AssemblyLinearVelocity):Lerp(vel, 1 - math.exp(-6 * dt))
			if vel then Config.flotar(u.raiz, u.hum, u.nadando, quiere, dt)
			elseif u.hum:GetState() == Enum.HumanoidStateType.Physics then u.hum:ChangeState(Enum.HumanoidStateType.Freefall) end
		end
	end)
end
local function enPuente(u, v) return math.abs(math.abs(v) - RIO.puente.v) < RIO.puente.medio and math.abs(u * math.sign(v) - RIO.puente.u) < RIO.puente.largo end
-- true si para ir derecho de un punto al otro hay que meterse al agua
function Eventos.cruza(p, q)
	if not crecido() or p.Y < -14 or q.Y < -14 then return false end
	for n = 1, 5 do
		local u, v = aUV(p:Lerp(q, n / 6))
		if RIO.enAgua(u, v) and not enPuente(u, v) then return true end
	end
	return false
end
-- los bots que van por un puente no se arriman a la orilla
function Eventos.cuidar(p, meta)
	if not crecido() or p.Y < -14 then return meta end
	local u, v = aUV(p)
	if not enPuente(u, v) or not RIO.enAgua(u, v) then return meta end
	local a, b = aUV(meta)
	local centro = math.sign(v) * RIO.puente.v
	return deUV(a, math.clamp(b, centro - 1, centro + 1), meta.Y)
end

---------------------------------------------------------------- termitas: forrajean por oleadas. Las obreras van del termitero al hoyo, agarran comida y regresan cargándola;
-- las soldado se paran a los lados del camino y las supermajor un poco más afuera. Se acaba el tiempo y todas se meten
local marchan, cobrado = {}, setmetatable({}, { __mode = "k" })
local puestos, cuenta, ultimaTermita = {}, 0, 0 -- puestos: los que faltan de cubrir en esta oleada
local molestan = setmetatable({}, { __mode = "k" }) -- quién mordió a una, y cuándo: las que cuidan van por ella
local ida, vuelta -- los dos carriles, del termitero al hoyo
local COMIDA = { -- qué cargan: tamaño y color
	{ Vector3.new(2.6, 0.4, 2.4), Color3.fromRGB(106, 153, 56) }, { Vector3.new(1.6, 1.5, 1.6), Color3.fromRGB(150, 84, 42) },
	{ Vector3.new(1.4, 1.2, 2), Color3.fromRGB(226, 164, 52) }, { Vector3.new(0.6, 0.6, 5), Color3.fromRGB(176, 146, 66) }, { Vector3.new(2.4, 0.4, 2.6), Color3.fromRGB(176, 172, 64) },
}
local function trabajando() return va > 0 and os.clock() - empezo < D.dura end
local function quedan()
	local n, obreras = 0, 0
	for u in marchan do
		if u.muerta or not u.raiz.Parent then marchan[u] = nil else
			n += 1
			if not u.puesto then obreras += 1 end
		end
	end
	return n > 0 and n, obreras
end
-- el camino del mapa, corrido hacia un lado. En las dos bocas se juntan un poco
local function carril(lado)
	local r = {}
	for i, p in Config.MARCHA do
		local a, b = aUV(Mundo.piso(1, p[1], p[2], p[3] or 0))
		r[i] = deUV(a + lado * (if i <= 1 or i >= #Config.MARCHA - 1 then 0.6 else 1), b, Mundo.piso(1, p[1], p[2], p[3] or 0).Y)
	end
	return r
end
-- por dónde va el centro del camino a esa altura del mapa
local function centro(v)
	for i = 2, #Config.MARCHA do
		local p, q = Config.MARCHA[i - 1], Config.MARCHA[i]
		local a, b = aUV(Mundo.piso(1, p[1], p[2], 0))
		local c, d = aUV(Mundo.piso(1, q[1], q[2], 0))
		if v <= b and v >= d then return a + (c - a) * (b - v) / math.max(b - d, 0.01) end
	end
	return 0
end
local function crearTermita(clase, pos)
	local b = Config.BICHOS[clase]
	local u = P.crearNPC("Bicho", "bicho", 1, b.escala, b.color, pos + Vector3.new(0, 1.5 * b.escala + 0.5, 0), { tipo = "bicho", colonia = 0, nombre = b.nombre, valor = b.valor, clase = clase, molde = b.molde, tinte = b.tinte })
	u.raiz:SetNetworkOwner(nil)
	u.modelo:SetAttribute("Llano", true) -- su camino es parejo: la pantalla no mide el piso bajo cada una
	for _, p in u.modelo:GetChildren() do -- son muchas: patas y antenas sin sombra
		if p:IsA("BasePart") and (p.Name == "Cuenta" or p.Name == "Femur" or p.Name == "Tibia" or p.Name == "Tarso" or p.Name == "Diente" or p.Name == "Ojo") then p.CastShadow = false end
	end
	u.paso, u.desde, u.casa, u.dano = 2, os.clock(), pos, b.dano
	u.f.velocidad = b.velocidad
	u.hum.WalkSpeed, u.hum.MaxHealth, u.hum.Health = b.velocidad, b.vida, b.vida
	marchan[u] = true
	u.hum.Died:Connect(function()
		P.alMorir(u)
		task.wait(Config.CUERPO)
		u.modelo:Destroy()
	end)
	return u
end
local function cargar(u)
	local c, s = COMIDA[rng:NextInteger(1, #COMIDA)], Config.BICHOS[u.clase].escala
	local p = Instance.new("Part")
	p.Name, p.Size, p.Color, p.Material = "Comida", c[1], c[2], Enum.Material.SmoothPlastic
	p.CanCollide, p.CanQuery, p.CanTouch, p.Massless, p.CastShadow = false, false, false, true, false
	p.CFrame = u.raiz.CFrame * CFrame.new(0, -0.3 * s, -2.75 * s) * CFrame.Angles(0, if c[1].Z > 4 then math.pi / 2 else rng:NextNumber(-0.4, 0.4), 0)
	local w = Instance.new("WeldConstraint")
	w.Part0, w.Part1, w.Parent = u.raiz, p, p
	p.Parent = u.modelo
	u.carga = p
end
local function empezarOleada()
	table.clear(puestos)
	for _, d in { { "termitaMarchaMayor", D.mayores }, { "termitaMarchaSoldado", D.soldados } } do
		for _, l in d[2] do if type(l) == "table" then table.insert(puestos, { clase = d[1], u = l[1], v = l[2], alerta = d[2].alerta, seAleja = d[2].seAleja }) end end
	end
end
local function soltarTermitas()
	if not ida then ida, vuelta = carril(-D.carril), carril(D.carril) end
	for _ = 1, 3 do -- se llama una vez por segundo
		if os.clock() - ultimaTermita < D.cadaUna then return end
		local _, obreras = quedan()
		cuenta += 1
		-- por turnos: una a cuidar mientras falten puestos, una obrera del termitero y otra que ya viene del hoyo con comida, para que el camino
		-- se llene parejo de ida y de vuelta. Las que cuidan no regresan en esa oleada si las matan
		if #puestos > 0 and (cuenta % 2 == 1 or obreras >= D.obreras) then
			local l = table.remove(puestos, 1)
			local u = crearTermita(l.clase, ida[1])
			-- camina por el carril y se abre a su lugar cuando le toca
			u.marcha = {}
			for i, p in ida do if select(2, aUV(p)) > l.v + 2 or i <= 2 then table.insert(u.marcha, p) end end
			u.puesto, u.fuera, l.regreso = l, deUV(centro(l.v) + l.u, l.v), table.clone(u.marcha)
			table.insert(u.marcha, u.fuera)
		elseif obreras < D.obreras then
			local viene = cuenta % 4 == 0
			local u = crearTermita("termitaMarcha", if viene then vuelta[#vuelta] else ida[1])
			u.marcha = if viene then vuelta else ida
			if viene then
				cargar(u)
				u.paso = #vuelta - 1
			end
		else return end
		ultimaTermita = math.max(ultimaTermita + D.cadaUna, os.clock() - 1.2)
	end
end
local function quitar(u)
	u.muerta, marchan[u] = true, nil
	P.unidades[u.modelo] = nil
	P.Lab.soltarTodo(u)
	u.modelo:Destroy()
end
-- a qué distancia está, sin contar la altura de un salto: brincando no te las quitas de encima
local function llano(d) return if math.abs(d.Y) < 14 then plano(d).Magnitude else d.Magnitude end
-- a quién muerde: las obreras, solo a quien las mordió; las que cuidan, a quien se acerque a su lugar o haya mordido a una
local function estorba(u, p, ahora)
	local l, blanco, menor = u.puesto, nil, nil
	if ahora < (u.calma or 0) then return nil end
	local tras = {} -- cuántas de las otras que cuidan traen ya a cada quien
	if l then for x in marchan do if x ~= u and x.puesto and x.tras and not x.muerta then tras[x.tras] = (tras[x.tras] or 0) + 1 end end end
	for _, otra in P.unidades do
		if not otra.forma or otra.lab ~= u.lab or otra.muerta or otra.escondida or not otra.raiz.Parent or otra.hum.Health <= 0 then continue end
		local provoca = ahora - (u.golpes[otra] or -9) < 3
		if provoca then molestan[otra] = ahora end
		if not l and not provoca then continue end
		if (tras[otra] or 0) >= D.juntas and not provoca then continue end
		local d = otra.raiz.Position - p
		local m = llano(d) - P.radio(otra)
		local ve = if l then l.alerta * (if ahora - (molestan[otra] or -9) < 4 then 1.7 else 1) else 12
		if m < ve and (not menor or m < menor) and plano(otra.raiz.Position - (if l and u.paso > #u.marcha then u.fuera else u.ancla or p)).Magnitude < (if l then l.seAleja else 15) and P.despejado(p, d) then blanco, menor = otra, m end
	end
	return blanco, menor
end
function Eventos.marchar(u)
	local ahora, p, b = os.clock(), u.raiz.Position, Config.BICHOS[u.clase]
	local blanco, menor = estorba(u, p, ahora)
	u.tras = blanco
	if blanco then
		if not u.pelea then u.pelea, u.ancla = ahora, p end
		if ahora - u.pelea > (if u.puesto then 8 else 5) then u.pelea, u.calma = nil, ahora + 2.5 end -- no la alcanzó o se tardó: vuelve a lo suyo
		local d, alcance = plano(blanco.raiz.Position - p), b.alcance or 6
		if menor < alcance then
			u.pelea = ahora -- mientras la alcance no se cansa
			if d.Magnitude > 0.1 then u.raiz.CFrame = CFrame.lookAt(p, p + d) end
			u.hum:MoveTo(p)
			P.morder(u, blanco, b.espera or 1, alcance)
		else u.hum:MoveTo(blanco.raiz.Position + plano(blanco.raiz.AssemblyLinearVelocity) * math.min(d.Magnitude / 50, 0.5)) end -- le corta el paso
		u.desde = ahora
		return
	end
	u.pelea, u.ancla = nil, nil
	local l = u.puesto
	if not l and ahora > (u.roza or 0) then -- la obrera, a quien le pasa pegado: una y sigue su camino
		for _, otra in P.unidades do
			if not otra.forma or otra.lab ~= u.lab or otra.muerta or otra.escondida or not otra.raiz.Parent or otra.hum.Health <= 0 then continue end
			local d = otra.raiz.Position - p
			if llano(d) - P.radio(otra) < D.roza and P.despejado(p, d) then
				u.roza = ahora + D.otra
				P.morder(u, otra, 1, b.alcance or 6)
				break
			end
		end
	end
	if l and not trabajando() and not u.regresa then -- se acabó: se mete por donde salió
		u.regresa, u.marcha, u.paso, u.desde = true, l.regreso, #l.regreso, ahora
	end
	if l and not u.regresa and u.paso > #u.marcha then -- en su lugar, viendo hacia afuera
		u.desde = ahora
		if plano(u.fuera - p).Magnitude > 5 then u.hum:MoveTo(u.fuera) return end
		if ahora > (u.voltea or 0) then
			u.voltea = ahora + rng:NextNumber(2.5, 5)
			u.hum:MoveTo(p + CFrame.Angles(0, rng:NextNumber(-0.6, 0.6), 0) * deUV(math.sign(l.u), 0) * 0.4)
		end
		return
	end
	local meta = u.marcha[u.paso]
	if plano(meta - p).Magnitude < 4 then
		u.desde = ahora
		if u.regresa or u.carga then u.paso -= 1 else u.paso += 1 end
		if u.paso < 1 then
			if u.regresa or not trabajando() then quitar(u) return end
			u.carga:Destroy() -- la dejó en el termitero: va por más
			u.carga, u.marcha, u.paso = nil, ida, 2
		elseif u.paso > #u.marcha then
			if l then return end
			if not trabajando() then quitar(u) return end -- se queda en el hoyo
			cargar(u)
			u.marcha, u.paso = vuelta, #vuelta - 1
		end
		meta = u.marcha[u.paso]
	end
	if ahora - u.desde > 20 then quitar(u) return end -- se atoró: otra sale en su lugar
	-- las que van buscan: caminan de un lado a otro de su carril
	if not l and not u.carga and u.paso > 2 and u.paso < #ida - 2 then
		u.fase = u.fase or rng:NextNumber(0, 6)
		meta += deUV(math.sin(ahora * 1.3 + u.fase) * 0.45 - 0.15, 0)
	end
	u.hum:MoveTo(meta)
end
-- son muchas: a partir de cierto ADN por persona cada una da una pizca, para que no sean una mina
function Eventos.cobrar(jugador, valor)
	local lleva = cobrado[jugador] or 0
	local rinde = valor * Config.adnRinde(jugador:GetAttribute("Forma") or 1) -- el tope cuenta lo que de verdad le llega
	local da = if lleva + rinde <= E.termitas.junta then valor else E.termitas.luego
	cobrado[jugador] = lleva + rinde
	return da
end

---------------------------------------------------------------- migajas: lugares al azar, a la misma distancia del nido de cada colonia
local carpeta = Instance.new("Folder")
carpeta.Name = "Migajas"
carpeta.Parent = workspace
local migajas = {}
local sombras = Instance.new("Folder")
sombras.Name = "SombrasMigajas"
sombras.Parent = workspace
local elegidos -- los lugares, desde que se ve la sombra hasta que caen
local FRENTE = 20.5
-- tres por lado: una cerca, una a medio camino y una casi al centro. A cada una le toca su par del otro lado, a los mismos pasos de su nido pero en otro rumbo
function Eventos.lugares()
	local lista = {}
	local function sirve(u, v)
		if math.abs(v) > 16.5 or math.abs(u) < 1.5 then return nil end
		for _, q in lista do if (q.u - u) ^ 2 + (q.v - v) ^ 2 < 30 then return nil end end
		return pisoLibre(u, v, 2)
	end
	local function lejos(u, v, c) return math.sqrt((u - (if c == 1 then -FRENTE else FRENTE)) ^ 2 + v * v) end
	for n = 1, D.porLado do
		local desde = 8 + (n - 1) * 3.6
		for _ = 1, 400 do
			local r, a = rng:NextNumber(desde, desde + 3.6), rng:NextNumber(-1.35, 1.35)
			local u, v = -FRENTE + math.cos(a) * r, math.sin(a) * r
			local p = u < 0 and sirve(u, v)
			if not p then continue end
			local suya
			for _ = 1, 60 do
				local g, k = rng:NextNumber(-1.35, 1.35), r + rng:NextNumber(-0.5, 0.5)
				local u2, v2 = FRENTE - math.cos(g) * k, math.sin(g) * k
				-- parejas también para quien las quiera robar, pero ni reflejadas ni giradas
				if u2 > 0 and math.abs(lejos(u2, v2, 1) - lejos(u, v, 2)) < 3.5 and math.min((u2 + u) ^ 2 + (v2 - v) ^ 2, (u2 + u) ^ 2 + (v2 + v) ^ 2) > 5 and (u2 - u) ^ 2 + (v2 - v) ^ 2 > 30 then
					local q = sirve(u2, v2)
					if q then suya = { u = u2, v = v2, pos = q } break end
				end
			end
			if suya then
				table.insert(lista, { u = u, v = v, pos = p })
				table.insert(lista, suya)
				break
			end
		end
	end
	return lista
end
-- unos segundos antes se marca en el piso dónde va a caer cada una. EventoCliente la hace crecer
local function marcarMigajas(falta)
	elegidos = Eventos.lugares()
	for _, l in elegidos do
		local x = Instance.new("Part")
		x.Name, x.Anchored, x.CanCollide, x.CanQuery, x.CanTouch, x.CastShadow, x.Material = "Sombra", true, false, false, false, false, Enum.Material.SmoothPlastic
		x.Size, x.CFrame, x.Color, x.Transparency = Vector3.new(7, 0.1, 7), CFrame.new(l.pos + Vector3.new(0, 0.12, 0)), Color3.fromRGB(38, 22, 22), 1
		x:SetAttribute("Cae", workspace:GetServerTimeNow() + falta + D.cae)
		x.Parent = sombras
	end
end
-- Miga desgarrada al frente y costra en un solo borde. La primera pieza centra la luz.
local PAN_PICNIC = {
	{ Vector3.new(3.15, 3.66, 3.34), CFrame.new(0, 1.83, 0), Color3.fromRGB(245, 211, 148) },
	{ Vector3.new(1.24, 2.78, 3.24), CFrame.new(-1.98, 2.05, 0), Color3.fromRGB(245, 211, 148) },
	{ Vector3.new(1.21, 2.04, 3.18), CFrame.new(1.96, 2.38, 0), Color3.fromRGB(245, 211, 148) },
	{ Vector3.new(0.92, 1.1, 2.72), CFrame.new(2.65, 2.68, 0.02), Color3.fromRGB(245, 211, 148) },
	{ Vector3.new(0.9, 0.92, 2.84), CFrame.new(1.65, 1.2, 0.04), Color3.fromRGB(245, 211, 148) },
	{ Vector3.new(0.74, 1.65, 2.96), CFrame.new(-2.66, 2.12, 0), Color3.fromRGB(245, 211, 148) },
	{ Vector3.new(3.34, 0.57, 3.46), CFrame.new(-0.03, 3.74, 0), Color3.fromRGB(224, 145, 60) },
	{ Vector3.new(3.27, 0.43, 3.5), CFrame.new(-0.03, 4.09, 0), Color3.fromRGB(176, 85, 30) },
	{ Vector3.new(1.92, 0.64, 3.38), CFrame.new(-2.19, 3.57, 0) * CFrame.Angles(0, 0, 0.39), Color3.fromRGB(224, 145, 60) },
	{ Vector3.new(1.96, 0.45, 3.41), CFrame.new(-2.34, 3.96, 0) * CFrame.Angles(0, 0, 0.39), Color3.fromRGB(176, 85, 30) },
	{ Vector3.new(1.33, 0.6, 3.24), CFrame.new(2.07, 3.6, 0) * CFrame.Angles(0, 0, -0.25), Color3.fromRGB(224, 145, 60) },
	{ Vector3.new(1.42, 0.43, 3.27), CFrame.new(2.16, 4, 0) * CFrame.Angles(0, 0, -0.25), Color3.fromRGB(176, 85, 30) },
	{ Vector3.new(0.59, 0.47, 3.37), CFrame.new(-0.78, 2.61, 0) * CFrame.Angles(0, 0, 0.14), Color3.fromRGB(204, 152, 89) },
	{ Vector3.new(0.38, 0.31, 3.38), CFrame.new(0.83, 1.46, 0) * CFrame.Angles(0, 0, -0.2), Color3.fromRGB(204, 152, 89) },
	{ Vector3.new(0.29, 0.26, 3.38), CFrame.new(-0.31, 0.69, 0) * CFrame.Angles(0, 0, 0.1), Color3.fromRGB(204, 152, 89) },
	{ Vector3.new(0.36, 0.44, 3.21), CFrame.new(1.87, 2.73, 0) * CFrame.Angles(0, 0, -0.16), Color3.fromRGB(204, 152, 89) },
	{ Vector3.new(0.26, 0.26, 3.27), CFrame.new(-1.98, 1.65, 0), Color3.fromRGB(204, 152, 89) },
}
local function soltarMigajas()
	carpeta:ClearAllChildren()
	table.clear(migajas)
	local lista = elegidos or Eventos.lugares()
	elegidos = nil
	for _, l in lista do
		local base = CFrame.new(l.pos) * CFrame.Angles(0, rng:NextNumber(0, 6), 0)
		local m = Instance.new("Model")
		m.Name = "Migaja"
		for n, q in PAN_PICNIC do
			local x = Instance.new("Part")
			x.Name, x.Anchored, x.CanCollide, x.CanQuery, x.CanTouch, x.Material = "Pan", true, false, false, false, Enum.Material.SmoothPlastic
			x.Size, x.CFrame, x.Color = q[1], base * q[2], q[3]
			x.Parent = m
			if n == 1 then m.PrimaryPart = x end
		end
		m.Parent = carpeta
		table.insert(migajas, { modelo = m, pos = l.pos })
	end
end
local function recoger()
	local pasa = os.clock() - empezo
	if pasa < D.cae then return end
	if not elegidos and #sombras:GetChildren() > 0 then sombras:ClearAllChildren() end
	if #migajas == 0 then return end
	if pasa > D.dura then
		table.clear(migajas)
		carpeta:ClearAllChildren()
	end
end
-- la migaja que "u" alcanza con su mordida, o nil. Las personas además tienen que verla de frente
local GORDA = 3.3 -- medio ancho de una migaja
function Eventos.migajaCerca(u)
	if #migajas == 0 or u.lab ~= "partida" or os.clock() - empezo < D.cae then return nil end
	local mejor, menor
	for _, g in migajas do
		local d = g.pos - u.raiz.Position
		local m = plano(d).Magnitude - GORDA
		if m < u.f.alcance + (if u.jugador then Config.MARGEN_MORDIDA else 0) and math.abs(d.Y) < 9 and (not menor or m < menor) and (not u.jugador or Config.deFrente(u.raiz, d, u.f.escala, GORDA, false)) then mejor, menor = g, m end
	end
	return mejor
end
-- se come de una mordida. Regresa true si había
function Eventos.morderMigaja(u)
	local g = Eventos.migajaCerca(u)
	if not g then return false end
	table.remove(migajas, table.find(migajas, g))
	g.modelo:Destroy()
	P.Rompio:FireAllClients(g.pos + Vector3.new(0, 2.5, 0), Color3.fromRGB(240, 208, 142))
	if u.jugador then P.darADN(u.jugador, D.valor, "migaja") else u.adn = (u.adn or 0) + D.valor * Config.adnRinde(u.forma) end
	return true
end
-- la que le quede cerca a un bot. Les da unos segundos de ventaja a las personas
function Eventos.migajaPara(u)
	if #migajas == 0 or os.clock() - empezo < D.bots then return nil end
	local mejor, menor
	for _, g in migajas do
		local d = g.pos + Vector3.new(0, 3, 0) - u.raiz.Position
		if g ~= u.sinMigaja and d.Magnitude < Config.BOT.presa and math.abs(d.Y) < 12 and (not menor or d.Magnitude < menor) and P.despejado(u.raiz.Position, d) then mejor, menor = g, d.Magnitude end
	end
	if mejor ~= u.migaja then u.migaja, u.migajaDesde = mejor, os.clock() end
	if mejor and os.clock() - u.migajaDesde > 7 then u.sinMigaja = mejor return nil end
	return mejor and mejor.pos
end

---------------------------------------------------------------- arena: lo que se ve lo hace EventoCliente. Aquí, que los bots tampoco vean y que el viento frene
local function tormentaEn(u) return if QUE ~= "arena" or va == 0 or u.raiz.Position.Y < -8 then 0 else Config.tormenta(os.clock() - empezo) end -- en nidos y cuevas no entra
function Eventos.vista(u) return 1 - (1 - E.arena.bots) * tormentaEn(u) end
-- a personas y bots, poco a poco conforme llega y se va
local function soplar()
	for _, u in P.unidades do
		if not u.forma or u.reina or u.lab ~= "partida" or not u.raiz.Parent then continue end
		local k = math.round(D.freno * tormentaEn(u) * 50) / 50
		if k ~= (u.viento or 0) then
			u.viento = k
			P.Lab.paso(u)
		end
	end
end

---------------------------------------------------------------- lo que llama el servidor
function Eventos.iniciar(p)
	P = p
	if QUE == "rio" then arrastrar() end -- desde aquí y no al cargar: así se detiene al cambiar de mapa
end
-- lo que pesa un camino para los bots: con el evento encima, "enEvento"
function Eventos.peso(paso) return if encima and paso.enEvento then paso.enEvento else paso.peso end
function Eventos.limpiar()
	va, avisado, cuenta, encima = 0, 0, 0, false
	table.clear(marchan)
	table.clear(puestos)
	table.clear(molestan)
	table.clear(cobrado)
	table.clear(migajas)
	carpeta:ClearAllChildren()
	sombras:ClearAllChildren()
	elegidos = nil
	RS:SetAttribute("EventoEn", nil)
	RS:SetAttribute("EventoDesde", nil)
end
-- una vez por segundo, con los segundos que lleva la partida
function Eventos.segundo(pasado)
	if not D then return end
	local n = if pasado < E.inicio then 0 else math.min((pasado - E.inicio) // E.cada + 1, D.veces)
	local falta = if n < D.veces then E.inicio + n * E.cada - pasado else nil
	if falta and falta > E.aviso then falta = nil end
	RS:SetAttribute("EventoEn", falta)
	if falta and avisado <= n then
		avisado, encima = n + 1, true
		P.Aviso:FireAllClients(AVISOS[QUE][1], AVISOS[QUE][3])
		P.rerutar()
	end
	if QUE == "migajas" and falta and falta <= D.sombra and not elegidos then marcarMigajas(falta) end
	if n > va then
		va, avisado, empezo, encima = n, math.max(avisado, n), os.clock(), true
		RS:SetAttribute("EventoDesde", workspace:GetServerTimeNow())
		P.Aviso:FireAllClients(AVISOS[QUE][2], AVISOS[QUE][3])
		if QUE == "migajas" then soltarMigajas() elseif QUE == "termitas" then empezarOleada() end
	end
	if QUE == "termitas" and va > 0 then
		if trabajando() then soltarTermitas()
		elseif encima and avisado == va and not quedan() then -- se fue la última: los bots regresan a sus caminos
			encima = false
			P.rerutar()
		end
	end
end
-- cinco veces por segundo
function Eventos.pensar()
	if va == 0 then return end
	if QUE == "rio" then alAgua() elseif QUE == "migajas" then recoger() elseif QUE == "arena" then soplar() end
end
return Eventos
