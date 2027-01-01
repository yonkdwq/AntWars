-- LABORATORIO (se puede borrar entero). ModuleScript en ServerScriptService.
-- Zona de pruebas: arena, muñecos, especies y sus habilidades. También mueve las especies de la
-- partida normal. u.lab dice de cuál es cada una: true = zona de pruebas, "partida" = la partida. Nunca se tocan entre sí.
-- Las especies viven en src/lab/especies y usan la tabla A de aquí. Guía: src/lab/LEEME.md
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(RS.Config)
local Cuerpos = require(script.Parent.Cuerpos)
local Vestidor = require(script.Parent.Vestidor)

local Lab, A = {}, {}
Lab.A = A
local P -- lo que presta Servidor
local Pide, Fx, Mover
local rng = Random.new()
local C = Config.PRUEBAS.centro
local zona, museo
local rivalPelea = false
local rivalEspecie, rivalForma = "Solenopsis", 2
local batalla = 0

-- números compartidos por todas las especies: se ajustan aquí
local AJUSTES = {
	inmunidad = 4, -- segundos sin que nadie te vuelva a controlar (paralizar, enredar, agarrar, aventar) después de una vez
	danoReina = 0.3, -- parte del daño de las habilidades que le entra a la reina
	zonaReina = 32, -- studs alrededor de una reina donde no se puede poner nada
	clicsPorSegundo = 5, -- los que cuentan para zafarse: picar más rápido no ayuda (ni un autoclic)
	clicsBot = 3, -- los que da por segundo una hormiga sin jugadora
}

---------------------------------------------------------------- especies
local Especies, orden = {}, {}
Lab.Especies = Especies
for _, m in RS:WaitForChild("Especies"):GetChildren() do
	local ok, e = pcall(require, m)
	if ok and type(e) == "table" then
		e.id = m.Name
		Especies[m.Name] = e
		table.insert(orden, m.Name)
	else
		warn("LAB: no cargó la especie " .. m.Name .. ": " .. tostring(e))
	end
end
local EN_JUEGO = Config.PRUEBAS.enJuego
table.sort(orden, function(a, b) -- primero las que sí están en el juego; en cada grupo, por rol
	local x, y = Especies[a], Especies[b]
	if (EN_JUEGO[a] or false) ~= (EN_JUEGO[b] or false) then return EN_JUEGO[a] == true end
	return if x.rol == y.rol then a < b else x.rol < y.rol
end)
local deJuego = {} -- solo las que sí están, para la batalla al azar
for _, id in orden do if EN_JUEGO[id] then table.insert(deJuego, id) end end

-- números de una especie en una forma: los del juego multiplicados por sus "stats"
local function ficha(e, forma)
	local f, s = Config.FORMAS[forma], e.stats or {}
	local r = {}
	for k, v in f do r[k] = v end
	for _, k in { "vida", "dano", "velocidad", "espera", "alcance", "escala" } do
		if s[k] then r[k] = f[k] * s[k] end
	end
	r.vida, r.area = math.round(r.vida), e.area -- area: su mordida agarra a varias (Config.DANO_AREA)
	for k, v in (e.formas and e.formas[forma]) or {} do r[k] = v end
	return r
end
Lab.ficha = ficha

---------------------------------------------------------------- consultas
local function ahora() return os.clock() end
local PLANO = Vector3.new(1, 0, 1)
function A.viva(u) return u ~= nil and not u.muerta and u.raiz.Parent ~= nil and u.hum.Health > 0 end
function A.radio(u) return 1.6 * (u.modelo:GetAttribute("Escala") or 1) end
function A.escala(u) return u.modelo:GetAttribute("Escala") or 1 end
function A.pos(u) return u.raiz.Position end
function A.mira(u)
	if u.fijo and ahora() < u.fijo.hasta then return u.fijo.dir end -- se aventó: cuenta hacia donde salió
	local d = u.raiz.CFrame.LookVector * PLANO
	return if d.Magnitude > 0.01 then d.Unit else Vector3.zAxis
end
function A.plano(v) return v * PLANO end
function A.suelo(p)
	-- bajo tierra hay techo: se busca el piso desde abajo de él, no desde la superficie
	local techo = workspace:Raycast(p + Vector3.new(0, 0.5, 0), Vector3.new(0, 25, 0), P.rayoSuelo)
	local desde = if techo then techo.Position - Vector3.new(0, 0.2, 0) else p + Vector3.new(0, 25, 0)
	local t = workspace:Raycast(desde, Vector3.new(0, -80, 0), P.rayoSuelo)
	return if t then t.Position else p
end
function A.pies(u)
	local t = workspace:Raycast(u.raiz.Position, Vector3.new(0, -40, 0), P.rayoSuelo)
	return if t then t.Position else u.raiz.Position - Vector3.new(0, 2 * A.escala(u), 0)
end
function A.frente(u, dist, lado)
	local m = A.mira(u)
	return A.suelo(u.raiz.Position + m * dist + Vector3.new(-m.Z, 0, m.X) * (lado or 0))
end
A.azar = rng

local function buscar(u, pos, radio, mismas, yo)
	local lista = {}
	-- lo que pasa junto a su cuerpo se mide desde el cuerpo: si no, un golpe que empieza un poco adelante brincaba paredes delgadas
	local ojo = if (pos - u.raiz.Position).Magnitude < 8 * (u.f.escala or 1) then u.raiz.Position else pos
	for _, v in P.unidades do
		if v.lab == u.lab and (v.colonia == u.colonia) == mismas and (yo or v ~= u) and A.viva(v) and not v.adorno then
			local d = (v.raiz.Position - pos) * Vector3.new(1, 0.6, 1)
			local dist = d.Magnitude - A.radio(v) * 0.8
			-- en la partida hay paredes y pisos: nada los atraviesa
			local libre = dist < radio and (u.lab == true or v == u or (v.raiz.Position - ojo).Magnitude < 4 or not workspace:Raycast(ojo + Vector3.new(0, 1.5, 0), v.raiz.Position - ojo - Vector3.new(0, 1.5, 0), P.rayoSuelo))
			if libre then table.insert(lista, { v, dist }) end
		end
	end
	table.sort(lista, function(a, b) return a[2] < b[2] end)
	local r = {}
	for i, x in lista do r[i] = x[1] end
	return r
end
-- enemigas / aliadas a menos de "radio" de "pos", de la más cercana a la más lejana
function A.enemigos(u, pos, radio) return buscar(u, pos, radio, false) end
function A.aliadas(u, pos, radio, conmigo) return buscar(u, pos, radio, true, conmigo) end
-- enemigas dentro de un abanico al frente. grados = apertura total
function A.enCono(u, alcance, grados)
	local r, m, cos = {}, A.mira(u), math.cos(math.rad(grados / 2))
	for _, v in A.enemigos(u, u.raiz.Position, alcance) do
		local d = (v.raiz.Position - u.raiz.Position) * PLANO
		if d.Magnitude < A.radio(v) + A.radio(u) * 0.6 or d.Unit:Dot(m) > cos then table.insert(r, v) end
	end
	return r
end
-- enemigas que tocas con la cabeza, de la más cercana a la más lejana. Mide de cuerpo a cuerpo: entre centros,
-- dos grandes de frente chocaban antes de "alcanzarse" y el golpe nunca entraba
function A.topa(u, margen)
	local casco = u.modelo:FindFirstChild("Casco")
	local hocico = if casco then casco.Size.Z / 2 - u.raiz.CFrame:PointToObjectSpace(casco.Position).Z else A.radio(u)
	local pos, m, lista = A.pos(u), A.mira(u), {}
	for _, v in A.enemigos(u, pos, hocico + margen + 40) do
		local suyo, dist = v.modelo:FindFirstChild("Casco"), math.huge
		for _, k in { 0.4, 0.7, 1 } do
			local p = pos + m * hocico * k
			local cerca = A.pos(v)
			if suyo then
				local q, t = suyo.CFrame:PointToObjectSpace(p), suyo.Size / 2
				cerca = suyo.CFrame:PointToWorldSpace(Vector3.new(math.clamp(q.X, -t.X, t.X), math.clamp(q.Y, -t.Y, t.Y), math.clamp(q.Z, -t.Z, t.Z)))
			end
			local d = (cerca - p).Magnitude - (if suyo then 0 else A.radio(v))
			dist = math.min(dist, d)
		end
		if dist < margen then table.insert(lista, { v, dist }) end
	end
	table.sort(lista, function(a, b) return a[2] < b[2] end)
	for i, x in lista do lista[i] = x[1] end
	return lista
end
-- enemigas dentro de una franja recta al frente
function A.enLinea(u, largo, ancho)
	local r, m = {}, A.mira(u)
	for _, v in A.enemigos(u, u.raiz.Position, largo) do
		local d = (v.raiz.Position - u.raiz.Position) * PLANO
		local avance = d:Dot(m)
		if avance > -A.radio(v) and (d - m * avance).Magnitude < ancho / 2 + A.radio(v) * 0.8 then table.insert(r, v) end
	end
	return r
end
-- la mejor enemiga al frente (o cualquiera cercana si está pegada). Sirve para que apuntar sea fácil en celular
function A.objetivo(u, alcance, grados)
	if u.blanco and A.viva(u.blanco) and (u.blanco.raiz.Position - u.raiz.Position).Magnitude - A.radio(u.blanco) < alcance then return u.blanco end
	return A.enCono(u, alcance, grados or 100)[1]
end
-- punto donde cae algo lanzado: la enemiga que tengas enfrente, o "alcance" hacia adelante
function A.punto(u, alcance, grados)
	local v = A.objetivo(u, alcance, grados or 70)
	return if v then A.suelo(v.raiz.Position) else A.frente(u, alcance * 0.8)
end
function A.mirar(u, hacia)
	if u.jugador then return end -- la persona apunta sola
	local d = (hacia - u.raiz.Position) * PLANO
	if d.Magnitude > 0.2 then u.raiz.CFrame = CFrame.lookAt(u.raiz.Position, u.raiz.Position + d) end
end

---------------------------------------------------------------- estados
-- duro: no se mueve. Después de uno, nadie le puede poner otro durante AJUSTES.inmunidad
local DUROS = { paralizada = true, aturdida = true, enredada = true, agarrada = true }
local MALOS = { paralizada = true, aturdida = true, enredada = true, agarrada = true, ardor = true, lenta = true, veneno = true, acido = true, sangrado = true, marcada = true, debil = true, silenciada = true }
local TICS = { veneno = "VENENO", acido = "ÁCIDO", sangrado = "SANGRE", ardor = "ARDE" }
A.MALOS = MALOS

local function valor(u, n)
	local e = u.estados and u.estados[n]
	return if e and ahora() < e.hasta then e.valor or 1 else nil
end
function A.tiene(u, n) return valor(u, n) end
-- no la mueve nadie: la reina, los pulgones y quien trae "firme"
local function quieta(u) return u.fija or valor(u, "firme") ~= nil end
-- true si algo que viene de "desde" choca con su puerta (Cephalotes): ni daña ni controla
local function tapada(u, desde)
	if not valor(u, "puerta") then return false end
	local d = (desde - u.raiz.Position) * PLANO
	return d.Magnitude < 0.1 or d.Unit:Dot(A.mira(u)) > 0.35
end
A.tapada = tapada
-- no puede moverse por su cuenta
function A.presa(u) return valor(u, "paralizada") or valor(u, "aturdida") or valor(u, "enredada") or valor(u, "agarrada") end

