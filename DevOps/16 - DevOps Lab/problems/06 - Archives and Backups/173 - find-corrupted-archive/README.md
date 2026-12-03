# Find the Corrupted Archive

**Topic:** Archives and Backups · **Level 3** (Hard) · **Problem #173** · Full Access

Source: https://algorithmxlr8.io/solve-devops/find-corrupted-archive

## Task

One archive in `~/backups` was truncated during upload. Find it, write its file name (for example `week-1.tar.gz`) to `~/answer.txt`, and move it into `~/backups/quarantine/`.

## Checks

Your answer passes when all of these are true:

- [ ] `answer.txt` names the broken archive
- [ ] It was moved to `backups/quarantine`
- [ ] The healthy archives stayed

## Hints

<details><summary>Hint 1</summary>

`gzip -t` tests a gzip file and fails on a damaged one.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `backups` · mode `755`
📄 `backups/week-1.tar.gz` · mode `644` · 9004 bytes
📄 `backups/week-3.tar.gz` · mode `644` · 2000 bytes
📄 `backups/week-2.tar.gz` · mode `644` · 9004 bytes
📄 `backups/week-4.tar.gz` · mode `644` · 9004 bytes

## Notes on the starting files

- backups/week-1.tar.gz: rebuilt from verified w/data.txt
- backups/week-3.tar.gz: rebuilt: first 2000 bytes of a good archive (corrupt on purpose)
- backups/week-2.tar.gz: rebuilt from verified w/data.txt
- backups/week-4.tar.gz: rebuilt from verified w/data.txt

## Try it

```bash
./lab.sh start find-corrupted-archive
```
