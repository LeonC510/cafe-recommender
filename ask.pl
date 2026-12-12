:- module(ask, [
    ask/2
    ]).

% Initialize
:- dynamic known/2. % known(Attribute, Value)

% ask/2 wrapper, adapted from https://www.amzi.com/ExpertSystemsInProlog/02usingprolog.php
ask(Attribute, Value):-
    known(Attribute, Value), % succeed if true
    !. % stop looking
        
ask(Attribute, Value):-
    ask_user(Attribute, Value),
    asserta(known(Attribute, Value)). % remember it
    
% Need to be implemented as a foreign predicate in Python; 
% delete here after Python implementation.
ask_user(Attribute, Value):-
    write(Attribute:Value), % ask user
    write('? : '),
    read(Value). % get the answer
