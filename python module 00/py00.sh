#!/usr/bin/env bash
# evaluate_growing_code.sh — peer-evaluation helper for 42 "Growing Code"
# Usage: bash evaluate_growing_code.sh [project_dir]
#   project_dir defaults to the current directory (where ex0/ .. ex7/ live)

set -u

PROJECT_DIR="${1:-.}"
cd "$PROJECT_DIR" || { echo "Cannot cd to $PROJECT_DIR"; exit 2; }

GREEN='\033[0;32m'; RED='\033[0;31m'; YELLOW='\033[1;33m'; NC='\033[0m'
PASS=0; FAIL=0

pass() { echo -e "${GREEN}PASS${NC}: $1"; PASS=$((PASS + 1)); }
fail() { echo -e "${RED}FAIL${NC}: $1"; FAIL=$((FAIL + 1)); }

# ---------------------------------------------------------------------------
# Run one exercise: cd into its dir, optionally pipe stdin, exec python -c.
# Compares the captured stdout (trailing newlines stripped by $()) to $expected.
# ---------------------------------------------------------------------------
run_ex() {
    local label="$1" dir="$2" expected="$3" cmd="$4" stdin="${5:-}"
    local actual
    if [ -n "$stdin" ]; then
        actual=$(cd "$dir" && printf '%b' "$stdin" | python3 -c "$cmd" 2>&1)
    else
        actual=$(cd "$dir" && python3 -c "$cmd" 2>&1)
    fi
    if [ "$actual" = "$expected" ]; then
        pass "$label"
    else
        fail "$label"
        echo "  Expected:"
        printf '%s\n' "$expected" | sed 's/^/    | /'
        echo "  Actual:"
        printf '%s\n' "$actual"   | sed 's/^/    | /'
    fi
}

# ===========================================================================
echo "=== 1. File structure ==="
for f in \
    ex0/ft_hello_garden.py \
    ex1/ft_garden_name.py \
    ex2/ft_plot_area.py \
    ex3/ft_harvest_total.py \
    ex4/ft_plant_age.py \
    ex5/ft_water_reminder.py \
    ex6/ft_count_harvest_iterative.py \
    ex6/ft_count_harvest_recursive.py \
    ex7/ft_seed_inventory.py
do
    if [ -f "$f" ]; then pass "exists: $f"; else fail "missing: $f"; fi
done

# ===========================================================================
echo
echo "=== 2. Forbidden top-level patterns ==="
if grep -rn --include='*.py' -E '^\s*if\s+__name__' ex*/ >/dev/null 2>&1; then
    fail "found '__main__' guard (forbidden by subject)"
    grep -rn --include='*.py' -E '^\s*if\s+__name__' ex*/ | sed 's/^/    | /'
else
    pass "no '__main__' guard"
fi

# ===========================================================================
echo
echo "=== 3. flake8 ==="
if command -v flake8 >/dev/null 2>&1; then
    if flake8 ex*/ 2>&1 | grep -q .; then
        fail "flake8 reported issues"
        flake8 ex*/ 2>&1 | sed 's/^/    | /'
    else
        pass "flake8 clean"
    fi
else
    echo -e "${YELLOW}SKIP${NC}: flake8 not installed (pip install flake8)"
fi

# ===========================================================================
echo
echo "=== 4. ex7 signature check ==="
if grep -Eq 'def[[:space:]]+ft_seed_inventory\(seed_type:[[:space:]]*str,[[:space:]]*quantity:[[:space:]]*int,[[:space:]]*unit:[[:space:]]*str\)[[:space:]]*->[[:space:]]*None[[:space:]]*:' \
        ex7/ft_seed_inventory.py 2>/dev/null; then
    pass "ex7 signature matches required annotations"
else
    fail "ex7 signature missing/incorrect type annotations"
fi

# ===========================================================================
echo
echo "=== 5. Functional tests ==="
# NOTE on piped input: input("...") writes its prompt WITHOUT a trailing
# newline, so the prompt and the first subsequent print share a line.
# The $'...' expected strings below reflect exactly that.

# --- ex0 -------------------------------------------------------------------
run_ex "ex0 hello_garden" ex0 \
    "Hello, Garden Community!" \
    "from ft_hello_garden import ft_hello_garden; ft_hello_garden()"

