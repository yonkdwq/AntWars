-- ModuleScript en ReplicatedStorage. Cómo muere cada bicho y cómo se arrastra la gallina ciega. Solo dibujo; lo llama Cliente.
-- Cada muerte es una función del tiempo desde que murió, no de los cuadros: da igual si el teléfono va lento.
-- El cuerpo siempre descansa en el piso: "apoyo" mide su punto más bajo con cualquier giro, así no se hunde ni flota.
local TweenService = game:GetService("TweenService")
local RS = game:GetService("ReplicatedStorage")
local Sonidos = require(RS:WaitForChild("Sonidos"))
local TACTIL = game:GetService("UserInputService").TouchEnabled

local Bichos = {}
local ang, sen, cos, pi, exp = CFrame.Angles, math.sin, math.cos, math.pi, math.exp

-- de 0 a 1 entre a y b, suave
local function paso(t, a, b)
	local k = math.clamp((t - a) / (b - a), 0, 1)
	return k * k * (3 - 2 * k)
end
-- de 0 a 1 entre a y b, cada vez más rápido: como cae algo pesado
local function peso(t, a, b)
	local k = math.clamp((t - a) / (b - a), 0, 1)
	return k * k
end
-- un brinco entre a y b
local function brinco(t, a, b)
	local k = (t - a) / (b - a)
	return if k > 0 and k < 1 then 4 * k * (1 - k) else 0
end
-- se queda meciendo desde "a", cada vez menos
local function mece(t, a, ritmo, freno)
	return if t > a then sen((t - a) * ritmo) * exp(-(t - a) * freno) else 0
end

-- patas (derecha; la izquierda es su espejo). giro: hacia adelante o atrás; sube: positivo la alza, negativo la encoge sobre la panza
local function pata(giro, sube) return function(lado) return ang(0, lado * giro, lado * sube) end end
local function patalea(t, lado, i, fuerza, ritmo)
	local f = t * ritmo + i * 1.9 + lado * 1.3
	return sen(f) * 0.5 * fuerza, cos(f * 0.83) * 0.45 * fuerza
end
-- la muerte de casi todos los insectos: patas al aire que patalean cada vez menos y se van encogiendo, una tras otra
local function encoge(t, lado, i, desde, cada, freno)
	local orden = ((i - 1) * 2 + (if lado == 1 then 1 else 0)) * 5 % 6
	local k = paso(t, desde + orden * cada, desde + orden * cada + 0.45)
	local a, b = patalea(t, lado, i, exp(-math.max(0, t - 0.3) * freno) * (1 - k), 24)
	local tic = if t < desde + 2 then math.max(0, sen(t * 11 + orden * 2.3) - 0.8) * 1.2 * k else 0 -- últimos espasmos
	return pata(a - (i - 2) * 0.35 * k, b + 0.25 * (1 - k) - (1.3 - tic) * k)(lado)
end

-- cada una regresa: giro, brinco (en escalas), qué tanto la sostienen sus patas (1 = parada, 0 = echada) y a dónde se corre
-- q.lado: 1 o -1, al azar. golpes: segundos en que pega en el piso. fin: cuándo se queda quieta
local M = {}

-- escarabajo: se voltea de golpe y se queda meciendo en el caparazón, como tortuga
M.Escarabajo = {
	golpes = { 0.52 }, fin = 3.6,
	cuerpo = function(t, q)
		local k = peso(t, 0.12, 0.52)
		return ang(0.3 * brinco(t, 0, 0.3), 0, q.lado * (pi * k + 0.6 * mece(t, 0.52, 8.5, 1.5))) * ang(0.16 * mece(t, 0.52, 6, 1.4), 0, 0), 0.9 * brinco(t, 0.08, 0.52) + 0.18 * brinco(t, 0.52, 0.7), 1 - paso(t, 0.05, 0.3)
	end,
	pata = function(t, lado, i) return encoge(t, lado, i, 1.3, 0.14, 0.7) end,
}

