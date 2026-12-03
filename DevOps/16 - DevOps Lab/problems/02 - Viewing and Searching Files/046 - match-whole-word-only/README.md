# Match a Whole Word Only

**Topic:** Viewing and Searching Files · **Level 2** (Medium) · **Problem #46** · Full Access

Source: https://algorithmxlr8.io/solve-devops/match-whole-word-only

## Task

`~/logs/cluster.log` uses the words `fail`, `failed`, `failure` and `failover`. Count only the lines that contain `fail` as a whole word (not as part of a longer word). Write just the number to `~/answer.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `answer.txt` holds the right count

## Hints

<details><summary>Hint 1</summary>

`grep -w` only matches whole words.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/cluster.log` · mode `644` · 175 bytes

## Try it

```bash
./lab.sh start match-whole-word-only
```
