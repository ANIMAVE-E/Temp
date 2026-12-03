# Copy Permissions from Another File

**Topic:** Permissions · **Level 2** (Medium) · **Problem #107** · Full Access

Source: https://algorithmxlr8.io/solve-devops/copy-mode-from-reference

## Task

`~/bin/new-job.sh` must have exactly the same permissions as `~/bin/template.sh`. Make it match without typing the octal mode yourself.

## Checks

Your answer passes when all of these are true:

- [ ] `bin/new-job.sh` has the same mode as `bin/template.sh`

## Hints

<details><summary>Hint 1</summary>

GNU `chmod` has a `--reference=FILE` option.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `bin` · mode `755`
📄 `bin/template.sh` · mode `750` · 12 bytes
📄 `bin/new-job.sh` · mode `604` · 12 bytes

## Try it

```bash
./lab.sh start copy-mode-from-reference
```
