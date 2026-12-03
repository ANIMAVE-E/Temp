# Write a Permission Report

**Topic:** Permissions · **Level 2** (Medium) · **Problem #109** · Full Access

Source: https://algorithmxlr8.io/solve-devops/permission-report

## Task

For every file in `~/bin`, write a line `<octal mode> <file name>` (for example `755 backup.sh`) to `~/perms.txt`, sorted by file name.

## Checks

Your answer passes when all of these are true:

- [ ] `perms.txt` lists mode and name for each file

## Hints

<details><summary>Hint 1</summary>

`stat -c '%a %n'` prints the octal mode and the name.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `bin` · mode `755`
📄 `bin/notes.md` · mode `644` · 2 bytes
📄 `bin/backup.sh` · mode `755` · 2 bytes
📄 `bin/cleanup.sh` · mode `700` · 2 bytes
📄 `bin/deploy.sh` · mode `750` · 2 bytes

## Try it

```bash
./lab.sh start permission-report
```
