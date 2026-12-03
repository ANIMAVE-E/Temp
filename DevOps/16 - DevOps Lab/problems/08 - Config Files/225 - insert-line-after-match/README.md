# Insert a Line After a Match

**Topic:** Config Files · **Level 2** (Medium) · **Problem #225** · Full Access

Source: https://algorithmxlr8.io/solve-devops/insert-line-after-match

## Task

Add the line `        proxy_read_timeout 60s;` (8 spaces of indentation) right after the `proxy_pass` line in `~/config/site.conf`.

## Checks

Your answer passes when all of these are true:

- [ ] The timeout line comes right after `proxy_pass`

## Hints

<details><summary>Hint 1</summary>

`sed '/pattern/a\TEXT'` appends a line after every match. The backslash keeps the leading spaces.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `config` · mode `755`
📄 `config/site.conf` · mode `644` · 121 bytes

## Try it

```bash
./lab.sh start insert-line-after-match
```
