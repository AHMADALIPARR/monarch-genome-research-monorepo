% SPDX-License-Identifier: AGPL-3.0-only
:- module(symbol_registry,
          [ load_registry/2, operator/4, unresolved/3, shared_identifier/3 ]).
:- use_module(library(readutil)).
:- use_module(library(apply), [maplist/2, maplist/3]).
:- use_module(library(lists), [member/2, same_length/2]).

load_registry(Dir, registry(Operators, Unresolved)) :-
    directory_file_path(Dir, 'operators.tsv', OperatorsPath),
    directory_file_path(Dir, 'resolution.tsv', ResolutionPath),
    table(OperatorsPath, ["Operator","Formula / Definition","NB-ID"], Rows),
    table(ResolutionPath, ["Operator","NB-ID","Definition state"], Status),
    maplist(operator_row, Rows, Operators),
    maplist(unresolved_row, Status, Unresolved),
    maplist(known_unresolved(Operators), Unresolved),
    findall(Name, member(op(Name, _, _), Operators), Names),
    all_distinct(Names),
    all_distinct(Unresolved).

table(Path, Header, Rows) :-
    setup_call_cleanup(open(Path, read, In, [encoding(utf8)]),
        (read_line_to_string(In, HeaderLine),
         split_string(HeaderLine, "\t", "", Header),
         table_rows(In, Rows)),
        close(In)).
table_rows(In, Rows) :-
    read_line_to_string(In, Line),
    ( Line == end_of_file
    -> Rows = []
    ;  split_string(Line, "\t", "", Row),
       Rows = [Row|Rest],
       table_rows(In, Rest)
    ).

nonempty(X) :- X \== "".
all_distinct(X) :- sort(X, U), same_length(X, U).
operator_row([Name, Formula, Id], op(Name, Id, Formula)) :-
    maplist(nonempty, [Name, Formula, Id]).
unresolved_row([Name, Id, "unresolved"], Name-Id) :-
    maplist(nonempty, [Name, Id]).
known_unresolved(Ops, Name-Id) :- memberchk(op(Name, Id, _), Ops).

operator(registry(Ops, _), Id, Name, Definition) :-
    member(op(Name, Id, Definition), Ops).
unresolved(registry(_, Missing), Id, Name) :-
    member(Name-Id, Missing).
shared_identifier(R, Id, Names) :-
    setof(Name, D^operator(R, Id, Name, D), Names),
    Names = [_,_|_].
