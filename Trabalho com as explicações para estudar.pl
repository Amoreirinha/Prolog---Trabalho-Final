% ATIVIDADE 1 - ORDENAÇÃO DE LISTAS DE LISTAS
% Aluno: Joaquim Pedro do Nascimento Moreira de Jesus
% Disciplina: Programação Lógica

% ==============================================================================
% PARTE A - ORDENAÇÃO PELO TAMANHO (lsort/2)
% O objetivo desta parte é receber uma lista de listas e ordená-las de 
% acordo com o número de elementos (comprimento) de cada sublista.
% ==============================================================================

% PREDICADO PRINCIPAL: lsort/2
% Recebe InList (lista original) e retorna OutList (lista ordenada por tamanho).
lsort(InList, OutList) :-
    % 1. Transforma cada sublista em um par do tipo: Comprimento-Sublista.
    associar_comprimentos(InList, Pares),
    % 2. Ordena esses pares criados baseando-se na chave (o comprimento).
    ordenar_pares(Pares, ParesOrdenados),
    % 3. Remove a chave (comprimento), deixando apenas as sublistas já na ordem correta.
    extrair_sublistas(ParesOrdenados, OutList).

% tamanho/2 - Calcula o comprimento de uma lista.
% Caso base: O tamanho de uma lista vazia é 0.
tamanho([], 0).
% Passo recursivo: O tamanho de uma lista com pelo menos um elemento (Ignora a cabeça com '_')
% é o tamanho da cauda (T) mais 1.
tamanho([_|T], N) :- 
    tamanho(T, N1), 
    N is N1 + 1. % O operador 'is' é usado para avaliar expressões matemáticas em Prolog.

% associar_comprimentos/2 - Cria pares (comprimento-sublista)
% Caso base: Uma lista vazia resulta em uma lista vazia de pares.
associar_comprimentos([], []).
% Passo recursivo: Pega a primeira sublista (S), calcula seu tamanho (Comp) e 
% cria o par Comp-S. Repete para o resto da lista. O uso do hífen (-) é um 
% padrão comum em Prolog para criar pares chave-valor.
associar_comprimentos([S|Resto], [Comp-S|ParesResto]) :-
    tamanho(S, Comp),
    associar_comprimentos(Resto, ParesResto).

% ordenar_pares/2 - Ordena pares pelo comprimento (Implementação do Insertion Sort)
% Caso base: Lista vazia já está ordenada.
ordenar_pares([], []).
% Passo recursivo: Ordena o resto da lista (Ps) e depois insere o primeiro 
% par (P) na posição correta da lista já ordenada (OrdenadoPs).
ordenar_pares([P|Ps], Ordenado) :-
    ordenar_pares(Ps, OrdenadoPs),
    inserir_ordenado(P, OrdenadoPs, Ordenado).

% inserir_ordenado/3 - Lógica de inserção para o algoritmo de ordenação acima.
% Caso base 1: Inserir um par P em uma lista vazia resulta em uma lista com P.
inserir_ordenado(P, [], [P]).
% Caso 2: Se P deve vir antes de Q (comparando os tamanhos), P assume a cabeça da lista.
inserir_ordenado(P, [Q|Qs], [P,Q|Qs]) :-
    comp_tamanho(P, Q).
% Caso 3: Se P não deve vir antes de Q, mantemos Q na cabeça e tentamos inserir P no resto (Qs).
inserir_ordenado(P, [Q|Qs], [Q|Rs]) :-
    % Implicitamente aqui P é maior que Q, então a recursão continua.
    inserir_ordenado(P, Qs, Rs).

% comp_tamanho/2 - Regra de comparação
% Compara as chaves (Comp1 e Comp2) dos pares, ignorando os valores (as sublistas) com '_'.
% Retorna verdadeiro se o Comprimento 1 for menor ou igual ao Comprimento 2.
comp_tamanho(Comp1-_, Comp2-_) :-
    Comp1 =< Comp2.

% extrair_sublistas/2 - Remove os comprimentos mantendo só as listas
% Caso base: Lista de pares vazia retorna lista vazia.
extrair_sublistas([], []).
% Passo recursivo: Ignora o comprimento (_) e extrai apenas a sublista (S).
extrair_sublistas([_-S|Resto], [S|SublistasResto]) :-
    extrair_sublistas(Resto, SublistasResto).


% ==============================================================================
% PARTE B - ORDENAÇÃO PELA FREQUÊNCIA DOS COMPRIMENTOS (lfsort/2)
% O objetivo desta parte é ordenar a lista de forma que sublistas cujos
% tamanhos aparecem com menos frequência fiquem no início (comprimentos raros primeiro).
% ==============================================================================

% PREDICADO PRINCIPAL: lfsort/2
lfsort(InList, OutList) :-
    % Passo 1: Extrai apenas os tamanhos das sublistas presentes na lista inicial.
    obter_comprimentos(InList, Comprimentos),
    
    % Passo 2: Conta quantas vezes cada comprimento aparece.
    calcular_frequencias(Comprimentos, Frequencias),
    % sort/2 é um predicado built-in do Prolog que remove duplicatas e ordena.
    % Aqui, garante que a tabela de frequências fique organizada.
    sort(Frequencias, FrequenciasOrdenadas),  
    
    % Passo 3: Vincula cada sublista original à frequência do seu tamanho (Par Frequência-Sublista).
    associar_frequencias(InList, FrequenciasOrdenadas, ParesFreq),
    
    % Passo 4: Ordena a nova lista de pares usando a frequência como critério.
    ordenar_pares_freq(ParesFreq, ParesOrdenados),
    
    % Passo 5: Remove as frequências, devolvendo apenas as sublistas ordenadas.
    extrair_sublistas(ParesOrdenados, OutList).

