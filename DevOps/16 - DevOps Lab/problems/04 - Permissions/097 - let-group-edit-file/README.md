# Let the Group Edit a File

**Topic:** Permissions · **Level 1** (Easy) · **Problem #97** · Full Access

Source: https://algorithmxlr8.io/solve-devops/let-group-edit-file

## Task

Your team shares `~/shared/notes.md`. Its mode is `644`. Give the group write access too, so the mode becomes `664`.

## Checks

Your answer passes when all of these are true:

- [ ] `shared/notes.md` has mode `664`

## Hints

<details><summary>Hint 1</summary>

`chmod g+w` adds write for the group without touching the other permissions.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `shared` · mode `755`
📄 `shared/notes.md` · mode `644` · 13 bytes

## Try it

```bash
./lab.sh start let-group-edit-file
```
