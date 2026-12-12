:- use_module(results).
:- use_module(cafe).

% Main goal to seek 
top_goal(Cafe) :-
    cafe(Cafe),
    reachable_in_time(Cafe),
    open_for_class(Cafe),    % early, since opening hours rule out the most cafes
    travel_time_cap_satisfied(Cafe),
    network_avail(Cafe),
    power_avail(Cafe),
    seats_avail(Cafe),
    food_avail(Cafe),
    vegan_avail(Cafe).