local function aplicarPaso(u)
	if not u.raiz.Parent then return end
	if u.reina then return end
	local v = u.f.velocidad * (u.paso or 1) * (1 + math.max(valor(u, "rapida") or 0, valor(u, "cazando") or 0)) * (1 - math.min(0.9, valor(u, "lenta") or 0)) * (1 - (valor(u, "pesada") or 0)) * (if u.mojada then 0.8 else 1) * (1 - (u.viento or 0))
	v = valor(u, "rodando") or v
	if A.presa(u) or valor(u, "plantada") then v = 0 end
	u.hum.WalkSpeed = v
	-- con 0, Roblox esconde el botón de saltar en celular. Cargada lo necesita para zafarse, y PlatformStand no la deja brincar
	u.hum.JumpHeight = if v == 0 and not valor(u, "agarrada") then 0 else 9 * (u.especie.salto or 1)
end
Lab.paso = aplicarPaso
local function anunciar(u)
	local t = {}
	for n in u.estados do table.insert(t, n) end
	table.sort(t)
	local s = table.concat(t, ",")
	if u.modelo:GetAttribute("Estados") ~= s then u.modelo:SetAttribute("Estados", s) end
	aplicarPaso(u)
end
local liberar
function A.quitar(u, n)
	if not u.estados or not u.estados[n] then return end
	u.estados[n] = nil
	if n == "agarrada" then liberar(u) end
	if u.zafe and u.zafe.estado == n then
		u.zafe = nil
		if u.jugador then u.jugador:SetAttribute("LabZafar", nil) end
	end
	if n == "invisible" then
		Vestidor.velar(u.modelo, 0)
		u.escondida = false -- si quedó en el pasto, Servidor la vuelve a esconder
		u.modelo:SetAttribute("Escondida", nil)
	end
	anunciar(u)
end
-- pone un estado. valor: lenta/rapida/furia/debil/armadura/marcada = fracción (0.3 = 30 %); veneno/acido/sangrado/regenera = vida por segundo;
-- escudo = vida que aguanta. Regresa false si no entró
function A.estado(u, n, segs, cuanto, de)
	if not u.lab or not A.viva(u) then return false end
	if MALOS[n] and u.fija and not u.reina then return false end -- a los pulgones solo los matan los golpes
	if MALOS[n] and de ~= u then
		if u.modelo:FindFirstChildOfClass("ForceField") then return false end -- acaba de nacer
		if valor(u, "inmune") or (DUROS[n] and quieta(u)) or (de and de.raiz and tapada(u, de.raiz.Position)) then return false end
		if DUROS[n] then -- lo que una se hace sola (aturdirse al fallar) ni se evita ni da inmunidad
			if ahora() < (u.duroHasta or 0) then return false end
			u.duroHasta = ahora() + segs + AJUSTES.inmunidad
		end
	end
	local e = u.estados[n]
	if e and ahora() < e.hasta and type(cuanto) == "number" and (e.valor or 0) > cuanto and n ~= "escudo" then cuanto = e.valor end -- se queda el más fuerte
	u.estados[n] = { hasta = ahora() + segs, valor = cuanto, de = de, tic = (e and e.tic) or ahora() + 0.5 }
	if n == "invisible" then
		Vestidor.velar(u.modelo, 0.85)
		u.escondida = true
		u.modelo:SetAttribute("Escondida", true)
	end
	anunciar(u)
	return true
end
-- quien huele presas (mem.presas, Eciton) corre más, pero solo mientras avanza hacia una de ellas.
-- Se mide con lo que de verdad se mueve. Varias presas no se suman
local function rastrear(u)
	if not u.mem or not u.mem.presas or not next(u.mem.presas) then return end
	local lleva = valor(u, "cazando")
	if u.fijo and ahora() < u.fijo.hasta then -- va aventada: cambiarle el paso a medio brinco la frena
		if lleva then u.estados.cazando.hasta = u.fijo.hasta + 0.15 end
		return
	end
	local va, mejor = u.raiz.AssemblyLinearVelocity * PLANO, 0
	if va.Magnitude < 2 then return end
	for v, marca in u.mem.presas do
		if A.viva(v) and marca > mejor then
			local d = (v.raiz.Position - u.raiz.Position) * PLANO
			-- para empezar tiene que ir más derecha que para seguir: así no se prende y apaga en las curvas
			if d.Magnitude > 0.1 and d.Unit:Dot(va.Unit) > (if lleva then 0.35 else 0.6) then mejor = marca end
		end
	end
	if mejor == 0 then return end
	u.estados.cazando = { hasta = ahora() + 0.25, valor = mejor, tic = 0 }
	if lleva ~= mejor then anunciar(u) end
end
-- quita todo lo malo. Regresa cuántas cosas quitó
function A.limpiar(u)
	local n = 0
	for k in table.clone(u.estados) do
		if MALOS[k] then A.quitar(u, k) n += 1 end
	end
	return n
end

-- estado del que se puede zafar picando el botón de morder. ritmo: clics que cuentan por segundo, si no son los de siempre. Regresa false si no entró
function A.atrapar(v, n, segs, clics, de, ritmo)
	if not A.estado(v, n, segs, 1, de) then
		if A.viva(v) and ahora() < (v.duroHasta or 0) then Fx:FireAllClients("texto", { pos = v.raiz.Position + Vector3.new(0, 3 * A.escala(v) + 1, 0), texto = "INMUNE", color = Color3.fromRGB(200, 215, 255) }) end
		return false
	end
	v.zafe = { estado = n, lleva = 0, meta = clics, ritmo = ritmo }
	if v.jugador then v.jugador:SetAttribute("LabZafar", "0|" .. clics) end
	return true
end
local function zafar(u, n)
	local z = u.zafe
	if not z or not valor(u, z.estado) then return end
	z.lleva += n
	if u.jugador then u.jugador:SetAttribute("LabZafar", math.floor(z.lleva) .. "|" .. z.meta) end
	if z.lleva >= z.meta then
		A.quitar(u, z.estado)
		u.duroHasta = ahora() + AJUSTES.inmunidad
		Fx:FireAllClients("texto", { pos = u.raiz.Position + Vector3.new(0, 3 * A.escala(u) + 1, 0), texto = "¡SE ZAFÓ!", color = Color3.fromRGB(190, 255, 170) })
	end
end
-- gasta el turno de control de v (para aventones). false si no se le puede hacer nada ahorita
local function controlar(u, v, segs)
	if not A.viva(v) or quieta(v) or valor(v, "inmune") or v.agarre or tapada(v, u.raiz.Position) or ahora() < (v.duroHasta or 0) then return false end
	v.duroHasta = ahora() + segs + AJUSTES.inmunidad
	return true
end
-- mientras atraviesa a las demás hormigas solo la paran los muros
function A.colar(u, si)
	if u.muerta then return end -- murió a medio brinco: su cuerpo ya no choca y así se queda
	if si then
		for _, n in { "HumanoidRootPart", "UpperTorso" } do u.modelo[n].CollisionGroup = "Cuerpo0" end
	else
		Cuerpos.agrupar(u.modelo, u.colonia, u.forma)
	end
	local c = u.modelo:FindFirstChild("Casco")
	if c then c.CanCollide = not si end
	u.vezColar = (u.vezColar or 0) + 1
end
-- la otra hormiga con la que está encimada, o nil
local function encimada(u)
	for _, v in P.unidades do
		if v ~= u and v.lab == u.lab and not v.muerta and v.raiz.Parent then
			local d = v.raiz.Position - u.raiz.Position
			if math.abs(d.Y) < 3 * (A.escala(u) + A.escala(v)) and (d * PLANO).Magnitude < 1.5 * (A.radio(u) + A.radio(v)) then return v end
		end
	end
	return nil
end
-- vuelve a chocar con las demás hasta que ya no esté encimada con ninguna: si no, el choque la deja parada encima
function A.separar(u)
	local vez, serie, fin = u.vezColar, u.serie, ahora() + 2
	task.spawn(function()
		task.wait(0.15)
		while A.viva(u) and u.vezColar == vez and u.serie == serie and ahora() < fin do
			local v = encimada(u)
			if not v then break end
			local d = (u.raiz.Position - v.raiz.Position) * PLANO
			A.mover(u, (if d.Magnitude > 0.3 then d.Unit else A.mira(u)) * 14 + Vector3.new(0, math.min(0, u.raiz.AssemblyLinearVelocity.Y), 0), 0.15)
			task.wait(0.15)
		end
		if u.raiz.Parent and u.vezColar == vez and u.serie == serie then A.colar(u, false) end
	end)
end

---------------------------------------------------------------- efectos y poses
function A.fx(nombre, p) Fx:FireAllClients(nombre, p) end
-- efecto propio de la especie: corre especie.fx[nombre](C, p) en cada cliente
function A.fxPropio(u, nombre, p) Fx:FireAllClients("propio", { especie = u.especie.id, nombre = nombre, p = p or {} }) end
-- lo mismo, pero solo lo ve quien la juega
function A.fxSolo(u, nombre, p)
	if u.jugador then Fx:FireClient(u.jugador, "propio", { especie = u.especie.id, nombre = nombre, p = p or {} }) end
end
local vezPose = 0
-- nombre = nil suelta una pose que se mantiene. ritmo: 2 = el doble de rápido
function A.pose(u, nombre, ritmo)
	vezPose += 1
	u.modelo:SetAttribute("Pose", ("%s|%d|%.2f"):format(nombre or "", vezPose, ritmo or 1))
end
function A.sonido(nombre, donde, tono) Fx:FireAllClients("sonido", { nombre = nombre, pos = if typeof(donde) == "Vector3" then donde else donde.raiz.Position, tono = tono }) end
function A.texto(u, t, color) Fx:FireAllClients("texto", { pos = u.raiz.Position + Vector3.new(0, 3 * A.escala(u) + 1, 0), texto = t, color = color }) end
-- lo mismo, pero solo lo ve quien la juega
function A.textoSolo(u, t, color)
	if u.jugador and A.viva(u) then Fx:FireClient(u.jugador, "texto", { pos = u.raiz.Position + Vector3.new(0, 3 * A.escala(u) + 1, 0), texto = t, color = color }) end
end
function A.mostrar(u, grupo, si) Vestidor.mostrar(u.modelo, grupo, si) end
-- barra de recurso arriba de los botones (miel, carga, hojas…). nombre = nil la quita
-- con "dibujo" (uno de Dibujitos) sale como reserva: el dibujo, cuántas trae, una parte de la barra por cada una y abajo el "letrero"
function A.recurso(u, nombre, cuanto, maximo, color, dibujo, letrero)
	if not u.jugador then return end
	u.jugador:SetAttribute("LabRecurso", if nombre then ("%s|%.2f|%.2f|%s"):format(nombre, cuanto, maximo, (color or Color3.fromRGB(255, 190, 70)):ToHex()) .. (if dibujo then "|" .. dibujo .. "|" .. letrero else "") else nil)
end

-- cuenta regresiva junto a los botones (cuánto le queda a la sombrilla…). nombre = nil la quita
function A.cuenta(u, nombre, segs, color)
	if not u.jugador then return end
	u.jugador:SetAttribute("LabCuenta", if nombre then ("%s|%.2f|%.2f|%s"):format(nombre, workspace:GetServerTimeNow() + segs, segs, (color or Color3.fromRGB(255, 190, 70)):ToHex()) else nil)
end

-- lo que se va cargando, en la barrita de abajo de tu hormiga: se llena en "dura" segundos, partida en "rayas", y al final dice "lista". dura = nil la quita.
-- "dibujo" (uno de Dibujitos) va en la punta
function A.carga(u, dura, rayas, color, lista, dibujo)
	if not u.jugador then return end
	u.jugador:SetAttribute("LabCarga", if dura then ("%.3f|%.2f|%d|%s|%s|%s"):format(workspace:GetServerTimeNow(), dura, rayas, color:ToHex(), lista, dibujo) else nil)
end
-- la barrita abajo de tu hormiga, con su dibujo en la punta: cuánto le queda de algo (el escudo de la Tortuga). dibujo = nil la quita
function A.barrita(u, dibujo, cuanto, maximo, color)
	if not u.jugador then return end
	u.jugador:SetAttribute("LabBarrita", if dibujo then ("%s|%.3f|%s"):format(dibujo, math.clamp(cuanto / maximo, 0, 1), color:ToHex()) else nil)
