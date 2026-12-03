# Save a Directory Listing

**Topic:** Files and Directories · **Level 1** (Easy) · **Problem #9** · Full Access

Source: https://algorithmxlr8.io/solve-devops/save-directory-listing

## Task

Your lead wants to know what is inside `~/projects`. Write the name of every entry in `~/projects` to `~/projects.txt`, one name per line, sorted alphabetically. Write only the names, not paths or sizes.

## Checks

Your answer passes when all of these are true:

- [ ] `projects.txt` exists
- [ ] It lists the 5 entries, one per line, sorted

## Hints

<details><summary>Hint 1</summary>

When `ls` writes to a file instead of the screen, it prints one name per line.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `projects` · mode `755`
📁 `projects/worker` · mode `755`
📁 `projects/billing` · mode `755`
📄 `projects/notes.md` · mode `644` · 11 bytes
📁 `projects/api` · mode `755`
📁 `projects/frontend` · mode `755`

## Try it

```bash
./lab.sh start save-directory-listing
```
