# Pull Values Out of JSON Lines

**Topic:** Text Processing · **Level 3** (Hard) · **Problem #90** · Full Access

Source: https://algorithmxlr8.io/solve-devops/values-from-json-lines

## Task

`~/data/events.jsonl` has one JSON object per line. `jq` is not installed on this box. Write the `user` of every event whose `event` is `purchase`, each user once, sorted, to `~/buyers.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `buyers.txt` lists each buyer once, sorted

## Hints

<details><summary>Hint 1</summary>

Filter the purchase lines with `grep`, then capture the user value with a `sed` group.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `data` · mode `755`
📄 `data/events.jsonl` · mode `644` · 300 bytes

## Try it

```bash
./lab.sh start values-from-json-lines
```
