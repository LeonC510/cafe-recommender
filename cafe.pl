:- module(cafe, [
    is_open/3
    ]).
:- consult(cafe_facts).

% Evaluate whether cafe is open at a given time
is_open(Cafe, Day, Time) :-
    opening_hours(Cafe, Day, OpenTime, CloseTime),
    Time >= OpenTime,
    Time =< CloseTime.