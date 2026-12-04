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

The prompt shows your place, for example `[move 2/5, step 3/11] work $`. These commands help:

- `where` shows the map of all moves, the task of this move and your folder.
- `next` shows the next step, `back` the step before. One step is one block of commands with its explanation.
- `step` shows the current step again. `step 3` jumps to step 3.
- `try` lists all steps of the move at once, `move` prints the whole move. `try 1` or `move 1` shows an earlier move.
- `check` leaves the shell and checks the move.

## Clean up

Do this after the boss. The boss's script cleans the whole level, this folder included:

```
../2-boss/play.sh cleanup
```

To clean only the training, run `./play.sh cleanup` here. Both remove the containers and images but keep your progress and your answers. Add `--reset` to start from zero.
