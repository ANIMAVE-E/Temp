# List Files That Changed Between Two Backups

**Topic:** Archives and Backups · **Level 3** (Hard) · **Problem #180** · Full Access

Source: https://algorithmxlr8.io/solve-devops/changed-between-backups

## Task

`~/backups/mon.tar.gz` and `~/backups/tue.tar.gz` are two backups of the same `site` directory. Write the paths (like `site/index.html`) of every file that exists in both backups but has different content, sorted, to `~/changed.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `changed.txt` lists the 2 changed files

## Hints

<details><summary>Hint 1</summary>

Extract each backup into its own temporary directory.

</details>

<details><summary>Hint 2</summary>

`diff -rq` prints `Files A and B differ` for every changed file.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `backups` · mode `755`
📄 `backups/tue.tar.gz` · mode `644` · 247 bytes
📄 `backups/mon.tar.gz` · mode `644` · 220 bytes

## Notes on the starting files

- backups/tue.tar.gz: archive (the site rebuilds it each run, so only its gzip timestamp differs)
- backups/mon.tar.gz: archive (the site rebuilds it each run, so only its gzip timestamp differs)

## Try it

```bash
./lab.sh start changed-between-backups
```
