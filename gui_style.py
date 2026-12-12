# this is all the aesthetic stylings for the window: colors, fonts, layout and pictures
# claude made this part to make the ui look cute but the actual logic for the gui is in gui.py
# the drawings in images/ are drawn by steph

from pathlib import Path
import tkinter as tk
from tkinter import ttk

IMAGES = Path(__file__).parent / "images"

PAPER = "#f7ecdd" 
CARD = "#fffaf3"
INK = "#3b2a1e"
MUTED = "#8a7461"
ACCENT = "#7a4a26"
BORDER = "#d9c6ad"
HOVER = "#f1e2cc"

HAND = "Times New Roman"
BODY = "Times New Roman"

_pictures = {}


def picture(name):
    if name not in _pictures:
        _pictures[name] = tk.PhotoImage(file=str(IMAGES / f"{name}.png"))
    return _pictures[name]


class Layout:
    """builds the window and holds the widgets gui.py fills in"""

    def __init__(self, root, on_start_over):
        root.title("Cafe finder")
        root.geometry("880x620")
        root.minsize(720, 540)
        root.configure(bg=PAPER)

        style = ttk.Style(root)
        style.theme_use("clam")
        style.configure("Option.TButton", font=(BODY, 16), padding=(16, 9), anchor="w",
                        background=CARD, foreground=INK, bordercolor=BORDER,
                        lightcolor=CARD, darkcolor=CARD)
        style.map("Option.TButton", background=[("active", HOVER)])
        style.configure("Accent.TButton", font=(BODY, 13, "bold"), padding=(16, 7),
                        background=ACCENT, foreground=CARD, bordercolor=ACCENT,
                        lightcolor=ACCENT, darkcolor=ACCENT)
        style.map("Accent.TButton", background=[("active", "#5e381b")])
        style.configure("Plain.TButton", font=(BODY, 12), padding=(12, 5), background=PAPER,
                        foreground=ACCENT, bordercolor=BORDER, lightcolor=PAPER, darkcolor=PAPER)
        style.map("Plain.TButton", background=[("active", HOVER)])
        style.configure("Vertical.TScrollbar", background=HOVER, troughcolor=CARD,
                        bordercolor=CARD, arrowcolor=MUTED)

        header = tk.Frame(root, bg=PAPER)
        header.pack(fill="x", padx=28, pady=(14, 0))
        tk.Label(header, image=picture("moka_pot"), bg=PAPER).pack(side="left")
        words = tk.Frame(header, bg=PAPER)
        words.pack(side="left", padx=(14, 0))
        tk.Label(words, text="Find a cafe for class", font=(HAND, 28, "bold"),
                 bg=PAPER, fg=INK).pack(anchor="w")
        tk.Label(words, text="Buenos Aires · starting from the residence hall",
                 font=(BODY, 13, "italic"), bg=PAPER, fg=MUTED).pack(anchor="w")

        footer = tk.Frame(root, bg=PAPER)
        footer.pack(side="bottom", fill="x", padx=28, pady=(0, 16))
        self.status = tk.Label(footer, text="", font=(HAND, 13), bg=PAPER, fg=MUTED)
        self.status.pack(side="left")
        self.restart_button = ttk.Button(footer, text="↺  Start over", style="Plain.TButton",
                                         command=on_start_over)
        self.restart_button.pack(side="right")

        body = tk.Frame(root, bg=PAPER)
        body.pack(fill="both", expand=True, padx=28, pady=10)

        card = tk.Frame(body, bg=CARD, highlightthickness=2, highlightbackground=BORDER)
        card.pack(side="left", fill="both", expand=True)
        self.question = tk.Label(card, text="", font=(BODY, 20), bg=CARD, fg=INK,
                                 justify="left", anchor="w", wraplength=480)
        self.question.pack(fill="x", padx=24, pady=(22, 14))
        self.area = tk.Frame(card, bg=CARD)
        self.area.pack(fill="both", expand=True, padx=24, pady=(0, 18))

        side = tk.Frame(body, bg=PAPER, width=220)
        side.pack(side="right", fill="y", padx=(20, 0))
        side.pack_propagate(False)
        tk.Label(side, text="Your answers", font=(HAND, 17, "bold"), bg=PAPER,
                 fg=INK).pack(anchor="w")
        tk.Frame(side, bg=BORDER, height=2).pack(fill="x", pady=(0, 6))
        tk.Label(side, image=picture("croissant"), bg=PAPER).pack(side="bottom", pady=(6, 0))
        self.history_area = tk.Frame(side, bg=PAPER)
        self.history_area.pack(fill="both", expand=True)


def option_button(parent, text, command):
    ttk.Button(parent, text=text, style="Option.TButton", command=command).pack(fill="x", pady=4)


def time_entry(parent, on_submit):
    entry = tk.Entry(parent, font=(BODY, 17), width=12, bg="white", fg=INK, relief="flat",
                     highlightthickness=2, highlightbackground=BORDER, highlightcolor=ACCENT,
                     insertbackground=INK)
    entry.pack(anchor="w", pady=(4, 6), ipady=6, ipadx=6)
    entry.focus_set()
    tk.Label(parent, text="for example: 2pm, 2:30 pm or 14:30", font=(HAND, 13),
             bg=CARD, fg=MUTED).pack(anchor="w")
    entry.bind("<Return>", lambda event: on_submit(entry.get().strip()))
    ttk.Button(parent, text="Next  →", style="Accent.TButton",
               command=lambda: on_submit(entry.get().strip())).pack(anchor="w", pady=(14, 0))


def history_line(parent, text):
    tk.Label(parent, text="☕ " + text, font=(BODY, 14), bg=PAPER, fg=INK,
             justify="left", anchor="w", wraplength=205).pack(anchor="w", pady=1)


def results_box(parent, lines):
    tk.Label(parent, image=picture("coffee_and_beans"), bg=CARD).pack(side="bottom", anchor="e")
    scrollbar = ttk.Scrollbar(parent)
    scrollbar.pack(side="right", fill="y")
    box = tk.Text(parent, wrap="word", font=(BODY, 15), bg=CARD, fg=INK, relief="flat",
                  highlightthickness=0, spacing3=12, width=1, height=1,
                  yscrollcommand=scrollbar.set)
    box.pack(side="left", fill="both", expand=True)
    scrollbar.config(command=box.yview)
    box.tag_configure("number", font=(HAND, 15, "bold"), foreground=ACCENT)
    for number, line in enumerate(lines, start=1):
        box.insert("end", f"{number}.  ", "number")
        box.insert("end", f"{line}\n")
    box.config(state="disabled")