-- pinacate: se para de cabeza, como cuando se defiende, tiembla y se va de espaldas
M.Pinacate = {
	golpes = { 1.12 }, fin = 3.4,
	cuerpo = function(t, q)
		local alza, cae = paso(t, 0, 0.4), peso(t, 0.78, 1.12)
		local tiembla = if t < 0.85 then sen(t * 46) * 0.045 * alza else 0
		return ang(-0.8 * alza - (pi - 0.8) * cae + 0.3 * mece(t, 1.12, 9, 2), 0, tiembla + q.lado * 0.16 * mece(t, 1.12, 7, 1.6)), 0.12 * brinco(t, 1.12, 1.3), 1 - paso(t, 0.05, 0.4)
	end,
	pata = function(t, lado, i)
		if t < 0.95 then -- las de atrás se estiran para alzar la panza
			local k = paso(t, 0, 0.4)
			return pata(0, (if i == 3 then -0.55 elseif i == 1 then 0.35 else -0.1) * k)(lado)
		end
		return encoge(t, lado, i, 1.35, 0.1, 1)
	end,
}

-- mayate: cae de espaldas y gira como trompo hasta que se le acaba la cuerda
M.Mayate = {
	golpes = { 0.42 }, fin = 3.4, zumba = 0.02,
	cuerpo = function(t, q)
		local v = math.max(0, t - 0.25)
		local vuelta = q.lado * 11 * (1 - exp(-1.5 * v)) / 1.5
		return ang(0, vuelta, 0) * ang(0.22 * mece(t, 0.42, 13, 1.7), 0, q.lado * (pi * peso(t, 0.05, 0.42) + 0.2 * mece(t, 0.42, 10, 1.5))), 1.1 * brinco(t, 0, 0.42), 1 - paso(t, 0, 0.25)
	end,
	pata = function(t, lado, i) return encoge(t, lado, i, 1.5, 0.12, 0.6) end,
}

-- mosca: sale volando sin control, se estrella de espaldas y zumba en el piso a tirones
M.Mosca = {
	golpes = { 0.95 }, fin = 3.2, zumba = 0,
	cuerpo = function(t, q)
		local v = math.min(t, 0.95)
		local aire = paso(t, 0, 0.15) * (1 - paso(t, 0.75, 0.95))
		local vuelta = q.lado * (13 * v + 4.2 * paso(t, 1.15, 1.5) + 2.6 * paso(t, 1.85, 2.15))
		return ang(0, vuelta, 0) * ang(0.4 * sen(t * 15) * aire, 0, q.lado * (0.5 * sen(t * 19) * aire + pi * peso(t, 0.6, 0.95) + 0.22 * mece(t, 0.95, 12, 2))),
			1.9 * brinco(t, 0, 0.95) + 0.2 * brinco(t, 0.95, 1.12), 1 - paso(t, 0, 0.15),
			Vector3.new(cos(v * 9) - 1, 0, sen(v * 9)) * 0.7 * q.lado * v
	end,
	pata = function(t, lado, i)
		if t < 0.95 then return pata((i - 2) * -0.3, -0.5 + 0.12 * sen(t * 30 + i))(lado) end -- colgando en el aire
		return encoge(t, lado, i, 1.6, 0.07, 0.9)
	end,
	ala = function(t)
		local k = if t < 0.95 then 1 elseif t > 1.15 and t < 1.5 then 0.8 elseif t > 1.85 and t < 2.15 then 0.45 else 0
		return sen(t * 95) * 0.55 * k
	end,
}

-- zancudo: no pesa nada, baja meciéndose como hoja seca y queda de lado con las patotas dobladas
M.Zancudo = {
	golpes = { 1.25 }, fin = 3.2, suave = true,
	cuerpo = function(t, q)
		local baja = math.clamp(t / 1.25, 0, 1)
		local v = sen(baja * pi * 3)
		local aire = 1 - paso(t, 1, 1.25)
		return ang(0.25 * sen(t * 5) * aire, q.lado * 1.3 * baja, q.lado * (0.65 * v * aire + 1.5 * paso(t, 1, 1.3))), 1.7 * sen(math.min(1, baja * 1.25) ^ 0.6 * pi) * (1 - baja * 0.35), 1 - paso(t, 0, 0.3),
			Vector3.new(-v * 0.9 * q.lado * aire, 0, 0)
	end,
	pata = function(t, lado, i, q)
		if t < 1.25 then return pata((i - 2) * -0.25, 0.45 * paso(t, 0, 0.35) + 0.12 * sen(t * 9 + i * 2 + lado))(lado) end
		if lado ~= q.lado then return pata((i - 2) * -0.25, 0.45 - 1.65 * paso(t, 1.25, 1.5))(lado) end -- las de abajo quedan prensadas
		local k = paso(t, 1.25 + i * 0.13, 1.8 + i * 0.13)
		local estira = if i == 3 then brinco(t, 2.1, 2.9) * 0.8 else 0 -- la última pata se estira y se rinde
		return pata((i - 2) * -0.25 * (1 - k), 0.45 - 1.35 * k + estira)(lado)
	end,
	ala = function(t) return if t < 0.3 then sen(t * 95) * 0.5 else 0.25 * paso(t, 1.2, 1.4) end,
}

