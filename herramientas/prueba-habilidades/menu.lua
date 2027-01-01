-- El menú entre votación y partida (Config.MENU), con el Servidor.lua de verdad: entrar antes, esperar quieta, equipos parejos y bots.
Config.HORMIGAS_POR_COLONIA = 8
for n = 3, 7 do -- siete personas: 4 rojas y 3 azules
	local j = nuevo("Player", "j" .. n)
	j.UserId, j.DisplayName, j.Parent = n, "j" .. n, game.Players
	table.insert(gente, j)
end
for n, j in gente do
	j:SetAttribute("ColoniaAntes", if n <= 4 then 1 else 2)
	j:SetAttribute("Especie", Config.JUGABLES[n].id)
end
RS:SetAttribute("ConMenu", true)
local guion = nuevo("Script", "Servidor") guion.Parent = game:GetService("ServerScriptService")
task.spawn(CARGAR_SERVIDOR, guion)
avanzar(1)
local R = RS.Remotos
local function entra(n, c) R.Elegir.OnServerEvent:Fire(gente[n], c, gente[n]:GetAttribute("Especie")) avanzar(0.3) end
local function raiz(n) local c = gente[n].Character return c and c.HumanoidRootPart end
local function bots(c)
	local n, sueltas = 0, 0
	for _, u in todasLasUnidades do if u.tipo == "bot" and u.colonia == c and not u.muerta then n += 1 if not u.raiz.Anchored then sueltas += 1 end end end
	return n, sueltas
end
ver(RS:GetAttribute("Fase") == "espera" and RS:GetAttribute("Empieza") ~= nil and RS:GetAttribute("ConMenu") == nil, "arranca en el menú")
for n in gente do ver(not raiz(n), "nadie nace sin darle JUGAR", n) end
entra(5, 1) ver(gente[5]:GetAttribute("Colonia") == 2, "4 y 3: una azul no puede pasarse a roja, entra a la suya")
entra(1, 2) ver(gente[1]:GetAttribute("Colonia") == 2 and gente[1]:GetAttribute("ColoniaAntes") == nil, "4 y 3: una roja sí puede pasarse")
entra(2, 2) ver(gente[2]:GetAttribute("Colonia") == 1, "ya van 3 y 4: otra no, entra a la suya")
avanzar(1)
for _, n in { 1, 2, 5 } do ver(raiz(n) and raiz(n).Anchored, "espera quieta", n) end
for c = 1, 2 do local n, sueltas = bots(c) ver(n == (if c == 1 then 7 else 6) and sueltas == 0, "las bots que tocan, quietas", c, n, sueltas) end
do
	local juntas = 0
	for a, u in todasLasUnidades do for b, v in todasLasUnidades do
		if a ~= b and u.espera and v.espera and u.colonia == v.colonia and (u.raiz.Position - v.raiz.Position).Magnitude < 2 then juntas += 1 end
	end end
	ver(juntas == 0, "cada quien en su lugar", juntas)
end
ver(RS:GetAttribute("Tiempo") == Config.DURACION_PARTIDA, "el reloj no corre")
do
	local antes = gente[1]:GetAttribute("Forma")
	gente[1]:SetAttribute("ADN", 100) R.Evolucionar.OnServerEvent:Fire(gente[1]) avanzar(0.1)
	ver(gente[1]:GetAttribute("Forma") == antes, "no se crece esperando") gente[1]:SetAttribute("ADN", 0)
end
local limite = T.now + 20
while RS:GetAttribute("Fase") ~= "jugando" and T.now < limite do avanzar(0.25) end
ver(RS:GetAttribute("Fase") == "jugando" and RS:GetAttribute("Empieza") == nil, "empieza sola")
avanzar(0.1)
for _, n in { 1, 2, 5 } do ver(raiz(n) and not raiz(n).Anchored, "se suelta", n) end
for c = 1, 2 do local n, sueltas = bots(c) ver(n == sueltas, "y las bots también", c, n, sueltas) end
avanzar(3) ver(RS:GetAttribute("Tiempo") < Config.DURACION_PARTIDA, "corre el reloj")
for _, n in { 3, 4, 6, 7 } do ver(not raiz(n), "quien no le dio sigue en el menú", n) end
entra(3, 1) avanzar(1)
ver(raiz(3) and not raiz(3).Anchored and gente[3]:GetAttribute("Especie") == Config.JUGABLES[3].id, "entra tarde, suelta y con su hormiga")
avanzar(5)
local unaVez = 0
for _, e in ipairs(errores) do if e:find("falló", 1, true) or e:find("sin hormiga", 1, true) then unaVez += 1 print("  ", e) end end
ver(unaVez == 0, "sin fallas")
-- al acabar sin votos se repite el mapa, también con su menú
do
	local pidio
	local cm = nuevo("Script", "CambioMapa") cm.Parent = game:GetService("ServerScriptService")
	local ev = nuevo("BindableEvent", "CambiarA") ev.Parent = cm
	ev.Fire = function(_, m) pidio = m end
	RS:SetAttribute("Votacion", nil)
	avanzar(Config.DURACION_PARTIDA + Config.ENTRE_PARTIDAS + 3)
	ver(pidio == Config.MAPA, "sin votos: el mismo mapa", pidio)
end
print("bien", ok, "mal", bad)