end

---------------------------------------------------------------- daño y curación
local medidas = {} -- [jugador] = { {cuando, cuanto}, … }
local function medir(j, n)
	local m = medidas[j] or {}
	medidas[j] = m
	table.insert(m, { ahora(), n })
end

local CASI, RESCATA = 0.25, 0.05 -- con esta parte de su vida o menos está casi muerta, y darle esta otra cuenta como salvarla (una gota de miel le alcanza hasta a una Supermajor)
function A.curar(de, v, n, etiqueta)
	if not A.viva(v) or (v.lab ~= true and v.reina) or v.tipo == "tapon" then return 0 end -- en la partida, a la reina no la curan las habilidades
	local antes = v.hum.Health
	v.hum.Health = math.min(v.hum.MaxHealth, antes + n)
	local r = v.hum.Health - antes
	local chica = v.cria or v.fija -- las hermanitas y el pulgón: sin ruido
	if r >= 1 then Fx:FireAllClients("cura", { modelo = v.modelo, n = r, etiqueta = etiqueta, de = de and de.jugador, chica = chica }) end
	if de and de ~= v and de.jugador and not chica and r > 0 then
		local tope, c = v.hum.MaxHealth, v.rescate
		if (not c or c.de ~= de or ahora() > c.hasta) and antes <= tope * CASI and ahora() > (v.salvada or 0) then
			c = { de = de, suma = 0, hasta = ahora() + 6 }
			v.rescate = c
		end
		if c and c.de == de and ahora() <= c.hasta then
			c.suma += r
			if c.suma >= tope * RESCATA then
				v.rescate, v.salvada = nil, ahora() + 10
				Fx:FireClient(de.jugador, "salvaste", { modelo = v.modelo })
			end
		end
	end
	return r
end

local function gancho(u, nombre, ...)
	local h = u.especie and u.especie[nombre]
	if not h then return nil end
	local ok, r = pcall(h, A, u, ...)
	if not ok then warn(("LAB %s.%s: %s"):format(u.especie.id, nombre, tostring(r))) return nil end
	return r
end

-- con qué le pegó, para decírselo a la que muere. nil si solo hay una forma (bichos y reina)
local function conQue(a, etiqueta, opc)
	if a.cria or etiqueta == TICS.sangrado then return "sus hermanitas" end
	if etiqueta == "ESPINAS" then return "sus espinas" end
	local h = a.especie and a.especie.habilidades and a.especie.habilidades[a.ultimaHab or 1]
	if opc.mordida and not opc.habilidad then return if h then "una mordida" else nil end
	return h and h.nombre
end
-- opc: habilidad (es mordida, pero de su habilidad), sigue (es el mismo ataque que ya le había pegado: no vuelve a dar ADN), mordida, tic (daño por segundo), perfora (ignora armadura y escudo), empuje (0 = no empuja), fijo (no llama a alRecibir)
function Lab.danar(a, v, n, etiqueta, opc)
	opc = opc or {}
	if not v.lab or v.lab ~= a.lab or not A.viva(v) or v.adorno or not P.jugando() then return 0 end
	if v.modelo:FindFirstChildOfClass("ForceField") or valor(v, "inmune") then return 0 end
	if opc.mordida and a.forma and v.forma then
		n *= 1 + Config.BONO_CHICA * math.max(0, v.forma - a.forma)
		local d = (v.raiz.Position - a.raiz.Position) * PLANO
		if (a.jugador or opc.espalda) and d.Magnitude > 0.1 and d.Unit:Dot(v.raiz.CFrame.LookVector) > 0.5 then
			n *= Config.ESPALDA
			etiqueta = etiqueta or "ESPALDA"
			opc.porAtras = true
		end
	end
	if a.estados then n *= (1 + (valor(a, "furia") or 0)) * (1 - math.min(0.9, valor(a, "debil") or 0)) end
	if not opc.tic and a ~= v and tapada(v, a.raiz.Position) then
		gancho(v, "alTapar", a, n)
		return 0
	end
	n *= 1 + (valor(v, "marcada") or 0)
	if v.reina and not opc.mordida then n *= AJUSTES.danoReina end
	if v.lab == "partida" then n = P.ajustarDano(a, v, n, opc) end
	if opc.mordida then n = gancho(a, "antesDeMorder", v, n, opc) or n end
	if not opc.perfora then n *= 1 - math.min(0.85, valor(v, "armadura") or 0) end
	if not opc.fijo and not opc.tic then n = gancho(v, "alRecibir", a, n, opc) or n end
	if n <= 0 or not A.viva(v) then return 0 end
	local escudo = not opc.perfora and valor(v, "escudo")
	local bloqueado = 0
	if escudo then
		bloqueado = math.min(escudo, n)
		v.estados.escudo.valor = escudo - bloqueado
		if v.estados.escudo.valor <= 0 then A.quitar(v, "escudo") end
		n -= bloqueado
	end
	local quien = a.amo or a
	v.golpes[a] = ahora()
	v.ultimo = a
	if v.lab == "partida" then -- lo que hacen sus hermanitas cuenta como suyo
		v.golpes[quien] = ahora()
		v.ultimo = quien
	end
	v.ultimoCon = conQue(a, etiqueta, opc)
	local total = n + bloqueado
	if quien.jugador then
		if quien.lab == true then medir(quien.jugador, total) end
		if v.guerra then quien.enGuerra = ahora() + 15 end
	end
	if a.estados and not opc.tic then A.quitar(a, "invisible") end -- atacar te descubre
	if n > 0 then v.hum.Health -= n end
	local clavada = quieta(v) or v.tipo == "bicho" or v.agarre ~= nil or valor(v, "rodando") ~= nil -- el golpe no la mueve
	P.Golpe:FireAllClients(v.modelo, math.max(1, math.floor(total)), quien.jugador, if opc.tic or opc.empuje == 0 or clavada or not a.raiz.Parent then nil else a.raiz.Position, if bloqueado >= total then "ESCUDO" else etiqueta or false)
	if v.lab == "partida" then P.alDanar(a, v, n, opc) end
	if v.hum.Health <= 0 then
		Lab.soltarTodo(v) -- antes de que el cuerpo se ancle, o deja clavada a quien la cargaba
		P.alMorir(v)
		gancho(a, "alMatar", v, opc)
		return total
	end
	if not opc.tic and opc.empuje ~= 0 and not v.jugador and not v.raiz.Anchored and not clavada and a.raiz.Parent then
		local d = (v.raiz.Position - a.raiz.Position) * PLANO
		if d.Magnitude > 0.1 then v.raiz.AssemblyLinearVelocity = d.Unit * Config.EMPUJE / A.escala(v) + Vector3.new(0, 8, 0) end
	end
	if opc.mordida then gancho(a, "alMorder", v, total, opc) end
	return total
end
-- daño de habilidad. A la reina de prueba le entra como mordida
function A.danar(u, v, n, etiqueta, opc) return Lab.danar(u, v, n, etiqueta, opc) end

---------------------------------------------------------------- movimiento
local function moverNPC(u, vel, dur, salto, caida)
	local vez = (u.vezMover or 0) + 1
	u.vezMover, u.movidaHasta = vez, ahora() + dur
	u.hum.AutoRotate = u.fijo == nil
	if u.fijo then
		task.delay(u.fijo.hasta - ahora(), function() if u.vezMover == vez and u.raiz.Parent then u.hum.AutoRotate = true end end)
	end
	u.raiz.AssemblyLinearVelocity = vel
	if salto then u.hum:ChangeState(Enum.HumanoidStateType.Freefall) end
	local t0 = ahora()
	local fin = t0 + dur
	local c
	c = RunService.Heartbeat:Connect(function()
		if ahora() > fin or u.vezMover ~= vez or not u.raiz.Parent or u.muerta then c:Disconnect() return end
		if u.raiz:GetAttribute("Nada") then return end -- en el río manda la corriente
		u.raiz.AssemblyLinearVelocity = Vector3.new(vel.X, if caida then vel.Y - caida * (ahora() - t0) else u.raiz.AssemblyLinearVelocity.Y, vel.Z)
	end)
end
-- velocidad fija durante "dur" segundos. vel.Y solo se aplica al arrancar.
-- recto: segundos que no puede girar ni torcer el camino (se avienta hacia donde ve y ahí termina). Otro movimiento lo corta.
-- caida: gravedad propia mientras dura (studs/s²), para brincos largos y bajitos
function A.mover(u, vel, dur, salto, recto, caida)
	if not A.viva(u) or u.raiz.Anchored or u.fija or u.agarre then return end
	local dir = A.mira(u)
	u.fijo = if recto then { dir = dir, hasta = ahora() + recto } else nil
	if u.jugador then Mover:FireClient(u.jugador, vel, dur, salto == true, recto, dir, caida) else moverNPC(u, vel, dur, salto, caida) end
end
-- se planta "segs" y ya no gira. Quien la juega manda hacia dónde quedó ("fijo"): el servidor ve el cuerpo con retraso, y al girar
-- rápido la regresaba a donde ya no apuntaba
function A.plantar(u, segs, recto)
	if not u.jugador then return A.mover(u, Vector3.zero, segs, false, recto) end
	if not A.viva(u) or u.raiz.Anchored or u.fija or u.agarre then return end
	local c = u.soltoHacia
	u.fijo = { dir = if c and ahora() < c.hasta then c.dir else A.mira(u), hasta = ahora() + recto, suya = true }
	u.soltoHacia = nil
	Mover:FireClient(u.jugador, Vector3.zero, segs, false, recto)
end
-- embestida hacia donde mira. No se puede torcer; "recto" (segundos) la deja derecha un rato más
function A.embestir(u, distancia, dur, recto)
	local dir, antes = A.mira(u), u.vezMover
	A.mover(u, dir * distancia / dur, dur, false, recto or dur)
	if u.jugador or u.vezMover == antes then return end
	-- la bot también "camina" hacia allá y a esa velocidad, como la jugadora: su propio paso la frenaba y se quedaba corta
	local vez, fin = u.vezMover, ahora() + dur
	u.hum.WalkSpeed = distancia / dur
	u.hum:MoveTo(u.raiz.Position + dir * (distancia + 20))
	task.spawn(function()
		while u.vezMover == vez and ahora() < fin and u.raiz.Parent and not u.muerta do task.wait() end
		if not u.raiz.Parent or u.muerta then return end
		aplicarPaso(u)
		u.hum:MoveTo(u.raiz.Position)
	end)
end
-- salta en arco hasta "destino" y tarda "t", sin poder girar en el aire; al caer llama a fn si sigue viva.
-- alto: studs que sube a la mitad. Sin él manda la gravedad, y un brinco que tarda mucho sube muchísimo
function A.saltar(u, destino, t, fn, alto)
	local d = destino - (u.raiz.Position - Vector3.new(0, 2 * A.escala(u), 0))
	local caida = if alto then 8 * alto / (t * t) else workspace.Gravity
	A.mover(u, Vector3.new(d.X / t, d.Y / t + caida * t / 2, d.Z / t), t, true, t, if alto then caida else nil)
	local serie = u.serie
	task.delay(t, function()
		if A.viva(u) and u.serie == serie and fn then
			local ok, e = pcall(fn)
			if not ok then warn("LAB saltar: " .. tostring(e)) end
		end
	end)
end
-- avienta a v lejos de "desde" (Vector3). Las grandes se mueven menos
function A.empujar(v, desde, fuerza, alto, segs)
	if quieta(v) or valor(v, "inmune") or tapada(v, desde) then return end
	local d = (v.raiz.Position - desde) * PLANO
	d = if d.Magnitude > 0.1 then d.Unit else Vector3.xAxis
	A.mover(v, d * fuerza / math.sqrt(A.escala(v)) + Vector3.new(0, alto or 14, 0), segs or 0.3, (alto or 14) > 20)
