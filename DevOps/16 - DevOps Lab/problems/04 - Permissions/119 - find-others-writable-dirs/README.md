# Find Directories Anyone Can Write To

**Topic:** Permissions · **Level 3** (Hard) · **Problem #119** · Full Access

Source: https://algorithmxlr8.io/solve-devops/find-others-writable-dirs

## Task

List every directory under `~/srv` (including `~/srv` itself if it matches) that others can write to, as paths relative to your home, sorted, in `~/ow-dirs.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `ow-dirs.txt` lists the 3 world-writable directories

## Hints

<details><summary>Hint 1</summary>

Add `-type d` to `find -perm -o+w` to only look at directories.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `srv` · mode `755`
📁 `srv/static` · mode `755`
📁 `srv/uploads` · mode `777`
📁 `srv/uploads/tmp` · mode `1777`
📁 `srv/cache` · mode `777`

## Try it

```bash
./lab.sh start find-others-writable-dirs
```
