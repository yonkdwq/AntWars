-- La hormiga que ya tiene el juego: usa sus cuerpos hechos a mano ("molde") y su aguijonazo en curva.
return {
	nombre = "Hormiga de fuego", cientifico = "Solenopsis invicta", rol = "Cazadora",
	lema = "Te clava el aguijón y te deja tiesa.",
	real = "Se prende con las mandíbulas y pica varias veces girando el cuerpo. Su veneno arde como quemadura. En las inundaciones, toda la colonia se abraza y forma una balsa viva que flota.",
	cuerpo = "molde",
	stats = { vida = 0.88, dano = 0.85 },
	pasiva = { nombre = "Donde arde", texto = "Muerdes 25 % más fuerte a las que ya picaste (4 s)." },
	antesDeMorder = function(A, u, v, n)
		if u.mem.picada == v and os.clock() < (u.mem.hasta or 0) then return n * 1.25 end
		return n
	end,
	habilidades = {
		{ nombre = "Aguijón", texto = "Curva el abdomen a la derecha y pica: 36 / 50 / 65. La Supermajor paraliza medio segundo.", espera = 6, carga = 0, rango = 8,
			usar = function(A, u)
				u.mem.picada, u.mem.hasta = A.objetivo(u, 14), os.clock() + 4.5
				u.proxima = 0
				A.picar(u)
			end },
		{ nombre = "Enjambre", texto = "Llama a 3 / 4 obreras que pelean contigo 10 segundos.", espera = 20, carga = 0.4, rango = 30,
			usar = function(A, u, n)
				A.fx("anillo", { pos = A.pies(u), radio = 12, color = Color3.fromRGB(255, 110, 60) })
				A.sonido("alerta", u, 1.6)
				for i = 1, n + 1 do
					local a = i / (n + 1) * math.pi * 2
					A.invocar(u, { pos = A.pos(u) + Vector3.new(math.cos(a) * 7, 0, math.sin(a) * 7), escala = 0.8, vida = 34, dano = 6, dura = 10, max = 4 })
				end
			end },
	},
}
