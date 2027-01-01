-- ModuleScript en ReplicatedStorage. El cliente llama a Sonidos.tocar y, en cada cuadro, a Sonidos.ambiente.
local Debris = game:GetService("Debris")
local SoundService = game:GetService("SoundService")
local azar = Random.new()
local MAX_POR_EFECTO = 4
local GENERAL = 0.6 -- volumen de todo el juego: 1 es como vienen los números de abajo

-- "ids": catálogo de audio de Roblox, de ProSoundEffects y APMOfficial (gratis para usar en juegos de Roblox).
-- "archivo": content-sounds.zip del cliente oficial de Roblox.
-- PINZAS: "Crab Claw Smaller Snaps Plasticky". Solo esta: las otras de la serie sonaban a muchas mordidas.
local PINZAS = { 9113957831 }
local TAMBORES = { 1840000986 } -- "Gauntlet": golpe de tambores tribales
local efectos = {
	morder = { ids = PINZAS, volumen = 0.35, tono = 1 },
	morderOtra = { ids = PINZAS, volumen = 0.15, tono = 0.9 }, -- las demás hormigas, más bajito
	golpe = { archivo = "action_jump_land.mp3", volumen = 1, tono = 0.78 },
	herida = { archivo = "action_jump_land.mp3", volumen = 1.3, tono = 0.55 }, -- te pegaron a ti: más grave
	muerte = { ids = { 9113660777 }, volumen = 1.6, tono = 0.85 }, -- crujido de caparazón
	caida = { archivo = "action_jump_land.mp3", volumen = 0.7, tono = 0.7 }, -- el cuerpo toca el piso después del saltito
	aguijon = { ids = PINZAS, volumen = 0.5, tono = 1.7 }, -- piquete: más agudo que la mordida
	espada = { ids = { 9119076600 }, volumen = 0.9, tono = 1, desde = 0.09, listo = true }, -- "Shing Ringy 2", como al desenfundar: piquete de la hormiga de fuego, desde que saca el aguijón
	siseo = { ids = { 9120049675, 9120049821 }, volumen = 0.8, tono = 1.35 }, -- araña
	alas = { ids = { 9113974245 }, volumen = 2.5, tono = 0.9 }, -- escarabajos; la grabación viene muy bajita
	adn = { ids = { 9119668978 }, volumen = 0.22, tono = 1.5 },
	cavar = { archivo = "action_get_up.mp3", volumen = 0.8, tono = 1.6 },
	paso = { ids = { 9118770616 }, volumen = 0.05, tono = 2.4 }, -- tus patas en la tierra
	romper = { ids = { 9118770616 }, volumen = 0.5, tono = 1.25 }, -- arena que cae
	cruje = { ids = { 9113660777 }, volumen = 1.1, tono = 0.42 }, -- madera de la presa: el mismo crujido, muy grave
	desplome = { ids = { 9114658416 }, volumen = 0.7, tono = 0.85 }, -- derrumbe de grava
	poner = { archivo = "action_jump_land.mp3", volumen = 0.75, tono = 1.36 },
	evolucionar = { archivo = "volume_slider.ogg", volumen = 0.4, notas = { 1.2, 1.5, 1.9 } },
	reina = { ids = TAMBORES, volumen = 1, tono = 1.4, exacto = true }, -- cae una reina: los tambores como en la columna de la Matabele, para todos y en todo el mapa (lo pidió yona; antes era un piano)
	inicio = { ids = TAMBORES, volumen = 0.45, tono = 1 },
	alerta = { ids = TAMBORES, volumen = 0.55, tono = 1.25 },
	rugido = { ids = { 9116302309 }, volumen = 1.4, tono = 1.25 }, -- "Lion Roar Short Blast Attack Angry Sharp 1": el grito de caza de la Legionaria
	aviso = { archivo = "volume_slider.ogg", volumen = 0.45, tono = 0.76 },
	victoria = { ids = { 1835295052 }, volumen = 0.5, tono = 1, exacto = true }, -- "Forging The Army"
	-- "perdiste" de videojuego, compuesto aquí: la nota limpia (un sol) de las evoluciones, en do menor. Baja cuatro pasos y se apaga en tres.
	-- { segundo, semitonos desde ese sol, volumen }: melodía, segunda voz y bajo
	derrota = { archivo = "volume_slider.ogg", volumen = 1.5, melodia = {
		{ 0, 5, 1 }, { 0, -4, 0.55 }, { 0, -19, 0.9 },
		{ 0.34, 3, 1 }, { 0.34, -5, 0.55 }, { 0.34, -21, 0.9 },
		{ 0.68, 1, 1 }, { 0.68, -7, 0.55 }, { 0.68, -23, 0.9 },
		{ 1.02, 0, 1 }, { 1.02, -8, 0.55 }, { 1.02, -24, 0.9 },
		{ 1.62, -4, 1 }, { 1.62, -19, 0.7 }, { 2.04, -5, 0.9 }, { 2.04, -24, 0.7 },
		{ 2.56, -7, 1 }, { 2.56, -12, 0.6 }, { 2.56, -16, 0.6 }, { 2.56, -19, 1 }, { 2.9, -31, 0.9 },
	} },
}

