# Extract One File from an Archive

**Topic:** Archives and Backups · **Level 2** (Medium) · **Problem #162** · Full Access

Source: https://algorithmxlr8.io/solve-devops/extract-one-file

## Task

You only need the config from `~/downloads/release.tar.gz`. Extract just `release/config/app.conf` into `~/restore` (create it), so `~/restore/release/config/app.conf` exists and nothing else is extracted.

## Checks

Your answer passes when all of these are true:

- [ ] `restore/release/config/app.conf` exists
- [ ] Nothing else was extracted

## Hints

<details><summary>Hint 1</summary>

Name the member you want after the archive in the `tar x` command.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `downloads` · mode `755`
📄 `downloads/release.tar.gz` · mode `644` · 267 bytes

## Notes on the starting files

- downloads/release.tar.gz: archive (the site rebuilds it each run, so only its gzip timestamp differs)

## Try it

```bash
./lab.sh start extract-one-file
```
