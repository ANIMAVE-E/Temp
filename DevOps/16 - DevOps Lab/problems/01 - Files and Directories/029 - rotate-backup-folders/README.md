# Rotate Numbered Backup Folders

**Topic:** Files and Directories · **Level 3** (Hard) · **Problem #29** · Full Access

Source: https://algorithmxlr8.io/solve-devops/rotate-backup-folders

## Task

Three generations of backups are kept in `~/backups/backup.1` (newest), `backup.2` and `backup.3` (oldest). Rotate them to make room for a new backup:

1. Delete `backup.3`.
2. Rename `backup.2` to `backup.3` and `backup.1` to `backup.2`.
3. Copy `~/data` to `~/backups/backup.1`.

## Checks

Your answer passes when all of these are true:

- [ ] `backup.1` is a fresh copy of `data`
- [ ] `backup.2` holds the previous newest backup
- [ ] `backup.3` holds the previous middle backup
- [ ] The oldest backup is gone and only 3 remain

## Hints

<details><summary>Hint 1</summary>

Rotate from the oldest to the newest so you never overwrite a folder you still need.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `data` · mode `755`
📄 `data/table.csv` · mode `644` · 5 bytes
📄 `data/MARK` · mode `644` · 6 bytes
📁 `backups` · mode `755`
📁 `backups/backup.2` · mode `755`
📄 `backups/backup.2/MARK` · mode `644` · 5 bytes
📁 `backups/backup.1` · mode `755`
📄 `backups/backup.1/MARK` · mode `644` · 5 bytes
📁 `backups/backup.3` · mode `755`
📄 `backups/backup.3/MARK` · mode `644` · 5 bytes

## Try it

```bash
./lab.sh start rotate-backup-folders
```
