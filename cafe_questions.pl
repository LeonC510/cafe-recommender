:- module(cafe_questions, [
    ask/2,
    known/2,
    reset_answers/0,
    question_text/2,
    parse_time/2,
    recommendations/1
    ]).
:- encoding(utf8).

% How the user is asked each askable, and how their answers are remembered.
%
% ask(Attribute, Value) is the predicate the rules call. The first time an
% attribute is needed, the user is asked through the foreign predicate
% ask_user/4, which the Python front end (main.py or gui.py) registers:
%
%   ask_user(+Attribute, +QuestionText, +OptionLabels, -Reply)
%
% OptionLabels is a list of menu labels; Reply is then the number the user
% picked (1-based). If OptionLabels is [], the user types an answer, and
% Reply is that text. The answer is stored in known/2, so each question is
% asked at most once. Questions that no rule needs are never asked.

:- dynamic known/2.

reset_answers :-
    retractall(known(_, _)).

ask(Attribute, Value) :-
    known(Attribute, Answer),
    !,
    Value = Answer.
ask(Attribute, Value) :-
    get_answer(Attribute, "", Answer),
    assertz(known(Attribute, Answer)),
    Value = Answer.

get_answer(Attribute, Problem, Answer) :-
    question_text(Attribute, Question0),
    (   Problem == ""
    ->  Question = Question0
    ;   atomic_list_concat([Problem, ' ', Question0], Question)
    ),
    answer_kind(Attribute, Kind),
    kind_labels(Kind, Labels),
    user:ask_user(Attribute, Question, Labels, Reply),
    (   Reply == '$restart'
    ->  throw(restart)
    ;   true
    ),
    (   \+ interpret(Kind, Reply, _)
    ->  get_answer(Attribute, "Sorry, I didn't understand that.", Answer)
    ;   interpret(Kind, Reply, Answer0),
        \+ acceptable(Attribute, Answer0)
    ->  problem_text(Attribute, NewProblem),
        get_answer(Attribute, NewProblem, Answer)
    ;   interpret(Kind, Reply, Answer)
    ).

kind_labels(menu(Options), Labels) :-
    findall(Label, member(_-Label, Options), Labels).
kind_labels(time, []).

interpret(menu(Options), Reply, Value) :-
    integer(Reply),
    nth1(Reply, Options, Value-_).
interpret(time, Reply, Minutes) :-
    parse_time(Reply, Minutes).

acceptable(class_end, End) :-
    !,
    known(class_start, Start),
    End > Start.
acceptable(_, _).

problem_text(class_end, "That's not after your class starts.").


% ---------------------------------------------------------------------------
% Askables and their menus (extension 1: numbered menus)
% ---------------------------------------------------------------------------

answer_kind(class_day, menu([
    mon-"Monday", tue-"Tuesday", wed-"Wednesday", thu-"Thursday",
    fri-"Friday", sat-"Saturday", sun-"Sunday"])).
answer_kind(class_start, time).
answer_kind(class_end, time).
answer_kind(max_travel, menu([
    10-"Up to 10 minutes", 15-"Up to 15 minutes", 20-"Up to 20 minutes",
    30-"Up to 30 minutes", 45-"Up to 45 minutes", 60-"Up to an hour",
    9999-"Any amount of time"])).
answer_kind(transit_check, menu([
    no-"I'll walk", yes-"I'm open to public transport too"])).
answer_kind(wifi_needed, menu([
    yes-"I need the café's Wi-Fi", no-"I'll use my own hotspot"])).
answer_kind(outlet_needed, menu([
    yes-"Yes, I'll need to plug in", no-"No, my battery will last"])).
answer_kind(group_size, menu([
    1-"Just me", 2-"2 people", 3-"3 people", 4-"4 people",
    5-"5 people", 6-"6 people", 7-"7 people", 8-"8 people"])).
answer_kind(food_wanted, menu([
    drink-"Just a drink", snack-"A snack", meal-"A full meal"])).
answer_kind(vegan_needed, menu([
    yes-"Yes, I need vegan options", no-"No, I don't"])).


% ---------------------------------------------------------------------------
% Question text (extension 2: natural language, written with a DCG)
% ---------------------------------------------------------------------------
%
% Each question is a sentence built from words. Where an earlier answer is
% known, the question refers back to it, e.g. "Your Monday class starts at
% 2:00 pm. What time does it end?" instead of "class_end = ?".

question_text(Attribute, Text) :-
    phrase(question(Attribute), Words),
    words_text(Words, Text).

