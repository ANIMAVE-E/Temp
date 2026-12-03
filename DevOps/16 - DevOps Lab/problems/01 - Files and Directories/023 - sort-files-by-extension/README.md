# Sort Files into Folders by Extension

**Topic:** Files and Directories · **Level 3** (Hard) · **Problem #23** · Full Access

Source: https://algorithmxlr8.io/solve-devops/sort-files-by-extension

## Task

`~/inbox` is a dumping ground of mixed files. Sort them: move each file into `~/sorted/<extension>/` (for example `report.csv` goes to `~/sorted/csv/report.csv`). Files without an extension go to `~/sorted/other/`. When you are done `~/inbox` must be empty.

## Checks

Your answer passes when all of these are true:

- [ ] `sorted/log` has `a.log` and `b.log`
- [ ] `sorted/csv` has `c.csv` and `d.csv`
- [ ] `sorted/json/e.json` exists
- [ ] `sorted/other` has `notes` and `LICENSE`
- [ ] `inbox` is empty

## Hints

<details><summary>Hint 1</summary>

`${name##*.}` gives the text after the last dot.

</details>

<details><summary>Hint 2</summary>

Use a `case` statement to tell names with a dot from names without one.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `inbox` · mode `755`
📄 `inbox/b.log` · mode `644` · 6 bytes
📄 `inbox/e.json` · mode `644` · 7 bytes
📄 `inbox/notes` · mode `644` · 6 bytes
📄 `inbox/LICENSE` · mode `644` · 8 bytes
📄 `inbox/d.csv` · mode `644` · 6 bytes
📄 `inbox/c.csv` · mode `644` · 6 bytes
📄 `inbox/a.log` · mode `644` · 6 bytes

## Try it

```bash
./lab.sh start sort-files-by-extension
```
