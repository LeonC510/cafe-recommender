:- use_module(cafe).
    
% Need to be implemented as a foreign predicate in Python; 
% delete here after Python implementation.
ask(Attribute, Response) :-
    write('Is transit okay? (yes/no)'),
    read(Response),
    assert(transit_okay(Response)).