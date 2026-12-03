# List Every Executable File

**Topic:** Permissions · **Level 3** (Hard) · **Problem #113** · Full Access

Source: https://algorithmxlr8.io/solve-devops/list-executable-files

## Task

Audit `~/bin` and `~/tools`: list every regular file that its owner can execute. Write the paths relative to your home (for example `bin/backup.sh`), sorted, to `~/executables.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `executables.txt` lists the 3 executable files, sorted

## Hints

<details><summary>Hint 1</summary>

`find -perm -u+x` matches files with the owner execute bit set.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `bin` · mode `755`
📄 `bin/notes.md` · mode `644` · 2 bytes
📄 `bin/backup.sh` · mode `755` · 2 bytes
📁 `tools` · mode `755`
📄 `tools/run.py` · mode `664` · 2 bytes
📁 `tools/lib` · mode `755`
📄 `tools/lib/data.json` · mode `644` · 2 bytes
📄 `tools/lib/helper.sh` · mode `744` · 2 bytes
📄 `tools/deploy` · mode `755` · 2 bytes

## Try it

```bash
./lab.sh start list-executable-files
```
