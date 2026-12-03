# Uppercase the Input

**Topic:** Shell Scripting · **Level 1** (Easy) · **Problem #276** · Full Access

Source: https://algorithmxlr8.io/solve-devops/uppercase-argument

## Task

Create `~/upper.sh TEXT` that prints TEXT in uppercase. `./upper.sh prod-db` prints `PROD-DB`.

## Checks

Your answer passes when all of these are true:

- [ ] `upper.sh` is executable
- [ ] `./upper.sh prod-db` prints `PROD-DB`
- [ ] `./upper.sh ap-south-1` prints `AP-SOUTH-1`

## Hints

<details><summary>Hint 1</summary>

Bash can uppercase a variable with `${var^^}`. `tr 'a-z' 'A-Z'` works too.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `README.txt` · mode `644` · 17 bytes

## Try it

```bash
./lab.sh start uppercase-argument
```
