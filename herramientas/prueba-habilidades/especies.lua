task.spawn(function() CARGAR_CLIENTE() end)
avanzar(0.5) limpiar() avanzar(0.2)
local RS6 = game:GetService("ReplicatedStorage")
local ok, bad = 0, 0
local function ver(c, t, ...) if c then ok += 1 else bad += 1 print("  FALLA", t, ...) end end
for f = 1, 4 do
	for _, e in { "Cephalotes", "Odontomachus", "Colobopsis", "Myrmecocystus", "Eciton", "Solenopsis", "Pheidole", "Paraponera" } do
		local u = nacer(e, f, v3(0, 0, 0)) avanzar(0.3)
		local n, g = 0, {}
		for _, p in u.modelo:GetChildren() do if p:GetAttribute("Grupo") then n += 1 g[p:GetAttribute("Grupo")] = (g[p:GetAttribute("Grupo")] or 0) + 1 end end
		local u2 = {} for _, x in u.modelo:GetDescendants() do if x:IsA("Motor6D") then table.insert(u2, x.Name) end end
		print(e, f, "piezas", n, "disco", g.Disco or 0, "reserva", g.Reserva or 0, "motores", #u2, "casco", u.modelo.Casco.Size)
	end
	if f > 1 then
		RS6:SetAttribute("Fase", "fin") RS6:SetAttribute("Fase", "jugando")
		local u = nacer("Colobopsis", f, v3(0, 0, 0)) avanzar(0.3)
		local v = otra("Messor", 4, v3(0, 0, -9)) avanzar(0.1) local h = v.hum.Health
		ver(not u.mem.lleva, "nace con abdomen")
		Pide:FireServer("habilidad", 1) avanzar(1.7) ver(v.hum.Health < h, "explota", f) ver(u.mem.lleva, "marcada") avanzar(6)
		h = v.hum.Health Pide:FireServer("habilidad", 1) avanzar(2) ver(v.hum.Health == h, "no repite") v.hum.Health = v.hum.MaxHealth
		u = nacer("Colobopsis", f, v3(0, 0, 0)) avanzar(0.3) ver(not u.mem.lleva, "reaparece con abdomen")
		local gas = true for _, p in u.modelo:GetChildren() do if p:GetAttribute("Grupo") == "Gaster" and p.Transparency < 1 then gas = false end end ver(not gas, "gaster visible")
		RS6:SetAttribute("Fase", "fin") RS6:SetAttribute("Fase", "jugando") u = nacer("Colobopsis", f, v3(0, 0, 0)) avanzar(0.3) ver(not u.mem.lleva, "ronda nueva")
		limpiar()
		u = nacer("Myrmecocystus", f, v3(0, 0, 0)) avanzar(0.3) print("miel", f, u.mem.miel) ver(u.mem.miel ~= nil, "miel") local antes = u.mem.miel
		Pide:FireServer("habilidad", 1) avanzar(2.3) ver(antes == f - 1 and u.mem.miel < antes - 0.4 and u.mem.miel > antes - 0.7, "gasta mientras cura", antes, u.mem.miel)
		Pide:FireServer("habilidad", 1) avanzar(1) ver(u.mem.miel > antes - 1, "otro clic no gasta otra", u.mem.miel)
		avanzar(1.2) ver(math.abs(u.mem.miel - antes + 1) < 0.1, "gasta una entera y ya", u.mem.miel)
		avanzar(1) local q = u.mem.miel Pide:FireServer("habilidad", 1) avanzar(0.8) ver(u.mem.miel > q, "espera 3 s entre gotas", q, u.mem.miel)
		avanzar(if f == 2 then 9 else 1.6) q = u.mem.miel Pide:FireServer("habilidad", 1) avanzar(2) ver(u.mem.miel < q - 0.3, "la siguiente", q, u.mem.miel)
		avanzar(45) ver(u.mem.miel == antes, "se rellena sola", u.mem.miel)
		limpiar()
		u = nacer("Cephalotes", f, v3(0, 0, 0)) avanzar(0.3) Pide:FireServer("habilidad", 1) avanzar(1) ver(A.tiene(u, "puerta"), "puerta") avanzar(11) ver(not A.tiene(u, "puerta"), "abre")
		limpiar()
	end
end
-- cualquier Obrera le gana sola a un escarabajo, aunque muerda 30 % más lento de lo que puede
for _, x in Config.JUGABLES do
	limpiar()
	local u = nacer(x.id, 1, v3(0, 0, 0)) avanzar(0.3)
	local t = {}
	for _, clase in { "escarabajo", "acorazado" } do
		local b = Config.BICHOS[clase]
		local mordidas = math.ceil(b.vida / u.f.dano)
		local tarda = (mordidas - 1) * u.f.espera * 1.3
		local queda = u.f.vida - (math.floor(tarda / (b.espera or 1)) + 1) * b.dano
		ver(queda > 0, "obrera contra", clase, x.id, queda)
		table.insert(t, ("%s: %d mordidas, %.1f s, queda %d %%"):format(clase, mordidas, tarda, queda / u.f.vida * 100))
	end
	print("obrera", x.id, table.concat(t, " | "))
end
-- la legionaria: se le marcan solas las de 25 % de vida o menos, a 60 studs; su grito empuja a ella y a las suyas
for f = 2, 4 do
	limpiar()
	local u = nacer("Eciton", f, v3(0, 0, 0)) avanzar(0.3)
	local v, w, lejos = otra("Messor", 2, v3(0, 0, -40)), otra("Messor", 2, v3(12, 0, -40)), otra("Messor", 2, v3(0, 0, -70)) avanzar(0.7)
	local function marcada(x) return (u.mem.presas or {})[x] ~= nil end
	ver(not marcada(v), "sana no se marca")
	for _, x in { v, lejos } do x.hum.Health = x.hum.MaxHealth * 0.24 end
	w.hum.Health = w.hum.MaxHealth * 0.27 avanzar(0.7)
	ver(marcada(v) and not marcada(w) and not marcada(lejos), "marca solo a la herida y cercana", f, marcada(v), marcada(w), marcada(lejos))
	ver(not (v.modelo:GetAttribute("Estados") or ""):find("rastreada"), "nadie más se entera")
	v.hum.Health = v.hum.MaxHealth * 0.5 avanzar(0.7) ver(not marcada(v), "se curó: ya no")
	Pide:FireServer("habilidad", 1) avanzar(0.6)
	ver(A.tiene(u, "rapida") and A.tiene(u, "furia") and not A.tiene(v, "furia"), "grito", f)
	avanzar(f + 2.5) ver(not A.tiene(u, "furia"), "se le pasa", f)
end
-- la rueda le pega a la misma hasta 2 veces, con 1.2 s de por medio; el piquete pega una vez y arde
for f = 2, 4 do
	limpiar()
	local u = nacer("Polyrhachis", f, v3(0, 0, 0)) avanzar(0.3)
	local v = otra("Messor", 4, v3(0, 0, -5)) avanzar(0.1)
	local t, golpes, vida = 0, {}, v.hum.Health
	Pide:FireServer("habilidad", 1)
	while t < 4.4 do
		avanzar(0.05) t += 0.05
		if v.hum.Health < vida - 10 then table.insert(golpes, t) end
		vida = v.hum.Health
		if A.viva(v) then v.raiz.CFrame = CFrame.new(A.pos(u) + v3(0, 0, -2)) end -- siempre enfrente
	end
	ver(#golpes == 2 and golpes[2] - golpes[1] > 1.1, "rueda", f, table.concat(golpes, " "))
	limpiar()
	u = nacer("Solenopsis", f, v3(0, 0, 0)) avanzar(0.3)
	v = otra("Messor", 4, v3(0, 0, -5)) avanzar(0.1)
	Pide:FireServer("habilidad", 1) avanzar(1)
	ver(A.tiene(v, "ardor"), "arde", f, v.hum.MaxHealth - v.hum.Health)
end
-- la seda llega a 45 studs, no a 60, y no pasa de 25 piezas
for f = 2, 4 do for _, lejos in { 45, 60 } do
	limpiar()
	local u = nacer("Oecophylla", f, v3(0, 0, 0)) avanzar(0.3)
	local v = otra("Messor", 4, v3(0, 0, -lejos)) avanzar(0.1)
	local h, antes = v.hum.Health, #workspace:GetDescendants()
	local tope, ancho, grueso, viejas = 0, 0, 0, {}
	for _, x in workspace:GetDescendants() do viejas[x] = true end
	Pide:FireServer("habilidad", 1)
	for _ = 1, 40 do avanzar(0.02) if v.hum.Health == h then tope = math.max(tope, #workspace:GetDescendants() - antes) end
		for _, x in workspace:GetDescendants() do
			if not viejas[x] and x:IsA("Part") and x.Transparency < 1 and v.hum.Health == h and (x.Position - A.pos(u)).Magnitude > 14 then
				ancho = math.max(ancho, math.abs(x.Position.X - A.pos(u).X) + x.Size.X / 2)
				if x.Size.Z > x.Size.X * 3 then grueso = math.max(grueso, x.Size.X) end
			end
		end
	end
	local radio = ({ 0, 2, 2.5, 3 })[f]
	ver(math.abs(ancho - radio) < 0.35, "la madeja se ve del ancho que pega", f, ancho, radio)
	ver(grueso >= 0.5, "hilo grueso", f, grueso)
	ver((v.hum.Health < h) == (lejos == 45), "seda", f, lejos, h, v.hum.Health)
	ver(tope <= 25, "piezas de seda", f, tope)
	print("seda", f, lejos, "dano", h - v.hum.Health, "piezas", tope, "medio ancho", ancho, "hilo", grueso)
end end
-- al morir se le quitan los estados: ni cuerpo invisible ni dibujitos encima
do
	limpiar()
	local u = nacer("Lasius", 4, v3(0, 0, 0)) avanzar(0.3)
	local v = otra("Messor", 4, v3(0, 0, -9)) avanzar(0.1)
	A.estado(v, "debil", 5, 0.1, u) A.estado(v, "invisible", 5, 1, v) avanzar(0.1)
	ver(v.modelo:GetAttribute("Estados") == "debil,invisible", "con estados", v.modelo:GetAttribute("Estados"))
	v.hum.Health = 0 avanzar(0.2)
	ver(v.modelo:GetAttribute("Estados") == "" and next(v.estados) == nil, "muerta sin estados", v.modelo:GetAttribute("Estados"))
end
-- el pulgón puesto se queda en su lugar al evolucionar, y crece
for _, modo in { "partida", true } do
	limpiar()
	local u = nacer("Lasius", 2, v3(0, 0, 0)) avanzar(0.5)
	u.prueba, u.lab = modo == true, modo
	Lab.vestirJugador(JUG, u, 2) avanzar(1)
	Pide:FireServer("habilidad", 2) avanzar(1)
	local x = u.mem.mio
	ver(x and A.viva(x), "pone el pulgón", modo)
	if x then
		avanzar(5.5)
		x.hum.Health = 1 avanzar(0.3)
		local lugar, tam = x.raiz.Position, A.escala(x)
		local gotas = x.mem.gotas
		for f = 3, 4 do
			Lab.vestirJugador(JUG, u, f) avanzar(0.5)
			local y = u.mem.mio
			ver(y and A.viva(y) and y ~= x and not A.viva(x), "sigue puesto", modo, f)
			ver(not u.mem.lleva and not u.modelo:GetAttribute("BocaLlena"), "no vuelve a la boca", modo, f)
			ver(#u.crias == 1 and A.plano(y.raiz.Position - lugar).Magnitude < 0.1 and A.escala(y) > tam, "en su lugar y más grande", modo, f, A.escala(y))
			ver(y.hum.MaxHealth == f and y.hum.Health == f - 1 and y.mem.gotas == gotas and gotas == 1, "conserva gota y mordida", modo, f, y.hum.Health, y.mem.gotas)
			x, tam = y, A.escala(y)
		end
		avanzar(4) ver(A.viva(u.mem.mio), "y ahí se queda", modo)
		Lab.vestirJugador(JUG, u, 4) avanzar(0.5) ver(not A.viva(x), "volver a vestirse igual sí lo quita", modo)
	end
end
-- la Mielera se entera de cuánto curó de verdad: a la que le faltan 10, el círculo le da 10
do
	limpiar()
	local u = nacer("Myrmecocystus", 2, v3(0, 0, 0)) avanzar(0.5)
	local v = otra("Messor", 4, v3(0, 0, -6)) v.colonia = u.colonia
	v.hum.Health = v.hum.MaxHealth - 10
	local Fx, dicho = game:GetService("ReplicatedStorage").Remotos:FindFirstChild("LabFx"), {}
	Fx.__p.oye = function(_, que, p) if que == "texto" then table.insert(dicho, p.texto) end end
	Pide:FireServer("habilidad", 1) avanzar(5)
	ver(table.find(dicho, "Curaste +10") ~= nil, "curaste", table.concat(dicho, ", "))
	Fx.__p.oye = nil
	limpiar()
end
-- en una rampa los tiros salen con la inclinación del piso
do
	local viejo, viejoTirar = workspace.Raycast, A.tirar
	for _, id in { "Formica", "Oecophylla" } do
		limpiar()
		local u = nacer(id, 3, v3(0, 0, 0)) avanzar(0.5)
		for _, lado in { 0, 1, -1 } do
			local n = v3(0, 1, 0.6 * lado).Unit
			workspace.Raycast = function(yo, o, d, ...)
				local t = viejo(yo, o, d, ...)
				if t and d.X == 0 and d.Z == 0 and d.Y < 0 then t.Normal = n end
				return t
			end
			local dir = A.alPiso(u, v3(0, 0, 1))
			ver(math.abs(dir.Y + 0.6 * lado * dir.Z) < 1e-3 and dir.Z > 0.8, "inclina", id, lado, dir)
			local salio
			A.tirar = function(_, o) salio = salio or (o.dir or (o.hacia - u.raiz.Position).Unit) end
			u.esperas = {} u.camara = { dir = v3(0, 0, 1), hasta = os.clock() + 9 }
			Pide:FireServer("habilidad", 1) avanzar(1.5)
			ver(salio and math.abs(salio.Y + 0.6 * lado * salio.Z) < 0.12, "tira con el piso", id, lado, salio)
			A.tirar = viejoTirar
		end
		workspace.Raycast = viejo
	end
end
-- la barrita de abajo: el escudo de la Tortuga y la carga de la Bala; la de la Atta, en 3 partes
for f = 2, 4 do
	limpiar()
	local u = nacer("Cephalotes", f, v3(0, 0, 0)) avanzar(0.5) u.jugador = JUG avanzar(0.5)
	local function va() return tonumber((JUG:GetAttribute("LabBarrita") or ""):match("^escudito|(.-)|")) end
	ver(va() == nil and JUG:GetAttribute("LabRecurso") == nil, "escudo entero, sin barrita", f)
	Pide:FireServer("habilidad", 1) avanzar(1) local antes = va() avanzar(1) local luego = va()
	ver(antes and luego and luego < antes, "cerrada, la barrita baja", f, antes, luego)
	Pide:FireServer("habilidad", 1) avanzar(0.5) local abierta = va() avanzar(1)
	ver(abierta and (va() or 1) > abierta, "abierta, se recarga", f, abierta, va())
	avanzar(12) ver(va() == nil, "llena, se quita", f, va())
	limpiar()
	u = nacer("Paraponera", f, v3(0, 0, 0)) avanzar(0.5) u.jugador = JUG
	Pide:FireServer("habilidad", 1) avanzar(0.3)
	ver((JUG:GetAttribute("LabCarga") or ""):match("|bala$") ~= nil and JUG:GetAttribute("LabBarrita") == nil, "la Bala usa la barrita", f, JUG:GetAttribute("LabCarga"))
	Pide:FireServer("soltar") avanzar(1) ver(JUG:GetAttribute("LabCarga") == nil, "suelta y se quita", f)
end
-- 30 dic: cambios de yona a diez hormigas
local function amiga(id, f, pos, u) local v = otra(id, f, pos) v.colonia = u.colonia return v end
for f = 2, 4 do
	-- Atta: lo que pega según las rayitas, ya no tapa, y morder con la hoja arriba la azota
	for rayas, veces in { [0] = 1.45, 1.45, 1.45, 1.45 } do
		limpiar()
		local u = nacer("Atta", f, v3(0, 0, 0)) avanzar(0.5) u.jugador = JUG
		local v = otra("Messor", 4, v3(0, 0, -6)) avanzar(0.1) v.hum.MaxHealth = 2000 v.hum.Health = 2000
		Pide:FireServer("habilidad", 1) avanzar(0.35 + 0.85 * rayas + 0.2)
		ver(A.tiene(u, "hojaalta") and (JUG:GetAttribute("LabCarga") or ""):match("|3|.*|hojita$"), "hoja arriba", f, rayas)
		local mia = u.hum.Health Lab.danar(v, u, 10, nil, { mordida = true }) ver(math.abs(mia - u.hum.Health - 10) < 0.6, "la hoja no tapa", f, mia - u.hum.Health)
		if rayas % 2 == 0 then Pide:FireServer("habilidad", 1) else ver(A.morderCarga(u), "morder azota", f) end
		avanzar(0.7)
		ver(math.abs(2000 - v.hum.Health - u.f.dano * veces) < 0.6, "hojazo", f, rayas, 2000 - v.hum.Health, u.f.dano * veces)
		ver(not A.tiene(u, "hojaalta") and JUG:GetAttribute("LabCarga") == nil and not A.morderCarga(u) and Lab.puedeMorder(u), "la guarda", f, rayas)
	end
	limpiar()
	local u = nacer("Atta", f, v3(0, 0, 0)) avanzar(0.5)
	local v = otra("Messor", 4, v3(0, 0, -6)) avanzar(0.1) v.hum.MaxHealth = 2000 v.hum.Health = 2000
	Pide:FireServer("habilidad", 1) avanzar(2.8) ver(A.tiene(u, "hojaalta"), "aguanta", f) avanzar(1.1) ver(math.abs(2000 - v.hum.Health - u.f.dano * 1.45) < 0.6, "azota sola", f, 2000 - v.hum.Health)
	-- a la primera le pega completo; a las de atrás, 2/3
	limpiar()
	u = nacer("Atta", f, v3(0, 0, 0)) avanzar(0.5)
	local cerca, atras = otra("Messor", 4, v3(0, 0, -6)), otra("Messor", 4, v3(1, 0, -11)) avanzar(0.1)
	for _, v in { cerca, atras } do v.hum.MaxHealth = 2000 v.hum.Health = 2000 end
	Pide:FireServer("habilidad", 1) avanzar(4)
	ver(math.abs(2000 - cerca.hum.Health - u.f.dano * 1.45) < 0.6 and math.abs(2000 - atras.hum.Health - u.f.dano * 1.45 * 2 / 3) < 0.6, "completo y 2/3", f, 2000 - cerca.hum.Health, 2000 - atras.hum.Health)
	-- entre más rayitas, más lejos las avienta; siempre las deja lentas 2 s
	local antes = 2
	for rayas = 0, 3 do
		limpiar()
		u = nacer("Atta", f, v3(0, 0, 0)) avanzar(0.5)
		v = otra("Messor", f, v3(0, 0, -6)) avanzar(0.1) v.hum.MaxHealth = 2000 v.hum.Health = 2000
		local z1 = v.raiz.Position.Z Pide:FireServer("habilidad", 1) avanzar(0.35 + 0.85 * rayas + 0.2) Pide:FireServer("habilidad", 1) avanzar(0.9)
		local lejos = z1 - v.raiz.Position.Z
		ver(lejos > antes * 1.4 and A.tiene(v, "lenta") == 0.4, "avienta más", f, rayas, lejos, antes, A.tiene(v, "lenta")) print("avienta", f, rayas, lejos)
		antes = lejos
	end
	avanzar(1) ver(A.tiene(v, "lenta"), "sigue lenta", f) avanzar(1) ver(not A.tiene(v, "lenta"), "lenta 2 s", f)
	-- el huerto cura a las suyas y no a las rivales
	if f > 2 then
		limpiar()
		u = nacer("Atta", f, v3(0, 0, 0)) avanzar(0.5) u.mem.hojas = 2
		local mia, suya = amiga("Messor", 4, v3(2, 0, -6), u), otra("Messor", 4, v3(-2, 0, -6)) avanzar(0.1)
		mia.hum.Health, suya.hum.Health = 100, 100
		Pide:FireServer("habilidad", 2) avanzar(4) ver(mia.hum.Health > 105 and suya.hum.Health == 100, "huerto", f, mia.hum.Health, suya.hum.Health) avanzar(12) -- que se acabe el hongo, o cura en la prueba que sigue
	end
	-- Mielera: el círculo cura a la aliada completo y a ella la mitad; a la rival y a la de lejos, nada
	limpiar()
	u = nacer("Myrmecocystus", f, v3(0, 0, 0)) avanzar(0.5)
	local a, lejos, rival = amiga("Messor", 4, v3(0, 0, -17), u), amiga("Messor", 4, v3(0, 0, -30), u), otra("Messor", 4, v3(8, 0, 0)) avanzar(0.1)
	a.hum.Health, lejos.hum.Health, rival.hum.Health, u.hum.Health = 100, 100, 100, 30
	Pide:FireServer("habilidad", 1) avanzar(5)
	local cura, dada = ({ 0, 20, 30, 42 })[f], a.hum.Health - 100 -- una gota
	ver(dada > cura - 0.5 and dada < cura * 1.1 and lejos.hum.Health == 100 and rival.hum.Health == 100 and math.abs(u.hum.Health - 30 - dada / 2) < 0.5, "círculo", f, a.hum.Health, lejos.hum.Health, rival.hum.Health, u.hum.Health)
	-- sacarla de casi muerta se le avisa, una vez, a quien la curó; y si no estaba tan mal, no
	for _, parte in { 0.1, 0.5 } do
		limpiar()
		u = nacer("Myrmecocystus", f, v3(0, 0, 0)) avanzar(0.5) u.jugador = JUG
		local x, Fx, veces = amiga("Messor", 1, v3(0, 0, -20), u), game:GetService("ReplicatedStorage").Remotos:FindFirstChild("LabFx"), 0 avanzar(0.1)
		x.hum.Health = x.hum.MaxHealth * parte
		Fx.__p.oye = function(_, que) if que == "salvaste" then veces += 1 end end
		Pide:FireServer("habilidad", 1) avanzar(5)
		ver(veces == (if parte < 0.25 then 1 else 0), "la salvaste", f, parte, veces)
		Fx.__p.oye = nil
	end
	-- con más de 2 heridas la miel se reparte
	limpiar()
	u = nacer("Myrmecocystus", f, v3(0, 0, 0)) avanzar(0.5)
	local cuatro = {}
	for i, p in { v3(0, 0, -8), v3(0, 0, 8), v3(8, 0, 0), v3(-8, 0, 0) } do cuatro[i] = amiga("Messor", 4, p, u) end avanzar(0.1)
	for _, v in cuatro do v.hum.Health = 100 end
	Pide:FireServer("habilidad", 1) avanzar(1.6)
	ver(math.abs(cuatro[1].hum.Health - 100 - ({ 0, 20, 30, 42 })[f] / 4 / 2) < 0.6, "se reparte entre 4", f, cuatro[1].hum.Health)
	Pide:FireServer("habilidad", 1) avanzar(1)
	-- Tortuga cerrada: protege a la aliada de cerca, no a la de lejos ni a la rival, y se acaba al abrir
	limpiar()
	u = nacer("Cephalotes", f, v3(0, 0, 0)) avanzar(0.5)
	a, lejos, rival = amiga("Messor", 4, v3(0, 0, 16), u), amiga("Messor", 4, v3(0, 0, 30), u), otra("Messor", 4, v3(8, 0, 0)) avanzar(0.1)
	Pide:FireServer("habilidad", 1) avanzar(1.2)
	ver(A.tiene(a, "armadura") == 0.3 and not A.tiene(lejos, "armadura") and not A.tiene(rival, "armadura") and not A.tiene(u, "armadura"), "protege", f)
	Pide:FireServer("habilidad", 1) avanzar(1) ver(not A.tiene(u, "puerta") and not A.tiene(a, "armadura"), "al abrir ya no", f)
	limpiar() avanzar(6)
	-- le rompen el escudo a media habilidad: ahí se acaba todo, y tarda la espera completa. Varias veces, porque dependía del instante
	for v = 1, 6 do
		u = nacer("Cephalotes", f, v3(0, 0, 0)) avanzar(0.5) rival = otra("Messor", 4, v3(0, 0, -7)) avanzar(0.1)
		Pide:FireServer("habilidad", 1) avanzar(3 + v * 0.08) ver(A.tiene(u, "puerta"), "cerrada antes de romperla", f)
		Lab.danar(rival, u, 9999, nil, { mordida = true }) avanzar(0.3)
		ver(not A.tiene(u, "puerta") and not A.tiene(u, "pesada"), "rota: se abre", f, v) ver(u.mem.plato < 40, "rota: no se recarga de golpe", f, u.mem.plato)
		avanzar(1) ver((u.esperas[1] or 0) - os.clock() > 9, "rota: espera completa", f, (u.esperas[1] or 0) - os.clock())
		limpiar() avanzar(6)
	end
	-- Cabezona: aturde también a una más grande
	limpiar()
	u = nacer("Pheidole", f, v3(0, 0, 0)) avanzar(0.3)
	v = otra("Messor", 4, v3(0, 0, -14)) avanzar(0.1)
	Pide:FireServer("habilidad", 1) Pide:FireServer("soltar") local si = false for _ = 1, 40 do avanzar(0.05) si = si or A.tiene(v, "aturdida") ~= nil end
	ver(si, "aturde a la grande", f)
	limpiar() -- avisa 0.6 s, y a los 0.4 ya no gira
	u = nacer("Pheidole", f, v3(0, 0, 0)) avanzar(0.3)
	Pide:FireServer("habilidad", 1) Pide:FireServer("soltar") avanzar(0.3) local z = A.pos(u) local suelta = not u.fijo
	avanzar(0.2) ver(suelta and u.fijo ~= nil and (A.pos(u) - z).Magnitude < 0.5, "apunta, se fija y no ha salido", f)
	avanzar(0.6) ver((A.pos(u) - z).Magnitude > 5, "sale", f, (A.pos(u) - z).Magnitude)
	-- si deja apretado sigue apuntando, y sale al soltar; nunca pasa de 2 s, y si la aturden se cancela
	for _, caso in { "suelta", "tope", "aturde" } do
		limpiar()
		u = nacer("Pheidole", f, v3(0, 0, 0)) avanzar(0.3) z = A.pos(u)
		Pide:FireServer("habilidad", 1) avanzar(1.3)
		ver(not u.fijo and A.tiene(u, "pesada") and u.modelo:GetAttribute("Apuntando") == true and (A.pos(u) - z).Magnitude < 0.5, "sigue apuntando", f, caso)
		if caso == "suelta" then
			Pide:FireServer("soltar") avanzar(0.1)
			ver(u.fijo and not A.tiene(u, "pesada") and u.modelo:GetAttribute("Apuntando") == nil and (A.pos(u) - z).Magnitude < 0.5, "al soltar ya no gira", f)
			avanzar(0.6) ver((A.pos(u) - z).Magnitude > 5, "sale al soltar", f)
		elseif caso == "tope" then
			avanzar(0.8) ver(u.fijo, "a los 2 s se fija sola", f) avanzar(0.6) ver((A.pos(u) - z).Magnitude > 5, "y sale", f)
		else
			A.estado(u, "aturdida", 1, true, otra("Messor", 4, v3(30, 0, 0))) avanzar(0.2)
			ver(u.modelo:GetAttribute("Apuntando") ~= true, "aturdida deja de apuntar", f)
			avanzar(2) ver((A.pos(u) - z).Magnitude < 1 and not A.tiene(u, "pesada"), "y no sale", f)
		end
	end
	-- Espinosa: rodando recibe la mitad
	limpiar()
	u = nacer("Polyrhachis", f, v3(0, 0, 0)) avanzar(0.3)
	v = otra("Messor", 4, v3(0, 0, -40)) avanzar(0.1)
	Pide:FireServer("habilidad", 1) avanzar(1) local h = u.hum.Health Lab.danar(v, u, 20, nil, {}) ver(u.mem.bola and math.abs(h - u.hum.Health - 10) < 0.6, "bola", f, h - u.hum.Health)
	-- pulgón: la gota cura un porcentaje de la vida de quien la toma
	limpiar()
	u = nacer("Lasius", f, v3(0, 0, 0)) avanzar(0.6)
	Pide:FireServer("habilidad", 2) avanzar(6.5)
	if u.mem.mio then
		a = amiga("Messor", 4, v3(20, 0, 0), u) a.hum.Health = 50 a.raiz.CFrame = CFrame.new(A.pos(u.mem.mio) + v3(5, 0, 0)) avanzar(1)
		ver(math.abs(a.hum.Health - 50 - a.hum.MaxHealth * ({ 0, 0.2, 0.22, 0.25 })[f]) < 0.6, "gota por ciento", f, a.hum.Health, a.hum.MaxHealth)
	else ver(false, "no puso pulgón", f) end
	ver(u.mem.mio and u.mem.mio.modelo:GetAttribute("Pastora") == JUG.UserId and u.mem.mio.modelo:FindFirstChild("MiPulgon") ~= nil, "su círculo", f)
	-- pulgón: avisa cuánto le falta, y se recoge de más lejos
	limpiar()
	u = nacer("Lasius", f, v3(0, 0, 0)) avanzar(0.6)
	Pide:FireServer("habilidad", 2) avanzar(1)
	local x = u.mem.mio
	ver(x and tonumber((x.modelo:GetAttribute("Leche") or ""):match("^(.-)|")) > 0, "le falta", f) avanzar(5.5)
	ver(x and x.modelo:GetAttribute("Leche") == "0.00|5", "ya la tiene", f, x and x.modelo:GetAttribute("Leche"))
	if x then
		u.raiz.CFrame = CFrame.new(A.pos(x) + v3(7.5 * A.escala(u), 0, 0)) avanzar(0.1) u.esperas = {} Pide:FireServer("habilidad", 2) avanzar(1)
		ver(u.mem.mio == nil and u.mem.lleva, "lo recoge de más lejos", f)
	end
end
-- franja de la Cabezona: 15 barras de 45 studs, tenue mientras apunta, más fuerte al quedar fija, y no deja nada tirado
do
	limpiar()
	local u = nacer("Pheidole", 4, v3(0, 0, 0)) avanzar(0.3)
	local function ve() local n, claro, lejos = 0, 1, 0 for _, x in workspace:GetDescendants() do if x.Name == "Franja" then n += 1 claro = math.min(claro, x.Transparency) lejos = math.max(lejos, (x.Position - A.pos(u)).Magnitude) end end return n, claro, lejos end
	Pide:FireServer("habilidad", 1) avanzar(1.5) local n, claro, lejos = ve()
	ver(n == 15 and claro == 0.45 and math.abs(lejos - 46.8) < 1, "franja mientras apunta", n, claro, lejos)
	Pide:FireServer("soltar") avanzar(0.1) n, claro = ve() ver(n == 15 and claro == 0.2, "franja fija", n, claro)
	avanzar(0.3) ver(ve() == 0, "franja, se va al salir", ve())
end
-- Cabezona: sale hacia donde veía quien la juega, aunque el servidor todavía vea el cuerpo hacia otro lado
do
	limpiar()
	local u = nacer("Pheidole", 4, v3(0, 0, 0)) avanzar(0.3) local z = A.pos(u)
	Pide:FireServer("habilidad", 1) avanzar(1)
	Pide:FireServer("soltar", math.pi / 2) ver(u.soltoHacia and u.soltoHacia.dir.X > 0.99, "guarda hacia dónde soltó") avanzar(0.1)
	Pide:FireServer("fijo", math.pi / 2) ver(u.fijo and u.fijo.dir.X > 0.99, "se planta hacia donde dijo") -- +X
	avanzar(0.9) local d = A.pos(u) - z ver(d.X > 10 and math.abs(d.Z) < 1, "y corre hacia allá", d)
	z = u.fijo and u.fijo.dir Pide:FireServer("fijo", 0) ver(not u.fijo or u.fijo.dir == z, "ya corriendo no se puede torcer")
end
-- y a la que tiene pegada de lado no se la lleva; a la de enfrente sí
for g, si in { [0] = true, [20] = true, [45] = false, [60] = false } do
	limpiar()
	local u = nacer("Pheidole", 4, v3(0, 0, 0)) avanzar(0.3)
	local v = otra("Atta", 4, v3(0, 0, -30)) avanzar(0.1) v.hum.MaxHealth = 2000 v.hum.Health = 2000
	local d, a = (u.modelo.Casco.Size.Z + v.modelo.Casco.Size.Z) / 2 + 0.5, math.rad(g)
	local p = A.pos(u) + v3(math.sin(a) * d, 0, -math.cos(a) * d)
	v.raiz.CFrame = CFrame.lookAt(p, A.pos(u))
	Pide:FireServer("habilidad", 1) Pide:FireServer("soltar") avanzar(0.75)
	ver((v.hum.Health < 2000) == si, "pegada a " .. g .. " grados", v.hum.Health)
end
-- daño en área: en la ficha de todas las castas
for id, si in { Odontomachus = true, Eciton = true, Messor = false } do for f = 1, 4 do local u = nacer(id, f, v3(0, 0, 0)) ver((u.f.area == true) == si, "área", id, f) limpiar() end end
print("ok", ok, "mal", bad)
