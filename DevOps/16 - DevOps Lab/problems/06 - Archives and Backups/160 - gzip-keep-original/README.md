# Make a gzip Copy and Keep the Original

**Topic:** Archives and Backups · **Level 1** (Easy) · **Problem #160** · Full Access

Source: https://algorithmxlr8.io/solve-devops/gzip-keep-original

## Task

Create `~/config.yml.gz` from `~/config.yml` but keep `~/config.yml` in place.

## Checks

Your answer passes when all of these are true:

- [ ] `config.yml.gz` decompresses to the original
- [ ] `config.yml` is still there

## Hints

<details><summary>Hint 1</summary>

`gzip -k` keeps the input file. On older systems, `gzip -c file > file.gz` does the same.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `config.yml` · mode `644` · 22 bytes

## Try it

```bash
./lab.sh start gzip-keep-original
```
