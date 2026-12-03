# Copy a File and Keep Its Timestamp

**Topic:** Files and Directories · **Level 2** (Medium) · **Problem #17** · Full Access

Source: https://algorithmxlr8.io/solve-devops/copy-preserving-timestamps

## Task

An audit needs the export at `~/data/export.csv` copied into `~/archive/` with its original modification time, not the time of the copy. Create `~/archive` and copy the file there so both files have the same modification time.

## Checks

Your answer passes when all of these are true:

- [ ] `archive/export.csv` exists
- [ ] The copy has the same content
- [ ] The copy has the original modification time

## Hints

<details><summary>Hint 1</summary>

`cp` has a flag that preserves mode, ownership and timestamps.

</details>

<details><summary>Hint 2</summary>

Check timestamps with `ls -l` or `stat`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `data` · mode `755`
📄 `data/export.csv` · mode `644` · 20 bytes

## Try it

```bash
./lab.sh start copy-preserving-timestamps
```
