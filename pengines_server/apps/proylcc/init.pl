:- module(init, [ init/4, level/5, levels/1 ]).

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

levels(Levels) :-
    findall(Id, level(Id, _, _, _, _), Levels).


level(nivel1, Grid, 8, Goals, 35) :-
    Grid = [
        [-], [-], [c], [p], [y], [g], [-], [-],
        [-], [g], [r], [r], [r], [p], [c], [-],
        [y], [c], [r], [y], [r], [g], [y], [p],
        [p], [y], [r], [r], [r], [c], [g], [y],
        [c], [p], [g], [c], [y], [p], [r], [c],
        [g], [c], [p], [y], [g], [r], [r], [g],
        [y, ~], [r, ~], [c, ~], [p, ~], [y, ~], [c, ~], [g, ~], [p, ~],
        [-], [g, ~], [p, ~], [g, ~], [r, ~], [y, ~], [c, ~], [-],
        [-], [-], [y, ~], [c, ~], [p, ~], [g, ~], [-], [-]
    ],
    findall(1, (member(Celda, Grid), Celda \= [-], \+member(~, Celda)), ListaAgua),
    length(ListaAgua, CantidadAgua),
    Goals = [[r, 15], [g, 10], [c, 10], [~, CantidadAgua]].


level(nivel2, Grid, 8, Goals, 35) :-
    Grid = [
        [p], [g], [-], [y], [c], [-], [p], [r],
        [y], [c], [-], [g], [y], [-], [r], [c],
        [g], [p], [-], [r], [p], [-], [y], [g],
        [r], [y], [p], [c], [c], [y], [r], [p],
        [c], [r], [g], [c], [c], [g], [c], [y],
        [p], [r], [-], [y], [p], [-], [g], [r],
        [y], [p], [-], [r], [p], [-], [c], [y],
        [g], [r], [-], [c], [g], [-], [p], [r],
        [p], [y], [-], [y], [r], [-], [g], [c]
    ],
    Goals = [[y, 15], [c, 15], [p, 15]].


level(nivel3, Grid, 8, Goals, 40) :-
    Grid = [
        [c], [p], [r], [g], [c], [y], [p], [r],
        [g], [r], [y], [y], [y], [c], [g], [p],
        [-], [c], [y], [p], [y], [r], [c], [-],
        [-], [-], [y], [y], [y], [g], [-], [-],
        [-], [-], [-], [c], [p], [-], [-], [-],
        [-], [-], [-], [r, ~], [g, ~], [-], [-], [-],
        [-], [-], [y, ~], [c, ~], [p, ~], [r, ~], [-], [-],
        [-], [g, ~], [r, ~], [y, ~], [c, ~], [p, ~], [g, ~], [-],
        [p, ~], [c, ~], [y, ~], [r, ~], [g, ~], [y, ~], [c, ~], [p, ~]
    ],
    findall(1, (member(Celda, Grid), Celda \= [-], \+member(~, Celda)), ListaAgua),
    length(ListaAgua, CantidadAgua),
    Goals = [[r, 12], [g, 12], [y, 12], [~, CantidadAgua]].


level(nivel4, Grid, 8, Goals, 40) :-
    Grid = [
        [-], [-], [r], [c], [y], [g], [-], [-],
        [y], [g], [p], [c], [r], [c], [r], [y],
        [c], [r], [y], [g], [p], [g], [c], [p],
        [g], [y], [-], [p], [r], [-], [r], [g],
        [p], [c], [-], [y], [p], [-], [y], [c],
        [p], [p], [p], [g], [c], [y], [c], [r],
        [p, ~], [r, ~], [p, ~], [y], [g], [c, ~], [g, ~], [y, ~],
        [p, ~], [p, ~], [p, ~], [c, ~], [r, ~], [y, ~], [p, ~], [c, ~],
        [-], [-], [y, ~], [g, ~], [c, ~], [r, ~], [-], [-]
    ],
    findall(1, (member(Celda, Grid), Celda \= [-], \+member(~, Celda)), ListaAgua),
    length(ListaAgua, CantidadAgua),
    Goals = [[c, 15], [p, 15], [g, 15], [~, CantidadAgua]].


level(nivel5, Grid, 8, Goals, 45) :-
    Grid = [
        [-], [y], [c], [p], [r], [y], [c], [-],
        [p], [r], [g], [g], [g], [c], [y], [p],
        [c], [y], [g], [r], [g], [p], [r], [c],
        [y], [p], [g], [g], [g, ~], [y], [c], [r],
        [r], [c], [y, ~], [p, ~], [r, ~], [c, ~], [y], [p],
        [p], [y], [r], [c, ~], [y, ~], [g], [r], [c],
        [c], [r], [p], [y], [c], [r], [p], [y],
        [-], [p], [y], [r], [g], [c], [y], [-],
        [-], [-], [c], [p], [r], [y], [-], [-]
    ],
    findall(1, (member(Celda, Grid), Celda \= [-], \+member(~, Celda)), ListaAgua),
    length(ListaAgua, CantidadAgua),
    Goals = [[r, 20], [y, 20], [~, CantidadAgua]].


init(Grid, NumOfColumns, Goals, Moves) :-
    level(nivel1, Grid, NumOfColumns, Goals, Moves).