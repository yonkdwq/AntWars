-- las hojas de la espalda de la Atta: 75 % en la mía, 55 % en aliadas, normales en rivales. Solo cambia LocalTransparencyModifier
task.spawn(function() CARGAR_CLIENTE() end)
avanzar(0.5) limpiar() avanzar(0.2)
local ok, bad = 0, 0
local function ver(c, t, ...) if c then ok += 1 else bad += 1 print("  FALLA", t, ...) end end
local function hojas(u, alfa, t) -- todas las piezas del lomo en alfa y el resto del cuerpo sin tocar
	local n = 0
	for _, p in u.modelo:GetChildren() do
		local g = p:GetAttribute("Grupo")
		if not g then continue end
		local l = p.LocalTransparencyModifier or 0
		if g:sub(1, 4) == "Lomo" then n += 1 ver(math.abs(l - alfa) < 1e-6, t, g, l, alfa) else ver(l == 0, t .. " (cuerpo)", g, l) end
	end
	ver(n > 0, t .. ": tiene hojas")
end
local function poner(u, x) for _, p in u.modelo:GetChildren() do if p:GetAttribute("Grupo") then p.LocalTransparencyModifier = x end end end
for f = 2, 4 do
	limpiar()
	local yo = nacer("Atta", f, v3(0, 0, 0)) avanzar(0.2)
	local amiga, rival = otra("Atta", f, v3(14, 0, 0), 1), otra("Atta", f, v3(-14, 0, 0), 2) avanzar(0.2)
	hojas(yo, 0.75, "mía") hojas(amiga, 0.55, "aliada nacida después") hojas(rival, 0, "rival")
	amiga.modelo:SetAttribute("Escondida", true) avanzar(0.1) hojas(amiga, 0.55, "aliada escondida") amiga.modelo:SetAttribute("Escondida", nil)
	-- la cinemática las esconde (1), las vela y al final las deja en 0
	for _, u in { yo, amiga, rival } do poner(u, 1) end avanzar(0.1)
	for _, u in { yo, amiga, rival } do for _, p in u.modelo:GetChildren() do if p:GetAttribute("Grupo") then ver(p.LocalTransparencyModifier == 1, "sigue escondida") end end end
	for _, u in { yo, amiga, rival } do poner(u, 0) end avanzar(0.1)
	hojas(yo, 0.75, "mía tras cinemática") hojas(amiga, 0.55, "aliada tras cinemática") hojas(rival, 0, "rival tras cinemática")
	-- cambian de colonia, y luego yo
	amiga.modelo:SetAttribute("Colonia", 2) rival.modelo:SetAttribute("Colonia", 1) avanzar(0.1)
	hojas(amiga, 0, "se volvió rival") hojas(rival, 0.55, "se volvió aliada")
	JUG:SetAttribute("Colonia", 2) avanzar(0.1) hojas(amiga, 0.55, "cambié yo: aliada") hojas(rival, 0, "cambié yo: rival") JUG:SetAttribute("Colonia", 1)
	amiga.modelo:SetAttribute("Colonia", 1) rival.modelo:SetAttribute("Colonia", 2)
	-- otra forma: piezas nuevas
	Lab.vestirBot(amiga, "Atta", if f == 4 then 2 else f + 1) avanzar(0.1) hojas(amiga, 0.55, "aliada cambia de forma")
	-- con la habilidad las hojas se van y regresan
	Pide:FireServer("habilidad", 1) avanzar(20) hojas(yo, 0.75, "mía tras la sombrilla") hojas(amiga, 0.55, "aliada al final")
	-- otra especie no se toca
	local messor = otra("Messor", f, v3(0, 0, 30), 1) avanzar(0.1)
	for _, p in messor.modelo:GetChildren() do if p:GetAttribute("Grupo") then ver((p.LocalTransparencyModifier or 0) == 0, "Messor") end end
end
print("ok", ok, "mal", bad)
