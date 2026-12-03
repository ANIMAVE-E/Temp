# Sort Photos into Date Folders

**Topic:** Files and Directories · **Level 3** (Hard) · **Problem #27** · Full Access

Source: https://algorithmxlr8.io/solve-devops/sort-photos-by-date

## Task

Camera uploads in `~/camera` are named like `IMG_20260912_101500.jpg` (year, month, day, then the time). Move each photo into `~/by-date/YYYY-MM-DD/`, for example `IMG_20260912_101500.jpg` goes to `~/by-date/2026-09-12/`.

## Checks

Your answer passes when all of these are true:

- [ ] `by-date/2026-09-12` has both September 12 photos
- [ ] `by-date/2026-10-01` and `by-date/2026-10-07` have their photos
- [ ] `camera` has no photos left

## Hints

<details><summary>Hint 1</summary>

`${var:offset:length}` cuts a substring out of a variable.

</details>

<details><summary>Hint 2</summary>

Build the folder name, `mkdir -p` it, then move the file.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `camera` · mode `755`
📄 `camera/IMG_20261007_220000.jpg` · mode `644` · 24 bytes
📄 `camera/IMG_20261001_090000.jpg` · mode `644` · 24 bytes
📄 `camera/IMG_20260912_183000.jpg` · mode `644` · 24 bytes
📄 `camera/IMG_20260912_101500.jpg` · mode `644` · 24 bytes

## Try it

```bash
./lab.sh start sort-photos-by-date
```
