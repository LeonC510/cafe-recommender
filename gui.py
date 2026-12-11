"""the window version of the cafe finder (extension 3)

how it works:
prolog runs on its own background thread (PrologWorker) so the window never freezes
whenever a rule needs an answer the worker drops the question in a queue and waits
the window picks it up, shows just that one question, and sends the answer back
so you only ever see questions the rules actually need
like if you only want a drink you never get asked about vegan stuff
the window checks the queue every 50ms which is fast enough that it feels instant

we cant just run prolog on the main thread because tkinter needs the main thread
to keep the window alive, and a checkbox form wouldnt work bc the questions depend
on earlier answers
"""

import queue
import threading
import tkinter as tk
from tkinter import ttk

from expert import RESTART, ExpertSystem, MissingRulesError

# how often the window checks for messages from prolog
POLL_MS = 50

# colors, going for a coffee shop vibe
BACKGROUND = "#faf7f2"
CARD = "#ffffff"
INK = "#2b2118"
MUTED = "#7a6a5a"
ACCENT = "#8a5a2b"


class PrologWorker(threading.Thread):
    """runs prolog in the background and passes stuff to the window through queues

    to_window: questions, results and errors going to the window
    answers: what the user picked, coming back from the window
    start_requests: the window drops a run number in here to start a new run
    """

    def __init__(self, extra_files, to_window):
        super().__init__(daemon=True)
        self._extra_files = extra_files
        self._to_window = to_window
        self.answers = queue.Queue()
        self.start_requests = queue.Queue()
        # every run gets a number so the window can tell old messages from new ones
        self.run_id = 0

    # prolog calls this (through expert.py) whenever it needs an answer
    # it blocks until the window sends something back, which is fine since
    # were on the background thread not the window one
    def ask(self, attribute, question, labels):
        self._to_window.put(("question", self.run_id, attribute, question, labels))
        return self.answers.get()

    def run(self):
        # load prolog on this thread, it has to be the same thread that runs the queries
        expert = ExpertSystem(self.ask, self._extra_files)
        try:
            expert.load()
        except Exception as error:
            self._to_window.put(("error", None, f"Couldn't load the Prolog code: {error}"))
            return
        # wait for the window to say go, run everything, send results, repeat
        while True:
            self.run_id = self.start_requests.get()
            try:
                results = expert.recommend()
            except MissingRulesError as error:
                self._to_window.put(("error", self.run_id, str(error)))
                continue
            except Exception as error:
                self._to_window.put(("error", self.run_id, f"Something went wrong: {error}"))
                continue
            # None means someone hit start over so theres nothing to show
            if results is not None:
                self._to_window.put(("results", self.run_id, results))


