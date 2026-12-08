#!/usr/bin/env bash
# Plays the training moves in order: ./play.sh [move number to start from]
# Shows where you are, opens a shell for you to run the move's commands, checks the move
# when you type check (or exit), and goes to the next move when the check passes.
# Inside the shell: 'home' clears the screen and shows the start screen again (your place, the
# task and the commands), 'next' and 'back' walk through the steps one at a time, 'step' shows
# the current step again ('step 3' jumps to step 3), 'try' lists all steps, 'move' prints the
# whole move, 'check' leaves the shell and runs the check. 'try 1' or 'move 1' shows an earlier
# move. 'q' quits the game without a check. Every command has a one-letter form: n next, b back,
# s step, h home, t try, m move, c check, q quit. 'where' is another name for 'home'.
# The shell opens in internal/work, the folder with the files the moves make you use.
# ./play.sh cleanup [--reset] removes the training containers and image.
set -uo pipefail
cd "$(dirname "$0")"

last=5
ROOT=$PWD
WORK=$ROOT/internal/work

if [ "${1:-}" = cleanup ]; then
    shift
    exec ./internal/cleanup.sh "$@"
fi
start="${1:-}"
if [ $# -gt 1 ] || { [ -n "$start" ] && ! [[ "$start" =~ ^[1-5]$ ]]; }; then
    echo "usage: ./play.sh [move number 1-$last]   play the moves"
    echo "       ./play.sh cleanup [--reset]      remove the training containers and image"
    exit 2
fi
cd "$WORK"

# --- Shared with the shell that play.sh opens (see shell_for) ---

passed() { grep -q "^move $1 " "$ROOT/internal/progress.txt" 2>/dev/null; }

xp() {
    local c
    c=$(grep -c PASS "$ROOT/internal/progress.txt" 2>/dev/null)
    echo $(( ${c:-0} * 2 ))
}

title_of() { sed -n '1s/^# Move [0-9]*: //p' "$ROOT/internal/moves/$1.md"; }

# section <move> <heading>: the text under that heading, without the blank lines around it
section() {
    awk -v h="## $2" '
        $0 == h { f = 1; next }
        f && /^## / { exit }
        f && (NF || c) { text[++c] = $0; if (NF) keep = c }
        END { for (i = 1; i <= keep; i++) print text[i] }' "$ROOT/internal/moves/$1.md"
}

# wrap [indent]: folds long lines at a space. Command lines (4 spaces in front) stay whole,
# so you can still copy them.
wrap() {
    local w line
    w=$(tput cols 2>/dev/null) || w=80
    [ "$w" -ge 40 ] 2>/dev/null || w=80
    [ "$w" -le 100 ] || w=100
    w=$((w - ${1:-0}))
    while IFS= read -r line; do
        case $line in
            "    "*) printf '%s\n' "$line" ;;
            *) printf '%s\n' "$line" | fold -s -w "$w" ;;
        esac
    done
}

