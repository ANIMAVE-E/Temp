# List What an Archive Contains

**Topic:** Archives and Backups · **Level 1** (Easy) · **Problem #155** · Full Access

Source: https://algorithmxlr8.io/solve-devops/list-archive-contents

## Task

Without extracting it, write the full listing of `~/downloads/configs.tar.gz`, exactly as `tar` prints it, to `~/contents.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `contents.txt` matches the archive listing

## Hints

<details><summary>Hint 1</summary>

`tar t` lists an archive's contents.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `downloads` · mode `755`
📄 `downloads/configs.tar.gz` · mode `644` · 257 bytes

## Notes on the starting files

- downloads/configs.tar.gz: archive (the site rebuilds it each run, so only its gzip timestamp differs)

## Try it

```bash
./lab.sh start list-archive-contents
```
