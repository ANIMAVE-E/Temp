# Show Context Around a Crash

**Topic:** Viewing and Searching Files · **Level 2** (Medium) · **Problem #42** · Full Access

Source: https://algorithmxlr8.io/solve-devops/context-around-crash

## Task

`~/logs/service.log` has exactly one `FATAL` line. Save that line together with the 2 lines before it and the 2 lines after it (5 lines in total) to `~/crash.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `crash.txt` has the FATAL line with 2 lines of context on each side

## Hints

<details><summary>Hint 1</summary>

`grep -B N` adds N lines before each match and `-A N` adds N lines after.

</details>

<details><summary>Hint 2</summary>

`-C N` does both at once.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/service.log` · mode `644` · 1326 bytes

## Try it

```bash
./lab.sh start context-around-crash
```
