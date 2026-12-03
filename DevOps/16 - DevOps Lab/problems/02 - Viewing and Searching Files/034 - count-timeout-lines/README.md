# Count Timeout Errors

**Topic:** Viewing and Searching Files · **Level 1** (Easy) · **Problem #34** · Full Access

Source: https://algorithmxlr8.io/solve-devops/count-timeout-lines

## Task

How many lines in `~/logs/app.log` contain the word `timeout`? Each line looks like `2026-10-07 10:00:23 INFO [worker] request served`: date, time, level, service and message. Write just the number to `~/answer.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `answer.txt` holds the right count

## Hints

<details><summary>Hint 1</summary>

`grep -c` prints the number of matching lines instead of the lines.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/app.log` · mode `644` · 5868 bytes

## Try it

```bash
./lab.sh start count-timeout-lines
```
