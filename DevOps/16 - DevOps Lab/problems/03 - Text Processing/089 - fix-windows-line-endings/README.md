# Fix Windows Line Endings

**Topic:** Text Processing · **Level 3** (Hard) · **Problem #89** · Full Access

Source: https://algorithmxlr8.io/solve-devops/fix-windows-line-endings

## Task

`~/scripts/deploy.sh` was edited on Windows, so every line ends with a carriage return (`\r`) and bash fails with errors like `$'\r': command not found`. Convert the file to Unix line endings in place.

## Checks

Your answer passes when all of these are true:

- [ ] No carriage return is left in the file
- [ ] The script lines are intact

## Hints

<details><summary>Hint 1</summary>

`cat -A file` shows a carriage return as `^M` at the end of the line.

</details>

<details><summary>Hint 2</summary>

`sed 's/\r$//'` or `tr -d '\r'` removes it.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `scripts` · mode `755`
📄 `scripts/deploy.sh` · mode `644` · 37 bytes

## Try it

```bash
./lab.sh start fix-windows-line-endings
```
