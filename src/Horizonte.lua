-- LocalScript de StarterPlayerScripts. El paisaje lejano es solo visual.
local Lighting = game:GetService("Lighting")
local Config = require(game.ReplicatedStorage:WaitForChild("Config"))
local V, F, R = Vector3.new, CFrame.new, CFrame.Angles
local tono = Color3.fromHex
local limite = Config.ANCHO * Config.BLOQUE / 2
local nombre = "HorizonteJardin"

local function tarde()
	-- Mantener el cielo gris del mapa y la luz de tarde. La bruma separa los planos.
	Lighting.ClockTime = 17
	Lighting.EnvironmentSpecularScale = 0.32 -- evitar reflejos blancos en el camino a contraluz
	local aire = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere", Lighting)
	aire.Density, aire.Offset, aire.Haze, aire.Glare = 0.408, 0.05, 2.65, 0.18
	aire.Color, aire.Decay = tono("CBB59D"), tono("846054")
	for _,efecto in workspace.Terrain:GetChildren() do
		if efecto:IsA("Clouds") then efecto.Enabled = false end
	end
	local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
	if bloom then bloom.Intensity = 0.34 end
	local desenfoque = Lighting:FindFirstChildOfClass("DepthOfFieldEffect")
	if desenfoque then desenfoque.Enabled = false end
end

