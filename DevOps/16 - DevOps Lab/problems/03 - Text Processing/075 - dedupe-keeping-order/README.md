# Remove Duplicates but Keep the Order

**Topic:** Text Processing · **Level 2** (Medium) · **Problem #75** · Full Access

Source: https://algorithmxlr8.io/solve-devops/dedupe-keeping-order

## Task

`~/data/visits.txt` lists pages in the order a user visited them, with repeats. Save each page once, keeping the order of the first visit, to `~/unique.txt`. Do not sort.

## Checks

Your answer passes when all of these are true:

- [ ] `unique.txt` keeps the first-visit order

## Hints

<details><summary>Hint 1</summary>

`sort -u` would change the order. `awk '!seen[$0]++'` prints a line only the first time it appears.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `data` · mode `755`
📄 `data/visits.txt` · mode `644` · 62 bytes

## Try it

```bash
./lab.sh start dedupe-keeping-order
```