-- larva de mosca: se retuerce, rueda como barrilito y queda panza arriba
M.LarvaMosca = {
	golpes = { 0.95 }, fin = 2.4, suave = true,
	cuerpo = function(t, q)
		local nervio = 1 - paso(t, 0.55, 0.8)
		local k = paso(t, 0.6, 1.35)
		local giro = q.lado * pi * k
		return ang(0, 0.5 * sen(t * 17) * nervio + 0.35 * q.lado * k, 0) * ang(0.28 * sen(t * 23) * nervio, 0, 0.55 * sen(t * 14) * nervio + giro + 0.25 * mece(t, 1.35, 9, 2.6)), 0.35 * math.abs(sen(t * 13)) * nervio, 0,
			Vector3.new(-0.9 * giro, 0, 0)
	end,
	pata = function(t, lado, i) return encoge(t, lado, i, 1.2, 0.05, 1.5) end,
}

-- larva de zancudo: fuera del agua coletea como pescado, tres brincos cada vez más chicos
M.LarvaZancudo = {
	golpes = { 0.42, 0.78, 1.04 }, fin = 2.6, suave = true,
	cuerpo = function(t, q)
		local a, b, c = brinco(t, 0, 0.42), brinco(t, 0.42, 0.78), brinco(t, 0.78, 1.04)
		local lado = 1.45 * paso(t, 0.05, 0.4) - 2.9 * paso(t, 0.45, 0.76) + 2.9 * paso(t, 0.8, 1.03)
		local tic = if t > 1.4 and t < 1.75 then sen((t - 1.4) * 36) * 0.14 else 0
		return ang(0, q.lado * (1.1 * paso(t, 0, 0.42) + 0.8 * paso(t, 0.42, 0.78) + 0.4 * paso(t, 0.78, 1.04)) + tic, 0) * ang(0.7 * sen(t * 16) * (a + b * 0.7 + c * 0.4), 0, q.lado * lado), 1.7 * a + 1.1 * b + 0.5 * c, 0
	end,
	pata = function(t, lado, i) return pata(0, 0.4 * sen(t * 20 + i) * (1 - paso(t, 0.9, 1.5)))(lado) end,
}

-- pulgón: la panza le gana, se va de espaldas y se mece de adelante a atrás
M.Pulgon = {
	golpes = { 0.6 }, fin = 3, suave = true,
	cuerpo = function(t, q)
		return ang(pi * 0.95 * peso(t, 0.1, 0.6) + 0.4 * mece(t, 0.6, 9, 1.6), 0, q.lado * 0.2 * brinco(t, 0, 0.5)), 0.5 * brinco(t, 0.1, 0.6), 1 - paso(t, 0, 0.3)
	end,
	pata = function(t, lado, i) return encoge(t, lado, i, 1.2, 0.12, 0.9) end,
}

-- cochinilla: plana como moneda, brinca, se voltea y baila en su orilla hasta quedarse quieta
M.Cochinilla = {
	golpes = { 0.45 }, fin = 2.6, suave = true,
	cuerpo = function(t, q)
		local v = math.max(0, t - 0.45)
		local tira = 0.5 * exp(-1.9 * v) * paso(t, 0.3, 0.45) * (1 - paso(t, 1.9, 2.3))
		local por = q.lado * (8 * v + 5 * v * v) -- mientras más plana, más rápido baila
		return ang(0, por, 0) * ang(tira, 0, 0) * ang(0, -por, 0) * ang(pi * paso(t, 0.02, 0.42), 0, 0), 1.9 * brinco(t, 0, 0.45), 0
	end,
	pata = function(t, lado, i) return encoge(t, lado, i, 1.1, 0.1, 0.9) end,
}

