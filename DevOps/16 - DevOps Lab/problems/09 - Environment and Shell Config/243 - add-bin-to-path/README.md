# Add a Directory to PATH

**Topic:** Environment and Shell Config · **Level 1** (Easy) · **Problem #243** · Full Access

Source: https://algorithmxlr8.io/solve-devops/add-bin-to-path

## Task

Create `~/bin` and add it to `PATH` in `~/.bashrc` so scripts you put there can be run by name. Your checks run in a fresh shell that loads `~/.bashrc`, so changing variables only in your current terminal is not enough.

## Checks

Your answer passes when all of these are true:

- [ ] `~/bin` exists
- [ ] `PATH` contains `~/bin` after loading `.bashrc`

## Hints

<details><summary>Hint 1</summary>

Single-quote the line you append so `$HOME` and `$PATH` are expanded when `.bashrc` runs, not now.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `.bashrc` · mode `644` · 32 bytes

## Try it

```bash
./lab.sh start add-bin-to-path
```
