# Add a Hosts Entry

**Topic:** Config Files · **Level 1** (Easy) · **Problem #217** · Full Access

Source: https://algorithmxlr8.io/solve-devops/add-hosts-entry

## Task

Make `db.internal` resolve to `10.0.0.5` by adding the line `10.0.0.5 db.internal` to the end of `~/etc/hosts`.

## Checks

Your answer passes when all of these are true:

- [ ] The entry was appended

## Hints

<details><summary>Hint 1</summary>

Append with `>>`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `etc` · mode `755`
📄 `etc/hosts` · mode `644` · 50 bytes

## Try it

```bash
./lab.sh start add-hosts-entry
```
