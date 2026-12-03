# Print One Specific Line

**Topic:** Viewing and Searching Files · **Level 1** (Easy) · **Problem #38** · Full Access

Source: https://algorithmxlr8.io/solve-devops/print-a-specific-line

## Task

A CSV import failed on line 42 of `~/data/records.csv`. Save exactly that line (and nothing else) to `~/line42.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `line42.txt` holds line 42

## Hints

<details><summary>Hint 1</summary>

`sed -n 'Np'` prints only line N.

</details>

<details><summary>Hint 2</summary>

You can also combine `head` and `tail`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `data` · mode `755`
📄 `data/records.csv` · mode `644` · 2056 bytes

## Try it

```bash
./lab.sh start print-a-specific-line
```
