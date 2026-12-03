# Split a Large Archive into Parts

**Topic:** Archives and Backups · **Level 3** (Hard) · **Problem #177** · Full Access

Source: https://algorithmxlr8.io/solve-devops/split-large-archive

## Task

An upload limit is 100 KB per file. Split `~/backups/data.tar.gz` into parts of at most 100 KiB named `~/backups/data.tar.gz.part-aa`, `data.tar.gz.part-ab` and so on. Keep the original. Joining the parts back in order must give the original file.

## Checks

Your answer passes when all of these are true:

- [ ] There are at least 2 parts
- [ ] No part is bigger than 100 KiB
- [ ] Joining the parts gives the original

## Hints

<details><summary>Hint 1</summary>

`split -b SIZE FILE PREFIX` cuts a file into pieces named PREFIXaa, PREFIXab and so on.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `backups` · mode `755`
📄 `backups/data.tar.gz` · mode `644` · 350312 bytes

## Notes on the starting files

- backups/data.tar.gz: rebuilt: d/blob is 350000 random bytes, as on the site

## Try it

```bash
./lab.sh start split-large-archive
```
