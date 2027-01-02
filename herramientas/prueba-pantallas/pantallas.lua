-- Las pantallas de inicio, de morir y de los grupos, con sus scripts de verdad y el servidor de verdad. Toca los botones como alguien,
-- revisa que pase lo que debe, y en cada tamaño de pantalla saca "fotos" que dibujar.js acomoda, mide y guarda como imagen.
Config.HORMIGAS_POR_COLONIA, Config.IGUALES = 8, 3
Config.BOT.vida, Config.VIDA_REINA, Config.DURACION_PARTIDA = 1e6, 1e9, 1e6
table.clear(gente)
table.insert(gente, JUG)
JUG.DisplayName = "Yona"
local RE = RS
local Equipos = require(RE.Equipos)
require(RE.Sonidos).menu = function() return function() end end
local laminas = 0
do local m = nuevo("ModuleScript", "Laminas") m.Parent = RE fuentes[m] = function() return { mostrar = function(alCerrar) laminas += 1 task.delay(0.2, alCerrar) return function() end end } end end
function Im:IsFriendsWithAsync(id) task.wait(0.05) return id < 50 end -- del 50 para arriba son desconocidos
function Im:GetJoinData() return {} end
local invitaciones = 0
function Im:CanSendGameInviteAsync() task.wait(0.05) return true end
function Im:PromptGameInvite() invitaciones += 1 end
JUG.FollowUserId = 0

local R
local function llega(id, nombre, c, especie)
	local j = nuevo("Player", nombre)
	j.UserId, j.DisplayName, j.FollowUserId, j.Parent = id, nombre, 0, game.Players
	table.insert(gente, j)
	game.Players.PlayerAdded:Fire(j)
	avanzar(0.2)
	if c then j:SetAttribute("ColoniaAntes", c) R.Elegir.OnServerEvent:Fire(j, c, especie) avanzar(0.3) end
	return j
end
local function seVa(j)
	game.Players.PlayerRemoving:Fire(j)
	table.remove(gente, table.find(gente, j))
	j:Destroy()
end
local function cuadros(s) for _ = 1, math.ceil(s / 0.1) do avanzar(0.1) RunS.RenderStepped:Fire(0.1) end end
local function pide(j, ...) R.Grupo.OnServerEvent:Fire(j, ...) avanzar(0.3) end
local function yoEn() return JUG:GetAttribute("Colonia") end
local function alMenu(seg)
	for _, g in JUG.PlayerGui:GetChildren() do g:Destroy() end
	for _, j in gente do local c = j:GetAttribute("Colonia") if c then j:SetAttribute("ColoniaAntes", c) end j:SetAttribute("Colonia", nil) end
	RE:SetAttribute("Empieza", if seg then T.now + seg else nil)
	task.spawn(CARGAR_EQUIPO)
	cuadros(0.5)
end

local guion = nuevo("Script", "Servidor") guion.Parent = game:GetService("ServerScriptService")
RE:SetAttribute("ConMenu", nil)
task.spawn(CARGAR_SERVIDOR, guion)
avanzar(1)
R = RE.Remotos

local PANTALLAS = {
	{ n = "iphone14", W = 750, H = 311, VW = 844, VH = 390, barra = 58, libre = 104 },
	{ n = "iphoneSE", W = 667, H = 317, VW = 667, VH = 375, barra = 58, libre = 104 },
	{ n = "chico", W = 568, H = 262, VW = 568, VH = 320, barra = 58, libre = 104 },
	{ n = "android", W = 915, H = 354, VW = 915, VH = 412, barra = 58, libre = 104 },
	{ n = "ipad", W = 1024, H = 710, VW = 1024, VH = 768, barra = 58, libre = 104 },
	{ n = "laptop", W = 1366, H = 600, VW = 1366, VH = 658, barra = 58, libre = 104 },
	{ n = "pc", W = 1280, H = 662, VW = 1280, VH = 720, barra = 58, libre = 104 },
	{ n = "grande", W = 1920, H = 1022, VW = 1920, VH = 1080, barra = 58, libre = 104 },
}
local function enTodas(nombre, antes)
	for _, t in PANTALLAS do
		medirPantalla(t)
		cuadros(0.4)
		if antes then antes(t) end
		foto(t.n .. "-" .. nombre)
	end
