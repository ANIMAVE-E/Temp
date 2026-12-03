# Find Files Changed in the Last 2 Days

**Topic:** Find and Bulk Operations · **Level 1** (Easy) · **Problem #127** · Full Access

Source: https://algorithmxlr8.io/solve-devops/find-recently-modified

## Task

List every file under `~/reports` that was modified less than 2 days ago, as paths relative to your home, sorted, in `~/recent.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `recent.txt` lists the 2 recent files

## Hints

<details><summary>Hint 1</summary>

`find -mtime -N` matches files modified less than N days ago.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `reports` · mode `755`
📄 `reports/last-week.csv` · mode `644` · 0 bytes
📄 `reports/today.csv` · mode `644` · 0 bytes
📄 `reports/august.csv` · mode `644` · 0 bytes
📄 `reports/yesterday.csv` · mode `644` · 0 bytes

## Try it

```bash
./lab.sh start find-recently-modified
```