-- garrapata: se pone tiesa con las ocho patas abiertas, se va de espaldas y las cierra todas de golpe, como puño
M.Garrapata = {
	golpes = { 0.78 }, fin = 3, suave = true,
	cuerpo = function(t, q)
		local tieso = if t < 0.4 then sen(t * 60) * 0.05 else 0
		return ang(pi * peso(t, 0.35, 0.78) + 0.35 * mece(t, 0.78, 8, 1.7), 0, tieso + q.lado * 0.25 * mece(t, 0.78, 6, 1.5)), 0.45 * brinco(t, 0.35, 0.78), 1 - paso(t, 0.3, 0.6)
	end,
	pata = function(t, lado, i)
		local abre, cierra = paso(t, 0, 0.12), paso(t, 1.25, 1.42)
		local afloja = 0.25 * paso(t, 1.6, 2.6)
		return pata((i - 2.5) * -0.3 * cierra, 0.7 * abre - (2.0 - afloja) * cierra + 0.05 * sen(t * 50) * abre * (1 - cierra))(lado)
	end,
}

-- grillo topo: quiere enterrarse, escarba cada vez más lento y se vence de lado
M.GrilloTopo = {
	golpes = { 1.4 }, fin = 3.4, escarba = 1,
	cuerpo = function(t, q)
		local clava, vence = paso(t, 0, 0.25), peso(t, 1, 1.4)
		local fuerza = clava * (1 - paso(t, 0.7, 1.05))
		return ang(-0.36 * clava * (1 - vence) + 0.05 * sen(t * 30) * fuerza, 0.1 * sen(t * 15) * fuerza + q.lado * 0.3 * vence, q.lado * (1.75 * vence + 0.22 * mece(t, 1.4, 9, 2.4))), -0.22 * clava * (1 - vence) + 0.12 * brinco(t, 1.4, 1.58), 0.45 * (1 - paso(t, 0.8, 1.2))
	end,
	pata = function(t, lado, i, q)
		if i > 1 then
			local k = paso(t, 1.3 + i * 0.15, 1.9 + i * 0.15)
			return pata((i - 2) * -0.3 * k, 0.3 * paso(t, 0, 0.3) - 1.3 * k)(lado)
		end
		local viva = 1 - paso(t, 0.7, 1.2)
		local ultima = if lado == -q.lado then brinco(t, 1.95, 2.5) else 0 -- un último zarpazo
		return pata(0.7 * sen(t * (24 - 9 * math.min(t, 1)) + lado * 1.57) * viva + 0.6 * ultima, 0.3 * viva + 0.35 * ultima)(lado)
	end,
}

-- cría de grillo topo: se le doblan las manitas, da un brinquito y cae de costado
M.CriaTopo = {
	golpes = { 0.75 }, fin = 2.6, suave = true,
	cuerpo = function(t, q)
		return ang(-0.4 * paso(t, 0, 0.2) * (1 - paso(t, 0.4, 0.7)), q.lado * 0.7 * paso(t, 0.35, 0.8), q.lado * (0.14 * sen(t * 32) * (1 - paso(t, 0.3, 0.45)) + 1.6 * peso(t, 0.4, 0.75) + 0.25 * mece(t, 0.75, 11, 3))), 0.9 * brinco(t, 0.35, 0.75) + 0.15 * brinco(t, 0.75, 0.9), 0.5 * (1 - paso(t, 0.1, 0.4))
	end,
	pata = function(t, lado, i) return encoge(t, lado, i, 1, 0.1, 1.2) end,
}

-- termita: corre sin fuerzas, se barre de cara y se hace bolita. Corta: en su marcha caen muchas
M.Termita = {
	golpes = { 0.4 }, fin = 1.9, suave = true,
	cuerpo = function(t, q)
		local k = paso(t, 0, 0.55)
		return ang(-0.3 * brinco(t, 0, 0.6), q.lado * 0.9 * k, 0) * ang(0, 0, q.lado * (1.65 * peso(t, 0.1, 0.42) + 0.3 * mece(t, 0.42, 11, 3.2))), 0.3 * brinco(t, 0.05, 0.4), 1 - paso(t, 0, 0.2), Vector3.new(0, 0, -1.3 * k)
	end,
	pata = function(t, lado, i) return encoge(t, lado, i, 0.6, 0.07, 1.6) end,
}

