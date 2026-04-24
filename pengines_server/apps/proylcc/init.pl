:- module(init, [ init/4, level/5, levels/1 ]).

levels(Levels) :-
    findall(Id, level(Id, _, _, _, _), Levels).

% level(+Id, -Grid, -NumOfColumns, -Goals, -Moves)

/**
 * init(-Grid, -NumOfColumns, -Goals, -Moves).
 * 
 * Predicado especificando la grilla inicial, que será mostrada al comienzo del juego, donde:
 * - Grid es una lista plana con las celdas que conforman la grilla
 * - NumOfColumns es la cantidad de columnas (determina las dimensiones)
 * - Goals es una lista con los objetivos del juego, por ejemplo, [[r, 10], [g, 7], [p, 15], [~, 21]] (recolectar 10 rojos, 7 verdes, etc).
 * - Moves es la cantidad de movimientos disponibles para el jugador.
 * 
 * Representación de contenido de una celda:
 * r = red
 * c = cyan
 * p = purple
 * y = yellow
 * g = green
 * - = obstáculo (celda no jugable)
 * ~ = agua
 */
/*HARCODEO PARA PROBAR ALGUNA FUNCIONALIDAD
*/
%hardcode para probar la generacion de bombas
level(nivel1, [
	% Fila 0 (índices 0-7)
	[-], [r], [r], [r], [r], [-], [-], [-],
	% Fila 1 (índices 8-15)
	[c], [r], [g], [r], [r], [-], [-], [-],
	% Fila 2 (índices 16-23)
	[r], [r], [r], [r], [r], [g], [-], [-],
	% Fila 3 (índices 24-31)
	[y], [c], [-], [y], [c], [g], [g], [-],
	% Fila 4 (índices 32-39)
	[y, ~], [c, ~], [-], [g], [c, ~], [y, ~], [c, ~], [c],
	% Fila 5 (índices 40-47)
	[c, ~], [c, ~], [-], [g, ~], [c, ~], [y, ~], [c, ~], [-],
	% Fila 6 (índices 48-55)
	[c, ~], [y, ~], [g, ~], [g, ~], [c, ~], [c, ~], [-], [-],
	% Fila 7 (índices 56-63)
	[c, ~], [y, ~], [y, ~], [y, ~], [y, ~], [-], [-], [-],
	% Fila 8 (índices 64-71)
	[-], [y, ~], [y, ~], [y], [-], [-], [-], [-]
], 8, [[r, 16], [g, 10], [p, 13], [~, 21]], 35).


level(nivel2, [
	% Fila 0 (índices 0-7)
	[-], [r], [c], [p], [-], [-], [-], [-],
	% Fila 1 (índices 8-15)
	[c], [y], [g], [p], [r], [-], [-], [-],
	% Fila 2 (índices 16-23)
	[r], [r], [g], [y], [r], [g], [-], [-],
	% Fila 3 (índices 24-31)
	[y], [c], [-], [y], [c], [g], [g], [-],
	% Fila 4 (índices 32-39)
	[y, ~], [c, ~], [-], [g], [c, ~], [y, ~], [c, ~], [c],
	% Fila 5 (índices 40-47)
	[c, ~], [c, ~], [-], [g, ~], [c, ~], [y, ~], [c, ~], [-],
	% Fila 6 (índices 48-55)
	[c, ~], [y, ~], [g, ~], [g, ~], [c, ~], [c, ~], [-], [-],
	% Fila 7 (índices 56-63)
	[c, ~], [y, ~], [y, ~], [y, ~], [y, ~], [-], [-], [-],
	% Fila 8 (índices 64-71)
	[-], [y, ~], [y, ~], [y], [-], [-], [-], [-]
], 8, [[r, 10], [g, 10], [p, 15], [~, 21]], 35).



level(nivel3, [
	% Fila 0 (índices 0-7)
	[-], [y], [y], [y], [y], [-], [-], [-],
	% Fila 1 (índices 8-15)
	[c], [y], [g], [p], [y], [-], [-], [-],
	% Fila 2 (índices 16-23)
	[r], [y], [g], [y], [y], [g], [-], [-],
	% Fila 3 (índices 24-31)
	[y], [y], [y], [y], [y], [g], [g], [-],
	% Fila 4 (índices 32-39)
	[y, ~], [c, ~], [-], [g], [c, ~], [y, ~], [c, ~], [c],
	% Fila 5 (índices 40-47)
	[c, ~], [c, ~], [-], [g, ~], [c, ~], [y, ~], [c, ~], [-],
	% Fila 6 (índices 48-55)
	[c, ~], [y, ~], [g, ~], [g, ~], [c, ~], [c, ~], [-], [-],
	% Fila 7 (índices 56-63)
	[c, ~], [y, ~], [y, ~], [y, ~], [y, ~], [-], [-], [-],
	% Fila 8 (índices 64-71)
	[-], [y, ~], [y, ~], [y], [-], [-], [-], [-]
], 8, [[r, 10], [g, 10], [p, 15], [~, 21]], 35).

% init/4 carga el nivel 1 por defecto para compatibilidad
init(Grid, NumOfColumns, Goals, Moves) :-
    level(nivel1, Grid, NumOfColumns, Goals, Moves).