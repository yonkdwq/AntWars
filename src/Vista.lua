-- Qué hormigas no hace falta animar en esta pantalla: las que están lejos y además no se ven (atrás de la cámara o
-- tapadas por la tierra, como las de afuera cuando andas en tu hormiguero). Solo es dibujo: el servidor no se entera.
-- Lo usan Cliente (patas, mordida, inclinación) y LabCliente (poses). Los dos leen la hora de cada cosa, no cuadros:
-- al despertar, la postura sale en el momento en que de verdad va.
local Vista = {}

local CERCA, LEJOS = 60, 75 -- studs: a menos de CERCA siempre se anima; para dormirse tiene que pasar de LEJOS
local LADO = 1.25 -- margen a los lados de la pantalla, para que al girar la cámara ya venga caminando
local REVISA = 0.2 -- segundos entre una revisada y otra de si la tapa la tierra

Vista.quietas = false -- la muerte de la reina (CineReina): las demás no se ven, así que no se anima ninguna

local estados = setmetatable({}, { __mode = "k" })
local rayo = RaycastParams.new()
rayo.FilterType = Enum.RaycastFilterType.Include
local cuadro, ojo, mira, abre, salto = 0, Vector3.zero, Vector3.zAxis, 0, 0

-- una vez por cuadro, antes de preguntar
function Vista.mirar(camara)
	local cf = camara.CFrame
	if (cf.Position - ojo).Magnitude > 25 then salto += 1 end -- la cámara brincó (renacer, cinemática): se revisa todo otra vez
	ojo, mira = cf.Position, cf.LookVector
	local alto = math.tan(math.rad(camara.FieldOfView) / 2)
	local v = camara.ViewportSize
	abre = math.cos(math.min(math.pi / 2, math.atan(alto * math.sqrt(1 + (v.X / math.max(1, v.Y)) ^ 2) * LADO) + 0.1))
	cuadro += 1
	if cuadro % 60 == 1 then
		local mundo = workspace:FindFirstChild("Mundo")
		rayo.FilterDescendantsInstances = if mundo then { mundo } else {}
	end
end

-- true si algo opaco tapa ese punto. Lo invisible (pisos de las rampas) no tapa
local function tapado(p)
	local t = workspace:Raycast(ojo, p - ojo, rayo)
	return t ~= nil and t.Instance.Transparency < 0.05
end

function Vista.duerme(m, raiz, escala)
	if Vista.quietas then return true end
	local e = estados[m]
	if not e then
		e = { duerme = false, tapa = 0, revisa = 0, salto = salto }
		estados[m] = e
	end
	local d = raiz.Position - ojo
	local lejos = d.Magnitude
	if lejos < CERCA or (not e.duerme and lejos < LEJOS) then
		e.duerme, e.tapa = false, 0
		return false
	end
	if e.salto ~= salto then e.salto, e.tapa, e.revisa = salto, 0, 0 end
	-- fuera de la pantalla, contando lo que mide el cuerpo
	if d:Dot(mira) < abre * lejos - 4 * escala then
		e.duerme = true
		return true
	end
	local ahora = os.clock()
	if ahora >= e.revisa then
		e.revisa = ahora + REVISA * (0.8 + math.random() * 0.4)
		local p, lado = raiz.Position, d:Cross(Vector3.yAxis)
		lado = if lado.Magnitude > 0.01 then lado.Unit * 2.4 * escala else Vector3.zero
		-- con un punto que se vea basta para animarla
		if tapado(p + Vector3.new(0, 1.5 * escala, 0)) and tapado(p) and tapado(p + lado) and tapado(p - lado) then e.tapa += 1 else e.tapa = 0 end
	end
	e.duerme = e.tapa >= 2
	return e.duerme
end

return Vista
