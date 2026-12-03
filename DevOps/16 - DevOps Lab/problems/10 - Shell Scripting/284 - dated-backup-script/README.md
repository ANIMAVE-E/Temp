# Write a Backup Script

**Topic:** Shell Scripting · **Level 2** (Medium) · **Problem #284** · Full Access

Source: https://algorithmxlr8.io/solve-devops/dated-backup-script

## Task

Create `~/backup.sh SRC DEST` that creates `DEST/<name of SRC>-YYYY-MM-DD.tar.gz` (today's date) containing SRC, creates DEST if needed, and prints the path of the archive it made.

## Checks

Your answer passes when all of these are true:

- [ ] `backup.sh` is executable
- [ ] `./backup.sh app backups` prints the archive path
- [ ] The archive contains `app/main.py`

## Hints

<details><summary>Hint 1</summary>

`basename` gives the last part of a path.

</details>

<details><summary>Hint 2</summary>

Build the file name in a variable, then use it in `tar` and `echo`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `app` · mode `755`
📄 `app/main.py` · mode `644` · 12 bytes
📁 `app/conf` · mode `755`
📄 `app/conf/app.yml` · mode `644` · 11 bytes

## Try it

```bash
./lab.sh start dated-backup-script
```