end
-- avienta a v hacia "dir" y le da la inmunidad compartida. Regresa false si no la movió
function A.aventar(u, v, dir, fuerza, alto, segs)
	if not controlar(u, v, segs or 0.3) then return false end
	A.mover(v, dir * fuerza / math.sqrt(A.escala(v)) + Vector3.new(0, alto or 14, 0), segs or 0.3, (alto or 14) > 20)
	return true
end
-- distancia al muro que tenga hacia "dir" a menos de "largo", o nil
function A.muro(u, dir, largo)
	local t = workspace:Raycast(u.raiz.Position, dir * largo, P.rayoSuelo)
	return if t and math.abs(t.Normal.Y) < 0.5 then (t.Position - u.raiz.Position).Magnitude else nil
end

-- cargar a otra en las mandíbulas. Van soldadas: quien carga manda en el movimiento
function liberar(v)
	local g = v.agarre
	if not g then return end
	v.agarre = nil
	g.de.cargaA = nil
	g.de.modelo:SetAttribute("Cargando", nil)
	g.union:Destroy()
	A.quitar(g.de, "pesada")
	if v.raiz.Parent then
		v.raiz.Massless = false
		v.hum.PlatformStand = false
		if not v.raiz.Anchored then v.raiz:SetNetworkOwner(v.jugador) end
		A.separar(v)
	end
	if g.de.raiz.Parent then
		g.de.raiz.RootPriority = 0
		if not g.de.raiz.Anchored then g.de.raiz:SetNetworkOwner(g.de.jugador) end
	end
end
-- u levanta a v hasta "segs" segundos o hasta que se zafe con "clics". freno = fracción de velocidad que pierde u.
-- Espera a que termine y regresa true; false si no la pudo agarrar
function A.agarrar(u, v, segs, clics, freno, ritmo)
	if u.cargaA or u.agarre or v.cargaA or not A.atrapar(v, "agarrada", segs, clics, u, ritmo) then return false end
	local s, sv = A.escala(u), A.escala(v)
	local w = Instance.new("Weld")
	w.Name, w.Part0, w.Part1 = "Agarre", u.raiz, v.raiz
	w.C0 = CFrame.new(0, 1.3 * s, -(2.6 * s + 0.6 * sv)) * CFrame.Angles(0, math.rad(130), 0) -- ladeada, viendo a quien la carga: así la puede morder
	v.agarre, u.cargaA = { de = u, union = w }, v
	u.modelo:SetAttribute("Cargando", true) -- Cliente: al morder no se avienta contra la que trae en la boca
	v.vezMover = (v.vezMover or 0) + 1 -- corta cualquier empujón que trajera
	v.hum.PlatformStand = true
	v.raiz.Massless = true
	u.raiz.RootPriority = 1
	A.colar(v, true)
	w.Parent = u.raiz
	if not u.raiz.Anchored then u.raiz:SetNetworkOwner(u.jugador) end
	A.estado(u, "pesada", segs, freno, u)
	A.ocupar(u, segs) -- trae la boca llena
	while v.agarre and v.agarre.de == u and A.esperar(u, 0.05) and A.viva(v) and valor(v, "agarrada") do end
	if v.agarre and v.agarre.de == u then
		if valor(v, "agarrada") then A.quitar(v, "agarrada") else liberar(v) end
	end
	u.proxima = math.min(u.proxima, ahora() + 0.2)
	return true
end
-- la mordida de quien trae a otra en la boca: es para la que carga, y su especie dice qué le hace (alMorderCarga). false si no carga a nadie
function A.morderCarga(u)
	if u.mem and u.mem.enVez then u.mem.enVez() return true end -- la Atta con la hoja arriba: azota en vez de morder
	local v = u.cargaA
	if not v then return false end
	if ahora() >= (u.proximoTiron or 0) and A.viva(v) then
		u.proximoTiron = ahora() + u.f.espera * 0.9
		P.senalMordida(u)
		gancho(u, "alMorderCarga", v)
	end
	return true
end
-- suelta a quien cargue y a quien la cargue
function Lab.soltarTodo(u)
	if u.cargaA then A.quitar(u.cargaA, "agarrada") end
	if u.agarre then A.quitar(u, "agarrada") end
end

-- la acerca hasta quedar a "deja" studs de "hacia"
function A.jalar(v, hacia, t, deja)
	if quieta(v) or valor(v, "inmune") then return end
	local d = (hacia - v.raiz.Position) * PLANO
	local falta = d.Magnitude - (deja or 4)
	if falta > 0.5 then A.mover(v, d.Unit * falta / t, t) end
end

---------------------------------------------------------------- tiempos
-- espera y dice si puede seguir: false si murió, cambió de forma/especie o la aturdieron
function A.esperar(u, segs)
	local s = u.serie
	task.wait(segs)
	return A.viva(u) and u.serie == s and P.jugando() and not valor(u, "aturdida")
end
-- cada "paso" segundos durante "dur" llama fn(tiempo); se corta si fn regresa true o si ya no puede seguir
function A.durante(u, dur, paso, fn)
	local t0 = ahora()
	while ahora() - t0 < dur do
		if fn(ahora() - t0) then return end
		if not A.esperar(u, paso) then return end
	end
end
-- quien la juega apunta con la cámara: durante "segs" su cuerpo gira hacia donde ve, hasta "giro" grados por segundo.
-- Lo gira LabCliente, que ya manda en su cuerpo; aquí se sigue disparando hacia A.mira. A las bots no les hace nada
function A.apuntar(u, segs, giro)
	if not u.jugador then return end
	u.modelo:SetAttribute("ApuntaGiro", giro)
	u.modelo:SetAttribute("Apunta", workspace:GetServerTimeNow() + segs)
end
-- hacia dónde ve la cámara de quien la juega, según lo último que mandó su aparato. El cuerpo le llega al servidor
-- con retraso, así que los tiros que se apuntan salen hacia aquí. Las bots, y quien no ha mandado nada, usan A.mira
function A.punteria(u)
	return if u.jugador and u.camara and ahora() < u.camara.hasta then u.camara.dir else A.mira(u)
end
-- "dir" (plana) inclinada como el piso que trae debajo: en una rampa el tiro baja o sube con ella. En el aire, o en piso parejo, sale plana
function A.alPiso(u, dir)
	local t = workspace:Raycast(u.raiz.Position, Vector3.new(0, -4.5 * A.escala(u), 0), P.rayoSuelo)
	if not t or t.Normal.Y < 0.5 or t.Normal.Y > 0.995 then return dir end
	return (dir - Vector3.new(0, dir:Dot(t.Normal) / t.Normal.Y, 0)).Unit
end
-- "dir" girada hacia "meta", cuando mucho "grados"
function A.corregir(dir, meta, grados)
	local angulo, tope = math.atan2(dir:Cross(meta).Y, dir:Dot(meta)), math.rad(grados)
	return CFrame.Angles(0, math.clamp(angulo, -tope, tope), 0):VectorToWorldSpace(dir)
end
function A.ocupar(u, segs) u.proxima = math.max(u.proxima, ahora() + segs) end -- no puede morder mientras

---------------------------------------------------------------- proyectiles, charcos, bloques, crías
local vezTiro = 0
-- o: hacia (Vector3 destino) o dir; vel, g (gravedad, 0 = recto), radio, dura, color, tam, forma ("bola"/"caja"), rastro, atraviesa,
--    alPegar(v, pos), alCaer(pos), alPaso(pos): en cada tramo; si regresa true, ahí se acaba el tiro
function A.tirar(u, o)
	local desde = o.desde or (u.raiz.Position + A.mira(u) * 1.8 * A.escala(u) + Vector3.new(0, 0.6 * A.escala(u), 0))
	local vel, g = o.vel or 70, o.g or 0
	local v0
	if o.hacia then
		local d = o.hacia - desde
		local t = math.max(0.05, d.Magnitude / vel)
		v0 = d / t + Vector3.new(0, g * t / 2, 0)
	else
		v0 = (o.dir or A.mira(u)).Unit * vel
	end
	vezTiro += 1
	local id, dura = vezTiro, o.dura or 1.6
	Fx:FireAllClients("tiro", { id = id, desde = desde, v = v0, g = g, dura = dura, color = o.color, tam = o.tam, forma = o.forma, rastro = o.rastro, neon = o.neon })
	task.spawn(function()
		local p, v, t0, ya = desde, v0, ahora(), {}
		if (desde - u.raiz.Position).Magnitude < 8 * A.escala(u) then -- una pared pegada a la boca también lo para
			local boca = u.raiz.Position + Vector3.new(0, 0.6, 0)
			if workspace:Raycast(boca, desde - boca, P.rayoSuelo) then Fx:FireAllClients("finTiro", { id = id }) return end
		end
		while ahora() - t0 < dura do
			local dt = task.wait()
			local q = p + v * dt - Vector3.new(0, g * dt * dt / 2, 0)
			v -= Vector3.new(0, g * dt, 0)
			local pared = workspace:Raycast(p, q - p, P.rayoSuelo)
			if o.alPaso then
				local ok, m = pcall(o.alPaso, q)
				if not ok then warn("LAB tiro: " .. tostring(m)) end
				if ok and m then Fx:FireAllClients("finTiro", { id = id }) return end
			end
			for _, e in A.enemigos(u, q, o.radio or 1.5) do
				if not ya[e] then
					ya[e] = true
					if o.alPegar then
						local ok, m = pcall(o.alPegar, e, q)
						if not ok then warn("LAB tiro: " .. tostring(m)) end
					end
					if not o.atraviesa then Fx:FireAllClients("finTiro", { id = id }) return end
				end
			end
			if pared then
				Fx:FireAllClients("finTiro", { id = id })
				if o.alCaer then
					local ok, m = pcall(o.alCaer, pared.Position)
					if not ok then warn("LAB tiro: " .. tostring(m)) end
				end
				return
			end
			p = q
		end
	end)
end
-- zona en el piso. o: pos, radio, dura, cada (0.5), color, alfa, alto, tipo ("charco" | "nube" | "red" | "anillo"), sigue (unidad),
--    enemiga(v), aliada(v) (incluye a la dueña), alFinal(). Regresa { fin = function }
function A.charco(u, o)
	vezTiro += 1
	local id, vivo = vezTiro, true
	Fx:FireAllClients("charco", { id = id, pos = o.pos, radio = o.radio, dura = o.dura, color = o.color, colonia = u.colonia, alfa = o.alfa, alto = o.alto, tipo = o.tipo or "charco", sigue = o.sigue and o.sigue.modelo })
	local z = { pos = o.pos, fin = function()
		if vivo then vivo = false Fx:FireAllClients("finCharco", { id = id }) end
	end }
	task.spawn(function()
		local t0 = ahora()
		while vivo and ahora() - t0 < o.dura and P.jugando() do
			if o.sigue then
				if not A.viva(o.sigue) then break end
				z.pos = o.sigue.raiz.Position
			end
			local ok, m = pcall(function()
				if o.enemiga then for _, v in A.enemigos(u, z.pos, o.radio) do o.enemiga(v) end end
				if o.aliada then for _, v in A.aliadas(u, z.pos, o.radio, true) do o.aliada(v) end end
			end)
			if not ok then warn("LAB charco: " .. tostring(m)) break end
			task.wait(o.cada or 0.5)
		end
		if vivo then z.fin() end
		if o.alFinal then pcall(o.alFinal) end
	end)
	return z
