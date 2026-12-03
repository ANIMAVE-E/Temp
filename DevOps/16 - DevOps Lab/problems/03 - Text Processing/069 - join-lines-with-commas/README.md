# Join Lines with Commas

**Topic:** Text Processing · **Level 1** (Easy) · **Problem #69** · Full Access

Source: https://algorithmxlr8.io/solve-devops/join-lines-with-commas

## Task

A deploy tool wants hosts as one comma-separated line. Turn `~/data/hosts.txt` (one host per line) into a single line like `web-1,web-2` and save it to `~/hosts.csv`.

## Checks

Your answer passes when all of these are true:

- [ ] `hosts.csv` is one comma-separated line

## Hints

<details><summary>Hint 1</summary>

`paste -s` joins all lines into one, and `-d,` sets the separator.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `data` · mode `755`
📄 `data/hosts.txt` · mode `644` · 36 bytes

## Try it

```bash
./lab.sh start join-lines-with-commas
```
