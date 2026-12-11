"""Window front end for the cafe expert system.

Prolog runs on a background thread (PrologWorker). Whenever a rule needs an
answer, the worker sends the question to the window through a queue and waits
for the reply. The window shows only that question, so the user never sees a
question the rules don't need (for example, vegan options when they only
want a drink). The window checks the queue every few milliseconds, so it
stays responsive while Prolog is working.
"""

import queue
import threading
import tkinter as tk
from tkinter import ttk

from expert import RESTART, ExpertSystem, MissingRulesError

POLL_MS = 50
BACKGROUND = "#faf7f2"
CARD = "#ffffff"
INK = "#2b2118"
MUTED = "#7a6a5a"
ACCENT = "#8a5a2b"


class PrologWorker(threading.Thread):
    """Runs the expert system and passes questions and results to the window."""

    def __init__(self, extra_files, to_window):
        super().__init__(daemon=True)
        self._extra_files = extra_files
        self._to_window = to_window
        self.answers = queue.Queue()
        self.start_requests = queue.Queue()
        self.run_id = 0

    def ask(self, attribute, question, labels):
        self._to_window.put(("question", self.run_id, attribute, question, labels))
        return self.answers.get()

    def run(self):
        expert = ExpertSystem(self.ask, self._extra_files)
        try:
            expert.load()
        except Exception as error:
            self._to_window.put(("error", None, f"Couldn't load the Prolog code: {error}"))
            return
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
            if results is not None:
                self._to_window.put(("results", self.run_id, results))


class CafeFinderWindow:
    def __init__(self, root, extra_files=()):
        self.root = root
        self.from_worker = queue.Queue()
        self.worker = PrologWorker(list(extra_files), self.from_worker)
        self.waiting_for_answer = False
        self.run_id = 0
        self.current = None
        self.history = []

        self._build()
        self.worker.start()
        self.start_over()
        self.root.after(POLL_MS, self._poll)

    # ----- layout ---------------------------------------------------------

    def _build(self):
        root = self.root
        root.title("Cafe finder")
        root.geometry("820x560")
        root.minsize(680, 480)
        root.configure(bg=BACKGROUND)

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

        # The footer is packed before the body so it always keeps its place
        # at the bottom, however much the body holds.
        footer = tk.Frame(root, bg=BACKGROUND)
        footer.pack(side="bottom", fill="x", padx=28, pady=(0, 18))
        self.status = tk.Label(footer, text="", font=("Helvetica", 12), bg=BACKGROUND, fg=MUTED)
        self.status.pack(side="left")
        ttk.Button(footer, text="Start over", style="Plain.TButton",
                   command=self.start_over).pack(side="right")

        body = tk.Frame(root, bg=BACKGROUND)
        body.pack(fill="both", expand=True, padx=28, pady=8)

        self.card = tk.Frame(body, bg=CARD, highlightthickness=1, highlightbackground="#e3d9cc")
        self.card.pack(side="left", fill="both", expand=True)
        self.question_label = tk.Label(self.card, text="", font=("Helvetica", 17), bg=CARD,
                                       fg=INK, justify="left", anchor="w", wraplength=460)
        self.question_label.pack(fill="x", padx=22, pady=(22, 14))
        self.answer_area = tk.Frame(self.card, bg=CARD)
        self.answer_area.pack(fill="both", expand=True, padx=22, pady=(0, 18))

        side = tk.Frame(body, bg=BACKGROUND, width=230)
        side.pack(side="right", fill="y", padx=(18, 0))
        side.pack_propagate(False)
        tk.Label(side, text="Your answers", font=("Helvetica", 13, "bold"), bg=BACKGROUND,
                 fg=INK).pack(anchor="w")
        self.history_area = tk.Frame(side, bg=BACKGROUND)
        self.history_area.pack(fill="both", expand=True, pady=(6, 0))

        root.bind("<Key>", self._on_key)

    def _clear_answer_area(self):
        for child in self.answer_area.winfo_children():
            child.destroy()

    def _show_history(self):
        for child in self.history_area.winfo_children():
            child.destroy()
        for _, answer in self.history:
            tk.Label(self.history_area, text="• " + answer, font=("Helvetica", 12),
                     bg=BACKGROUND, fg=INK, justify="left", anchor="w",
                     wraplength=220).pack(anchor="w", pady=1)

    # ----- talking to the Prolog thread -----------------------------------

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
            # Left over from a run the user abandoned with "Start over".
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

    def _answer(self, reply, shown_answer):
        if not self.waiting_for_answer:
            return
        self.waiting_for_answer = False
        attribute = self.current[0]
        # If Prolog asks the same thing again (e.g. a time it couldn't read),
        # replace the earlier answer instead of adding another.
        self.history = [(a, text) for a, text in self.history if a != attribute]
        self.history.append((attribute, shown_answer))
        self._show_history()
        self.status.config(text="Thinking…")
        self.worker.answers.put(reply)

    def start_over(self):
        self.history = []
        self._show_history()
        self._show_message("Loading…")
        if self.waiting_for_answer:
            # Prolog is waiting on the old run's question: cancel that run.
            self.waiting_for_answer = False
            self.worker.answers.put(RESTART)
        self.current = None
        self.run_id += 1
        self.worker.start_requests.put(self.run_id)

    # ----- screens --------------------------------------------------------

    def _show_question(self, attribute, question, labels):
        self.current = (attribute, question, labels)
        self.waiting_for_answer = True
        self.status.config(text="")
        self.question_label.config(text=question)
        self._clear_answer_area()

        if labels:
            for number, label in enumerate(labels, start=1):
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

            def submit(_event=None):
                text = entry.get().strip()
                if text:
                    self._answer(text, text)

            entry.bind("<Return>", submit)
            ttk.Button(self.answer_area, text="Next", style="Accent.TButton",
                       command=submit).pack(anchor="w", pady=(12, 0))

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
        # A read-only text box, so a long list scrolls instead of being cut off.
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

    def _show_message(self, text):
        self.question_label.config(text=text)
        self._clear_answer_area()

    def _on_key(self, event):
        if not self.waiting_for_answer or not self.current[2]:
            return
        if event.char.isdigit():
            number = int(event.char)
            labels = self.current[2]
            if 1 <= number <= len(labels):
                self._answer(number, labels[number - 1])


def run(extra_files=()):
    root = tk.Tk()
    CafeFinderWindow(root, extra_files)
    root.mainloop()


if __name__ == "__main__":
    run()
