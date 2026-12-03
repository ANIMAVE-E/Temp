# Write a loadenv Function

**Topic:** Environment and Shell Config · **Level 3** (Hard) · **Problem #263** · Full Access

Source: https://algorithmxlr8.io/solve-devops/loadenv-function

## Task

Add a function `loadenv` to `~/.bashrc` that takes a file path and exports every `KEY=value` line from it (comments allowed), so `loadenv ~/app/.env` makes the variables visible to child processes. Your checks run in a fresh shell that loads `~/.bashrc`, so changing variables only in your current terminal is not enough.

## Checks

Your answer passes when all of these are true:

- [ ] `loadenv app/.env` exports the variables

## Hints

<details><summary>Hint 1</summary>

Wrap the `source` in `set -a` and `set +a`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `app` · mode `755`
📄 `app/.env` · mode `644` · 44 bytes
📄 `.bashrc` · mode `644` · 32 bytes

## Try it

```bash
./lab.sh start loadenv-function
```
