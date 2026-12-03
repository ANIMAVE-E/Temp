# Export a Function to Subshells

**Topic:** Environment and Shell Config · **Level 3** (Hard) · **Problem #265** · Full Access

Source: https://algorithmxlr8.io/solve-devops/export-a-function

## Task

Define a function `greet` in `~/.bashrc` that prints `hello`, and make it available to child bash processes, so `bash -c greet` prints `hello`. Your checks run in a fresh shell that loads `~/.bashrc`, so changing variables only in your current terminal is not enough.

## Checks

Your answer passes when all of these are true:

- [ ] `bash -c greet` prints `hello`

## Hints

<details><summary>Hint 1</summary>

Functions are not exported by default. `export -f NAME` exports one.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `.bashrc` · mode `644` · 32 bytes

## Try it

```bash
./lab.sh start export-a-function
```
