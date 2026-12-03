# Delete Files with Spaces Safely

**Topic:** Find and Bulk Operations · **Level 3** (Hard) · **Problem #145** · Full Access

Source: https://algorithmxlr8.io/solve-devops/delete-files-with-spaces-safely

## Task

Delete every `.tmp` file under `~/cache`. Several of them have spaces in their names, which breaks a naive `find | xargs rm`. Every other file must survive.

## Checks

Your answer passes when all of these are true:

- [ ] No `.tmp` file is left
- [ ] `cache/thumbs/keep me.png` and `cache/index.db` are kept

## Hints

<details><summary>Hint 1</summary>

`find -print0 | xargs -0` separates names with a null byte, so spaces are safe.

</details>

<details><summary>Hint 2</summary>

`find -delete` also works.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `cache` · mode `755`
📁 `cache/user uploads` · mode `755`
📄 `cache/user uploads/part one.tmp` · mode `644` · 0 bytes
📄 `cache/user uploads/part two.tmp` · mode `644` · 0 bytes
📁 `cache/thumbs` · mode `755`
📄 `cache/thumbs/keep me.png` · mode `644` · 0 bytes
📄 `cache/thumbs/t1.tmp` · mode `644` · 0 bytes
📄 `cache/index.db` · mode `644` · 0 bytes

## Try it

```bash
./lab.sh start delete-files-with-spaces-safely
```
