:- module(proylcc, [ connect/4 ]).
:- use_module(library(lists)).
:- use_module(library(pairs)).
:- use_module(library(random)).

%% connect(+Grid, +NumOfColumns, +Path, -Effects)
%% connect(+Grid, +NumOfColumns, +Path, -Effects)
%% connect(+Grid, +NumOfColumns, +Path, -Effects)
connect(Grid, NumOfColumns, Path, Effects) :-
    path_color(Grid, Path, Color),
    (es_figura_cerrada(Path) ->
        eliminar_color_completo(Grid, Color, GridSinColor),
        findall(Idx, (nth0(Idx, Grid, Celda), Celda = [Color|_]), PuntosEliminados),
        (length(Path, Longitud), Longitud >= 9 ->
            indices_interiores(Path, NumOfColumns, Interiores),
            convertir_a_bombas(GridSinColor, Interiores, GridEliminado)
        ;
            GridEliminado = GridSinColor
        )
    ;
        remove_path(Grid, Path, GridEliminado),
        % 👇 ¡ESTA ES LA LÍNEA QUE FALTABA! 👇
        PuntosEliminados = Path 
    ),
    expand_water(GridEliminado, NumOfColumns, PuntosEliminados, Grid1),
    count_achieved(Grid, Grid1, Color, Achieved1),
    
    % --- PRIMERA GRAVEDAD (Caen las bombas) ---
    apply_gravity(Grid1, NumOfColumns, GridGravedad1),
    generar_nuevos_puntos(GridGravedad1, Grid2),

    % --- FASE DE EXPLOSIÓN ---
    encontrar_bombas(Grid2, IndicesBombas),
    ( IndicesBombas \= [] ->
        numrows(Grid2, NumOfColumns, NumRows),
        
        % Calculamos el área 3x3 y destruimos
        indices_a_destruir(IndicesBombas, NumOfColumns, NumRows, IndicesDestruir),
        destruir_indices(Grid2, IndicesDestruir, Grid3),
        
        % Contamos cuántos puntos de colores se llevó la explosión
        count_achieved_bombas(Grid2, Grid3, AchievedBombas),
        
        % --- SEGUNDA GRAVEDAD (Caen los restos) ---
        apply_gravity(Grid3, NumOfColumns, GridGravedad2),
        generar_nuevos_puntos(GridGravedad2, GridFinal),
        (check_victory(GridFinal) -> Estado = win; Estado = continue),
        
        % Devolvemos una secuencia de 5 pasos para React
        Effects = [
            effect(Grid1, [achieved(Achieved1)]),
            effect(Grid2, [gravity]),
            effect(Grid3, [achieved(AchievedBombas)]), % Esto actualiza los objetivos extra
            effect(GridFinal, [gravity]),
            effect(GridFinal, [status(Estado)])
        ]
    ;
        % Si no hay bombas, devolvemos la secuencia normal de 3 pasos
        (check_victory(Grid2) -> Estado = win; Estado = continue),
        Effects = [
            effect(Grid1, [achieved(Achieved1)]),
            effect(Grid2, [gravity]),
            effect(Grid2, [status(Estado)])
        ]
    ).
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


count_achieved(Grid, Grid1, Color, Achieved) :-
    contar_diferencias(Grid, Grid1, Color, CantColor),
    contar_diferencias(Grid, Grid1, ~, CantAgua),

findall([C, N], ( 
    (C = Color, N = CantColor, N>0);
    (C = ~, N = CantAgua, N>0)), 
    Achieved).

contar_diferencias([], [], _, 0).
contar_diferencias(Grid, Grid1, Elem, Dif):-
    contar_en_grilla(Grid, Elem, Cant),
    contar_en_grilla(Grid1, Elem, Cant1),
    Dif is Cant - Cant1.

contar_en_grilla(Grid, Elem, Res):-
    findall(1,                      %hace una lista de 1s y 
        (member(Celda, Grid),       %luego calcula el length
        member(Elem, Celda)),       %para saber cant de elem
        Lista),
    length(Lista, Res).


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

es_figura_cerrada(Path) :-
    length(Path, Longitud),
    Longitud >= 5,
    append(CaminoPrevio, [Fin], Path),
    member(Fin, CaminoPrevio).


genera_bomba(Grid, Path, NumOfColumns, NuevaGrid) :-
    es_figura_cerrada(Path),
    length(Path, Longitud),
    Longitud >= 9,
    indices_interiores(Path, NumOfColumns, Interiores),
    convertir_a_bombas(Grid, Interiores, NuevaGrid).

