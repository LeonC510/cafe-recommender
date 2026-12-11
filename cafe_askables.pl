% All askables are defined here.
% Can be treated as a list of which attributes that the foreign `ask` predicate needs to handle.

transit_okay() :- 
    ask(transit_check, yes).

