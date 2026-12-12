:- module(cafe, [
    cafe/1,
    reachable_in_time/1,
    travel_time_cap_satisfied/1,
    network_avail/1,
    power_avail/1,
    seats_avail/1,
    food_avail/1,
    vegan_avail/1,
    open_for_class/1
    ]).

:- consult(cafe_facts).
:- consult(cafe_askables).

% Travel time
travel_time(Cafe, Time) :-
    travel_time(Cafe, walk, Time).

travel_time(Cafe, Time) :-
    transit_okay(),
    travel_time(Cafe, transit, Time).

% Whether reachable
reachable_in_time(Cafe) :-
    current_time(CurrentTime),
    class_start_time(ClassStartTime),
    once((  % once is needed so that travel_time/2 doesn't cause duplicates
        travel_time(Cafe, TravelTime),
        CurrentTime + TravelTime =< ClassStartTime
    )).

% Travel time cap
travel_time_cap_satisfied(Cafe) :-
    travel_time_cap(Cap),
    once((
        travel_time(Cafe, TravelTime),
        TravelTime =< Cap
    )).

% Network availability
network_avail(Cafe) :-
    wifi(Cafe, reliable), !.    % ! cut is needed to prevent duplicates.

network_avail(_) :-
    have_hotspot().

% Power availability
power_avail(Cafe) :-
    outlet(Cafe, yes), !.    % ! cut is needed to prevent duplicates.

power_avail(_) :-
    have_battery().

% Seats availability
seats_avail(Cafe) :-
    group_size(GroupSize),
    max_group(Cafe, MaxGroupSize),
    GroupSize =< MaxGroupSize.

% Food type availability
food_avail(Cafe) :-
    food_type(FoodTypeDesired),
    food(Cafe, FoodTypeProvided),
    FoodTypeDesired =< FoodTypeProvided.

% Vegan availability
vegan_avail(Cafe) :-
    vegan(Cafe, yes), !.    % ! cut is needed to prevent duplicates.

vegan_avail(_) :-
    not_vegan().

% Opening times
is_open(Cafe, Day, Time) :-
    opening_hours(Cafe, Day, OpenTime, CloseTime),
    Time >= OpenTime,
    Time =< CloseTime.

open_for_class(Cafe, Day, StartTime, EndTime) :-
    is_open(Cafe, Day, StartTime),
    is_open(Cafe, Day, EndTime).

open_for_class(Cafe) :-
    class_start_time(ClassStartTime),
    class_end_time(ClassEndTime),
    class_day(Day),
    open_for_class(Cafe, Day, ClassStartTime, ClassEndTime).