convertir_a_bombas(Grid, [], Grid).
convertir_a_bombas(Grid, [Idx|Rest], Result) :-
    nth0(Idx, Grid, Celda),
    Celda \= [-],        % no convertir obstáculos
    Celda \= [],         % no convertir vacíos
    celda_a_bomba(Celda, CeldaBomba),
    replace(Grid, Idx, CeldaBomba, Grid1),
    convertir_a_bombas(Grid1, Rest, Result).
convertir_a_bombas(Grid, [_|Rest], Result) :-
    convertir_a_bombas(Grid, Rest, Result).

celda_a_bomba([_], [bomba]).
celda_a_bomba([_, ~], [bomba, ~]).

contiene_bomba(Celda) :-
    member(bomba, Celda).

vecinos(NumOfColumns, Idx, IdxCentro) :-
    idx_a_fila_col(NumOfColumns, Idx, f(FilaP, ColP)),
    idx_a_fila_col(NumOfColumns, IdxCentro, f(FilaB, ColB)),
    DifFila is abs(FilaP - FilaB),
    DifFila <= 1,
    DifCol is abs(ColP - ColB),
    DifCol <= 1.

path_radio_bomba(Grid, NumOfColumns, IdxCentro, PathRadio) :-
    findall(Idx,
        (nth0(Idx, Grid, _),
        vecinos(NumOfColumns, Idx, IdxCentro)
    ),
    PathRadio   ).

hallar_todos_los_indices_con_bombas(Grid, Bombas) :-
    findall(Idx,
        (
            nth0(Idx, Grid, Celda),
            contiene_bomba(Celda)
        ),
        Bombas).

paths_bombas(Grid, NumCols, Paths) :-
    hallar_todos_los_indices_con_bombas(Grid, Bombas),
    findall(Path,
        (
            member(IdxB, Bombas),
            path_radio_bomba(Grid, NumCols, IdxB, Path)
        ),
        Paths).

explotar_bombas(Grid, NumCols, GridFinal) :-
    hallar_todos_los_indices_con_bombas(Grid, Bombas),
    explotar_lista_bombas(Grid, NumCols, Bombas, GridFinal).

explotar_lista_bombas(Grid, _, [], Grid).
explotar_lista_bombas(Grid, NumCols, [Idx|Rest], GridFinal) :-
    path_radio_bomba(Grid, NumCols, Idx, Radio),
    remove_path(Grid, Radio, Grid1),
    explotar_lista_bombas(Grid1, NumCols, Rest, GridFinal).

%% indices_interiores(+Path, +NumOfColumns, -Interiores)
indices_interiores(Path, NumOfColumns, Interiores) :-
    maplist(idx_a_fila_col(NumOfColumns), Path, FilasCols),
    maplist([FC, F]>>(FC = f(F,_)), FilasCols, Filas),
    maplist([FC, C]>>(FC = f(_,C)), FilasCols, Cols),
    min_list(Filas, FilaMin),
    max_list(Filas, FilaMax),
    min_list(Cols, ColMin),
    max_list(Cols, ColMax),
    findall(Idx,
        (
            between(FilaMin, FilaMax, F),
            between(ColMin, ColMax, C),
            Idx is F * NumOfColumns + C,
            \+ member(Idx, Path)
        ),
        Interiores).

idx_a_fila_col(NumOfColumns, Idx, f(Fila, Col)) :-
    Fila is Idx // NumOfColumns,
    Col is Idx mod NumOfColumns.    

%% eliminar_color_completo(+Grid, +Color, -NuevaGrid)
% Caso base: Si terminamos de recorrer la grilla, devolvemos la lista vacía.
eliminar_color_completo([], _, []).

eliminar_color_completo([ [ColorTarget] | RestoGrid ], ColorTarget, [ [] | RestoNuevaGrid ]) :-
    !,
    eliminar_color_completo(RestoGrid, ColorTarget, RestoNuevaGrid).


eliminar_color_completo([ [ColorTarget, ~] | RestoGrid ], ColorTarget, [ [~] | RestoNuevaGrid ]) :-
    !, 
    eliminar_color_completo(RestoGrid, ColorTarget, RestoNuevaGrid).

eliminar_color_completo([ Celda | RestoGrid ], ColorTarget, [ Celda | RestoNuevaGrid ]) :-
    eliminar_color_completo(RestoGrid, ColorTarget, RestoNuevaGrid).


%calcula cuantas fias tiene la grilla y 
%llama a apply gravity cols que recorre todas las columnas
apply_gravity(Grid, NumCols, GridOut):- 
	numrows(Grid, NumCols, NumRows),
	apply_gravity_cols(Grid, NumCols, NumRows, 0, GridOut).

numrows(Grid, NumCols, NumRows) :-
    length(Grid, Len),
    NumRows is Len // NumCols.


