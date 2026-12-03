# Make a Script Fail Fast

**Topic:** Shell Scripting · **Level 3** (Hard) · **Problem #294** · Full Access

Source: https://algorithmxlr8.io/solve-devops/fail-fast-pipeline

## Task

`~/pipeline.sh` runs three steps. Step 2 fails, but the script keeps going, creates `step3.done` and exits 0, so CI marks the build green. Fix the script so it stops at the first failing command, including a failure inside a pipe, and exits non-zero without creating `step3.done`.

## Checks

Your answer passes when all of these are true:

- [ ] `./pipeline.sh` exits non-zero
- [ ] `step3.done` is not created
- [ ] Step 1 still runs

## Hints

<details><summary>Hint 1</summary>

`set -e` stops on errors, but a pipeline's status is its last command unless `set -o pipefail` is on.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `pipeline.sh` · mode `755` · 108 bytes

## Try it

```bash
./lab.sh start fail-fast-pipeline
```
