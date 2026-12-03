# Copy a Whole Directory

**Topic:** Files and Directories · **Level 1** (Easy) · **Problem #8** · Full Access

Source: https://algorithmxlr8.io/solve-devops/copy-site-directory

## Task

Before you change the static site in `~/site`, make a full copy of it at `~/site-backup`, including every subdirectory.

## Checks

Your answer passes when all of these are true:

- [ ] `site-backup` is a directory
- [ ] `site-backup` has the same files and content as `site`

## Hints

<details><summary>Hint 1</summary>

`cp` only copies directories when you ask it to copy recursively.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `site` · mode `755`
📁 `site/about` · mode `755`
📄 `site/about/index.html` · mode `644` · 15 bytes
📁 `site/assets` · mode `755`
📁 `site/assets/css` · mode `755`
📄 `site/assets/css/style.css` · mode `644` · 20 bytes
📁 `site/assets/js` · mode `755`
📄 `site/assets/js/app.js` · mode `644` · 22 bytes
📄 `site/index.html` · mode `644` · 14 bytes

## Try it

```bash
./lab.sh start copy-site-directory
```
