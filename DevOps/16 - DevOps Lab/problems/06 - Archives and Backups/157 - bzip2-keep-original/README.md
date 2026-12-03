# Compress with bzip2 and Keep the Original

**Topic:** Archives and Backups · **Level 1** (Easy) · **Problem #157** · Full Access

Source: https://algorithmxlr8.io/solve-devops/bzip2-keep-original

## Task

Create `~/data/dump.sql.bz2` from `~/data/dump.sql` using bzip2, but keep the original `dump.sql` as well.

## Checks

Your answer passes when all of these are true:

- [ ] `data/dump.sql.bz2` decompresses to the original
- [ ] `data/dump.sql` is still there

## Hints

<details><summary>Hint 1</summary>

`bzip2 -k` keeps the input file.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `data` · mode `755`
📄 `data/dump.sql` · mode `644` · 13284 bytes

## Try it

```bash
./lab.sh start bzip2-keep-original
```
