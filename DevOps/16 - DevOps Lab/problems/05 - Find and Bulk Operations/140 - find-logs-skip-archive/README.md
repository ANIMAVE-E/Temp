# Find Logs but Skip the Archive

**Topic:** Find and Bulk Operations · **Level 2** (Medium) · **Problem #140** · Full Access

Source: https://algorithmxlr8.io/solve-devops/find-logs-skip-archive

## Task

List every `.log` file under `~/var`, but do not look inside `~/var/archive` at all. Write the paths relative to your home, sorted, to `~/logs.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `logs.txt` lists the 2 live logs

## Hints

<details><summary>Hint 1</summary>

`-path DIR -prune -o ... -print` skips a whole directory tree.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `var` · mode `755`
📁 `var/web` · mode `755`
📄 `var/web/access.log` · mode `644` · 0 bytes
📁 `var/archive` · mode `755`
📄 `var/archive/old.log` · mode `644` · 0 bytes
📁 `var/archive/2025` · mode `755`
📄 `var/archive/2025/app.log` · mode `644` · 0 bytes
📁 `var/app` · mode `755`
📄 `var/app/notes.txt` · mode `644` · 0 bytes
📄 `var/app/app.log` · mode `644` · 0 bytes

## Try it

```bash
./lab.sh start find-logs-skip-archive
```
