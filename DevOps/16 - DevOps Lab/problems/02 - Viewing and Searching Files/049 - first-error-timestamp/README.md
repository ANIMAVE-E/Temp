# Find When the First Error Happened

**Topic:** Viewing and Searching Files · **Level 2** (Medium) · **Problem #49** · Full Access

Source: https://algorithmxlr8.io/solve-devops/first-error-timestamp

## Task

When did the first error happen? Each line looks like `2026-10-07 10:00:23 INFO [worker] request served`: date, time, level, service and message. Find the first line in `~/logs/app.log` that contains `ERROR` and write its date and time, separated by one space (for example `2026-10-07 10:04:13`), to `~/first-error.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `first-error.txt` holds the date and time of the first error

## Hints

<details><summary>Hint 1</summary>

`grep -m1` stops after the first match.

</details>

<details><summary>Hint 2</summary>

`awk '{print $1, $2}'` prints the first two fields.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/app.log` · mode `644` · 5868 bytes

## Try it

```bash
./lab.sh start first-error-timestamp
```
