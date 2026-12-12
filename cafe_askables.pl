% All askables are defined here.
% Can be treated as a list of which attributes that the foreign `ask_user` predicate needs to handle.

:- use_module(ask).

current_time(CurrentTime) :- 
    ask(current_time, CurrentTime).

class_start_time(ClassStartTime) :- 
    ask(class_start_time, ClassStartTime).

class_end_time(ClassEndTime) :- 
    ask(class_end_time, ClassEndTime).

class_day(Day) :- 
    ask(class_day, Day).

transit_okay() :- 
    ask(use_transit_okay, TruthValue),
    TruthValue = yes.

travel_time_cap(Cap) :- 
    ask(travel_time_cap, Cap).

have_hotspot() :-
    ask(have_hotspot, TruthValue),
    TruthValue = yes.

have_battery() :-
    ask(have_battery, TruthValue),
    TruthValue = yes.

group_size(GroupSize) :- 
    ask(group_size, GroupSize).

% Get food type that the user wants; possible values:
% 0: only provides drinks
% 1: provides drinks and snacks
% 2: provides drinks, snacks and meals
food_type(FoodType) :- 
    ask(food_type, FoodType).

not_vegan() :- 
    ask(vegan, TruthValue),
    TruthValue = no.