%bucle recursivo aplica gravedad columna por colomna
apply_gravity_cols(Grid, NumCols, NumRows, Col, GridOut) :-
    ( Col >= NumCols ->
        GridOut = Grid
    ;
        extract_col(Grid, NumCols, NumRows, Col, 0, ColCells),
        gravity_col(ColCells, ColCellsOut),
        set_col(Grid, NumCols, NumRows, Col, 0, ColCellsOut, Grid1),
        NextCol is Col + 1,
        apply_gravity_cols(Grid1, NumCols, NumRows, NextCol, GridOut)
    ).

%lista de pares 
extract_col(_, _, NumRows, _, Row, []) :- Row >= NumRows, !.
extract_col(Grid, NumCols, NumRows, Col, Row, [Idx-Cell|Rest]) :-
    Idx is Row * NumCols + Col,
    nth0(Idx, Grid, Cell),
    NextRow is Row + 1,
    extract_col(Grid, NumCols, NumRows, Col, NextRow, Rest).

gravity_col(ColCells, ColCellsOut) :-
    pairs_values(ColCells, Cells),
    pairs_keys(ColCells, Idxs),

  
    findall([Color], (
        member(C, Cells), 
        C \= [], 
        C \= [-], 
        C = [Color|_], 
        member(Color, [r, g, c, y, p, bomba]) 
    ), PuntosQueCaen),
    
    %clacula cuántos puntos nuevos necesitamos
    include([C]>>(C = [-]), Cells, Obstaculos),
    length(Cells, Total),
    length(PuntosQueCaen, CantPuntos),
    length(Obstaculos, CantObst),
    NumNuevos is Total - CantPuntos - CantObst,
    
    generar_colores_random(NumNuevos, Nuevos),
    append(Nuevos, PuntosQueCaen, TodosLosPuntos),
    
    reconstruir_columna(Cells, TodosLosPuntos, NewCells),
    
    pairs_keys_values(ColCellsOut, Idxs, NewCells).

reconstruir_columna([], _, []).

%logica con osbtaculo
reconstruir_columna([[-] | RestoOriginal], Puntos, [ [-] | RestoResultado]) :-
    !, reconstruir_columna(RestoOriginal, Puntos, RestoResultado).

%logica con ela agua
reconstruir_columna([Original | RestoOriginal], [[Color | _]|RestoPuntos], [ [Color, ~] | RestoResultado]) :-
	member(~, Original), !,
    reconstruir_columna(RestoOriginal, RestoPuntos, RestoResultado).

%logica sin nd
reconstruir_columna([_ | RestoOriginal], [Punto | RestoPuntos], [Punto | RestoResultado]) :-
	reconstruir_columna(RestoOriginal, RestoPuntos, RestoResultado).


generar_colores_random(0, []):- !.
generar_colores_random(N, [Color|Rest]) :-
	N > 0,
	random_member(Color, [[r], [g], [c], [y], [p]]),
	N1 is N - 1,
	generar_colores_random(N1, Rest).

set_col(Grid, _, _, _, _, [], Grid) :- !.
set_col(Grid, NumCols, NumRows, Col, Row, [_Idx-Cell|Rest], GridOut) :-
    Row < NumRows,
    Idx is Row * NumCols + Col,
    replace(Grid, Idx, Cell, Grid1),
    NextRow is Row + 1,
    set_col(Grid1, NumCols, NumRows, Col, NextRow, Rest, GridOut).

check_victory(Grid) :-
    \+ (member(Celda, Grid), member(~, Celda), member(Color, [r, g, c, y, p])). 

%% --- LÓGICA DE BOMBAS ---

% Busca todos los índices que contengan la palabra 'bomba'
encontrar_bombas(Grid, Indices) :-
    findall(Idx, (nth0(Idx, Grid, Celda), member(bomba, Celda)), Indices).

% Calcula el área de 3x3 alrededor de cada bomba
indices_a_destruir(IndicesBombas, NumOfColumns, NumRows, IndicesDestruir) :-
    findall(Idx,
        (   
            member(BombaIdx, IndicesBombas),
            BombaFila is BombaIdx // NumOfColumns,
            BombaCol is BombaIdx mod NumOfColumns,
            between(-1, 1, DF), % Desplazamiento en Filas (-1, 0, 1)
            between(-1, 1, DC), % Desplazamiento en Columnas (-1, 0, 1)
            Fila is BombaFila + DF,
            Col is BombaCol + DC,
            Fila >= 0, Fila < NumRows,    % Que no se salga del tablero por arriba/abajo
            Col >= 0, Col < NumOfColumns, % Que no se salga por los costados
            Idx is Fila * NumOfColumns + Col
        ),
        TodosIndices),
    sort(TodosIndices, IndicesDestruir). % sort/2 elimina índices duplicados si dos bombas están juntas

