# Write a Shell Function

**Topic:** Environment and Shell Config · **Level 2** (Medium) · **Problem #253** · Full Access

Source: https://algorithmxlr8.io/solve-devops/mkcd-shell-function

## Task

Add a function `mkcd` to `~/.bashrc` that creates a directory (including parents) and changes into it, so `mkcd /tmp/a/b` leaves you in `/tmp/a/b`. Your checks run in a fresh shell that loads `~/.bashrc`, so changing variables only in your current terminal is not enough.

## Checks

Your answer passes when all of these are true:

- [ ] `mkcd /tmp/x/y/z` creates the path and moves into it

## Hints

<details><summary>Hint 1</summary>

A function runs in the current shell, so its `cd` sticks. A script would not.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `.bashrc` · mode `644` · 32 bytes

## Try it

```bash
./lab.sh start mkcd-shell-function
```
