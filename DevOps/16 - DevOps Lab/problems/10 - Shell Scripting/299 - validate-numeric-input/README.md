# Validate Numeric Input

**Topic:** Shell Scripting · **Level 3** (Hard) · **Problem #299** · Full Access

Source: https://algorithmxlr8.io/solve-devops/validate-numeric-input

## Task

Create `~/scale.sh REPLICAS`. REPLICAS must be a whole number from 1 to 10. If it is valid, print `scaling to REPLICAS`. Otherwise print `invalid replica count: <value>` to standard error and exit with code 2.

## Checks

Your answer passes when all of these are true:

- [ ] `scale.sh` is executable
- [ ] `./scale.sh 4` prints `scaling to 4`
- [ ] `./scale.sh 11` is rejected with exit 2
- [ ] `./scale.sh abc` and `./scale.sh 0` are rejected

## Hints

<details><summary>Hint 1</summary>

`[[ $x =~ ^[0-9]+$ ]]` checks that a value is all digits before you do arithmetic with it.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `README.txt` · mode `644` · 17 bytes

## Try it

```bash
./lab.sh start validate-numeric-input
```
