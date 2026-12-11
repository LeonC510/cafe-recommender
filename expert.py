"""connects prolog to a front end (main.py or gui.py)
the front end gives ExpertSystem an ask(attribute, question, labels) function
that returns the option number for menus or the typed text otherwise
"""

from pathlib import Path

from pyswip import Atom, Prolog
from pyswip.prolog import PrologError

HERE = Path(__file__).parent
# tells prolog to stop the current run
RESTART = "$restart"


class MissingRulesError(Exception):
    """find_cafe/1 doesnt exist yet so theres nothing to run"""


def _text(value):
    """turns whatever pyswip gives back into a str"""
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
        """loads the prolog files on the current thread"""
        # needed when this isnt the main thread, otherwise pyswip segfaults
        Prolog._init_prolog_thread()
        self._prolog = Prolog()
        self._prolog.consult(str(HERE / "main.pl"))
        for extra in self._extra_files:
            self._prolog.consult(str(extra.resolve()))
        Prolog.register_foreign(self._ask_user, "ask_user", 4, module="user")

    # prolog calls this to ask the user something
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
        """asks what the rules need and returns results closest first, or None after start over"""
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
