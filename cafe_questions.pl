% the questions, menus and answers behind ask/2 in ask.pl
% ask.pl calls get_answer/2, which sends the question to python through ask_user/4
:- module(cafe_questions, [
    reset_answers/0,
    recommendations/1
    ]).
:- encoding(utf8).

% answers are remembered in ask.pl as known/2
known(Attribute, Value) :-
    ask:known(Attribute, Value).

reset_answers :-
    retractall(ask:known(_, _)).

get_answer(Attribute, Answer) :-
    question_text(Attribute, Question),
    get_answer(Attribute, Question, Answer).

get_answer(Attribute, Question, Answer) :-
    options(Attribute, Options),
    findall(Label, member(_-Label, Options), Labels),
    user:ask_user(Attribute, Question, Labels, Reply),
    % python sends this when they hit start over
    ( Reply == '$restart' -> throw(restart) ; true ),
    (   read_reply(Attribute, Options, Reply, Answer)
    ->  true
    ;   question_text(Attribute, Plain),
        atom_concat('Sorry, that didn\'t work. ', Plain, Again),
        get_answer(Attribute, Again, Answer)
    ).

% menus send back the option number, times get typed in
read_reply(_, Options, Reply, Value) :-
    Options \== [],
    integer(Reply),
    nth1(Reply, Options, Value-_).
read_reply(current_time, [], Reply, Minutes) :-
    parse_time(Reply, Minutes).
read_reply(class_start_time, [], Reply, Minutes) :-
    parse_time(Reply, Minutes).
read_reply(class_end_time, [], Reply, Minutes) :-
    parse_time(Reply, Minutes),
    ( known(class_start_time, Start) -> Minutes > Start ; true ).


% --- menus (extension 1) ---
% value-label pairs, the rules get the value and the user sees the label
% the attribute names are the ones in cafe_askables.pl

options(current_time, []).
options(class_start_time, []).
options(class_end_time, []).
options(class_day, [mon-"Monday", tue-"Tuesday", wed-"Wednesday",
    thu-"Thursday", fri-"Friday", sat-"Saturday", sun-"Sunday"]).
options(travel_time_cap, [10-"10 minutes", 15-"15 minutes", 20-"20 minutes",
    30-"30 minutes", 45-"45 minutes", 60-"An hour", 9999-"No limit"]).
options(use_transit_okay, [no-"No, I'll walk", yes-"Yes, public transport is fine"]).
options(have_hotspot, [yes-"Yes, I have a hotspot", no-"No"]).
options(have_battery, [yes-"Yes, it'll last", no-"No, I'll need an outlet"]).
options(group_size, [1-"Just me", 2-"2", 3-"3", 4-"4", 5-"5", 6-"6", 7-"7", 8-"8"]).
options(food_type, [0-"Just a drink", 1-"A snack", 2-"A full meal"]).
options(vegan, [yes-"Yes, I need vegan options", no-"No"]).

day_name(Day, Name) :-
    options(class_day, Days),
    member(Day-Name, Days).


% --- questions (extension 2) ---
% the dcg fills in earlier answers, like "What time does your class on Monday start?"

question_text(Attribute, Text) :-
    phrase(question(Attribute), Words),
    atomic_list_concat(Words, ' ', Text).

question(current_time) --> ['What time is it now?'].
question(class_start_time) --> ['What time does your'], class_on_day, ['start?'].
question(class_end_time) --> starts_at, ['What time does it end?'].
question(class_day) --> ['What day is your class?'].
question(use_transit_okay) --> ['Some cafes are too far to walk to in time. Are you okay taking public transport?'].
question(travel_time_cap) --> ['How long can you spend'], getting_there, ['from the residence hall?'].
question(have_hotspot) --> ['Some cafes have unreliable Wi-Fi. Do you have your own hotspot?'].
question(have_battery) --> class_length, ['Not every cafe has outlets. Will your laptop battery last the whole class?'].
question(group_size) --> ['How many people need seats, including you?'].
question(food_type) --> ['Do you want just a drink, a snack or a full meal?'].
question(vegan) --> ['Do you need vegan options?'].

