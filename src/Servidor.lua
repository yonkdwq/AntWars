-- El servidor decide todo: daño, ADN, comida, bots, reinas y victoria.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS.Config)
local Cuerpos = require(script.Parent.Cuerpos)
local Mundo = require(script.Parent.Mundo)
local Tierra = require(script.Parent.Tierra)
local Lab = require(script.Parent.Laboratorio) -- especies y habilidades, de la partida y de la zona de pruebas
local Sacrificio = require(script.Parent.Sacrificio)
local Eventos = require(script.Parent.EventosMapa) -- el evento a media partida de cada mapa
local Equipos = require(RS:WaitForChild("Equipos")) -- cuánta gente hay en cada equipo y a cuál entra cada quien
local Grupos = require(script.Parent.Grupos) -- grupos de amigos: entran juntas al mismo equipo
local Progreso = require(script.Parent.Progreso) -- guarda lo de cada persona y mide; no cambia la partida

Players.CharacterAutoLoads = false

local remotos = Instance.new("Folder")
remotos.Name = "Remotos"
local function remoto(nombre)
	local r = Instance.new("RemoteEvent")
	r.Name = nombre
	r.Parent = remotos
	return r
end
local Morder, Evolucionar, Aviso, Golpe = remoto("Morder"), remoto("Evolucionar"), remoto("Aviso"), remoto("Golpe")
local Cavar, Poner = remoto("Cavar"), remoto("Poner")
local avisoRompio = remoto("Rompio")
local Kill = remoto("Kill") -- a quien mató: el id de la especie que cayó. Con true, a quien ayudó y no remató
-- solo a quien ya entró: en la pantalla de inicio nadie lo escucha y se llenaba la fila
local Rompio = { FireAllClients = function(_, pos, color)
	for _, j in Players:GetPlayers() do if j:GetAttribute("Colonia") then avisoRompio:FireClient(j, pos, color) end end
end }
local Elegir, Murio, Renacer = remoto("Elegir"), remoto("Murio"), remoto("Renacer")
local remotoGrupo = remoto("Grupo")
local Aguijon = remoto("Aguijon")
remoto("CambiarMapa") -- lo atiende CambioMapa.lua
remoto("VotarMapa")
Mundo.construir()
remotos.Parent = RS

local vivos = Instance.new("Folder")
vivos.Name = "Vivos"
vivos.Parent = workspace
local comidas = Instance.new("Folder")
comidas.Name = "Comidas"
comidas.Parent = workspace

local base = Cuerpos.base("StarterCharacter")
Cuerpos.vestir(base, "hormiga", 1, 1, Color3.fromRGB(120, 60, 40))
base.Parent = game.StarterPlayer

local rng = Random.new()
local rayoSuelo = RaycastParams.new()
rayoSuelo.FilterType = Enum.RaycastFilterType.Include
rayoSuelo.FilterDescendantsInstances = { workspace.Mundo, workspace.Terrain }
local unidades = {} -- [modelo] = unidad
local reinas = {}
local bajas = { 0, 0 } -- por colonia: desempatan si se acaba el tiempo
local jugando = false
local esperando = false -- corre el menú de antes de la partida: quien ya entró está quieto en su nido (Config.MENU)
local ronda = 0
local aranaViva = false -- mientras viva, los túneles no se pueden abrir

---------------------------------------------------------------- utilidades
-- colonia por la que pelea, o nil si no ha elegido o está en la zona de pruebas
local function coloniaDe(j) return if j:GetAttribute("Pruebas") then nil else j:GetAttribute("Colonia") end
-- "Título\ndetalle" sale en grande en medio de la pantalla (Cliente); lo demás, en un renglón
local function avisarTodos(texto, color) Aviso:FireAllClients(texto, color) end

local function enNido(pos, colonia)
	local signo = if colonia == 1 then 1 else -1
	local m = Config.CORRIMIENTO
	return pos.Y < -18 and pos.X * signo < m.X - 70 and pos.Z * signo < m.Z - 70
end
local function puntoSuperficie()
	while true do
		local p = Vector3.new(rng:NextNumber(-180, 180), 0, rng:NextNumber(-180, 180))
		local libre = true
		for c = 1, 2 do
			if (p - Config.punto(c, Config.BOCA.i, Config.BOCA.k, 0)).Magnitude < 60 then libre = false end
		end
		if libre then return p end
	end
end

local function suelo(p)
	local t = workspace:Raycast(p + Vector3.new(0, 60, 0), Vector3.new(0, -100, 0), rayoSuelo)
	return if t then t.Position else p
end

local function darADN(jugador, cantidad, motivo, pos) -- pos: dónde sale el "+ADN"
	if not jugador.Parent then return end -- se salió con un golpe en camino: ese golpe cuenta, pero ya no cobra
	cantidad *= Config.adnRinde(jugador:GetAttribute("Forma") or 1)
	local lleno = jugador:GetAttribute("ADN") >= Config.ADN_TOPE
	-- redondeado: sumando 0.08 y 0.1 quedaban 1.9999. A cuatro decimales, que es lo que ocupa una mordida de Soldado (0.0575)
	jugador:SetAttribute("ADN", math.min(Config.ADN_TOPE, math.round((jugador:GetAttribute("ADN") + cantidad) * 10000) / 10000))
	-- la tabla de jugadores enseña lo juntado en la partida, solo en enteros
	local junto = math.round(((jugador:GetAttribute("Juntado") or 0) + cantidad) * 10000) / 10000
	jugador:SetAttribute("Juntado", junto)
	jugador.leaderstats.ADN.Value = math.floor(junto)
	if motivo then Aviso:FireClient(jugador, (if cantidad % 1 == 0 then "+" .. cantidad .. " ADN  " else "+ADN  ") .. motivo, Color3.fromRGB(150, 255, 140), if lleno then nil else cantidad, pos) end
end

local function registrar(modelo, datos)
	datos.modelo = modelo
	datos.hum = modelo.Humanoid
	datos.raiz = modelo.HumanoidRootPart
	datos.golpes = {}
	datos.proxima = 0
	if not datos.lab and not datos.prueba then Lab.alistar(datos) end
	unidades[modelo] = datos
	modelo:SetAttribute("Colonia", datos.colonia)
	modelo:SetAttribute("Tipo", datos.tipo)
	Cuerpos.agrupar(modelo, datos.colonia, datos.forma)
	modelo.Destroying:Connect(function() unidades[modelo] = nil end)
	return datos
end

---------------------------------------------------------------- premios del final
local meritos = {} -- [UserId, o la bot] = lo que lleva en la partida
local function merito(u, que, cuanto)
	u = u.amo or u
	if u.prueba or not (u.jugador or u.tipo == "bot") then return end
	local id = if u.jugador then u.jugador.UserId else u
	local m = meritos[id]
	if not m then
		m = { dano = 0, bajas = 0, defensa = 0, bot = u.jugador == nil, persona = u.jugador and u.jugador.UserId }
		meritos[id] = m
	end
	m.nombre, m.especie, m.colonia = if u.jugador then u.jugador.DisplayName else "Bot", u.especie.id, u.colonia
	m[que] += cuanto
end
local function premios()
	local r = {}
	for que, m in Config.repartirPremios(meritos) do
		r[que] = { nombre = m.nombre, especie = m.especie, colonia = m.colonia, persona = m.persona, cuanto = math.max(1, math.round(m[que])) }
	end
	return game:GetService("HttpService"):JSONEncode(r)
end

---------------------------------------------------------------- daño
local terminar

-- el cuerpo cae donde murió: ni sale volando ni estorba el paso
local function tumbar(u)
	if u.reina or u.tipo == "reina" or not u.raiz.Parent then return end
	local s = u.modelo:GetAttribute("Escala") or 1
	local t = workspace:Raycast(u.raiz.Position, Vector3.new(0, -40, 0), rayoSuelo)
	u.raiz.Anchored = true
	Cuerpos.soltar(u.modelo)
	if t then
		local baja = u.raiz.Position.Y - t.Position.Y - s
		game:GetService("TweenService"):Create(u.raiz, TweenInfo.new(math.clamp(baja / 40, 0.15, 0.6), Enum.EasingStyle.Quad, Enum.EasingDirection.In), { CFrame = u.raiz.CFrame - Vector3.new(0, baja, 0) }):Play()
	end
end

local function alMorir(u)
	if u.muerta then return end
	u.muerta = true
	unidades[u.modelo] = nil
	tumbar(u)
	Lab.alMorir(u) -- LAB
	if u.forma and not u.prueba and u.tipo ~= "maniqui" and u.ultimo and bajas[u.ultimo.colonia] then bajas[u.ultimo.colonia] += 1 end
	local asesino = u.ultimo and u.ultimo.jugador
	local valor = if u.cria then 0 elseif u.marcha and asesino then Eventos.cobrar(asesino, u.valor) elseif u.valor then u.valor elseif u.forma then Config.ADN_MATAR[u.forma] else Config.ADN_REINA
	if u.ultimo and (u.tipo == "bot" or u.tipo == "jugador") and not u.prueba and u.ultimo.colonia ~= u.colonia then merito(u.ultimo, "bajas", 1) end
	local reina = reinas[3 - u.colonia]
	if asesino and u.forma and reina and (reina.raiz.Position - u.raiz.Position).Magnitude < 60 then valor += Config.ADN_DEFENSA end
	if asesino and asesino.Parent and (u.tipo == "bot" or u.tipo == "jugador") and not u.prueba then
		asesino.leaderstats.Bajas.Value += 1
		if u.ultimo.colonia ~= u.colonia then
			Progreso.baja(asesino, u.ultimo.especie.id)
			Kill:FireClient(asesino, u.especie.id)
		end
	end
	local ayuda = math.min(Config.ADN_ASISTENCIA, u.valor or math.huge) -- ayudar con un pulgón no puede dar más que comérselo
	local pagadas = {} -- quien murió y volvió a morderla sale dos veces en la lista: se cobra y se avisa una vez
	for quien, cuando in if u.cria then {} else u.golpes do -- las hermanitas y el pulgón no dan ADN
		if quien.jugador and quien.jugador.Parent and os.clock() - cuando < 15 then
			if pagadas[quien.jugador] then continue end
			pagadas[quien.jugador] = true
			if u.tipo == "bicho" and not quien.prueba then Progreso.paso(quien.jugador, Progreso.PASOS.come) end
			if quien.jugador == asesino then
				darADN(asesino, valor, u.nombre, u.raiz.Position)
			else
				darADN(quien.jugador, ayuda, "asistencia", u.raiz.Position)
				if (u.tipo == "bot" or u.tipo == "jugador") and not u.prueba and quien.colonia ~= u.colonia then
					Kill:FireClient(quien.jugador, u.especie.id, true)
				end
			end
		elseif quien.tipo == "bot" and not quien.muerta and os.clock() - cuando < 15 then -- las bots también juntan, para crecer
			quien.adn = (quien.adn or 0) + (if quien == u.ultimo then valor else ayuda) * Config.adnRinde(quien.forma)
		end
	end
	if u.tipo == "jugador" and u.ultimo and not u.prueba then
		avisarTodos(("%s cayó ante %s"):format(u.nombre, u.ultimo.nombre), Color3.fromRGB(255, 210, 120))
	end
	if u.clase == "arana" then
		aranaViva = false
		Tierra.limpiarTelarana()
		avisarTodos("¡Cayó la araña!\nYa se puede cavar de la cueva a la despensa enemiga", Color3.fromRGB(255, 215, 120))
	end
	if u.tipo == "reina" then terminar(3 - u.colonia, "¡La reina enemiga murió!", u.colonia) end
end

-- todo golpe pasa por Laboratorio, que sabe de escudos, armaduras y especies; lo de la partida se agrega aquí
local function danar(atacante, victima, cantidad, aguijon, deLado)
	if victima.lab ~= atacante.lab then return end -- la zona de pruebas y la partida no se tocan, aunque alguien haga trampa para llegar de una a la otra
	if aguijon and Lab.alPicar(atacante, victima) then return end
	Lab.danar(atacante, victima, cantidad, if aguijon then "AGUIJÓN" else nil, { mordida = not aguijon, deLado = deLado })
	if aguijon and atacante.forma >= 4 then Lab.paralizar(victima, Config.AGUIJON.paraliza) end
end
-- antes de que entre: cuánto cambia el daño por ser de la partida
local function ajustarDano(atacante, victima, cantidad, opc)
	if victima.tipo == "reina" and (RS:GetAttribute("Tiempo") or Config.DURACION_PARTIDA) <= Config.REINA_FINAL.segundos then cantidad *= Config.REINA_FINAL.dano end
	if atacante.tipo ~= "bot" then return cantidad end
	if not opc.mordida and not atacante.fuerte then cantidad *= Config.BOT.habilidad end
	if victima.tipo == "reina" then
		-- solas la van desgastando; con una persona de su lado empujan de verdad
		local apoyo = false
		for _, j in Players:GetPlayers() do
			local otra = j.Character and unidades[j.Character]
			if otra and otra.colonia == atacante.colonia and not otra.muerta and (otra.raiz.Position - victima.raiz.Position).Magnitude < 60 then apoyo = true end
		end
		cantidad *= if apoyo or atacante.fuerte then Config.BOT.apoyo else Config.BOT.reina
	end
	return cantidad
