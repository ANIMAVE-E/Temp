# Find Files Missing from a Backup

**Topic:** Archives and Backups · **Level 2** (Medium) · **Problem #166** · Full Access

Source: https://algorithmxlr8.io/solve-devops/files-missing-from-backup

## Task

`~/backups/data.tar.gz` was made last night from `~/data`. New files were added since. List the files in `~/data` that are not in the backup, as paths like `data/new.csv`, sorted, in `~/missing.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `missing.txt` lists the 2 new files

## Hints

<details><summary>Hint 1</summary>

Make two sorted lists, one from `tar t` and one from `find`, then compare them with `comm`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `data` · mode `755`
📄 `data/users.csv` · mode `644` · 2 bytes
📄 `data/orders.csv` · mode `644` · 2 bytes
📁 `data/2026` · mode `755`
📄 `data/2026/oct.csv` · mode `644` · 2 bytes
📄 `data/2026/sep.csv` · mode `644` · 2 bytes
📄 `data/refunds.csv` · mode `644` · 2 bytes
📁 `backups` · mode `755`
📄 `backups/data.tar.gz` · mode `644` · 203 bytes

## Notes on the starting files

- backups/data.tar.gz: archive (the site rebuilds it each run, so only its gzip timestamp differs)

## Try it

```bash
./lab.sh start files-missing-from-backup
```