local function horizonte(padre)
	if padre:FindFirstChild(nombre) then return end
	local fondo = Instance.new("Folder")
	fondo.Name = nombre
	local azar = Random.new(4903)
	local function entre(a,b) return azar:NextNumber(a,b) end
	local relieve = { Cerro=true, Loma=true, Sierra=true, Duna=true, Penon=true, Cornisa=true, Cumbre=true }
	local brumaAlta, sombraBaja = tono("C1C8CC"), tono("615965")
	local function pieza(tipo, cf, tam, color)
		local p = Instance.new("Part")
		p.Name = tipo
		p.Anchored = true
		p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
		p.Material = Enum.Material.SmoothPlastic
		p.Size, p.CFrame = tam, cf
		p.Color = if typeof(color) == "Color3" then color else tono(color)
		if relieve[tipo] then
			-- Base más fría y cumbres veladas. Solo cambia el fondo sin colisión.
			local alto = math.clamp((cf.Y + tam.Y * 0.35) / 155, 0, 1)
			local escalon = math.floor(alto * 4) / 4
			p.Color = p.Color:Lerp(sombraBaja:Lerp(brumaAlta, escalon), 0.16)
			p.CFrame = cf * R(0, math.sin(cf.X * 0.018 + cf.Z * 0.013) * 0.045, 0)
		elseif tipo == "Nube" then
			p.Color = p.Color:Lerp(brumaAlta, 0.18)
		end
		p.Parent = fondo
		return p
	end
	local function rama(a,b,ancho,fondoRama,color)
		pieza("Rama",CFrame.lookAt((a+b)/2,b),V(ancho,fondoRama,(b-a).Magnitude+ancho*0.32),color)
	end
	local function matiz(a,b)
		return tono(a):Lerp(tono(b),entre(0,1))
	end

	-- La sabana: llanura dorada, acacias que se van perdiendo, termiteros lejanos y un cerro de cumbre plana
	if Config.MAPA == "Sabana" then
		local BRUMA = tono("E3D2AA")
		for nivel = 1, 3 do -- llanura en anillos, cada vez más pálida
			local radio, n = ({ 600, 460, 350 })[nivel], ({ 26, 22, 20 })[nivel]
			for i = 1, n do
				local a = 2 * math.pi * i / n + nivel
				local h = ({ 26, 12, 3 })[nivel] + 5 * math.sin(a * 4 + nivel)
				pieza("Llano", R(0, a, 0) * F(0, h / 2 - 20, -radio), V(2 * math.pi * radio / n * 1.5, h + 36, 150), matiz(({ "D8C08C", "CDB276", "C2A666" })[nivel], ({ "DDC898", "D4BB82", "CBB272" })[nivel]))
			end
		end
		-- el cerro: queda de lado, para que ningún nido lo tenga de frente
		local cerro = R(0, math.pi / 4, 0) * F(0, 0, -640)
		for k = 0, 6 do
			pieza("Cerro", cerro * R(0, 0, 0) * F(k * 3, 16 + k * 25, 0), V(520 - k * 58, 26, 90 - k * 6), tono(if k < 5 then "9E98A0" else "EFE9DE"):Lerp(BRUMA, 0.42 - k * 0.02))
		end
		for i = 1, 26 do -- acacias
			local a, d = 2 * math.pi * (i + 0.47*math.sin(i*1.55)) / 26 + entre(-0.04, 0.04), entre(376, 534)
			local b, h, p = R(0, a, 0) * F(0, 0, -d) * R(0, entre(0, 3), 0), entre(61, 112), (d - 330) / 330
			local tronco, copa = tono("49382E"):Lerp(BRUMA, p*0.6), matiz("283B23", "526235"):Lerp(BRUMA, p*0.32)
			local inclinacion = entre(-0.21, 0.21)
			local eje = b * R(0, 0, inclinacion)
			local punta = eje * F(0, h, 0) * R(0, 0, -inclinacion)
			local ancho, sesgo = entre(62, 110), entre(-34, 34)
			pieza("Silueta", eje * F(0, h/2, 0), V(8, h, 8), tronco)
			pieza("Silueta", punta, V(ancho, 12, 66), copa)
			pieza("Silueta", punta * F(sesgo, 7, 0), V(entre(48, 85), 11, 46), copa:Lerp(tono("BCC16E"), 0.25))
		end
		for i = 1, 7 do -- otros termiteros, muy lejos
			local a, d, h = 2 * math.pi * i / 7 + 0.5 + entre(-0.2, 0.2), entre(430, 540), entre(50, 95)
			local b = R(0, a, 0) * F(0, 0, -d)
			for k = 0, 3 do pieza("Silueta", b * R(0, k * 0.4, 0) * F(0, h * (k + 0.5) / 4, 0), V(h * (0.52 - k * 0.12), h / 4 + 1, h * (0.46 - k * 0.1)), tono(if k % 2 == 0 then "A97C60" else "B8896B"):Lerp(BRUMA, 0.42)) end
		end
		for i = 1, 9 do -- nubes tendidas y ralas
			local n = R(0, i * 0.7 + entre(-0.2, 0.2), 0) * F(0, entre(230, 330), -entre(500, 590))
			local s = entre(0.8, 1.4)
			for _, x in { { 0, 0, 130, 9, 0.2 }, { -26, 8, 78, 9, 0.5 }, { 30, 7, 50, 8, 0.6 } } do
				pieza("Nube", n * F(x[1] * s, x[2] * s, 0), V(x[3], x[4], 40) * s, tono("EAD9B8"):Lerp(tono("FFF8E8"), x[5]))
			end
		end
		fondo.Parent = padre
		return
	end
	-- El río seco: valle de lomas doradas, álamos en hilera y, de donde venía el agua, una sierra azul con nieve
	if Config.MAPA == "RioSeco" then
		local BRUMA = tono("D3D6C8")
		for nivel = 1, 3 do
			local radio, n = ({ 610, 480, 365 })[nivel], ({ 26, 22, 20 })[nivel]
			for i = 1, n do
				local a = 2 * math.pi * i / n + nivel
				local h = ({ 62, 34, 8 })[nivel] + ({ 20, 12, 5 })[nivel] * math.sin(a * 3 + nivel * 2)
				pieza("Loma", R(0, a, 0) * F(0, h / 2 - 20, -radio), V(2 * math.pi * radio / n * 1.5, h + 36, 130), matiz(({ "A9B592", "AFAF76", "A8A45E" })[nivel], ({ "B7BC97", "BDB57E", "B6AC66" })[nivel]))
			end
		end
		-- la sierra queda detrás de la presa (v positiva), a un lado de los dos nidos
		for i, q in { { -0.62, 170, 190 }, { -0.36, 250, 230 }, { -0.08, 320, 270 }, { 0.2, 230, 220 }, { 0.46, 280, 240 }, { 0.72, 160, 190 } } do
			local base = R(0, -math.pi / 4 + q[1], 0) * F(0, 0, -690 + i % 2 * 26)
			for k = 0, 5 do
				local t = k / 6
				local color = if t > 0.6 then tono("F1F2EC") else tono("7388A0"):Lerp(BRUMA, 0.12 + t * 0.4)
				pieza("Sierra", base * F(math.sin(i * 2 + k) * 7, q[2] * (t + 1 / 12) - 10, k * 3) * R(0, 0, math.sin(i + k) * 0.03), V(q[3] * (1 - t * 0.86), q[2] / 6 + 2, 80 - k * 8), color)
			end
		end
		for i = 1, 44 do -- hileras de álamos
			local fila = i % 2
			local a = 2 * math.pi * i / 44 + entre(-0.05, 0.05)
			local b, h = R(0, a, 0) * F(0, 0, -({ 420, 530 })[fila + 1] + entre(-18, 18)), entre(96, 150)
			local p = 0.22 + fila * 0.24
			pieza("Silueta", b * F(0, 22, 0), V(8, 60, 8), tono("8B8272"):Lerp(BRUMA, p))
			local copa = matiz("93A348", "CBC05C"):Lerp(BRUMA, p)
			for k, q in { { 0.24, 27 }, { 0.46, 36 }, { 0.68, 30 }, { 0.88, 20 } } do -- copa en huso
				pieza("Silueta", b * F(entre(-3, 3), h * q[1] + 22, k) * R(0, k * 0.4, 0), V(q[2], h * 0.27, q[2] * 0.9), copa:Lerp(tono("E0CF7C"), k * 0.09))
			end
		end
		for i = 1, 9 do -- nubes tendidas
			local n = R(0, i * 0.7, 0) * F(entre(-40, 40), entre(230, 330), -600)
			for _, x in { { 0, 0, 170, 13 }, { -30, 11, 100, 13 }, { 38, 9, 64, 11 } } do pieza("Nube", n * F(x[1], x[2], 0), V(x[3], x[4], 44), matiz("E9EAE2", "FBF8EE")) end
		end
		fondo.Parent = padre
		return
	end
	-- El picnic: un parque. Pasto en lomitas, árboles redondos que se van perdiendo y nubes gordas
	if Config.MAPA == "Picnic" then
		local BRUMA = tono("CFE2DA")
		for nivel = 1, 3 do
			local radio, n = ({ 610, 480, 365 })[nivel], ({ 26, 22, 20 })[nivel]
			for i = 1, n do
				local a = 2 * math.pi * i / n + nivel
				local h = ({ 58, 30, 8 })[nivel] + ({ 22, 12, 5 })[nivel] * math.sin(a * 3 + nivel * 2)
				pieza("Loma", R(0, a, 0) * F(0, h / 2 - 20, -radio), V(2 * math.pi * radio / n * 1.5, h + 36, 130), matiz(({ "A4C99A", "94C277", "86B85C" })[nivel], ({ "B0D0A2", "A0CB82", "93C266" })[nivel]))
			end
		end
		for i = 1, 30 do -- árboles
			local fila = i % 2
			local a = 2 * math.pi * i / 30 + entre(-0.06, 0.06)
			local b, h = R(0, a, 0) * F(0, 0, -({ 425, 545 })[fila + 1] + entre(-16, 16)) * R(0, entre(0, 1.5), 0), entre(120, 185)
			local p, w = 0.12 + fila * 0.26, entre(74, 104)
			pieza("Silueta", b * F(0, h * 0.3, 0), V(w * 0.17, h * 0.7, w * 0.17), tono("7A5A44"):Lerp(BRUMA, p))
			local copa = matiz("4F8F4A", "7DAE4C"):Lerp(BRUMA, p)
			for k, q in { { 0.62, 1, 0.3 }, { 0.8, 1.16, 0.26 }, { 0.98, 0.86, 0.24 } } do -- copa redonda, en tres pisos
				for g = 0, 1 do pieza("Silueta", b * F(0, h * q[1] - g, 0) * R(0, g * math.pi / 4, 0), V(w * q[2], h * q[3], w * q[2]), copa:Lerp(tono("DDEB9C"), (k - 1) * 0.1)) end
			end
			pieza("Silueta", b * F(w * 0.44, h * 0.66, w * 0.2), V(w * 0.52, h * 0.26, w * 0.52), copa:Lerp(tono("2F6A48"), 0.12))
		end
		for i = 1, 10 do -- nubes
			local n = R(0, i * 0.63 + entre(-0.1, 0.1), 0) * F(0, entre(250, 350), -600)
			local s = entre(0.8, 1.35)
			for _, x in { { 0, 0, 150, 22 }, { -22, 18, 84, 26 }, { 30, 14, 60, 22 } } do pieza("Nube", n * F(x[1] * s, x[2] * s, 0), V(x[3], x[4], 50) * s, matiz("EEF5F4", "FFFFFF")) end
		end
		fondo.Parent = padre
		return
	end
	-- El desierto lleva su propio fondo: dunas y peñones de capas, nada de verde
	if Config.TEMA then
		for nivel = 1, 3 do
			local radio, n = ({ 640, 500, 380 })[nivel], ({ 30, 24, 22 })[nivel]
			for i = 1, n do
				local a = 2 * math.pi * i / n + nivel
				local ancho = 2 * math.pi * radio / n * 1.5
				local b = R(0, a, 0) * F(0, 0, -radio)
				local h = ({ 58, 40, 24 })[nivel] + 14 * math.sin(a * 5 + nivel) + entre(-6, 6)
				local color = matiz(({ "C99B78", "CFA06A", "D6A968" })[nivel], ({ "D3AC8C", "DDB27C", "E2BA80" })[nivel])
				pieza("Duna", b * R(0.18, entre(-0.12, 0.12), entre(-0.07, 0.07)) * F(0, h / 2 - 34, 0), V(ancho, h + 40, 90), color)
			end
		end
		for i = 1, 11 do
			local a, h, w = i * 2 * math.pi / 11 + entre(-0.16, 0.16), entre(90, 190), entre(70, 150)
			local b = R(0, a, 0) * F(0, 0, -entre(530, 610))
			for k = 0, 4 do
				pieza("Penon", b * R(0, entre(-0.08, 0.08), 0) * F(0, h * (k + 0.5) / 5, 0), V(w * (1 - k * 0.07), h / 5 + 0.5, w * 0.8), tono(if k % 2 == 0 then "B0704E" else "C28662"):Lerp(tono("D8B898"), 0.25))
			end
		end
		-- lo que se alcanza a ver desde el fondo de cada rampa: sin esto la salida era un cuadro azul liso
		for c = 1, 2 do
			for _, r in Config.RAMPAS do
				local a, b = Config.punto(c, r.a[1], r.a[2], r.a[3]), Config.punto(c, r.b[1], r.b[2], 0)
				local dir = ((b - a) * V(1, 0, 1)).Unit
				local base = CFrame.lookAt(V(b.X, 0, b.Z), V(b.X, 0, b.Z) + dir)
				for k = 0, 6 do -- aguja de piedra a un lado, en capas
					pieza("Penon", base * F(-95 + entre(-4, 4), 20 + k * 40, -390) * R(0, entre(-0.1, 0.1), 0), V(92 - k * 7, 41, 78 - k * 6), tono(if k % 2 == 0 then "B0704E" else "C28662"):Lerp(tono("D8B898"), 0.2))
				end
				for _, q in { { 30, 235, 1.15 }, { 130, 300, 0.85 }, { -60, 345, 0.7 } } do -- nubes tendidas
					local n = base * F(q[1], q[2], -430)
					for _, x in { { 0, 0, 120, 11, 0 }, { -24, 9, 74, 11, 0.35 }, { 30, 8, 46, 9, 0.5 }, { -14, 18, 38, 9, 0.8 } } do
						pieza("Nube", n * F(x[1] * q[3], x[2] * q[3], 0), V(x[3], x[4], 44) * q[3], tono("E3CDB4"):Lerp(tono("FFF4E2"), x[5]))
					end
				end
			end
		end
		fondo.Parent = padre
		return
	end
	-- El pantano: bosque inundado que se pierde en la neblina. Lo de cerca lo pone el mapa (macizos, en Pantano.lua)
	if Config.MAPA == "Pantano" then
		for nivel = 1, 2 do
			local radio, n = ({ 590, 470 })[nivel], ({ 40, 46 })[nivel]
			local tronco, copa = ({ "8E9270", "767C58" })[nivel], ({ "949A72", "7C845A" })[nivel]
			for i = 1, n do
				local a = 2 * math.pi * i / n + nivel + entre(-0.05, 0.05)
				local b, w, h = R(0, a, 0) * F(0, 0, -radio + entre(-22, 22)), entre(13, 24), entre(150, 230)
				pieza("Silueta", b * R(0, 0, entre(-0.06, 0.06)) * F(0, h / 2 - 10, 0), V(w, h, w), tronco)
				pieza("Silueta", b * F(0, 8, 0), V(w * 2.3, 34, w * 1.6), tronco)
				pieza("Silueta", b * F(entre(-14, 14), h - 12, 0), V(w * 6, entre(10, 20), 60), copa)
				pieza("Silueta", b * F(entre(-20, 20), h - entre(38, 60), 0), V(entre(5, 11), entre(40, 80), 3), copa)
			end
		end
		for i = 1, 24 do -- la línea donde se juntan el agua y la neblina
			pieza("Bruma", R(0, 2 * math.pi * i / 24, 0) * F(0, 4, -622), V(175, 46 + 16 * math.sin(i * 2.1), 20), "9A9C74")
		end
		-- el cielo: una carpa de nueve tablas que tapa el azul. La niebla la aclara hacia el horizonte y arriba queda más oscura y sucia
		for i = 1, 8 do
			pieza("Carpa", R(0, 2 * math.pi * i / 8, 0) * F(0, 200, -615) * R(math.rad(-37.7), 0, 0), V(760, 4, 730), if i % 2 == 0 then "8C8A58" else "87875A")
		end
		pieza("Carpa", F(0, 415, 0), V(760, 4, 760), "7F8053")
		fondo.Parent = padre
		return
	end
	-- Cordones superpuestos. Las siluetas varían por sector y se pierden en la neblina.
	for nivel = 1,2 do
		local radio = if nivel==1 then 628 else 448
		local n = if nivel==1 then 37 else 32
		for i=1,n do
			local a = 2*math.pi*i/n
			local h = 99 + 80*math.abs(math.sin(3*a+1)) + 53*math.cos(7*a) + entre(-13,14)
			if nivel==2 then h = 54+34*math.sin(5*a+0.8)+entre(-14,14) end
			local ancho = 2*math.pi*radio/n*1.36
			local b = R(0,a,0)*F(0,0,-radio+13*math.sin(a*8))*R(0,0.13*math.cos(a*6),0)
			local color = if nivel==1 then matiz("516B85","708B99") else matiz("275A54","49796B")
			pieza("Loma",b*F(0,h/2-35,0),V(ancho,h+30,entre(76,98)),color)
			pieza("Cornisa",b*F(ancho*0.08,h-17,-4),V(ancho*0.79,entre(18,35),67),color:Lerp(tono("85A28A"),0.13))
			pieza("Cumbre",b*F(ancho*0.12,h-1,-8),V(ancho*0.48,22,48),color:Lerp(tono("B8B8A5"),0.16))
		end
	end

	-- Robles al fondo. Las copas y horquillas se ven entre las briznas.
	local function roble(x,z,h,giro)
		local escala = h / 185
		h = h*1.84
		local grosor = 1.22 * escala
		local b = F(x,0,z)*R(0,giro,0)
		local tronco = b*V(entre(-19,19),h*0.48,0)
		rama(b*V(0,-25,0),tronco,55*grosor,59*grosor,"523932")
		rama(b*V(-21,-18,22),tronco+V(-15,0,18),21,23,"704634")
		for j=-1,1 do
			local codo = b*V(j*63,h*0.71,j*27)
			local copa = b*V(j*109,h+entre(-35,26),entre(-44,44))
			rama(tronco,codo,31*grosor,34*grosor,"523B35")
			rama(codo,copa,22,24,"674537")
			if j ~= 0 then
				local lateral = b*V(j*123,h*(0.59+j*0.042),j*42)
				rama(codo,lateral,15,18,"593A2C")
				local punta = F(lateral)*R(0,giro,0)
				pieza("Dosel",punta,V(113,58,123),"304E37")
				pieza("Dosel",punta*F(j*28,23,12),V(81,34,79),"476137")
				pieza("Follaje",punta*F(j*49,4,-26),V(55,29,63),"395A38")
			end
			local hojas = F(copa)*R(0,giro+j*0.32,0)
			for k=1,4 do
				local a=k*math.pi/2+j
				pieza("Follaje",hojas*F(76*math.sin(a),entre(-44,21),73*math.cos(a)),V(entre(60,99),entre(36,69),entre(59,91)),matiz("365337","617C3E"))
			end
			pieza("Dosel",hojas,V(179,96,172),matiz("244C3E","395F39"))
			pieza("Dosel",hojas*F(-29,38,15),V(125,61,134),matiz("447238","66853B"))
			pieza("Dosel",hojas*F(33,-11,-49),V(114,49,146),matiz("315A34","486E37"))
		end
	end
	for _,t in {{-270,-297,208,0.3},{317,-121,192,1.6},{171,364,206,-0.55},{-337,87,179,0.92},{-74,357,158,0.2}} do
		roble(table.unpack(t))
	end

	-- Brotes gigantes con hojas articuladas y su nervio central.
	local function hoja(base,largo,ancho,color)
		local a = base*R(0,0,entre(0.28,0.57))
		local b = a*F(largo*0.54,0,0)*R(0,0,-0.58)
		pieza("Hoja",a*F(largo*0.28,0,0),V(largo*0.57,ancho*0.19,ancho),color)
		pieza("Punta",b*F(largo*0.23,0,0),V(largo*0.48,ancho*0.15,ancho*0.68),color:Lerp(tono("ADC74C"),0.38))
		pieza("Nervio",a*F(largo*0.26,-ancho*0.095,0),V(largo*0.55,ancho*0.064,ancho*0.1),"91AC45")
	end
	local function flor(base,h,color,centro)
		local codo = base*V(entre(-8,9),h*0.55,1)
		local cabeza = base*F(entre(-18,18),h,0)*R(entre(0.38,0.96),0,entre(-0.52,0.52))
		rama(base.Position,codo,4.7,4.7,"487337")
		rama(codo,cabeza.Position,3.9,3.9,"74953F")
		hoja(F(codo)*base.Rotation,42,14,tono("5A893C"))
		hoja(F(codo)*base.Rotation*R(0,3.5,0),31,11,tono("3C753B"))
		local s=h/115
		pieza("Cáliz",cabeza*F(0,-2*s,0),V(13,6,13)*s,"63863D")
		for j=1,8 do
			local petalo=cabeza*R(0,j*math.pi/4,0)*F(0,0,5*s)*R(-entre(0.08,0.37),0,0)
			pieza("Pétalo",petalo*F(0,0,8*s),V(10.5,3.5,18)*s,color:Lerp(tono("FFF0CB"),(j%3)*0.1))
		end
		pieza("Polen",cabeza*F(0,2.4*s,0),V(14,6.5,14)*s,centro)
		pieza("Polen",cabeza*F(0,6.6*s,0),V(10,2.2,10)*s,"FFD365")
	end
	local colores = {"D6C599","BE7133","AD5540","DBC69E"}
	for lado=0,3 do
		local eje = R(0,lado*math.pi/2,0)
		for j,x in {-125,109} do
			local base = eje*F(x+entre(-25,25),5,-limite-entre(53,78))
			local h = entre(77,104)
			flor(base,h,tono(colores[(lado+j-1)%4+1]),"D88521")
		end
	end

	-- Manchones bajos contra las paredes del fondo y espigas altas a contraluz.
	for lado=0,3 do
		local eje = R(0,lado*math.pi/2,0)
		for i=-5,5 do
			local lateral = i*43+entre(-9,9)
			local base = eje*F(lateral,0,-limite-entre(28,50))
			local altura = entre(45,96)
			local oscuro = matiz("3D5537","566F38")
			pieza("Seto",base*F(0,19,-19),V(entre(48,72),entre(46,79),52),oscuro)
			pieza("Mata",base*F(11,38,1)*R(0,i,0),V(32,entre(20,43),29),oscuro:Lerp(tono("6E8438"),0.31))
			if i%2==0 then
				hoja(base*F(0,48,5)*R(0,1.1+i*0.33,0),36,16,matiz("406634","829545"))
			end
			for j=-1,1 do
				local alto = altura*entre(0.78,1.31)
				local ancho = entre(6,11)
				local raiz = base*F(j*3.4,-4,entre(1,7))*R(0,entre(-0.43,0.43),j*0.34+entre(-0.19,0.19))
				local color = matiz("364F34","748439")
				pieza("Brizna",raiz*F(0,alto*0.39,0),V(ancho,alto*0.8,3.4),color)
				local doblez = raiz*F(0,alto*0.77,0)*R(0,0,0.29*j)
				pieza("Borde",doblez*F(0,alto*0.17,0),V(ancho*0.62,alto*0.36,2.9),color:Lerp(tono("BBAF57"),0.34))
			end
			if i%4==0 then
				local vara = base*F(-7,0,0)*R(0,0,entre(-0.35,0.35))
				pieza("Tallo",vara*F(0,55,0),V(2.5,111,2.5),"827B40")
				for k=0,5 do
					local signo = if k%2==0 then 1 else -1
					pieza("Espiga",vara*F(2.55*signo,106+k*4,0)*R(0,0,-signo*0.42),V(4.8,10,5),
						if signo>0 then "C7A563" else "987344")
				end
			end
		end
	end

	-- Detrás de los límites diagonales, un segundo borde más bajo con hojas y troncos.
	-- Los mapas con orilla propia son más anchos: ahí cada tramo se recorre hasta quedar afuera de ella.
	local function afuera(z)
		local lejos = 0
		local c = Config.CONTORNO or {}
		for n=1,#c do
			local p, q = c[n], c[n+1] or { -c[1][1], -c[1][2] } -- la otra mitad es la misma, girada
			for k=0,8 do
				local u, v = p[1]+(q[1]-p[1])*k/8, p[2]+(q[2]-p[2])*k/8
				if v < 0 then u, v = -u, -v end
				if math.abs(u*Config.BLOQUE-z) < 36 then lejos = math.max(lejos,v*Config.BLOQUE) end
			end
		end
		return math.max(0,lejos+40-216) -- 18 de medio seto, 12 hasta la pared invisible y un respiro
	end
	for lado=0,1 do
		local eje = R(0,math.pi/4+lado*math.pi,0)
		for i=-3,3 do
			local b = eje*F(entre(216,227)+afuera(i*35),0,i*35)
			local h = entre(34,60)
			local suelo = matiz("414E2B","5C6731")
			pieza("Bancal",b*F(0,h*0.5-10,0),V(36,h+20,43),suelo)
			pieza("Musgo",b*F(-5,h+2,0),V(28,6,32),suelo:Lerp(tono("959738"),0.27))
			hoja(b*F(-9,h+2,0)*R(0,math.pi+entre(-0.9,0.9),0),entre(17,25),11,matiz("466126","62793D"))
		end
	end
	roble(48,-350,175,1.2)
	roble(-301,254,174,0.5)

	-- Bancos con silueta escalonada, base oscura y copas iluminadas.
	-- Un solo desplazamiento para todas las piezas de cada banco.
	local function nube(x,y,z,s,rumbo)
		local base = F(x,y,z)*R(0,rumbo,0)
		local gris = matiz("999AA1","B4ACAA")
		local estirar, grosor = entre(0.7,1.22), entre(0.63,1.16)
		local function capa(u,v,w,ancho,alto,largo,claridad)
			local color = gris:Lerp(tono("F8E8D2"),claridad)
			pieza("Nube",base*F(u*s*estirar,v*s*grosor,w*s),V(ancho*estirar,alto*grosor,largo)*s,color)
		end
		capa(0,0,0,127,12,59,0.16)
		capa(-26,-6,11,75,6.4,48,0.04)
		capa(64,2,8,49,9,35,0.27)
		capa(-63,4,-4,41,13,39,0.28)
		capa(-8,13,-3,91,16,47,0.45)
		capa(-27,25,-6,40,12,32,0.64)
		capa(12,18,12,34,13,24,0.5)
		capa(106,1,17,23,5,22,0.28)
	end
	for j=1,12 do
		local a = j*math.pi/6 + 0.18
		local distancia = entre(480,605)
		nube(math.sin(a)*distancia,entre(215,354),math.cos(a)*distancia,entre(0.81,1.45),a+0.24)
	end
	for _,b in {{-159,292,75,1.45,0.46},{168,274,64,0.8,0.27},{-9,262,-160,1.5,0.78},{46,287,227,1.06,-0.1}} do
		nube(table.unpack(b))
	end
	-- Segunda línea entre los robles. Copas más bajas para cerrar los
	-- huecos a ras del suelo sin repetir toda la ramificación del primer plano.
	for _, datos in {
		{-134,-348,222,0.15}, {232,-320,276,-0.5}, {356,68,231,1.48},
		{308,275,257,0.93}, {-208,332,204,0.53}, {-352,-112,268,1.18},
	} do
		local x,z,h,giro = table.unpack(datos)
		local b = F(x,0,z)*R(0,giro,0)
		local horquilla = b*V(7,h*0.52,0)
		rama(b*V(0,-22,0),horquilla,43,46,"594237")
		for j=-1,1 do
			local alto = if j == 0 then h else h*(0.67 + j*0.075)
			local centro = b*V(j*68,alto,j*19)
			rama(horquilla,centro,19,22,"624335")
			local eje = F(centro)*R(0,giro+0.23*j,0)
			pieza("Dosel",eje,V(119,61,106),matiz("294939","405E3B"))
			pieza("Follaje",eje*F(-9,34,5),V(90,35,86),matiz("466535","607A41"))
			pieza("Follaje",eje*F(38,-17,24),V(71,38,82),"385A38")
		end
	end
	fondo.Parent = padre
