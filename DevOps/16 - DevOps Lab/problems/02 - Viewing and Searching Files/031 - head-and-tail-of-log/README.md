# Read the Head and Tail of a Log

**Topic:** Viewing and Searching Files · **Level 1** (Easy) · **Problem #31** · Full Access

Source: https://algorithmxlr8.io/solve-devops/head-and-tail-of-log

## Task

`~/logs/app.log` is a 120-line application log. Each line looks like `2026-10-07 10:00:23 INFO [worker] request served`: date, time, level, service and message.

Save the first 5 lines to `~/head.txt` and the last 3 lines to `~/tail.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `head.txt` has the first 5 lines
- [ ] `tail.txt` has the last 3 lines

## Hints

<details><summary>Hint 1</summary>

`head -n N` prints the first N lines, `tail -n N` prints the last N lines.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/app.log` · mode `644` · 5868 bytes

## Try it

```bash
./lab.sh start head-and-tail-of-log
```
