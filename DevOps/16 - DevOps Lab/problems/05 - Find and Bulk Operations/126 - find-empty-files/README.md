# Find Empty Files

**Topic:** Find and Bulk Operations · **Level 1** (Easy) · **Problem #126** · Full Access

Source: https://algorithmxlr8.io/solve-devops/find-empty-files

## Task

A log rotation bug left empty files behind. List every empty file under `~/logs`, as paths relative to your home, sorted, in `~/empty.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `empty.txt` lists the 3 empty files

## Hints

<details><summary>Hint 1</summary>

`find -empty` matches empty files and empty directories.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📁 `logs/web` · mode `755`
📄 `logs/web/rotated-2.log` · mode `644` · 0 bytes
📄 `logs/web/today.log` · mode `644` · 5 bytes
📄 `logs/web/rotated-1.log` · mode `644` · 0 bytes
📁 `logs/app` · mode `755`
📄 `logs/app/today.log` · mode `644` · 5 bytes
📄 `logs/app/rotated-1.log` · mode `644` · 0 bytes

## Try it

```bash
./lab.sh start find-empty-files
```
