# Read an Environment Variable in a Script

**Topic:** Environment and Shell Config · **Level 1** (Easy) · **Problem #249** · Full Access

Source: https://algorithmxlr8.io/solve-devops/script-reads-env-variable

## Task

Create an executable script `~/greet.sh` that prints `Hello, <name>` using the `USER_NAME` environment variable. For example `USER_NAME=Asha ./greet.sh` prints `Hello, Asha`.

## Checks

Your answer passes when all of these are true:

- [ ] `greet.sh` is executable
- [ ] `USER_NAME=Asha ./greet.sh` prints `Hello, Asha`
- [ ] `USER_NAME=Dev ./greet.sh` prints `Hello, Dev`

## Hints

<details><summary>Hint 1</summary>

`NAME=value command` sets a variable only for that one command.

</details>

<details><summary>Hint 2</summary>

Make the script executable with `chmod +x`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `README.txt` · mode `644` · 17 bytes

## Try it

```bash
./lab.sh start script-reads-env-variable
```
