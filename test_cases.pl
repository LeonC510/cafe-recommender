% test cases, run with: swipl test_cases.pl
% each case gives the system its answers and checks the cafes it recommends
% the expected cafes were worked out by hand, see test_cases.md for why

:- encoding(utf8).
:- consult(main).

% case(Name, Answers, ExpectedCafes)
% wi-fi requirement and walking-only travel limit
case("Case 1",
    [class_day-"Monday", class_start-"2pm", class_end-"3:30 pm",
     max_travel-"20 minutes", transit_check-"I'll walk",
     wifi_needed-"I need the café's Wi-Fi", outlet_needed-"No, my battery will last",
     group_size-"Just me", food_wanted-"Just a drink"],
    ["Feltin del Bajo", "Tostado - Puerto Madero", "La Poesía",
     "Punto Café - San Telmo", "Sorbo Café BA"]).

% cafes closed on the class day
case("Case 2",
    [class_day-"Sunday", class_start-"10am", class_end-"11:30 am",
     max_travel-"45 minutes", transit_check-"Public transport is fine",
     wifi_needed-"I need the café's Wi-Fi", outlet_needed-"No, my battery will last",
     group_size-"2", food_wanted-"A snack", vegan_needed-"No"],
    ["Casa Telma", "Tostado - Puerto Madero", "La Poesía", "Manifiesto (Retiro)",
     "Bicho Café de Especialidad", "Cuervo Café", "Rita Specialty Coffee Sinclair",
     "Moshu Treehouse", "Casa Dingo"]).

% group size, food type, vegan options and outlets together
case("Case 3",
    [class_day-"Wednesday", class_start-"9am", class_end-"11am",
     max_travel-"30 minutes", transit_check-"Public transport is fine",
     wifi_needed-"I need the café's Wi-Fi", outlet_needed-"Yes",
     group_size-"5", food_wanted-"A full meal", vegan_needed-"Yes"],
    ["Tostado - Puerto Madero"]).

% cafe has to stay open until class ends
case("Case 4",
    [class_day-"Monday", class_start-"7pm", class_end-"9:30 pm",
     max_travel-"20 minutes", transit_check-"I'll walk",
     wifi_needed-"I need the café's Wi-Fi", outlet_needed-"No, my battery will last",
     group_size-"Just me", food_wanted-"Just a drink"],
    ["La Poesía"]).

% no cafes match
case("Case 5",
    [class_day-"Monday", class_start-"6am", class_end-"7am",
     max_travel-"No limit", transit_check-"Public transport is fine",
     wifi_needed-"I'll use my hotspot", outlet_needed-"No, my battery will last",
     group_size-"Just me", food_wanted-"Just a drink"],
    []).

:- dynamic current_answers/1.

% stands in for the python ask_user, answers from the case instead of a person
ask_user(Attribute, Question, Labels, Reply) :-
    current_answers(Answers),
    (   memberchk(Attribute-Answer, Answers)
    ->  true
    ;   throw(missing_answer(Attribute))
    ),
    format("  Q: ~w~n     ~w~n", [Question, Answer]),
    (   Labels == []
    ->  atom_string(Reply, Answer)
    ;   nth1(Reply, Labels, Answer)
    ).

run_case(Name, Answers, Expected, Result) :-
    format("~n=== ~w ===~n", [Name]),
    retractall(current_answers(_)),
    assertz(current_answers(Answers)),
    reset_answers,
    recommendations(Lines),
    format("  recommended:~n"),
    forall(nth1(N, Lines, Line), format("    ~w. ~w~n", [N, Line])),
    ( Lines == [] -> format("    (nothing)~n") ; true ),
    (   matches(Lines, Expected)
    ->  Result = pass
    ;   Result = fail,
        atomic_list_concat(Expected, ', ', ExpectedText),
        format("  expected: ~w~n", [ExpectedText])
    ),
    format("  ~w~n", [Result]).

% each line starts with the cafe name and then its address in brackets
matches([], []).
matches([Line|Lines], [Name|Names]) :-
    string_concat(Name, " (", Start),
    string_concat(Start, _, Line),
    matches(Lines, Names).

run_tests :-
    findall(N-A-E, case(N, A, E), Cases),
    catch(
        ( findall(R, (member(N-A-E, Cases), run_case(N, A, E, R)), Results),
          include(==(pass), Results, Passed),
          length(Passed, P), length(Results, T),
          format("~n~w/~w passed~n", [P, T]) ),
        Error,
        explain(Error)).

explain(missing_answer(Attribute)) :- !,
    format("~nthe rules asked about ~w but the case has no answer for it, add one~n", [Attribute]).
explain(error(existence_error(procedure, What), _)) :-
    ( What = find_cafe/1 ; What = _:find_cafe/1 ), !,
    format("~nfind_cafe/1 isn't written yet, so there are no rules to test~n").
explain(Error) :-
    print_message(error, Error).

:- initialization((run_tests, halt)).
