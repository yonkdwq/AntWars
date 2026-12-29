-- ModuleScript en ReplicatedStorage. Las poses están en coordenadas del molde
-- sin escala, con el suelo en Y=0. Nunca mueven la raíz ni el casco.
local R = { DURACION_MUERTE = 2.4 }
local cf, ang, sen = CFrame.new, CFrame.Angles, math.sin

-- Servidor: en vestirMolde, después de ponerCasco, en lugar del montaje normal.
-- Todos los motores comparten el mismo origen. Los ojos siguen a la cabeza.
function R.montar(raiz, grupos, escala, motor, soldar)
	local cabeza = grupos.Cabeza[1]
	for nombre, piezas in grupos do
		local base = piezas[1]
		if nombre == "OjoI" or nombre == "OjoD" then
			soldar(cabeza, base)
		else
			motor("Reina_" .. nombre, raiz, base, Vector3.new(0, -1.5 * escala, 0))
		end
		for i = 2, #piezas do soldar(base, piezas[i]) end
	end
end

local function paso(t, a, b)
	local x = math.clamp((t-a)/(b-a), 0, 1)
	return x*x*(3-2*x)
end

local function pulso(t, a, b, c)
	return paso(t,a,b) - paso(t,b,c)
end

local function giro(x,y,z, rot)
	return cf(x,y,z) * rot * cf(-x,-y,-z)
end

local function cara(p, cabeza, abrir, antenas)
	p.Cabeza = cabeza
	for _, lado in {"I","D"} do
		local s = if lado == "I" then -1 else 1
		local x,y = antenas(s)
		p["Antena"..lado] = cabeza * giro(s*.43,2.19,-2.16,ang(x,y,0))
		p["Mandibula"..lado] = cabeza * giro(s*.42,1.27,-2.88,ang(0,s*abrir,0))
	end
end

-- t: reloj continuo. b y h: segundos desde la última mordida y herida.
function R.viva(t, vida, b, h)
	local p = {}
	local alarma = 1 - paso(vida,.08,.35)
	local abrir = pulso(b,0,.23,.35)
	local cerrar = pulso(b,.20,.35,.62)
	local dolor = pulso(h,0,.105,.43)
	local respiro = .5+.5*sen(t*3.4)+.15*alarma*sen(t*9)
	p.Torax = cf(0,0,.12*abrir-.28*cerrar+.21*dolor+.035*alarma*sen(t*12))
	p.Gaster = cf(0,0,.045*respiro) * giro(0,1.72,1.9,
		ang(-.038*respiro+.082*dolor+.023*alarma*sen(t*11),0,0))
	local cabeza = p.Torax * giro(0,1.72,-1.37,ang(
		.052*sen(t*3)+.25*abrir-.16*cerrar+.235*dolor+.056*alarma*sen(t*10),
		.08*sen(t*2.4)+.09*alarma*sen(t*9),0))
	cara(p,cabeza,-1.09*abrir+.24*cerrar,function(s)
		return .12*sen(3.3*t+s)+.22*dolor, s*(.21*sen(4*t+s*1.7)+.21*alarma*sen(13*t+s))
	end)
	return p
end

