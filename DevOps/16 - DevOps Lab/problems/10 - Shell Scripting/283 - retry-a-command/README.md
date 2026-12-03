# Retry a Failing Command

**Topic:** Shell Scripting · **Level 2** (Medium) · **Problem #283** · Full Access

Source: https://algorithmxlr8.io/solve-devops/retry-a-command

## Task

Create `~/retry.sh N COMMAND...`. It runs COMMAND up to N times until it succeeds, printing `attempt K` before each try. It exits 0 as soon as the command succeeds, or 1 after N failed attempts.

## Checks

Your answer passes when all of these are true:

- [ ] `retry.sh` is executable
- [ ] A command that succeeds on the 3rd try: 3 attempts, exit 0
- [ ] A command that always fails: N attempts, exit 1

## Hints

<details><summary>Hint 1</summary>

`shift` drops the first argument so `"$@"` is the command to run.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `flaky.sh` · mode `755` · 102 bytes

## Try it

```bash
./lab.sh start retry-a-command
```