-- termita soldado: le pesa la cabezota. Cabecea contra el piso dos veces y se va de lado
M.TermitaSoldado = {
	golpes = { 0.3, 0.72, 1.15 }, fin = 2.8,
	cuerpo = function(t, q)
		local cabeceo = peso(t, 0.05, 0.3) - 0.75 * paso(t, 0.32, 0.55) + 0.75 * peso(t, 0.55, 0.72)
		local vence = peso(t, 0.82, 1.15)
		return ang(-0.42 * cabeceo * (1 - vence), 0, 0) * ang(0, q.lado * 0.4 * vence, q.lado * (1.6 * vence + 0.2 * mece(t, 1.15, 9, 2.6))), 0.1 * brinco(t, 1.15, 1.32), 0.35 * (1 - paso(t, 0.6, 1))
	end,
	pata = function(t, lado, i)
		if t < 0.9 then return pata(0, (if i == 1 then 0.55 else -0.15) * paso(t, 0, 0.3))(lado) end
		return encoge(t, lado, i, 1.15, 0.09, 1.4)
	end,
	pinzas = function(t) return 0.12 + 0.6 * brinco(t, 0.3, 0.72) + 0.45 * brinco(t, 0.75, 1.15) + 0.25 * paso(t, 1.2, 1.8) end,
}

-- gallina ciega: se estira toda, tiembla y se enrosca de golpe; rueda, y al final se afloja
M.GallinaCiega = {
	golpes = { 0.95 }, fin = 2.8, suave = true,
	cuerpo = function(t, q)
		local tensa = paso(t, 0, 0.3) * (1 - paso(t, 0.5, 0.62))
		return ang(0, q.lado * 1.5 * paso(t, 0.55, 1.3), 0) * ang(0.05 * sen(t * 50) * tensa, 0, q.lado * (pi * paso(t, 0.6, 0.95) + 0.3 * mece(t, 0.95, 9, 2.4))), 1.3 * brinco(t, 0.55, 0.95) + 0.2 * brinco(t, 0.95, 1.12), 0
	end,
	pata = function(t, lado, i) return encoge(t, lado, i, 1.1, 0.06, 1) end,
	curva = function(t) return 1 - 1.15 * paso(t, 0, 0.3) + 1.4 * peso(t, 0.5, 0.66) - 0.4 * paso(t, 1.4, 2.6) end,
}

-- araña: se alza con las patas de adelante, se tambalea, se le vencen las de un lado y se desploma de espaldas
M.Arana = {
	golpes = { 1.55 }, fin = 5, grande = true,
	cuerpo = function(t, q)
		local alza = paso(t, 0, 0.35) * (1 - paso(t, 0.55, 0.85))
		local tambalea = 0.24 * sen(t * 9) * paso(t, 0.35, 0.55) * (1 - paso(t, 0.95, 1.15))
		return ang(0.5 * alza + 0.1 * mece(t, 1.55, 6, 1.6), q.lado * 0.35 * paso(t, 0.8, 1.55), q.lado * (tambalea + 0.35 * paso(t, 0.85, 1.1) + (pi - 0.35) * peso(t, 1.1, 1.55) + 0.2 * mece(t, 1.55, 7, 1.5))),
			0.25 * alza + 0.9 * brinco(t, 1.1, 1.55) + 0.18 * brinco(t, 1.55, 1.8), 1 - 0.45 * paso(t, 0.8, 1.05) - 0.55 * paso(t, 1.1, 1.4)
	end,
	pata = function(t, lado, i, q)
		if t < 1.1 then
			local alza = paso(t, 0, 0.35) * (1 - paso(t, 0.55, 0.85))
			local vence = if lado == -q.lado then paso(t, 0.8 + i * 0.04, 1.05) else 0
			local a, b = patalea(t, lado, i, 0.55 * paso(t, 0.1, 0.4), 21)
			return pata(a * (if i <= 2 then 1 else 0.4), (if i <= 2 then 0.75 * alza + b * alza else b * 0.3) + 0.55 * vence)(lado)
		end
		local orden = ((i - 1) * 2 + (if lado == 1 then 1 else 0)) * 3 % 8
		local k = paso(t, 1.7 + orden * 0.17, 2.3 + orden * 0.17)
		local a, b = patalea(t, lado, i, exp(-(t - 1.1) * 0.9) * (1 - k), 19)
		local tic = if t < 4.2 then math.max(0, sen(t * 9 + orden * 2.3) - 0.75) * 0.8 * k else 0
		return pata(a - (i - 2.5) * 0.35 * k, b + 0.4 * (1 - k) - (1.35 - tic) * k - 0.18 * paso(t, 3.9, 4.1))(lado) -- al final se aprietan todas juntas
	end,
	pinzas = function(t) return 0.12 + 0.6 * brinco(t, 0, 0.8) + 0.3 * paso(t, 1.6, 2.6) end,
}

