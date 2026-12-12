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
    
% cafe_questions.pl writes the question, python shows it to the user,
% and the answer comes back as a value the rules can use
ask_user(Attribute, Value):-
    cafe_questions:get_answer(Attribute, Value).
