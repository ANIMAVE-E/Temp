# Count Log Files

**Topic:** Find and Bulk Operations · **Level 1** (Easy) · **Problem #123** · Full Access

Source: https://algorithmxlr8.io/solve-devops/count-log-files

## Task

How many files ending in `.log` are there anywhere under `~/var`? Write just the number to `~/answer.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `answer.txt` holds the count

## Hints

<details><summary>Hint 1</summary>

`app.log.1` does not end in `.log`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `var` · mode `755`
📁 `var/lib` · mode `755`
📁 `var/lib/app` · mode `755`
📄 `var/lib/app/state.db` · mode `644` · 0 bytes
📁 `var/tmp` · mode `755`
📄 `var/tmp/install.log` · mode `644` · 0 bytes
📁 `var/log` · mode `755`
📁 `var/log/nginx` · mode `755`
📄 `var/log/nginx/error.log` · mode `644` · 0 bytes
📄 `var/log/nginx/access.log` · mode `644` · 0 bytes
📄 `var/log/syslog.log` · mode `644` · 0 bytes
📄 `var/log/README` · mode `644` · 0 bytes
📁 `var/log/app` · mode `755`
📄 `var/log/app/app.log.1` · mode `644` · 0 bytes
📄 `var/log/app/app.log` · mode `644` · 0 bytes

## Try it

```bash
./lab.sh start count-log-files
```
