# Tidy Log Files into a Folder

**Topic:** Files and Directories · **Level 2** (Medium) · **Problem #14** · Full Access

Source: https://algorithmxlr8.io/solve-devops/move-logs-into-folder

## Task

The app in `~/app` writes its logs next to the code. Move every `.log` file that sits directly in `~/app` into `~/app/logs` (create it). Do not touch `.log` files inside other subdirectories, and leave the code files where they are.

## Checks

Your answer passes when all of these are true:

- [ ] `app/logs` has `app.log`, `error.log` and `access.log`
- [ ] No `.log` file is left directly in `app`
- [ ] `app/vendor/install.log` was not moved
- [ ] The code files are still in `app`

## Hints

<details><summary>Hint 1</summary>

A glob like `app/*.log` only matches files directly inside `app`, never inside its subdirectories.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `app` · mode `755`
📄 `app/util.py` · mode `644` · 5 bytes
📄 `app/main.py` · mode `644` · 5 bytes
📄 `app/error.log` · mode `644` · 5 bytes
📁 `app/vendor` · mode `755`
📄 `app/vendor/install.log` · mode `644` · 7 bytes
📄 `app/access.log` · mode `644` · 5 bytes
📄 `app/app.log` · mode `644` · 5 bytes

## Try it

```bash
./lab.sh start move-logs-into-folder
```