end

---------------------------------------------------------------- recién llegada, sola
medirPantalla(PANTALLAS[1])
task.spawn(CARGAR_EQUIPO) cuadros(0.5)
ver(buscar("Equipo", "Jugar") ~= nil, "se armó la pantalla")
ver(laminas == 1 and buscar("Equipo").Enabled, "quien entra por primera vez ve las láminas y luego la pantalla")
ver(buscar("Equipo", "Nombre").Text == "FUEGO" and buscar("Equipo", "Frase").Text == "Pica fuerte y quema", "empieza en la de Fuego")
ver(not buscar("Equipo", "Debajo").Text:find("Empieza"), "sin menú no hay cuenta")
tocar("Equipo", "Invitar") cuadros(0.3) ver(invitaciones == 1 and not buscar("Equipo", "Lista"), "sin nadie aquí, Invitar abre directo la de Roblox")
tocar("Equipo", "Tanque") ver(buscar("Equipo", "Panel2").Visible, "se despliega Tanque")
tocar("Equipo", "Panel2", "Cephalotes") ver(buscar("Equipo", "Nombre").Text == "TORTUGA", "escoge la Tortuga")
tocar("Equipo", "Apoyo") ver(not buscar("Equipo", "Panel2").Visible and buscar("Equipo", "Panel4").Visible, "abrir otro cierra el de antes")
tocar("Equipo", "Apoyo") ver(not buscar("Equipo", "Panel4").Visible, "tocarlo otra vez lo cierra")
tocar("Equipo", "Daño") tocar("Equipo", "Atras") ver(not buscar("Equipo", "Panel1").Visible, "tocar el mapa también")
tocar("Equipo", "Azul") cuadros(0.3)
ver(buscar("Equipo", "Azul").Cara:FindFirstChildOfClass("TextLabel") ~= nil, "azul")
tocar("Equipo", "Jugar") cuadros(0.6)
ver(yoEn() == 2 and JUG:GetAttribute("Especie") == "Cephalotes" and not buscar("Equipo"), "JUGAR: entra a la azul con la Tortuga y se quita la pantalla", yoEn(), JUG:GetAttribute("Especie"))

