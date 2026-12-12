% test cases, run with: swipl test_cases.pl
% each case gives the system its answers and checks the cafes it recommends
% the expected cafes were worked out by hand, see test_cases.md for why

:- encoding(utf8).
:- consult(main).

% case(Name, Answers, ExpectedCafes)
% wi-fi requirement and walking-only travel limit
case("Case 1",
    [current_time-"1pm", class_day-"Monday", class_start_time-"2pm", class_end_time-"3:30 pm",
     travel_time_cap-"20 minutes", use_transit_okay-"No, I'll walk",
     have_hotspot-"No", have_battery-"Yes, it'll last",
     group_size-"Just me", food_type-"Just a drink", vegan-"No"],
    ["Feltin del Bajo", "Tostado - Puerto Madero", "La Poesía",
     "Punto Café - San Telmo", "Sorbo Café BA"]).

% cafes closed on the class day
case("Case 2",
    [current_time-"9am", class_day-"Sunday", class_start_time-"10am", class_end_time-"11:30 am",
     travel_time_cap-"45 minutes", use_transit_okay-"Yes, public transport is fine",
     have_hotspot-"No", have_battery-"Yes, it'll last",
     group_size-"2", food_type-"A snack", vegan-"No"],
    ["Casa Telma", "Tostado - Puerto Madero", "La Poesía", "Manifiesto (Retiro)",
     "Bicho Café de Especialidad", "Cuervo Café", "Rita Specialty Coffee Sinclair",
     "Moshu Treehouse", "Casa Dingo"]).

% group size, food type and vegan options together
case("Case 3",
    [current_time-"8am", class_day-"Wednesday", class_start_time-"9am", class_end_time-"11am",
     travel_time_cap-"30 minutes", use_transit_okay-"Yes, public transport is fine",
     have_hotspot-"No", have_battery-"Yes, it'll last",
     group_size-"5", food_type-"A full meal", vegan-"Yes, I need vegan options"],
    ["Tostado - Puerto Madero"]).

% cafe has to stay open until class ends
case("Case 4",
    [current_time-"6pm", class_day-"Monday", class_start_time-"7pm", class_end_time-"9:30 pm",
     travel_time_cap-"20 minutes", use_transit_okay-"No, I'll walk",
     have_hotspot-"No", have_battery-"Yes, it'll last",
     group_size-"Just me", food_type-"Just a drink", vegan-"No"],
    ["La Poesía"]).

% no cafes match
case("Case 5",
    [current_time-"5am", class_day-"Monday", class_start_time-"6am", class_end_time-"7am",
     travel_time_cap-"No limit", use_transit_okay-"Yes, public transport is fine",
     have_hotspot-"Yes, I have a hotspot", have_battery-"Yes, it'll last",
     group_size-"Just me", food_type-"Just a drink", vegan-"No"],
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
    ask:reset_answers,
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
explain(Error) :-
    print_message(error, Error).

:- initialization((run_tests, halt)).
