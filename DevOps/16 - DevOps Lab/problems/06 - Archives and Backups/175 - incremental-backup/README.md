# Back Up Only Changed Files

**Topic:** Archives and Backups · **Level 3** (Hard) · **Problem #175** · Full Access

Source: https://algorithmxlr8.io/solve-devops/incremental-backup

## Task

The last backup ran when `~/backups/.last-run` was touched. Create `~/backups/incremental.tar.gz` containing only the files under `~/data` that were modified after that marker.

## Checks

Your answer passes when all of these are true:

- [ ] The archive holds exactly the 2 changed files

## Hints

<details><summary>Hint 1</summary>

Build the list with `find -newer`, then feed it to `tar -T`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `data` · mode `755`
📁 `data/orders` · mode `755`
📄 `data/orders/3.json` · mode `644` · 0 bytes
📄 `data/orders/2.json` · mode `644` · 0 bytes
📄 `data/orders/1.json` · mode `644` · 0 bytes
📁 `data/users` · mode `755`
📄 `data/users/b.json` · mode `644` · 0 bytes
📄 `data/users/a.json` · mode `644` · 0 bytes
📁 `backups` · mode `755`
📄 `backups/.last-run` · mode `644` · 0 bytes

## Try it

```bash
./lab.sh start incremental-backup
```
