:- module(cafe_questions, [
    ask/2,
    known/2,
    reset_answers/0,
    question_text/2,
    parse_time/2,
    recommendations/1
    ]).
:- encoding(utf8).

% this file is how the user gets asked stuff and how we remember what they said
%
% the rules just call ask(attribute, value) whenever they need an answer
% the first time something is needed we ask the user through ask_user/4
% which is a python function that main.py or gui.py plugs in:
%
%   ask_user(+Attribute, +QuestionText, +OptionLabels, -Reply)
%
% if OptionLabels has stuff in it its a menu and Reply is the number they picked (starting at 1)
% if OptionLabels is [] they type something and Reply is whatever they typed
% answers get saved in known/2 so we never ask the same thing twice
% and if no rule ever needs a question it just never gets asked, which is the whole point

% known(attribute, answer) is our memory of what the user said
:- dynamic known/2.

% wipe everything so a new run starts fresh

reset_answers :-
    retractall(known(_, _)).

% already asked? just reuse the answer
ask(Attribute, Value) :-
    known(Attribute, Answer),
    !,
    Value = Answer.
% otherwise ask now and remember it
% note we save the answer before comparing, so ask(transit_check, yes) still
% remembers a no and wont ask again
ask(Attribute, Value) :-
    get_answer(Attribute, "", Answer),
    assertz(known(Attribute, Answer)),
    Value = Answer.

% builds the question, sends it to python, and keeps asking until the answer makes sense
% Problem is an extra bit stuck in front of the question when we have to re-ask
% like "sorry i didnt understand that"
get_answer(Attribute, Problem, Answer) :-
    question_text(Attribute, Question0),
    (   Problem == ""
    ->  Question = Question0
    ;   atomic_list_concat([Problem, ' ', Question0], Question)
    ),
    answer_kind(Attribute, Kind),
    kind_labels(Kind, Labels),
    user:ask_user(Attribute, Question, Labels, Reply),
    % the gui sends '$restart' when someone hits start over mid run
    % throwing bails out of the whole query and python catches it
    (   Reply == '$restart'
    ->  throw(restart)
    ;   true
    ),
    % three cases: couldnt read it at all, read it but it doesnt make sense
    % (like ending before it starts), or its fine
    (   \+ interpret(Kind, Reply, _)
    ->  get_answer(Attribute, "Sorry, I didn't understand that.", Answer)
    ;   interpret(Kind, Reply, Answer0),
        \+ acceptable(Attribute, Answer0)
    ->  problem_text(Attribute, NewProblem),
        get_answer(Attribute, NewProblem, Answer)
    ;   interpret(Kind, Reply, Answer)
    ).

% pulls just the labels out of a menu, times have no menu so its []
kind_labels(menu(Options), Labels) :-
    findall(Label, member(_-Label, Options), Labels).
kind_labels(time, []).

% turns what the user sent back into the actual value the rules use
% for menus thats picking the nth option, for times its the time parser below
interpret(menu(Options), Reply, Value) :-
    integer(Reply),
    nth1(Reply, Options, Value-_).
interpret(time, Reply, Minutes) :-
    parse_time(Reply, Minutes).

% extra sanity checks, right now just that class ends after it starts
acceptable(class_end, End) :-
    !,
    known(class_start, Start),
    End > Start.
acceptable(_, _).

problem_text(class_end, "That's not after your class starts.").


% ---------------------------------------------------------------------------
% the askables and their menus (extension 1, numbered menus)
% ---------------------------------------------------------------------------
%
% each askable is either a menu of value-label pairs or a time the user types
% the value is what the rules see, the label is what the user sees
% the front end numbers the labels so people can just type 1 2 3 etc
% if you add a new askable it needs a line here and a question below

answer_kind(class_day, menu([
    mon-"Monday", tue-"Tuesday", wed-"Wednesday", thu-"Thursday",
    fri-"Friday", sat-"Saturday", sun-"Sunday"])).
