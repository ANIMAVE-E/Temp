# Read a Compressed File Without Extracting

**Topic:** Archives and Backups · **Level 1** (Easy) · **Problem #158** · Full Access

Source: https://algorithmxlr8.io/solve-devops/read-compressed-without-extracting

## Task

Save the first 3 lines of `~/logs/app.log.gz` to `~/head.txt` without creating an uncompressed copy on disk.

## Checks

Your answer passes when all of these are true:

- [ ] `head.txt` has the first 3 lines
- [ ] No uncompressed copy was left

## Hints

<details><summary>Hint 1</summary>

`zcat` prints a gzip file's content to the screen.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/app.log.gz` · mode `644` · 213 bytes

## Try it

```bash
./lab.sh start read-compressed-without-extracting
```
