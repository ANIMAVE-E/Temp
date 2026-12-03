# Recreate a Directory Tree Without Files

**Topic:** Files and Directories · **Level 3** (Hard) · **Problem #28** · Full Access

Source: https://algorithmxlr8.io/solve-devops/mirror-directory-structure

## Task

You need an empty copy of the folder layout of `~/project` for a new project. Create `~/skeleton` with exactly the same directory structure as `~/project`, but without any files.

## Checks

Your answer passes when all of these are true:

- [ ] `skeleton` has the same directories as `project`
- [ ] `skeleton` contains no files

## Hints

<details><summary>Hint 1</summary>

`find project -type d` lists every directory.

</details>

<details><summary>Hint 2</summary>

Run the listing from inside `project` so the paths are relative, then `mkdir -p` each one under `skeleton`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `project` · mode `755`
📁 `project/tests` · mode `755`
📁 `project/tests/integration` · mode `755`
📁 `project/tests/unit` · mode `755`
📄 `project/tests/unit/test_user.py` · mode `644` · 2 bytes
📁 `project/docs` · mode `755`
📄 `project/README.md` · mode `644` · 2 bytes
📁 `project/src` · mode `755`
📁 `project/src/models` · mode `755`
📄 `project/src/models/user.py` · mode `644` · 2 bytes
📁 `project/src/api` · mode `755`
📁 `project/src/api/v1` · mode `755`
📄 `project/src/api/v1/routes.py` · mode `644` · 2 bytes
📁 `project/src/api/v2` · mode `755`

## Try it

```bash
./lab.sh start mirror-directory-structure
```