end
-- después de que entró
local function alDanar(atacante, victima, cantidad, opc)
	victima.golpeada = os.clock()
	if cantidad > 0 and atacante.colonia ~= victima.colonia and (victima.tipo == "bot" or victima.tipo == "jugador" or victima.tipo == "reina") then
		merito(atacante, "dano", cantidad)
		local suya = reinas[atacante.colonia]
		if victima.forma and suya and (suya.raiz.Position - victima.raiz.Position).Magnitude < 60 then merito(atacante, "defensa", cantidad) end
	end
	if not opc.tic then
		atacante.vistaHasta, victima.vistaHasta = os.clock() + 2, os.clock() + 2 -- pelear te descubre en el pasto
		-- pelear siempre suma, aunque otro remate o te maten antes
		if atacante.jugador and not opc.sigue and victima.tipo ~= "bicho" and victima.tipo ~= "tapon" and not victima.cria and cantidad > 0 then darADN(atacante.jugador, Config.ADN_MORDIDA) end
		if atacante.tipo == "bot" and not victima.cria and cantidad > 0 then atacante.adn = (atacante.adn or 0) + Config.ADN_MORDIDA * Config.adnRinde(atacante.forma) end
	end
	if victima.tipo == "reina" and os.clock() - (victima.alerta or 0) > 12 then
		victima.alerta = os.clock()
		for _, j in Players:GetPlayers() do
			if coloniaDe(j) == victima.colonia then Aviso:FireClient(j, "¡ATACAN A TU REINA!", Color3.fromRGB(255, 80, 70)) end
		end
	end
end

local function radio(u) return 1.6 * (u.modelo:GetAttribute("Escala") or 1) end

-- true si no hay cubos en medio
local function despejado(desde, d)
	return workspace:Raycast(desde, d, rayoSuelo) == nil
end

-- de la parte más cercana de "a" a la parte más cercana de "b": origen y vector
local function separacion(a, b)
	local pb = Config.puntoCercano(b.raiz, b.tipo, b.modelo:GetAttribute("Escala") or 1, a.raiz.Position)
	local pa = Config.puntoCercano(a.raiz, a.tipo, a.modelo:GetAttribute("Escala") or 1, pb)
	return pa, pb - pa
end

local function senalMordida(u)
	u.modelo:SetAttribute("Mordida", (u.modelo:GetAttribute("Mordida") or 0) + 1)
end

-- muerde la tierra floja que tenga enfrente. Regresa true si había
local function morderTierra(u)
	local f = Config.FORMAS[u.forma]
	local g = Tierra.cerca(u.raiz, f.alcance + Config.MARGEN_MORDIDA, f.escala, u.jugador ~= nil)
	if not g then return false end
	local esTunel = g.nombre:match("^tunel") ~= nil
	local function avisar(colonia, texto, color, cada)
		g.avisos = g.avisos or {}
		if os.clock() - (g.avisos[texto] or -99) < cada then return end
		g.avisos[texto] = os.clock()
		for _, j in Players:GetPlayers() do
			if j:GetAttribute("Colonia") == colonia then Aviso:FireClient(j, texto, color) end
		end
	end
	if esTunel and aranaViva then
		if u.jugador then avisar(u.colonia, "La araña cuida esta tierra: mátala primero", Color3.fromRGB(255, 180, 120), 4) end
		return true
	end
	local rotos, abierto = Tierra.golpear(g, if esTunel then Config.TIERRA_FLOJA.tunel.cava[u.forma] else f.cava, u.raiz.Position)
	for n, r in rotos do
		if n > 6 then break end
		Rompio:FireAllClients(r[1], r[2])
	end
	if esTunel then
		if abierto then
			avisar(g.nido, "¡ABRIERON UN TÚNEL!\nEntran por tu despensa: defiende a tu reina", Color3.fromRGB(255, 80, 70), 0)
			avisar(3 - g.nido, "¡Túnel abierto!\nEntra por su despensa y ve por su reina", Color3.fromRGB(150, 255, 140), 0)
		elseif u.colonia ~= g.nido then
			-- Cliente pone ahí una marca para la colonia atacada
			RS:SetAttribute("CavanDonde" .. g.nido, u.raiz.Position)
			RS:SetAttribute("Cavan" .. g.nido, workspace:GetServerTimeNow())
			avisar(g.nido, "¡Cavan hacia tu despensa!\nVe a detenerlos antes de que abran el túnel", Color3.fromRGB(255, 150, 70), 25)
		end
	elseif abierto then
		avisar(g.nido, "¡Salida abierta!\nVe por la reina enemiga", Color3.new(1, 1, 1), 0)
	end
	return true
end

Morder.OnServerEvent:Connect(function(jugador)
	local u = jugador.Character and unidades[jugador.Character]
	if not u or u.muerta or not jugando or not Lab.puedeMorder(u) or Lab.A.morderCarga(u) then return end
	-- llegó tantito antes (la red no es pareja, o acaba de usar su habilidad): se guarda una y sale a tiempo. No muerde más rápido
	local falta = math.max(0, u.proxima - os.clock())
	if falta > 0 then
		if u.mordidaGuardada or falta > Config.MORDIDA_GUARDA then return end
		u.mordidaGuardada = true
		task.wait(falta)
		u.mordidaGuardada = nil
		if u.muerta or not jugando or not u.raiz.Parent or not Lab.puedeMorder(u) or u.cargaA or os.clock() < u.proxima then return end
	end
	local f = u.f -- los números de su especie
	u.proxima = os.clock() + f.espera * 0.9
	senalMordida(u)
	-- el daño entra cuando se cierran las pinzas; se descuenta lo que tardó en llegar el clic
	task.wait(math.clamp(Config.CIERRE - jugador:GetNetworkPing() - falta, 0, Config.CIERRE))
	if u.muerta or not jugando or u.hum.Health <= 0 or not u.raiz.Parent then return end
	local blancos = {}
	for _, otra in unidades do
		if otra.colonia ~= u.colonia and otra.lab == u.lab and not otra.muerta then
			local desde, d = separacion(u, otra)
			local dist = d.Magnitude - radio(otra)
			if dist < f.alcance + Config.MARGEN_MORDIDA and Config.deFrente(u.raiz, d, f.escala, radio(otra), otra.tipo == "bicho") and despejado(desde, d) then
				table.insert(blancos, { u = otra, d = dist })
			end
		end
	end
	if #blancos == 0 then -- primero las enemigas; la migaja y la tierra solo si no hay nadie
		if not u.prueba and not Lab.A.tiene(u, "puerta") and not Eventos.morderMigaja(u) then morderTierra(u) end -- LAB: desde la zona de pruebas no se abren las salidas de la partida, y la Cephalotes tapada no excava
		return
	end
	table.sort(blancos, function(a, b) return a.d < b.d end)
	local tapada = Lab.A.tiene(u, "puerta") -- la Cephalotes con el escudo empuja a todas las de enfrente
	for i, b in blancos do
		if i > 1 and not f.area and not tapada then break end
		danar(u, b.u, f.dano * (if i > 1 then Config.DANO_AREA else 1), nil, i > 1) -- deLado: no era su blanco
	end
end)

-- curva el abdomen hacia la derecha y pica a la más cercana que tenga enfrente. Si falla, igual gasta el aguijón
local function picar(u, descuento)
	local A, ahora = Config.AGUIJON, os.clock()
	if u.forma < 2 or u.muerta or u.hum.Health <= 0 or not jugando or ahora < math.max(u.proxima, u.proximoAguijon or 0) then return end
	u.proximoAguijon = ahora + A.espera * 0.96
	u.proxima = ahora + A.carga + 0.3 -- mientras pica no muerde
	u.modelo:SetAttribute("Aguijon", (u.modelo:GetAttribute("Aguijon") or 0) + 1)
	task.wait(math.clamp(A.carga - descuento, 0.1, A.carga))
	if u.muerta or not jugando or u.hum.Health <= 0 or not u.raiz.Parent then return end
	if u.tipo == "bot" and u.blanco and not u.blanco.muerta and u.blanco.raiz.Parent then -- rodeando veía hacia donde camina y picaba al aire
		local d = (u.blanco.raiz.Position - u.raiz.Position) * Vector3.new(1, 0, 1)
		if d.Magnitude > 0.1 then u.raiz.CFrame = CFrame.lookAt(u.raiz.Position, u.raiz.Position + d) end
	end
	local f, blanco, menor = Config.FORMAS[u.forma], nil, nil
	for _, otra in unidades do
		if otra.colonia ~= u.colonia and otra.lab == u.lab and not otra.muerta and otra.raiz.Parent then
			local desde, d = separacion(u, otra)
			local dist = d.Magnitude - radio(otra)
			if dist < A.alcance[u.forma] + (if u.jugador then Config.MARGEN_MORDIDA else 0) and (not menor or dist < menor) and Config.deFrente(u.raiz, d, f.escala, radio(otra), otra.tipo == "bicho") and despejado(desde, d) then
				blanco, menor = otra, dist
			end
		end
	end
	if blanco then danar(u, blanco, A.dano[u.forma], true) end
end
Aguijon.OnServerEvent:Connect(function(jugador)
	local u = jugador.Character and unidades[jugador.Character]
	if not u or u.prueba or not Config.AGUIJON.enPartida then return end -- hoy el aguijón es la habilidad de la hormiga de fuego
	picar(u, jugador:GetNetworkPing())
end)

---------------------------------------------------------------- bloques
local function romper(idx, fuerza, jugador)
	local tipo = Mundo.golpear(idx, fuerza)
	if not tipo then return end
	Rompio:FireAllClients(Mundo.centro(idx), Config.TIPOS[tipo].color)
	if not jugador then return end
	jugador:SetAttribute("Tierra", math.min(Config.TIERRA_MAXIMA, jugador:GetAttribute("Tierra") + 1))
end

-- valida lo que pide el cliente: posición real, ritmo y distancia
local function pedirBloque(jugador, pos)
	if not Config.EXCAVAR then return nil end
	local u = jugador.Character and unidades[jugador.Character]
	if not u or u.muerta or not jugando or typeof(pos) ~= "Vector3" or pos ~= pos then return nil end
	if os.clock() < (u.proximoBloque or 0) then return nil end
	local idx = Mundo.indiceDe(pos)
	if not idx then return nil end
	if (Mundo.centro(idx) - u.raiz.Position).Magnitude > Config.alcanceBloque(Config.FORMAS[u.forma].escala) + 3 then return nil end
	u.proximoBloque = os.clock() + Config.ESPERA_CAVAR * 0.85
	return idx, u
end

Cavar.OnServerEvent:Connect(function(jugador, pos)
	local idx, u = pedirBloque(jugador, pos)
	if not idx then return end
	senalMordida(u)
	romper(idx, Config.FORMAS[u.forma].cava, jugador)
end)

Poner.OnServerEvent:Connect(function(jugador, pos)
	local idx = pedirBloque(jugador, pos)
	if not idx or jugador:GetAttribute("Tierra") < 1 then return end
	-- no encerrar a nadie dentro de un cubo ni tapar donde aparecen
	local c = Mundo.centro(idx)
	for _, otra in unidades do
		local d = otra.raiz.Position - c
		local r = Config.BLOQUE / 2 + 0.9 * (otra.modelo:GetAttribute("Escala") or 1)
		if math.abs(d.X) < r and math.abs(d.Y) < r and math.abs(d.Z) < r then return end
	end
	for n = 1, 2 do
		if (workspace.Mapa["Aparicion" .. n].Position - c).Magnitude < 13 then return end
	end
	if Mundo.poner(idx) then jugador:SetAttribute("Tierra", jugador:GetAttribute("Tierra") - 1) end
end)

---------------------------------------------------------------- jugadores
local function aplicarForma(jugador, u, forma)
	Lab.vestirJugador(jugador, u, forma)
end

-- le pone esa especie si existe y queda lugar. Cuenta también a las muertas: su lugar queda apartado. Regresa si se pudo
local function escoger(jugador, c, id)
	for _, x in Config.JUGABLES do
		if x.id == id and Equipos.traen(c, id, jugador) < Config.IGUALES then
			jugador:SetAttribute("Especie", id)
			return true
		end
	end
	return false
end
local function escogerCualquiera(jugador, c)
	for _, x in Config.JUGABLES do if escoger(jugador, c, x.id) then return end end
end

local eleccion = setmetatable({}, { __mode = "k" }) -- [jugador] = forma con la que quiere renacer, o false si no ha elegido o se regresó; solo existe mientras espera
Renacer.OnServerEvent:Connect(function(jugador, forma, especie)
	if eleccion[jugador] == nil and (jugando or esperando or not coloniaDe(jugador)) then return end -- entre partidas también se puede cambiar
	local lista = especie == nil or especie == jugador:GetAttribute("Especie") or escoger(jugador, coloniaDe(jugador), especie)
	if eleccion[jugador] == nil then return end
	if not lista then -- alguien le ganó el último lugar: que no renazca con otra sin querer
		eleccion[jugador] = false
		Aviso:FireClient(jugador, "Esa hormiga ya se llenó: escoge otra", Color3.fromRGB(255, 200, 130))
		return
	end
	if forma == 0 then eleccion[jugador] = false return end -- regresó a escoger especie: todavía no renace
	if not table.find({ 1, 2, 3, 4 }, forma) then return end
	if jugador:GetAttribute("ADN") >= Config.precio(forma) then eleccion[jugador] = forma end
end)

