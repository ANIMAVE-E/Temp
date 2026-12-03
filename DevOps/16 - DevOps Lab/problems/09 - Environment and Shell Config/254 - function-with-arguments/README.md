# A Function That Takes Arguments

**Topic:** Environment and Shell Config · **Level 2** (Medium) · **Problem #254** · Full Access

Source: https://algorithmxlr8.io/solve-devops/function-with-arguments

## Task

Add a function `logs` to `~/.bashrc` that prints the last N lines of `~/logs/app.log`, where N is its first argument. `logs 5` prints the last 5 lines. Your checks run in a fresh shell that loads `~/.bashrc`, so changing variables only in your current terminal is not enough.

## Checks

Your answer passes when all of these are true:

- [ ] `logs 3` prints the last 3 lines
- [ ] `logs 1` prints the last line

## Hints

<details><summary>Hint 1</summary>

Inside a function, `$1` is the first argument.

</details>

<details><summary>Hint 2</summary>

Use `$HOME` so it works from any directory.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/app.log` · mode `644` · 391 bytes
📄 `.bashrc` · mode `644` · 32 bytes

## Try it

```bash
./lab.sh start function-with-arguments
```