---------------------------------------------------------------- con más gente
local leo, ana = llega(2, "Leo", 1, "Solenopsis"), llega(3, "Ana", 1, "Lasius")
local otras = {}
for n, e in { "Lasius", "Lasius", "Atta", "Formica", "Atta" } do otras[n] = llega(50 + n, "Gente" .. n, if n <= 2 then 1 else 2, e) end
JUG:SetAttribute("Colonia", 1) JUG:SetAttribute("PuedeProbar", nil)
alMenu(10)
for _, j in gente do if j ~= JUG then R.Elegir.OnServerEvent:Fire(j, j:GetAttribute("ColoniaAntes"), j:GetAttribute("Especie")) end end
cuadros(0.5)
ver(buscar("Equipo", "Debajo").Text:find("Empieza en ") ~= nil, "dice cuánto falta", buscar("Equipo", "Debajo").Text)
RE:SetAttribute("Empieza", T.now + 7)
enTodas("inicio")
enTodas("apoyo", function() if not (buscar("Equipo", "Panel4") and buscar("Equipo", "Panel4").Visible) then tocar("Equipo", "Apoyo") cuadros(0.3) end RE:SetAttribute("Empieza", T.now + 7) end)
ver(buscar("Equipo", "Panel4", "Lasius", "Llena").Visible, "la Pastora dice Ya hay 3")
tocar("Equipo", "Panel4", "Lasius") ver(buscar("Equipo", "Nombre").Text == "TORTUGA", "y no se puede escoger")
tocar("Equipo", "Azul") ver(buscar("Equipo", "CambiarDeEquipo").TextLabel.Text == "Cambiar de equipo", "4 contra 3 sin contarte: sí se puede ir a la azul")
tocar("Equipo", "Panel4", "Lasius") ver(buscar("Equipo", "Nombre").Text == "PASTORA", "en la azul sí hay lugar de Pastora")
tocar("Equipo", "Rojo") cuadros(0.3) ver(buscar("Equipo", "Letrero").Text == "ESCOGE OTRA", "regresar a la roja: ya hay 3, lo dice", buscar("Equipo", "Letrero").Text)
tocar("Equipo", "Jugar") cuadros(0.3) ver(not yoEn(), "y JUGAR no hace nada")
enTodas("otra")
tocar("Equipo", "Panel4", "Myrmecocystus")
-- te invitan
pide(leo, "invitar", 1) cuadros(0.3)
ver(buscar("Equipo", "TeInvitan").Visible and buscar("Equipo", "Quien").Text == "Leo te invita a su grupo", "sale la invitación de Leo")
JUG:SetAttribute("PuedeProbar", true) JUG:SetAttribute("EligeMapa", true) -- lo que solo ve quien creó el juego
task.spawn(CARGAR_MAPA)
enTodas("invitan")
buscar("SelectorMapa"):Destroy()
tocar("Equipo", "Azul") cuadros(0.3)
tocar("Equipo", "Aceptar") cuadros(0.3)
ver(JUG:GetAttribute("Grupo") and JUG:GetAttribute("Grupo") == leo:GetAttribute("Grupo") and not buscar("Equipo", "TeInvitan").Visible, "acepta")
ver(buscar("Equipo", "Invitar", "Texto").Text == "Tu grupo\n2 personas", "el botón dice tu grupo", buscar("Equipo", "Invitar", "Texto").Text)
ver(buscar("Equipo", "CambiarDeEquipo").TextLabel.Text == "Equipo de tu grupo", "Leo ya juega en la roja: su equipo manda")
tocar("Equipo", "Azul") cuadros(0.2) ver(buscar("Equipo", "CambiarDeEquipo").TextLabel.Text == "Tu grupo ya entró a jugar", "y explica por qué no se puede")
tocar("Equipo", "Invitar") cuadros(0.3)
ver(buscar("Lista") and buscar("Lista", "Agregar") ~= nil, "con amigos en la partida, abre la lista")
tocar("Lista", "Agregar") cuadros(0.3) ver(ana:GetAttribute("InvitaDe") == 1, "invita a Ana")
leo.DisplayName = "Alejandro_Gamer2009"
enTodas("grupo", function() if not buscar("Lista") then tocar("Equipo", "Invitar") cuadros(0.3) end end)
leo.DisplayName = "Leo"
tocar("Lista", "Cerrar") cuadros(0.2) ver(not buscar("Lista"), "se cierra la lista")
medirPantalla(PANTALLAS[1]) cuadros(0.4)
tocar("Equipo", "Jugar") cuadros(0.6) ver(yoEn() == 1, "entra con Leo a la roja", yoEn())

