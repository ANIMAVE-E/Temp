# Stop Exporting a Debug Variable

**Topic:** Environment and Shell Config · **Level 1** (Easy) · **Problem #247** · Full Access

Source: https://algorithmxlr8.io/solve-devops/remove-debug-export

## Task

Someone left `export DEBUG=1` in `~/.bashrc` and now every app runs in debug mode. Remove that line so `DEBUG` is no longer set in new shells. Your checks run in a fresh shell that loads `~/.bashrc`, so changing variables only in your current terminal is not enough.

## Checks

Your answer passes when all of these are true:

- [ ] `DEBUG` is not set after loading `.bashrc`
- [ ] The other lines are still there

## Hints

<details><summary>Hint 1</summary>

Delete the line with `sed -i '/pattern/d'`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `.bashrc` · mode `644` · 65 bytes

## Try it

```bash
./lab.sh start remove-debug-export
```
