# Adapted from https://github.com/yuce/pyswip/blob/master/examples/knowledgebase.py

import argparse
from pathlib import Path

from pyswip import Prolog, Functor, Variable, Query, newModule, call

from expert import ExpertSystem, MissingRulesError

# terminal version, run with --gui for the window


def ask_in_terminal(attribute, question, labels):
    """asks one question in the terminal, as a numbered menu if there are options (extension 1)"""
    print()
    print(question)
    if not labels:
        return input("> ").strip()

    for number, label in enumerate(labels, start=1):
        print(f"  {number}. {label}")
    while True:
        reply = input(f"Enter a number from 1 to {len(labels)}: ").strip()
        if reply.isdigit() and 1 <= int(reply) <= len(labels):
            return int(reply)
        # typing the start of an option works too, like "mon"
        matches = [
            number
            for number, label in enumerate(labels, start=1)
            if reply and label.lower().startswith(reply.lower())
        ]
        if len(matches) == 1:
            return matches[0]
        print("Please pick one of the numbers above.")


def run_in_terminal(extra_files):
    expert = ExpertSystem(ask_in_terminal, extra_files)
    expert.load()
    print("Let's find you a cafe to take class from.")
    results = expert.recommend()
    print()
    # None means they quit mid run
    if results is None:
        return
    if not results:
        print("Sorry, no cafes match all of that. Try a longer travel time or a different class time.")
        return
    print("These cafes work for your class, nearest first:")
    for number, line in enumerate(results, start=1):
        print(f"  {number}. {line}")


def main():
    parser = argparse.ArgumentParser(description="Find a Buenos Aires cafe to take class from.")
    parser.add_argument("--gui", action="store_true", help="open the window instead of using the terminal")
    # extra prolog file to load, handy for testing rules
    parser.add_argument(
        "--rules",
        type=Path,
        action="append",
        default=[],
        help="extra Prolog file to load, e.g. rules being tested",
    )
    args = parser.parse_args()

    try:
        if args.gui:
            import gui

            gui.run(args.rules)
        else:
            run_in_terminal(args.rules)
    except MissingRulesError as error:
        print(error)
    except (KeyboardInterrupt, EOFError):
        print()


if __name__ == "__main__":
    main()
