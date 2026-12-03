# Delete a Build Cache Directory

**Topic:** Files and Directories · **Level 1** (Easy) · **Problem #5** · Full Access

Source: https://algorithmxlr8.io/solve-devops/delete-build-cache

## Task

The CI runner is out of disk. `~/tmp/build-cache` is a cache directory full of nested files that can be thrown away.

Delete `~/tmp/build-cache` and everything inside it. Keep `~/tmp/keep.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `tmp/build-cache` is gone
- [ ] `tmp/keep.txt` is still there

## Hints

<details><summary>Hint 1</summary>

`rm -r` removes a directory and everything inside it. `-f` stops it from asking questions.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `tmp` · mode `755`
📁 `tmp/build-cache` · mode `755`
📁 `tmp/build-cache/meta` · mode `755`
📄 `tmp/build-cache/meta/index` · mode `644` · 5 bytes
📁 `tmp/build-cache/objects` · mode `755`
📁 `tmp/build-cache/objects/b2` · mode `755`
📄 `tmp/build-cache/objects/b2/y` · mode `644` · 5 bytes
📁 `tmp/build-cache/objects/a1` · mode `755`
📄 `tmp/build-cache/objects/a1/x` · mode `644` · 5 bytes
📄 `tmp/keep.txt` · mode `644` · 14 bytes

## Try it

```bash
./lab.sh start delete-build-cache
```
