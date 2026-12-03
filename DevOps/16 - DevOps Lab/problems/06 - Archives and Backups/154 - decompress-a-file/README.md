# Decompress a gzip File

**Topic:** Archives and Backups · **Level 1** (Easy) · **Problem #154** · Full Access

Source: https://algorithmxlr8.io/solve-devops/decompress-a-file

## Task

A partner sent `~/data/export.csv.gz`. Decompress it so `~/data/export.csv` exists.

## Checks

Your answer passes when all of these are true:

- [ ] `data/export.csv` exists with the right content

## Hints

<details><summary>Hint 1</summary>

`gunzip` (or `gzip -d`) reverses `gzip`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `data` · mode `755`
📄 `data/export.csv.gz` · mode `644` · 55 bytes

## Try it

```bash
./lab.sh start decompress-a-file
```
