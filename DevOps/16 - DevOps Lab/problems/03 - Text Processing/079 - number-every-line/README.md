# Number Every Line

**Topic:** Text Processing · **Level 2** (Medium) · **Problem #79** · Full Access

Source: https://algorithmxlr8.io/solve-devops/number-every-line

## Task

Write `~/todo.txt` to `~/numbered.txt` with each line prefixed by its line number, a colon and a space, like `1: renew TLS cert`.

## Checks

Your answer passes when all of these are true:

- [ ] `numbered.txt` has `N: line` on every line

## Hints

<details><summary>Hint 1</summary>

In `awk`, `NR` is the line number and `$0` is the whole line.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `todo.txt` · mode `644` · 67 bytes

## Try it

```bash
./lab.sh start number-every-line
```
