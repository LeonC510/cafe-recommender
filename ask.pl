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
    
% implemented in ask_user.pl, which asks through python
ask_user(Attribute, Value):-
    ask_user:get_answer(Attribute, Value).
