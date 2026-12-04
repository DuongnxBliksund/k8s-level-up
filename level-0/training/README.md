# Week 1 training ground

Five moves, 2 XP each. Learn them in order, each one has a check. The boss (level 0, one folder up) needs moves 2 and 3.

1. `moves/1.md` image versus container
2. `moves/2.md` read the state: logs, inspect, exec
3. `moves/3.md` the three doors: -p, -e, -v
4. `moves/4.md` a container is throwaway
5. `moves/5.md` read the scroll: a production multi-stage Dockerfile

Training is open book: read `app/` and `scroll/` freely. Run every command from this folder. `./check.sh N` checks move N and records it in `progress.txt`.

Or let `./play.sh` drive: it shows where you are, opens a shell for you to run the move's commands, checks the move when you type `check` (or `exit`), and goes to the next move when the check passes. It starts at your first unpassed move. `./play.sh 3` starts at move 3.

Inside that shell, the prompt shows your place, for example `[move 2/5, step 3/11] training $`. These commands help:

- `where` shows the map of all moves, the task of this move and your folder.
- `next` shows the next step, `back` the step before. One step is one block of commands with its explanation.
- `step` shows the current step again. `step 3` jumps to step 3.
- `try` lists all steps of the move at once, `move` prints the whole move. `try 1` or `move 1` shows an earlier move.
- `check` leaves the shell and checks the move.

Clean up after the boss:

```
./cleanup.sh
```

This removes the training containers and image but keeps `progress.txt` and your answers. Run `./cleanup.sh --reset` to start the training from zero.
