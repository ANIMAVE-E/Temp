# Extract Without the Top-Level Folder

**Topic:** Archives and Backups · **Level 2** (Medium) · **Problem #165** · Full Access

Source: https://algorithmxlr8.io/solve-devops/extract-without-top-folder

## Task

`~/downloads/app-1.2.0.tar.gz` wraps everything in an `app-1.2.0/` folder. Extract it into `~/opt/app` (create it) so the folder level is dropped: `~/opt/app/bin/app` must exist, not `~/opt/app/app-1.2.0/bin/app`.

## Checks

Your answer passes when all of these are true:

- [ ] `opt/app/bin/app` and `opt/app/VERSION` exist
- [ ] There is no `opt/app/app-1.2.0` folder

## Hints

<details><summary>Hint 1</summary>

`tar --strip-components=1` drops the first folder of every path.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `downloads` · mode `755`
📄 `downloads/app-1.2.0.tar.gz` · mode `644` · 241 bytes

## Notes on the starting files

- downloads/app-1.2.0.tar.gz: archive (the site rebuilds it each run, so only its gzip timestamp differs)

## Try it

```bash
./lab.sh start extract-without-top-folder
```
