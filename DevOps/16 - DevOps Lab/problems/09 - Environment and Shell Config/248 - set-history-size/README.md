# Keep a Longer Command History

**Topic:** Environment and Shell Config · **Level 1** (Easy) · **Problem #248** · Full Access

Source: https://algorithmxlr8.io/solve-devops/set-history-size

## Task

Configure `~/.bashrc` so the shell keeps 5000 commands in memory (`HISTSIZE=5000`) and 10000 in the history file (`HISTFILESIZE=10000`). Your checks run in a fresh shell that loads `~/.bashrc`, so changing variables only in your current terminal is not enough.

## Checks

Your answer passes when all of these are true:

- [ ] `HISTSIZE` is 5000 and `HISTFILESIZE` is 10000

## Hints

<details><summary>Hint 1</summary>

Both are plain shell variables set in `.bashrc`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `.bashrc` · mode `644` · 32 bytes

## Try it

```bash
./lab.sh start set-history-size
```
