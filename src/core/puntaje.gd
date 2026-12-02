extends RefCounted
## Puntaje del turno y calificación en escala escolar (5.0 a 10.0).
## Se calcula con datos que ya guarda la campaña, por eso no requiere migrar partidas.

const BASE_ESCAPE := 5000
const BASE_LIBERACION := 8000
const POR_DOCUMENTO := 150
const POR_RECUERDO := 200
const POR_MONEDA := 50
const POR_CORDURA := 10
const CASTIGO_INTENTO := 400
const TIEMPO_REFERENCIA := 1800.0   # 30 min: más rápido suma, más lento no resta


## Desglose: [[concepto, puntos], ...]. `terminado` agrega el bono del final.
static func desglose(escuela: Node, terminado: bool = false) -> Array:
	var c: Node = escuela.campana
	var documentos := 0
	for i in range(10):
		if c.hechos.get("documento_%d" % (i + 1), false): documentos += 1
	var recuerdos := 0
	for i in range(4):
		if c.hechos.get("testimonio_%d" % (i + 1), false): recuerdos += 1
	var filas: Array = []
	if terminado:
		filas.append(["Final B · Liberación" if c.final_liberado else "Final A · Cierre de turno", BASE_LIBERACION if c.final_liberado else BASE_ESCAPE])
		filas.append(["Rapidez del turno", int(maxf(0.0, TIEMPO_REFERENCIA - escuela.tiempo))])
	filas.append(["Etapas superadas (%d)" % (c.etapa - 1), (c.etapa - 1) * 500])
	filas.append(["Documentos leídos (%d / 10)" % documentos, documentos * POR_DOCUMENTO])
	filas.append(["Recuerdos de los Ecos (%d / 4)" % recuerdos, recuerdos * POR_RECUERDO])
	filas.append(["Monedas conservadas (%d)" % c.monedas, c.monedas * POR_MONEDA])
	filas.append(["Cordura (%d)" % int(escuela.jugador.cordura), int(escuela.jugador.cordura) * POR_CORDURA])
	filas.append(["Intentos fallidos (%d)" % escuela.intentos, -escuela.intentos * CASTIGO_INTENTO])
	return filas


static func total(escuela: Node, terminado: bool = false) -> int:
	var suma := 0
	for fila in desglose(escuela, terminado):
		suma += int(fila[1])
	return maxi(0, suma)


static func calificacion(puntos: int) -> float:
	return clampf(snappedf(5.0 + puntos / 2000.0, 0.1), 5.0, 10.0)
