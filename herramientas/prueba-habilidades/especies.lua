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
print("ok", ok, "mal", bad)
