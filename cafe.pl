:- module(cafe, [
    opening_for_class/4,
    travel_time/2
    ]).

:- consult(cafe_facts).
:- consult(cafe_askables).

% Evaluate whether cafe is open at a given time
is_open(Cafe, Day, Time) :-
    opening_hours(Cafe, Day, OpenTime, CloseTime),
    Time >= OpenTime,
    Time =< CloseTime.

opening_for_class(Cafe, Day, StartTime, EndTime) :-
    is_open(Cafe, Day, StartTime),
    is_open(Cafe, Day, EndTime).

travel_time(Cafe, Time) :-
    travel_time(Cafe, walk, Time).

travel_time(Cafe, Time) :-
    transit_okay(),
    travel_time(Cafe, transit, Time).

