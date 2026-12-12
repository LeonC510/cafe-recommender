:- module(ask, [
    ask/2
    ]).

% Initialize
:- dynamic known/3. % known(TruthValue, Attribute, Value)

% ask/2 wrapper, adapted from https://www.amzi.com/ExpertSystemsInProlog/02usingprolog.php
ask(Attribute, Value):-
    known(yes, Attribute, Value), % succeed if true
    !. % stop looking
    
ask(Attribute, Value):-
    known(_, Attribute, Value), % fail if false
    !, fail.
    
ask(Attribute, Value):-
    ask_user(TruthValue, Attribute, Value),
    asserta(known(TruthValue, Attribute, Value)), % remember it
    TruthValue == yes. % succeed or fail
    
% Need to be implemented as a foreign predicate in Python; 
% delete here after Python implementation.
ask_user(TruthValue, Attribute, Value):-
    write(Attribute:Value), % ask user
    write('? : '),
    read(Value),
    TruthValue = yes. % get the answer
