# Swap in a New Config Directory

**Topic:** Files and Directories · **Level 2** (Medium) · **Problem #15** · Full Access

Source: https://algorithmxlr8.io/solve-devops/swap-config-directories

## Task

A new config set was prepared in `~/config.new`. Put it live:

1. Rename the current `~/config` to `~/config.old`.
2. Rename `~/config.new` to `~/config`.

Afterwards `~/config.new` must not exist.

## Checks

Your answer passes when all of these are true:

- [ ] `config/app.yml` has `version: 2`
- [ ] `config.old/app.yml` has `version: 1`
- [ ] `config.new` is gone

## Hints

<details><summary>Hint 1</summary>

Do the renames in the right order, or the second `mv` will move one directory inside the other.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `config.new` · mode `755`
📄 `config.new/app.yml` · mode `644` · 11 bytes
📁 `config` · mode `755`
📄 `config/app.yml` · mode `644` · 11 bytes

## Try it

```bash
./lab.sh start swap-config-directories
```
