# Average Response Time per Endpoint

**Topic:** Text Processing · **Level 3** (Hard) · **Problem #83** · Full Access

Source: https://algorithmxlr8.io/solve-devops/average-latency-per-endpoint

## Task

`~/data/latency.csv` has lines `endpoint,ms` with no header. Write one line per endpoint to `~/averages.txt` as `<endpoint> <average>`, sorted by endpoint. Every average in this data is a whole number.

## Checks

Your answer passes when all of these are true:

- [ ] `averages.txt` has the right average for each endpoint

## Hints

<details><summary>Hint 1</summary>

Keep a sum and a count per endpoint in two `awk` arrays.

</details>

<details><summary>Hint 2</summary>

`for (key in array)` loops over the keys in the `END` block. Sort the result afterwards.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `data` · mode `755`
📄 `data/latency.csv` · mode `644` · 164 bytes

## Try it

```bash
./lab.sh start average-latency-per-endpoint
```
