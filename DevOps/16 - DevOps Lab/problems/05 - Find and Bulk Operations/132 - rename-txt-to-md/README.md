# Rename Every .txt File to .md

**Topic:** Find and Bulk Operations · **Level 2** (Medium) · **Problem #132** · Full Access

Source: https://algorithmxlr8.io/solve-devops/rename-txt-to-md

## Task

The docs moved to Markdown. Rename every `.txt` file under `~/docs` (at any depth) to the same name with `.md`, for example `docs/setup.txt` becomes `docs/setup.md`.

## Checks

Your answer passes when all of these are true:

- [ ] No `.txt` file is left
- [ ] The 4 `.md` files exist
- [ ] Content moved with the files
- [ ] `docs/api/schema.json` is untouched

## Hints

<details><summary>Hint 1</summary>

`${f%.txt}` removes the `.txt` suffix from a variable.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `docs` · mode `755`
📁 `docs/api` · mode `755`
📄 `docs/api/orders.txt` · mode `644` · 22 bytes
📄 `docs/api/schema.json` · mode `644` · 5 bytes
📁 `docs/guides` · mode `755`
📄 `docs/guides/deploy.txt` · mode `644` · 25 bytes
📄 `docs/guides/rollback.txt` · mode `644` · 27 bytes
📄 `docs/setup.txt` · mode `644` · 17 bytes

## Try it

```bash
./lab.sh start rename-txt-to-md
```
