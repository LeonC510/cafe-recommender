# Cafe recommender

An expert system for our CS152 assignment that recommends cafes in Buenos Aires to take a live class from, starting from the residence hall. It asks you about your class and what you need, and gives back the cafes that work, nearest first.

The knowledge base and rules are in Prolog. Python (through pyswip) handles talking to the user, either in the terminal or in a window.

## What it asks

It only asks a question when one of the rules actually needs the answer, and it remembers each answer so nothing gets asked twice.

- What day your class is, and when it starts and ends
- How long you're willing to travel
- Whether you'll walk or are okay with public transport
- Whether you need the cafe's Wi-Fi or can use your own hotspot
- Whether you need an outlet
- How many people need seats
- Whether you want a drink, a snack or a full meal
- Whether you need vegan options (only asked if you want food)

A cafe has to be open for the whole class, not just when it starts. Travel times already include a 5 minute buffer.

## How the code is split up

Prolog side:

- `cafe_facts.pl` has the data we collected for 15 cafes: name, neighborhood, address, walking and transit times, Wi-Fi, outlets, group size, food, vegan options and opening hours (minutes after midnight).
- `cafe.pl` has the rules, like checking a cafe is open for your whole class and working out travel time.
- `cafe_askables.pl` lists the things the rules ask the user about.
- `cafe_questions.pl` is how questions actually get asked. It has `ask/2`, which remembers answers with `known/2`, the numbered menu options for each question, a DCG that writes the questions using your earlier answers ("What time does your class on Monday start?"), a DCG that reads typed times like `2pm` or `14:30`, and the code that turns the results into sentences sorted by travel time.
- `main.pl` loads everything.

Python side:

- `expert.py` connects Python to Prolog. It loads `main.pl` and gives Prolog an `ask_user` function to call whenever a rule needs an answer.
- `main.py` is the terminal version, where questions show up as numbered menus.
- `gui.py` is the window version. Prolog runs on a background thread and sends questions through a queue, so the window doesn't freeze while it waits.
- `gui_style.py` has the window's colors, fonts and layout. Claude made this part to make the UI look nice.
- `images/` has the drawings in the window (the moka pot, coffee and croissant), which Steph drew.

So the flow is: the rules in `cafe.pl` call `ask/2` when they need something → `cafe_questions.pl` builds the question and calls `ask_user` → Python shows it to the user and sends the answer back → the rules keep going.

## Extensions

1. Numbered menus: every question with fixed answers is a numbered list, in both the terminal and the window.
2. Natural language: questions are built with a DCG and change with what you already answered, and typed times are parsed with another DCG.
3. A GUI that stays responsive: the window only shows the questions the rules need, with Prolog running in the background.

## Setup

Please first install the following:

### uv
Install with the instructions [here](https://docs.astral.sh/uv/getting-started/installation/).

If you happen to be on Mac (hi Steph!) and already have [Homebrew](https://brew.sh/) installed, just run this command:
```bash
brew install uv
```

### Python
Use `uv` to get the packages:

```bash
uv sync
```

It also automatically creates the venv for you.

### SWI-Prolog
Install with the instructions [here](https://pyswip.readthedocs.io/en/stable/get_started.html#installing-swi-prolog).

With Homebrew, just run:

```bash
brew install swi-prolog
```

### Activate venv
```bash
source .venv/bin/activate
```

## Running it

In the terminal:

```bash
python main.py
```

In a window:

```bash
python main.py --gui
```

## Test cases

`test_cases.pl` runs 4 test cases straight in Prolog. It answers the questions for you, prints every question the system asked and what it recommended, and checks that against the cafes we expected:

```bash
swipl test_cases.pl
```

`test_cases.md` explains each case and why we expect those cafes.

## Status

The main rule, `find_cafe/1`, isn't written yet. Until it is, the program and the tests just say there are no rules to run.
