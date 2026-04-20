:- module(proylcc, [ connect/4 ]).
:- use_module(library(lists)).
:- use_module(library(random)).

%% connect(+Grid, +NumOfColumns, +Path, -Effects)
connect(Grid, NumOfColumns, Path, [
    effect(Grid1, [achieved(Achieved)]),
    effect(Grid2, [gravity])
]) :-
    path_color(Grid, Path, Color),
	(es_figura_cerrada(Path)->
		eliminar_color_completo(Grid, Color, Grid0)
	;
		remove_path(Grid, Path, Grid0)
	),
    expand_water(Grid0, NumOfColumns, Path, Grid1),
    count_achieved(Grid, Grid1, Color, Achieved),
    apply_gravity(Grid1, NumOfColumns, GridGravedad),
	generar_nuevos_puntos(GridGravedad, Grid2).

%% Obtiene el color del path (todos los elementos tienen el mismo color)
path_color(Grid, [Idx|_], Color) :-
    nth0(Idx, Grid, Cell),
    Cell = [Color|_].

%% Elimina las celdas del path de la grilla (las pone en [])
remove_path(Grid, [], Grid).
remove_path(Grid, [Idx|Rest], Result) :-
    nth0(Idx, Grid, Cell),
    Cell = [_|Tail],
    replace(Grid, Idx, Tail, Grid1),
    remove_path(Grid1, Rest, Result).

%% Reemplaza el elemento en posición Idx por NewVal
replace([_|T], 0, NewVal, [NewVal|T]).
replace([H|T], Idx, NewVal, [H|T2]) :-
    Idx > 0,    
    Idx1 is Idx - 1,
    replace(T, Idx1, NewVal, T2).

expand_water(Grid, _, _, Grid).
count_achieved(_, _, _, []).
apply_gravity(Grid, _, Grid).

generar_nuevos_puntos([],[]).

%generar color al azar y lo ponemos en la nueva celda
generar_nuevos_puntos([[]| RestoGrid], [[NuevoColor]| RestoNuevaGrid]) :-
	random_member(NuevoColor, [r,c,p,y,g]),
	generar_nuevos_puntos(RestoGrid, RestoNuevaGrid).

%generar color al azar y lo acompañamos con agua 
generar_nuevos_puntos([[~]| RestoGrid], [[NuevoColor, ~]| RestoNuevaGrid]):-
	random_member(NuevoColor, [r,c,p,y,g]),
	generar_nuevos_puntos(RestoGrid, RestoNuevaGrid).

%la celda ya tiene puntos o es obstaculo 
generar_nuevos_puntos([Celda|RestoGrid], [Celda|RestoNuevaGrid]):-
	Celda \= [],
	Celda \= [~],
	generar_nuevos_puntos(RestoGrid, RestoNuevaGrid).
es_figura_cerrada(Path):-
	length(Path, Longitud),
	Longitud>=5, 
	Path=[Inicio|Resto],
	last(Resto,Fin),
	Inicio=Fin. 
%% eliminar_color_completo(+Grid, +Color, -NuevaGrid)
% Caso base: Si terminamos de recorrer la grilla, devolvemos la lista vacía.
eliminar_color_completo([], _, []).

% Caso 1: La celda tiene EXACTAMENTE el color que queremos eliminar (y nada de agua).
% La transformamos en un hueco vacío [].
eliminar_color_completo([ [Color] | RestoGrid ], Color, [ [] | RestoNuevaGrid ]) :-
    eliminar_color_completo(RestoGrid, Color, RestoNuevaGrid).

% Caso 2: La celda tiene el color que queremos eliminar, PERO además tiene agua [~].
% Quitamos el color pero dejamos el agua [~] intacta.
eliminar_color_completo([ [Color, ~] | RestoGrid ], Color, [ [~] | RestoNuevaGrid ]) :-
    eliminar_color_completo(RestoGrid, Color, RestoNuevaGrid).

% Caso 3: La celda tiene cualquier otra cosa (otro color, obstáculo, ya estaba vacía, etc).
% La dejamos exactamente igual y seguimos buscando.
eliminar_color_completo([ Celda | RestoGrid ], Color, [ Celda | RestoNuevaGrid ]) :-
    Celda \= [Color],
    Celda \= [Color, ~],
    eliminar_color_completo(RestoGrid, Color, RestoNuevaGrid).	