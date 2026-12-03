# Validate Required Environment Variables

**Topic:** Environment and Shell Config · **Level 3** (Hard) · **Problem #262** · Full Access

Source: https://algorithmxlr8.io/solve-devops/validate-required-env

## Task

Create an executable script `~/bin/check-env` for CI. It must check `DB_HOST`, `DB_USER` and `DB_PASS` in that order. For each one that is unset or empty it prints `missing: NAME` on its own line, and then exits with code 1. If all three are set it prints `ok` and exits with code 0.

## Checks

Your answer passes when all of these are true:

- [ ] All set: prints `ok` and exits 0
- [ ] Missing `DB_USER`: prints `missing: DB_USER` and exits 1
- [ ] Nothing set: lists all three in order

## Hints

<details><summary>Hint 1</summary>

`${!v}` reads the variable whose name is stored in `v`.

</details>

<details><summary>Hint 2</summary>

Remember a failure flag in a variable and exit with it at the end.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `bin` · mode `755`

## Try it

```bash
./lab.sh start validate-required-env
```
