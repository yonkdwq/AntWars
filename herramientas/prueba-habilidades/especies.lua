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
		Pide:FireServer("habilidad", 1) avanzar(1) ver(u.mem.miel == antes - 1, "gasta", antes, u.mem.miel)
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
-- la legionaria marca con 11 studs libres entre los dos cascos, y con 12 ya no
for f = 2, 4 do for g = 2, 4 do for _, hueco in { 10.5, 12 } do
	limpiar()
	local u = nacer("Eciton", f, v3(0, 0, 0)) avanzar(0.3)
	local v = otra("Messor", g, v3(0, 0, -60)) avanzar(0.1)
	local largo = u.modelo.Casco.Size.Z / 2 + v.modelo.Casco.Size.Z / 2 + hueco
	limpiar()
	u = nacer("Eciton", f, v3(0, 0, 0)) avanzar(0.3)
	v = otra("Messor", g, v3(0, 0, -largo)) avanzar(0.1)
	local real = (A.pos(v) - A.pos(u)) * v3(1, 0, 1)
	Pide:FireServer("habilidad", 1) avanzar(0.6)
	ver((A.tiene(v, "rastreada") and true or false) == (hueco < 11), "marca", f, g, hueco, real.Magnitude, largo)
	if f == g and hueco < 11 then print("legionaria", f, "de centro a centro", largo + 0.5, "libre de bot", largo + 0.5 - A.radio(v)) end
end end end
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
	A.estado(v, "rastreada", 5, 1, u) A.estado(v, "invisible", 5, 1, v) avanzar(0.1)
	ver(v.modelo:GetAttribute("Estados") == "invisible,rastreada", "con estados", v.modelo:GetAttribute("Estados"))
	v.hum.Health = 0 avanzar(0.2)
	ver(v.modelo:GetAttribute("Estados") == "" and next(v.estados) == nil, "muerta sin estados", v.modelo:GetAttribute("Estados"))
	-- la bot legionaria no intenta marcar a la reina ni a los bichos
	local puede = require(RS6.Especies.Eciton).habilidades[1].cuando
	ver(puede(A, { blanco = { forma = 4, estados = {} } }), "marca hormigas")
	ver(not puede(A, { blanco = { forma = 4, fija = true, estados = {} } }) and not puede(A, { blanco = { estados = {} } }), "a la reina no")
end
print("ok", ok, "mal", bad)
