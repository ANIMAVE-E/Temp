# Extract an Archive

**Topic:** Archives and Backups · **Level 1** (Easy) · **Problem #152** · Full Access

Source: https://algorithmxlr8.io/solve-devops/extract-a-release

## Task

Extract `~/downloads/release.tar.gz` into `~/opt` (create it), so that `~/opt/release/bin/app` exists.

## Checks

Your answer passes when all of these are true:

- [ ] `opt/release/bin/app` exists
- [ ] `opt/release/config/app.conf` exists

## Hints

<details><summary>Hint 1</summary>

`tar xzf ARCHIVE -C DIR` extracts into DIR.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `downloads` · mode `755`
📄 `downloads/release.tar.gz` · mode `644` · 267 bytes

## Notes on the starting files

- downloads/release.tar.gz: archive (the site rebuilds it each run, so only its gzip timestamp differs)

## Try it

```bash
./lab.sh start extract-a-release
```