---------------------------------------------------------------- piso, tierra que salta y alas
local rayo = RaycastParams.new()
rayo.FilterType = Enum.RaycastFilterType.Include

-- las piezas del cuerpo vistas desde el tórax; patas, antenas y alas delgadas no cuentan
local FUERA = { Femur = true, Tibia = true, Tarso = true, Pata = true, Rodilla = true, Canilla = true, Nudo = true, Antena = true, Brazo = true, Pala = true, Diente = true, Canto = true, Cerda = true, Filamento = true, Colita = true, Aguja = true, Trompa = true, Cuenta = true, Maza = true, Hoja = true, Nervio = true, Vena = true, Casco = true }
local function medir(m, torax, s)
	local lista = {}
	for _, p in m:GetChildren() do
		if p:IsA("BasePart") and p:GetAttribute("Visual") and not FUERA[p.Name] and math.min(p.Size.X, p.Size.Y, p.Size.Z) > 0.13 * s then
			local c, h = torax.CFrame:ToObjectSpace(p.CFrame), p.Size / 2
			table.insert(lista, { p = c.Position, x = c.XVector * h.X, y = c.YVector * h.Y, z = c.ZVector * h.Z })
		end
	end
	return lista
end
-- cuánto hay del centro del tórax al punto más bajo del cuerpo con ese giro
local function apoyo(lista, giro)
	local arriba = Vector3.new(giro.XVector.Y, giro.YVector.Y, giro.ZVector.Y)
	local bajo = 0
	for _, e in lista do
		local y = arriba:Dot(e.p) - math.abs(arriba:Dot(e.x)) - math.abs(arriba:Dot(e.y)) - math.abs(arriba:Dot(e.z))
		if y < bajo then bajo = y end
	end
	return -bajo
end

-- terrones del color del piso donde cayó. Pocos, y menos en celular
local function terrones(pos, color, s, grande)
	local n = if grande then (if TACTIL then 7 else 12) else (if TACTIL then 3 else 5)
	local tam, abre = if grande then 0.27 * s else 0.16 + 0.1 * s, if grande then 2 * s else 0.9 * s
	for i = 1, n do
		local a = (i + math.random() * 0.6) / n * pi * 2
		local dir, lado = Vector3.new(cos(a), 0, sen(a)), tam * (0.7 + math.random() * 0.8)
		local q = Instance.new("Part")
		q.Name, q.Anchored, q.CanCollide, q.CanQuery, q.CanTouch, q.CastShadow = "Polvo", true, false, false, false, false
		q.Size, q.Material, q.Color = Vector3.one * lado, Enum.Material.SmoothPlastic, color:Lerp(Color3.new(0, 0, 0), math.random() * 0.25)
		q.CFrame = CFrame.new(pos + dir * abre)
		q.Parent = workspace
		TweenService:Create(q, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { CFrame = CFrame.new(pos + dir * abre * 2 + Vector3.new(0, (0.3 + math.random() * 0.6) * math.min(s, 2), 0)) * ang(a, a, 0), Size = Vector3.one * 0.05 }):Play()
		game.Debris:AddItem(q, 0.6)
	end
end

