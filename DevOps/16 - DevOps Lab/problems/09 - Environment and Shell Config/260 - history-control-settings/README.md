# Keep the History Clean

**Topic:** Environment and Shell Config · **Level 2** (Medium) · **Problem #260** · Full Access

Source: https://algorithmxlr8.io/solve-devops/history-control-settings

## Task

In `~/.bashrc`, set `HISTCONTROL=ignoreboth` (skip duplicates and commands that start with a space) and `HISTIGNORE='ls:pwd:exit'`. Your checks run in a fresh shell that loads `~/.bashrc`, so changing variables only in your current terminal is not enough.

## Checks

Your answer passes when all of these are true:

- [ ] `HISTCONTROL` and `HISTIGNORE` are set

## Hints

<details><summary>Hint 1</summary>

Quote `HISTIGNORE` so the colons stay part of the value.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `.bashrc` · mode `644` · 32 bytes

## Try it

```bash
./lab.sh start history-control-settings
```
