% ATIVIDADE 1 - ORDENAÇÃO DE LISTAS DE LISTAS
% Aluno: Joaquim Pedro do Nascimento Moreira de Jesus
% Disciplina: Programação Lógica

% PARTE A - ORDENAÇÃO PELO TAMANHO (lsort/2)

lsort(InList, OutList) :-
    associar_comprimentos(InList, Pares),
    ordenar_pares(Pares, ParesOrdenados),
    extrair_sublistas(ParesOrdenados, OutList).

% tamanho/2 - Calcula o comprimento de uma lista
tamanho([], 0).
tamanho([_|T], N) :- 
    tamanho(T, N1), 
    N is N1 + 1.

% associar_comprimentos/2 - Cria pares (comprimento-sublista)
associar_comprimentos([], []).
associar_comprimentos([S|Resto], [Comp-S|ParesResto]) :-
    tamanho(S, Comp),
    associar_comprimentos(Resto, ParesResto).

% ordenar_pares/2 - Ordena pares pelo comprimento
ordenar_pares([], []).
ordenar_pares([P|Ps], Ordenado) :-
    ordenar_pares(Ps, OrdenadoPs),
    inserir_ordenado(P, OrdenadoPs, Ordenado).

inserir_ordenado(P, [], [P]).
inserir_ordenado(P, [Q|Qs], [P,Q|Qs]) :-
    comp_tamanho(P, Q).
inserir_ordenado(P, [Q|Qs], [Q|Rs]) :-
    inserir_ordenado(P, Qs, Rs).

comp_tamanho(Comp1-_, Comp2-_) :-
    Comp1 =< Comp2.

% extrair_sublistas/2 - Remove os comprimentos mantendo só as listas
extrair_sublistas([], []).
extrair_sublistas([_-S|Resto], [S|SublistasResto]) :-
    extrair_sublistas(Resto, SublistasResto).

% PARTE B - ORDENAÇÃO PELA FREQUÊNCIA DOS COMPRIMENTOS

% PREDICADO PRINCIPAL
lfsort(InList, OutList) :-
    % Passo 1: Obter comprimentos
    obter_comprimentos(InList, Comprimentos),
    
    % Passo 2: Calcular frequências
    calcular_frequencias(Comprimentos, Frequencias),
    sort(Frequencias, FrequenciasOrdenadas),  % Ordena as frequências
    
    % Passo 3: Associar cada sublista à frequência do seu comprimento
    associar_frequencias(InList, FrequenciasOrdenadas, ParesFreq),
    
    % Passo 4: Ordenar pela frequência
    ordenar_pares_freq(ParesFreq, ParesOrdenados),
    
    % Passo 5: Extrair sublistas
    extrair_sublistas(ParesOrdenados, OutList).

% PASSO 1: Obter comprimentos
obter_comprimentos([], []).
obter_comprimentos([S|Resto], [Comp|CompsResto]) :-
    tamanho(S, Comp),
    obter_comprimentos(Resto, CompsResto).

% PASSO 2: Calcular frequências
calcular_frequencias(Comprimentos, Frequencias) :-
    contar_ocorrencias(Comprimentos, [], Frequencias).

contar_ocorrencias([], Frequencias, Frequencias).
contar_ocorrencias([C|Resto], FrequenciasAtuais, FrequenciasFinais) :-
    atualizar_frequencia(C, FrequenciasAtuais, NovasFrequencias),
    contar_ocorrencias(Resto, NovasFrequencias, FrequenciasFinais).

% PASSO 2: Calcular frequências
atualizar_frequencia(C, [], [C-1]).
atualizar_frequencia(C, [C-F|Resto], [C-NovaF|Resto]) :- 
    NovaF is F + 1, !. % O corte (!) evita que caia na regra de baixo
atualizar_frequencia(C, [OutroC-F|Resto], [OutroC-F|NovoResto]) :- 
    C \= OutroC,
    atualizar_frequencia(C, Resto, NovoResto).

% PASSO 3: Associar sublistas às frequências
associar_frequencias([], _, []).
associar_frequencias([S|Resto], Frequencias, [Freq-S|ParesResto]) :-
    tamanho(S, Comp),
    obter_frequencia(Comp, Frequencias, Freq),
    associar_frequencias(Resto, Frequencias, ParesResto).

% obter_frequencia/3
obter_frequencia(Comp, [Comp-Freq|_], Freq) :- !.
obter_frequencia(Comp, [_|Resto], Freq) :-
    obter_frequencia(Comp, Resto, Freq).

% PASSO 4: Ordenar pares pela frequência
ordenar_pares_freq([], []).
ordenar_pares_freq([P|Ps], Ordenado) :-
    ordenar_pares_freq(Ps, OrdenadoPs),
    inserir_ordenado_freq(P, OrdenadoPs, Ordenado).

inserir_ordenado_freq(P, [], [P]).
inserir_ordenado_freq(P, [Q|Qs], [P,Q|Qs]) :-
    comp_frequencia(P, Q).
inserir_ordenado_freq(P, [Q|Qs], [Q|Rs]) :-
    \+ comp_frequencia(P, Q),
    inserir_ordenado_freq(P, Qs, Rs).

% comp_frequencia/2 - Compara dois pares pela frequência
comp_frequencia(Freq1-_, Freq2-_) :-
    Freq1 < Freq2.

% PREDICADOS AUXILIARES

member(X, [X|_]).
member(X, [_|T]) :- member(X, T).