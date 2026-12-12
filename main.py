# btw adapted from https://github.com/yuce/pyswip/blob/master/examples/knowledgebase.py

import sys

from pyswip import Prolog, Functor, Variable, Query, newModule, call

from expert import ExpertSystem

# terminal version, run with --gui for the window


def ask_in_terminal(attribute, question, labels):
    print()
    print(question)
    if not labels:
        return input("> ").strip()

    # numbered menu (for ext 1)
    for number, label in enumerate(labels, start=1):
        print(f"  {number}. {label}")
    while True:
        reply = input("> ").strip()
        if reply.isdigit() and 1 <= int(reply) <= len(labels):
            return int(reply)
        print(f"Pick a number from 1 to {len(labels)}.")


def main():
    if "--gui" in sys.argv:
        import gui
        gui.run()
        return

    expert = ExpertSystem(ask_in_terminal)
    expert.load()
    print("Let's find you a cafe to take class from.")
    try:
        results = expert.recommend()
    except RuntimeError as error:
        print(error)
        return
    print()
    if results is None:  # they quit with ctrl+d
        return
    if not results:
        print("Sorry, no cafes match. Try a longer travel time or a different class time.")
        return
    print("These cafes work, nearest first:")
    for number, line in enumerate(results, start=1):
        print(f"  {number}. {line}")


if __name__ == "__main__":
    main()