answer_kind(class_start, time).
answer_kind(class_end, time).
% 9999 is basically no limit
answer_kind(max_travel, menu([
    10-"Up to 10 minutes", 15-"Up to 15 minutes", 20-"Up to 20 minutes",
    30-"Up to 30 minutes", 45-"Up to 45 minutes", 60-"Up to an hour",
    9999-"Any amount of time"])).
% kept tianxiaos name and yes/no so ask(transit_check, yes) in cafe_askables still works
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
% question text (extension 2, natural language with a dcg)
% ---------------------------------------------------------------------------
%
% every question is a dcg that spits out a list of words
% words_text then glues them into a proper sentence
% the fun part is questions can look at what we already know and change
% so instead of "class_end = ?" you get
% "Your Monday class starts at 2:00 pm. What time does it end?"

question_text(Attribute, Text) :-
    phrase(question(Attribute), Words),
    words_text(Words, Text).

question(class_day) -->
    [what, day, is, your, class, '?'].
question(class_start) -->
    [what, time, does, your], class_on_day, [start, '?'].
% if we know the start time we mention it, otherwise plain version below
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
% tells them how long their class is so they can think about battery
question(outlet_needed) -->
    class_length_intro,
    [will, you, need, an, outlet, ',', or, will, your, laptop, battery,
     last, '?'].
question(group_size) -->
    [how, many, people, need, seats, ',', including, you, '?'].
question(food_wanted) -->
    [are, you, just, getting, a, drink, ',', or, do, you, want, a, snack,
     or, a, full, meal, '?'].
% only ever asked if theyre eating, so we can say what theyre getting
question(vegan_needed) -->
    { known(food_wanted, Food) },
    !,
    [since, you, want], food_phrase(Food), [',', do, you, need, vegan,
     options, '?'].
question(vegan_needed) -->
    [do, you, need, vegan, food, options, '?'].

% little helper bits that fill in pieces of a question from earlier answers
% each one has a fallback for when we dont know yet

% "class on Monday" or just "class"
class_on_day -->
    { known(class_day, Day), !, day_name(Day, Name) },
    [class, on, Name].
class_on_day -->
    [class].

% "Monday" as in "your Monday class", or nothing
day_adjective -->
    { known(class_day, Day), !, day_name(Day, Name) },
    [Name].
day_adjective -->
    [].

% says "walking there" if they already said theyre only walking
getting_there -->
    { known(transit_check, no) },
    !,
    [walking, there].
getting_there -->
    [getting, there].

% "Your class is 1 hour and 30 minutes long." if we know both times
class_length_intro -->
    { known(class_start, Start), known(class_end, End), !,
      Length is End - Start },
    [your, class, is], duration(Length), [long, '.'].
class_length_intro -->
    [].

% turns minutes into words like "45 minutes" or "2 hours" or "1 hour and 30 minutes"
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

% a time as a single word like '2:00 pm'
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

