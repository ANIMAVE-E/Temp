# Remove Duplicate PATH Entries

**Topic:** Environment and Shell Config · **Level 3** (Hard) · **Problem #264** · Full Access

Source: https://algorithmxlr8.io/solve-devops/dedupe-path-entries

## Task

`~/.bashrc` builds a `PATH` with duplicate entries. Add code at the end of `~/.bashrc` that removes duplicates from `PATH`, keeping the first occurrence of each directory in its original order. Your checks run in a fresh shell that loads `~/.bashrc`, so changing variables only in your current terminal is not enough.

## Checks

Your answer passes when all of these are true:

- [ ] `PATH` has no duplicates and keeps the first-seen order

## Hints

<details><summary>Hint 1</summary>

`awk -v RS=:` treats each PATH entry as a record, so `!seen[$0]++` keeps first occurrences.

</details>

<details><summary>Hint 2</summary>

Remove the trailing `:` that `ORS=:` leaves behind.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `.bashrc` · mode `644` · 82 bytes

## Try it

```bash
./lab.sh start dedupe-path-entries
```
