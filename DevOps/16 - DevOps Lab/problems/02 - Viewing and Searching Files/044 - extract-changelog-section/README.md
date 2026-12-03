# Extract a Section Between Markers

**Topic:** Viewing and Searching Files · **Level 2** (Medium) · **Problem #44** · Full Access

Source: https://algorithmxlr8.io/solve-devops/extract-changelog-section

## Task

`~/deploy/notes.txt` has a changelog between the lines `--- BEGIN CHANGELOG ---` and `--- END CHANGELOG ---`. Save only the lines strictly between the two markers (not the markers themselves) to `~/changelog.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `changelog.txt` has only the changelog lines

## Hints

<details><summary>Hint 1</summary>

`sed -n '/START/,/END/p'` prints a range of lines, markers included.

</details>

<details><summary>Hint 2</summary>

Then drop the first and last line, or use `awk` with a flag.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `deploy` · mode `755`
📄 `deploy/notes.txt` · mode `644` · 263 bytes

## Try it

```bash
./lab.sh start extract-changelog-section
```
