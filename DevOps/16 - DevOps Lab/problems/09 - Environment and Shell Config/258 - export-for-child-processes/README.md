# Make a Variable Visible to Child Processes

**Topic:** Environment and Shell Config · **Level 2** (Medium) · **Problem #258** · Full Access

Source: https://algorithmxlr8.io/solve-devops/export-for-child-processes

## Task

`~/.bashrc` sets `REGION=ap-south-1`, but scripts started from the shell do not see it. Fix `~/.bashrc` so child processes get `REGION`. Your checks run in a fresh shell that loads `~/.bashrc`, so changing variables only in your current terminal is not enough.

## Checks

Your answer passes when all of these are true:

- [ ] Child processes see `REGION`

## Hints

<details><summary>Hint 1</summary>

A shell variable stays in the shell. `export` passes it to child processes.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `.bashrc` · mode `644` · 30 bytes

## Try it

```bash
./lab.sh start export-for-child-processes
```
