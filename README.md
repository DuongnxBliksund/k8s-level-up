# k8s-game

A game for learning Docker and Kubernetes by doing. Each level has two parts:

- **Training ground.** Five moves. A move explains one idea, gives you commands to try and ends with a small task that a script checks. Each move is worth 2 XP. Training is open book.
- **Boss.** A broken container or cluster. You find the fault and fix it with the command line only. A boss is worth 10 points, and each hint costs 1 point.

## Start here

You need Docker and `curl`. Level 0 needs no Kubernetes cluster.

```
./level-0/1-training/play.sh
```

`play.sh` shows where you are, walks you through each move one step at a time and checks your work. It picks up at your first unpassed move, so you run the same command every time you come back.

When all five moves pass, fight the boss:

```
./level-0/2-boss/play.sh
```

## Levels

| Level | Topic | You need | Status |
|---|---|---|---|
| 0 | Docker basics: images, containers, ports, environment variables, volumes | Docker | Ready, in `level-0/` |
| 1 to 6 | Kubernetes, one level a week | A local cluster | Not built yet |

Levels are built one at a time, so the answer to a level is never in view before you start it.

## What is in a level

Every level has the same three things. The numbers give the order. Each folder shows one script, `play.sh`, and everything else sits in `internal/`:

```
level-0/
  README.md        start here: what the level is and what to run
  1-training/      the practice, done first
    README.md      what the folder holds and how to start
    play.sh        plays the moves in order
    internal/      the game's own files: the moves, the check script and your progress
      work/        where play.sh opens your shell: the app, the data and your answers
  2-boss/          the exam, done second
    README.md      goal, rules and how to start
    play.sh        starts the boss, opens a shell and checks your fix
    internal/      the game's own files: the scripts, the hints and the solution
```

Do not open the boss's `internal/` before its check passes. It holds the hints and the answer.

## Your progress

The game keeps your progress in `level-0/1-training/internal/progress.txt` and your answers in `level-0/1-training/internal/work/answers/`. Both stay on your machine and out of git.

## Clean up

```
./level-0/2-boss/play.sh cleanup
```

This removes the containers and images of the level and keeps your progress. Add `--reset` to also delete your progress and answers.
