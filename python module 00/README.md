README — Growing Code Peer Evaluation Kit
This kit is for 42 peer evaluators reviewing the Growing Code project (Python Fundamentals Through Garden Data, v3.0). It contains the evaluation checklist, defense questions with model answers, and an automated shell script (evaluate_growing_code.sh) that verifies structure, flake8, and functional I/O for every exercise.

Rule of thumb: green script + peer can explain every line = validate. Green script but peer can't defend the code = do not validate (the subject's AI/peer-review rules explicitly require full understanding).

Table of Contents
What's in this kit

Prerequisites

Quick start

What the script checks

Exercise-by-exercise expected behavior

Defense questions with model answers

Manual verification (what the script can't check)

Interpreting results

Troubleshooting

File layout reference

1. What's in this kit
File	Purpose
evaluate_growing_code.sh	Automated evaluator: structure, forbidden patterns, flake8, exact I/O for all 8 exercises + boundary cases.
README.md	This document — checklist, expected outputs, defense answers, interpretation guide.
The kit is read-only against the submission: it never modifies the peer's files.

2. Prerequisites
Python 3.10+ on PATH as python3

flake8 installed (pip install flake8) — the script warns and skips this check if missing

A bash shell (Linux, macOS, or WSL on Windows)

The peer's submission folder containing ex0/ … ex7/

Nothing else is required — the script uses only Python's standard library.

3. Quick start
bash
# 1. Place the script at the submission root (or anywhere)
cd /path/to/peer_submission
cp /path/to/evaluate_growing_code.sh .

# 2. Run it (defaults to the current directory)
bash evaluate_growing_code.sh

# 3. Or point it at a different folder
bash evaluate_growing_code.sh /path/to/peer_submission
Exit code: 0 if every check passes, 1 if any check fails (CI-friendly).

Expected submission layout the script looks for:

text
ex0/ft_hello_garden.py
ex1/ft_garden_name.py
ex2/ft_plot_area.py
ex3/ft_harvest_total.py
ex4/ft_plant_age.py
ex5/ft_water_reminder.py
ex6/ft_count_harvest_iterative.py
ex6/ft_count_harvest_recursive.py
ex7/ft_seed_inventory.py
4. What the script checks
4.1 File structure
Every required file exists at the exact path above. Missing → FAIL.

4.2 Forbidden top-level patterns
Per the subject (p.6): "Do not write if __name__ == "__main__": blocks, do not call the function directly in your file, do not write code outside functions."

The script greps all ex*/ Python files for if __name__ at line start. Any match → FAIL.

Note: main.py (the subject's own test helper) is intentionally not scanned — it is not part of the submission.

4.3 flake8
Runs flake8 ex*/. Any diagnostic → FAIL with the full report shown. Missing flake8 → SKIP (not a fail, but note it in your review).

4.4 Exercise 7 signature
Exact required signature (from the subject, p.15):

python
def ft_seed_inventory(seed_type: str, quantity: int, unit: str) -> None:
The script matches this with a regex, tolerating whitespace variations. Missing or wrong annotations → FAIL. (Type hints are optional in ex0–ex6, required in ex7.)

4.5 Functional tests
For each exercise, the script imports the function, feeds stdin where needed, captures stdout, and compares against the exact expected output — including trailing newlines stripped by $(...).

Important subtlety: input("prompt") writes the prompt without a trailing newline, so the prompt and the next print() share a line. The expected strings below reflect that. If you see output like Enter length: Enter width: Plot area: 15, that is correct — not a bug.

Boundary cases tested (in addition to the subject examples):

Exercise	Boundary	Expected
ex4 ft_plant_age	age = 60	Plant needs more time to grow. (strictly > 60)
ex5 ft_water_reminder	days = 2	Plants are fine (strictly > 2; no period)
ex6 both variants	n = 1	Day 1 then Harvest time!
5. Exercise-by-exercise expected behavior
All expected outputs below are what the script compares against.

ex0 — ft_hello_garden
No input.

Output:

text
Hello, Garden Community!
ex1 — ft_garden_name
Prompt: Enter garden name: (note trailing space)

With input Community Garden:

text
Enter garden name: Garden: Community Garden
Status: Growing well!
Status line is fixed — exact capitalization and !.

ex2 — ft_plot_area
Prompts: Enter length: