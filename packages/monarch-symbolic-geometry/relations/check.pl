% SPDX-License-Identifier: AGPL-3.0-only
:- use_module(registry).
:- begin_tests(batch_registry).

test(source_rows) :-
    registry(R),
    findall(N, operator(R, _, N, _), Names),
    length(Names, 8).
test(shared_id_has_two_distinct_operators, true(Pairs ==
     ["NB-N019"-["SYMBOL_BOUNDARY","SYMBOL_ENTROPY"]])) :-
    registry(R), findall(Id-Ns, shared_identifier(R, Id, Ns), Pairs).
test(resonance_definition, true(Texts == ["Co-activity fraction over T_total"])) :-
    registry(R), findall(T, operator(R, "NB-N001", "SYMBOL_RESONANCE", T), Texts).
test(unresolved_definition_order, true(Missing ==
     ["NB-N008"-"SYMBOL_INVERSION","NB-N017"-"SYMBOL_ATTRACTOR"])) :-
    registry(R), findall(Id-N, unresolved(R, Id, N), Missing).
test(drift_has_no_unresolved_status, [fail]) :-
    registry(R), unresolved(R, "NB-N016", _).
test(unknown_id, [fail]) :-
    registry(R), operator(R, "NB-N099", _, _).
test(overlapping_ids_do_not_define_same_operator, [fail]) :-
    registry(R), operator(R, "NB-N019", "SYMBOL_DRIFT", _).
test(wrong_record_width, [fail]) :-
    symbol_registry:operator_row(["ONLY", "TWO"], _).

registry(R) :-
    current_prolog_flag(argv, [Dir]),
    load_registry(Dir, R).

:- end_tests(batch_registry).
