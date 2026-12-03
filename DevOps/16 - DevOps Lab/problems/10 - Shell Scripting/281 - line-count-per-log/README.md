# Count Lines in Every Log

**Topic:** Shell Scripting · **Level 2** (Medium) · **Problem #281** · Full Access

Source: https://algorithmxlr8.io/solve-devops/line-count-per-log

## Task

Create `~/linecount.sh DIR` that prints `<file name> <line count>` for every `.log` file directly in DIR, sorted by file name.

## Checks

Your answer passes when all of these are true:

- [ ] `linecount.sh` is executable
- [ ] `./linecount.sh logs` lists each log with its count
- [ ] It works on another directory

## Hints

<details><summary>Hint 1</summary>

Glob results are already sorted by name.

</details>

<details><summary>Hint 2</summary>

`basename` strips the directory from a path.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/api.log` · mode `644` · 10 bytes
📄 `logs/cron.log` · mode `644` · 4 bytes
📄 `logs/notes.txt` · mode `644` · 2 bytes
📄 `logs/web.log` · mode `644` · 27 bytes

## Try it

```bash
./lab.sh start line-count-per-log
```
