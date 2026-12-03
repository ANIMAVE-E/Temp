# Persist an Environment Variable

**Topic:** Environment and Shell Config · **Level 1** (Easy) · **Problem #241** · Full Access

Source: https://algorithmxlr8.io/solve-devops/persist-env-variable

## Task

Make `APP_ENV=production` available in every new shell by exporting it from `~/.bashrc`. Child processes must see it too. Your checks run in a fresh shell that loads `~/.bashrc`, so changing variables only in your current terminal is not enough.

## Checks

Your answer passes when all of these are true:

- [ ] `APP_ENV` is `production` after loading `.bashrc`
- [ ] Child processes see `APP_ENV`

## Hints

<details><summary>Hint 1</summary>

`export NAME=value` makes a variable visible to child processes.

</details>

<details><summary>Hint 2</summary>

Append the line to `~/.bashrc` with `>>`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `.bashrc` · mode `644` · 32 bytes

## Try it

```bash
./lab.sh start persist-env-variable
```
