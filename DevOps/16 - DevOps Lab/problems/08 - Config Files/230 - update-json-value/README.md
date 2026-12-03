# Update a Value in a JSON Config

**Topic:** Config Files · **Level 2** (Medium) · **Problem #230** · Full Access

Source: https://algorithmxlr8.io/solve-devops/update-json-value

## Task

In `~/config/app.json`, change `"timeout": 30` to `"timeout": 60`. Do not touch `"read_timeout": 30`.

## Checks

Your answer passes when all of these are true:

- [ ] Only `timeout` changed

## Hints

<details><summary>Hint 1</summary>

Include the quotes around the key in the pattern so `read_timeout` does not match.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `config` · mode `755`
📄 `config/app.json` · mode `644` · 78 bytes

## Try it

```bash
./lab.sh start update-json-value
```
