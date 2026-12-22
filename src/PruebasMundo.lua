-- En la barra de comandos de Studio, en modo Edit:
-- print(require(game.ServerScriptService.PruebasMundo).correr())
-- Reconstruye workspace.Mundo y workspace.Mapa.
local RunService = game:GetService("RunService")
local Config = require(game.ReplicatedStorage.Config)
local B, W = Config.BLOQUE, Config.ANCHO
local TOTAL = W * W * (Config.ALTO + Config.PROFUNDO)
local AIRE, TIERRA, MADRE = 0, 2, 6

local PruebasMundo = {}

function PruebasMundo.correr()
	local resultado = { ok = 0, fallas = {} }
	if not RunService:IsEdit() then
		table.insert(resultado.fallas, "Detén la partida y ejecuta las pruebas en modo Edit.")
		return resultado
	end

	local listo, Mundo = pcall(function()
		-- Cada ejecución necesita sus propias tablas de piezas y golpes.
		local mundo = require(game.ServerScriptService.Mundo:Clone())
		mundo.construir()
		return mundo
	end)
	if not listo then
		table.insert(resultado.fallas, "Construcción del mundo: " .. tostring(Mundo))
		return resultado
	end

	local function probar(nombre, prueba)
		local paso, errorPrueba = pcall(prueba)
		if paso then
			resultado.ok += 1
		else
			table.insert(resultado.fallas, nombre .. ": " .. tostring(errorPrueba))
		end
	end

	-- Config.punto da el piso de la celda, no su centro.
	local medioBloque = Vector3.new(0, B / 2, 0)
	probar("Índices y centros", function()
		for idx = 0, TOTAL - 1 do
			local pos = Mundo.centro(idx)
			if Mundo.indiceDe(pos) ~= idx then
				error("el centro " .. tostring(pos) .. " no vuelve al índice " .. idx)
			end
		end
		for _, capa in { 1 - Config.ALTO, 1, Config.PROFUNDO } do
			local pos = Config.punto(1, 0, W - 1, capa) + medioBloque
			local idx = Mundo.indiceDe(pos)
			assert(idx and Mundo.centro(idx) == pos, "centro incorrecto en la capa " .. capa)
		end
	end)

	probar("Límites del mapa", function()
		local lado = (W / 2 + 0.5) * B
		local arriba = (Config.ALTO + 0.5) * B
		local abajo = -(Config.PROFUNDO + 0.5) * B
		for _, pos in {
			Vector3.new(lado, 0, 0), Vector3.new(-lado, 0, 0),
			Vector3.new(0, arriba, 0), Vector3.new(0, abajo, 0),
			Vector3.new(0, 0, lado), Vector3.new(0, 0, -lado),
		} do
			assert(Mundo.indiceDe(pos) == nil, "se aceptó la posición exterior " .. tostring(pos))
		end
	end)

	-- Columnas distintas en la zona plana entre los dos hormigueros.
	local function celda(capa, desplazamiento)
		local medio = W // 2
		local piso = Config.punto(1, medio + desplazamiento, medio, capa)
		return assert(Mundo.indiceDe(piso + medioBloque), "celda fuera del mapa")
	end

	probar("Restaurar el mapa", function()
		local original = buffer.create(TOTAL)
		for idx = 0, TOTAL - 1 do buffer.writeu8(original, idx, Mundo.tipo(idx)) end

		local quitar, poner = celda(1, -3), celda(0, -2)
		local tipo = Mundo.tipo(quitar)
		assert(Mundo.golpear(quitar, Config.TIPOS[tipo].dureza) == tipo, "no se pudo cavar")
		assert(Mundo.poner(poner), "no se pudo añadir tierra")
		assert(Mundo.tipo(quitar) == AIRE and Mundo.tipo(poner) == TIERRA, "faltan cambios que restaurar")

		Mundo.restaurar()
		for idx = 0, TOTAL - 1 do
			if Mundo.tipo(idx) ~= buffer.readu8(original, idx) then
				error("no se recuperó el tipo original en el índice " .. idx)
			end
		end
	end)

	probar("Dureza acumulada", function()
		local idx = celda(1, -1)
		local tipo = Mundo.tipo(idx)
		local dureza = Config.TIPOS[tipo].dureza
		assert(Mundo.golpear(idx, dureza - 1) == nil, "se rompió antes de tiempo")
		assert(Mundo.tipo(idx) == tipo, "cambió con un golpe parcial")
		assert(Mundo.golpear(idx, 1) == tipo, "no devolvió el tipo al alcanzar la dureza")
		assert(Mundo.tipo(idx) == AIRE, "el cubo roto sigue ocupado")
	end)

	probar("Roca madre", function()
		local idx = celda(Config.PROFUNDO, 0)
		assert(Mundo.tipo(idx) == MADRE, "falta roca madre en el fondo")
		assert(Mundo.golpear(idx, math.huge) == nil, "se rompió la roca madre")
		assert(Mundo.tipo(idx) == MADRE, "cambió el fondo")
	end)

	probar("Poner en una celda ocupada", function()
		local idx = celda(1, 1)
		local tipo = Mundo.tipo(idx)
		assert(tipo ~= AIRE, "falta el cubo de superficie")
		assert(Mundo.poner(idx) == false, "se aceptó una celda ocupada")
		assert(Mundo.tipo(idx) == tipo, "se reemplazó el cubo")
	end)

	probar("Poner sin apoyo", function()
		local idx = celda(-1, 2)
		assert(Mundo.tipo(idx) == AIRE, "la celda de prueba está ocupada")
		assert(Mundo.poner(idx) == false, "se aceptó tierra flotante")
		assert(Mundo.tipo(idx) == AIRE, "apareció tierra sin apoyo")
	end)

	probar("Poner con apoyo", function()
		local idx = celda(0, 3)
		assert(Mundo.tipo(idx) == AIRE and Mundo.tipo(celda(1, 3)) ~= AIRE, "falta espacio o apoyo")
		assert(Mundo.poner(idx) == true, "se rechazó una celda válida")
		assert(Mundo.tipo(idx) == TIERRA, "no se colocó tierra")
	end)

	-- Limpiar también cuando una comprobación interrumpe la prueba.
	local limpio, errorLimpieza = pcall(Mundo.restaurar)
	if not limpio then
		table.insert(resultado.fallas, "Limpieza final: " .. tostring(errorLimpieza))
	end
	return resultado
end

return PruebasMundo