local function preparar(m, d, s, giroViva)
	local torax = d.cuerpo.Part1
	local piso = d.raiz.Position.Y - 1.5 * s
	local mundo = workspace:FindFirstChild("Mundo")
	rayo.FilterDescendantsInstances = { mundo, workspace.Terrain }
	local toque = workspace:Raycast(d.raiz.Position, Vector3.new(0, -40, 0), rayo)
	local q = {
		forma = M[m:GetAttribute("Molde") or ""] or (if #d.patas >= 8 and s > 2 then M.Arana else M.Escarabajo),
		lado = if math.random() < 0.5 then -1 else 1,
		piso = if toque then toque.Position.Y else piso, color = if toque then toque.Instance.Color else Color3.fromRGB(104, 80, 58),
		piezas = medir(m, torax, s), giro = giroViva, patas = {}, golpe = 1, alas = {}, curva = d.curva or 1, corre = d.corre or Vector3.zero,
	}
	-- en una cuesta cae acostada en la cuesta; si iba trepando un muro, no
	local _, inclinada = giroViva:ToAxisAngle()
	q.cuesta = if math.abs(inclinada) < 0.6 then giroViva else CFrame.identity
	for _, p in d.patas do q.patas[p] = p.Transform end
	if q.forma.ala then
		for _, x in m:GetChildren() do
			if x.Name == "Ala" or x.Name == "Punta" or x.Name == "Nervio" or x.Name == "Vena" then
				local w = x:FindFirstChildOfClass("Weld")
				if w and w.Part0 then
					local base = torax.CFrame:ToObjectSpace(w.Part0.CFrame)
					local en = base * w.C0
					if math.abs(en.X) > 0.1 * s then table.insert(q.alas, { w = w, base = base:Inverse(), en = en, bisagra = CFrame.new(math.sign(en.X) * 0.35 * s, en.Y, 0), lado = math.sign(en.X) }) end
				end
			end
		end
	end
	return q
end

-- un cuadro de la muerte: t segundos desde que murió. Mueve patas, alas y pinzas y regresa el Transform del cuerpo.
-- giroViva: cómo iba inclinada; cerca: false si está lejos y no hace falta que suene ni salte tierra
function Bichos.morir(m, d, s, t, giroViva, cerca)
	local q = d.muerte
	if not q then
		q = preparar(m, d, s, giroViva)
		d.muerte = q
		if q.forma.zumba and cerca then Sonidos.tocar("alas", d.raiz, 1.15) end
	end
	local f = q.forma
	t = math.min(t, f.fin) -- ya quieta
	local entra = math.min(1, t / 0.12)
	for _, p in d.patas do
		local lado, i = p:GetAttribute("Lado"), p:GetAttribute("Indice")
		if lado then
			local c = f.pata(t, lado, i, q)
			p.Transform = if entra < 1 and q.patas[p] then q.patas[p]:Lerp(c, entra) else c
		end
	end
	if f.ala and not q.sinAlas then
		local a = f.ala(t)
		for _, x in q.alas do
			x.w.C0 = x.base * x.bisagra * ang(0, 0, x.lado * a) * x.bisagra:Inverse() * x.en
		end
		q.sinAlas = t >= f.fin
	end
	if d.mi and d.md then
		local abre = if f.pinzas then f.pinzas(t) else 0.12
		d.mi.Transform, d.md.Transform = ang(0, abre, 0), ang(0, -abre, 0)
	end
	if d.anillos and f.curva then -- empieza desde como iba: estirada o enroscada
		Bichos.enroscar(d, q.curva + (f.curva(t) - q.curva) * paso(t, 0, 0.2), 0, 0)
	end
	-- tierra y golpe al caer
	local toca = f.golpes[q.golpe]
	if toca and t >= toca then
		q.golpe += 1
		if cerca and t < toca + 0.3 then
			local donde = Vector3.new(d.raiz.Position.X, q.piso + 0.1, d.raiz.Position.Z)
			terrones(donde, q.color, s, f.grande)
			Sonidos.tocar(if f.grande then "desplome" else "caida", donde, if f.grande then nil else (if f.suave then 1.25 else 0.9) / math.sqrt(s) * (1 + 0.15 * (q.golpe - 2)))
		end
	end
	if f.escarba and cerca and t < f.escarba and t > (q.tierra or 0.1) then
		q.tierra = t + 0.28
		terrones(d.raiz.CFrame * Vector3.new(0, 0, -2 * s) * Vector3.new(1, 0, 1) + Vector3.new(0, q.piso + 0.1, 0), q.color, s * 0.6, false)
	end
	local giro, sube, parada, corre = f.cuerpo(t, q)
	if entra < 1 then giro = (q.cuesta:Inverse() * q.giro):Lerp(giro, entra) end
	-- altura del tórax sobre el piso: la que tenía parada, o la que pide el cuerpo echado
	local c0 = d.cuerpo.C0.Y
	local viva = (d.c0 or d.cuerpo.C0).Y + 1.5 * s
	if not q.echada or t < f.fin then
		q.echada = apoyo(q.piezas, giro)
		if entra < 1 then q.echada = viva + (q.echada - viva) * entra end
	end
	local y = math.max(0, d.raiz.Position.Y - 1.5 * s - q.piso) -- murió en el aire: el servidor la va bajando
		+ q.echada + (viva - q.echada) * parada + sube * s
	corre = (if corre then corre * s else Vector3.zero) + q.corre * (1 - paso(t, 0.1, 0.6))
	-- el piso queda debajo de la raíz; en una cuesta todo se inclina alrededor de ese punto
	local suelo = q.piso - d.raiz.Position.Y - c0
	return CFrame.new(0, suelo, 0) * q.cuesta * CFrame.new(corre.X, y, corre.Z) * giro
end

---------------------------------------------------------------- gallina ciega
-- Su cuerpo es una C de anillos. Echada descansa enroscada; para andar se desenrosca y avanza a empujones:
-- se estira, y una joroba le corre de la cola a la cabeza mientras recoge lo de atrás.
-- Los anillos traen un motor "Anillo" con su orden (Cuerpos): aquí se calcula dónde va cada uno según la curva.
function Bichos.anillos(m, d, s)
	if m:GetAttribute("Molde") ~= "GallinaCiega" then return end
	local lista = {}
	for _, x in m:GetDescendants() do
		if x:IsA("Motor6D") and x.Name == "Anillo" then table.insert(lista, x) end
	end
	if #lista < 2 then return end
	table.sort(lista, function(a, b) return a:GetAttribute("Orden") < b:GetAttribute("Orden") end)
	local antes, vuelta = d.cuerpo.Part1:GetAttribute("Cuello"), 0
	d.anillos = { cuello = antes, s = s }
	for _, x in lista do
		local p = x.C0.Position
		local v = (p - antes) * Vector3.new(1, 0, 1)
		local a = math.atan2(v.X, v.Z) -- 0 = derecho hacia atrás
		a += math.round((vuelta - a) / (2 * pi)) * 2 * pi -- sin brincar de 180 a -180
		table.insert(d.anillos, { m = x, p = p, a = a, largo = v.Magnitude })
		antes, vuelta = p, a
	end
	local n = #d.anillos
	for i, e in d.anillos do
		if type(i) == "number" then e.gira = if i < n then (e.a + d.anillos[i + 1].a) / 2 else e.a end
	end
end

-- curva: 1 = su C de siempre, 0 = derecha. fase y anda: la joroba que le recorre el cuerpo
function Bichos.enroscar(d, curva, fase, anda)
	local s = d.anillos.s
	local p = d.anillos.cuello
	for i, e in ipairs(d.anillos) do
		local ola = sen(fase + i * 0.75)
		local a = e.a * curva + 0.16 * anda * sen(fase * 0.5 + i * 0.6)
		p += Vector3.new(sen(a), 0, cos(a)) * e.largo * (1 + 0.14 * anda * ola)
		local sube = math.max(0, cos(fase + i * 0.75)) * 0.3 * s * anda * math.min(1, i / 3)
		e.m.Transform = CFrame.new(p.X - e.p.X, sube, p.Z - e.p.Z) * ang(0, e.gira * curva - e.gira, 0)
	end
end

-- viva: paso va de 0 (quieta) a 1 (andando). Regresa cuánto se corre el cuerpo para que siga centrado en su lugar
function Bichos.arrastrar(d, s, dt, anda)
	d.estira = (d.estira or 0) + (anda - (d.estira or 0)) * (1 - exp(-dt * 5))
	local k = d.estira
	local fase = d.fase * 1.15
	local curva = 1 + 0.03 * sen(os.clock() * 2.4) * (1 - k) - k * (0.7 + 0.12 * sen(fase)) -- parada solo respira
	Bichos.enroscar(d, curva, fase, k)
	d.curva, d.corre = curva, Vector3.new(0.45 * s * k, 0, (-1.15 - 0.3 * sen(fase)) * s * k)
	return d.corre
end

return Bichos
