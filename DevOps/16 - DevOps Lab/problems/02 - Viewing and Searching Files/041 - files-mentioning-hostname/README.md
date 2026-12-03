# Find Configs That Mention a Host

**Topic:** Viewing and Searching Files · **Level 2** (Medium) · **Problem #41** · Full Access

Source: https://algorithmxlr8.io/solve-devops/files-mentioning-hostname

## Task

The database host `db.internal` is being renamed. List every file under `~/configs` (at any depth) that contains `db.internal`. Write the paths relative to your home directory (for example `configs/app/database.yml`), one per line, sorted, to `~/matches.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `matches.txt` lists the 3 files, sorted

## Hints

<details><summary>Hint 1</summary>

`grep -r` searches every file under a directory.

</details>

<details><summary>Hint 2</summary>

Combine `-r` with `-l` to print file names only.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `configs` · mode `755`
📁 `configs/worker` · mode `755`
📄 `configs/worker/queue.ini` · mode `644` · 23 bytes
📄 `configs/worker/settings.ini` · mode `644` · 36 bytes
📄 `configs/README.md` · mode `644` · 32 bytes
📁 `configs/app` · mode `755`
📄 `configs/app/database.yml` · mode `644` · 29 bytes
📄 `configs/app/cache.yml` · mode `644` · 21 bytes
📁 `configs/legacy` · mode `755`
📄 `configs/legacy/old.env` · mode `644` · 26 bytes

## Try it

```bash
./lab.sh start files-mentioning-hostname
```