end
-- bloque sólido temporal (barricadas, puentes). o: cf, tam, color, dura, material, alfa
function A.bloque(o)
	local p = Instance.new("Part")
	p.Anchored, p.Name = true, "Obra"
	p.Size, p.CFrame, p.Color = o.tam, o.cf, o.color or Color3.fromRGB(120, 85, 55)
	p.Material, p.Transparency = o.material or Enum.Material.SmoothPlastic, o.alfa or 0
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = zona or workspace.Mundo
	game.Debris:AddItem(p, o.dura or 6)
	return p
end

-- true si "pos" está en la sala de una reina
function A.zonaReina(pos)
	for _, v in P.unidades do
		if v.lab and v.reina and A.viva(v) and ((v.raiz.Position - pos) * PLANO).Magnitude < AJUSTES.zonaReina then return true end
	end
	return false
end

-- si pasa a una casta más grande de la misma especie
local function crece(u, especie, forma) return u.vestida == especie.id and forma > u.forma end
local function vestir(u, forma)
	Lab.soltarTodo(u)
	u.serie = (u.serie or 0) + 1
	local crecio = crece(u, u.especie, forma)
	u.forma, u.vestida = forma, u.especie.id
	u.f = ficha(u.especie, forma)
	if u.tam then u.f.escala = u.tam end
	if u.reina then Cuerpos.vestir(u.modelo, "reina", forma, u.f.escala, Config.COLONIAS[u.colonia].color)
	else Vestidor.vestir(u.modelo, u.especie, forma, u.f.escala, Config.COLONIAS[u.colonia].color, u.tam ~= nil) end
	u.modelo:SetAttribute("Especie", u.especie.id)
	u.modelo:SetAttribute("Rodando", nil)
	u.modelo:SetAttribute("BocaLlena", nil)
	u.modelo:SetAttribute("Pose", nil)
	u.modelo:SetAttribute("Escondida", nil) -- si cambió de especie estando invisible
	Cuerpos.agrupar(u.modelo, u.colonia, forma)
	local antes = u.mem
	u.estados, u.mem, u.zafe, u.duroHasta = {}, {}, nil, nil
	if u.lab == true or not u.esperas then u.esperas = {} end -- en la partida, evolucionar no regresa la habilidad
	if u.jugador then u.jugador:SetAttribute("LabZafar", nil) end
	u.hum.MaxHealth = u.f.vida
	u.hum.Health = u.f.vida
	anunciar(u)
	gancho(u, "alNacer")
	if antes and u.lab == "partida" then gancho(u, "alEvolucionar", antes) end
	if antes and crecio then gancho(u, "alCrecer", antes) end -- también en la zona de pruebas
end
-- bot de la partida normal
function Lab.vestirBot(u, id, forma)
	u.especie = Especies[id]
	vestir(u, forma)
end
-- lo mínimo para que las habilidades la puedan tocar. "registrar" lo pone en todas las de la partida
function Lab.alistar(u)
	u.lab, u.estados, u.mem, u.serie = "partida", {}, {}, 0
	u.especie, u.f = {}, { velocidad = 16, alcance = 8, espera = 1, dano = 10 }
end

local function crear(datos, pos, especie, forma, mira)
	local m = Cuerpos.base(datos.nombreModelo or "Muneco")
	for _, e in { "FallingDown", "Ragdoll", "Seated", "Climbing" } do m.Humanoid:SetStateEnabled(Enum.HumanoidStateType[e], false) end
	local s = datos.tam or ficha(especie, forma).escala
	local donde = pos + Vector3.new(0, 1.5 * s + 0.6, 0)
	m:PivotTo(CFrame.lookAt(donde, donde + (mira or Vector3.zAxis)))
	if datos.reina then m:SetAttribute("SinMarca", true) end -- el naranja y el azul son solo para hormigas
	m.Parent = P.vivos
	datos.tipo, datos.lab, datos.especie, datos.forma = "maniqui", datos.lab or true, especie, forma
	datos.nombre = datos.nombre or especie.nombre
	datos.casa, datos.mira0 = pos, mira or Vector3.zAxis
	local u = P.registrar(m, datos)
	vestir(u, forma)
	if datos.vida then u.hum.MaxHealth, u.hum.Health = datos.vida, datos.vida end
	if u.reina then -- como la de verdad: clavada en su sala
		m:PivotTo(CFrame.lookAt(pos + Vector3.new(0, 1.5 * s, 0), pos + Vector3.new(0, 1.5 * s, 0) + (mira or Vector3.zAxis)))
		u.raiz.Anchored = true
	else
		u.raiz:SetNetworkOwner(nil)
	end
	return u
end

-- cría aliada. o: especie (id; si no, la misma), forma (1), pos, dura, vida, dano, escala, ia ("pelea" | "sigue"), max. Regresa la unidad
function A.invocar(u, o)
	local e = Especies[o.especie or u.especie.id] or u.especie
	u.crias = u.crias or {}
	local vivas = {}
	for _, x in u.crias do if A.viva(x) then table.insert(vivas, x) end end
	while #vivas >= (o.max or 8) do
		local x = table.remove(vivas, 1)
		Fx:FireAllClients("polvo", { pos = x.raiz.Position, n = 5 })
		x.retirado = true
		x.modelo:Destroy()
	end
	local r = crear({ nombreModelo = "Cria", colonia = u.colonia, lab = u.lab, amo = u.amo or u, ia = o.ia or "pelea", tam = o.escala, vida = o.vida, cria = true }, A.suelo(o.pos or A.frente(u, 5)), e, o.forma or 1, A.mira(u))
	if o.dano then r.f.dano = o.dano end
	if o.velocidad then r.f.velocidad = o.velocidad aplicarPaso(r) end
	r.blanco = u.blanco
	table.insert(vivas, r)
	u.crias = vivas
	r.hum.Died:Once(function()
		P.alMorir(r)
		task.wait(1.2)
		r.modelo:Destroy()
	end)
	task.delay(o.dura or 10, function()
		if A.viva(r) then
			Fx:FireAllClients("polvo", { pos = r.raiz.Position, n = 5 })
			r.retirado, r.muerta = true, true
			r.modelo:Destroy()
		end
	end)
	return r
end
-- aguijonazo en curva que ya tiene el juego (cuerpos "molde")
function A.picar(u)
	u.proximoAguijon = 0
	P.picar(u)
end

---------------------------------------------------------------- usar habilidades
local function despierta(u) return not valor(u, "aturdida") and not valor(u, "inofensiva") end
function Lab.puedeMorder(u) return despierta(u) and not u.mem.bocaLlena end -- bocaLlena: Lasius con su pulgón
function Lab.paralizar(u, segs) A.estado(u, "paralizada", segs) end

-- la jugadora soltó el botón (solo le importa a las habilidades con "mantener")
function Lab.soltar(u) u.soltada = true end
-- vuelve a contar la espera de la habilidad n desde este momento
function A.recargar(u, n, segs)
	if u.jugador and u.jugador:GetAttribute("LabSinEsperas") then segs = math.min(segs, 0.8) end
	u.esperas[n] = ahora() + segs
	if u.jugador then u.jugador:SetAttribute("LabEspera" .. n, workspace:GetServerTimeNow() + segs) end
end
-- la aguijoneada en curva ya encontró a quién. true si la especie decide qué pasa
function Lab.alPicar(u, v)
	if not u.lab or not u.especie or not u.especie.alPicar then return false end
	gancho(u, "alPicar", v)
	return true
end
function Lab.usar(u, n)
	local h = u.especie.habilidades and u.especie.habilidades[n]
	if not h or not A.viva(u) or not P.jugando() or u.forma < (h.desde or n + 1) then return false end
	if h.soloPartida and u.lab ~= "partida" then return false end
	if h.repite and valor(u, h.repite.estado) then u.repetida = true return true end -- segundo toque: la habilidad decide qué hace
	if ahora() < (u.esperas[n] or 0) or valor(u, "aturdida") or valor(u, "silenciada") or valor(u, "agarrada") or ahora() < (u.usando or 0) then return false end
	if h.mueve and A.presa(u) then return false end -- atrapada no se escapa con su habilidad: tiene que zafarse
	if h.puede and not h.puede(A, u) then return false end
	u.ultimaHab = n
	local espera, serie = h.espera or 6, u.serie
	-- "ocupa": lo más que puede durar. La espera de verdad empieza cuando termina
	A.recargar(u, n, h.ocupa or espera)
	local carga = if u.jugador then h.carga or 0 else h.cargaBot or h.carga or 0
	u.usando = ahora() + carga + (h.ocupa or 0) + 0.1
	u.soltada, u.repetida = false, false
	A.ocupar(u, carga + 0.25)
	if u.blanco and A.viva(u.blanco) then A.mirar(u, u.blanco.raiz.Position) end
	if h.pose then A.pose(u, h.pose) end
	task.spawn(function()
		local ok, r = xpcall(function()
			if h.aviso then h.aviso(A, u, u.forma - 1) end
			if carga > 0 and not A.esperar(u, carga) then return h.cortada end
			-- la bot vuelve a apuntar al soltarla, a donde va su blanco y no a donde estaba. No atina siempre: quien cambia de rumbo se salva
			if u.tipo == "bot" and carga > 0 and h.rango and h.rango > 12 and u.blanco and A.viva(u.blanco) and not (u.fijo and ahora() < u.fijo.hasta) then
				local r = u.blanco.raiz
				A.mirar(u, r.Position + r.AssemblyLinearVelocity * PLANO * math.clamp((r.Position - u.raiz.Position).Magnitude / 110, 0, 0.45) * rng:NextNumber(0.4, 1.2))
			end
			return h.usar(A, u, u.forma - 1)
		end, debug.traceback)
		if not ok then warn(("LAB %s habilidad %d: %s"):format(u.especie.id, n, tostring(r))) end
		if u.serie ~= serie or not A.viva(u) then return end
		if h.ocupa then u.usando = 0 end
		-- "usar" puede regresar cuántos segundos de espera cobra; false = no había a quién, casi no gasta
		if type(r) == "number" then A.recargar(u, n, r)
		elseif r == false then A.recargar(u, n, math.min(espera, 1))
		elseif h.ocupa then A.recargar(u, n, espera) end
	end)
	return true
end

---------------------------------------------------------------- cerebro
local function blancoDe(u)
	local mejor, menor
	local guerra = u.guerra or (u.amo and u.amo.guerra)
	local partida = u.lab == "partida" -- ahí hay pasto, paredes y pisos: solo va por lo que alcanza a ver
	for _, v in P.unidades do
		if v.lab == u.lab and v.colonia ~= u.colonia and A.viva(v) and not v.adorno and (v.jugador or v.cria or v.ia == "pelea" or (u.amo and v.ia) or (partida and (v.tipo == "bot" or v.reina))) then
			local d = (v.raiz.Position - u.raiz.Position).Magnitude
			if partida and (d > 40 or (v.escondida and d > 9) or workspace:Raycast(u.raiz.Position, v.raiz.Position - u.raiz.Position, P.rayoSuelo)) then continue end
			if valor(v, "invisible") and d > 10 then continue end
			if guerra and v.jugador and ahora() > (v.enGuerra or 0) then continue end -- a quien solo mira la batalla no la tocan
			if d < (u.vista or 160) and (not menor or d < menor) then mejor, menor = v, d end
		end
	end
	return mejor, menor
end

local function morderNPC(u, v)
	u.proxima = ahora() + u.f.espera * 1.25
	P.senalMordida(u)
	task.delay(Config.CIERRE, function()
		if not A.viva(u) or not A.viva(v) or not P.jugando() or not Lab.puedeMorder(u) then return end
		if (v.raiz.Position - u.raiz.Position).Magnitude - A.radio(v) < u.f.alcance + 2 then Lab.danar(u, v, u.f.dano * (if u.cria then 1 else 0.8), nil, { mordida = true }) end
	end)
end

