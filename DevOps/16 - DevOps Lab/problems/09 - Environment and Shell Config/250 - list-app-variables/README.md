# List the Exported APP_ Variables

**Topic:** Environment and Shell Config · **Level 1** (Easy) · **Problem #250** · Full Access

Source: https://algorithmxlr8.io/solve-devops/list-app-variables

## Task

`~/.bashrc` sets several variables. Load it, then write every **exported** environment variable whose name starts with `APP_` as `NAME=value`, sorted, to `~/app-vars.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `app-vars.txt` lists the exported `APP_` variables

## Hints

<details><summary>Hint 1</summary>

`env` only prints exported variables. A variable that is set without `export` is not in it.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `.bashrc` · mode `644` · 116 bytes

## Try it

```bash
./lab.sh start list-app-variables
```
