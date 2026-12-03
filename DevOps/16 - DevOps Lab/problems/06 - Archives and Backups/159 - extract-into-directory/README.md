# Extract into a Specific Directory

**Topic:** Archives and Backups · **Level 1** (Easy) · **Problem #159** · Full Access

Source: https://algorithmxlr8.io/solve-devops/extract-into-directory

## Task

`~/downloads/site.tar.gz` holds website files at its top level (for example `index.html`). Extract it into a new directory `~/www`.

## Checks

Your answer passes when all of these are true:

- [ ] `www/index.html` and `www/css/main.css` exist

## Hints

<details><summary>Hint 1</summary>

The target directory must exist before `tar -C` can extract into it.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `downloads` · mode `755`
📄 `downloads/site.tar.gz` · mode `644` · 210 bytes

## Notes on the starting files

- downloads/site.tar.gz: archive (the site rebuilds it each run, so only its gzip timestamp differs)

## Try it

```bash
./lab.sh start extract-into-directory
```
