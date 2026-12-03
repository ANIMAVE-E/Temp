# Convert Dates to ISO Format

**Topic:** Text Processing · **Level 3** (Hard) · **Problem #87** · Full Access

Source: https://algorithmxlr8.io/solve-devops/convert-date-format

## Task

`~/data/events.csv` writes dates as `DD/MM/YYYY`. Convert every date in the file to `YYYY-MM-DD` in place. Leave everything else as it is.

## Checks

Your answer passes when all of these are true:

- [ ] Every date is now `YYYY-MM-DD`

## Hints

<details><summary>Hint 1</summary>

`sed -E` enables extended regular expressions with `( )` groups.

</details>

<details><summary>Hint 2</summary>

Use a different delimiter like `#` so the slashes do not need escaping.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `data` · mode `755`
📄 `data/events.csv` · mode `644` · 90 bytes

## Try it

```bash
./lab.sh start convert-date-format
```
