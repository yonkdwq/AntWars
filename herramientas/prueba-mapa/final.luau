-- arma el mapa como lo hace el juego y escribe todas las piezas, una por línea
local inicio = os.clock()
local Config = require(game.ReplicatedStorage.Config)
local Mundo = require(game.ServerScriptService.Mundo)
Mundo.construir()
MODULOS.Nidos()
MODULOS.Crias()
Mundo.endurecerHongos()
if Mundo.fundir and not SIN_FUNDIR then Mundo.fundir() end
require(game.ServerScriptService.Tierra).armar()
local function texto(v)
	local t = typeof(v)
	if t == "Vector3" then return string.format("%.4f,%.4f,%.4f", v.X, v.Y, v.Z) end
	if t == "Color3" then return string.format("%.4f,%.4f,%.4f", v.R, v.G, v.B) end
	if t == "CFrame" then return texto(v.p) .. "/" .. texto(v.x) .. "/" .. texto(v.y) end
	return if type(v) == "table" and t ~= "EnumItem" then t else tostring(v)
end
local total = 0
local function decir(p, ruta)
	local d = {}
	for k, v in p.d do if type(v) ~= "function" and k ~= "Name" and not k:find("Added") and k ~= "Destroying" then table.insert(d, k .. "=" .. texto(v)) end end
	table.sort(d)
	total += 1
	print(ruta .. p.d.Name .. " " .. p.clase .. " " .. table.concat(d, " "))
	for _, h in p.hijos do decir(h, ruta .. p.d.Name .. "/") end
end
decir(workspace, "")
print("# piezas " .. total .. ", cubos " .. #workspace.Mundo:GetChildren() .. ", ancho " .. Config.ANCHO)