-- usa la habilidad que le sirva contra u.blanco, que está a "libre" studs. true si usó alguna
local function intentar(u, libre)
	for n, h in u.especie.habilidades or {} do
		local cerca = h.rango or u.f.alcance
		if u.huye and h.mueve and not h.escape then continue end -- va de regreso a curarse: no se avienta otra vez a la pelea
		if not h.soloPartida and u.forma >= (h.desde or n + 1) and libre < cerca and ahora() > (u.pausaHab or 0) and (not h.cuando or h.cuando(A, u)) and Lab.usar(u, n) then
			u.pausaHab = ahora() + rng:NextNumber(0.8, 1.6)
			return true
		end
	end
	return false
end
-- las que curan también lo hacen sin tener a una rival enfrente. "apoyo": función de la habilidad que dice si alguien lo necesita
function Lab.apoyar(u)
	if ahora() < (u.pausaHab or 0) then return false end
	for n, h in u.especie.habilidades or {} do
		if not h.apoyo or u.forma < (h.desde or n + 1) then continue end
		local ok, si = pcall(h.apoyo, A, u)
		if ok and si and (not h.puede or h.puede(A, u)) and Lab.usar(u, n) then
			u.pausaHab = ahora() + rng:NextNumber(0.8, 1.6)
			return true
		end
	end
	return false
end
-- bot de la partida normal
function Lab.intentar(u, libre)
	local ok, r = pcall(intentar, u, libre)
	if not ok then warn("LAB bot: " .. tostring(r)) end
	return ok and r
end
-- true si ahorita no manda en su cuerpo: aturdida, o va por el aire
function Lab.fuera(u) return valor(u, "aturdida") ~= nil or ahora() < (u.movidaHasta or 0) end

local function pelear(u)
	local v, dist = blancoDe(u)
	u.blanco = v
	if not v then
		if u.amo and A.viva(u.amo) then
			if (u.amo.raiz.Position - u.raiz.Position).Magnitude > 10 then u.hum:MoveTo(u.amo.raiz.Position) end
		else
			u.hum:MoveTo(u.casa)
		end
		return
	end
	local libre = dist - A.radio(v)
	if (not u.cria or u.usa) and intentar(u, libre) then return end
	local d = (v.raiz.Position - u.raiz.Position) * PLANO
	if u.especie.lejos and libre < u.especie.lejos * 0.6 and d.Magnitude > 0.1 and not u.cria and (u.esperas[1] or 0) < ahora() + 3 then
		u.hum:MoveTo(u.raiz.Position - d.Unit * 10) -- las que atacan de lejos guardan distancia
	elseif libre > u.f.alcance * 0.7 or d.Magnitude < 0.1 then
		u.hum:MoveTo(v.raiz.Position)
	else
		u.hum:MoveTo(u.raiz.Position)
		if ahora() > u.proxima - 0.3 then A.mirar(u, v.raiz.Position) end
		if ahora() > u.proxima and Lab.puedeMorder(u) then morderNPC(u, v) end
	end
end

function Lab.pensar(u)
	if not u.lab then return end
	if u.agarre then -- la traen cargando: muerde a quien la agarró
		if u.ia == "pelea" and ahora() > u.proxima and Lab.puedeMorder(u) then morderNPC(u, u.agarre.de) end
		return
	end
	if ahora() < (u.movidaHasta or 0) or u.hum.WalkSpeed <= 0 then return end
	if u.ia == "pelea" then
		if u.esRival and not rivalPelea then
			if (u.raiz.Position - u.casa).Magnitude > 8 then u.hum:MoveTo(u.casa) end
			return
		end
		pelear(u)
	elseif u.ia == "sigue" then
		if u.amo and A.viva(u.amo) and (u.amo.raiz.Position - u.raiz.Position).Magnitude > 7 then u.hum:MoveTo(u.amo.raiz.Position) end
	elseif u.ia == "corre" then
		local meta = u.casa + Vector3.new(if u.ida then 45 else -45, 0, 0)
		if ((u.raiz.Position - meta) * PLANO).Magnitude < 6 then u.ida = not u.ida end
		u.hum:MoveTo(meta)
	elseif u.ia == "vuelve" then
		local d = (u.raiz.Position - u.casa) * PLANO
		if d.Magnitude > 3 and ahora() - (u.golpes[u.ultimo or 0] or 0) > 2.5 then
			u.hum:MoveTo(u.casa)
			u.volvia = true
		elseif u.volvia and d.Magnitude <= 3 then
			u.volvia = false
			A.mirar(u, u.raiz.Position + u.mira0)
		end
	end
end

---------------------------------------------------------------- arena
local function bloque(tam, pos, color, nombre)
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.Material = nombre or "Cubo", true, Enum.Material.SmoothPlastic
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Size, p.Position, p.Color = tam, C + pos, color
	p.Parent = zona
	return p
end
local function letrero(pos, titulo, sub, alto, lejos)
	local puesto = zona:FindFirstChild("Letrero " .. titulo) -- los muñecos se ponen otra vez en cada partida; los letreros ya están
	if puesto then return puesto end
	local p = bloque(Vector3.one, pos, Color3.new(), "Letrero " .. titulo)
	p.Transparency, p.CanCollide, p.CanQuery = 1, false, false
	local b = Instance.new("BillboardGui")
	b.Size, b.MaxDistance, b.LightInfluence = UDim2.fromOffset(230, 46), lejos or 120, 0
	b.StudsOffsetWorldSpace = Vector3.new(0, alto or 0, 0)
	b.Parent = p
	for i, t in { titulo, sub or "" } do
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency, l.Font, l.TextStrokeTransparency = 1, if i == 1 then Enum.Font.GothamBold else Enum.Font.GothamMedium, 0.3
		l.TextSize, l.TextColor3, l.Text = if i == 1 then 17 else 13, if i == 1 then Color3.new(1, 1, 1) else Color3.fromRGB(255, 220, 150), t
		l.Position, l.Size = UDim2.fromOffset(0, (i - 1) * 21), UDim2.new(1, 0, 0, 21)
		l.Parent = b
	end
	return p
end

local ROLES = { Tanque = 0x5B7FC7, Cazadora = 0xC7503F, Asesina = 0x8A4FC0, Apoyo = 0x4FAE6A, Tiradora = 0xC9A227, Invocadora = 0xB8683A, Control = 0x3FA7A0 }
local puestos = {} -- muñecos que renacen: { crear = function, u }

