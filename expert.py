"""Connects the Prolog expert system to a front end.

The front end (main.py for text, gui.py for a window) gives ExpertSystem a
function that asks the user one question:

    ask(attribute, question, labels) -> int | str

`labels` is a list of menu options. If it is not empty, return the number of
the chosen option (starting at 1). If it is empty, return the text the user
typed (Prolog checks it and asks again if it doesn't make sense). Return
RESTART to abandon the current run.
"""

from pathlib import Path

from pyswip import Atom, Prolog
from pyswip.prolog import PrologError

HERE = Path(__file__).parent
RESTART = "$restart"


class MissingRulesError(Exception):
    """The main rule, find_cafe/1, has not been written yet."""


def _text(value):
    """Turn a value pyswip hands over (atom, string or bytes) into a str."""
    if isinstance(value, bytes):
        return value.decode("utf-8")
    if isinstance(value, Atom):
        return value.value
    return str(value)


class ExpertSystem:
    def __init__(self, ask, extra_files=()):
        self._ask = ask
        self._extra_files = [Path(f) for f in extra_files]
        self._prolog = None

    def load(self):
        """Load the Prolog code. Call this from the thread that will run queries."""
        # A thread other than the main one needs its own Prolog engine before
        # it can register a foreign predicate.
        Prolog._init_prolog_thread()
        self._prolog = Prolog()
        self._prolog.consult(str(HERE / "main.pl"))
        for extra in self._extra_files:
            self._prolog.consult(str(extra.resolve()))
        Prolog.register_foreign(self._ask_user, "ask_user", 4, module="user")

    def _ask_user(self, attribute, question, labels, reply):
        try:
            answer = self._ask(
                _text(attribute), _text(question), [_text(label) for label in labels]
            )
        except Exception:
            answer = RESTART
        if isinstance(answer, int):
            return reply.unify(answer)
        return reply.unify(Atom(str(answer)))

    def recommend(self):
        """Ask the questions the rules need and return the results, nearest first.

        Returns a list of sentences, or None if the run was restarted.
        """
        try:
            solutions = list(
                self._prolog.query("reset_answers, recommendations(Lines)", maxresult=1)
            )
        except PrologError as error:
            if "restart" in str(error):
                return None
            if "find_cafe" in str(error):
                raise MissingRulesError(
                    "find_cafe/1 isn't defined yet, so there are no rules to run."
                ) from error
            raise
        if not solutions:
            return []
        return [_text(line) for line in solutions[0]["Lines"]]
