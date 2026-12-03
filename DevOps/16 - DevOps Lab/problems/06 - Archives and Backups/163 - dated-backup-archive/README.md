# Make a Dated Backup Archive

**Topic:** Archives and Backups · **Level 2** (Medium) · **Problem #163** · Full Access

Source: https://algorithmxlr8.io/solve-devops/dated-backup-archive

## Task

Create a gzip tar archive of `~/app` named with today's date, like `~/backups/app-2026-10-07.tar.gz` (the date in `YYYY-MM-DD` form). Use the date command, not a typed date.

## Checks

Your answer passes when all of these are true:

- [ ] `backups/app-<today>.tar.gz` exists
- [ ] It contains `app/main.py`

## Hints

<details><summary>Hint 1</summary>

`date +%F` prints today's date as `YYYY-MM-DD`.

</details>

<details><summary>Hint 2</summary>

Put `$(date +%F)` inside the file name.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `app` · mode `755`
📄 `app/main.py` · mode `644` · 12 bytes
📁 `app/conf` · mode `755`
📄 `app/conf/app.yml` · mode `644` · 11 bytes

## Try it

```bash
./lab.sh start dated-backup-archive
```
