# this connects prolog to main.py and gui.py

from pathlib import Path

from pyswip import Atom, Prolog
from pyswip.prolog import PrologError

HERE = Path(__file__).parent
RESTART = "$restart"  # this is sent to prolog when someone starts over


def to_str(value):
    if isinstance(value, bytes):
        return value.decode("utf-8")
    if isinstance(value, Atom):
        return value.value
    return str(value)


class ExpertSystem:
    def __init__(self, ask):
        # ask(attribute, question, labels) returns the option number or the typed text
        self.ask = ask

    def load(self):
        # pyswip crashes on a background thread without this
        Prolog._init_prolog_thread()
        self.prolog = Prolog()
        self.prolog.consult(str(HERE / "main.pl"))
        Prolog.register_foreign(self.ask_user, "ask_user", 4, module="user")

    # prolog calls this whenever a rule needs an answer, won't ask user redundant questions based on the rules
    def ask_user(self, attribute, question, labels, reply):
        try:
            answer = self.ask(to_str(attribute), to_str(question), [to_str(l) for l in labels])
        except (EOFError, KeyboardInterrupt):
            answer = RESTART
        if isinstance(answer, int):
            return reply.unify(answer)
        return reply.unify(Atom(answer))

    # returns the cafes nearest first, or none if they started over
    def recommend(self):
        try:
            result = list(self.prolog.query("reset_answers, recommendations(Lines)", maxresult=1))
        except PrologError as error:
            if "restart" in str(error):
                return None
            if "find_cafe" in str(error):
                raise RuntimeError("find_cafe/1 isn't written yet, so there are no rules to run.")
            raise
        return [to_str(line) for line in result[0]["Lines"]]
