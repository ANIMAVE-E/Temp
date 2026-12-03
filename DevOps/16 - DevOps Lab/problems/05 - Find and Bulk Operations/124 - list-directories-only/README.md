# List Only Directories

**Topic:** Find and Bulk Operations · **Level 1** (Easy) · **Problem #124** · Full Access

Source: https://algorithmxlr8.io/solve-devops/list-directories-only

## Task

List every directory inside `~/project` (at any depth, but not `~/project` itself), as paths relative to your home, sorted, in `~/dirs.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `dirs.txt` lists the 5 directories, sorted

## Hints

<details><summary>Hint 1</summary>

`-type d` selects directories and `-mindepth 1` skips the starting directory.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `project` · mode `755`
📁 `project/tests` · mode `755`
📄 `project/tests/test_api.py` · mode `644` · 0 bytes
📁 `project/docs` · mode `755`
📄 `project/README.md` · mode `644` · 0 bytes
📁 `project/src` · mode `755`
📁 `project/src/models` · mode `755`
📁 `project/src/api` · mode `755`
📄 `project/src/api/routes.py` · mode `644` · 0 bytes

## Try it

```bash
./lab.sh start list-directories-only
```
