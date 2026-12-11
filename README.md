# Getting Started

Please first install the following:

## uv
Install with the instructions [here](https://docs.astral.sh/uv/getting-started/installation/).

If you happen to be on Mac (hi Steph!) and already have [Homebrew](https://brew.sh/) installed, just run this command:
```bash
brew install uv
```

## Python
Use `uv` to get the packages:

```bash
uv sync
```

It also automatically creates the venv for you.

## SWI-Prolog
Install with the instructions [here](https://pyswip.readthedocs.io/en/stable/get_started.html#installing-swi-prolog).

With Homebrew, just run:

```bash
brew install swi-prolog
```

## Activate venv
```bash
source .venv/bin/activate
```