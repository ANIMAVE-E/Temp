# Print a Default Message

**Topic:** Shell Scripting · **Level 1** (Easy) · **Problem #280** · Full Access

Source: https://algorithmxlr8.io/solve-devops/default-message

## Task

Create `~/say.sh` that prints all of its arguments joined by spaces, or `nothing to say` when it gets no arguments.

## Checks

Your answer passes when all of these are true:

- [ ] `say.sh` is executable
- [ ] `./say.sh deploy done` prints `deploy done`
- [ ] `./say.sh` prints `nothing to say`

## Hints

<details><summary>Hint 1</summary>

`$*` is all arguments as one string. `$#` is how many there are.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `README.txt` · mode `644` · 15 bytes

## Try it

```bash
./lab.sh start default-message
```
