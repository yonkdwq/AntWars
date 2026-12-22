-- Script de ServerScriptService. Se ejecuta una vez por mapa, en los dos nidos.
local Config = require(game.ReplicatedStorage:WaitForChild("Config"))
local V, F = Vector3.new, CFrame.new
local arriba = Vector3.yAxis
local function bloque(padre, nombre, cf, tam, tono, solido)
	local p = Instance.new("Part")
	p.Name = nombre
	p.Size, p.CFrame = tam, cf
	p.Anchored, p.CanTouch = true, false
	p.CanCollide, p.CanQuery = solido == true, solido == true
	p.Material = Enum.Material.SmoothPlastic
	p.Color = if typeof(tono) == "Color3" then tono else Color3.fromHex(tono)
	p.Parent = padre
	return p
end

local function tramo(padre, a, b, grosor, tono)
	return bloque(padre, "Raíz", CFrame.lookAt(a:Lerp(b, 0.5), b),
		V(grosor, grosor, (a-b).Magnitude + grosor * 0.55), tono)
end

local function luz(p, color, alcance, brillo)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness = color, alcance, brillo
	l.Parent = p
end

-- Perfil transversal de la galería. Z positivo sale hacia la superficie.
local function galeria(c, rocas, plantas, azar, mundo)
	local r = Config.RAMPAS[1]
	local a, boca = Config.punto(c, table.unpack(r.a)), Config.punto(c, table.unpack(r.b))
	local eje = (boca - a) * V(1, 0, 1)
	local inclinacion = (boca.Y - a.Y) / eje.Magnitude
	local marco = CFrame.lookAt(boca, boca - eje)
	local function punto(x, y, z)
		return marco:PointToWorldSpace(V(x, y + math.min(0,z) * inclinacion, z))
	end
	local function tierra(x, y, z, ancho, alto, largo, color)
		return bloque(rocas, "Estrato", marco * F(x,y,z), V(ancho,alto,largo), color, true)
	end
	local filtro = RaycastParams.new()
	filtro.FilterType = Enum.RaycastFilterType.Include
	filtro.FilterDescendantsInstances = {mundo,workspace.Terrain}
	local arcilla = {"805035","875637","92613D","734932","986744"}
	local function barro() return arcilla[azar:NextInteger(1,#arcilla)] end

	-- Bóveda escalonada. Los bordes siguen la pendiente, con más espacio en las curvas.
	for _, fila in {
		-- centro, largo, semiancho libre, desvío, altura libre, cota de la cima
		{-51, 10, 13, -0.4, 19, -4}, {-42, 9, 12.8, 0.5, 18, 0},
		{-33, 10, 12, 1.1, 17.5, 6}, {-25, 8, 11.6, 1, 17, 18},
		{-18, 7, 11, -0.3, 16.5, 22}, {-12, 6, 10.7, -1, 16, 19},
		{-6, 7, 10.6, -0.4, 15.5, 17},
	} do
		local z, largo, ancho, desvio, altura, cima = table.unpack(fila)
		local y = (z + largo * 0.5) * inclinacion + altura
		local bajo = (z - largo * 0.5) * inclinacion - 2
		tierra(desvio,(y+cima)/2,z,ancho*2+3,cima-y,largo+0.12,barro())
		for _, lado in {-1,1} do
			local x = desvio + lado * ancho
			local espesor = if z < -27 then 6 else 10
			local techo = cima - azar:NextNumber(0.8,2.6)
			tierra(x+lado*espesor/2,(bajo+techo)/2,z,espesor,techo-bajo,largo+0.18,barro())
			local rebaje = azar:NextNumber(2.1,4.5)
			tierra(x-lado*0.55,y-rebaje/2+0.3,z,3.2,rebaje+0.7,largo+0.22,barro())
			local saliente = azar:NextNumber(2.1,4.3)
			tierra(x-lado*saliente/2,y-0.32,z+0.18,saliente,1.86,largo-0.38,barro())
			-- Vetas rotas y pequeñas repisas hundidas en la pared.
			for k=1,3 do
				local fz = z + azar:NextNumber(-0.24,0.24)*largo
				local h = azar:NextNumber(1.1,2.68)
				local sal = azar:NextNumber(0.36,1.22)
				local fy = fz*inclinacion + (k-1)*4.7 + azar:NextNumber(0,2.1)
				bloque(plantas,"Veta",marco*F(x,fy,fz),V(sal*2,h,largo*azar:NextNumber(0.34,0.88)),barro())
			end
		end
	end

	-- Labio roto, derrubios y terrones que se abren hacia el sendero.
	for _, lado in {-1,1} do
		for j, nivel in {13.4, 9, 5.6, 2.2} do
			local x = lado * (11.6+j*3.5)
			local z = 0.7*j + lado*1.3 + (if j==1 then -2.3 elseif j==2 then 0.75 else 0)
			local alto = nivel + lado*(if j==1 then -3.3 else 0.52)
			tierra(x,alto/2-1,z,7.3,alto+2,10.3-j,barro())
			tierra(x+lado*2,alto*0.29-0.7,z+5,6.9,alto*0.58+1.4,5,barro())
			if j == 2 or j == 3 then
				tierra(x+0.27,alto+0.37,z-0.23,6.65,0.74,8.8-j,"627E37")
				tierra(x-0.34,alto+0.93,z-0.51,4.3,0.39,4.7,"88A144")
			end
		end
		for j=1,7 do
			local x, z = lado*azar:NextNumber(11,23), azar:NextNumber(11,18)
			local w = azar:NextNumber(0.55,2.05)
			local hit = workspace:Raycast(marco*V(x,6,z),-arriba*14,filtro)
			if hit then
				bloque(plantas,"Terrón",F(hit.Position+arriba*w*0.12)*marco.Rotation*CFrame.Angles(0,j,0),
					V(w,w*0.67,w*1.2),barro())
			end
		end
	end
	tierra(-11.5,10.9,1.45,5.4,5.6,4.2,"774731")
	tierra(-13.8,5.5,3.2,7.2,11.15,4.7,"83593F")
	tierra(-13.05,2.3,6.65,5.5,4.9,3.7,"956340")
	tierra(13.1,4.3,4.2,5.7,8.85,4.7,"6E422E")
	tierra(11.2,10.4,1.75,4.85,5.1,4.6,"77472E")
	tierra(9.1,12.5,0.24,4.1,3.2,3.7,"875638")
	tierra(-9.5,15.5,0.15,6,3.8,5.1,"805037")
	tierra(-3,15.4,-2,13,3.4,4.4,"94613C")
	tierra(5.8,14.1,-1.9,6.1,3.6,4.6,"795036")
	tierra(-7,17.8,-5.4,10,1.7,6,"69853E")
	tierra(-9,18.94,-5.1,5.6,0.6,4.9,"91AA4B")
	tierra(3,17.8,-8.5,12,1.61,5.65,"885736")

	-- Una raíz asoma por la tierra y se bifurca hacia la orilla.
	local function rama(x,y,z,u,v,w,grosor,tono)
		tramo(plantas,marco*V(x,y,z),marco*V(u,v,w),grosor,tono)
	end
	rama(-7,17,-1.5,0,13.7,1.1,2.05,"563326")
	rama(0,13.7,1.1,7,13.25,1.8,1.7,"603928")
	rama(7,13.25,1.8,11.2,8,7.2,1.4,"543025")
	rama(11.2,8,7.2,13,-0.8,10.2,1.05,"603B29")
	rama(7,13.25,1.8,8.4,10.9,1.5,0.69,"72432B")
	rama(8.4,10.9,1.5,8,9.5,1,0.4,"89563B")
	rama(11.2,8,7.2,14.7,6,8.7,0.75,"77482A")
	rama(14.7,6,8.7,16,3,9.8,0.54,"976339")
	for j,pos in {{-10,17.6,1.9},{-13.2,16.6,2.2},{-15,12.2,4.5},{16.2,10.6,6.4}} do
		local x,y,z = table.unpack(pos)
		tierra(x,y,z,4.55,1.1,2.8,if j%2==0 then "6A8B39" else "57742E")
		for k=-1,1 do
			local l=azar:NextNumber(1,4.5)
			bloque(plantas,"Musgo",marco*F(x+k*1.3,y-l/2+0.26,z+1.26),V(1.31,l,0.73),
				if k==0 then "779746" else "597832")
		end
	end
	for _, spec in {{-9,19.1,-5},{18.6,10.5,3},{-22,6,-1}} do
		local base = marco*F(table.unpack(spec))
		for i=-2,2 do
			local h = azar:NextNumber(2.7,6.4)
			local b = base*CFrame.Angles(0,i*1.36,0)*CFrame.Angles(0.27+math.abs(i)*0.22,0,0)
			bloque(plantas,"Hoja",b*F(0,h/2-0.38,0),V(1.18,h,0.52),if i%2==0 then "72953B" else "52782E")
			bloque(plantas,"Punta",b*F(0,h+0.33,0),V(0.76,1.49,0.44),"9FB94B")
		end
	end

	-- Vetas y raíces en los hombros del túnel. El centro queda despejado.
	for j,z in {-12,-25,-42,-51} do
		local lado = if j%2 == 0 then 1 else -1
		local x = lado * (if j<=2 then 10.6 else 12.4)
		local p = punto(x,10,z)
		tramo(plantas,punto(x*1.13,16,z-2),p,1.12,"513026")
		tramo(plantas,p,punto(x*0.92,6,z+3),0.74,"68402C")
		tramo(plantas,p,punto(x*0.88,7,z-1.2),0.42,"73482C")
		local base = punto(x*0.91,0,z)
		for k=1,3 do
			local s = if k==1 then 1 else 0.56
			local pos = base + marco.RightVector * (k-2)*0.96
			bloque(plantas,"Pie",F(pos+arriba*s*0.88),V(0.44,2.4,0.44)*s,"DCB78D")
			local sombrero = bloque(plantas,"Luz",F(pos+arriba*2*s),V(1.47,0.51,1.3)*s,Config.COLONIAS[c].brillo)
			sombrero.Material = Enum.Material.Neon
			if k==1 then luz(sombrero,Config.COLONIAS[c].brillo:Lerp(Color3.fromRGB(255,207,151),0.53),20,0.72) end
		end
	end
end

local function camara(c, mundo, detalles, azar)
	local centro = Config.punto(c,10,10.5,6)
	local signo = if c==1 then 1 else -1
	local rayos = RaycastParams.new()
	rayos.FilterType = Enum.RaycastFilterType.Include
	rayos.FilterDescendantsInstances = {mundo, workspace.Terrain}
	local function piso(x,z)
		local inicio = centro + V(x*signo,8,z*signo)
		local h = workspace:Raycast(inicio,-arriba*17,rayos)
		return if h then h.Position else nil
	end

	-- Contrafuertes de raíces en la periferia. No se ocupan ni la aparición ni la arena.
	for _, perfil in {{-36,-5,1},{-10,-37,-1},{14,-37,1},{38,-15,-1},{39,8,1},{-21,32,-1}} do
		local x,z,lado = table.unpack(perfil)
		local p = piso(x,z)
		if not p then continue end
		local techo = workspace:Raycast(p+arriba*3,arriba*39,rayos)
		if not techo then continue end
		local radial = V(x,0,z).Unit * signo
		local eje = radial:Cross(arriba)*lado
		local nudo = p:Lerp(techo.Position,azar:NextNumber(0.39,0.78)) - radial*azar:NextNumber(0.2,4.1) + eje*azar:NextNumber(-4,3)
		local codo = p:Lerp(techo.Position,0.25) + eje*azar:NextNumber(-2,4)
		local grosor = azar:NextNumber(1.63,3.55)
		tramo(detalles,techo.Position+arriba*1.3,nudo,grosor,"543326")
		tramo(detalles,nudo,codo,grosor*0.81,"603828")
		tramo(detalles,codo,p+eje*5-arriba*0.6,1.82,"693F2A")
		tramo(detalles,codo,p-radial*3.8-eje-arriba*1.1,1.22,"7E4A31")
		local punta = nudo-eje*azar:NextNumber(2.3,6)-arriba*azar:NextNumber(1,3.1)
		tramo(detalles,nudo,punta,1.06,"74442D")
		tramo(detalles,punta,punta-radial*1.6-arriba*azar:NextNumber(1.6,4.6),0.48,"966344")
		local rama = techo.Position - radial*5 - eje*5 - arriba*2
		tramo(detalles,techo.Position,rama,grosor*0.63,"69412D")
		tramo(detalles,rama,rama-eje*4-radial*2+arriba*1.6,0.85,"71412B")
		-- El perfil irregular de estas raíces queda dentro de los depósitos de arcilla.
		for j=1,3 do
			local w = azar:NextNumber(5,8.2)
			local alto = azar:NextNumber(3.4,7.2)
			local h = techo.Position - arriba*(alto/2-1) + radial*(j-1)*2 + eje*(j-2)*3
			bloque(detalles,"Arcilla",F(h),V(w,alto,w*0.9),if j==1 then "774731" else "673E2C")
		end
		for j=1,4 do
			local offset = eje*azar:NextNumber(-5.5,5.5)+radial*azar:NextNumber(-2.5,2.5)
			local q = piso(x+offset.X*signo,z+offset.Z*signo)
			if q then
				local w = azar:NextNumber(1.3,3.4)
				bloque(detalles,"Terrón",F(q+arriba*w*0.23)*CFrame.Angles(0,j*0.61,0),V(w,w*0.65,w*1.35),
					if j%3==0 then "805035" else "69412D")
			end
		end
	end

	-- Ramilletes de hongos y piedras señalan los rincones de la cría y la despensa.
	for _, par in {{-34,-17},{-28,-30},{27,-28},{22,-34},{-29,22},{27,23}} do
		local x,z = table.unpack(par)
		for i=1,3 do
			local q = piso(x+azar:NextNumber(-2.4,2.4),z+azar:NextNumber(-1.8,1.8))
			if q then
				local s = if i==1 then 1.08 else azar:NextNumber(0.39,0.81)
				bloque(detalles,"Pie",F(q+arriba*s),V(0.6,2.25,0.6)*s,"E3C596")
				local p = bloque(detalles,"Láminas",F(q+arriba*2.1*s),V(2.1,0.42,1.9)*s,"FFCE8C")
				p.Material = Enum.Material.Neon
				bloque(detalles,"Copa",F(q+arriba*2.59*s),V(1.68,0.62,1.49)*s,if i%2==0 then "AD5029" else "CE6E36")
				if i==1 then luz(p,Color3.fromRGB(255,182,104),15,0.57) end
			end
		end
	end
end

local function ambientar(mapa, mundo, detalles)
	-- Las manchas siguen la profundidad y las vetas, evitando el efecto de tablero.
	local function color(p, sendero)
		local v = p.Position
		local x,z = math.abs(v.X), math.abs(v.Z)
		if x<42 or z<42 or v.X*v.Z<=0 or v.Y>1 or v.Y< -50 then return end
		local dx,dz = x-54.6,z-57.6
		local t, borde = dx*0.874+dz*0.486, math.abs(dx*0.486-dz*0.874)
		local enRampa = t> -12 and t<65 and borde<20
		if not enRampa and (v.Y> -7 or (x-129)^2+(z-126)^2>59^2) then return end
		local veta = math.noise(x/21,z/21,v.Y/10)*0.19
		local tono = if sendero then "94613F" elseif v.Y+p.Size.Y/2 <= -34.7 then "875838"
			elseif v.Y> -19 then "68422F" else "75462D"
		local base = Color3.fromHex(tono)
		p.Color = base:Lerp(p.Color,0.24):Lerp(if veta<0 then Color3.new() else Color3.new(1,0.82,0.61), math.abs(veta))
	end
	for _,p in mundo:GetChildren() do
		if p.Name=="B" and p:IsA("Part") then color(p,false) end
	end
	local reservas = {}
	for _,p in mapa:GetChildren() do
		if not p:IsA("Part") then continue end
		local v = p.Position
		if p.Name=="Tierra" then
			color(p,true)
		elseif p.Name=="Reserva" then
			table.insert(reservas,p)
		elseif p.Name=="Raiz" then
			-- Sustituidas por ramificaciones unidas al techo.
			p.Transparency=1
		elseif p.Name=="Copa" and v.Y< -15 and v.X*v.Z>0 and math.abs(v.X)>76 and math.abs(v.Z)>76 then
			local l = p:FindFirstChildOfClass("PointLight")
			if l then l.Brightness *= 0.53 end
		end
	end
	-- Semillas y recortes de hoja en montones bajos, con los mismos anclajes.
	local semillas = {"A98043","9C6135","BA9157","7C9440","98713F","8A9B4E"}
	table.sort(reservas,function(a,b)
		if a.Position.X~=b.Position.X then return a.Position.X<b.Position.X end
		return a.Position.Z<b.Position.Z
	end)
	for i,p in reservas do
		local j = if p.Position.X<0 then i else #reservas+1-i
		local base = p.Position-arriba*p.Size.Y/2
		local angulo = j*1.27
		local marco = F(base)*CFrame.Angles(0,angulo,0)
		p.Transparency = 1
		if j%3==0 then continue end
		local verde = j%2==0
		local h = if verde then 0.47 else 1.37
		bloque(detalles,"Reserva",marco*F(0,h/2,0),V(1.83,h,2.74),semillas[(j-1)%6+1])
		if verde then
			bloque(detalles,"Hoja",marco*F(0.32,h+0.24,0.26)*CFrame.Angles(0,0.48,0),V(1.64,0.48,2.81),"73863A")
			bloque(detalles,"Nervio",marco*F(0.32,h+0.55,0.26)*CFrame.Angles(0,0.48,0),V(0.21,0.14,2.7),"A4AE4A")
		else
			bloque(detalles,"Grano",marco*F(0,h+0.22,0),V(1.23,0.44,2.05),"C49859")
			bloque(detalles,"Cáscara",marco*F(0,h/2,-1.47),V(1.12,0.85,0.36),"69432D")
		end
	end
end

local function decorar(mapa)
	if mapa.Parent~=workspace or mapa:FindFirstChild("InteriorNidos") then return end
	local mundo=workspace:FindFirstChild("Mundo")
	if not mundo or not Config.RAMPAS or Config.TERRENO~="mixto" then return end
	local detalles,rocas=Instance.new("Folder"),Instance.new("Folder")
	detalles.Name,rocas.Name="InteriorNidos","BocasNidos"
	for c=1,2 do
		galeria(c,rocas,detalles,Random.new(468),mundo)
		camara(c,mundo,detalles,Random.new(133))
	end
	ambientar(mapa,mundo,detalles)
	rocas.Parent=mundo
	detalles.Parent=mapa
end

local function observar(mapa)
	if mapa.Name~="Mapa" or not mapa:IsA("Folder") then return end
	if mapa:FindFirstChild("Aparicion2") then
		decorar(mapa)
	else
		local conexion
		conexion=mapa.ChildAdded:Connect(function(p)
			if p.Name=="Aparicion2" then
				conexion:Disconnect()
				task.defer(decorar,mapa)
			end
		end)
	end
end

workspace.ChildAdded:Connect(observar)
local actual=workspace:FindFirstChild("Mapa")
if actual then observar(actual) end
