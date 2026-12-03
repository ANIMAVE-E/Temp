# Find Duplicate Files by Content

**Topic:** Find and Bulk Operations · **Level 3** (Hard) · **Problem #143** · Full Access

Source: https://algorithmxlr8.io/solve-devops/find-duplicate-files

## Task

`~/photos` has copies of the same images under different names. Write the path (relative to your home) of every file whose content is identical to at least one other file, sorted, to `~/dupes.txt`. Files with unique content must not be listed.

## Checks

Your answer passes when all of these are true:

- [ ] `dupes.txt` lists the 5 duplicated files

## Hints

<details><summary>Hint 1</summary>

`md5sum` gives each file a checksum. Files with the same checksum have the same content.

</details>

<details><summary>Hint 2</summary>

Count checksums in `awk`, then print the paths whose checksum appears more than once.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `photos` · mode `755`
📁 `photos/2025` · mode `755`
📄 `photos/2025/team.jpg` · mode `644` · 5 bytes
📄 `photos/2025/sunset.jpg` · mode `644` · 7 bytes
📄 `photos/team-final.jpg` · mode `644` · 5 bytes
📁 `photos/backup` · mode `755`
📄 `photos/backup/IMG_001.jpg` · mode `644` · 7 bytes
📄 `photos/backup/team-copy.jpg` · mode `644` · 5 bytes
📄 `photos/logo.png` · mode `644` · 5 bytes

## Try it

```bash
./lab.sh start find-duplicate-files
```