end

tarde()
-- En el editor la vista previa cuelga de la cámara y no se envía a los clientes.
-- En partida se genera una vez, fuera de las carpetas que Mundo reconstruye.
local enJuego = game:GetService("RunService"):IsRunning()
local padre = if enJuego then workspace else workspace.CurrentCamera
horizonte(padre)
-- Los hormigueros se salen de la orilla del mapa y el piso del paisaje llega muy abajo: en la Sabana se veía adentro de los dos
-- nidos, tapando la pared del fondo. Cerca de un nido, el paisaje empieza justo abajo del suelo
local CORTE, HOLGURA = -5, 12
for _, p in padre[nombre]:GetChildren() do
	local e = p.CFrame:VectorToObjectSpace(V(0, 1, 0))
	local bajo = p.Position.Y - (math.abs(e.X) * p.Size.X + math.abs(e.Y) * p.Size.Y + math.abs(e.Z) * p.Size.Z) / 2
	if bajo >= CORTE or p.Name == "Carpa" then continue end -- la carpa del Pantano es el cielo: baja lejos, nunca llega a un nido
	local toca = false
	for c = 1, 2 do
		for cual, cam in Config.CAMARAS do
			if cual == "cueva" then continue end
			local q = Config.punto(c, cam.i, cam.k, 0)
			local d = p.CFrame:PointToObjectSpace(V(q.X, p.Position.Y, q.Z))
			local x, z = math.max(0, math.abs(d.X) - p.Size.X / 2), math.max(0, math.abs(d.Z) - p.Size.Z / 2)
			toca = toca or math.sqrt(x * x + z * z) < math.max(cam.ri, cam.rk) * Config.BLOQUE + HOLGURA
		end
	end
	if not toca then continue end
	local quita = CORTE - bajo
	if quita > p.Size.Y - 1 then p:Destroy() continue end
	p.CFrame *= F(0, quita / 2, 0)
	p.Size -= V(0, quita, 0)
end
if enJuego then
	local tweens = game:GetService("TweenService")
	local info = TweenInfo.new(82, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
	for _,p in padre[nombre]:GetChildren() do
		if p.Name=="Nube" then
			tweens:Create(p,info,{Position=p.Position+V(32,0,8)}):Play()
		end
	end
end
