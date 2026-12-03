# Find Every Error Line

**Topic:** Viewing and Searching Files · **Level 1** (Easy) · **Problem #33** · Full Access

Source: https://algorithmxlr8.io/solve-devops/find-error-lines

## Task

The on-call engineer wants only the errors from `~/logs/app.log`. Each line looks like `2026-10-07 10:00:23 INFO [worker] request served`: date, time, level, service and message.

Save every line that contains `ERROR` to `~/errors.txt`, in the original order. Do not edit the log.

## Checks

Your answer passes when all of these are true:

- [ ] `errors.txt` has every `ERROR` line in order
- [ ] `logs/app.log` was not modified

## Hints

<details><summary>Hint 1</summary>

`grep PATTERN FILE` prints the lines that contain the pattern.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/app.log` · mode `644` · 5868 bytes

## Try it

```bash
./lab.sh start find-error-lines
```
