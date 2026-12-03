# Read One Value from a Config

**Topic:** Text Processing · **Level 2** (Medium) · **Problem #78** · Full Access

Source: https://algorithmxlr8.io/solve-devops/read-config-value

## Task

What is the value of `max_connections` in `~/etc/db.conf`? Settings look like `key = value`. Write only the value to `~/answer.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `answer.txt` holds the value

## Hints

<details><summary>Hint 1</summary>

Match only the active line, not the commented one.

</details>

<details><summary>Hint 2</summary>

Split on ` = ` and print the second field.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `etc` · mode `755`
📄 `etc/db.conf` · mode `644` · 107 bytes

## Try it

```bash
./lab.sh start read-config-value
```
