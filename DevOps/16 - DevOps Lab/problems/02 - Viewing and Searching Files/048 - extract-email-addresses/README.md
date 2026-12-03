# Extract Every Email Address

**Topic:** Viewing and Searching Files · **Level 2** (Medium) · **Problem #48** · Full Access

Source: https://algorithmxlr8.io/solve-devops/extract-email-addresses

## Task

`~/data/contacts.txt` is a messy escalation note. Extract every email address from it, one per line, in the order they appear, and save them to `~/emails.txt`. Write only the addresses, not the surrounding text.

## Checks

Your answer passes when all of these are true:

- [ ] `emails.txt` has the 6 addresses in order

## Hints

<details><summary>Hint 1</summary>

`grep -o` prints only the part of the line that matched, one match per line.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `data` · mode `755`
📄 `data/contacts.txt` · mode `644` · 326 bytes

## Try it

```bash
./lab.sh start extract-email-addresses
```
