# Read a Log from a Checkpoint

**Topic:** Viewing and Searching Files · **Level 3** (Hard) · **Problem #54** · Full Access

Source: https://algorithmxlr8.io/solve-devops/read-log-from-checkpoint

## Task

A log shipper keeps the number of the last line it already sent in `~/logs/.checkpoint`. Save every line of `~/logs/app.log` that comes **after** that line to `~/new-lines.txt`. Each line looks like `2026-10-07 10:00:23 INFO [worker] request served`: date, time, level, service and message.

## Checks

Your answer passes when all of these are true:

- [ ] `new-lines.txt` has every line after the checkpoint

## Hints

<details><summary>Hint 1</summary>

`tail -n +N` prints from line N to the end.

</details>

<details><summary>Hint 2</summary>

Read the checkpoint with `$(cat file)` and add one.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/.checkpoint` · mode `644` · 3 bytes
📄 `logs/app.log` · mode `644` · 5868 bytes

## Try it

```bash
./lab.sh start read-log-from-checkpoint
```
