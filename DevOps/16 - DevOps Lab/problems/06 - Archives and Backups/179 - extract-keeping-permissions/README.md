# Extract and Keep Permissions

**Topic:** Archives and Backups · **Level 3** (Hard) · **Problem #179** · Full Access

Source: https://algorithmxlr8.io/solve-devops/extract-keeping-permissions

## Task

`~/downloads/tools.tar.gz` contains `tools/run.sh` with mode `750` and `tools/secret.env` with mode `600`. Extract it into `~/opt` (create it) so both files keep exactly those modes.

## Checks

Your answer passes when all of these are true:

- [ ] `opt/tools/run.sh` is `750`
- [ ] `opt/tools/secret.env` is `600`

## Hints

<details><summary>Hint 1</summary>

`tar -p` restores the permissions stored in the archive.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `downloads` · mode `755`
📄 `downloads/tools.tar.gz` · mode `644` · 183 bytes

## Notes on the starting files

- downloads/tools.tar.gz: archive (the site rebuilds it each run, so only its gzip timestamp differs)

## Try it

```bash
./lab.sh start extract-keeping-permissions
```
