# Errors in an Incident Window

**Topic:** Viewing and Searching Files · **Level 3** (Hard) · **Problem #51** · Full Access

Source: https://algorithmxlr8.io/solve-devops/errors-in-time-window

## Task

The incident ran from 10:15:00 to 10:30:00. Each line looks like `2026-10-07 10:00:23 INFO [worker] request served`: date, time, level, service and message. Save every `ERROR` line from `~/logs/app.log` whose time is between 10:15:00 and 10:30:00, both included, to `~/window.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `window.txt` has exactly the ERROR lines inside the window

## Hints

<details><summary>Hint 1</summary>

Times in `HH:MM:SS` format compare correctly as text.

</details>

<details><summary>Hint 2</summary>

`awk` can filter on a field and a pattern at the same time.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/app.log` · mode `644` · 5868 bytes

## Try it

```bash
./lab.sh start errors-in-time-window
```
