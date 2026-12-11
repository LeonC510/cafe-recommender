# Adapted from https://github.com/yuce/pyswip/blob/master/examples/knowledgebase.py

from pathlib import Path

from pyswip import Prolog, Functor, Variable, Query, newModule, call


def main():
    prolog = Prolog()  # not strictly required, but helps to silence the linter

    # Load Prolog code, adapted from https://stackoverflow.com/a/45480636/18554239
    prolog.consult(str(Path(__file__).parent / "main.pl"))

    q = prolog.query("is_open(X, 'mon', 420)")
    for solution in q:
        print(solution["X"])


if __name__ == "__main__":
    main()