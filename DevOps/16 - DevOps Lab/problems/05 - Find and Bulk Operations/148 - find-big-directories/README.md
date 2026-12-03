# Find Directories Over 1 MB

**Topic:** Find and Bulk Operations · **Level 3** (Hard) · **Problem #148** · Full Access

Source: https://algorithmxlr8.io/solve-devops/find-big-directories

## Task

Which subdirectories directly inside `~/data` use more than 1 MiB (1024 KiB) of disk in total? Write their paths relative to your home, sorted, to `~/big-dirs.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `big-dirs.txt` lists the 2 big directories

## Hints

<details><summary>Hint 1</summary>

`du -sk DIR` prints a directory's total size in KiB.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `data` · mode `755`
📁 `data/tmp` · mode `755`
📄 `data/tmp/x` · mode `644` · 1000 bytes
📁 `data/images` · mode `755`
📄 `data/images/a.bin` · mode `644` · 1500000 bytes
📄 `data/images/b.bin` · mode `644` · 900000 bytes
📁 `data/logs` · mode `755`
📄 `data/logs/app.log` · mode `644` · 300000 bytes
📁 `data/cache` · mode `755`
📄 `data/cache/blob` · mode `644` · 2000000 bytes

## Try it

```bash
./lab.sh start find-big-directories
```