local Sonidos = {}
local activos = {}

-- una melodía con una sola grabación, más aguda o más grave en cada nota, y con eco para que se quede sonando
local grupo
local function melodia(efecto)
	if not grupo then
		grupo = Instance.new("SoundGroup")
		grupo.Name, grupo.Volume = "Melodia", 1
		local eco, sala = Instance.new("EchoSoundEffect"), Instance.new("ReverbSoundEffect")
		eco.Delay, eco.Feedback, eco.DryLevel, eco.WetLevel = 0.17, 0.35, 0, -11
		sala.DecayTime, sala.DryLevel, sala.WetLevel = 2.6, 0, -8
		eco.Parent, sala.Parent, grupo.Parent = grupo, grupo, SoundService
	end
	for _, n in efecto.melodia do
		task.delay(n[1], function()
			local s = Instance.new("Sound")
			s.Name, s.SoundId, s.SoundGroup = "Nota", "rbxasset://sounds/" .. efecto.archivo, grupo
			s.Volume, s.PlaybackSpeed, s.Parent = efecto.volumen * n[3] * GENERAL, 2 ^ (n[2] / 12), SoundService
			s:Play()
			Debris:AddItem(s, 6)
		end)
	end
end

-- Sin destino se oye en todo el cliente. Para audio 3D se acepta una
-- BasePart, un Attachment o la posición Vector3 de un cubo ya destruido.
-- sube: segundos que tarda en llegar a su volumen
function Sonidos.tocar(nombre, donde, tono, sube)
	local efecto = efectos[nombre]
	if not efecto then return end
	if efecto.melodia then melodia(efecto) return end
	if efecto.notas and not tono then
		for i, n in efecto.notas do task.delay((i - 1) * 0.12, Sonidos.tocar, nombre, donde, n) end
		return
	end

	local punto
	if typeof(donde) == "Vector3" then
		punto = Instance.new("Attachment")
		punto.Parent = workspace.Terrain
		punto.WorldPosition = donde
		donde = punto
	elseif donde ~= nil and (typeof(donde) ~= "Instance" or not (donde:IsA("BasePart") or donde:IsA("Attachment"))) then
		return
	end

	local sonido = Instance.new("Sound")
	sonido.Name = nombre
	sonido.SoundId = if efecto.ids then "rbxassetid://" .. efecto.ids[azar:NextInteger(1, #efecto.ids)] else "rbxasset://sounds/" .. efecto.archivo
	sonido.Volume = efecto.volumen * GENERAL
	sonido.PlaybackSpeed = (tono or efecto.tono) * (if efecto.exacto or tono then 1 else azar:NextNumber(0.96, 1.04))
	sonido.RollOffMinDistance = 15
	sonido.RollOffMaxDistance = 120
	sonido.Parent = donde or SoundService

	-- Solo destruimos objetos propios. Una ráfaga de mordidas no corta una alerta.
	local objeto = punto or sonido
	local lista = activos[nombre] or {}
	activos[nombre] = lista
	if #lista >= MAX_POR_EFECTO then
		table.remove(lista, 1):Destroy()
	end
	table.insert(lista, objeto)
	objeto.Destroying:Once(function()
		local i = table.find(lista, objeto)
		if i then table.remove(lista, i) end
	end)
	sonido.Ended:Once(function() objeto:Destroy() end)
	Debris:AddItem(objeto, efecto.dura or if efecto.exacto then 14 else 5) -- Respaldo si el audio no carga o no emite Ended.
	if efecto.desde then sonido.TimePosition = efecto.desde end -- segundos de silencio que trae la grabación al inicio
	sonido:Play()
	if sube then
		sonido.Volume = 0
		game:GetService("TweenService"):Create(sonido, TweenInfo.new(sube, Enum.EasingStyle.Linear), { Volume = efecto.volumen * GENERAL }):Play()
	end
end

---------------------------------------------------------------- ambiente: selva arriba, viento abajo, y tus pasos
local function continuo(nombre, id)
	local s = Instance.new("Sound")
	s.Name, s.SoundId = nombre, "rbxassetid://" .. id
	s.Looped, s.Volume = true, 0
	s.Parent = SoundService
	s:Play()
	return s
end
local selva, cueva, silbido
local camino = 0

-- música de fondo: una canción tras otra, del catálogo oficial de APM. Se calla al terminar la partida
local CANCIONES = { 9043371780, 9042816010 } -- "Race to the Artifact (Perc)" y "Danger Zone": tambores de batalla, sin melodía que canse
local VOLUMEN_MUSICA = 0.26 -- de fondo: por debajo de mordidas y pasos
local MENU = 9046485523 -- "Preparing the Burrow" (APM): suena mientras eliges colonia. 0 = sin canción
local VOLUMEN_MENU = 0.32
-- últimos minutos (Config.REINA_FINAL.segundos): la misma canción sube de a poco. De normal a lo más intenso
local FINAL = {
	tarda = 25, -- segundos que tarda en subir
	guarda = 0.25, ultimo = 60, -- parte de la subida que se guarda para el último tramo, y segundos que dura ese tramo
	volumen = 1.6, rapidez = 1.12, -- veces
	graves = 6, agudos = 3, aprieta = 5, -- decibeles de más, y qué tan parejo y macizo pega el tambor (1 = nada)
}
local musica, cual = nil, 0
local fuerza, ecualiza, comprime = 0, nil, nil
local function intensidad(dt)
	local RS = game.ReplicatedStorage
	local queda, desde = RS:GetAttribute("Tiempo"), require(RS.Config).REINA_FINAL.segundos
	if RS:GetAttribute("Fase") == "fin" then return end -- se va apagando tal como iba
	local meta = 0
	if queda and queda <= desde then meta = 1 - FINAL.guarda * math.clamp(queda / FINAL.ultimo, 0, 1) end
	fuerza = if meta == 0 then 0 else math.min(meta, fuerza + dt / FINAL.tarda)
	musica.PlaybackSpeed = 1 + (FINAL.rapidez - 1) * fuerza
	ecualiza.LowGain, ecualiza.HighGain = FINAL.graves * fuerza, FINAL.agudos * fuerza
	comprime.Ratio = 1 + (FINAL.aprieta - 1) * fuerza
	ecualiza.Enabled, comprime.Enabled = fuerza > 0, fuerza > 0
end
local function musicalizar(k, dt)
	if not musica then
		musica = Instance.new("Sound")
		musica.Name, musica.Volume = "Musica", 0
		musica.Parent = SoundService
		ecualiza, comprime = Instance.new("EqualizerSoundEffect"), Instance.new("CompressorSoundEffect")
		ecualiza.LowGain, ecualiza.MidGain, ecualiza.HighGain, ecualiza.Priority = 0, 0, 0, 1
		comprime.Threshold, comprime.Attack, comprime.Release, comprime.GainMakeup, comprime.Ratio = -24, 0.02, 0.15, 0, 1
		ecualiza.Enabled, comprime.Enabled = false, false
		ecualiza.Parent, comprime.Parent = musica, musica
		local function otra()
			cual = cual % #CANCIONES + 1
			musica.SoundId = "rbxassetid://" .. CANCIONES[cual]
			musica.TimePosition = 0
			musica:Play()
		end
		musica.Ended:Connect(otra)
		otra()
	end
	intensidad(dt)
	local meta = if game.ReplicatedStorage:GetAttribute("Fase") == "fin" then 0 else VOLUMEN_MUSICA * GENERAL * (1 + (FINAL.volumen - 1) * fuerza)
	musica.Volume += (meta - musica.Volume) * k
end

-- de golpe, sin irse apagando: cuando muere una reina
function Sonidos.cortarMusica() if musica then musica.Volume = 0 end end

-- canción del menú, en ciclo. "quitar" la baja poco a poco mientras entra la de la partida
function Sonidos.menu()
	if MENU == 0 then return function() end end
	local s = Instance.new("Sound")
	s.Name, s.SoundId, s.Looped, s.Volume = "MusicaMenu", "rbxassetid://" .. MENU, true, 0
	s.Parent = SoundService
	s:Play()
	local TweenService = game:GetService("TweenService")
	TweenService:Create(s, TweenInfo.new(1.5), { Volume = VOLUMEN_MENU * GENERAL }):Play()
	return function()
		TweenService:Create(s, TweenInfo.new(2), { Volume = 0 }):Play()
		Debris:AddItem(s, 2.1)
	end
end

-- rapidez: 0 si la hormiga está quieta. escala: las grandes pisan más grave
function Sonidos.ambiente(dt, altura, rapidez, escala)
	if not selva then
		selva, cueva = continuo("Selva", 9112749076), continuo("Cueva", 9118747524)
		if require(game.ReplicatedStorage.Config).EVENTO == "arena" then silbido = continuo("Silbido", 9118747524) end -- el mismo viento, más agudo, encima del grave
	end
	local k = 1 - math.exp(-dt * 2.5)
	musicalizar(k, dt)
	local afuera = math.clamp((altura + 14) / 12, 0, 1)
	selva.Volume += ((0.05 + 0.5 * afuera) * GENERAL - selva.Volume) * k
	-- tormenta de arena ("Viento") y crecida del río ("Rugido"), de 0 a 1: los pone EventoCliente. El mismo viento, fuerte y por ráfagas
	local L, t = game:GetService("Lighting"), os.clock()
	local viento, rugido = L:GetAttribute("Viento") or 0, L:GetAttribute("Rugido") or 0
	local rafaga = 0.5 + 0.3 * math.sin(t * 1.7) + 0.2 * math.sin(t * 4.1 + 1)
	cueva.Volume += ((0.1 * (1 - afuera) + viento * (1.1 + 0.9 * rafaga) + 1.6 * rugido) * GENERAL - cueva.Volume) * math.min(1, k * 2)
	cueva.PlaybackSpeed = 1 + viento * (0.25 * rafaga - 0.05) - 0.35 * rugido
	if silbido then
		silbido.Volume += (viento * (0.25 + 1.1 * rafaga) * GENERAL - silbido.Volume) * math.min(1, k * 3)
		silbido.PlaybackSpeed = 1.5 + 0.35 * rafaga
	end
	camino += rapidez * dt
	if camino > 7 * escala then
		camino = 0
		Sonidos.tocar("paso", nil, azar:NextNumber(2, 2.8) / math.sqrt(escala))
	end
end

-- cargar todo al entrar, para que el primer uso ya suene
task.spawn(function()
	local lista = {}
	for _, e in efectos do
		for _, id in e.ids or {} do
			local s = Instance.new("Sound")
			s.SoundId = "rbxassetid://" .. id
			if e.listo then s.Name, s.Volume, s.Parent = "Listo", 0, SoundService end -- guardado: si no, Roblox lo suelta y al volver a usarlo tarda 0.28 s
			table.insert(lista, s)
		end
	end
	pcall(function() game:GetService("ContentProvider"):PreloadAsync(lista) end)
end)

return Sonidos
