# List the Line Numbers of Warnings

**Topic:** Viewing and Searching Files · **Level 2** (Medium) · **Problem #45** · Full Access

Source: https://algorithmxlr8.io/solve-devops/warning-line-numbers

## Task

Write the line number of every line in `~/logs/app.log` that contains `WARN`, one number per line, to `~/warn-lines.txt`. Each line looks like `2026-10-07 10:00:23 INFO [worker] request served`: date, time, level, service and message.

## Checks

Your answer passes when all of these are true:

- [ ] `warn-lines.txt` has the right line numbers

## Hints

<details><summary>Hint 1</summary>

`grep -n` prints `number:line`. `cut -d: -f1` keeps only the number.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/app.log` · mode `644` · 5868 bytes

## Try it

```bash
./lab.sh start warning-line-numbers
```
