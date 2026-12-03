# Sum a CSV Column in a Loop

**Topic:** Shell Scripting · **Level 2** (Medium) · **Problem #286** · Full Access

Source: https://algorithmxlr8.io/solve-devops/sum-csv-column

## Task

Create `~/total.sh FILE` that reads a CSV with lines `id,item,amount` (no header) and prints the total of the `amount` column. All amounts are whole numbers.

## Checks

Your answer passes when all of these are true:

- [ ] `total.sh` is executable
- [ ] `./total.sh orders.csv` prints `1670`
- [ ] It works on another file

## Hints

<details><summary>Hint 1</summary>

`while IFS=, read -r a b c; do ...; done < file` splits each line on commas.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `orders.csv` · mode `644` · 41 bytes

## Try it

```bash
./lab.sh start sum-csv-column
```
