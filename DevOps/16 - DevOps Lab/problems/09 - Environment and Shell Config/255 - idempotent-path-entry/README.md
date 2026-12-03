# Add to PATH Only Once

**Topic:** Environment and Shell Config · **Level 2** (Medium) · **Problem #255** · Full Access

Source: https://algorithmxlr8.io/solve-devops/idempotent-path-entry

## Task

Loading `~/.bashrc` twice currently adds `~/bin` to `PATH` twice. Change `~/.bashrc` so `~/bin` is added only when it is not already in `PATH`. Your checks run in a fresh shell that loads `~/.bashrc`, so changing variables only in your current terminal is not enough.

## Checks

Your answer passes when all of these are true:

- [ ] After loading `.bashrc` twice, `~/bin` is in `PATH` exactly once

## Hints

<details><summary>Hint 1</summary>

Wrap `PATH` in colons and test with `case ":$PATH:" in *":$HOME/bin:"*)`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `.bashrc` · mode `644` · 42 bytes

## Try it

```bash
./lab.sh start idempotent-path-entry
```
