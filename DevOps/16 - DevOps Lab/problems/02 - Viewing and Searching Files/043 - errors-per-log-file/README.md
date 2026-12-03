# Count Errors per Log File

**Topic:** Viewing and Searching Files · **Level 2** (Medium) · **Problem #43** · Full Access

Source: https://algorithmxlr8.io/solve-devops/errors-per-log-file

## Task

`~/logs` has one log per service. For each `.log` file, report how many lines contain `ERROR`. Write the result to `~/error-counts.txt` in exactly the form `grep -c` prints for several files, one line per file, for example `logs/api.log:3`.

## Checks

Your answer passes when all of these are true:

- [ ] `error-counts.txt` has one `file:count` line per log

## Hints

<details><summary>Hint 1</summary>

When `grep -c` gets several files it prefixes each count with the file name.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/api.log` · mode `644` · 58 bytes
📄 `logs/worker.log` · mode `644` · 53 bytes
📄 `logs/web.log` · mode `644` · 16 bytes

## Try it

```bash
./lab.sh start errors-per-log-file
```