-- La cámara puede muestrear esta misma línea de tiempo sin iniciar otro reloj.
function R.muerte(t)
	t = math.clamp(t,0,R.DURACION_MUERTE)
	local p = {}
	-- Pierde apoyo a la derecha. El impacto sigue sincronizado con CineReina.
	local alza = pulso(t,0,.32,.75)
	local cede = paso(t,.36,.85)
	local intenta = pulso(t,.62,.87,1.13)
	local cae = paso(t,.86,1.36)
	local golpe = pulso(t,1.12,1.36,1.52)
	local rebote = pulso(t,1.36,1.49,1.77)
	local cola = paso(t,1.08,1.68)
	local reflejo = pulso(t,1.84,1.91,2.16)
	local roll = .23*cede-.095*intenta+1.06*cae+.075*golpe-.08*rebote
	p.Torax = cf(-.08*alza+.18*cede+.68*cae,.13*alza-.21*cede+.09*intenta-.365*cae+.075*rebote,.18*alza-.14*cede-.1*cae)
		* giro(0,1.53,0,ang(0,.09*cede,-roll))
		* giro(0,1.64,.86,ang(.13*alza-.084*cede+.06*intenta+.07*cae,0,0))
	p.Gaster = cf(.65*cola,-.095*cede+.13*cola+.059*pulso(t,1.68,1.8,2.08),0)
		* giro(0,1.72,0,ang(0,0,-.78*cola+.07*paso(t,1.68,1.98)))
		* giro(0,1.71,1.9,ang(-.047*alza+.035*intenta,0,0))
	local cabeza = p.Torax * giro(0,1.72,-1.37,ang(
		.43*alza-.24*cede+.16*intenta+.14*cae-.12*golpe+.085*rebote,
		.08*alza-.04*cede-.045*cae+.04*golpe,-.08*cede))
	cara(p,cabeza,-.69*alza-.15*cede-.23*intenta+.09*cae-.12*golpe,function(s)
		local floja = paso(t,.45+s*.08,1.14+s*.08)
		return .19*alza-.29*floja+.13*intenta-.12*golpe+.15*rebote+.12*reflejo,
			s*(.13*alza+.27*floja+.12*cae+.025*golpe-.07*reflejo)
	end)
	for _, lado in {"I","D"} do
		local s = if lado=="I" then -1 else 1
		for k=1,3 do
			local demora = .083*(k-1)
			local apoyo = paso(t,.39+demora,.91+demora)
			local recoge = paso(t,1.03+demora,1.64+demora)
			local tiron = pulso(t,1.76+demora,1.84+demora,2.09+demora)
			local z = -.085*alza+.18*apoyo-.13*intenta+.61*recoge-.14*tiron
			if s>0 then z = -.31*apoyo-.86*cae+.07*rebote end
			local y = -s*(k-2)*(.19*apoyo+.54*recoge-.075*tiron)
			p["Pata"..lado..k] = p.Torax * giro(s*.74,1.46,(k-2)*.68, ang(0,0,z)*ang(0,y,0))
		end
	end
	return p
end

-- Evita que el pie de apoyo atraviese el piso al volcarse el tórax.
-- La pata gira entera desde la cadera, sin estirar las piezas.
local function apoyar(pose, cadera, pie)
	local a, b = pose*cadera, pose*pie
	if b.Y >= .13 then return pose end
	local d = b-a
	local eje = d:Cross(Vector3.yAxis)
	if eje.Magnitude < .001 then return pose end
	local alza = math.asin(math.clamp((.13-a.Y)/d.Magnitude,-1,1))
		- math.asin(math.clamp(d.Y/d.Magnitude,-1,1))
	return cf(a) * CFrame.fromAxisAngle(eje.Unit,alza) * cf(-a) * pose
end

-- Cliente. Llamar una vez por reina cuando ya estén replicados sus 13 motores.
-- Devuelve la función que se llama en PreSimulation con los tiempos en segundos.
function R.preparar(modelo, escala)
	local motores, patas = {}, {}
	for _, m in modelo:GetDescendants() do
		if not m:IsA("Motor6D") then continue end
		local nombre = m.Name:match("^Reina_(.+)$")
		if not nombre then continue end
		motores[nombre] = m
		local lado, indice = nombre:match("^Pata([ID])(%d)$")
		if lado then
			local s = if lado=="I" then -1 else 1
			local k = tonumber(indice)-2
			patas[nombre] = {Vector3.new(s*.74,1.46,k*.68),
				Vector3.new(s*(if k==0 then 2.55 else 2.4),.11,if k<0 then -2.91 elseif k>0 then 3.66 else 0)}
		end
	end
	local cantidad = 0
	for _ in motores do cantidad += 1 end
	if cantidad ~= 13 then return nil end
	local anterior, inicio
	return function(t, vida, desdeMordida, desdeGolpe, desdeMuerte)
		local pose
		if desdeMuerte ~= nil then
			inicio = inicio or anterior
			pose = R.muerte(desdeMuerte)
			if inicio and desdeMuerte < .18 then
				local f = paso(desdeMuerte,0,.18)
				for n, origen in inicio do pose[n] = origen:Lerp(pose[n],f) end
			end
			for nombre, puntos in patas do
				pose[nombre] = apoyar(pose[nombre],puntos[1],puntos[2])
			end
		else
			inicio = nil
			pose = R.viva(t,vida,desdeMordida or math.huge,desdeGolpe or math.huge)
			anterior = pose
		end
		for nombre, m in motores do
			local c = pose[nombre] or CFrame.identity
			m.Transform = c.Rotation + c.Position*escala
		end
	end
end

return R
