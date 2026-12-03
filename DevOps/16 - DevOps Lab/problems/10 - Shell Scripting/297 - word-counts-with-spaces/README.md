# Process Files with Spaces in Their Names

**Topic:** Shell Scripting · **Level 3** (Hard) · **Problem #297** · Full Access

Source: https://algorithmxlr8.io/solve-devops/word-counts-with-spaces

## Task

Create `~/words.sh DIR` that prints `<word count> <file name>` for every `.txt` file in DIR, sorted by file name. Some names contain spaces, and they must be handled correctly.

## Checks

Your answer passes when all of these are true:

- [ ] `words.sh` is executable
- [ ] Each file is counted, names with spaces included

## Hints

<details><summary>Hint 1</summary>

Loop over a glob and always quote `"$f"`. Never parse `ls` output.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `notes` · mode `755`
📄 `notes/agenda.txt` · mode `644` · 11 bytes
📄 `notes/action items.txt` · mode `644` · 8 bytes
📄 `notes/team notes.txt` · mode `644` · 14 bytes

## Try it

```bash
./lab.sh start word-counts-with-spaces
```