% glues a word list into a sentence
% capitalizes the start of each sentence and doesnt put spaces before , . ? )
% or right after (
words_text(Words, Text) :-
    words_parts(Words, start, Parts0),
    atomic_list_concat(Parts0, Text1),
    normalize_space(atom(Text0), Text1),
    atom_string(Text0, Text).

% State is start (new sentence), open (just after a "("), or mid (anything else)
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

% uppercases just the first letter
capitalize(Atom, Capitalized) :-
    sub_atom(Atom, 0, 1, _, First),
    sub_atom(Atom, 1, _, 0, Rest),
    upcase_atom(First, Upper),
    atom_concat(Upper, Rest, Capitalized).


% ---------------------------------------------------------------------------
% reading times people type, like "2pm" "2:30 pm" "14:30" "noon"
% ---------------------------------------------------------------------------
%
% another dcg but this one goes the other way, it reads text instead of writing it
% everything ends up as minutes after midnight since thats what the facts use
% so 2pm is 840

% lowercases it and strips spaces first so "2 PM" and "2pm" are the same
parse_time(Text, Minutes) :-
    text_to_string(Text, String0),
    string_lower(String0, String1),
    split_string(String1, "", " \t", [String]),
    string_codes(String, Codes0),
    exclude(==(0' ), Codes0, Codes),
    phrase(time_of_day(Minutes), Codes),
    Minutes >= 0,
    Minutes =< 1440.

% the actual grammar: an hour, maybe some minutes, maybe am/pm
time_of_day(720) --> "noon".
time_of_day(720) --> "midday".
time_of_day(Minutes) -->
    hour(Hour), optional_minutes(Mins), meridiem(Hour, Hour24),
    { Mins < 60, Minutes is Hour24 * 60 + Mins }.

% ":30" or ".30" or "h30", or nothing which means on the hour
optional_minutes(Mins) --> ( ":" ; "." ; "h" ), digits2(Mins), !.
optional_minutes(0) --> [].

% handles am/pm and turns it into 24 hour time
% 12am is 0 and 12pm is 12 which is annoying but thats how clocks work
% with no am/pm we treat it as 24 hour time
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

% one or two digits
hour(Hour) --> digit(D1), digit(D2), !, { Hour is D1 * 10 + D2 }.
hour(Hour) --> digit(Hour).

digits2(N) --> digit(D1), digit(D2), { N is D1 * 10 + D2 }.

digit(D) --> [C], { code_type(C, digit(D)) }.

% the reverse, minutes back into something readable like '2:30 pm'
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
% results as sentences, sorted by travel time
% ---------------------------------------------------------------------------
%
% recommendations runs find_cafe/1 (tianxiaos main rule) and gets every match
% the asking all happens inside find_cafe as the rules need answers
% then we drop duplicates, write a sentence for each cafe and put the closest first

recommendations(Lines) :-
    findall(Cafe, user:find_cafe(Cafe), Found),
    sort(Found, Cafes),
    findall(Minutes-Line,
            ( member(Cafe, Cafes), describe_cafe(Cafe, Minutes, Line) ),
            Keyed),
    keysort(Keyed, Sorted),
    pairs_values(Sorted, Lines).

% one sentence for one cafe, Minutes comes back too so we can sort by it
describe_cafe(Cafe, Minutes, Line) :-
    best_trip(Cafe, Mode, Minutes),
    cafe:name(Cafe, Name),
    cafe:neighborhood(Cafe, Neighborhood),
    cafe:address(Cafe, Address),
    phrase(cafe_sentence(Cafe, Name, Neighborhood, Address, Mode, Minutes), Words),
    words_text(Words, Line).

% "Casa Telma (Av. Carlos Calvo 498, San Telmo) is 14 minutes by public transport
% from the residence hall, and is open until 8:00 pm on Monday."
cafe_sentence(Cafe, Name, Neighborhood, Address, Mode, Minutes) -->
    [Name, '(', Address, ',', Neighborhood, ')', is, Minutes, minutes],
    mode_phrase(Mode), [from, the, residence, hall],
    closing_phrase(Cafe), ['.'].

mode_phrase(walk) --> [on, foot].
mode_phrase(transit) --> [by, public, transport].

% the "open until" bit, only if we know what day their class is
closing_phrase(Cafe) -->
    { known(class_day, Day),
      cafe:opening_hours(Cafe, Day, _, Close),
      day_name(Day, DayName),
      format_time_of_day(Close, CloseText) },
    !,
    [',', and, is, open, until, CloseText, on, DayName].
closing_phrase(_) --> [].

% the quickest way there they said theyre ok with
% if transit is fine we pick whichever is faster, otherwise its walking
best_trip(Cafe, Mode, Minutes) :-
    (   known(transit_check, yes)
    ->  findall(M-Md, cafe:travel_time(Cafe, Md, M), Trips),
        keysort(Trips, [Minutes-Mode|_])
    ;   Mode = walk,
        cafe:travel_time(Cafe, walk, Minutes)
    ).
