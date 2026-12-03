# Replace a Word in a File

**Topic:** Text Processing · **Level 1** (Easy) · **Problem #64** · Full Access

Source: https://algorithmxlr8.io/solve-devops/replace-word-in-place

## Task

`~/deploy/env.txt` still says `staging` everywhere. Replace every `staging` with `production` directly in that file.

## Checks

Your answer passes when all of these are true:

- [ ] `deploy/env.txt` now says `production` everywhere

## Hints

<details><summary>Hint 1</summary>

`sed -i 's/old/new/g' file` edits the file in place. The `g` replaces every match on a line.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `deploy` · mode `755`
📄 `deploy/env.txt` · mode `644` · 88 bytes

## Try it

```bash
./lab.sh start replace-word-in-place
```