% PASSO 1: obter_comprimentos/2
% Mapeia uma lista de listas para uma lista de números (os tamanhos de cada uma).
obter_comprimentos([], []).
obter_comprimentos([S|Resto], [Comp|CompsResto]) :-
    tamanho(S, Comp),
    obter_comprimentos(Resto, CompsResto).

% PASSO 2: calcular_frequencias/2 e contar_ocorrencias/3
% Inicia a contagem de frequências passando uma lista acumuladora vazia [].
calcular_frequencias(Comprimentos, Frequencias) :-
    contar_ocorrencias(Comprimentos, [], Frequencias).

% Caso base: quando acabar a lista de comprimentos, a lista acumuladora é o resultado final.
contar_ocorrencias([], Frequencias, Frequencias).
% Passo recursivo: Pega o primeiro comprimento (C), atualiza a tabela de frequências,
% e passa o resultado adiante para o resto da lista.
contar_ocorrencias([C|Resto], FrequenciasAtuais, FrequenciasFinais) :-
    atualizar_frequencia(C, FrequenciasAtuais, NovasFrequencias),
    contar_ocorrencias(Resto, NovasFrequencias, FrequenciasFinais).

% atualizar_frequencia/3 - Lógica de contagem
% Caso 1: O comprimento C ainda não está na lista de frequências. Adiciona com contagem 1.
atualizar_frequencia(C, [], [C-1]).
% Caso 2: O comprimento C já existe na tabela de frequências.
atualizar_frequencia(C, [C-F|Resto], [C-NovaF|Resto]) :- 
    NovaF is F + 1, !. % O corte (!) é fundamental aqui. Ele avisa ao Prolog: "Já encontrei C e atualizei, não tente as outras regras abaixo!".
% Caso 3: O comprimento atual (OutroC) da tabela não é o C que estamos procurando.
% Então, ignoramos (mantemos OutroC-F) e buscamos C no resto da lista.
atualizar_frequencia(C, [OutroC-F|Resto], [OutroC-F|NovoResto]) :- 
    C \= OutroC, % Garante que C e OutroC são diferentes
    atualizar_frequencia(C, Resto, NovoResto).

% PASSO 3: associar_frequencias/3
% Mapeia as sublistas aos seus respectivos valores de frequência.
associar_frequencias([], _, []).
associar_frequencias([S|Resto], Frequencias, [Freq-S|ParesResto]) :-
    tamanho(S, Comp), % Descobre o tamanho da sublista atual S
    obter_frequencia(Comp, Frequencias, Freq), % Consulta a tabela para ver qual a frequência desse tamanho
    associar_frequencias(Resto, Frequencias, ParesResto). % Faz o mesmo para o resto

% obter_frequencia/3 - Busca a frequência de um comprimento específico na tabela
% Caso 1: Encontrou o comprimento na cabeça da lista. Retorna a Freq. 
% O corte (!) evita que ele continue buscando depois de já ter achado.
obter_frequencia(Comp, [Comp-Freq|_], Freq) :- !.
% Caso 2: Se não é o da cabeça, procura no resto da lista.
obter_frequencia(Comp, [_|Resto], Freq) :-
    obter_frequencia(Comp, Resto, Freq).

% PASSO 4: ordenar_pares_freq/2 - Ordena os pares usando Insertion Sort (similar à Parte A)
% Mas desta vez, a chave de ordenação é a Frequência, não o Comprimento.
ordenar_pares_freq([], []).
ordenar_pares_freq([P|Ps], Ordenado) :-
    ordenar_pares_freq(Ps, OrdenadoPs),
    inserir_ordenado_freq(P, OrdenadoPs, Ordenado).

inserir_ordenado_freq(P, [], [P]).
inserir_ordenado_freq(P, [Q|Qs], [P,Q|Qs]) :-
    comp_frequencia(P, Q).
inserir_ordenado_freq(P, [Q|Qs], [Q|Rs]) :-
    \+ comp_frequencia(P, Q), % \+ é a negação em Prolog. "Se P NÃO for menor que Q..."
    inserir_ordenado_freq(P, Qs, Rs).

% comp_frequencia/2 - Compara dois pares pela frequência
% Aqui, usamos '<' em vez de '=<' porque na ordenação de frequências, 
% geralmente queremos ordenação estrita.
comp_frequencia(Freq1-_, Freq2-_) :-
    Freq1 < Freq2.

% ==============================================================================
% PREDICADOS AUXILIARES
% ==============================================================================

% member/2 - Predicado clássico para verificar se X pertence a uma lista.
% Caso base: X é a cabeça da lista.
member(X, [X|_]).
% Passo recursivo: X pertence à cauda da lista.
% (Nota: Embora listado no seu código, este predicado não está sendo ativamente 
% chamado pelas funções lsort ou lfsort na implementação acima, mas é um bom 
% utilitário para se ter).
member(X, [_|T]) :- member(X, T).