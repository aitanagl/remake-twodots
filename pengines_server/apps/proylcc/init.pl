:- module(init, [ init/4, level/5, levels/1 ]).

levels(Levels) :-
    findall(Id, level(Id, _, _, _, _), Levels).

/**
 * Representación de contenido de una celda:
 * r = red, c = cyan, p = purple, y = yellow, g = green
 */
level(nivel1, Grid, 8, Goals, 35) :-
    Grid = [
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
    ],
    % Calculamos exactamente cuánta agua falta llenar
    findall(1, (member(Celda, Grid), Celda \= [-], \+member(~, Celda)), ListaAgua),
    length(ListaAgua, CantidadAgua),
    % Asignamos ese cálculo dinámico a los objetivos
    Goals = [[r, 16], [g, 8], [p, 13], [~, CantidadAgua]].


% --- NIVEL 2 ---
level(nivel2, Grid, 8, Goals, 35) :-
    Grid = [
        % Fila 0
        [-], [r], [c], [p], [-], [-], [-], [-],
        % Fila 1
        [c], [y], [g], [p], [r], [-], [-], [-],
        % Fila 2
        [r], [r], [g], [y], [r], [g], [-], [-],
        % Fila 3
        [y], [c], [-], [y], [c], [g], [g], [-],
        % Fila 4
        [y, ~], [c, ~], [-], [g], [c, ~], [y, ~], [c, ~], [c],
        % Fila 5
        [c, ~], [c, ~], [-], [g, ~], [c, ~], [y, ~], [c, ~], [-],
        % Fila 6
        [c, ~], [y, ~], [g, ~], [g, ~], [c, ~], [c, ~], [-], [-],
        % Fila 7
        [c, ~], [y, ~], [y, ~], [y, ~], [y, ~], [-], [-], [-],
        % Fila 8
        [-], [y, ~], [y, ~], [y], [-], [-], [-], [-]
    ],
    findall(1, (member(Celda, Grid), Celda \= [-], \+member(~, Celda)), ListaAgua),
    length(ListaAgua, CantidadAgua),
    Goals = [[y, 10], [g, 10], [c, 12], [~, CantidadAgua]].


% --- NIVEL 3 ---
level(nivel3, Grid, 8, Goals, 35) :-
    Grid = [
        % Fila 0
        [-], [y], [y], [y], [y], [-], [-], [-],
        % Fila 1
        [c], [y], [g], [p], [y], [-], [-], [-],
        % Fila 2
        [r], [y], [g], [y], [y], [g], [-], [-],
        % Fila 3
        [y], [y], [y], [y], [y], [g], [g], [-],
        % Fila 4
        [y, ~], [c, ~], [-], [g], [c, ~], [y, ~], [c, ~], [c],
        % Fila 5
        [c, ~], [c, ~], [-], [g, ~], [c, ~], [y, ~], [c, ~], [-],
        % Fila 6
        [c, ~], [y, ~], [g, ~], [g, ~], [c, ~], [c, ~], [-], [-],
        % Fila 7
        [c, ~], [y, ~], [y, ~], [y, ~], [y, ~], [-], [-], [-],
        % Fila 8
        [-], [y, ~], [y, ~], [y], [-], [-], [-], [-]
    ],
    findall(1, (member(Celda, Grid), Celda \= [-], \+member(~, Celda)), ListaAgua),
    length(ListaAgua, CantidadAgua),
    Goals = [[r, 12], [y, 20], [c, 15], [~, CantidadAgua]].

% --- NIVEL 4 ---
% Diseño: Dos columnas de obstáculos en el medio que dificultan armar cuadrados.
level(nivel4, Grid, 8, Goals, 40) :-
    Grid = [
        % Fila 0
        [-], [-], [p], [g], [c], [y], [-], [-],
        % Fila 1
        [r], [c], [p], [g], [c], [y], [r], [g],
        % Fila 2
        [r], [c], [y], [y], [p], [p], [r], [g],
        % Fila 3
        [g], [y], [-], [c], [r], [-], [p], [c],
        % Fila 4
        [g], [y], [-], [c], [r], [-], [p], [c],
        % Fila 5
        [p], [r], [c], [y], [g], [r], [y], [p],
        % Fila 6
        [p, ~], [r, ~], [c, ~], [y], [g], [r, ~], [y, ~], [p, ~],
        % Fila 7
        [c, ~], [c, ~], [y, ~], [y, ~], [g, ~], [g, ~], [r, ~], [r, ~],
        % Fila 8
        [-], [-], [p, ~], [p, ~], [c, ~], [c, ~], [-], [-]
    ],
    findall(1, (member(Celda, Grid), Celda \= [-], \+member(~, Celda)), ListaAgua),
    length(ListaAgua, CantidadAgua),
    Goals = [[c, 15], [p, 15], [g, 15], [~, CantidadAgua]].


% --- NIVEL 5 ---
% Diseño: El agua arranca en el centro (isla) y hay que llevarla hacia los bordes.
level(nivel5, Grid, 8, Goals, 45) :-
    Grid = [
        % Fila 0
        [-], [r], [y], [p], [c], [g], [r], [-],
        % Fila 1
        [g], [r], [y], [p], [c], [g], [r], [y],
        % Fila 2
        [c], [p], [r], [y], [g], [c], [p], [r],
        % Fila 3
        [y], [c], [g], [p, ~], [r, ~], [y], [c], [g],
        % Fila 4
        [p], [r], [c, ~], [y, ~], [g, ~], [c, ~], [p], [r],
        % Fila 5
        [g], [y], [r], [p, ~], [c, ~], [g], [y], [c],
        % Fila 6
        [r], [p], [c], [y], [g], [r], [p], [y],
        % Fila 7
        [-], [g], [r], [c], [p], [y], [g], [-],
        % Fila 8
        [-], [-], [p], [y], [r], [c], [-], [-]
    ],
    findall(1, (member(Celda, Grid), Celda \= [-], \+member(~, Celda)), ListaAgua),
    length(ListaAgua, CantidadAgua),
    Goals = [[r, 20], [y, 20], [~, CantidadAgua]].

% init/4 carga el nivel 1 por defecto para compatibilidad
init(Grid, NumOfColumns, Goals, Moves) :-
    level(nivel1, Grid, NumOfColumns, Goals, Moves).