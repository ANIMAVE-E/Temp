# Make a Script Executable

**Topic:** Permissions · **Level 1** (Easy) · **Problem #91** · Full Access

Source: https://algorithmxlr8.io/solve-devops/make-script-executable

## Task

Running `./scripts/deploy.sh` fails with `Permission denied`. Make `~/scripts/deploy.sh` executable so it can be run directly.

## Checks

Your answer passes when all of these are true:

- [ ] `scripts/deploy.sh` is executable
- [ ] `./scripts/deploy.sh` runs and prints `deploying`

## Hints

<details><summary>Hint 1</summary>

`chmod +x FILE` adds the execute permission.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `scripts` · mode `755`
📄 `scripts/deploy.sh` · mode `644` · 27 bytes

## Try it

```bash
./lab.sh start make-script-executable
```
