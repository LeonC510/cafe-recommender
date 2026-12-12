# Adapted from https://github.com/yuce/pyswip/blob/master/examples/knowledgebase.py

from pathlib import Path

from pyswip import Prolog, Functor, Variable, Query, newModule, call

def ask_user(attribute, value):
    """
    Ask the user for a value of an attribute.
    """
    pass

def main():
    prolog = Prolog()  # not strictly required, but helps to silence the linter

    # Load Prolog code, adapted from https://stackoverflow.com/a/45480636/18554239
    prolog.consult(str(Path(__file__).parent / "main.pl"))

    prolog.register_foreign(ask_user)

    q = prolog.query("top_goal(Cafe).")
    for solution in q:
        print(solution["Cafe"])


if __name__ == "__main__":
    main()