---------------------------------------------------------------- en grupo y Leo lidera: todavía nadie entra
alMenu(10)
leo:SetAttribute("Colonia", nil) leo:SetAttribute("ColoniaAntes", 1)
cuadros(0.3)
ver(buscar("Equipo", "CambiarDeEquipo").TextLabel.Text == "Escoge Leo", "escoge quien lidera", buscar("Equipo", "CambiarDeEquipo").TextLabel.Text)
leo.DisplayName = "Alejandro_Gamer2009" pide(leo, "equipo", 2) cuadros(0.3)
enTodas("leolidera")
leo.DisplayName = "Leo"
ver(Equipos.entra(JUG) == 2, "Leo escogió azul y tu pantalla se pasa sola")
pide(leo, "salir") cuadros(0.3) ver(buscar("Equipo", "CambiarDeEquipo").TextLabel.Text == "Cambiar de equipo" and buscar("Equipo", "Invitar", "Texto").Text == "Invitar\namigos", "sin grupo vuelves a escoger")
-- alguien te gana el último lugar justo al darle JUGAR
medirPantalla(PANTALLAS[1]) cuadros(0.3)
tocar("Equipo", "Apoyo") tocar("Equipo", "Panel4", "Eciton")
do
	local c = Equipos.entra(JUG)
	local puestas = {}
	for n = 1, 3 do puestas[n] = otras[n] otras[n]:SetAttribute("Colonia", c) otras[n]:SetAttribute("Especie", "Eciton") end
	local b = buscar("Equipo", "Jugar") b.Activated:Fire() -- sin que la pantalla se entere antes
	cuadros(0.5) ver(not yoEn() and buscar("Equipo", "Letrero").Text == "ESCOGE OTRA", "le ganaron el lugar: lo dice luego luego", buscar("Equipo", "Letrero").Text)
	tocar("Equipo", "Panel4", "Myrmecocystus") cuadros(0.2) tocar("Equipo", "Jugar") cuadros(0.5) ver(yoEn() ~= nil, "con otra sí entra")
end

---------------------------------------------------------------- al morir
RE:SetAttribute("Empieza", nil)
for _, g in JUG.PlayerGui:GetChildren() do g:Destroy() end
task.spawn(CARGAR_RENACER) cuadros(0.3)
ver(not buscar("Renacer").Enabled, "viva no se ve")
local function matar()
	JUG:SetAttribute("ADN", 4)
	local u = todasLasUnidades[JUG.Character]
	assert(u, "sin hormiga")
	u.hum.Health = 0
	avanzar(0.1)
end
cuadros(1)
JUG:SetAttribute("Especie", "Solenopsis")
matar() cuadros(0.3)
ver(buscar("Renacer").Enabled and buscar("Renacer", "Castas").Visible, "al morir salen las castas")
-- con los datos de una muerte de verdad
R.Murio:FireClient(JUG, "Ana", 1.5, 5, false, { especie = "Paraponera", forma = 4, con = "Tiro de bala" }) cuadros(0.3)
ver(buscar("Renacer", "Titulo").Text == "Te mató Ana" and buscar("Renacer", "Detalle").Text == "Bala Supermajor, con Tiro de bala", "quién y con qué", buscar("Renacer", "Detalle").Text)
JUG:SetAttribute("ADN", 2.9) cuadros(0.2)
enTodas("muerte")
medirPantalla(PANTALLAS[1]) cuadros(0.4)
tocar("Renacer", "Casta4") cuadros(0.2) ver(buscar("Renacer", "Estado").Cara.TextLabel.Text == "Toca una casta para renacer", "la que no alcanza no se escoge")
tocar("Renacer", "Cambiar") cuadros(0.2) ver(buscar("Renacer", "Todas").Visible, "enseña las demás")
enTodas("cambiar", function() if not buscar("Renacer", "Todas").Visible then tocar("Renacer", "Cambiar") cuadros(0.2) end end)
medirPantalla(PANTALLAS[1]) cuadros(0.4)
tocar("Renacer", "Todas", "Formica") cuadros(0.3) ver(JUG:GetAttribute("Especie") == "Formica" and buscar("Renacer", "Castas").Visible and buscar("Renacer", "Que").Text:find("ÁCIDA"), "cambia a la Ácida y regresa a las castas", JUG:GetAttribute("Especie"), buscar("Renacer", "Que").Text)
do -- se la ganan entre que la toca y que el servidor contesta
	tocar("Renacer", "Cambiar") cuadros(0.1)
	for n = 1, 3 do otras[n]:SetAttribute("Colonia", yoEn()) otras[n]:SetAttribute("Especie", "Camponotus") end
	local b = buscar("Renacer", "Todas", "Camponotus")
	local E = require(RE.ElegirHormiga)
	local llena = E.llena E.llena = function() return false end b.Activated:Fire() E.llena = llena -- la pantalla la veía libre y el servidor dice que no
	cuadros(2) ver(buscar("Renacer", "Todas").Visible and buscar("Renacer", "Que").Text == "Toca la hormiga que quieras", "no se pudo: regresa a las demás")
	tocar("Renacer", "Cambiar") cuadros(0.1)
