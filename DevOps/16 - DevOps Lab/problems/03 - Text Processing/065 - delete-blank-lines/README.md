# Delete Blank Lines

**Topic:** Text Processing · **Level 1** (Easy) · **Problem #65** · Full Access

Source: https://algorithmxlr8.io/solve-devops/delete-blank-lines

## Task

`~/notes/standup.txt` is full of empty lines. Remove every empty line from it, in place, keeping the other lines in order.

## Checks

Your answer passes when all of these are true:

- [ ] `notes/standup.txt` has no empty lines left

## Hints

<details><summary>Hint 1</summary>

`sed '/^$/d'` deletes lines that match the empty-line pattern.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `notes` · mode `755`
📄 `notes/standup.txt` · mode `644` · 68 bytes

## Try it

```bash
./lab.sh start delete-blank-lines
```