question(class_day) -->
    [what, day, is, your, class, '?'].
question(class_start) -->
    [what, time, does, your], class_on_day, [start, '?'].
question(class_end) -->
    { known(class_start, Start) },
    !,
    ['Your'], day_adjective, [class, starts, at], clock(Start), ['.'],
    [what, time, does, it, end, '?'].
question(class_end) -->
    [what, time, does, your, class, end, '?'].
question(max_travel) -->
    [how, many, minutes, can, you, spend], getting_there,
    [from, the, residence, hall, '?'].
question(transit_check) -->
    [do, you, want, to, walk, ',', or, are, you, also, open, to, taking,
     public, transport, '?'].
question(wifi_needed) -->
    [will, you, need, the, 'café\'s', 'Wi-Fi', ',', or, can, you, use,
     your, own, hotspot, '?'].
question(outlet_needed) -->
    class_length_intro,
    [will, you, need, an, outlet, ',', or, will, your, laptop, battery,
     last, '?'].
question(group_size) -->
    [how, many, people, need, seats, ',', including, you, '?'].
question(food_wanted) -->
    [are, you, just, getting, a, drink, ',', or, do, you, want, a, snack,
     or, a, full, meal, '?'].
question(vegan_needed) -->
    { known(food_wanted, Food) },
    !,
    [since, you, want], food_phrase(Food), [',', do, you, need, vegan,
     options, '?'].
question(vegan_needed) -->
    [do, you, need, vegan, food, options, '?'].

class_on_day -->
    { known(class_day, Day), !, day_name(Day, Name) },
    [class, on, Name].
class_on_day -->
    [class].

day_adjective -->
    { known(class_day, Day), !, day_name(Day, Name) },
    [Name].
day_adjective -->
    [].

getting_there -->
    { known(transit_check, no) },
    !,
    [walking, there].
getting_there -->
    [getting, there].

class_length_intro -->
    { known(class_start, Start), known(class_end, End), !,
      Length is End - Start },
    [your, class, is], duration(Length), [long, '.'].
class_length_intro -->
    [].

duration(Minutes) -->
    { Minutes < 60, ! },
    [Minutes, minutes].
