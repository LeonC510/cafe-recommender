:- use_module(cafe_questions).
:- use_module(cafe).

% ask/2 now comes from cafe_questions.pl. It asks the user through the
% foreign predicate ask_user/4, which main.py (text) or gui.py (window)
% registers before running a query.
