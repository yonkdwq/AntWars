-- La hormiga que ya tiene el juego: usa sus cuerpos hechos a mano ("molde") y su aguijonazo en curva.
-- Una habilidad: un piquete por recarga. Si repites sobre la misma enemiga, cada uno duele más.
local DANO = { { 22, 30, 40 }, { 30, 42, 54 }, { 42, 58, 72 } } -- [piquete de la cadena][Soldado, Major, Supermajor]
local ESPERA, VENTANA = 4, 6 -- segundos entre piquetes, y los que tienes para seguir la cadena
local ARDOR, ARDE = 3, 2 -- vida por segundo y cuántos segundos
local ROJO = Color3.fromRGB(255, 110, 60)

local function contar(A, u, n)
	u.mem.cadena = n
	A.recurso(u, "Piquetes", n, 3, ROJO)
end

return {
	nombre = "Hormiga de fuego", cientifico = "Solenopsis invicta", rol = "Cazadora",
	lema = "Un piquete arde. Tres seguidos, ni te cuento.",
	real = "Se prende con las mandíbulas y pica varias veces girando el cuerpo. Su veneno arde como quemadura. En las inundaciones, toda la colonia se abraza y forma una balsa viva que flota.",
	cuerpo = "molde",
	stats = { vida = 0.88, dano = 0.85 },
	alNacer = function(A, u) contar(A, u, 0) end,
	alPulso = function(A, u)
		if u.mem.cadena > 0 and os.clock() > u.mem.hasta then contar(A, u, 0) end
	end,
	-- el servidor avisa a quién alcanzó el aguijón
	alPicar = function(A, u, v)
		local m, n = u.mem, u.forma - 1
		local sigue = m.presa == v and os.clock() < (m.hasta or 0)
		local van = if sigue then m.cadena + 1 else 1
		if A.danar(u, v, DANO[van][n], "PIQUETE " .. van, { empuje = 0 }) <= 0 then return end -- se lo taparon
		m.presa, m.hasta = v, os.clock() + VENTANA
		contar(A, u, van)
		if A.viva(v) then
			A.estado(v, "ardor", ARDE, ARDOR, u)
			if van == 3 and n == 3 then A.estado(v, "paralizada", 0.5, nil, u) end
		end
		if van == 3 then -- cadena completa: la siguiente empieza de cero
			A.fx("estallido", { pos = A.pos(v), color = { ROJO, Color3.fromRGB(255, 190, 80) }, n = 14, tam = 0.5, fuerza = 22, neon = true })
			m.presa, m.hasta = nil, os.clock() + 1
		end
	end,
	habilidades = {
		{ nombre = "Aguijón", texto = "Un piquete por recarga: 22 / 30 / 40. Si vuelves a picar a la misma antes de 6 s, el segundo hace 30 / 42 / 54 y el tercero 42 / 58 / 72; luego empieza de cero. Arde 2 s. El tercero de la Supermajor paraliza medio segundo.",
			espera = ESPERA, carga = 0, rango = 8,
			usar = function(A, u)
				u.proxima = 0
				A.picar(u)
			end },
	},
}
