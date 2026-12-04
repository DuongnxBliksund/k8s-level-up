# Level 0: Docker basics

Week 1 of the learning plan. Docker only, no Kubernetes cluster yet.

This level has two folders. Do them in order:

| Folder | What it is | Worth |
|---|---|---|
| `1-training/` | Practice. Five short moves teach you the Docker commands, one step at a time. | 10 XP |
| `2-boss/` | The exam. A container runs but does not answer. You find out why and fix it. | 10 points |

## Start

```
./1-training/play.sh
```

The script shows where you are and tells you what to type next. Run the same command when you come back: it continues at your first unpassed move.

## After the training

When all five moves pass, fight the boss:

```
./2-boss/play.sh
```

Each folder has one script, `play.sh`, and its own `README.md`. The folder `internal/` in each holds the game's own files. You do not need to open it.

You may skip the training if you already know `docker logs`, `docker inspect`, `docker exec` and the `-p` flag.

## Clean up

```
./2-boss/play.sh cleanup
```

This removes the containers and images of both folders and keeps your progress. Add `--reset` to also delete your progress and answers.
