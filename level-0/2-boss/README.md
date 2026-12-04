# Level 0 boss: the port that goes nowhere

Goes with week 1 of the Kubernetes learning plan. Docker only, no cluster.

This is the boss, the exam of level 0. Do the training ground in `../1-training/` first. Moves 2 and 3 are the ones you need here.

## Start

```
./play.sh
```

This is the only script here. It builds and starts a container named `level-0`, shows the goal and the rules, and opens a shell for you. The container runs, but `curl http://localhost:8080` fails. Find out why and fix it. Type `check` when you think it works.

The boss needs port 8080 on your machine. If another program uses that port, `play.sh` tells you and stops.

## What is in this folder

| Name | What it is for |
|---|---|
| `play.sh` | Starts the boss, opens the shell and checks your fix. This is how you start. |
| `internal/` | The game's own files: the scripts, the hints and the solution. Do not open it before the check passes. |

## Goal

Make `curl http://localhost:8080` return the flag, so that the check passes.

## Rules

- Use `docker` commands only (logs, inspect, exec, ps). kubectl is not involved yet, but the same spirit applies.
- Do not open `internal/` before the check passes. It holds the hints and the solution.
- The boss is worth 10 points. Each hint costs 1 point. Type `hint` to reveal the next one.
- The fix must keep `-p 8080:8080` (the published port). A fix that removes the network boundary does not count.
- When the check passes, write the cause and the fix in your "why" notes file before you read `internal/.build/SOLUTION.md`.

## Inside the play shell

The prompt is `[boss level 0] 2-boss $`. A dim line above it names the commands you need most.

| Short | Long | What it does |
|---|---|---|
| `h` | `home` | Clears the screen and shows the start screen again: the goal, the rules, your points and the state of the container. Your earlier output is not lost: scroll up to see it. |
| | `hint` | Reveals the next hint for 1 point, after you confirm. `hint 1` shows a hint you already paid for. It has no short form: `h` is taken by `home`, and a hint costs a point. |
| `r` | `restart` | Removes the container and starts the broken one again, after you confirm. |
| `c` | `check` | Leaves the shell and checks your fix. `exit` does the same. |
| `q` | `quit` | Quits the game without a check. The container stays as it is, so you can go on later with `./play.sh`. |

Two things to know about the short forms:

- Inside this shell, your own shortcuts with the same names are switched off. For example, `r` means `restart` here, even if it means something else in your normal shell.
- `c` alone checks your fix. `c` with a folder name changes folder, because `c` is a common shortcut for `cd`.

## Clean up

```
./play.sh cleanup
```

This removes the containers and images of the whole level, training included, and keeps your progress and answers. Add `--reset` to also delete your progress, your hints and your answers.
