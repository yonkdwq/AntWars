-- Sacrificio de la Cephalotes con un paso de mentiras: el hueco en el origen y la despensa hacia -Z
local ok, bad = 0, 0
local function ver(c, t, ...) if c then ok += 1 else bad += 1 print("  FALLA", t, ...) end end
avanzar(0.5) limpiar() avanzar(0.2)
local paso = CFrame.new(C0.X, C0.Y, C0.Z)
TIERRA = { paso = function() return paso end, viva = function() return false end }
local S, K = require(SSS.Sacrificio), Config.SACRIFICIO
S.iniciar({ unidades = unidades, vivos = vivos, registrar = function(m, d) Lab.alistar(d) d.lab = true return registrar(m, d) end, alMorir = alMorir, Aviso = Aviso, A = A, coloniaDe = function() return 1 end })
local function tapon() return vivos:FindFirstChild("Tapon") end
local function hacer(u) local r = { "nada" } task.spawn(function() r[1] = S.hacer(u) end) return r end

-- cancelar: sale del hueco, suelta y sin tapón
local u = nacer("Cephalotes", 4, v3(0, 0, 0)) avanzar(0.3)
local r = hacer(u) avanzar(1) ver(u.raiz.Anchored and A.tiene(u, "plantada"), "plantada") u.repetida = true avanzar(0.3)
ver(r[1] == false and not u.raiz.Anchored and not A.tiene(u, "plantada") and not tapon(), "cancela", r[1])
-- la matan antes de terminar
r = hacer(u) avanzar(1) Lab.danar(otra("Messor", 4, v3(0, 0, 9)), u, 9999, nil, {}) avanzar(3) ver(not tapon(), "muerta no tapa") limpiar()
-- la aturden mientras se planta: se cancela, no queda el tapón al instante
u = nacer("Cephalotes", 4, v3(0, 0, 0)) avanzar(0.3)
r = hacer(u) avanzar(0.8) A.estado(u, "aturdida", 0.8, nil, nil) ver(A.tiene(u, "aturdida"), "aturdida") avanzar(0.4)
ver(r[1] == false and not tapon() and A.viva(u) and not u.raiz.Anchored and not A.tiene(u, "plantada"), "aturdida: se cancela", r[1]) avanzar(3) ver(not tapon(), "y no tapa") limpiar()
-- completo
u = nacer("Cephalotes", 4, v3(0, 0, 0)) avanzar(0.3)
r = hacer(u) avanzar(K.tarda - 0.3) ver(not tapon(), "antes de tiempo") avanzar(0.6)
local t = tapon() ver(t and u.sacrificio and u.hum.Health <= 0, "tapa")
local e = unidades[t] ver(e and e.tipo == "tapon" and e.hum.Health == K.vida and t.HumanoidRootPart.Anchored, "unidad")
ver(t:GetAttribute("Escala") == 2.2 and t:GetAttribute("Especie") == "Cephalotes" and t:GetAttribute("Pose"):match("^puerta"), "escudo cerrado")
ver(t.HumanoidRootPart.CFrame.LookVector.Z > 0.99, "mira al tunel")
local n = 0
for _, p in t:GetChildren() do if p:GetAttribute("Grupo") then n += 1 end end
ver(n > 80, "cuerpo entero", n)
ver(t.Tapa.CanCollide and t.Tapa.Transparency == 1 and t.Tapa.Size.X == 10 and t.Tapa.Size.Y == 9, "tapa invisible")
ver(S.puede({ colonia = 1, raiz = { Position = paso * v3(0, 3, -12) } }) == false, "una por hormiguero")
-- desde la orilla del hueco, las cuatro formas alcanzan el escudo
for f = 1, 4 do
	local a = Config.FORMAS[f]
	local p = paso * v3(0, 1.5 * a.escala, 3.6)
	local d = Config.puntoCercano(e.raiz, e.tipo, 2.2, p) - p
	ver(d.Magnitude - 1.6 * 2.2 < a.alcance, "alcanza", f, d.Magnitude)
end
Lab.danar(otra("Messor", 4, v3(0, 0, 9)), e, K.vida - 1, nil, { mordida = true }) ver(not e.muerta and t:FindFirstChild("Tapa"), "aguanta su vida", e.hum.Health)
Lab.danar(otra("Messor", 4, v3(0, 0, 9)), e, 5, nil, { mordida = true }) avanzar(0.1)
ver(e.muerta and not t:FindFirstChild("Tapa"), "se rompe y abre")
ver(S.puede({ colonia = 1, raiz = { Position = paso * v3(0, 3, -12) } }), "se puede volver a tapar")
avanzar(Config.CUERPO + 0.5) ver(not tapon(), "el cuerpo se va")
print("ok", ok, "mal", bad) for _, x in errores do print(errores[x] .. "x", x:sub(1, 300)) end
