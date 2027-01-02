local function P(...) print(...) end
local ok, bad = 0, 0
local function ver(c, t, ...) if c then ok += 1 else bad += 1 print("  FALLA", t, ...) end end
local function plano(v) return v * v3(1, 0, 1) end
if CON_CLIENTE ~= false then task.spawn(function() CARGAR_CLIENTE() CLIENTE = true end) end
avanzar(0.5) limpiar() avanzar(0.2)
local function escena(f) task.spawn(f) end
local function usar(espera) Pide:FireServer("habilidad", 1) avanzar(espera) end
for f = 2, 4 do local n, u, v, w, h, l, p0, z0, c, al = f - 1
	-- camponotus
	for forma = 1, 4 do
		u = nacer("Camponotus", f, v3(0, 0, 0)) avanzar(0.3) v = otra("Messor", forma, v3(0, 0, -7 - 1.5 * f)) avanzar(0.1) Pide:FireServer("habilidad", 1) avanzar(0.6)
		ver((v.agarre ~= nil) == (forma <= f), "agarra", f, forma)
		if v.agarre then
			QUIERE = v3(1, 0, 0) z0 = u.raiz.Position local mord = u.hum.Health task.spawn(morder, v) avanzar(1) if forma == 2 then P("alzar mueve", plano(u.raiz.Position - z0).Magnitude, "victima muerde", mord - u.hum.Health) end ver(u.hum.Health < mord, "victima no muerde", forma)
			avanzar(3.8) ver(not v.agarre and not v.hum.PlatformStand and not A.tiene(u, "pesada") and v.modelo.Casco.CanCollide, "suelta") ver(not A.estado(v, "aturdida", 1, nil, u), "inmunidad") QUIERE = nil
		end
		limpiar()
	end
	u = nacer("Camponotus", f, v3(0, 0, 0)) avanzar(0.3) v = otra("Messor", 1, v3(0, 0, -7 - 1.5 * f)) avanzar(0.1) Pide:FireServer("habilidad", 1) avanzar(0.6) Lab.danar(u, v, 9999, nil, {}) ver(not u.raiz.Anchored and not u.cargaA, "victima muerta") avanzar(1) limpiar()
	u = nacer("Camponotus", f, v3(0, 0, 0)) avanzar(0.3) v = otra("Messor", 1, v3(0, 0, -7 - 1.5 * f)) avanzar(0.1) Pide:FireServer("habilidad", 1) avanzar(0.6) Lab.danar(v, u, 9999, nil, {}) ver(not v.agarre and not v.hum.PlatformStand, "cargadora muerta") avanzar(1) limpiar()
	-- la que carga desgarra a mordidas con la mitad de su daño, y el saltito alcanza lo que antes no
	for _, lejos in { 7 + 1.5 * f, 11 + 2 * f } do
		u = nacer("Camponotus", f, v3(0, 0, 0)) avanzar(0.3) v = otra("Messor", f, v3(0, 0, -lejos)) avanzar(0.1) Pide:FireServer("habilidad", 1) avanzar(0.7)
		ver(v.agarre ~= nil, "el saltito la alcanza", f, lejos)
		if v.agarre then
			h = v.hum.Health avanzar(0.3) ver(v.hum.Health == h, "cargarla ya no aprieta", f, h - v.hum.Health)
			ver(A.morderCarga(u) and math.abs(h - v.hum.Health - u.f.dano * 0.5) < 0.01, "desgarra la mitad", f, h - v.hum.Health, u.f.dano)
			h = v.hum.Health A.morderCarga(u) ver(v.hum.Health == h, "no más rápido que su mordida", f)
			avanzar(1) ver(v.agarre ~= nil, "aún la trae a los 2 s", f) avanzar(2.5) ver(not v.agarre and not A.morderCarga(u), "se zafa", f)
		end
		limpiar()
	end
	-- lasius: se borra 1.3 s, corre más y su pulgón cura desde más lejos
	u = nacer("Lasius", f, v3(0, 0, 0)) avanzar(0.3) Pide:FireServer("habilidad", 1) avanzar(0.2)
	ver(A.tiene(u, "invisible") and math.abs(u.hum.WalkSpeed * 1.3 - (42 + 4 * n)) < 0.5, "corre escondida", f, u.hum.WalkSpeed * 1.3)
	avanzar(1) ver(A.tiene(u, "invisible"), "sigue escondida al 1.2") avanzar(0.3) ver(not A.tiene(u, "invisible"), "reaparece al 1.5")
	limpiar()
	for _, d in { 6, 9, 12, 14, 17, 20 } do for forma = 1, 4, 3 do
		u = nacer("Odontomachus", f, v3(0, 0, 0)) avanzar(0.3) v = otra("Messor", forma, v3(0, 0, -d)) avanzar(0.1) h = v.hum.Health Pide:FireServer("habilidad", 1) avanzar(1.6) print("odonto", f, "victima", forma, "dist", d, "dano", h - v.hum.Health, "separadas", plano(v.raiz.Position - u.raiz.Position).Magnitude, "choca", u.modelo.Casco.CanCollide) limpiar() avanzar(6)
	end end
end
print("ok", ok, "mal", bad) for _, e in errores do print(errores[e] .. "x", e:sub(1, 300)) end
