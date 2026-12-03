# Add a Missing Setting

**Topic:** Config Files · **Level 1** (Easy) · **Problem #212** · Full Access

Source: https://algorithmxlr8.io/solve-devops/append-missing-setting

## Task

Add the line `max_connections=200` to the end of `~/config/db.conf`.

## Checks

Your answer passes when all of these are true:

- [ ] `max_connections=200` is the new last line

## Hints

<details><summary>Hint 1</summary>

`>>` appends to a file instead of overwriting it.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `config` · mode `755`
📄 `config/db.conf` · mode `644` · 35 bytes

## Try it

```bash
./lab.sh start append-missing-setting
```
