task.spawn(function() CARGAR_CLIENTE() end)
avanzar(0.5) limpiar() avanzar(0.2)
local ok, bad = 0, 0
local function ver(c, t, ...) if c then ok += 1 else bad += 1 print("  FALLA", t, ...) end end
local u = nacer("Pheidole", 4, v3(0, 0, 0)) avanzar(0.3)
local roja, negra = otra("Messor", 4, v3(0, 0, -14), 1), otra("Messor", 4, v3(0, 0, 40), 2) avanzar(0.1)
ver(#A.aliadas(u, u.raiz.Position, 30) >= 1, "aliada roja")
Pide:FireServer("bando") avanzar(0.2)
ver(u.colonia == 2 and JUG:GetAttribute("Colonia") == 2 and u.modelo:GetAttribute("Colonia") == 2, "cambia")
print("quedo en", u.raiz.Position, u.modelo.Casco.CollisionGroup)
Pide:FireServer("bando") avanzar(0.2) ver(u.colonia == 2, "espera 3 s")
roja = otra("Messor", 4, v3(-190, 0, 16), 1) avanzar(0.1) local h = roja.hum.Health
local viejo = Lab.danar Lab.danar = function(a, v, n, e, o) local x = viejo(a, v, n, e, o) print("dano", v.nombre, v.forma, v.colonia, v == roja, n, x) return x end local p0 = u.raiz.Position print("mira", A.mira(u), "topa", #A.topa(u, 30), "aliadas", #A.aliadas(u, u.raiz.Position, 40), #A.enemigos(u, u.raiz.Position, 40)) Pide:FireServer("habilidad", 1) Pide:FireServer("soltar") avanzar(0.5) print("avanzo", (u.raiz.Position - p0).Magnitude, roja.raiz.Position - u.raiz.Position) print("pose", u.modelo:GetAttribute("Pose"), u.modelo:GetAttribute("Estados")) for _, w in A.enemigos(u, u.raiz.Position, 60) do print("  en", w == roja, w.colonia, w.raiz.Position - u.raiz.Position, w.modelo.Casco.Position - w.raiz.Position) end avanzar(1.5) ver(roja.hum.Health < h, "pega a roja", h, roja.hum.Health)
avanzar(2) Pide:FireServer("bando") avanzar(0.2) ver(u.colonia == 1, "regresa")
print("ok", ok, "mal", bad)