class_on_day --> { known(class_day, Day), !, day_name(Day, Name) }, [class, on, Name].
class_on_day --> [class].

starts_at --> { known(class_start_time, Start), !, time_text(Start, Time), atom_concat(Time, '.', Said) },
    ['Your class starts at', Said].
starts_at --> [].

getting_there --> { known(use_transit_okay, no), ! }, ['walking there'].
getting_there --> ['getting there'].

class_length --> { known(class_start_time, S), known(class_end_time, E), !, M is E - S },
    ['Your class is', M, 'minutes long.'].
class_length --> [].


% --- typed times like 2pm, 2:30 pm or 14:30, as minutes after midnight ---

parse_time(Reply, Minutes) :-
    text_to_string(Reply, String),
    string_lower(String, Lower),
    string_codes(Lower, Codes0),
    exclude(==(0' ), Codes0, Codes),
    phrase(time(Minutes), Codes).

time(720) --> "noon".
time(Minutes) -->
    hour(H), minutes(M), am_pm(H, H24),
    { M < 60, Minutes is H24 * 60 + M }.

hour(H) --> digit(A), digit(B), !, { H is A * 10 + B }.
hour(H) --> digit(H).

minutes(M) --> ":", digit(A), digit(B), !, { M is A * 10 + B }.
minutes(0) --> [].

% 12am is midnight, 12pm is noon, no am/pm means 24 hour time
am_pm(12, 0) --> "am", !.
am_pm(H, H) --> "am", !, { between(1, 11, H) }.
am_pm(12, 12) --> "pm", !.
am_pm(H, H24) --> "pm", !, { between(1, 11, H), H24 is H + 12 }.
am_pm(H, H) --> { between(0, 23, H) }.

digit(D) --> [C], { code_type(C, digit(D)) }.

time_text(Minutes, midnight) :- Minutes mod 1440 =:= 0, !.
time_text(720, noon) :- !.
time_text(Minutes, Text) :-
    H24 is Minutes // 60,
    M is Minutes mod 60,
    ( H24 < 12 -> Suffix = am, H0 = H24 ; Suffix = pm, H0 is H24 - 12 ),
    ( H0 =:= 0 -> H = 12 ; H = H0 ),
    ( M < 10 -> Pad = '0' ; Pad = '' ),
    format(atom(Text), "~w:~w~w ~w", [H, Pad, M, Suffix]).


% --- results, nearest first ---

recommendations(Lines) :-
    findall(Cafe, user:top_goal(Cafe), Found),
    sort(Found, Cafes),
    findall(Minutes-Line, (member(Cafe, Cafes), describe(Cafe, Minutes, Line)), Pairs),
    keysort(Pairs, Sorted),
    pairs_values(Sorted, Lines).

describe(Cafe, Minutes, Line) :-
    fastest_trip(Cafe, Mode, Minutes),
    cafe:name(Cafe, Name),
    cafe:neighborhood(Cafe, Area),
    cafe:address(Cafe, Address),
    known(class_day, Day),
    once(cafe:opening_hours(Cafe, Day, _, Close)),
    day_name(Day, DayName),
    time_text(Close, CloseText),
    ( Mode == walk -> How = 'on foot' ; How = 'by public transport' ),
    format(atom(Line), "~w (~w, ~w) is ~w minutes ~w, open until ~w on ~w.",
           [Name, Address, Area, Minutes, How, CloseText, DayName]).

% walking, or whichever is faster if okay with transit
fastest_trip(Cafe, Mode, Minutes) :-
    (   known(use_transit_okay, yes)
    ->  findall(M-Md, cafe:travel_time(Cafe, Md, M), Trips),
        keysort(Trips, [Minutes-Mode|_])
    ;   Mode = walk,
        cafe:travel_time(Cafe, walk, Minutes)
    ).