duration(Minutes) -->
    { Hours is Minutes // 60, Rest is Minutes mod 60, Rest =:= 0, ! },
    hours(Hours).
duration(Minutes) -->
    { Hours is Minutes // 60, Rest is Minutes mod 60 },
    hours(Hours), [and, Rest, minutes].

hours(1) --> !, ['1', hour].
hours(N) --> [N, hours].

food_phrase(drink) --> [a, drink].
food_phrase(snack) --> [a, snack].
food_phrase(meal) --> [a, full, meal].

clock(Minutes) -->
    { format_time_of_day(Minutes, Text) },
    [Text].

day_name(mon, 'Monday').
day_name(tue, 'Tuesday').
day_name(wed, 'Wednesday').
day_name(thu, 'Thursday').
day_name(fri, 'Friday').
day_name(sat, 'Saturday').
day_name(sun, 'Sunday').

% Turn a list of words into a sentence: capitalize the first word of each
% sentence, and put no space before punctuation or just inside brackets.
words_text(Words, Text) :-
    words_parts(Words, start, Parts0),
    atomic_list_concat(Parts0, Text1),
    normalize_space(atom(Text0), Text1),
    atom_string(Text0, Text).

% State is start (start of a sentence), open (just after "("), or mid.
words_parts([], _, []).
words_parts([W|Ws], State, [Part|Parts]) :-
    format(atom(Atom), "~w", [W]),
    (   no_space_before(Atom)
    ->  Part = Atom
    ;   State == start
    ->  capitalize(Atom, Word),
        atom_concat(' ', Word, Part)
    ;   State == open
    ->  Part = Atom
    ;   atom_concat(' ', Atom, Part)
    ),
    (   ends_sentence(Atom) -> Next = start
    ;   Atom == '(' -> Next = open
    ;   Next = mid
    ),
    words_parts(Ws, Next, Parts).

no_space_before(',').
no_space_before('.').
no_space_before('?').
no_space_before(')').

ends_sentence('.').
ends_sentence('?').

capitalize(Atom, Capitalized) :-
    sub_atom(Atom, 0, 1, _, First),
    sub_atom(Atom, 1, _, 0, Rest),
    upcase_atom(First, Upper),
    atom_concat(Upper, Rest, Capitalized).


% ---------------------------------------------------------------------------
% Reading times the user types, e.g. "2pm", "2:30 pm", "14:30", "noon"
% ---------------------------------------------------------------------------

parse_time(Text, Minutes) :-
    text_to_string(Text, String0),
    string_lower(String0, String1),
    split_string(String1, "", " \t", [String]),
    string_codes(String, Codes0),
    exclude(==(0' ), Codes0, Codes),
    phrase(time_of_day(Minutes), Codes),
    Minutes >= 0,
    Minutes =< 1440.

time_of_day(720) --> "noon".
time_of_day(720) --> "midday".
time_of_day(Minutes) -->
    hour(Hour), optional_minutes(Mins), meridiem(Hour, Hour24),
    { Mins < 60, Minutes is Hour24 * 60 + Mins }.

optional_minutes(Mins) --> ( ":" ; "." ; "h" ), digits2(Mins), !.
optional_minutes(0) --> [].

meridiem(Hour, Hour24) -->
    am, !,
    { between(1, 12, Hour), ( Hour =:= 12 -> Hour24 = 0 ; Hour24 = Hour ) }.
meridiem(Hour, Hour24) -->
    pm, !,
    { between(1, 12, Hour), ( Hour =:= 12 -> Hour24 = 12 ; Hour24 is Hour + 12 ) }.
meridiem(Hour, Hour) -->
    { between(0, 24, Hour) }.

am --> "am".
am --> "a.m.".
am --> "a.m".
pm --> "pm".
pm --> "p.m.".
pm --> "p.m".

hour(Hour) --> digit(D1), digit(D2), !, { Hour is D1 * 10 + D2 }.
hour(Hour) --> digit(Hour).

digits2(N) --> digit(D1), digit(D2), { N is D1 * 10 + D2 }.

digit(D) --> [C], { code_type(C, digit(D)) }.

format_time_of_day(Minutes, midnight) :-
    Minutes mod 1440 =:= 0,
    !.
format_time_of_day(720, noon) :-
    !.
format_time_of_day(Minutes, Text) :-
    Hour24 is (Minutes // 60) mod 24,
    Mins is Minutes mod 60,
    (   Hour24 =:= 0  -> Hour = 12, Suffix = am
    ;   Hour24 < 12   -> Hour = Hour24, Suffix = am
    ;   Hour24 =:= 12 -> Hour = 12, Suffix = pm
    ;   Hour is Hour24 - 12, Suffix = pm
    ),
    format(atom(Text), "~d:~|~`0t~d~2+ ~w", [Hour, Mins, Suffix]).


% ---------------------------------------------------------------------------
% Results, described in plain sentences and sorted by travel time
% ---------------------------------------------------------------------------
%
% recommendations(-Lines) runs find_cafe/1 (the team's main rule), drops
% duplicates, and returns one sentence per cafe, nearest first.

recommendations(Lines) :-
    findall(Cafe, user:find_cafe(Cafe), Found),
    sort(Found, Cafes),
    findall(Minutes-Line,
            ( member(Cafe, Cafes), describe_cafe(Cafe, Minutes, Line) ),
            Keyed),
    keysort(Keyed, Sorted),
    pairs_values(Sorted, Lines).

describe_cafe(Cafe, Minutes, Line) :-
    best_trip(Cafe, Mode, Minutes),
    cafe:name(Cafe, Name),
    cafe:neighborhood(Cafe, Neighborhood),
    cafe:address(Cafe, Address),
    phrase(cafe_sentence(Cafe, Name, Neighborhood, Address, Mode, Minutes), Words),
    words_text(Words, Line).

cafe_sentence(Cafe, Name, Neighborhood, Address, Mode, Minutes) -->
    [Name, '(', Address, ',', Neighborhood, ')', is, Minutes, minutes],
    mode_phrase(Mode), [from, the, residence, hall],
    closing_phrase(Cafe), ['.'].

mode_phrase(walk) --> [on, foot].
mode_phrase(transit) --> [by, public, transport].

closing_phrase(Cafe) -->
    { known(class_day, Day),
      cafe:opening_hours(Cafe, Day, _, Close),
      day_name(Day, DayName),
      format_time_of_day(Close, CloseText) },
    !,
    [',', and, is, open, until, CloseText, on, DayName].
closing_phrase(_) --> [].

best_trip(Cafe, Mode, Minutes) :-
    (   known(transit_check, yes)
    ->  findall(M-Md, cafe:travel_time(Cafe, Md, M), Trips),
        keysort(Trips, [Minutes-Mode|_])
    ;   Mode = walk,
        cafe:travel_time(Cafe, walk, Minutes)
    ).
