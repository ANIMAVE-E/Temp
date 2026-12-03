# Delete Compiled Python Files

**Topic:** Find and Bulk Operations · **Level 1** (Easy) · **Problem #128** · Full Access

Source: https://algorithmxlr8.io/solve-devops/delete-pyc-files

## Task

Delete every `.pyc` file anywhere under `~/app`. Keep all `.py` files.

## Checks

Your answer passes when all of these are true:

- [ ] No `.pyc` file is left under `app`
- [ ] All 3 `.py` files are still there

## Hints

<details><summary>Hint 1</summary>

`find ... -delete` removes every match.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `app` · mode `755`
📄 `app/main.py` · mode `644` · 0 bytes
📁 `app/api` · mode `755`
📄 `app/api/routes.pyc` · mode `644` · 0 bytes
📄 `app/api/routes.py` · mode `644` · 0 bytes
📁 `app/core` · mode `755`
📄 `app/core/db.pyc` · mode `644` · 0 bytes
📄 `app/core/db.py` · mode `644` · 0 bytes
📄 `app/main.pyc` · mode `644` · 0 bytes

## Try it

```bash
./lab.sh start delete-pyc-files
```