% Vacía las celdas afectadas
destruir_indices(Grid, [], Grid).
destruir_indices(Grid, [Idx|Rest], NuevaGrid) :-
    nth0(Idx, Grid, Celda),
    (   Celda = [-] -> CeldaDestruida = [-]           % Los obstáculos no se rompen
    ;   member(~, Celda) -> CeldaDestruida = [~]      % El agua se queda (o puedes poner [] si quieres que el agua se evapore)
    ;   CeldaDestruida = []                           % El resto se vuelve celda vacía
    ),
    replace(Grid, Idx, CeldaDestruida, Grid1),
    destruir_indices(Grid1, Rest, NuevaGrid).

% Cuenta los colores que destruyó la bomba para sumarlos a los objetivos
count_achieved_bombas(GridAnterior, GridNueva, Achieved) :-
    findall([Color, Dif],
        (   member(Color, [r, g, c, y, p, ~]),
            contar_diferencias(GridAnterior, GridNueva, Color, Dif),
            Dif > 0
        ), Achieved).
%% --- LÓGICA DE EXPANSIÓN DE AGUA ---

%% expand_water(+Grid, +NumCols, +PuntosEliminados, -GridOut)
expand_water(Grid, NumCols, PuntosEliminados, GridOut) :-
    % 1. Encontrar los "Puntos Cero" (los eliminados que tocan agua directamente)
    findall(Idx, 
        (member(Idx, PuntosEliminados), toca_agua_individual(Grid, NumCols, Idx)), 
        Semillas),
        
    % 2. Si hay semillas, iniciamos la reacción en cadena (Flood Fill)
    ( Semillas \= [] ->
        contagiar_agua(Semillas, NumCols, PuntosEliminados, [], PuntosAMojar),
        llenar_con_agua(Grid, PuntosAMojar, GridOut)
    ;
        GridOut = Grid
    ).

% Algoritmo recursivo de contagio (Flood Fill)
% contagiar_agua(+Frontera, +NumCols, +Validos, +MojadosAcumulados, -ResultadoFinal)
contagiar_agua([], _, _, Mojados, Mojados).
contagiar_agua([Actual|Resto], NumCols, Validos, Mojados, Resultado) :-
    member(Actual, Mojados), !, % Si ya lo mojamos antes, lo salteamos
    contagiar_agua(Resto, NumCols, Validos, Mojados, Resultado).

contagiar_agua([Actual|Resto], NumCols, Validos, Mojados, Resultado) :-
    % Buscamos vecinos de este punto que TAMBIÉN vayan a ser eliminados
    findall(Vecino, (
        adyacente_valido(Actual, NumCols, Vecino),
        member(Vecino, Validos),
        \+ member(Vecino, Mojados) % Que no esté mojado ya
    ), NuevosVecinos),
    
    % Agregamos los nuevos vecinos a la cola de expansión
    append(Resto, NuevosVecinos, NuevaFrontera),
    contagiar_agua(NuevaFrontera, NumCols, Validos, [Actual|Mojados], Resultado).

% Verifica si un punto ESPECÍFICO toca agua en el tablero original
toca_agua_individual(Grid, NumCols, Idx) :-
    (nth0(Idx, Grid, Celda), member(~, Celda))
    ;
    (adyacente_valido(Idx, NumCols, Ady), nth0(Ady, Grid, AdyCelda), member(~, AdyCelda)).

% Calcula los índices de los 4 vecinos
adyacente_valido(Idx, NumCols, Ady) :-
    Col is Idx mod NumCols, Col > 0, Ady is Idx - 1. 
adyacente_valido(Idx, NumCols, Ady) :-
    Col is Idx mod NumCols, Col < NumCols - 1, Ady is Idx + 1. 
adyacente_valido(Idx, NumCols, Ady) :-
    Ady is Idx - NumCols, Ady >= 0. 
adyacente_valido(Idx, NumCols, Ady) :-
    Ady is Idx + NumCols. 

% Rellena las celdas afectadas con agua
llenar_con_agua(Grid, [], Grid).
llenar_con_agua(Grid, [Idx|Rest], GridOut) :-
    nth0(Idx, Grid, Celda),
    (   Celda = [-] -> CeldaNueva = [-]                 
    ;   member(~, Celda) -> CeldaNueva = Celda          
    ;   Celda = [] -> CeldaNueva = [~]                  
    ;   append(Celda, [~], CeldaNueva)                  
    ),
    replace(Grid, Idx, CeldaNueva, Grid1),
    llenar_con_agua(Grid1, Rest, GridOut).