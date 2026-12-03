# Find the Most Common Error

**Topic:** Viewing and Searching Files · **Level 3** (Hard) · **Problem #53** · Full Access

Source: https://algorithmxlr8.io/solve-devops/most-common-error-message

## Task

Each line looks like `2026-10-07 10:00:23 INFO [worker] request served`: date, time, level, service and message. Among the `ERROR` lines in `~/logs/app.log`, which message (the text after the `[service]` part) appears most often? Write only that message, for example `payment failed`, to `~/answer.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `answer.txt` holds the most common error message

## Hints

<details><summary>Hint 1</summary>

Strip everything up to `] ` with `sed`, then count with `sort | uniq -c`.

</details>

<details><summary>Hint 2</summary>

`sort -rn` puts the biggest count first.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/app.log` · mode `644` · 5868 bytes

## Try it

```bash
./lab.sh start most-common-error-message
```