class CafeFinderWindow:
    """the actual window, everything here runs on the main thread"""

    def __init__(self, root, extra_files=()):
        self.root = root
        self.from_worker = queue.Queue()
        self.worker = PrologWorker(list(extra_files), self.from_worker)
        # true while a question is on screen and prolog is waiting on us
        self.waiting_for_answer = False
        # which run were on, goes up every time you hit start over
        self.run_id = 0
        # the question on screen right now as (attribute, question, labels), None if theres none
        self.current = None
        # list of (attribute, answer) for the your answers panel on the right
        self.history = []

        self._build()
        self.worker.start()
        self.start_over()
        self.root.after(POLL_MS, self._poll)

    # ----- layout ---------------------------------------------------------
    # header on top, question card on the left, your answers on the right,
    # status and start over at the bottom

    def _build(self):
        root = self.root
        root.title("Cafe finder")
        root.geometry("820x560")
        root.minsize(680, 480)
        root.configure(bg=BACKGROUND)

        # clam is the ttk theme that actually lets you change button colors on mac
        style = ttk.Style(root)
        style.theme_use("clam")
        style.configure("Option.TButton", font=("Helvetica", 14), padding=(14, 8), anchor="w",
                        background=CARD, foreground=INK, bordercolor="#e3d9cc")
        style.map("Option.TButton", background=[("active", "#f3e9dc")])
        style.configure("Accent.TButton", font=("Helvetica", 13, "bold"), padding=(14, 6),
                        background=ACCENT, foreground="white", bordercolor=ACCENT)
        style.map("Accent.TButton", background=[("active", "#6f4621")])
        style.configure("Plain.TButton", font=("Helvetica", 12), padding=(10, 4))

        header = tk.Frame(root, bg=BACKGROUND)
        header.pack(fill="x", padx=28, pady=(22, 8))
        tk.Label(header, text="Find a cafe for class", font=("Helvetica", 22, "bold"),
                 bg=BACKGROUND, fg=INK).pack(anchor="w")
        tk.Label(header, text="Buenos Aires · starting from the residence hall",
                 font=("Helvetica", 12), bg=BACKGROUND, fg=MUTED).pack(anchor="w")

        # footer gets packed before the body on purpose
        # otherwise a long list of results pushes the start over button off screen
        footer = tk.Frame(root, bg=BACKGROUND)
        footer.pack(side="bottom", fill="x", padx=28, pady=(0, 18))
        self.status = tk.Label(footer, text="", font=("Helvetica", 12), bg=BACKGROUND, fg=MUTED)
        self.status.pack(side="left")
        ttk.Button(footer, text="Start over", style="Plain.TButton",
                   command=self.start_over).pack(side="right")

        body = tk.Frame(root, bg=BACKGROUND)
        body.pack(fill="both", expand=True, padx=28, pady=8)

        # the white card where questions and results go
        self.card = tk.Frame(body, bg=CARD, highlightthickness=1, highlightbackground="#e3d9cc")
        self.card.pack(side="left", fill="both", expand=True)
        self.question_label = tk.Label(self.card, text="", font=("Helvetica", 17), bg=CARD,
                                       fg=INK, justify="left", anchor="w", wraplength=460)
        self.question_label.pack(fill="x", padx=22, pady=(22, 14))
        self.answer_area = tk.Frame(self.card, bg=CARD)
        self.answer_area.pack(fill="both", expand=True, padx=22, pady=(0, 18))

        # your answers panel, fixed width so it doesnt jump around
        side = tk.Frame(body, bg=BACKGROUND, width=230)
        side.pack(side="right", fill="y", padx=(18, 0))
        side.pack_propagate(False)
        tk.Label(side, text="Your answers", font=("Helvetica", 13, "bold"), bg=BACKGROUND,
                 fg=INK).pack(anchor="w")
        self.history_area = tk.Frame(side, bg=BACKGROUND)
        self.history_area.pack(fill="both", expand=True, pady=(6, 0))

        # number keys pick menu options
        root.bind("<Key>", self._on_key)

    def _clear_answer_area(self):
        for child in self.answer_area.winfo_children():
            child.destroy()

    # redraws the your answers list on the right
    def _show_history(self):
        for child in self.history_area.winfo_children():
            child.destroy()
        for _, answer in self.history:
            tk.Label(self.history_area, text="• " + answer, font=("Helvetica", 12),
                     bg=BACKGROUND, fg=INK, justify="left", anchor="w",
                     wraplength=220).pack(anchor="w", pady=1)

    # ----- talking to the prolog thread -----------------------------------

    # grabs everything waiting in the queue then schedules itself again
    # this is what keeps the window responsive, it never sits there blocking
    def _poll(self):
        try:
            while True:
                self._handle(self.from_worker.get_nowait())
        except queue.Empty:
            pass
        self.root.after(POLL_MS, self._poll)

    def _handle(self, message):
        kind, run_id = message[0], message[1]
        if run_id is not None and run_id != self.run_id:
            # this is from a run they ditched with start over
            # if prolog is stuck waiting on an old question we tell it to bail
            if kind == "question":
                self.worker.answers.put(RESTART)
            return
        if kind == "question":
            _, _, attribute, question, labels = message
            self._show_question(attribute, question, labels)
        elif kind == "results":
            self._show_results(message[2])
        elif kind == "error":
            self._show_message(message[2])

    # sends an answer back to prolog
    # reply is what prolog gets (a number or typed text), shown_answer goes in the side panel
    def _answer(self, reply, shown_answer):
        if not self.waiting_for_answer:
            return
        self.waiting_for_answer = False
        attribute = self.current[0]
        # if prolog re-asks something (like a time it couldnt read)
        # swap out the old answer instead of listing it twice
        self.history = [(a, text) for a, text in self.history if a != attribute]
        self.history.append((attribute, shown_answer))
        self._show_history()
        self.status.config(text="Thinking…")
        self.worker.answers.put(reply)

    # clears everything and kicks off a new run
    # also used once at the very start to get the first question
    def start_over(self):
        self.history = []
        self._show_history()
        self._show_message("Loading…")
        if self.waiting_for_answer:
            # prolog is waiting on the old question, cancel that run
            self.waiting_for_answer = False
            self.worker.answers.put(RESTART)
        self.current = None
        self.run_id += 1
        self.worker.start_requests.put(self.run_id)

    # ----- screens --------------------------------------------------------

    # puts a question on screen
    # menus get a numbered button per option (extension 1)
    # times get a text box, prolog figures out what they typed
    def _show_question(self, attribute, question, labels):
        self.current = (attribute, question, labels)
        self.waiting_for_answer = True
        self.status.config(text="")
        self.question_label.config(text=question)
        self._clear_answer_area()

        if labels:
            for number, label in enumerate(labels, start=1):
                # n=number makes each button remember its own number
                ttk.Button(
                    self.answer_area, text=f"{number}   {label}", style="Option.TButton",
                    command=lambda n=number, text=label: self._answer(n, text),
                ).pack(fill="x", pady=3)
            if len(labels) <= 9:
                self.status.config(text=f"Tip: press 1–{len(labels)} on your keyboard")
        else:
            entry = ttk.Entry(self.answer_area, font=("Helvetica", 16), width=14)
            entry.pack(anchor="w", pady=(4, 6))
            entry.focus_set()
            tk.Label(self.answer_area, text="For example: 2pm, 2:30 pm or 14:30",
                     font=("Helvetica", 12), bg=CARD, fg=MUTED).pack(anchor="w")

            # enter key or the next button both submit
            def submit(_event=None):
                text = entry.get().strip()
                if text:
                    self._answer(text, text)

            entry.bind("<Return>", submit)
            ttk.Button(self.answer_area, text="Next", style="Accent.TButton",
                       command=submit).pack(anchor="w", pady=(12, 0))

    # the final list, already sorted closest first by prolog
    def _show_results(self, results):
        self.current = None
        self.status.config(text="")
        self._clear_answer_area()
        if not results:
            self.question_label.config(
                text="Sorry, no cafes match all of that. Try a longer travel time "
                     "or a different class time.")
            return
        count = "1 cafe works" if len(results) == 1 else f"{len(results)} cafes work"
        self.question_label.config(text=f"{count} for your class, nearest first:")
        # read only text box so a long list scrolls instead of getting cut off
        # width=1 height=1 stops it from asking for a ton of space and squishing the side panel
        scrollbar = ttk.Scrollbar(self.answer_area, orient="vertical")
        text = tk.Text(self.answer_area, wrap="word", font=("Helvetica", 13), bg=CARD, fg=INK,
                       relief="flat", highlightthickness=0, spacing3=10, width=1, height=1,
                       yscrollcommand=scrollbar.set)
        scrollbar.config(command=text.yview)
        scrollbar.pack(side="right", fill="y")
        text.pack(side="left", fill="both", expand=True)
        for number, line in enumerate(results, start=1):
            text.insert("end", f"{number}.  {line}\n")
        text.config(state="disabled")

    # for loading and error messages
    def _show_message(self, text):
        self.question_label.config(text=text)
        self._clear_answer_area()

    # pressing 2 is the same as clicking option 2
    def _on_key(self, event):
        if not self.waiting_for_answer or not self.current[2]:
            return
        if event.char.isdigit():
            number = int(event.char)
            labels = self.current[2]
            if 1 <= number <= len(labels):
                self._answer(number, labels[number - 1])


# main.py --gui calls this
def run(extra_files=()):
    root = tk.Tk()
    CafeFinderWindow(root, extra_files)
    root.mainloop()


if __name__ == "__main__":
    run()
