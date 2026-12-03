# Sort Settings Alphabetically

**Topic:** Config Files · **Level 2** (Medium) · **Problem #229** · Full Access

Source: https://algorithmxlr8.io/solve-devops/sort-config-keys

## Task

Reviewers asked for `~/config/app.conf` to be sorted alphabetically by line. Sort it in place.

## Checks

Your answer passes when all of these are true:

- [ ] `config/app.conf` is sorted

## Hints

<details><summary>Hint 1</summary>

`sort file > file` empties the file before reading it. Use `sort -o file file` instead.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `config` · mode `755`
📄 `config/app.conf` · mode `644` · 71 bytes

## Try it

```bash
./lab.sh start sort-config-keys
```
