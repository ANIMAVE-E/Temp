# Protect a Variable from Changes

**Topic:** Environment and Shell Config · **Level 3** (Hard) · **Problem #266** · Full Access

Source: https://algorithmxlr8.io/solve-devops/readonly-variable

## Task

Define `CLUSTER=prod-ap-south-1` in `~/.bashrc` so that any later attempt to change it in the shell fails. Your checks run in a fresh shell that loads `~/.bashrc`, so changing variables only in your current terminal is not enough.

## Checks

Your answer passes when all of these are true:

- [ ] `CLUSTER` is `prod-ap-south-1`
- [ ] Changing `CLUSTER` fails

## Hints

<details><summary>Hint 1</summary>

`readonly NAME=value` makes a variable constant.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `.bashrc` · mode `644` · 32 bytes

## Try it

```bash
./lab.sh start readonly-variable
```
