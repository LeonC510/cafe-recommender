:- use_module(cafe_questions).
:- use_module(cafe).

% ask/2 lives in cafe_questions.pl now (replaces the placeholder that was here)
% it asks the user through ask_user/4, a python function that main.py or gui.py
% plugs in before running anything
% cafe.pl can call ask without importing it since prolog looks it up in user when it runs