local INICIO = { Vector3.new(0, 0, 40), Vector3.new(-190, 0, 34) } -- por bando: rojas y negras
local function armarArena()
	zona = Instance.new("Folder")
	zona.Name = "Pruebas"
	local lado = Config.PRUEBAS.lado
	local t = 20
	local n = lado / t
	for i = 1, n do
		for k = 1, n do
			local claro = (i + k) % 2 == 0
			bloque(Vector3.new(t, 6, t), Vector3.new((i - (n + 1) / 2) * t, -3, (k - (n + 1) / 2) * t), if claro then Color3.fromRGB(104, 142, 62) else Color3.fromRGB(96, 133, 57))
		end
	end
	for _, s in { -1, 1 } do
		bloque(Vector3.new(lado + 24, 20, 12), Vector3.new(0, 4, s * (lado / 2 + 6)), Color3.fromRGB(122, 86, 55))
		bloque(Vector3.new(12, 20, lado), Vector3.new(s * (lado / 2 + 6), 4, 0), Color3.fromRGB(114, 80, 51))
		local a = bloque(Vector3.new(lado + 12, 120, 2), Vector3.new(0, 70, s * (lado / 2 + 1)), Color3.new())
		local b = bloque(Vector3.new(2, 120, lado), Vector3.new(s * (lado / 2 + 1), 70, 0), Color3.new())
		a.Transparency, b.Transparency = 1, 1
	end
	-- muros y escalones para probar saltos, tiros y coberturas
	for i, m in { { 150, 30, 20, 8, 6 }, { 165, 10, 6, 14, 26 }, { 130, -10, 12, 6, 12 }, { 146, -34, 30, 12, 6 } } do
		bloque(Vector3.new(m[3], m[4], m[5]), Vector3.new(m[1], m[4] / 2, m[2]), if i % 2 == 0 then Color3.fromRGB(128, 122, 114) else Color3.fromRGB(141, 134, 125))
	end
	letrero(Vector3.new(148, 20, 0), "MUROS", "para saltar, cubrirte o tirar por encima")
	local a = Instance.new("SpawnLocation")
	a.Name, a.Anchored, a.CanCollide, a.CanQuery, a.Neutral, a.Transparency, a.Duration = "AparicionPruebas", true, false, false, true, 1, 0
	a.Size = Vector3.new(8, 1, 8)
	a.CFrame = CFrame.lookAt(C + Vector3.new(0, 1, 40), C + Vector3.new(0, 1, 0))
	a.Parent = zona
	-- las negras aparecen del otro lado, junto a sus propios muñecos: así nadie las espera al renacer
	local b = a:Clone()
	b.Name = "AparicionPruebas2"
	b.CFrame = CFrame.lookAt(C + INICIO[2] + Vector3.new(0, 1, 0), C + INICIO[2] + Vector3.new(0, 1, -40))
	b.Parent = zona

	-- museo: una de cada especie sobre su piedra. Adelante las que sí están en el juego; las demás, atrás y separadas
	museo = Instance.new("Folder")
	museo.Name = "Museo"
	museo.Parent = zona
	local si = #deJuego
	local grupos = {
		{ desde = 0, n = si, z = 95, titulo = "YA ESTÁN EN EL JUEGO", sub = "las que sí se juegan" },
		{ desde = si, n = #orden - si, z = 187, titulo = "TODAVÍA NO ESTÁN", sub = "ideas guardadas para después" },
	}
	for _, g in grupos do letrero(Vector3.new(0, 24, g.z - 11), g.titulo, g.sub, 0, 150) end
	for i, id in orden do
		local e = Especies[id]
		local g = grupos[if i <= si then 1 else 2]
		local porFila = math.max(math.ceil(g.n / 2), 1) -- cada grupo en dos filas
		local k = i - g.desde - 1
		local fila, col = k // porFila, k % porFila
		local enFila = math.min(porFila, g.n - fila * porFila)
		local pos = Vector3.new((col - (enFila - 1) / 2) * 34, 0, g.z + fila * 38)
		bloque(Vector3.new(20, 2, 22), pos + Vector3.new(0, 1, 0), Color3.fromRGB(141, 134, 125))
		bloque(Vector3.new(20.4, 0.6, 22.4), pos + Vector3.new(0, 0.3, 0), Color3.fromHex(string.format("%06X", ROLES[e.rol] or 0x888888)))
		local ok, m = pcall(Vestidor.figura, e, 3, ficha(e, 3).escala * 0.95, CFrame.new(C + pos + Vector3.new(0, 2, 0)), museo, Config.COLONIAS[1].color)
		if ok then m.Name = id else warn("LAB figura " .. id .. ": " .. tostring(m)) end
		local l = letrero(pos + Vector3.new(0, 9, 0), e.nombre, (e.rol or "") .. "  ·  " .. (e.cientifico or ""), 3, 90)
		local pr = Instance.new("ProximityPrompt")
		pr.ActionText, pr.ObjectText, pr.KeyboardKeyCode, pr.HoldDuration = "Ser esta hormiga", e.nombre, Enum.KeyCode.G, 0
		pr.MaxActivationDistance, pr.RequiresLineOfSight = 18, false
		local ancla = bloque(Vector3.one, pos + Vector3.new(0, 4, -12), Color3.new(), "Ancla")
		ancla.Transparency, ancla.CanCollide, ancla.CanQuery = 1, false, false
		pr.Parent = ancla
		pr.Triggered:Connect(function(j) Lab.elegir(j, id) end)
		l.Name = "Letrero"
	end
	zona.Parent = workspace.Mundo
end

local function puesto(o)
	local s = { o = o }
	function s.poner()
		if s.u then s.u.retirado = true if s.u.modelo.Parent then s.u.modelo:Destroy() end end
		local e = Especies[if type(o.especie) == "function" then o.especie() else o.especie or "Solenopsis"] or Especies[orden[1]]
		local forma = if type(o.forma) == "function" then o.forma() else o.forma
		local u = crear({ colonia = o.colonia, ia = o.ia, nombre = o.nombre, vida = o.vida, esRival = o.esRival, costal = o.costal, herida = o.herida, nombreModelo = o.modelo, reina = o.reina, fija = o.reina, tam = o.tam }, C + o.pos, e, forma, o.mira)
		s.u = u
		if o.herida then u.hum.Health = u.hum.MaxHealth * 0.3 end
		u.hum.Died:Once(function()
			P.alMorir(u)
			task.wait(if o.reina then 3 else 2) -- la reina tarda más en caer
			if u.modelo.Parent then u.modelo:Destroy() end
			if s.u == u and table.find(puestos, s) then s.poner() end -- si en eso empezó otra partida, ya hay uno nuevo en su lugar
		end)
	end
	s.poner()
	table.insert(puestos, s)
	return s
end

local rivalPuesto
local function ponerMunecos()
	for f = 1, 4 do puesto({ colonia = 2, ia = "vuelve", forma = f, pos = Vector3.new((f - 2.5) * 22, 0, -14) }) end
	letrero(Vector3.new(0, 14, -14), "MUÑECOS", "una de cada forma: no pelean")
	for i = 1, 9 do puesto({ colonia = 2, ia = "vuelve", forma = 1, pos = Vector3.new(76 + ((i - 1) % 3) * 6, 0, -20 - ((i - 1) // 3) * 7) }) end
	letrero(Vector3.new(82, 12, -26), "MONTÓN", "para habilidades de área")
	for i = 1, 3 do puesto({ colonia = 2, ia = "corre", forma = i, pos = Vector3.new(0, 0, -52 - i * 10) }) end
	letrero(Vector3.new(0, 14, -72), "CORREDORAS", "para probar tu puntería")
	puesto({ colonia = 2, ia = "vuelve", forma = 4, vida = 20000, costal = true, pos = Vector3.new(-80, 0, -20) })
	letrero(Vector3.new(-80, 18, -20), "COSTAL", "no se muere: mide tu daño")
	for i = 1, 4 do puesto({ colonia = 1, ia = "vuelve", forma = i, herida = true, pos = Vector3.new(-100 + i * 13, 0, 40), mira = -Vector3.zAxis }) end
	letrero(Vector3.new(-68, 14, 40), "ROJAS HERIDAS", "para curar y dar mejoras")
	rivalPuesto = puesto({ colonia = 2, ia = "pelea", esRival = true, pos = Vector3.new(0, 0, -130), especie = function() return rivalEspecie end, forma = function() return rivalForma end })
	letrero(Vector3.new(0, 18, -130), "TU RIVAL", "elígela y ponla a pelear desde el menú", 0, 95)
	puesto({ colonia = 2, reina = true, tam = 3, forma = 4, vida = 4000, costal = true, nombre = "la reina enemiga", pos = Vector3.new(110, 0, -125) })
	puesto({ colonia = 1, reina = true, tam = 3, forma = 4, vida = 4000, costal = true, nombre = "tu reina", pos = Vector3.new(185, 0, -125) })
	letrero(Vector3.new(110, 22, -125), "REINA ENEMIGA", "nada la mueve y las habilidades le hacen poco")
	letrero(Vector3.new(185, 22, -125), "TU REINA", "cerca de ella no se pueden poner pulgones")
	letrero(Vector3.new(-120, 20, -120), "CAMPO DE BATALLA", "6 contra 6 con especies al azar", 0, 130)
end

-- la rival es de todos los que están en la zona: que a todos les diga lo mismo su menú
local function avisarRival()
	for _, j in Players:GetPlayers() do
		if j:GetAttribute("Pruebas") then
			j:SetAttribute("RivalPelea", rivalPelea)
			j:SetAttribute("RivalEspecie", rivalEspecie)
		end
	end
end

-- lo mismo para practicar, pero visto desde las negras. Solo se pone si alguien está en ese bando
local conNegras = false
local function ponerNegras()
	conNegras = true
	for f = 1, 4 do puesto({ colonia = 1, ia = "vuelve", forma = f, pos = Vector3.new(-190 + (f - 2.5) * 20, 0, -14) }) end
	letrero(Vector3.new(-190, 14, -14), "MUÑECOS DE LAS NEGRAS", "una de cada forma: no pelean")
	puesto({ colonia = 1, ia = "vuelve", forma = 4, vida = 20000, costal = true, pos = Vector3.new(-130, 0, -20) })
	letrero(Vector3.new(-130, 18, -20), "COSTAL DE LAS NEGRAS", "no se muere: mide tu daño")
	for i = 1, 4 do puesto({ colonia = 2, ia = "vuelve", forma = i, herida = true, pos = Vector3.new(-222 + i * 13, 0, 62), mira = -Vector3.zAxis }) end
	letrero(Vector3.new(-190, 14, 62), "NEGRAS HERIDAS", "para curar y dar mejoras")
end

function Lab.preparar(colonia)
	if not zona or not zona:IsDescendantOf(workspace) then
		table.clear(puestos)
		armarArena()
	end
	local hay = false
	for _, u in P.unidades do if u.tipo == "maniqui" and not u.cria then hay = true end end
	if not hay then
		table.clear(puestos)
		rivalPelea, conNegras = false, false
		ponerMunecos()
	end
	if colonia == 2 and not conNegras then ponerNegras() end
	avisarRival()
	return if colonia == 2 then zona.AparicionPruebas2 else zona.AparicionPruebas
end

-- 6 contra 6, al azar entre las que sí están en el juego
local function hacerBatalla(jugador)
	batalla += 1
	local esta = batalla
	for _, u in P.unidades do if u.guerra then u.retirado = true u.modelo:Destroy() end end
	local bandos = { {}, {} }
	for c = 1, 2 do
		for i = 1, 6 do
			local e = Especies[deJuego[rng:NextInteger(1, #deJuego)]]
			local pos = C + Vector3.new(-160 + i * 13, 0, if c == 1 then -90 else -160)
			local u = crear({ colonia = c, ia = "pelea", guerra = true, vista = 400 }, pos, e, rng:NextInteger(2, 4), if c == 1 then -Vector3.zAxis else Vector3.zAxis)
			table.insert(bandos[c], u)
			u.hum.Died:Once(function()
				P.alMorir(u)
				task.wait(3)
				u.modelo:Destroy()
			end)
		end
	end
	task.spawn(function()
		local t0 = ahora()
		while esta == batalla and ahora() - t0 < 120 do
			task.wait(0.5)
			local n = { 0, 0 }
			for c = 1, 2 do for _, u in bandos[c] do if A.viva(u) then n[c] += 1 end end end
			if n[1] == 0 or n[2] == 0 then
				if jugador.Parent and n[1] ~= n[2] then P.Aviso:FireClient(jugador, "¡Te aviso! Ganaron las " .. (if n[1] > 0 then "rojas" else "negras"), Color3.fromRGB(255, 215, 120)) end
				break
			end
		end
		task.wait(5)
		if esta == batalla then
			for c = 1, 2 do for _, u in bandos[c] do u.retirado = true if u.modelo.Parent then u.modelo:Destroy() end end end
		end
	end)
end

---------------------------------------------------------------- jugadora
function Lab.vestirJugador(jugador, u, forma)
	-- Roblox mete un script que cura sola a la jugadora: aquí estorba para medir peleas (para eso está "Curarme")
	local cura = u.modelo:FindFirstChild("Health")
	if cura and cura:IsA("Script") then cura:Destroy() end
	if u.prueba then u.lab = true end
	u.especie = Especies[jugador:GetAttribute("Especie") or "Solenopsis"] or Especies[orden[1]]
	jugador:SetAttribute("Forma", forma)
	jugador:SetAttribute("Especie", u.especie.id)
	jugador:SetAttribute("LabRecurso", nil)
	jugador:SetAttribute("LabCuenta", nil)
	jugador:SetAttribute("LabCarga", nil)
	jugador:SetAttribute("LabBarrita", nil)
	for n = 1, 2 do if u.prueba or not u.esperas then jugador:SetAttribute("LabEspera" .. n, 0) end end
	if not (u.especie.alCrecer and crece(u, u.especie, forma)) then -- la que tiene alCrecer se encarga de las suyas
		for _, x in u.crias or {} do if A.viva(x) then x.muerta = true x.modelo:Destroy() end end
		u.crias = nil
	end
	vestir(u, forma)
end
-- armar un cuerpo cuesta: no más de 4 cambios de especie o forma por segundo
local function turnoCambio(u)
	if ahora() - (u.cambio or -9) < 0.25 then return false end
	u.cambio = ahora()
	return true
end
function Lab.elegir(jugador, id)
	local u = jugador.Character and P.unidades[jugador.Character]
	if not Especies[id] or (u and not turnoCambio(u)) then return end
	jugador:SetAttribute("Especie", id)
	if u and u.prueba and A.viva(u) then
		Lab.vestirJugador(jugador, u, jugador:GetAttribute("Forma"))
		Fx:FireAllClients("polvo", { pos = u.raiz.Position, n = 14 })
	end
end
function Lab.alMorir(u)
	if not u.lab then return end
	Lab.soltarTodo(u)
	if u.jugador then u.jugador:SetAttribute("LabZafar", nil) end
	A.carga(u, nil)
	gancho(u, "alMorir", u.ultimo)
	-- muerta ya no se le acaban solos: sin esto se queda invisible en el piso o con sus dibujitos encima
	A.quitar(u, "invisible")
	table.clear(u.estados)
	anunciar(u)
end

local quienBatalla, ultimaBatalla = nil, -99
-- la rival se vuelve a armar en cada cambio: no más de 4 veces por segundo entre todos
local cambioRival = -9
local function turnoRival()
	if ahora() - cambioRival < 0.25 then return false end
	cambioRival = ahora()
	return true
end
local function alInicio(jugador)
	local p = C + (INICIO[jugador:GetAttribute("Colonia")] or INICIO[1]) + Vector3.new(0, 6, 0)
	jugador.Character:PivotTo(CFrame.lookAt(p, p - Vector3.zAxis * 40))
end
-- se pasa al otro bando para pelear contra las demás personas (o para dejar de hacerlo)
local function cambiarBando(jugador, u)
	if ahora() - (u.cambioBando or -9) < 3 then return end
	u.cambioBando = ahora()
	u.colonia = 3 - u.colonia
	u.modelo:SetAttribute("Colonia", u.colonia)
	jugador:SetAttribute("Colonia", u.colonia)
	jugador.RespawnLocation = Lab.preparar(u.colonia)
	Lab.vestirJugador(jugador, u, u.forma)
	alInicio(jugador)
end
local function pedir(jugador, que, v, rumbo)
	local u = jugador.Character and P.unidades[jugador.Character]
	-- "mira": hacia dónde ve su cámara mientras apunta, en radianes. También llega junto con la habilidad
	if que == "mira" then rumbo = v end
	if u and (que == "mira" or que == "habilidad") and type(rumbo) == "number" and math.abs(rumbo) < 7 then
		u.camara = { dir = Vector3.new(math.sin(rumbo), 0, math.cos(rumbo)), hasta = ahora() + 0.6 }
	end
	if que == "mira" then return end
	-- hacia dónde tenía el cuerpo al soltar ("soltar") o al plantarse ("fijo"), en radianes
	local suyo = if que == "soltar" or que == "fijo" then v else nil
	if u and type(suyo) == "number" and math.abs(suyo) < 7 then
		local dir = Vector3.new(math.sin(suyo), 0, math.cos(suyo))
		if que == "soltar" then u.soltoHacia = { dir = dir, hasta = ahora() + 0.6 }
		elseif u.fijo and u.fijo.suya and ahora() < u.fijo.hasta then u.fijo.dir = dir end
	end
	if que == "fijo" then return end
	if not u or not P.jugando() or not (u.prueba or que == "habilidad" or que == "soltar" or que == "zafar") then return end
	local forma = type(v) == "number" and table.find({ 1, 2, 3, 4 }, v) ~= nil
	if que == "habilidad" and (v == 1 or v == 2) then Lab.usar(u, v)
	elseif que == "soltar" then Lab.soltar(u)
	elseif que == "zafar" then
		-- cada clic cuenta, pero no más rápido que AJUSTES.clicsPorSegundo (con un margen por la red)
		if ahora() < (u.proximoClic or 0) then return end
		u.proximoClic = math.max(ahora() - 0.1, u.proximoClic or 0) + 1 / (u.zafe and u.zafe.ritmo or AJUSTES.clicsPorSegundo)
		zafar(u, 1)
	elseif que == "especie" and type(v) == "string" then Lab.elegir(jugador, v)
	elseif que == "forma" and forma and A.viva(u) then
		if turnoCambio(u) then Lab.vestirJugador(jugador, u, v) end
	elseif que == "curar" and A.viva(u) then
		u.hum.Health = u.hum.MaxHealth
		A.limpiar(u)
	elseif que == "sinEsperas" then
		jugador:SetAttribute("LabSinEsperas", not jugador:GetAttribute("LabSinEsperas"))
		u.esperas = {}
		for n = 1, 2 do jugador:SetAttribute("LabEspera" .. n, 0) end
	elseif que == "rival" then
		rivalPelea = not rivalPelea
		avisarRival()
	elseif que == "rivalEspecie" and type(v) == "string" and Especies[v] then
		if not turnoRival() then return end
		rivalEspecie = v
		avisarRival()
		rivalPuesto.poner()
	elseif que == "rivalForma" and forma then
		if not turnoRival() then return end
		rivalForma = v
		rivalPuesto.poner()
	elseif que == "batalla" then
		-- hay un solo campo: si otra persona acaba de empezar una, te lleva a esa en vez de quitársela
		local suya = quienBatalla == jugador or not quienBatalla or not quienBatalla.Parent
		if ahora() - ultimaBatalla >= (if suya then 2 else 30) then
			quienBatalla, ultimaBatalla = jugador, ahora()
			hacerBatalla(jugador)
		end
		-- a un lado del campo, para verla o meterte
		if A.viva(u) then
			Lab.soltarTodo(u)
			jugador.Character:PivotTo(CFrame.lookAt(C + Vector3.new(-62, 8, -125), C + Vector3.new(-115, 6, -125)))
		end
	elseif que == "inicio" and A.viva(u) then
		Lab.soltarTodo(u) -- van soldadas: si no, se lleva de viaje a la otra
		alInicio(jugador)
	elseif que == "bando" and A.viva(u) then cambiarBando(jugador, u)
	elseif que == "museo" and A.viva(u) then
		Lab.soltarTodo(u)
		jugador.Character:PivotTo(CFrame.lookAt(C + Vector3.new(0, 6, 68), C + Vector3.new(0, 6, 100)))
	end
end

---------------------------------------------------------------- reloj del laboratorio
-- en el charco se camina más lento y se salpica
local function mojar(u)
	local p, en = u.raiz.Position / Config.BLOQUE, false
	local a, b = (p.X + p.Z) / math.sqrt(2), (p.X - p.Z) / math.sqrt(2)
	for _, w in Config.AGUA do
		if ((a - w.u) / w.ru) ^ 2 + ((b - w.v) / w.rv) ^ 2 < 1 and p.Y > w.nivel - 1.5 and p.Y < w.nivel + 0.9 * (u.f.escala or 1) then en = w end
	end
	-- encima de un lirio o de una piedra se cruza en seco, aunque abajo haya agua
	if en and A.pies(u).Y > en.nivel * Config.BLOQUE + 0.15 then en = false end
	if (en ~= false) ~= (u.mojada or false) then
		u.mojada = en ~= false
		aplicarPaso(u)
	end
	local v = u.raiz.AssemblyLinearVelocity
	if en and Vector2.new(v.X, v.Z).Magnitude > 6 and ahora() > (u.salpica or 0) then
		u.salpica = ahora() + 0.35
		Fx:FireAllClients("estallido", { pos = Vector3.new(u.raiz.Position.X, en.nivel * Config.BLOQUE + 0.6, u.raiz.Position.Z), n = 4, color = Color3.fromRGB(168, 208, 198), fuerza = 9, tam = 0.6, dura = 0.45 })
	end
end
local function latido()
	for _, u in table.clone(P.unidades) do
		if not u.lab or not A.viva(u) then continue end
		local cambio = false
		for n, e in table.clone(u.estados) do
			if ahora() >= e.hasta then
				if n == "invisible" or n == "agarrada" or (u.zafe and u.zafe.estado == n) then A.quitar(u, n) else u.estados[n] = nil end
				cambio = true
			elseif TICS[n] and ahora() >= e.tic then
				e.tic = ahora() + 0.5
				Lab.danar(e.de or u, u, (e.valor or 4) * 0.5, TICS[n], { tic = true })
			elseif n == "regenera" and ahora() >= e.tic then
				e.tic = ahora() + 0.5
				A.curar(e.de or u, u, (e.valor or 4) * 0.5)
			end
			if not A.viva(u) then break end
		end
		if not A.viva(u) then continue end
		rastrear(u)
		if Config.AGUA and u.tipo ~= "bicho" then mojar(u) end -- a la araña no la frena la poza de su propia cueva
		if cambio then anunciar(u) end
		if u.zafe and not u.jugador then zafar(u, (if u.zafe.ritmo then u.zafe.ritmo * 0.8 else AJUSTES.clicsBot) * 0.1) end
		-- las bots heridas también saben picar la gota que les ofrecen
		if ahora() >= (u.pulso or 0) then
			u.pulso = ahora() + 0.5
			gancho(u, "alPulso")
		end
		if u.costal and ahora() - (u.golpes[u.ultimo or 0] or 0) > 4 then u.hum.Health = u.hum.MaxHealth end
		if u.ia == "vuelve" and not u.costal and not u.herida and u.ultimo and ahora() - (u.golpes[u.ultimo] or 0) > 6 then u.hum.Health = u.hum.MaxHealth end
		if u.lab == true and u.herida and u.hum.Health >= u.hum.MaxHealth * 0.98 and not u.volverHerir then
			u.volverHerir = true
			task.delay(5, function()
				u.volverHerir = nil
				if A.viva(u) then u.hum.Health = u.hum.MaxHealth * 0.3 end
			end)
		end
	end
	for j, m in medidas do
		if not j.Parent then medidas[j] = nil continue end
		while m[1] and ahora() - m[1][1] > 5 do table.remove(m, 1) end
		local total = 0
		for _, x in m do total += x[2] end
		local t = if m[1] then ("%d por segundo  ·  %d en 5 s"):format(math.round(total / math.max(1, ahora() - m[1][1])), total) else ""
		if j:GetAttribute("LabDano") ~= t then j:SetAttribute("LabDano", t) end
	end
end

-- el servidor presta: unidades, vivos, rayoSuelo, registrar, alMorir, picar, senalMordida, jugando(), Golpe, Aviso, remoto
function Lab.iniciar(puente)
	P = puente
	local efectos
	Pide, efectos, Mover = P.remoto("LabPide"), P.remoto("LabFx"), P.remoto("LabMover")
	-- los efectos solo le llegan a quien está cerca
	Fx = { FireAllClients = function(_, nombre, p)
		local q = if nombre == "propio" then p.p else p
		local m = q.modelo or q.a or q.sigue
		local r = typeof(m) == "Instance" and m:FindFirstChild("HumanoidRootPart")
		local pos = if r then r.Position else q.pos or q.desde
		for _, j in Players:GetPlayers() do
			local suya = j.Character and j.Character:FindFirstChild("HumanoidRootPart")
			if typeof(pos) ~= "Vector3" or (suya and (suya.Position - pos).Magnitude < 260) then efectos:FireClient(j, nombre, p) end
		end
	end, FireClient = function(_, j, nombre, p) efectos:FireClient(j, nombre, p) end }
	-- una figura de cada una, para que la pantalla de escoger las enseñe
	local figuras = Instance.new("Folder")
	figuras.Name = "Figuras"
	for _, x in Config.JUGABLES do
		local ok, m = pcall(Vestidor.figura, Especies[x.id], 3, 1, CFrame.new(), figuras, Config.COLONIAS[1].color)
		if ok then m.Name = x.id else warn("LAB figura " .. x.id .. ": " .. tostring(m)) end
	end
	-- y las de las láminas para quien entra por primera vez (Laminas.lua): una en sus cuatro castas, la reina rival y un bicho del mapa
	local ok, e = pcall(function()
		for n, f in Config.FORMAS do Vestidor.figura(Especies.Solenopsis, n, f.escala, CFrame.new(), figuras, Config.COLONIAS[1].color).Name = "Casta" .. n end
		local b = Config.BICHOS.pulgon
		Vestidor.quieta("ReinaRival", figuras, "reina", 1, 3, Config.COLONIAS[2].color)
		Vestidor.quieta("Bicho", figuras, "bicho", 1, b.escala * 1.4, b.color, b.molde, b.tinte)
	end)
	if not ok then warn("LAB figuras de las láminas: " .. tostring(e)) end
	figuras.Parent = RS
	-- hormigas muertas de adorno: las mismas figuras, patas arriba y sin color. Pocas, y no chocan
	for n, d in Config.MUERTAS or {} do
		local ok, m = pcall(Vestidor.figura, Especies[d[3]], 2 + n % 2, 1, CFrame.new(), workspace.Mapa, Color3.fromRGB(70, 58, 50))
		if not ok then warn("LAB muerta: " .. tostring(m)) continue end
		m.Name = "Muerta"
		for _, p in m:GetDescendants() do
			if p:IsA("BasePart") then
				p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
				p.Color = p.Color:Lerp(Color3.fromRGB(58, 48, 42), 0.6)
				if p.Material == Enum.Material.Neon then p.Material = Enum.Material.SmoothPlastic end
			elseif p:IsA("Light") or p:IsA("ParticleEmitter") or p:IsA("Highlight") or p:IsA("Script") then
				p:Destroy()
			end
		end
		local q = Vector3.new(d[1] + d[2], 0, d[1] - d[2]) / math.sqrt(2) * Config.BLOQUE
		local pie = workspace:Raycast(q + Vector3.new(0, 90, 0), Vector3.new(0, -140, 0), P.rayoSuelo)
		m:PivotTo(CFrame.Angles(0, math.rad(d[4]), 0) * CFrame.Angles(0, 0, math.rad(168)))
		local centro = m:GetBoundingBox()
		-- la caja viene girada con la pieza principal: el alto real se mide pieza por pieza
		local bajo = math.huge
		for _, p in m:GetDescendants() do
			if p:IsA("BasePart") and p.Transparency < 1 then
				local s, c = p.Size / 2, p.CFrame
				bajo = math.min(bajo, p.Position.Y - math.abs(c.RightVector.Y) * s.X - math.abs(c.UpVector.Y) * s.Y - math.abs(c.LookVector.Y) * s.Z)
			end
		end
		if pie then m:PivotTo(m:GetPivot() + pie.Position - Vector3.new(centro.X, bajo + 0.3, centro.Z)) else m:Destroy() end
	end
	Pide.OnServerEvent:Connect(pedir)
	task.spawn(function()
		while true do
			task.wait(0.1)
			local ok, e = pcall(latido)
			if not ok then warn("LAB latido: " .. tostring(e)) end
		end
	end)
end

return Lab
