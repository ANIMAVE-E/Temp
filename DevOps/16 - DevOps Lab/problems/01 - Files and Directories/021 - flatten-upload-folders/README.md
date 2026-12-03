# Flatten Nested Upload Folders

**Topic:** Files and Directories · **Level 3** (Hard) · **Problem #21** · Full Access

Source: https://algorithmxlr8.io/solve-devops/flatten-upload-folders

## Task

Image uploads ended up scattered across nested folders in `~/uploads`. Move every `.jpg` file found anywhere under `~/uploads` directly into `~/images` (create it). Then remove every directory under `~/uploads` that is left empty. `~/uploads/2026/10/notes.txt` must stay where it is.

## Checks

Your answer passes when all of these are true:

- [ ] `images` has `a.jpg`, `b.jpg` and `c.jpg`
- [ ] No `.jpg` file is left under `uploads`
- [ ] Empty folders `uploads/2026/09` and `uploads/misc` are removed
- [ ] `uploads/2026/10/notes.txt` is still there

## Hints

<details><summary>Hint 1</summary>

`find ... -exec mv {} images/ \;` runs `mv` once for every match.

</details>

<details><summary>Hint 2</summary>

`find -empty -delete` removes empty directories, deepest first.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `uploads` · mode `755`
📁 `uploads/2026` · mode `755`
📁 `uploads/2026/10` · mode `755`
📄 `uploads/2026/10/notes.txt` · mode `644` · 5 bytes
📄 `uploads/2026/10/b.jpg` · mode `644` · 2 bytes
📁 `uploads/2026/09` · mode `755`
📄 `uploads/2026/09/a.jpg` · mode `644` · 2 bytes
📁 `uploads/misc` · mode `755`
📄 `uploads/misc/c.jpg` · mode `644` · 2 bytes

## Try it

```bash
./lab.sh start flatten-upload-folders
```
