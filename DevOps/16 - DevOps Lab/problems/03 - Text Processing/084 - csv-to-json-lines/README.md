# Convert CSV to JSON Lines

**Topic:** Text Processing · **Level 3** (Hard) · **Problem #84** · Full Access

Source: https://algorithmxlr8.io/solve-devops/csv-to-json-lines

## Task

`~/data/users.csv` has the header `id,name,role`. Convert every row to one JSON object per line in `~/users.jsonl`, exactly like:

```
{"id":1,"name":"Asha","role":"admin"}
```

`id` is a number, the other two are strings. No spaces.

## Checks

Your answer passes when all of these are true:

- [ ] `users.jsonl` has one JSON object per row

## Hints

<details><summary>Hint 1</summary>

`awk`'s `printf` lets you write the exact layout. Escape the double quotes inside the format as `\"`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `data` · mode `755`
📄 `data/users.csv` · mode `644` · 56 bytes

## Try it

```bash
./lab.sh start csv-to-json-lines
```
