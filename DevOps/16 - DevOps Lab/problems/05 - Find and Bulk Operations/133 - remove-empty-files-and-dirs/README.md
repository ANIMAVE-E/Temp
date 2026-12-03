# Remove Empty Files and Folders

**Topic:** Find and Bulk Operations · **Level 2** (Medium) · **Problem #133** · Full Access

Source: https://algorithmxlr8.io/solve-devops/remove-empty-files-and-dirs

## Task

Clean `~/workspace`: delete every empty file, then every directory that is empty (including ones that only become empty after the files are gone). Files with content and the directories that hold them must stay. Keep `~/workspace` itself.

## Checks

Your answer passes when all of these are true:

- [ ] `workspace/keep/file.txt` is still there
- [ ] No empty file or directory is left inside `workspace`
- [ ] `workspace/a`, `workspace/c` and `workspace/d` are gone

## Hints

<details><summary>Hint 1</summary>

`-delete` works depth-first, so a folder that becomes empty after its files are deleted is removed too.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `workspace` · mode `755`
📁 `workspace/a` · mode `755`
📁 `workspace/a/b` · mode `755`
📄 `workspace/a/b/empty1` · mode `644` · 0 bytes
📁 `workspace/keep` · mode `755`
📄 `workspace/keep/file.txt` · mode `644` · 5 bytes
📁 `workspace/d` · mode `755`
📁 `workspace/d/e` · mode `755`
📁 `workspace/c` · mode `755`
📄 `workspace/c/empty2` · mode `644` · 0 bytes

## Try it

```bash
./lab.sh start remove-empty-files-and-dirs
```
