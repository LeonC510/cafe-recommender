# So how this works is prolog runs on a background thread and sends questions over a queue, so the window doesn't freeze and only shows the questions the rules need
# the colors and layout are done by claude in gui_style.py

# I was trying to figure out how to let python use prolog while the window stays open, these are my sources
import queue
import threading  # https://docs.python.org/3/library/threading.html
import tkinter as tk  # https://docs.python.org/3/library/tkinter.html

import gui_style
from expert import RESTART, ExpertSystem


class CafeWindow:
    def __init__(self, root):
        self.root = root
        self.questions = queue.Queue()  # prolog -> window
        self.answers = queue.Queue()  # window -> prolog
        self.starts = queue.Queue()  # one item per run
        self.waiting = False
        self.labels = []
        self.history = []
        self.pending = None  # last answer, waiting to see if prolog accepts it

        self.ui = gui_style.Layout(root, self.start_over)
        # number keys pick menu options
        root.bind("<Key>", self.on_key)

        threading.Thread(target=self.prolog_thread, daemon=True).start()
        self.start_over()
        self.check_queue()

    # runs on the background thread
    def prolog_thread(self):
        expert = ExpertSystem(self.ask)
        expert.load()
        while True:
            self.starts.get()
            try:
                results = expert.recommend()
            except Exception as error:
                self.questions.put(("error", None, str(error)))
                continue
            if results is not None:
                self.questions.put(("results", None, results))

    # prolog calls this, it waits until the user answers
    def ask(self, attribute, question, labels):
        self.questions.put(("question", attribute, (question, labels)))
        return self.answers.get()

    # checks for new messages every 50ms so the window never blocks
    def check_queue(self):
        while not self.questions.empty():
            kind, attribute, data = self.questions.get()
            self.accept_pending(attribute)
            if kind == "question":
                self.show_question(attribute, *data)
            elif kind == "results":
                self.show_results(data)
            else:
                self.show_text(data)
        self.root.after(50, self.check_queue)

    def show_text(self, text):
        self.ui.question.config(text=text)
        self.ui.status.config(text="")
        for widget in self.ui.area.winfo_children():
            widget.destroy()
        self.ui.restart_button.config(state="normal")

    def show_history(self):
        for widget in self.ui.history_area.winfo_children():
            widget.destroy()
        for _, text in self.history:
            gui_style.history_line(self.ui.history_area, text)

    # if prolog moved on to a different question the last answer was accepted,
    # if it asks the same thing again the answer didn't work so it's dropped
    def accept_pending(self, next_attribute):
        if self.pending and self.pending[0] != next_attribute:
            self.history.append(self.pending)
            self.show_history()
        self.pending = None

    def show_question(self, attribute, question, labels):
        self.show_text(question)
        self.waiting = True
        self.attribute = attribute
        self.labels = labels
        if labels:
            # numbered buttons (this is for ext 1)
            for number, label in enumerate(labels, start=1):
                gui_style.option_button(self.ui.area, f"{number}   {label}",
                                        lambda n=number: self.answer(n))
            self.ui.status.config(text=f"Tip: press 1-{len(labels)} on your keyboard")
        else:
            gui_style.time_entry(self.ui.area, self.answer)

    def answer(self, reply):
        if not self.waiting or reply == "":
            return
        self.waiting = False
        shown = self.labels[reply - 1] if isinstance(reply, int) else reply
        self.pending = (self.attribute, shown)
        # no start over while prolog is thinking, so old questions can't show up later
        self.ui.restart_button.config(state="disabled")
        self.ui.status.config(text="Thinking...")
        self.answers.put(reply)

    def on_key(self, event):
        if self.waiting and self.labels and event.char.isdigit():
            number = int(event.char)
            if 1 <= number <= len(self.labels):
                self.answer(number)

    def show_results(self, results):
        if not results:
            self.show_text("Sorry, no cafes match. Try a longer travel time or a different class time.")
            return
        count = "1 cafe works" if len(results) == 1 else f"{len(results)} cafes work"
        self.show_text(f"{count} for your class, nearest first:")
        gui_style.results_box(self.ui.area, results)

    def start_over(self):
        if self.waiting:
            # ends the current run in prolog
            self.waiting = False
            self.answers.put(RESTART)
        self.history = []
        self.pending = None
        self.show_history()
        self.show_text("Loading...")
        self.ui.restart_button.config(state="disabled")
        self.starts.put(True)


def run():
    root = tk.Tk()
    CafeWindow(root)
    root.mainloop()


if __name__ == "__main__":
    run()
