# Find Every Symbolic Link

**Topic:** Find and Bulk Operations · **Level 1** (Easy) · **Problem #130** · Full Access

Source: https://algorithmxlr8.io/solve-devops/find-symbolic-links

## Task

List every symbolic link under `~/deploy`, as paths relative to your home, sorted, in `~/links.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `links.txt` lists the 3 links

## Hints

<details><summary>Hint 1</summary>

`find -type l` selects symbolic links.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `deploy` · mode `755`
🔗 `deploy/current` → `releases/v1` · mode `777`
📁 `deploy/releases` · mode `755`
📁 `deploy/releases/v1` · mode `755`
🔗 `deploy/releases/v1/.env` → `../../shared/app.env` · mode `777`
📄 `deploy/releases/v1/app` · mode `644` · 0 bytes
📁 `deploy/shared` · mode `755`
📄 `deploy/shared/app.env` · mode `644` · 0 bytes
🔗 `deploy/app` → `current/app` · mode `777`

## Try it

```bash
./lab.sh start find-symbolic-links
```