# Splits the "## Try" part of a move into steps. A step is one command block plus the text
# that explains it. With k=0 it prints the number of steps, otherwise it prints step k.
STEP_AWK='
/^## Try/ { f = 1; next }
f && /^## / { exit }
!f { next }
/^```/ {
    open = !open
    if (open) {
        n++
        # A line that ends in ":" right above a block is the label of that block.
        if (n > 1 && text[label] ~ /:$/) for (i = label; i <= c; i++) owner[i] = n
        label = 0
    }
    next
}
{
    c++
    text[c] = open ? "    \033[1m" $0 "\033[0m" : $0
    owner[c] = n ? n : 1
    if (!open && NF) label = c
}
END {
    if (!n) n = 1
    if (!k) { print n; exit }
    for (i = 1; i <= c; i++) if (owner[i] == k && text[i] ~ /[^ ]/) { if (!first) first = i; keep = i }
    if (first) for (i = first; i <= keep; i++) if (owner[i] == k) print text[i]
}'

step_count() { awk -v k=0 "$STEP_AWK" "$ROOT/internal/moves/$1.md"; }
step_text() { awk -v k="$2" "$STEP_AWK" "$ROOT/internal/moves/$1.md"; }

# map <current move> [note]: all moves, the passed ones ticked, an arrow on the current one
map() {
    local n mark note
    for n in $(seq 1 "$last"); do
        mark=' '
        note=''
        passed "$n" && mark='x'
        [ "$n" = "$1" ] && { mark='>'; note="<- you are here${2:+, $2}"; }
        printf '  [%s] %s. %-26s%s\n' "$mark" "$n" "$(title_of "$n")" "$note"
    done
    echo "  [ ] boss, in the folder 2-boss, after move $last"
}

# panel <move> <step>: where you are, what the task is and which commands there are
panel() {
    local note=''
    [ "$2" -gt 0 ] && note="step $2 of $(step_count "$1")"
    echo "------------------------------------------------------------------"
    echo "You are in the week 1 training ground, on move $1 of $last. XP: $(xp) / $((last * 2))"
    echo
    map "$1" "$note"
    echo
    echo "Task of move $1:"
    section "$1" Task | wrap 2 | sed 's/^/  /'
    echo
    # The folder is named only when you left the one the moves expect.
    if [ "$PWD" != "$WORK" ]; then
        echo "You left the folder the moves expect. Go back with: cd $WORK"
        echo
    fi
    echo "  n, next   show the next step        t, try    list all steps of the move"
    echo "  b, back   show the step before      m, move   print the whole move"
    echo "  s, step   show this step again      c, check  check the move"
    echo "  h, home   show this start screen    q, quit   quit the game without a check"
    echo "------------------------------------------------------------------"
}

# clear_screen: scrolls what is on the screen up into the terminal's history, so nothing is lost
clear_screen() {
    local i n
    n=$(tput lines 2>/dev/null) || n=50
    for ((i = 0; i < n; i++)); do echo; done
    printf '\033[H\033[J'
}

# home_screen <move> <step> [note]: the start screen. What the move is about, the map,
# the task, the commands and what to type next.
home_screen() {
    local rows intro body
    rows=$(tput lines 2>/dev/null) || rows=50
    intro=$(section "$1" "What it is" | wrap)
    body=$(
        panel "$1" "$2"
        [ -n "${3:-}" ] && echo ">>> $3"
        if [ "$2" -eq 0 ]; then
            echo ">>> Type n for the first step."
        else
            echo ">>> You are on step $2. Type s to see it again, or n to go on."
        fi
    )
    clear_screen
    echo "=================================================================="
    # A short terminal would scroll the top of this screen away, so the intro is left out there.
    # The 6 lines are the frame around the intro and the prompt below the screen.
    if [ $(( $(echo "$intro" | wc -l) + $(echo "$body" | wc -l) + 6 )) -le "$rows" ]; then
        echo "Move $1 of $last: $(title_of "$1")"
        echo
        echo "$intro"
    else
        echo "Move $1 of $last: $(title_of "$1")   (type move to read what it is about)"
    fi
    echo "=================================================================="
    echo "$body"
}

# --- Only for play.sh itself ---

next_move() {
    local n
    for n in $(seq 1 "$last"); do
        passed "$n" || { echo "$n"; return; }
    done
    echo $((last + 1))
}

done_all() {
    echo
    echo "All $last moves passed. Go fight the boss:"
    echo "  $(dirname "$ROOT")/2-boss/play.sh"
    exit 0
}

rc=$(mktemp)
step_file=$(mktemp)
quit_file=$rc.quit
trap 'rm -f "$rc" "$step_file" "$quit_file"' EXIT

# shell_for <move> [note]: shows the start screen, then opens the shell for that move
shell_for() {
    local step
    step=$(cat "$step_file")
    {
        echo "[ -f ~/.bashrc ] && . ~/.bashrc"
        # Your own aliases with these names would win over the game's commands, so they are
        # switched off, in this shell only.
        echo "unalias n b s h t m c q next back step home where try move check quit 2>/dev/null"
        echo "QUIT_FILE='$quit_file'"
        declare -p last ROOT WORK STEP_AWK
        declare -f passed xp title_of section wrap step_count step_text map panel clear_screen home_screen
        echo "MOVE_N=$1 STEPS=$(step_count "$1") STEP_FILE='$step_file'"
        printf 'NOTE=%q\n' "${2:-}"
        cat <<'EOF'
move() { cat "$ROOT/internal/moves/${1:-$MOVE_N}.md"; }
try() { awk '/^## Try/{f=1;next} /^## /{if(f)exit} f{print}' "$ROOT/internal/moves/${1:-$MOVE_N}.md"; }
check() { exit; }
home() { home_screen "$MOVE_N" "$STEP" "$NOTE"; }
h() { home; }
where() { home; }
set_step() {
    STEP=$1
    echo "$STEP" > "$STEP_FILE"
    STEP_PS=''
    [ "$STEP" -gt 0 ] && STEP_PS=", step $STEP/$STEPS"
    return 0
}
show_step() {
    echo
    echo "Move $MOVE_N, step $STEP of $STEPS"
    echo
    step_text "$MOVE_N" "$STEP" | wrap
    echo
    if [ "$STEP" -lt "$STEPS" ]; then
        echo ">>> Done? Type n for step $((STEP + 1)) of $STEPS."
    else
        echo ">>> Done? That was the last step. Type n for the task."
    fi
}
next() {
    if [ "$STEP" -ge "$STEPS" ]; then
        echo
        echo "No more steps in move $MOVE_N. Now do the task:"
        section "$MOVE_N" Task | wrap 2 | sed 's/^/  /'
        echo
        echo ">>> Done? Type c to check the move."
        return
    fi
    set_step $((STEP + 1))
    show_step
}
back() {
    if [ "$STEP" -gt 1 ]; then set_step $((STEP - 1)); else set_step 1; fi
    show_step
}
n() { next; }
b() { back; }
s() { step "$@"; }
t() { try "$@"; }
m() { move "$@"; }
# c alone checks the move. With a folder name it changes folder, because c is a common
# shortcut for cd.
c() { if [ $# -eq 0 ]; then check; else cd "$@"; fi; }
# q leaves the game without a check. The file tells play.sh that you quit.
q() { : > "$QUIT_FILE"; exit; }
quit() { q; }
step() {
    local to="${1:-$STEP}"
    [ "$to" = 0 ] && to=1
    if ! [[ "$to" =~ ^[0-9]+$ ]] || [ "$to" -lt 1 ] || [ "$to" -gt "$STEPS" ]; then
        echo "Move $MOVE_N has steps 1 to $STEPS."
        return 1
    fi
    set_step "$to"
    show_step
}
set_step "$(cat "$STEP_FILE")"
# The dim line above the prompt keeps the way back to the start screen in view.
PS1='\[\e[2m\]h = start screen   n = next   b = back   c = check   q = quit\[\e[0m\]\n\[\e[1;36m\][move $MOVE_N/$last$STEP_PS]\[\e[0m\] \W \$ '
EOF
    } > "$rc"
    home_screen "$1" "$step" "${2:-}"
    bash --rcfile "$rc" -i
}

n="${start:-$(next_move)}"
[ "$n" -gt "$last" ] && done_all

echo 0 > "$step_file"
note=''
while :; do
    shell_for "$n" "$note"
    if [ -e "$quit_file" ]; then
        step=$(cat "$step_file")
        echo
        if [ "$step" -gt 0 ]; then
            echo "You stopped at move $n, step $step. Run play.sh again to go on, then type: step $step"
        else
            echo "You stopped at move $n. Run play.sh again to go on."
        fi
        exit 0
    fi
    echo
    out=$("$ROOT/internal/check.sh" "$n")
    ok=$?
    echo "$out"
    if [ "$ok" -eq 0 ]; then
        n=$((n + 1))
        [ "$n" -gt "$last" ] && done_all
        echo
        read -rp "Press Enter for move $n, or q to quit: " ans || ans=q
        [ "$ans" = q ] && exit 0
        echo 0 > "$step_file"
        note=''
    else
        # The start screen clears the terminal, so it repeats why the check failed.
        note="Last check: $(echo "$out" | head -1)"
        echo
        read -rp "Press Enter to go back to the shell, or q to quit: " ans || ans=q
        [ "$ans" = q ] && exit 0
    fi
done
