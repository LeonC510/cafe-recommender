"""the middle bit between prolog and whatever front end were using

both front ends (main.py in the terminal, gui.py for the window) use this
they just hand ExpertSystem a function that asks the user one question:

    ask(attribute, question, labels) -> int | str

if labels isnt empty its a menu, so return the number they picked (starting at 1)
if labels is empty they typed something, so just return the text
prolog checks it and re-asks if it doesnt make sense, so no need to validate here
return RESTART to give up on the current run (the gui does this for start over)
"""

from pathlib import Path

from pyswip import Atom, Prolog
from pyswip.prolog import PrologError

# the repo folder, so main.pl loads no matter where you run from
HERE = Path(__file__).parent
# special reply that tells prolog to stop, cafe_questions.pl checks for it
RESTART = "$restart"


class MissingRulesError(Exception):
    """find_cafe/1 doesnt exist yet so theres nothing to run"""


def _text(value):
    """pyswip gives back atoms, strings or bytes depending on the mood, this makes them all str"""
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
        """loads the prolog files, call it from whatever thread is gonna run the queries"""
        # if were not on the main thread prolog needs its own engine for this thread
        # without this pyswip just segfaults when registering ask_user (found that out the hard way)
        Prolog._init_prolog_thread()
        self._prolog = Prolog()
        self._prolog.consult(str(HERE / "main.pl"))
        # extra files from --rules, handy for testing rules that arent in main.pl yet
        for extra in self._extra_files:
            self._prolog.consult(str(extra.resolve()))
        # this is what makes ask_user/4 exist on the prolog side
        Prolog.register_foreign(self._ask_user, "ask_user", 4, module="user")

    # prolog calls this whenever cafe_questions.pl needs to ask something
    # we pass it to the front ends ask function and send the answer back to prolog
    def _ask_user(self, attribute, question, labels, reply):
        try:
            answer = self._ask(
                _text(attribute), _text(question), [_text(label) for label in labels]
            )
        except Exception:
            # if the front end blows up just bail on the run instead of crashing prolog
            answer = RESTART
        # menu picks go back as numbers, typed stuff goes back as an atom
        if isinstance(answer, int):
            return reply.unify(answer)
        return reply.unify(Atom(str(answer)))

    def recommend(self):
        """runs the whole thing: asks whatever the rules need and returns the results

        gives back a list of sentences (closest cafe first), or None if someone hit start over
        """
        try:
            solutions = list(
                self._prolog.query("reset_answers, recommendations(Lines)", maxresult=1)
            )
        except PrologError as error:
            # thrown by cafe_questions.pl when it gets RESTART
            if "restart" in str(error):
                return None
            # nicer message than a giant prolog error while find_cafe isnt written yet
            if "find_cafe" in str(error):
                raise MissingRulesError(
                    "find_cafe/1 isn't defined yet, so there are no rules to run."
                ) from error
            raise
        if not solutions:
            return []
        return [_text(line) for line in solutions[0]["Lines"]]
