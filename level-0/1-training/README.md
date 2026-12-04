# Week 1 training ground

Five moves, 2 XP each. Do them in order: each one has a check. The boss (in `../2-boss/`) needs moves 2 and 3.

## Start

```
./play.sh
```

This is the only script here. It shows where you are, opens a shell for you to run the move's commands, checks the move when you type `check` (or `exit`), and goes to the next move when the check passes. It starts at your first unpassed move. `./play.sh 3` starts at move 3.

## What is in this folder

| Name | What it is for |
|---|---|
| `play.sh` | Plays the moves in order. This is how you start. |
| `internal/` | The game's own files: the text of the moves, the check script, your progress and the files the moves make you use. You do not need to open it. `play.sh` takes you to the right place. |

## Where you work

`play.sh` opens your shell in `internal/work/`. Type `ls` there and you see the four folders the moves use:

| Folder | What it is for |
|---|---|
| `app/` | A small web app and its Dockerfile. You build it in move 1. |
| `data/` | The folder that move 3 shares with the container. The app counts its visits here. |
| `answers/` | Your answers. Moves 2, 4 and 5 ask you to write a file here. |
| `scroll/` | A production Dockerfile that you read in move 5. |

Training is open book: read `app/` and `scroll/` freely. Run every command of a move from that folder.

## The moves

1. image versus container
2. read the state: logs, inspect, exec
3. the three doors: -p, -e, -v
4. a container is throwaway
5. read the scroll: a production multi-stage Dockerfile

## Inside the play shell

The prompt shows your place, for example `[move 2/5, step 3/11] work $`. A dim line above it names the commands you need most.

Every command has a one-letter form:

| Short | Long | What it does |
|---|---|---|
| `n` | `next` | Shows the next step. One step is one block of commands with its explanation. |
| `b` | `back` | Shows the step before. |
| `s` | `step` | Shows the current step again. `s 3` jumps to step 3. |
| `h` | `home` | Clears the screen and shows the start screen again: what the move is about, the map of all moves, the task and the commands. Your earlier output is not lost: scroll up to see it. |
| `t` | `try` | Lists all steps of the move at once. `t 1` shows the steps of move 1. |
| `m` | `move` | Prints the whole move. `m 1` prints move 1. |
| `c` | `check` | Leaves the shell and checks the move. `exit` does the same. |
| `q` | `quit` | Quits the game without a check. Run `play.sh` again to go on later. |

Two things to know about the short forms:

- Inside this shell, your own shortcuts with the same names are switched off. For example, `b` means `back` here, even if it means something else in your normal shell.
- `c` alone checks the move. `c` with a folder name, such as `c app`, changes folder, because `c` is a common shortcut for `cd`.

## Clean up

Do this after the boss. The boss's script cleans the whole level, this folder included:

```
../2-boss/play.sh cleanup
```

To clean only the training, run `./play.sh cleanup` here. Both remove the containers and images but keep your progress and your answers. Add `--reset` to start from zero.
