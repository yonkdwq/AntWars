-- Cuánto mide cada una de las 15 ya vestida, por casta. "cuerpo" = tórax, cabeza y abdomen, sin pinzas, antenas, aguijón ni lo que carga.
-- talla = promedio (geométrico) de largo, ancho y alto del cuerpo y de lo que abarcan las patas: lo que de lejos se ve grande o chico
local Vestidor = require(game:GetService("ServerScriptService").Vestidor)
local Cuerpos = require(game:GetService("ServerScriptService").Cuerpos)
local CUERPO = { Torax = true, Cabeza = true, Gaster = true, Cola = true, Cintura = true, Nudo = true, Reserva = true }
local function medir(e, forma)
	local f = Lab.ficha(e, forma)
	local m = Cuerpos.base(e.id)
	Vestidor.vestir(m, e, forma, f.escala, Color3.new(1, 0, 0))
	local raiz = m.HumanoidRootPart
	local function caja(vale)
		local a, b = Vector3.one * math.huge, Vector3.one * -math.huge
		for _, p in m:GetChildren() do
			local g = p:GetAttribute("Grupo")
			if g and vale(g) and not p:GetAttribute("Oculta") then
				local q = raiz.CFrame:ToObjectSpace(p.CFrame)
				local r, t = q.Rotation, p.Size / 2
				local mitad = (r.RightVector * t.X):Abs() + (r.UpVector * t.Y):Abs() + (r.LookVector * t.Z):Abs()
				a, b = a:Min(q.Position - mitad), b:Max(q.Position + mitad)
			end
		end
		return b - a, a, b
	end
	local c = caja(function(g) return CUERPO[g] end)
	local p, piso = caja(function(g) return g:match("^Pata") or g:match("^Tibia") end)
	local n, gr = 0, 0
	for _, x in m:GetChildren() do if x:IsA("BasePart") and x:GetAttribute("Grupo") then n += 1 if x:GetAttribute("Grupo"):match("^Pata") then gr = math.max(gr, x.Size.X) end end end
	return c, p, (c.X * c.Y * c.Z) ^ (1 / 3), piso.Y + 1.5 * f.escala, n, gr, m.Casco.Size, f.escala
end
for forma = 1, 4 do
	for _, x in Config.JUGABLES do
		local e = Lab.Especies[x.id]
		local c, p, t, piso, n, gr, casco, s = medir(e, forma)
		print(("TALLA %d %s cuerpo %.2f %.2f %.2f patas %.2f %.2f %.2f talla %.3f total %.3f piso %.2f piezas %d grosor %.2f casco %.2f %.2f %.2f escala %.2f"):format(forma, x.id, c.X, c.Y, c.Z, p.X, p.Y, p.Z, t, (t * (p.X * p.Z) ^ 0.5) ^ 0.5, piso, n, gr, casco.X, casco.Y, casco.Z, s))
	end
end
