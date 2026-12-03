# Sort Numbers the Right Way

**Topic:** Text Processing · **Level 1** (Easy) · **Problem #67** · Full Access

Source: https://algorithmxlr8.io/solve-devops/sort-numbers-numerically

## Task

`~/data/latencies.txt` has one latency in milliseconds per line. Sort them from smallest to largest as numbers (so `9` comes before `10`) into `~/sorted.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `sorted.txt` is in numeric order

## Hints

<details><summary>Hint 1</summary>

Plain `sort` compares text, so `10` comes before `9`. `sort -n` compares numbers.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `data` · mode `755`
📄 `data/latencies.txt` · mode `644` · 24 bytes

## Try it

```bash
./lab.sh start sort-numbers-numerically
```