end
-- invitación de alguien del otro equipo
ana:SetAttribute("Colonia", 3 - yoEn()) avanzar(11)
pide(ana, "no", 1) pide(ana, "invitar", 1) cuadros(0.3)
ver(buscar("Renacer", "TeInvitan").Visible and buscar("Renacer", "Nota").Text:find("próxima partida"), "invita del otro equipo: avisa que es en la próxima", buscar("Renacer", "Nota").Text)
enTodas("muerteinvitan")
medirPantalla(PANTALLAS[1]) cuadros(0.4)
do local c = yoEn() tocar("Renacer", "TeInvitan", "Aceptar") cuadros(0.3) ver(JUG:GetAttribute("Grupo") == ana:GetAttribute("Grupo") and yoEn() == c, "acepta y no cambia de equipo") end
tocar("Renacer", "Casta2") cuadros(0.3) ver(buscar("Renacer", "Estado").Cara.TextLabel.Text:find("Renac") ~= nil, "renaces de Soldado", buscar("Renacer", "Estado").Cara.TextLabel.Text)
enTodas("elegida")
---------------------------------------------------------------- con control: siempre hay un botón marcado, B regresa, y jugando no queda ninguno
do
	local Mando = require(RE.Mando)
	local GS = game:GetService("GuiService")
	local function b() UIS.InputBegan:Fire({ KeyCode = Enum.KeyCode.ButtonB, UserInputType = { Name = "Gamepad1" } }, false) cuadros(0.3) end
	local function marcado() local o = GS.SelectedObject return o and o.Name end
	ver(marcado() == nil, "sin control no se marca nada")
	UIS.__p.PreferredInput = Enum.PreferredInput.Gamepad
	matar() cuadros(0.3) R.Murio:FireClient(JUG, "Ana", 1.5, 5, false, nil) cuadros(0.2)
	ver(marcado() == nil, "recién muerta no marca: que el salto no escoja")
	cuadros(0.8) ver(marcado() == "Casta1", "luego marca la primera casta", marcado())
	ver(buscar("Renacer", "Estado").Cara.TextLabel.Text == "Escoge una casta para renacer", "dice escoge y no toca")
	tocar("Renacer", "Cambiar") cuadros(0.3) ver(marcado() == JUG:GetAttribute("Especie"), "en las demás, la que traes", marcado(), JUG:GetAttribute("Especie"))
	foto("iphone14-control")
	b() ver(buscar("Renacer", "Castas").Visible and marcado() == "Casta1", "B regresa a las castas", marcado())
	tocar("Renacer", "Invitar") cuadros(0.3) ver(buscar("Lista") and GS.SelectedObject:IsDescendantOf(buscar("Lista")), "la lista de amigos se queda con lo marcado", marcado())
	b() ver(not buscar("Lista") and marcado() == "Casta1", "B cierra la lista", marcado())
	buscar("Renacer").Enabled = false cuadros(0.3) ver(marcado() == nil and not Mando.enMenu(), "jugando no queda nada marcado", marcado())
	alMenu(10) cuadros(0.3) ver(marcado() == "Jugar", "al entrar, JUGAR", marcado())
	tocar("Equipo", "Tanque") cuadros(0.3) ver(buscar("Equipo", "Panel2").Visible, "abre Tanque")
	b() ver(not buscar("Equipo", "Panel2").Visible, "B lo cierra")
	UIS.__p.PreferredInput = Enum.PreferredInput.Touch cuadros(0.3) ver(marcado() == nil, "al soltar el control se quita la marca", marcado())
end
do
	local n = 0
	for _, e in ipairs(errores) do if not e:find("sin hormiga", 1, true) then n += 1 print("  ", e) end end -- eso es por ir entrando justo cuando el servidor revisa
	ver(n == 0, "sin errores", n)
end
print("bien", ok, "mal", bad)
