# Swap Two CSV Columns

**Topic:** Text Processing · **Level 2** (Medium) · **Problem #76** · Full Access

Source: https://algorithmxlr8.io/solve-devops/swap-csv-columns

## Task

`~/data/people.csv` has the columns `name,email`. A mail tool needs them as `email,name`. Write the swapped file, header included, to `~/swapped.csv`.

## Checks

Your answer passes when all of these are true:

- [ ] `swapped.csv` has `email,name` on every line

## Hints

<details><summary>Hint 1</summary>

Set both the input separator (`-F,`) and the output separator (`OFS`) in `awk`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `data` · mode `755`
📄 `data/people.csv` · mode `644` · 84 bytes

## Try it

```bash
./lab.sh start swap-csv-columns
```