-- cuál de los lugares para nacer tiene más lejos a la enemiga más cercana. Si no hay ninguna cerca, cualquiera
local function dondeNacer(c)
	local mejor, lejos, libres = 1, -1, {}
	for n, a in Config.APARICIONES do
		local p = Config.punto(c, a.i, a.k, a.capa)
		local menor = 90
		for _, u in unidades do
			if u.forma and u.colonia ~= c and not u.muerta and u.raiz.Parent then menor = math.min(menor, (u.raiz.Position - p).Magnitude) end
		end
		if menor >= 90 then table.insert(libres, n) end
		if menor > lejos then mejor, lejos = n, menor end
	end
	return if #libres > 0 then libres[math.random(#libres)] else mejor
end

-- dónde espera quieta cada una: 4 lugares alrededor de cada punto donde se nace, para que no se encimen, y 5 más entre esos por
-- si un grupo de amigos deja un equipo de más de 8. Regresa cuál punto y el piso
local LUGARES = { { -3, -3 }, { 3, -3 }, { -3, 3 }, { 3, 3 }, { 0, 0 }, { -3, 0 }, { 3, 0 }, { 0, -3 }, { 0, 3 } }
local function lugarDeEspera(c)
	local ultimo, piso
	for n = 0, #LUGARES * 2 - 1 do
		ultimo = n % 2 + 1
		local s = workspace.Mapa["Aparicion" .. (if ultimo > 1 then ultimo .. "_" else "") .. c].CFrame
		local q = LUGARES[n // 2 + 1]
		local lado = s * CFrame.new(q[1], 4, q[2])
		local t = workspace:Raycast(lado.Position, Vector3.new(0, -14, 0), rayoSuelo)
		piso = lado.Rotation + (if t then t.Position else lado.Position - Vector3.new(0, 4.5, 0))
		local libre = true
		for _, u in unidades do
			if u.espera and u.raiz.Parent and ((u.raiz.Position - piso.Position) * Vector3.new(1, 0, 1)).Magnitude < 2 then libre = false break end
		end
		if libre then break end
	end
	return ultimo, piso
end
local function quieta(u, piso)
	u.espera = true
	u.raiz.CFrame = piso + Vector3.new(0, u.hum.HipHeight + u.raiz.Size.Y / 2, 0)
	u.raiz.Anchored = true
end

local ajustarBots
local aparecer
local turnos = setmetatable({}, { __mode = "k" }) -- [jugador] = cuántas veces se le ha creado hormiga: si dos se enciman, solo cuenta la última
local pasos = setmetatable({}, { __mode = "k" }) -- [jugador] = en qué va la creación de su hormiga, para decir dónde falló
function aparecer(jugador)
	if not jugador.Parent then return end
	local turno = (turnos[jugador] or 0) + 1
	turnos[jugador] = turno
	pasos[jugador] = "buscando lugar"
	local colonia = jugador:GetAttribute("Colonia")
	jugador:SetAttribute("Carga", false)
	local sitio = dondeNacer(colonia)
	local prueba = jugador:GetAttribute("Pruebas") == true
	jugador.RespawnLocation = if prueba then Lab.preparar(colonia) else workspace.Mapa["Aparicion" .. (if sitio > 1 then sitio .. "_" else "") .. colonia]
	pasos[jugador] = "LoadCharacter no terminó"
	jugador:LoadCharacter()
	if not jugador.Parent then -- se salió mientras se creaba: que no quede una hormiga sin nadie
		if jugador.Character then jugador.Character:Destroy() end
		return
	end
	if turnos[jugador] ~= turno then return end
	pasos[jugador] = "LoadCharacter no dejó personaje"
	local modelo = jugador.Character
	if not modelo then return end
	pasos[jugador] = "vistiendo a la hormiga"
	local u = registrar(modelo, { tipo = "jugador", colonia = colonia, jugador = jugador, nombre = jugador.DisplayName, forma = 1, prueba = prueba })
	aplicarForma(jugador, u, jugador:GetAttribute("Forma"))
	if esperando and not prueba then quieta(u, select(2, lugarDeEspera(colonia))) end
	pasos[jugador] = "se creó, pero ya no está"
	if not prueba then Progreso.nace(jugador, u.especie.id, u.forma) end
	local nacio = ronda
	u.hum.Died:Once(function() -- Once: al mover el cuerpo muerto, Roblox avisa otra vez
		if nacio ~= ronda then return end -- es el cuerpo de la partida anterior, que se borró al empezar esta
		alMorir(u)
		if prueba then -- en la zona de pruebas regresa sola y con la misma forma
			local r = ronda
			task.wait(2)
			if r == ronda and jugador.Character == modelo then
				jugador.Character = nil
				modelo:Destroy()
				aparecer(jugador)
			end
			return
		end
		-- pierde la forma, conserva su ADN y recupera parte de lo que gastó en ella
		local r, regreso = ronda, Config.precio(u.forma) * (if u.sacrificio then Config.SACRIFICIO.regreso else Config.REGRESO)
		jugador:SetAttribute("Forma", 1)
		jugador:SetAttribute("ADN", math.min(Config.ADN_TOPE, jugador:GetAttribute("ADN") + regreso))
		eleccion[jugador] = false
		local x = u.ultimo -- las bots ya traen su especie y forma en el nombre
		Murio:FireClient(jugador, x and x.nombre, regreso, Config.ESPERA_MUERTE, u.sacrificio, x and { especie = if x.jugador then x.especie.id else nil, forma = x.forma, con = u.ultimoCon })
		task.wait(Config.ESPERA_MUERTE)
		-- nadie renace solo: se queda esperando hasta que elija. Si acaba la partida, nuevaRonda lo regresa
		while not eleccion[jugador] and r == ronda and jugando and jugador.Parent do task.wait(0.1) end
		local forma = eleccion[jugador]
		if r == ronda then eleccion[jugador] = nil end
		if forma and r == ronda and jugando and jugador.Character == modelo then
			local queda = jugador:GetAttribute("ADN") - Config.precio(forma)
			if forma > 1 and queda >= 0 then
				jugador:SetAttribute("ADN", math.round(queda * 10000) / 10000)
				jugador:SetAttribute("Forma", forma)
			end
			-- se suelta el cuerpo para que se quede en el piso cuando reapareces
			jugador.Character = nil
			modelo.Parent = vivos
			game.Debris:AddItem(modelo, math.max(0, Config.CUERPO - Config.ESPERA_MUERTE))
			aparecer(jugador)
		end
	end)
end

-- si alguien cae al vacío, Roblox borra su cuerpo sin avisar que murió: lo regresamos al nido
task.spawn(function()
	while true do
		task.wait(1)
		for _, j in Players:GetPlayers() do
			local u = j.Character and unidades[j.Character]
			if u and not u.muerta and not u.raiz.Parent then
				u.muerta = true
				unidades[j.Character] = nil
				task.spawn(aparecer, j)
			end
		end
	end
end)

Evolucionar.OnServerEvent:Connect(function(jugador)
	local u = jugador.Character and unidades[jugador.Character]
	if not u or u.muerta or not jugando or u.hum.Health <= 0 or not u.raiz.Parent then return end -- en los premios ya no se crece
	local sig = Config.FORMAS[u.forma + 1]
	local adn = jugador:GetAttribute("ADN")
	if not sig or adn < sig.costo then return end
	jugador:SetAttribute("ADN", math.round((adn - sig.costo) * 10000) / 10000)
	local vida, maxima = u.hum.Health, u.hum.MaxHealth
	aplicarForma(jugador, u, u.forma + 1)
	if u.prueba then return end
	u.hum.Health = Config.vidaAlCrecer(vida, maxima, u.hum.MaxHealth)
	Progreso.paso(jugador, Progreso.PASOS.evoluciona)
	avisarTodos(("%s evolucionó a %s"):format(jugador.DisplayName, sig.nombre), Config.COLONIAS[u.colonia].brillo)
end)

local function entrar(jugador)
	local marcador = Instance.new("Folder")
	marcador.Name = "leaderstats"
	for _, nombre in { "Bajas", "ADN" } do
		local v = Instance.new(if nombre == "ADN" then "NumberValue" else "IntValue")
		v.Name = nombre
		v.Parent = marcador
	end
	marcador.Parent = jugador
	jugador:SetAttribute("ADN", 0)
	jugador:SetAttribute("Tierra", 0)
	jugador:SetAttribute("Forma", 1)
	jugador:SetAttribute("PuedeProbar", Config.PRUEBAS.paraTodos or game:GetService("RunService"):IsStudio() or (game.CreatorType == Enum.CreatorType.User and jugador.UserId == game.CreatorId))
end -- sin Colonia no aparece: la elige en la pantalla de Equipo

-- entra una sola vez. "pruebas" es true para la zona de pruebas, o la especie con la que entra
Elegir.OnServerEvent:Connect(function(jugador, c, pruebas)
	if (c ~= 1 and c ~= 2) or jugador:GetAttribute("Colonia") or not jugador:GetAttribute("Forma") then return end
	if pruebas == true then
		if not jugador:GetAttribute("PuedeProbar") then return end
		jugador:SetAttribute("Pruebas", true)
		Grupos.salir(jugador)
		Progreso.zonaPruebas(jugador)
		jugador:SetAttribute("Forma", 2) -- para tener el aguijón desde el principio
		-- se reparten solas en los dos bandos para que se puedan pegar; ahí mismo hay un botón para cambiarse
		local cuantas = { 0, 0 }
		for _, j in Players:GetPlayers() do
			local suya = j ~= jugador and j:GetAttribute("Pruebas") and j:GetAttribute("Colonia")
			if suya then cuantas[suya] += 1 end
		end
		jugador:SetAttribute("Colonia", if cuantas[2] < cuantas[1] then 2 else 1)
		if jugando then aparecer(jugador) end
		return
	end
	c = Equipos.entra(jugador, c) -- el que pidió, el de su grupo, o el otro si alguien le ganó el lugar
	if not escoger(jugador, c, pruebas) then
		if pruebas ~= nil then Elegir:FireClient(jugador) return end -- ya hay 3 de esa: que escoja otra
		escogerCualquiera(jugador, c)
	end
	jugador:SetAttribute("Colonia", c)
	jugador:SetAttribute("ColoniaAntes", nil)
	Grupos.entro(jugador)
	Progreso.paso(jugador, Progreso.PASOS.elige)
	if esperando then ajustarBots() end -- se quita una bot y ella toma su lugar
	if jugando or esperando then aparecer(jugador) end
end)

---------------------------------------------------------------- NPC
local function crearNPC(nombre, tipo, forma, escala, color, pos, datos)
	local m = Cuerpos.base(nombre)
	Cuerpos.vestir(m, tipo, forma, escala, color, datos.molde, datos.tinte)
	m:PivotTo(CFrame.new(pos))
	for _, e in { "FallingDown", "Ragdoll", "Seated", "Climbing" } do
		m.Humanoid:SetStateEnabled(Enum.HumanoidStateType[e], false)
	end
	m.Parent = vivos
	return registrar(m, datos)
end

-- lo que le presta el servidor a las especies
Lab.iniciar({
	unidades = unidades, vivos = vivos, rayoSuelo = rayoSuelo, registrar = registrar, alMorir = alMorir, senalMordida = senalMordida,
	picar = function(u) picar(u, 0) end, jugando = function() return jugando end, Golpe = Golpe, Aviso = Aviso, remoto = remoto,
	ajustarDano = ajustarDano, alDanar = alDanar,
})
Lab.A.sacrificio = Sacrificio
Sacrificio.iniciar({ unidades = unidades, vivos = vivos, registrar = registrar, alMorir = alMorir, Aviso = Aviso, Rompio = Rompio, A = Lab.A, coloniaDe = coloniaDe })
-- true si hay alguien y todos están en la zona de pruebas: el mapa se queda sin bots y la partida se congela
local function soloPruebas()
	local hay = false
	for _, j in Players:GetPlayers() do
		if j:GetAttribute("Colonia") then
			if not j:GetAttribute("Pruebas") then return false end
			hay = true
		end
	end
	return hay
end

local function crearReina(c)
	local pos = Mundo.piso(c, Config.REINA.i, Config.REINA.k, Config.REINA.capa - 1) + Vector3.new(0, 4.5, 0)
	local u = crearNPC("Reina", "reina", 2, 3, Config.COLONIAS[c].color, pos, { tipo = "reina", colonia = c, nombre = "la reina" })
	u.reina, u.fija = true, true -- nada la mueve y las habilidades le hacen poco
	u.raiz.CFrame = CFrame.lookAt(pos, pos + Vector3.new(0.3, 0, 1) * (if c == 1 then 1 else -1))
	u.raiz.Anchored = true
	u.frente = u.raiz.CFrame.LookVector
	u.mira = u.frente
	u.hum.MaxHealth = Config.VIDA_REINA
	u.hum.Health = Config.VIDA_REINA
	reinas[c] = u
end

-- ruta de los bots: su sala -> salida -> un paso de la cresta -> nido enemigo -> reina enemiga
-- el segundo resultado es { primero, último } de los puntos que van dentro de la cueva, si le tocó ese paso
local function elegirRuta(c)
	local r, hondo = {}, nil
	local function agregar(colonia, puntos)
		for _, p in ipairs(puntos) do table.insert(r, Config.punto(colonia, p[1], p[2], 0)) end
	end
	agregar(c, Config.RUTA_SALIDA)
	local total = 0
	for _, p in Config.PASOS do total += Eventos.peso(p) end
	local suerte = rng:NextNumber() * total
	for _, p in Config.PASOS do
		suerte -= Eventos.peso(p)
		if suerte <= 0 and Eventos.peso(p) > 0 then
			-- en un paso por la cueva, el segundo y el penúltimo son las bocas de sus rampas
			if p.cueva then hondo = { #r + 3, #r + #p - 2 } end
			agregar(c, p)
			break
		end
	end
	agregar(3 - c, Config.RUTA_ATAQUE)
	return r, hondo
end
-- cambió el mapa a media partida: los bots vuelven a escoger por dónde. Con el río crecido todos; si no, solo los que apenas van a salir
local function rerutar()
	for _, u in unidades do
		if u.tipo ~= "bot" or u.muerta or not u.raiz.Parent or not (u.punto <= 4 or Config.EVENTO == "rio") then continue end
		if u.hondo and u.raiz.Position.Y < -3 and (u.raiz.Position * Vector3.new(1, 0, 1)).Magnitude < 112 then continue end -- ya va por la cueva: que la termine
		local n, falta, primero = u.punto, #u.ruta - u.punto, u.ruta[1]
		u.ruta, u.hondo = elegirRuta(u.colonia)
		u.ruta[1], u.mejorD, u.progreso = primero, nil, os.clock()
		if n <= 4 then continue end
		local p = u.raiz.Position
		local suLado = (p.X + p.Z) * (if u.colonia == 1 then -1 else 1) > 0
		u.punto = if falta <= 3 then #u.ruta - falta elseif suLado then 4 else #u.ruta - 3
	end
end
-- bots que le tocan a cada colonia según cuántas personas tiene, y los que hay (vivos o por renacer)
local cupos = { 0, 0 }
local function botsQueTocan(c)
	if soloPruebas() then return 0 end -- LAB
	local n = Equipos.gente(nil, false)
	return math.max(Config.HORMIGAS_POR_COLONIA, n[1], n[2]) - n[c] -- un grupo de amigos puede pasar de 8: el otro equipo crece igual
end
-- de esas, cuántas pelean completas, sin la rebaja de Config.BOT: las personas que le faltan a su equipo para emparejar al otro.
-- "fuertes" son los lugares ocupados: el de la que murió se le guarda hasta que renace
local fuertes = { 0, 0 }
local function fuertesQueTocan(c)
	local n = Equipos.gente(nil, false)
	return math.clamp(n[3 - c] - n[c], 0, botsQueTocan(c))
end
-- números de una bot según su casta y si pelea completa. Conserva la parte de vida que trae
local function ponerFuerza(u, si)
	local B, parte = Config.BOT, u.hum.Health / u.hum.MaxHealth
	u.fuerte = si
	u.f.velocidad = u.pasoPleno - (if si then 0 else B.lenta)
	Lab.paso(u)
	u.hum.MaxHealth = u.f.vida * (if si then 1 else B.vida)
	u.hum.Health = u.hum.MaxHealth * parte
	u.vidaAntes = u.hum.Health -- que bajar de fuerza no cuente como un golpe
	u.dano = u.f.dano * (if si then 1 else B.dano)
end

-- cuántas de esos bots se quedan cuidando a la reina
local function guardiasDe(c)
	local n = botsQueTocan(c)
	return if n >= 5 then Config.BOT.guardias elseif n >= 2 then math.min(1, Config.BOT.guardias) else 0
end

local function crearBot(c, r, fuerte) -- fuerte: la que murió era de las completas
	if r ~= ronda then return end
	if fuerte then fuertes[c] -= 1 end
	if cupos[c] > botsQueTocan(c) then cupos[c] -= 1 return end -- una persona ya tomó su lugar
	-- conforme avanza la partida salen bots más grandes
	local avance = 1 - math.clamp((RS:GetAttribute("Tiempo") or Config.DURACION_PARTIDA) / Config.DURACION_PARTIDA, 0, 1)
	local suerte = rng:NextNumber()
	local forma = if suerte < 0.05 + avance * 0.3 then 3 elseif suerte < 0.4 + avance * 0.35 then 2 else 1
	-- si falta quien cuide a la reina, esta se queda con ella
	local cuidan = 0
	for _, u in unidades do if u.tipo == "bot" and u.colonia == c and u.guardia and not u.muerta then cuidan += 1 end end
	local guardia = cuidan < guardiasDe(c)
	if guardia then forma = math.max(forma, 2) end
	local cual, piso
	if esperando then cual, piso = lugarDeEspera(c) end
	local a = Config.APARICIONES[cual or dondeNacer(c)]
	-- la especie que menos se ha visto en su colonia, contando personas y bots
	local especie, menos = nil, math.huge
	for _, x in Config.JUGABLES do
		local n = Equipos.traen(c, x.id) + rng:NextNumber() * 0.9
		for _, u in unidades do if u.tipo == "bot" and u.colonia == c and u.especie.id == x.id then n += 1 end end
		if n < menos then especie, menos = x, n end
	end
	local pos = Mundo.piso(c, a.i + rng:NextNumber(-1, 1), a.k + rng:NextNumber(-1, 1), a.capa - 1) + Vector3.new(0, 3, 0)
	local u = crearNPC("Bot", "hormiga", forma, Config.FORMAS[forma].escala, Config.COLONIAS[c].color, pos,
		{ tipo = "bot", colonia = c, nombre = "una " .. Config.FORMAS[forma].nombre:lower() .. " " .. (especie.de or Config.minusculas(especie.corto)), forma = forma })
	u.raiz:SetNetworkOwner(nil)
	Lab.vestirBot(u, especie.id, forma)
	u.pasoPleno = u.f.velocidad
	u.hum.Health = u.hum.MaxHealth
	ponerFuerza(u, fuertes[c] < fuertesQueTocan(c))
	if u.fuerte then fuertes[c] += 1 end
	u.lado = if rng:NextNumber() < 0.5 then -1 else 1 -- por dónde rodea
	u.guardia = guardia
	u.asalto = not guardia and rng:NextNumber() < Config.BOT.asalto
	u.ruta, u.hondo = elegirRuta(c)
	u.regresa = u.ruta[1] -- al volver a curarse entra a la sala de la reina, aunque haya nacido en la cría
	u.ruta[1] = Config.punto(c, a.sale[1], a.sale[2], 0)
	u.punto = 1
	u.sale = guardia and u.ruta[1] or nil
	u.progreso = os.clock()
	if piso and esperando then quieta(u, piso) end
	u.hum.Died:Connect(function()
		if u.retirado then return end
		alMorir(u)
		task.wait(Config.CUERPO)
		u.modelo:Destroy()
		-- contra una persona de más, renacer sin la espera extra dejaba a su reina sin caer nunca (medir_bots, 1 ene): eso solo desde dos
		if not (u.fuerte and fuertesQueTocan(c) > 1) then task.wait(Config.BOT.renace) end
		crearBot(c, r, u.fuerte)
	end)
end

-- si alguien entra o se va, los bots emparejan. El que sobra se va cuando nadie lo ve
function ajustarBots()
	-- la que cayó al vacío se quedó sin cuerpo y sin avisar que murió: deja su lugar para otra
	for modelo, u in table.clone(unidades) do
		if u.tipo == "bot" and not u.muerta and not u.raiz.Parent then
			u.muerta, u.retirado = true, true
			unidades[modelo] = nil
			modelo:Destroy()
			cupos[u.colonia] -= 1
			if u.fuerte then fuertes[u.colonia] -= 1 end
		end
	end
	for c = 1, 2 do
		local tocan = botsQueTocan(c)
		if cupos[c] < tocan then
			cupos[c] += 1
			task.spawn(crearBot, c, ronda)
		elseif cupos[c] > tocan then
			for _, u in unidades do
				if u.tipo ~= "bot" or u.colonia ~= c or u.muerta then continue end
				local visto = false
				for _, otra in if esperando then {} else unidades do -- antes de empezar se cambia por quien va entrando: no importa que la vean
					if otra.jugador and otra.raiz.Parent and (otra.raiz.Position - u.raiz.Position).Magnitude < 90 then visto = true break end
				end
				if not visto then
					u.muerta, u.retirado = true, true
					u.modelo:Destroy()
					cupos[c] -= 1
					if u.fuerte then fuertes[c] -= 1 end
					break
				end
			end
		end
		-- si cambió cuánta gente hay, una por segundo sube a completa o deja de serlo, sin perder ni ganar parte de su vida
		local sobra = fuertes[c] - fuertesQueTocan(c)
		if sobra == 0 then continue end
		for _, u in unidades do
			if u.tipo ~= "bot" or u.colonia ~= c or u.muerta or u.hum.Health <= 0 or u.fuerte ~= (sobra > 0) then continue end
			ponerFuerza(u, sobra < 0)
			fuertes[c] += if sobra < 0 then 1 else -1
			break
		end
	end
end

-- casa = punto donde vive: ahí nace, ahí pasea y ahí regresa. otraCasa = dónde vuelve a nacer (opcional)
-- Config.NACEN: si el mapa la trae y va "camina", nace en uno de esos puntos y de ahí camina a su casa (las termitas del termitero)
local ultimaSalida = 0
local function crearBicho(r, clase, casa, otraCasa, camina)
	if r ~= ronda then return end
	if camina then -- de una en una, para que dos no nazcan encimadas en la misma boca
		local turno = math.max(os.clock(), ultimaSalida + 2)
		ultimaSalida = turno
		if turno > os.clock() then task.wait(turno - os.clock()) end
		if r ~= ronda then return end
	end
	local b = Config.BICHOS[clase]
	local nace, sale
	if camina then
		local p = Config.NACEN[rng:NextInteger(1, #Config.NACEN)]
		nace, sale = Mundo.piso(1, p[1], p[2], p[3]), Mundo.piso(1, p.sale[1], p.sale[2], p.sale[3])
	end
	local u = crearNPC("Bicho", "bicho", 1, b.escala, b.color, (nace or casa) + Vector3.new(0, 3, 0),
		{ tipo = "bicho", colonia = 0, nombre = b.nombre, valor = b.valor, clase = clase, molde = b.molde, tinte = b.tinte })
	u.raiz:SetNetworkOwner(nil)
	u.casa, u.nace, u.sale, u.nacio = casa, nace, sale, os.clock()
	u.dano = b.dano
	u.f.velocidad = b.velocidad
	u.hum.WalkSpeed = b.velocidad
	u.hum.MaxHealth = b.vida
	u.hum.Health = b.vida
	u.hum.Died:Connect(function()
		alMorir(u)
		task.wait(Config.CUERPO)
		u.modelo:Destroy()
		if b.unica then return end
		task.wait(Config.BICHO_VUELVE)
		crearBicho(r, clase, if otraCasa then otraCasa(casa) else casa, otraCasa, camina)
	end)
end

local function poblar()
	aranaViva = #Config.ARANAS > 0
	for clase, lista in { escarabajo = Config.ESCARABAJOS, acorazado = Config.ACORAZADOS, arana = Config.ARANAS, termita = Config.TERMITAS, termitaSoldado = Config.TERMITAS_SOLDADO } do
		for _, p in lista do
			for c = 1, if p.solo then 1 else 2 do task.spawn(crearBicho, ronda, clase, Mundo.suelo(c, p[1], p[2], p[3]), nil, clase == "termita" or clase == "termitaSoldado") end
		end
	end
	-- pulgones: cada colonia tiene uno cerca de su nido y otro lejos, cada uno con su parte de la lista. Empiezan en el mismo
	-- lugar para las dos colonias; luego cada uno vuelve a salir al azar en otro lugar de su parte
	local por = #Config.PULGONES // Config.PULGONES_POR_LADO
	for n = 1, Config.PULGONES_POR_LADO do
		local primero = rng:NextInteger(1, por)
		for c = 1, 2 do
			local libres = {}
			for m = 1, por do
				local p = Config.PULGONES[(n - 1) * por + m]
				local q = c == 2 and p.gemela or p -- "gemela": el punto que le toca a la otra colonia si no es el mismo girado
				table.insert(libres, Mundo.suelo(c, q[1], q[2], q[3]))
			end
			local function otra(vieja)
				local nueva = table.remove(libres, rng:NextInteger(1, #libres))
				table.insert(libres, vieja)
				return nueva
			end
			task.spawn(crearBicho, ronda, "pulgon", table.remove(libres, primero), otra)
		end
	end
	local t = Config.PULGON_TRONCO
	task.spawn(crearBicho, ronda, "pulgon", Mundo.suelo(1, t[1], t[2], t[3]))
end
local function plano(v) return Vector3.new(v.X, 0, v.Z) end

-- igual que las jugadoras: abre las pinzas y pega al cerrarlas, si el blanco sigue ahí
local function morderNPC(u, blanco, espera, alcance)
	if os.clock() < u.proxima or not Lab.puedeMorder(u) then return end
	u.proxima = os.clock() + espera
	senalMordida(u)
	task.delay(Config.CIERRE, function()
		if u.muerta or blanco.muerta or not jugando or not u.raiz.Parent or not blanco.raiz.Parent then return end
		-- a las termitas de la oleada no se les esquiva brincando ni pasando de largo: no cuentan la altura del salto y alcanzan 3 studs más
		local d = blanco.raiz.Position - u.raiz.Position
		if u.marcha and math.abs(d.Y) < 14 then d = plano(d) end
		if d.Magnitude - radio(blanco) > alcance + (if u.marcha then 5 else 2) then return end
		local contra = u.clase and Config.BICHOS[u.clase].contra
		danar(u, blanco, u.dano * (contra and contra[blanco.forma] or 1))
	end)
end

-- a quién morder: no solo la más cercana. Prefiere a la herida, a la que ya pelea con una compañera
-- y a la que la mordió; a la reina la deja al último si hay otras enfrente
local function elegirBlanco(u)
	local B, ahora = Config.BOT, os.clock()
	local ve = Eventos.vista(u) -- en la tormenta de arena casi nada
	local mejor, mejorD, mejorP
	for _, otra in unidades do
		if otra.colonia == u.colonia or otra.tipo == "bicho" or otra.tipo == "tapon" or otra.lab ~= u.lab or otra.muerta or otra.hum.Health <= 0 or not otra.raiz.Parent then continue end
		if (otra.raiz.Position - u.raiz.Position).Magnitude > B.ayuda + 20 then continue end
		local desde, d = separacion(u, otra)
		local m = d.Magnitude - radio(otra)
		if otra == u.ignora and ahora < u.ignoraHasta and m > 4 then continue end -- pegada no se ignora a nadie
		local peleando = ahora < (otra.vistaHasta or 0)
		-- las de asalto no se desvían lejos: solo atacan a la que tengan a B.paso studs, hasta que ven a la reina
		-- las que van a defender a su reina tampoco se entretienen en el camino
		local defiende = ahora < (u.defiendeHasta or 0)
		if m > 4 and otra.tipo ~= "reina" then
			if defiende then
				if plano(u.raiz.Position - reinas[u.colonia].raiz.Position).Magnitude > B.alarma then continue end
			elseif u.asalto and u.punto > 3 and m > B.paso then continue end
		end
		if math.abs(d.Y) > 14 or m > (if peleando then B.ayuda else B.vista) * ve or (otra.escondida and m > 9) then continue end
		local p = m - 8 * (1 - otra.hum.Health / otra.hum.MaxHealth)
		if otra.tipo == "reina" then p += if u.asalto then -12 else 12 end
		if otra.cria then p += 8 end
		if otra == u.blanco then p -= 4 end
		if ahora - (reinas[u.colonia].golpes[otra] or -9) < 4 then p -= 12 end -- la que muerde a su reina va primero
		if ahora - (u.golpes[otra] or -9) < 3 then p -= 5 end
		if otra.ultimo and otra.ultimo.colonia == u.colonia and ahora - (otra.golpes[otra.ultimo] or -9) < 2 then p -= 3 end
		if (not mejorP or p < mejorP) and not Eventos.cruza(desde, desde + d) and despejado(desde, d) then mejor, mejorD, mejorP = otra, m, p end
	end
	return mejor, mejorD
end

-- alarma de cada colonia, dos veces por segundo: si hay enemigas junto a su reina, o alguien la muerde, llama a las que
-- estén más cerca. Van también las de asalto; las que ya entraron al nido enemigo siguen en lo suyo
local proximaAlarma = 0
local function alarmar()
	local B, ahora = Config.BOT, os.clock()
	if ahora < proximaAlarma then return end
	proximaAlarma = ahora + 0.5
	for c, reina in reinas do
		if reina.muerta or not reina.raiz.Parent then continue end
		local atacan, donde = 0, reina.raiz.Position
		for _, otra in unidades do
			if not otra.forma or otra.cria or otra.colonia == c or otra.lab ~= "partida" or otra.muerta or otra.hum.Health <= 0 or not otra.raiz.Parent then continue end
			local d = otra.raiz.Position - donde
			if ahora - (reina.golpes[otra] or -9) < 4 or (not otra.escondida and d.Magnitude < B.alarma and math.abs(d.Y) < 22) then atacan += 1 end
		end
		if atacan == 0 then continue end
		local cerca = {}
		for _, u in unidades do
			if u.tipo ~= "bot" or u.colonia ~= c or u.muerta or not u.raiz.Parent or u.punto >= #u.ruta - 2 then continue end
			local d = (u.raiz.Position - donde).Magnitude
			if u.guardia then d = 0 elseif ahora < (u.defiendeHasta or 0) then d -= 25 end -- la que ya iba no se regresa a medio camino
			table.insert(cerca, { u = u, d = d })
		end
		table.sort(cerca, function(a, b) return a.d < b.d end)
		for n = 1, math.min(#cerca, B.defensoras, atacan + 2) do cerca[n].u.defiendeHasta = ahora + 5 end
	end
end
local function tocaDefender(u) return os.clock() < (u.defiendeHasta or 0) end

local function companeras(u, distancia)
	local n = 0
	for _, otra in unidades do
		if otra ~= u and otra.forma and not otra.cria and otra.colonia == u.colonia and otra.raiz.Parent and (otra.raiz.Position - u.raiz.Position).Magnitude < distancia then n += 1 end
	end
	return n
end

-- camina hacia "meta". Si lleva un segundo sin moverse, algo le estorba: lo rodea por un lado y luego por el otro
local function ir(u, meta)
	local ahora, p = os.clock(), u.raiz.Position
	if not u.sitio or plano(p - u.sitio).Magnitude > 2.5 or ahora - u.sitioVisto > 0.6 then u.sitio, u.sitioDesde = p, ahora end
	u.sitioVisto = ahora
	-- entre compañeras se abren: los cuerpos no chocan y acababan una dentro de otra
	local abre = Vector3.zero
	for _, otra in unidades do
		if otra ~= u and otra.forma and otra.colonia == u.colonia and otra.lab == u.lab and not otra.muerta and otra.raiz.Parent then
			local s, aire = plano(p - otra.raiz.Position), radio(u) + radio(otra) + 2.5
			if s.Magnitude < aire and math.abs(p.Y - otra.raiz.Position.Y) < 8 then
				abre += (if s.Magnitude > 0.2 then s.Unit else Vector3.new(u.lado, 0, 0.3)) * (aire - s.Magnitude)
			end
		end
	end
	if abre.Magnitude > 0.1 and plano(meta - p).Magnitude > 3 then meta = p + plano(meta - p).Unit * 8 + abre.Unit * math.min(6, abre.Magnitude * 1.6) end
	meta = Eventos.cuidar(p, meta)
	local d = plano(meta - p)
	if ahora - u.sitioDesde > 1 and d.Magnitude > 3 then
		u.lado = -u.lado
		u.rodea, u.sitio, u.sitioDesde = ahora + 0.9, p, ahora
	end
	if ahora < (u.rodea or 0) and d.Magnitude > 1 then
		d = d.Unit
		meta = p + (Vector3.new(-d.Z, 0, d.X) * u.lado + d * 0.25) * 9
	end
	u.hum:MoveTo(Eventos.cuidar(p, meta))
end

-- da vueltas cerca de "centro" en lugar de quedarse parada: escoge a dónde ir y cambia de idea cada par de segundos
local function rondar(u, centro, cerca, lejos)
	local ahora, p = os.clock(), u.raiz.Position
	if not u.paseoA or ahora > u.paseoHasta or plano(u.paseoA - p).Magnitude < 3 or plano(u.paseoA - centro).Magnitude > lejos + 4 then
		local d = plano(p - centro)
		local angulo = if d.Magnitude > 0.5 then math.atan2(d.Z, d.X) else rng:NextNumber(-3, 3)
		u.paseoA, u.paseoHasta = nil, ahora + rng:NextNumber(1.8, 3.2)
		for _ = 1, 5 do
			local a, r = angulo + rng:NextNumber(-1.6, 1.6), rng:NextNumber(cerca, lejos)
			local q = Vector3.new(centro.X + math.cos(a) * r, p.Y, centro.Z + math.sin(a) * r)
			if despejado(p, q - p) and not Eventos.cruza(p, q) then u.paseoA = q break end
		end
		if not u.paseoA then u.paseoA = Vector3.new(centro.X, p.Y, centro.Z) end
	end
	ir(u, u.paseoA)
end

-- La ruta va en plano, así que hay que cuidar la altura. Si le toca entrar a un nido y está arriba de la loma, regresa
-- a la boca (antes creía que ya estaba adentro y daba vueltas encima). Si cayó a la cueva, sale por la rampa
local function perdida(u)
	local p, n = u.raiz.Position, math.max(u.punto, 1)
	local r = Config.RAMPAS[1]
	local propio, ajeno = n <= 2, n >= #u.ruta - 1
	if propio or ajeno then
		local c = if propio then u.colonia else 3 - u.colonia
		local a, b = Config.punto(c, r.a[1], r.a[2], 0), Config.punto(c, r.b[1], r.b[2], 0)
		local s = math.clamp(plano(p - a):Dot((b - a).Unit) / (b - a).Magnitude, 0, 1)
		if p.Y > -r.a[3] * Config.BLOQUE * (1 - s) + 16 then
			u.punto, u.mejorD, u.progreso = if propio then 4 else #u.ruta - 3, nil, os.clock()
			return nil
		end
	elseif u.hondo then -- su camino va por la cueva: solo se corrige si le tocan los puntos de abajo y anda arriba
		local a, b = u.hondo[1], u.hondo[2]
		if n < a - 1 or n > b + 1 then
			if p.Y > -12 or plano(p).Magnitude > 60 then return nil end
			n = a -- quedó abajo con el turno de otro punto: retoma desde el más cercano
			for i = a, b do if plano(u.ruta[i] - p).Magnitude < plano(u.ruta[n] - p).Magnitude then n = i end end
			u.punto, u.mejorD, u.progreso = n, nil, os.clock()
			return nil
		end
		if n < a or n > b or p.Y < -20 then return nil end
		for _, q in { { u.ruta[a - 1], u.ruta[a] }, { u.ruta[b + 1], u.ruta[b] } } do
			local largo = q[2] - q[1]
			local s = math.clamp((p - q[1]):Dot(largo) / largo:Dot(largo), 0, 1)
			if plano(p - q[1] - largo * s).Magnitude < 13 and p.Y < 16 - 36 * s then return nil end -- va bajando por la rampa
		end
		local suLado = (p.X + p.Z) * (if u.colonia == 1 then -1 else 1) > 0
		u.punto, u.mejorD, u.progreso = if suLado then a - 1 else b + 1, nil, os.clock()
		return nil
	elseif p.Y < -12 and plano(p).Magnitude < 60 then
		local q = Config.RAMPAS[2]
		local mejor, menor
		for c = 1, 2 do
			local a, b = Config.punto(c, q.a[1], q.a[2], 0), Config.punto(c, q.b[1], q.b[2], 0)
			local m, dir = plano(p - a).Magnitude, plano(b - a).Unit
			local avance = plano(p - a):Dot(dir)
			-- al llegar al pie sube, y ya en la rampa sigue de frente. Antes, a 8 studs del pie se regresaba y no salía nunca
			local enRampa = avance > -2 and avance < plano(b - a).Magnitude + 4 and (plano(p - a) - dir * avance).Magnitude < 9
			if enRampa then m = 0 end
			if not menor or m < menor then menor, mejor = m, if enRampa or m < 6 then b else a end
		end
		u.subeCueva = mejor
	end
	-- una vez que va por la rampa sigue hasta arriba
	if u.subeCueva then
		if p.Y > -4 then u.subeCueva = nil end
		return u.subeCueva
	end
	return nil
end

-- qué tan fuerte es el grupo de cada lado alrededor de "u": forma y vida de quienes están cerca
local function fuerzas(u, distancia)
	local mias, suyas = 0, 0
	for _, otra in unidades do
		if not otra.forma or otra.cria or otra.lab ~= u.lab or otra.muerta or not otra.raiz.Parent or (otra.raiz.Position - u.raiz.Position).Magnitude > distancia then continue end
		local f = (0.6 + otra.forma * 0.55) * (0.3 + 0.7 * otra.hum.Health / otra.hum.MaxHealth)
		if otra.colonia == u.colonia then mias += f elseif not otra.escondida then suyas += f end
	end
	return mias, suyas
end
-- con ADN suficiente y sin nadie enfrente, crece ahí mismo, como una jugadora
local function crecer(u)
	local sigue = Config.FORMAS[u.forma + 1]
	if not sigue or (u.adn or 0) < sigue.costo or os.clock() < (u.golpeada or -9) + 3 then return end
	u.adn -= sigue.costo
	local vida, maxima = u.hum.Health, u.hum.MaxHealth
	Lab.vestirBot(u, u.especie.id, u.forma + 1)
	u.pasoPleno = u.f.velocidad
	ponerFuerza(u, u.fuerte)
	u.hum.Health = Config.vidaAlCrecer(vida, maxima, u.hum.MaxHealth)
	for _, x in Config.JUGABLES do if x.id == u.especie.id then u.nombre = "una " .. sigue.nombre:lower() .. " " .. (x.de or Config.minusculas(x.corto)) end end
end
-- bicho que le queda a la mano
local function presaCerca(u)
	local mejor, menor = nil, Config.BOT.presa
	for _, otra in unidades do
		if otra.tipo ~= "bicho" or otra.muerta or not otra.raiz.Parent or (otra.clase ~= "pulgon" and not ((otra.clase == "escarabajo" or otra.clase == "termita") and u.forma >= 2)) then continue end
		if otra == u.ignora and os.clock() < u.ignoraHasta then continue end
		local d = otra.raiz.Position - u.raiz.Position
		if d.Magnitude < menor and math.abs(d.Y) < 12 and despejado(u.raiz.Position, d) and not Eventos.cruza(u.raiz.Position, otra.raiz.Position) then mejor, menor = otra, d.Magnitude end
	end
	return mejor
end
-- a qué persona de su colonia acompaña: la que ande fuera del nido, cerca y con menos compañía
local function aQuienSigue(u)
	if u.asalto then return nil end
	local v = u.sigue
	local function sirve(j, lejos, hondo)
		return j and j.jugador and not j.muerta and j.raiz.Parent and j.lab == u.lab and j.raiz.Position.Y > hondo and (j.raiz.Position - u.raiz.Position).Magnitude < lejos and not Eventos.cruza(u.raiz.Position, j.raiz.Position)
	end
	-- se une de cerca y la suelta de lejos. Con el mismo límite para las dos cosas, se unía y se iba a cada rato
	if sirve(v, 120, -14) then return v end
	if v then u.sigue, u.solaHasta = nil, os.clock() + 10 end
	if u.raiz.Position.Y < -8 or os.clock() < (u.solaHasta or 0) then return nil end -- primero que salga del nido
	for _, j in unidades do
		if j.colonia ~= u.colonia or not sirve(j, 60, -4) then continue end
		local n = 0
		for _, otra in unidades do if otra.sigue == j and not otra.muerta then n += 1 end end
		if n < Config.BOT.escolta then u.sigue = j return j end
	end
	return nil
end
-- de vuelta a su camino después de acompañar a alguien: el punto de la ruta que le quede más cerca
local function retomar(u)
	local mejor, menor
	for n = 3, #u.ruta - 2 do
		if u.hondo and n >= u.hondo[1] and n <= u.hondo[2] and u.raiz.Position.Y > -12 then continue end -- ese va por abajo
		if Eventos.cruza(u.raiz.Position, u.ruta[n]) then continue end
		local d = plano(u.ruta[n] - u.raiz.Position).Magnitude
		if not menor or d < menor then mejor, menor = n, d end
	end
	if mejor then mejor = math.min(mejor + 1, #u.ruta - 2) end -- el que sigue: el más cercano podía quedar a sus espaldas
	if mejor then u.punto, u.mejorD, u.progreso = mejor, nil, os.clock() end
end

local function pensarBot(u)
	local B, ahora = Config.BOT, os.clock()
	local alcance = u.f.alcance
	local vida = u.hum.Health / u.hum.MaxHealth
	-- ya dentro del nido enemigo no hay regreso: pelea hasta el final
	if u.huye then u.huye = vida < B.sana else u.huye = vida < B.herida and u.punto < #u.ruta - 1 and not (u.asalto and u.punto > 4) end
	-- si las de enfrente son muchas más, se echa para atrás hasta juntarse con otras. En un nido ya no
	if ahora > (u.cuenta or 0) then
		u.cuenta = ahora + 0.6 + rng:NextNumber() * 0.4
		local mias, suyas = fuerzas(u, 45)
		if u.punto > 3 and u.punto < #u.ruta - 1 and suyas > mias * B.miedo and ahora > (u.valienteHasta or 0) then
			u.cautaHasta, u.valienteHasta = ahora + 4, ahora + 14 -- retrocede una vez y luego le entra: si no, iba y venía por el mismo tramo
		end
	end
	local cauta = ahora < (u.cautaHasta or 0)
	local blanco, dist = elegirBlanco(u)
	if not blanco then
		crecer(u)
		if Lab.apoyar(u) then u.progreso = ahora return end -- cura a las suyas aunque no haya pelea
	end
	-- a veces ve venir la habilidad y se quita de un paso. Solo a veces: si no, nadie le atinaría
	if blanco and blanco.forma and dist < 24 and (blanco.usando or 0) > ahora and blanco.usando ~= u.vioUsar then
		u.vioUsar = blanco.usando
		if rng:NextNumber() < B.esquiva then u.esquivaHasta = ahora + 0.5 end
	end
	if blanco and ahora < (u.esquivaHasta or 0) then
		local d = plano(u.raiz.Position - blanco.raiz.Position)
		d = if d.Magnitude > 0.1 then d.Unit else Vector3.xAxis
		u.progreso = ahora
		u.hum:MoveTo(u.raiz.Position + (Vector3.new(-d.Z, 0, d.X) * u.lado + d * 0.3) * 10)
		return
	end
	-- sin pelea a la vista, se come al bicho que le quede cerca
	if not blanco and not u.huye and not cauta and not u.asalto and u.punto >= 3 then
		blanco = presaCerca(u)
		if blanco then
			local _, d = separacion(u, blanco)
			dist = d.Magnitude - radio(blanco)
		end
	end
	if blanco ~= u.blanco then u.blanco, u.blancoDesde = blanco, ahora end
	if blanco and blanco.tipo ~= "bicho" and Lab.intentar(u, dist) then
		u.progreso, u.blancoDesde = ahora, ahora
		return
	end
	if blanco and dist < alcance * 0.8 then
		-- la tiene a tiro: muerde, aunque vaya de regreso
		u.progreso, u.blancoDesde = ahora, ahora
		local d = plano(blanco.raiz.Position - u.raiz.Position)
		if d.Magnitude < 0.1 then d = Vector3.xAxis end
		if ahora < u.proxima - 0.35 then
			-- entre mordida y mordida se abre y le busca la espalda, que es donde más duele
			local frente = plano(blanco.raiz.CFrame.LookVector)
			if blanco.tipo ~= "reina" then
				local uno, otro = CFrame.Angles(0, 0.8, 0) * -d.Unit, CFrame.Angles(0, -0.8, 0) * -d.Unit
				if math.abs(uno:Dot(frente) - otro:Dot(frente)) > 0.15 then u.lado = if uno:Dot(frente) < otro:Dot(frente) then 1 else -1 end
			end
			local cerca = math.max(radio(blanco) + 1, radio(blanco) + alcance * 0.8)
			u.hum:MoveTo(blanco.raiz.Position - CFrame.Angles(0, u.lado * 0.8, 0) * d.Unit * cerca)
		else
			u.hum:MoveTo(u.raiz.Position + d.Unit * 0.1)
			morderNPC(u, blanco, math.max(0.9, u.f.espera), alcance)
		end
		return
	end
	if blanco and not u.huye and not cauta then
		if ahora - u.blancoDesde > (if u.asalto and blanco.tipo ~= "reina" then B.prisa else B.cansancio) then
			u.ignora, u.ignoraHasta = blanco, ahora + 5 -- no la alcanza: sigue su camino
		else
			u.progreso, u.mejorD = ahora, nil
			-- si otra ya la tiene ocupada, le llega por un costado en vez de amontonarse
			local meta, d = blanco.raiz.Position, plano(u.raiz.Position - blanco.raiz.Position)
			meta += plano(blanco.raiz.AssemblyLinearVelocity) * math.clamp(dist / 40, 0, 0.6) -- hacia donde va, no a donde estaba
			-- las que atacan de lejos guardan distancia mientras tengan su habilidad por salir
			if u.especie.lejos and blanco.tipo ~= "bicho" and u.forma >= 2 and dist < u.especie.lejos * 0.6 and d.Magnitude > 0.1 and (u.esperas[1] or 0) < ahora + 2.5 and despejado(u.raiz.Position, d.Unit * 12) then
				u.hum:MoveTo(u.raiz.Position + d.Unit * 10)
				return
			end
			local ocupada = blanco.ultimo and blanco.ultimo ~= u and ahora - (blanco.golpes[blanco.ultimo] or -9) < 2
			if ocupada and dist < 18 and d.Magnitude > 0.1 then
				local costado = CFrame.Angles(0, u.lado * 1.2, 0) * d.Unit * (radio(blanco) + alcance * 0.6)
				if despejado(u.raiz.Position, meta + costado - u.raiz.Position) then meta += costado end
			end
			ir(u, meta)
			return
		end
	end
	local migaja = not u.huye and not cauta and u.punto >= 3 and Eventos.migajaPara(u)
	if migaja then
		u.progreso, u.mejorD = ahora, nil
		if Eventos.migajaCerca(u) then
			u.hum:MoveTo(u.raiz.Position)
			if ahora >= u.proxima and Lab.puedeMorder(u) then
				u.proxima = ahora + math.max(0.9, u.f.espera)
				senalMordida(u)
				Eventos.morderMigaja(u)
			end
			return
		end
		ir(u, migaja)
		return
	end
	-- la salida sigue tapada: ayuda a abrirla
	if u.punto <= 3 and Tierra.viva("salida" .. u.colonia) then
		u.progreso = ahora
		if Tierra.cerca(u.raiz, alcance, 1, false) then
			u.hum:MoveTo(u.raiz.Position)
			if ahora >= u.proxima then
				u.proxima = ahora + 0.9
				senalMordida(u)
				morderTierra(u)
			end
			return
		end
	end
	local ruta, reina = u.ruta, reinas[u.colonia]
	if u.punto >= 3 then ruta[1] = u.regresa end
	local rampa = perdida(u)
	if rampa then
		u.progreso, u.mejorD = ahora, nil
		ir(u, rampa)
		return
	end
	-- acompaña a una persona de su colonia: a los lados y un poco atrás, sin estorbarle
	local amiga = if u.guardia or u.huye or cauta or tocaDefender(u) then nil else aQuienSigue(u)
	if amiga then
		u.progreso, u.mejorD, u.acompana = ahora, nil, true
		-- la sigue desde donde venga, a unos pasos: un lugar fijo a su lado las hacía cruzarle por encima cada vez que volteaba
		local lado = plano(u.raiz.Position - amiga.raiz.Position)
		local lejos = lado.Magnitude
		lado = if lejos > 0.5 then lado.Unit else Vector3.new(u.lado, 0, 0)
		local cerca = radio(amiga) + radio(u) + 6
		-- si la persona está parada, ella ronda alrededor; si se tarda mucho, se va a lo suyo
		if plano(amiga.raiz.AssemblyLinearVelocity).Magnitude > 2 then u.amigaQuieta = nil else u.amigaQuieta = u.amigaQuieta or ahora end
		if u.amigaQuieta and ahora - u.amigaQuieta > 1.2 and lejos < cerca + 16 then
			if ahora - u.amigaQuieta > 14 then u.sigue, u.amigaQuieta, u.solaHasta = nil, nil, ahora + 20 end
			rondar(u, amiga.raiz.Position, cerca, cerca + 11)
			return
		end
		local otraCerca = false
		for _, otra in unidades do
			if otra ~= u and otra.sigue == amiga and not otra.muerta and otra.raiz.Parent and plano(otra.raiz.Position - u.raiz.Position).Magnitude < radio(u) + radio(otra) + 3 then otraCerca = true end
		end
		if lejos > cerca + 9 then ir(u, amiga.raiz.Position + lado * cerca)
		elseif lejos < cerca or otraCerca then ir(u, amiga.raiz.Position + CFrame.Angles(0, if otraCerca then u.lado * 0.7 else 0, 0) * lado * (cerca + 5))
		else u.hum:MoveTo(u.raiz.Position) end
		return
	elseif u.acompana then
		u.acompana = nil
		retomar(u)
	end
	-- "punto" es el lugar de la ruta al que va. De regreso la recorre al revés, hasta su reina
	local vuelve = u.guardia or u.huye or cauta or tocaDefender(u)
	if vuelve ~= (u.vuelve or false) then
		u.punto = math.clamp(u.punto + (if vuelve then -1 else 1), if vuelve then 0 else 1, #ruta)
		u.vuelve, u.mejorD, u.progreso, u.esperaHasta = vuelve, nil, ahora, nil
	end
	if u.punto < 1 and u.sale then -- acaba de nacer, quizá en la cría: primero sale de ese cuarto y luego entra a la sala
		u.progreso = ahora
		if plano(u.sale - u.raiz.Position).Magnitude < 5 then u.sale = if u.sale ~= u.regresa then u.regresa else nil end
		if u.sale then ir(u, u.sale) return end
	end
	if u.punto < 1 and u.guardia then
		u.progreso = ahora
		rondar(u, reina.raiz.Position, 12, 24)
		return
	end
	if u.punto < 1 then
		-- ya está en casa: da vueltas cuidando a la reina mientras se cura
		u.progreso = ahora
		local d = plano(u.raiz.Position - reina.raiz.Position)
		d = if d.Magnitude > 0.1 then d.Unit else Vector3.xAxis
		ir(u, reina.raiz.Position + CFrame.Angles(0, u.lado * 0.6, 0) * d * 17)
		return
	end
	local d = plano(ruta[u.punto] - u.raiz.Position)
	-- frente a su propio nido espera a otras y se van juntas, por el mismo camino
	if not vuelve and u.punto == 4 and not u.salio and d.Magnitude < (if u.juntaHasta then 28 else 7) then
		u.juntaHasta = u.juntaHasta or ahora + B.junta
		local juntas = {}
		for _, otra in unidades do
			if otra.tipo == "bot" and otra.colonia == u.colonia and otra.juntaHasta and not otra.muerta then table.insert(juntas, otra) end
		end
		if ahora < u.juntaHasta and #juntas < B.escuadra then
			u.progreso = ahora
			rondar(u, ruta[4], 4, 13)
			return
		end
		for _, otra in juntas do
			otra.salio, otra.juntaHasta, otra.mejorD, otra.progreso = true, nil, nil, ahora
			if otra ~= u then
				local primero = otra.ruta[1]
				otra.ruta, otra.hondo, otra.asalto = table.clone(u.ruta), u.hondo, u.asalto
				otra.ruta[1] = primero
			end
		end
	elseif u.punto < 4 then u.salio = nil elseif u.punto > 4 then u.juntaHasta = nil end
	-- frente al nido enemigo se junta con otras antes de entrar. Mientras ronda y busca pelea, no se queda parada
	if not vuelve and u.punto == #ruta - 3 and d.Magnitude < (if u.esperaHasta then 28 else 6) then
		u.esperaHasta = u.esperaHasta or ahora + B.espera * rng:NextNumber(0.6, 1)
		if ahora < u.esperaHasta and companeras(u, 40) < B.grupo then
			u.progreso = ahora
			rondar(u, ruta[u.punto], 5, 17)
			return
		end
		-- la que se decide se lleva a las que andaban rondando con ella
		for _, otra in unidades do
			if otra.tipo == "bot" and otra.colonia == u.colonia and (otra.esperaHasta or 0) > ahora and (otra.raiz.Position - u.raiz.Position).Magnitude < 40 then otra.esperaHasta = ahora end
		end
		u.punto += 1
		u.mejorD, u.progreso = nil, ahora
		d = plano(ruta[u.punto] - u.raiz.Position)
	end
	if d.Magnitude < 5 and (vuelve or u.punto < #ruta) then
		u.punto += if vuelve then -1 else 1
		u.mejorD = nil
		if u.punto < 1 then return end
		d = plano(ruta[u.punto] - u.raiz.Position)
	end
	if not u.mejorD or d.Magnitude < u.mejorD - 1.5 then
		u.mejorD = d.Magnitude
		u.progreso = os.clock()
	end
	ir(u, ruta[u.punto])
	local atorado = os.clock() - u.progreso
	if atorado > 15 then
		u.hum.Health = 0
	elseif Config.EXCAVAR and atorado > 3 and os.clock() > u.proxima and d.Magnitude > 1 then
		-- camino tapado: se abre paso mordiendo la tierra
		u.proxima = os.clock() + 0.5
		local idx = Mundo.indiceDe(u.raiz.Position + d.Unit * 5)
		if idx and Mundo.tipo(idx) ~= 0 then
			senalMordida(u)
			romper(idx, 1)
		end
	end
end

-- la jugadora más cercana que entró a la zona del bicho. A los bots no: siempre pasan por ahí
local function intrusa(u)
	local mejor, menor
	for _, otra in unidades do
		if otra.jugador and not otra.muerta and not otra.escondida and otra.hum.Health > 0 and otra.raiz.Parent then
			local d = otra.raiz.Position - u.raiz.Position
			local m = d.Magnitude - radio(otra)
			if m < (Config.BICHOS[u.clase].alerta or Config.ZONA_ALERTA) and (not menor or m < menor) and despejado(u.raiz.Position, d) then mejor, menor = otra, m end
		end
	end
	return mejor
end

local function pensarBicho(u)
	if u.marcha then Eventos.marchar(u) return end
	if u.sale then -- acaba de nacer: primero sale derecho de la boca
		if plano(u.sale - u.raiz.Position).Magnitude > 3 and os.clock() - u.nacio < 5 then u.hum:MoveTo(u.sale) return end
		u.nace, u.sale = u.sale, nil
	end
	local agresor, b = u.ultimo, Config.BICHOS[u.clase]
	local zona, alcance = b.persigue or Config.ZONA_PERSIGUE, b.alcance or 6
	local deCasa = plano(u.raiz.Position - u.casa).Magnitude
	-- mientras va del termitero a su casa, su zona es todo ese camino: si la muerden a medias, se defiende
	if u.nace and deCasa < Config.ZONA_PASEO then u.nace = nil end
	local function deZona(p)
		if not u.nace then return plano(p - u.casa).Magnitude end
		local ab = plano(u.casa - u.nace)
		return plano(p - u.nace - ab * math.clamp(plano(p - u.nace):Dot(ab) / math.max(ab:Dot(ab), 1), 0, 1)).Magnitude
	end
	local lejos = deZona(u.raiz.Position)
	-- sigue a quien lo mordió desde la última vez que se calmó, o a quien se acercó; y no sale de su zona
	if u.dano and not (agresor and not agresor.muerta and agresor.raiz.Parent and (u.golpes[agresor] or 0) > (u.calma or 0)) then agresor = intrusa(u) end
	if agresor and u.dano then
		if lejos < zona and deZona(agresor.raiz.Position) < zona + 10 then
			-- se para cuando su cabeza llega a la otra, y si la tiene encimada retrocede
			local d = plano(agresor.raiz.Position - u.raiz.Position)
			local casco = u.modelo:FindFirstChild("Casco")
			local tope = radio(agresor) + (if casco then casco.Size.Z / 2 - u.raiz.CFrame:PointToObjectSpace(casco.Position).Z else alcance - 3)
			local atras = if d.Magnitude > 0.1 then d.Unit else u.raiz.CFrame.LookVector
			u.hum:MoveTo(if d.Magnitude < tope - 1.5 then u.raiz.Position - atras * 5 elseif d.Magnitude < tope + 0.5 then u.raiz.Position else agresor.raiz.Position)
			if (agresor.raiz.Position - u.raiz.Position).Magnitude < alcance + radio(agresor) then
				if d.Magnitude > 0.1 then u.raiz.CFrame = CFrame.lookAt(u.raiz.Position, u.raiz.Position + d) end
				morderNPC(u, agresor, b.espera or 1, alcance)
			end
			return
		end
		u.calma, u.paseo = os.clock(), 0
	end
	if deCasa > Config.ZONA_PASEO + 4 then
		u.hum:MoveTo(u.casa)
	elseif os.clock() > (u.paseo or 0) then
		u.paseo = os.clock() + rng:NextNumber(3, 7)
		local z = Config.ZONA_PASEO * 0.7
		u.hum:MoveTo(u.casa + Vector3.new(rng:NextNumber(-z, z), 0, rng:NextNumber(-z, z)))
	end
end
-- la reina voltea hacia donde hay más enemigas juntas y solo muerde lo que tiene enfrente:
-- un grupo la puede distraer mientras otra le pega por atrás
local function pensarReina(u)
	local cerca = {}
	for _, otra in unidades do
		if otra.forma and otra.colonia ~= u.colonia and otra.hum.Health > 0 then
			local d = otra.raiz.Position - u.raiz.Position
			if d.Magnitude < Config.REINA_VISTA and math.abs(d.Y) < 14 and plano(d).Magnitude > 0.1 and despejado(u.raiz.Position, d) then
				table.insert(cerca, { u = otra, dir = plano(d).Unit, dist = plano(d).Magnitude })
			end
		end
	end
	u.mira = u.frente
	local mejor = 0
	for _, a in cerca do
		local cuantas, suma = 0, Vector3.zero
		for _, b in cerca do
			if a.dir:Dot(b.dir) > 0.7 then cuantas += 1 suma += b.dir end
		end
		cuantas += 1 - a.dist / 100 -- si empatan, gana el grupo más cercano
		if cuantas > mejor then mejor, u.mira = cuantas, suma.Unit end
	end
	if os.clock() < u.proxima then return end
	local enfrente = {}
	for _, a in cerca do
		if a.dist - radio(a.u) < 14 and Config.deFrente(u.raiz, a.dir * a.dist, 3, radio(a.u), false) then table.insert(enfrente, a.u) end
	end
	if #enfrente == 0 or not Lab.puedeMorder(u) then return end
	u.proxima = os.clock() + 1.8
	senalMordida(u)
	task.delay(Config.CIERRE, function() -- a todas las que tenía enfrente y no se alejaron, completo y sin empujarlas
		for _, otra in enfrente do
			if u.muerta or not jugando or not u.raiz.Parent then return end
			if otra.muerta or not otra.raiz.Parent or otra.lab ~= u.lab then continue end
			if (otra.raiz.Position - u.raiz.Position).Magnitude - radio(otra) > 16 then continue end
			Lab.danar(u, otra, Config.DANO_REINA, nil, { mordida = true, empuje = 0 })
		end
	end)
end
Eventos.iniciar({
	unidades = unidades, rayoSuelo = rayoSuelo, Aviso = Aviso, Lab = Lab, crearNPC = crearNPC, alMorir = alMorir, darADN = darADN,
	morder = morderNPC, Rompio = Rompio, despejado = despejado, radio = radio, rerutar = rerutar,
})
---------------------------------------------------------------- comida
local function crearComida()
	local p = Instance.new("Part")
	p.Name = "Comida"
	p.Shape = Enum.PartType.Ball
	p.Size = Vector3.one * 2.4
	p.Color = Color3.fromRGB(230, 70, 90)
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.Position = suelo(puntoSuperficie()) + Vector3.new(0, 1.2, 0)
	p.Parent = comidas
end

local function revisarComida(jugador, u)
	if jugador:GetAttribute("Carga") then
		if enNido(u.raiz.Position, u.colonia) then
			jugador:SetAttribute("Carga", false)
			local v = u.modelo:FindFirstChild("Cargada")
			if v then v:Destroy() end
			darADN(jugador, Config.ADN_COMIDA, "comida entregada")
			local reina = reinas[u.colonia]
			if reina and not reina.muerta then
				reina.hum.Health = math.min(reina.hum.MaxHealth, reina.hum.Health + 20)
			end
		end
		return
	end
	for _, c in comidas:GetChildren() do
		if (c.Position - u.raiz.Position).Magnitude < 3.5 + radio(u) then
			c:Destroy()
			jugador:SetAttribute("Carga", true)
			local s = u.modelo:GetAttribute("Escala")
			local v = Instance.new("Part")
			v.Name = "Cargada"
			v.Shape = Enum.PartType.Ball
			v.Size = Vector3.one * 2
			v.Color = Color3.fromRGB(230, 70, 90)
			v.CanCollide, v.CanQuery, v.Massless = false, false, true
			local w = Instance.new("Weld")
			w.Part0, w.Part1 = u.raiz, v
			w.C0 = CFrame.new(0, 1.6 * s + 0.6, -0.6 * s)
			w.Parent = v
			v.Parent = u.modelo
			Aviso:FireClient(jugador, "Llévala a tu hormiguero", Color3.fromRGB(255, 180, 190))
			task.delay(8, crearComida)
			return
		end
	end
end

---------------------------------------------------------------- votación del mapa que sigue (las tarjetas las dibuja Final.lua)
local Votacion = { mapas = nil, de = {} } -- de = [jugador] = 1, 2 o 3
function Votacion.contar()
	local votos = { 0, 0, 0 }
	for _, n in Votacion.de do votos[n] += 1 end
	for n, v in votos do RS:SetAttribute("Votos" .. n, v) end
	return votos
end
function Votacion.abrir()
	table.clear(Votacion.de)
	Votacion.mapas = Config.mapasAVotar(Config.MAPA, rng)
	Votacion.contar()
	RS:SetAttribute("Votacion", table.concat(Votacion.mapas, ","))
end
function Votacion.cerrar() -- el mapa que ganó, o nil si nadie votó
	local mapas = Votacion.mapas
	Votacion.mapas = nil
	local n = mapas and Config.masVotado(Votacion.contar(), rng)
	return n and mapas[n]
end
remotos.VotarMapa.OnServerEvent:Connect(function(jugador, n)
	if not Votacion.mapas or (n ~= 1 and n ~= 2 and n ~= 3) or not coloniaDe(jugador) then return end
	Votacion.de[jugador] = n -- se puede cambiar hasta que se acabe el tiempo
	Votacion.contar()
end)
Players.PlayerRemoving:Connect(function(jugador)
	if not Votacion.de[jugador] then return end
	Votacion.de[jugador] = nil
	if Votacion.mapas then Votacion.contar() end
end)

---------------------------------------------------------------- ronda
local fin = 0

-- caida: colonia de la reina que murió, o nil si se acabó el tiempo
function terminar(ganadora, motivo, caida)
	if not jugando then return end
	jugando = false
	if caida then -- todas quietas mientras se ve caer. nuevaRonda vuelve a crear a todas
		for _, u in unidades do
			if u.lab == "partida" and not u.prueba and u.raiz.Parent then u.raiz.Anchored = true end
		end
	end
	if caida then -- las últimas que la mordieron salen atrás de ella en la cinemática (CineReina)
		local ellas, golpes = {}, reinas[caida].golpes
		for _, u in unidades do
			u.modelo:SetAttribute("Remate", nil)
			if u.forma and u.colonia ~= caida and not u.muerta and os.clock() - (golpes[u] or -99) < Config.CINE_REINA.recientes then table.insert(ellas, u) end
		end
		table.sort(ellas, function(a, b) return golpes[a] > golpes[b] end)
		for n = 1, math.min(#ellas, Config.CINE_REINA.rematan) do ellas[n].modelo:SetAttribute("Remate", n) end
	end
	RS:SetAttribute("ReinaCaida", caida) -- antes que Fase: el cliente lo lee cuando cambia
	RS:SetAttribute("Premios", premios())
	Votacion.abrir()
	RS:SetAttribute("Fase", "fin")
	local c = Config.COLONIAS[ganadora]
	avisarTodos(if c then ("%s  GANA %s"):format(motivo, c.nombre:upper()) else "EMPATE", if c then c.brillo else Color3.new(1, 1, 1))
	RS:SetAttribute("Ganadora", ganadora)
	Progreso.termina(ganadora, coloniaDe)
end

-- suelta y borra la hormiga de la partida pasada (quedó anclada al caer la reina) antes de crear la nueva, igual que al renacer
local function estrenar(j)
	local vieja = j.Character
	j.Character = nil
	if vieja then vieja:Destroy() end
	local ok, e = xpcall(aparecer, function(m) return debug.traceback(tostring(m), 2) end, j)
	if not ok then
		pasos[j] = tostring(e)
		warn(("Ronda %d: falló al crear la hormiga de %s: %s"):format(ronda, j.Name, pasos[j]))
	end
end
-- seguro: quien siga sin hormiga viva a los pocos segundos de empezar la vuelve a recibir, una sola vez
local function revisarHormigas(r)
	if r ~= ronda or not jugando then return end
	for _, j in Players:GetPlayers() do
		if not coloniaDe(j) or eleccion[j] ~= nil then continue end -- eleccion: murió y está escogiendo
		local m = j.Character
		local u = m and unidades[m]
		if u and u.raiz.Parent and m:IsDescendantOf(workspace) and u.hum.Health > 0 then continue end
		warn(("Ronda %d: %s empezó sin hormiga (%s). Se vuelve a crear"):format(r, j.Name, pasos[j] or "nunca se intentó"))
		task.spawn(estrenar, j)
	end
end

-- una parte que truena se anota y lo demás sigue: ni la ronda se queda a medias ni se muere el reloj
local fallas = {} -- cada falla se avisa una sola vez por ronda
local function parte(nombre, f, ...)
	local ok, e = xpcall(f, function(m) return debug.traceback(tostring(m), 2) end, ...)
	if ok then return end
	local clave = ronda .. nombre .. tostring(e)
	if fallas[clave] then return end
	fallas[clave] = true
	warn(("Ronda %d: falló %s: %s"):format(ronda, nombre, tostring(e)))
end

-- empieza a contar la partida. Si hubo menú, suelta a quien esperaba
local function arrancar(r)
	if r ~= ronda then return end
	task.delay(Config.TIERRA_FLOJA.salida.maximo, function()
		if r ~= ronda then return end
		for c = 1, 2 do
			local rotos = Tierra.abrir("salida" .. c)
			for n = 1, math.min(6, #rotos) do Rompio:FireAllClients(rotos[n][1], rotos[n][2]) end
			for _, j in Players:GetPlayers() do
				if #rotos > 0 and j:GetAttribute("Colonia") == c then Aviso:FireClient(j, "¡Salida abierta!\nVe por la reina enemiga", Color3.new(1, 1, 1)) end
			end
		end
	end)
	parte("los bichos", poblar)
	fin = os.clock() + Config.DURACION_PARTIDA
	Progreso.empieza()
	esperando = false
	jugando = true
	RS:SetAttribute("Empieza", nil)
	RS:SetAttribute("Fase", "jugando")
	parte("soltar a todas", function()
		for _, u in unidades do
			if not u.espera then continue end
			u.espera = nil
			if not u.raiz.Parent then continue end
			u.progreso = os.clock()
			u.raiz.Anchored = false
			u.raiz:SetNetworkOwner(u.jugador)
		end
	end)
	task.delay(4, revisarHormigas, r)
	avisarTodos("¡Muerdan la tierra floja!\nAsí se abre la salida", Color3.fromRGB(255, 215, 120))
end

-- menu = segundos de menú antes de empezar, o nil para empezar de una vez
local function nuevaRonda(menu)
	ronda += 1
	esperando = menu ~= nil
	table.clear(fallas)
	bajas = { 0, 0 }
	table.clear(meritos)
	parte("limpiar", function()
		for _, u in unidades do
			if u.tipo ~= "jugador" then u.modelo:Destroy() end
		end
		vivos:ClearAllChildren()
		comidas:ClearAllChildren()
	end)
	table.clear(unidades)
	parte("limpiar el evento", Eventos.limpiar)
	parte("restaurar el mapa", Mundo.restaurar)
	-- los adornos se colocan con rayos: que terminen antes de tapar la salida
	for _, n in { "InteriorNidos", "Crias" } do workspace.Mapa:WaitForChild(n, 4) end
	parte("los hongos", Mundo.endurecerHongos)
	parte("la tierra floja", Tierra.armar, Equipos.gente(nil, menu ~= nil))
	parte("la reina 1", crearReina, 1)
	parte("la reina 2", crearReina, 2)
	if Config.COMIDA_ACTIVA then parte("la comida", function() for _ = 1, Config.COMIDAS do crearComida() end end) end
	parte("las bots", function()
		for c = 1, 2 do
			cupos[c], fuertes[c] = botsQueTocan(c), 0
			for i = 1, cupos[c] do
				task.delay(i * (if menu then 0.2 else 1.5), crearBot, c, ronda)
			end
		end
	end)
	RS:SetAttribute("Tiempo", Config.DURACION_PARTIDA)
	RS:SetAttribute("Ganadora", nil)
	RS:SetAttribute("ReinaCaida", nil)
	if menu then
		RS:SetAttribute("Empieza", workspace:GetServerTimeNow() + menu + 1) -- 1 de más: lo que tarda cada pantalla en destaparse
		task.delay(menu + 1, arrancar, ronda)
		RS:SetAttribute("Fase", "espera")
	else
		arrancar(ronda)
	end
	for _, j in Players:GetPlayers() do
		local marcador = j:FindFirstChild("leaderstats") -- quien va entrando en este instante todavía no lo tiene: nace en ceros
		if marcador then marcador.ADN.Value, marcador.Bajas.Value = 0, 0 end
		j:SetAttribute("ADN", 0)
		j:SetAttribute("Juntado", 0)
		j:SetAttribute("Tierra", 0)
		j:SetAttribute("Forma", if j:GetAttribute("Pruebas") then 2 else 1)
		eleccion[j] = nil
		if j:GetAttribute("Colonia") then task.spawn(estrenar, j) end
	end
end

-- quien se sale deja de contar en ese momento: su cuerpo no se queda de blanco y suelta a quien cargaba (o la sueltan)
Players.PlayerRemoving:Connect(function(jugador)
	for modelo, u in table.clone(unidades) do
		if u.jugador == jugador then
			u.muerta = true
			unidades[modelo] = nil
			modelo:Destroy() -- antes de soltar: así ya no le toca nada a quien se va
			Lab.soltarTodo(u)
		end
	end
end)
Players.PlayerAdded:Connect(entrar)
for _, j in Players:GetPlayers() do entrar(j) end
local conMenu = RS:GetAttribute("ConMenu") -- lo pone CambioMapa después de una votación
RS:SetAttribute("ConMenu", nil)
Grupos.iniciar(remotoGrupo, Aviso)
Grupos.reunir(function(j, c)
	if not escoger(j, c, j:GetAttribute("Especie")) then escogerCualquiera(j, c) end
end)
nuevaRonda(if conMenu then Config.MENU else nil)

-- los NPC trepan: si hay un cubo enfrente, suben
game:GetService("RunService").Heartbeat:Connect(function(dt)
	for _, u in unidades do
		if u.tipo == "reina" and u.raiz.Parent and u.hum.Health > 0 then
			local hacia = u.raiz.CFrame.LookVector
			local falta = math.atan2(hacia.Z * u.mira.X - hacia.X * u.mira.Z, hacia:Dot(u.mira))
			if math.abs(falta) > 0.02 then
				local tope = math.rad(Config.REINA_GIRO) * dt
				u.raiz.CFrame *= CFrame.Angles(0, math.clamp(falta, -tope, tope), 0)
			end
		end
		if (u.tipo == "bot" or u.tipo == "bicho" or (u.cria and u.lab == "partida" and not u.fija)) and u.raiz.Parent and u.hum.Health > 0 and u.hum.WalkSpeed > 0 and not Lab.fuera(u) then
			local dir = plano(u.hum.WalkToPoint - u.raiz.Position) -- con MoveTo, MoveDirection queda en cero
			if dir.Magnitude > 1 then
				local s = u.modelo:GetAttribute("Escala")
				local sube = Config.subida(u.raiz, dir, s, rayoSuelo)
				if sube then
					local v = u.raiz.AssemblyLinearVelocity
					u.raiz.AssemblyLinearVelocity = Vector3.new(v.X, sube, v.Z)
				end
			end
		end
	end
end)

-- cerebro de los NPC, 5 veces por segundo
task.spawn(function()
	while true do
		task.wait(0.2)
		if jugando then
			parte("el evento", Eventos.pensar)
			parte("la alarma", alarmar)
			for _, u in table.clone(unidades) do
				if not u.muerta and u.raiz.Parent and u.hum.Health > 0 then
					if u.forma then
						local si = Lab.A.tiene(u, "invisible") ~= nil or (os.clock() > (u.vistaHasta or 0) and Config.enPasto(u.raiz.Position))
						if si ~= u.escondida then
							u.escondida = si
							u.modelo:SetAttribute("Escondida", si)
						end
					end
					if u.lab == "partida" and not u.jugador and Lab.fuera(u) then continue end
					if u.tipo == "bot" and u.agarre then -- la traen cargando: muerde a quien la agarró
						u.progreso = os.clock()
						if u.agarre.de.raiz.Parent then morderNPC(u, u.agarre.de, math.max(0.9, u.f.espera), u.f.alcance) end
						continue
					end
					if u.tipo == "bot" then pensarBot(u)
					elseif u.tipo == "maniqui" then -- LAB: si una especie falla, que no deje sin cerebro a las bots de la partida
						local ok, e = pcall(Lab.pensar, u)
						if not ok then warn("LAB pensar: " .. tostring(e)) end
					elseif u.tipo == "bicho" then pensarBicho(u)
					elseif u.tipo == "reina" then pensarReina(u)
					elseif u.jugador and Config.COMIDA_ACTIVA then revisarComida(u.jugador, u) end
				end
			end
		end
	end
end)

local function segundo()
	if jugando then
		if soloPruebas() then fin += 1 end -- LAB: el reloj no corre
		local brinco = game:GetService("RunService"):IsStudio() and RS:GetAttribute("AdelantarReloj") -- solo en Studio: segundos que se salta el reloj, para no esperar al evento
		if brinco then
			fin -= brinco
			RS:SetAttribute("AdelantarReloj", nil)
		end
		local queda = math.max(0, math.ceil(fin - os.clock()))
		local antes = RS:GetAttribute("Tiempo") or 0
		RS:SetAttribute("Tiempo", queda)
		if antes > Config.REINA_FINAL.segundos and queda <= Config.REINA_FINAL.segundos then
			Aviso:FireAllClients("¡Últimos 5 minutos!\nADN x" .. Config.ADN_FINAL .. ", y las reinas pierden el doble de vida", Color3.fromRGB(255, 215, 90))
		end
		parte("el evento", Eventos.segundo, Config.DURACION_PARTIDA - queda)
		ajustarBots()
		-- ADN por seguir jugando: quien se queda atrás siempre puede remontar
		if math.ceil(antes / Config.ADN_CADA) > math.ceil(queda / Config.ADN_CADA) then -- así se paga aunque el reloj se brinque ese segundo
			for _, u in unidades do
				if u.jugador and not u.muerta then darADN(u.jugador, Config.ADN_TIEMPO) end
			end
		end
		for c = 1, 2 do RS:SetAttribute("Reina" .. c, reinas[c].hum.Health / Config.VIDA_REINA) end
		-- curarse dentro de tu propio nido, si nadie te ha pegado hace un rato
		for _, u in unidades do
			if u.jugador and u.forma >= 4 and os.clock() > (u.avisoEstrecho or 0) and Tierra.enEstrecho(u.raiz.Position) then
				u.avisoEstrecho = os.clock() + 6
				Aviso:FireClient(u.jugador, "Muy estrecho para una Supermajor", Color3.fromRGB(255, 180, 120))
			end
			if u.jugador and not u.prueba and not u.muerta then Progreso.segundo(u.jugador, u.especie.id) end
			if u.forma and u.lab == "partida" and not u.cria then
				local vida = u.hum.Health
				if vida < (u.vidaAntes or vida) - 0.01 then u.golpeada = os.clock() end -- venga de donde venga el golpe
				local calma = vida > 0 and vida < u.hum.MaxHealth and os.clock() - (u.golpeada or -99) > Config.CURA_ESPERA
				local cura = calma and enNido(u.raiz.Position, u.colonia)
				if cura or (calma and u.jugador) then u.hum.Health = math.min(u.hum.MaxHealth, vida + u.hum.MaxHealth * (if cura then Config.CURA else Config.CURA_AFUERA)) end -- afuera apenas
				u.vidaAntes = u.hum.Health
				if u.modelo:GetAttribute("Curando") ~= (cura or nil) then u.modelo:SetAttribute("Curando", cura or nil) end
			end
		end
		if queda == 0 then
			local a, b = reinas[1].hum.Health, reinas[2].hum.Health
			if a == b then a, b = bajas[1], bajas[2] end
			terminar(if a == b then 0 elseif a > b then 1 else 2, "Se acabó el tiempo.")
		end
	else
		for c = 1, 2 do RS:SetAttribute("Reina" .. c, math.max(0, reinas[c].hum.Health) / Config.VIDA_REINA) end
		if esperando then parte("las bots", ajustarBots) return end -- "arrancar" empieza la partida
		if RS:GetAttribute("ReinaCaida") then task.wait(Config.CINE_REINA.dura) end
		for n = Config.ENTRE_PARTIDAS, 1, -1 do
			RS:SetAttribute("Siguiente", n)
			task.wait(1)
		end
		RS:SetAttribute("Siguiente", nil)
		local mapa = Votacion.cerrar() or (Config.MENU > 0 and Config.MAPA or nil) -- sin votos se repite el mapa, también con su menú
		local cambio = mapa and script.Parent:FindFirstChild("CambioMapa")
		if cambio then
			cambio.CambiarA:Fire(mapa)
			task.wait(3) -- CambioMapa borra este script de inmediato y arranca otro. Si sigue aquí es que no pudo: se repite el mapa
			warn("No se pudo cambiar a " .. mapa .. ": se repite el mapa")
		end
		nuevaRonda()
	end
end
while true do
	task.wait(1)
	parte("el reloj", segundo)
end
