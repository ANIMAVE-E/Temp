# Count Lines in a File

**Topic:** Shell Scripting · **Level 1** (Easy) · **Problem #278** · Full Access

Source: https://algorithmxlr8.io/solve-devops/line-count-script

## Task

Create `~/lines.sh FILE` that prints only the number of lines in FILE (no file name).

## Checks

Your answer passes when all of these are true:

- [ ] `lines.sh` is executable
- [ ] `./lines.sh data/a.txt` prints `12`
- [ ] `./lines.sh data/b.txt` prints `300`

## Hints

<details><summary>Hint 1</summary>

`wc -l < FILE` prints the count without the name.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `data` · mode `755`
📄 `data/a.txt` · mode `644` · 27 bytes
📄 `data/b.txt` · mode `644` · 1092 bytes

## Try it

```bash
./lab.sh start line-count-script
```
