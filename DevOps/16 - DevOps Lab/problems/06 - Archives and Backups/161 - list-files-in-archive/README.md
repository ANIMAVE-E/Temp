# List Only the Files in an Archive

**Topic:** Archives and Backups · **Level 2** (Medium) · **Problem #161** · Full Access

Source: https://algorithmxlr8.io/solve-devops/list-files-in-archive

## Task

Write the list of files (not directories) inside `~/downloads/configs.tar.gz`, sorted, one per line, to `~/files.txt`. Directory entries end with `/` in a tar listing.

## Checks

Your answer passes when all of these are true:

- [ ] `files.txt` lists the 3 files, sorted

## Hints

<details><summary>Hint 1</summary>

Filter out lines ending in `/` with `grep -v '/$'`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `downloads` · mode `755`
📄 `downloads/configs.tar.gz` · mode `644` · 257 bytes

## Notes on the starting files

- downloads/configs.tar.gz: archive (the site rebuilds it each run, so only its gzip timestamp differs)

## Try it

```bash
./lab.sh start list-files-in-archive
```
