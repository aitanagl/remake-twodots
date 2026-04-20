:- module(proylcc,
	[  
		connect/4
	]).

:-use_module(library(lists)).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
% connect(+Grid, +NumOfColumns, +Path, -Effects)
%
% donde Effects es una lista de effect(ResultingGrid, AuxiliaryInfo) 
% donde AuxiliaryInfo es una lista de información adicional que se quiera devolver 
% para la UI (por ejemplo, los objetivos cumplidos, o qué celdas se vieron afectadas, etc).

% connect(+Grid, +NumOfColumns, +Path, -Effects)
connect(Grid, NumOfColumns, Path, Effects) :-
    % 1. Transformamos la grilla quitando los puntos del Path
    remover_puntos(Grid, 0, Path, GridSinPuntos),
    
    % (Aquí más adelante calcularás los objetivos logrados)
    InfoAux = [], 
    Efecto1 = effect(GridSinPuntos, InfoAux),

    % 2. Aquí deberás aplicar la gravedad a GridSinPuntos.
    % Por ahora, como no la hemos programado, pasamos la misma grilla.
    % GridConGravedad = ... (¡Tu próximo desafío!)
    GridConGravedad = GridSinPuntos,
    Efecto2 = effect(GridConGravedad, [gravity]),

    % 3. Empaquetamos los efectos para que React los anime secuencialmente
    Effects = [Efecto1, Efecto2].

% --- Predicados Auxiliares ---

% remover_puntos(+GridOriginal, +IndexActual, +Path, -GridNueva)
% Caso base: Si la grilla original está vacía, la nueva también.
remover_puntos([], _, _, []).

% Caso recursivo: Evaluamos celda por celda.
remover_puntos([Celda|RestoGrid], Index, Path, [NuevaCelda|RestoNuevaGrid]) :-
    ( member(Index, Path) ->
        % Si el índice actual está en el camino, vaciamos la celda
        vaciar_celda(Celda, NuevaCelda)
    ;
        % Si no, la celda queda exactamente igual
        NuevaCelda = Celda
    ),
    NextIndex is Index + 1,
    remover_puntos(RestoGrid, NextIndex, Path, RestoNuevaGrid).

% vaciar_celda(+CeldaVieja, -CeldaNueva)
% Manejamos los distintos casos de lo que hay dentro de la celda.

% Si es un obstáculo, no le pasa nada.
vaciar_celda([-], [-]).
% Si tiene agua y un color (ej: [y, ~]), quitamos el color pero dejamos el agua.
vaciar_celda([_Color, ~], [~]).
% Si es un punto normal (ej: [r]), queda la celda vacía.
vaciar_celda([_Color], []).
% Si ya estaba vacía o solo tenía agua, queda igual.
vaciar_celda([], []).
vaciar_celda([~], [~]).