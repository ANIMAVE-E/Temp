# Print a Usage Message

**Topic:** Shell Scripting · **Level 2** (Medium) · **Problem #285** · Full Access

Source: https://algorithmxlr8.io/solve-devops/usage-message

## Task

Create `~/deploy-to.sh ENV`. ENV must be `dev`, `staging` or `prod`, and then it prints `deploying to ENV`. With a missing or wrong argument it prints `usage: deploy-to.sh <dev|staging|prod>` to standard error and exits with code 2.

## Checks

Your answer passes when all of these are true:

- [ ] `deploy-to.sh` is executable
- [ ] `./deploy-to.sh staging` prints `deploying to staging`
- [ ] A wrong environment prints the usage to stderr and exits 2
- [ ] No argument also exits 2

## Hints

<details><summary>Hint 1</summary>

`>&2` sends output to standard error.

</details>

<details><summary>Hint 2</summary>

A `case` statement handles the allowed values neatly.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `README.txt` · mode `644` · 21 bytes

## Try it

```bash
./lab.sh start usage-message
```
