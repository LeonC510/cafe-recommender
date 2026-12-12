% turns the cafes top_goal/1 finds into sentences, nearest first
:- module(results, [
    recommendations/1
    ]).
:- encoding(utf8).
:- use_module(ask_user, [day_name/2, time_text/2]).

recommendations(Lines) :-
    findall(Cafe, user:top_goal(Cafe), Found),
    sort(Found, Cafes),
    findall(Minutes-Line, (member(Cafe, Cafes), describe(Cafe, Minutes, Line)), Pairs),
    keysort(Pairs, Sorted),
    pairs_values(Sorted, Lines).

describe(Cafe, Minutes, Line) :-
    fastest_trip(Cafe, Mode, Minutes),
    cafe:name(Cafe, Name),
    cafe:neighborhood(Cafe, Area),
    cafe:address(Cafe, Address),
    ask:known(class_day, Day),
    once(cafe:opening_hours(Cafe, Day, _, Close)),
    day_name(Day, DayName),
    time_text(Close, CloseText),
    ( Mode == walk -> How = 'on foot' ; How = 'by public transport' ),
    format(atom(Line), "~w (~w, ~w) is ~w minutes ~w, open until ~w on ~w.",
           [Name, Address, Area, Minutes, How, CloseText, DayName]).

% walking, or whichever is faster if okay with transit
fastest_trip(Cafe, Mode, Minutes) :-
    (   ask:known(use_transit_okay, yes)
    ->  findall(M-Md, cafe:travel_time(Cafe, Md, M), Trips),
        keysort(Trips, [Minutes-Mode|_])
    ;   Mode = walk,
        cafe:travel_time(Cafe, walk, Minutes)
    ).
