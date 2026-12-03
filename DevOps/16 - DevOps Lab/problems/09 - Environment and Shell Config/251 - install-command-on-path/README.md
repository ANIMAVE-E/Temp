# Install a Command into Your PATH

**Topic:** Environment and Shell Config · **Level 2** (Medium) · **Problem #251** · Full Access

Source: https://algorithmxlr8.io/solve-devops/install-command-on-path

## Task

`~/tools/greet.sh` prints `Hello`. Make it runnable from anywhere as the command `greet`: put it in `~/bin/greet`, make it executable and add `~/bin` to `PATH` in `~/.bashrc`. Your checks run in a fresh shell that loads `~/.bashrc`, so changing variables only in your current terminal is not enough.

## Checks

Your answer passes when all of these are true:

- [ ] `bin/greet` is executable
- [ ] `greet` runs by name after loading `.bashrc`

## Hints

<details><summary>Hint 1</summary>

A command name works without a path when its directory is in `PATH`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `tools` · mode `755`
📄 `tools/greet.sh` · mode `644` · 23 bytes
📄 `.bashrc` · mode `644` · 32 bytes

## Try it

```bash
./lab.sh start install-command-on-path
```
