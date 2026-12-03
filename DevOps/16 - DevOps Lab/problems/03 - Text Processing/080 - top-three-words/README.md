# Top 3 Most Common Words

**Topic:** Text Processing · **Level 2** (Medium) · **Problem #80** · Full Access

Source: https://algorithmxlr8.io/solve-devops/top-three-words

## Task

Find the 3 most common words in `~/docs/runbook.txt`. Treat words case-insensitively and ignore punctuation. Write them to `~/top-words.txt` as `<word> <count>`, most common first. When counts tie, the word that sorts first comes first. Write the words in lowercase.

## Checks

Your answer passes when all of these are true:

- [ ] `top-words.txt` has the top 3 words with counts

## Hints

<details><summary>Hint 1</summary>

`tr -cs 'A-Za-z' '\n'` turns every run of non-letters into a newline, one word per line.

</details>

<details><summary>Hint 2</summary>

Lowercase, then count with `sort | uniq -c`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `docs` · mode `755`
📄 `docs/runbook.txt` · mode `644` · 127 bytes

## Try it

```bash
./lab.sh start top-three-words
```
