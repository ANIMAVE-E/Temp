# Find Files Larger Than 1 MB

**Topic:** Find and Bulk Operations · **Level 1** (Easy) · **Problem #122** · Full Access

Source: https://algorithmxlr8.io/solve-devops/find-files-over-1mb

## Task

Which files under `~/data` are larger than 1 MiB? Write their paths relative to your home, sorted, to `~/large.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `large.txt` lists the 2 large files, sorted

## Hints

<details><summary>Hint 1</summary>

`find -size +1M` matches files bigger than 1 MiB.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `data` · mode `755`
📁 `data/raw` · mode `755`
📄 `data/raw/small.bin` · mode `644` · 921600 bytes
📄 `data/raw/dump.bin` · mode `644` · 2097152 bytes
📁 `data/processed` · mode `755`
📄 `data/processed/table.parquet` · mode `644` · 1572864 bytes
📄 `data/processed/meta.json` · mode `644` · 10240 bytes

## Try it

```bash
./lab.sh start find-files-over-1mb
```
