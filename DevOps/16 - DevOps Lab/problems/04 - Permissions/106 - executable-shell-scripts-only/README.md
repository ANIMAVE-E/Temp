# Make Only Shell Scripts Executable

**Topic:** Permissions · **Level 2** (Medium) · **Problem #106** · Full Access

Source: https://algorithmxlr8.io/solve-devops/executable-shell-scripts-only

## Task

`~/tools` mixes shell scripts, Python files and notes, all with mode `644`. Add owner execute to every `.sh` file only. Every other file must stay `644`.

## Checks

Your answer passes when all of these are true:

- [ ] The 3 `.sh` files are `744`
- [ ] `migrate.py` and `notes.txt` are still `644`

## Hints

<details><summary>Hint 1</summary>

A glob like `tools/*.sh` limits `chmod` to shell scripts.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `tools` · mode `755`
📄 `tools/notes.txt` · mode `644` · 2 bytes
📄 `tools/rollback.sh` · mode `644` · 2 bytes
📄 `tools/cleanup.sh` · mode `644` · 2 bytes
📄 `tools/migrate.py` · mode `644` · 2 bytes
📄 `tools/deploy.sh` · mode `644` · 2 bytes

## Try it

```bash
./lab.sh start executable-shell-scripts-only
```
