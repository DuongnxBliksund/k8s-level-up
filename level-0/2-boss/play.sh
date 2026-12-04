#!/usr/bin/env bash
# Plays the boss of level 0: ./play.sh
# Starts the broken container if it is not there yet, shows the goal and the rules, opens a
# shell for you to find and fix the fault, and checks your fix when you type check (or exit).
# Inside the shell: 'where' shows the goal, the rules and your points, 'hint' reveals the next
# hint for 1 point ('hint 1' shows one you already paid for), 'restart' starts the fight again
# from zero, 'check' leaves the shell and runs the check.
# ./play.sh cleanup [--reset] removes the containers and images of the whole level.
set -uo pipefail
cd "$(dirname "$0")"

ROOT=$PWD
name=level-0
port=8080
max=10
hints=$(ls internal/hints | wc -l)

if [ "${1:-}" = cleanup ]; then
    shift
    exec ./internal/cleanup.sh "$@"
fi
if [ $# -gt 0 ]; then
    echo "usage: ./play.sh                    play the boss"
    echo "       ./play.sh cleanup [--reset]  remove the containers and images of the level"
    exit 2
fi

# --- Shared with the shell that play.sh opens (see open_shell) ---

hints_used() {
    local c
    c=$(grep -c '^hint ' "$ROOT/internal/progress.txt" 2>/dev/null)
    echo "${c:-0}"
}

points() { echo $(( max - $(hints_used) )); }

container_status() { docker ps -a --filter "name=^${name}\$" --format '{{.Status}}'; }

# section <heading>: the text under that heading in README.md, without the blank lines around it
section() {
    awk -v h="## $1" '
        $0 == h { f = 1; next }
        f && /^## / { exit }
        f && (NF || c) { text[++c] = $0; if (NF) keep = c }
        END { for (i = 1; i <= keep; i++) print text[i] }' "$ROOT/README.md"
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

# panel: where you are, the goal, the rules, your points and which commands there are
panel() {
    local status
    status=$(container_status)
    echo "------------------------------------------------------------------"
    echo "You are at the boss of level 0. Points: $(points) of $max, hints used: $(hints_used) of $hints"
    echo
    echo "Goal:"
    section Goal | wrap 2 | sed 's/^/  /'
    echo
    echo "Rules:"
    section Rules | wrap 2 | sed 's/^/  /'
    echo
    echo "Container: $name is ${status:-not there. Type restart to start it}"
    echo "Folder: $PWD"
    echo
    echo "  where    show this panel again        hint   show the next hint, costs 1 point"
    echo "  restart  start the fight from zero    check  check your fix (exit does the same)"
    echo "------------------------------------------------------------------"
}

port_busy() { (exec 3<>"/dev/tcp/127.0.0.1/$port") 2>/dev/null; }

# start_boss: builds the image and starts the broken container, if the port is free
start_boss() {
    if port_busy; then
        echo "Port $port on this machine is already in use, and the boss needs it."
        echo "Find out what uses it:"
        echo "  docker ps --filter publish=$port"
        echo "Stop that container or program, then run ./play.sh again."
        return 1
    fi
    echo "Starting the boss: building the image and starting the container..."
    if ! "$ROOT/internal/setup.sh"; then
        docker rm -f "$name" >/dev/null 2>&1
        echo "The boss container did not start. Read the error above, then run ./play.sh again."
        return 1
    fi
}

# --- Only for play.sh itself ---

rc=$(mktemp)
trap 'rm -f "$rc"' EXIT

# open_shell <first line to show under the panel>
open_shell() {
    {
        echo "[ -f ~/.bashrc ] && . ~/.bashrc"
        declare -p ROOT name port max hints
        declare -f hints_used points container_status section wrap panel port_busy start_boss
        cat <<'EOF'
where() { panel; }
check() { exit; }
show_hint() {
    echo
    echo "Hint $1 of $hints"
    echo
    wrap < "$ROOT/internal/hints/$1.md"
    echo
    echo ">>> Points left: $(points) of $max."
}
hint() {
    local used n ans
    used=$(hints_used)
    if [ -n "${1:-}" ]; then
        if [[ "$1" =~ ^[0-9]+$ ]] && [ "$1" -ge 1 ] && [ "$1" -le "$used" ]; then
            show_hint "$1"
        else
            echo "You have revealed $used of $hints hints. Type hint for the next one."
        fi
        return
    fi
    if [ "$used" -ge "$hints" ]; then
        echo "You have seen all $hints hints. Add a number to read one again, for example: hint 1"
        return
    fi
    n=$((used + 1))
    read -rp "Hint $n of $hints costs 1 point. You have $(points). Show it? [y/N] " ans
    case "$ans" in
        y|Y) ;;
        *) echo "No hint shown."; return ;;
    esac
    echo "hint $n $(date +%F)" >> "$ROOT/internal/progress.txt"
    show_hint "$n"
}
restart() {
    local ans
    read -rp "This removes the container $name and starts the broken one again. Hints stay counted. Restart? [y/N] " ans
    case "$ans" in
        y|Y) ;;
        *) echo "Nothing changed."; return ;;
    esac
    docker rm -f "$name" >/dev/null 2>&1
    start_boss
}
PS1='\[\e[1;31m\][boss level 0]\[\e[0m\] \W \$ '
EOF
    } > "$rc"
    panel
    echo ">>> $1"
    bash --rcfile "$rc" -i
}

[ -n "$(container_status)" ] || start_boss || exit 1

say="Start with: curl http://localhost:$port"
while :; do
    open_shell "$say"
    echo
    if ./internal/check.sh; then
        grep -q '^boss PASS' internal/progress.txt 2>/dev/null \
            || echo "boss PASS $(date +%F) points $(points)" >> internal/progress.txt
        echo
        echo "Boss beaten with $(points) of $max points."
        echo "Clean up when you are done: ./play.sh cleanup"
        exit 0
    fi
    echo
    read -rp "Press Enter to go back to the shell, or q to quit: " ans || ans=q
    [ "$ans" = q ] && exit 0
    say="The check failed. Keep looking, or type hint."
done