# --- ex1 -------------------------------------------------------------------
run_ex "ex1 garden_name" ex1 \
    $'Enter garden name: Garden: Community Garden\nStatus: Growing well!' \
    "from ft_garden_name import ft_garden_name; ft_garden_name()" \
    "Community Garden\n"

# --- ex2 -------------------------------------------------------------------
run_ex "ex2 plot_area (5x3)" ex2 \
    "Enter length: Enter width: Plot area: 15" \
    "from ft_plot_area import ft_plot_area; ft_plot_area()" \
    "5\n3\n"

# --- ex3 -------------------------------------------------------------------
run_ex "ex3 harvest_total (5+8+3)" ex3 \
    "Day 1 harvest: Day 2 harvest: Day 3 harvest: Total harvest: 16" \
    "from ft_harvest_total import ft_harvest_total; ft_harvest_total()" \
    "5\n8\n3\n"

# --- ex4 -------------------------------------------------------------------
run_ex "ex4 plant_age ready (75)" ex4 \
    "Enter plant age in days: Plant is ready to harvest!" \
    "from ft_plant_age import ft_plant_age; ft_plant_age()" \
    "75\n"

run_ex "ex4 plant_age not ready (45)" ex4 \
    "Enter plant age in days: Plant needs more time to grow." \
    "from ft_plant_age import ft_plant_age; ft_plant_age()" \
    "45\n"

# Boundary: "strictly more than 60" => 60 must NOT be ready
run_ex "ex4 plant_age boundary (60)" ex4 \
    "Enter plant age in days: Plant needs more time to grow." \
    "from ft_plant_age import ft_plant_age; ft_plant_age()" \
    "60\n"

# --- ex5 -------------------------------------------------------------------
run_ex "ex5 water_reminder (4)" ex5 \
    "Days since last watering: Water the plants!" \
    "from ft_water_reminder import ft_water_reminder; ft_water_reminder()" \
    "4\n"

run_ex "ex5 water_reminder (1)" ex5 \
    "Days since last watering: Plants are fine" \
    "from ft_water_reminder import ft_water_reminder; ft_water_reminder()" \
    "1\n"

# Boundary: "> 2" => 2 must still be fine
run_ex "ex5 water_reminder boundary (2)" ex5 \
    "Days since last watering: Plants are fine" \
    "from ft_water_reminder import ft_water_reminder; ft_water_reminder()" \
    "2\n"

# --- ex6 -------------------------------------------------------------------
expected6_5=$'Days until harvest: Day 1\nDay 2\nDay 3\nDay 4\nDay 5\nHarvest time!'
run_ex "ex6 iterative (n=5)" ex6 "$expected6_5" \
    "from ft_count_harvest_iterative import ft_count_harvest_iterative; ft_count_harvest_iterative()" \
    "5\n"

run_ex "ex6 recursive (n=5)" ex6 "$expected6_5" \
    "from ft_count_harvest_recursive import ft_count_harvest_recursive; ft_count_harvest_recursive()" \
    "5\n"

expected6_1=$'Days until harvest: Day 1\nHarvest time!'
run_ex "ex6 iterative (n=1)" ex6 "$expected6_1" \
    "from ft_count_harvest_iterative import ft_count_harvest_iterative; ft_count_harvest_iterative()" \
    "1\n"

run_ex "ex6 recursive (n=1)" ex6 "$expected6_1" \
    "from ft_count_harvest_recursive import ft_count_harvest_recursive; ft_count_harvest_recursive()" \
    "1\n"

# --- ex7 -------------------------------------------------------------------
run_ex "ex7 packets" ex7 \
    "Tomato seeds: 15 packets available" \
    "from ft_seed_inventory import ft_seed_inventory; ft_seed_inventory('tomato', 15, 'packets')"

run_ex "ex7 grams" ex7 \
    "Carrot seeds: 8 grams total" \
    "from ft_seed_inventory import ft_seed_inventory; ft_seed_inventory('carrot', 8, 'grams')"

run_ex "ex7 area" ex7 \
    "Lettuce seeds: covers 12 square meters" \
    "from ft_seed_inventory import ft_seed_inventory; ft_seed_inventory('lettuce', 12, 'area')"

# ===========================================================================
echo
echo "=== Summary ==="
echo -e "PASS: ${GREEN}$PASS${NC}   FAIL: ${RED}$FAIL${NC}"

[ "$FAIL" -eq 0 ] && exit 0 || exit 1