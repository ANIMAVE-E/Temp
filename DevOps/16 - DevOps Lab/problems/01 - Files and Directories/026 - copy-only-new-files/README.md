# Copy Only Files That Are Missing

**Topic:** Files and Directories · **Level 3** (Hard) · **Problem #26** · Full Access

Source: https://algorithmxlr8.io/solve-devops/copy-only-new-files

## Task

`~/incoming` has files from a partner. Some of them already exist in `~/store` with newer content that must not be overwritten. Copy into `~/store` only the files from `~/incoming` that do not exist there yet.

## Checks

Your answer passes when all of these are true:

- [ ] `store/b.txt` and `store/d.txt` were copied
- [ ] `store/a.txt` and `store/c.txt` were not overwritten

## Hints

<details><summary>Hint 1</summary>

`cp` has a no-clobber flag that skips files which already exist.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `incoming` · mode `755`
📄 `incoming/d.txt` · mode `644` · 15 bytes
📄 `incoming/c.txt` · mode `644` · 15 bytes
📄 `incoming/a.txt` · mode `644` · 15 bytes
📄 `incoming/b.txt` · mode `644` · 15 bytes
📁 `store` · mode `755`
📄 `store/c.txt` · mode `644` · 20 bytes
📄 `store/a.txt` · mode `644` · 20 bytes

## Try it

```bash
./lab.sh start copy-only-new-files
```
