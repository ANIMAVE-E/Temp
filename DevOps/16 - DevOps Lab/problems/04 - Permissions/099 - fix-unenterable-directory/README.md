# Fix a Directory Nobody Can Enter

**Topic:** Permissions · **Level 1** (Easy) · **Problem #99** · Full Access

Source: https://algorithmxlr8.io/solve-devops/fix-unenterable-directory

## Task

Someone ran `chmod 644` on the directory `~/web/public`. Now even you get `Permission denied` when you try to read `~/web/public/index.html`. Give the directory mode `755` so it can be entered again.

## Checks

Your answer passes when all of these are true:

- [ ] `web/public` has mode `755`
- [ ] `web/public/index.html` can be read

## Hints

<details><summary>Hint 1</summary>

Without the execute bit you cannot open anything inside a directory, even if you can see its name.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `web` · mode `755`
📁 `web/public` · mode `644`
📄 `find: './web/public/index.html': Permission denied` · mode `undefined`

## Try it

```bash
./lab.sh start fix-unenterable-directory
```
